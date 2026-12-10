// One capture session (GetIt factory with the frozen CaptureOptions; CaptureSheet makes a fresh one each time the
// sheet opens). Port of the state in rn_legacy/components/zeeba/capture/CaptureSheet.tsx (CaptureFlow), plus the
// logic parts of FollowUp.tsx (`applyOther`) and NotedCard.tsx (`firstFilledField`).
//
//   1. Speak or type  →  2. follow-ups only for gaps  →  3. "Here's what I noted"  →  save.
// "That's all for now" saves from step 2 on. X / Android back / swipe / scrim always close; with unsaved words
// the sheet first asks "Keep this note?" in-page (never a dialog).
//
// Voice is on-device only (utils/platform/dictation.dart): one recogniser, routed to the main words or to the
// "something else" field of a follow-up.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/dictation.dart';
import '../utils/platform/haptics.dart';
import 'capture_bloc.dart';
import 'records_bloc.dart';
import 'save_moment_bloc.dart';

enum CaptureStage { capture, questions, review }

/// The rows of the "Here's what I noted" card.
enum NotedField { words, where, strength, when, duration, impact, tried, date }

/// Where dictation goes: her main words, or a follow-up's "Type or say something else" field.
enum DictationTarget { words, other }

/// The row "Fix something" opens: the first one Zeeba Health filled in (her words last). (NotedCard.tsx)
NotedField firstFilledField(Draft d) {
  if (d.zones.isNotEmpty || d.whereText.trim().isNotEmpty) {
    return NotedField.where;
  }
  if (d.typical != null || d.worst != null || d.strengthText != null) {
    return NotedField.strength;
  }
  if (d.when.trim().isNotEmpty) return NotedField.when;
  if (d.duration.trim().isNotEmpty) return NotedField.duration;
  if (d.impacts.isNotEmpty) return NotedField.impact;
  return NotedField.words;
}

final _scoreRe = RegExp(r'\b(10|[0-9])\b');
final _durationStart = RegExp(r'^(since|for)\b', caseSensitive: false);

/// Apply free text typed/said in "something else" to the current question. (FollowUp.tsx)
Draft applyOther(Question q, String text, Draft d) {
  final t = text.trim();
  if (t.isEmpty) return d;
  switch (q) {
    case Question.strength:
      final n = _scoreRe.firstMatch(t);
      if (n != null) {
        return d.copyWith(worst: int.parse(n[1]!), clearStrengthText: true);
      }
      // Not a number: keep her words with the rest of what she said.
      return d.copyWith(
        words: d.words.trim().isNotEmpty ? '${d.words.trim()}\n$t' : t,
      );
    case Question.where:
      return d.copyWith(whereText: t);
    // "since Tuesday" typed here is how long, not period timing — never mix the two (UX #4).
    case Question.when:
      return _durationStart.hasMatch(t)
          ? d.copyWith(duration: t)
          : d.copyWith(when: t);
    case Question.impact:
      return d.copyWith(
        impacts: [
          ...d.impacts.where((i) => !isEscape(i) && i != 'Nothing today'),
          t,
        ],
        stoppedWords: d.stoppedWords.trim().isNotEmpty
            ? '${d.stoppedWords.trim()}. $t'
            : t,
      );
  }
}

/// "How strong" as the StrengthEditor hands it over.
typedef StrengthValue = ({num? typical, num? worst, String? strengthText});

/// The draft with a new "how strong" answer (nulls clear).
Draft withStrength(Draft d, StrengthValue v) => d.copyWith(
  typical: v.typical,
  clearTypical: v.typical == null,
  worst: v.worst,
  clearWorst: v.worst == null,
  strengthText: v.strengthText,
  clearStrengthText: v.strengthText == null,
);

String _joinWords(String prefix, String more) {
  final m = more.trim();
  if (m.isEmpty) return prefix;
  return prefix.isNotEmpty ? '$prefix $m' : m;
}

/// What a successful save did (the view fires the haptic and shows the toast).
typedef CaptureSaved = ({bool pending, bool hard, int notes});

class CaptureSheetBloc extends BaseBloc {
  CaptureSheetBloc(
    super.dataManager,
    this._records,
    this._capture,
    this._saveMoment,
    this.options, {
    DictationController? dictation,
  }) {
    _dictation = dictation ?? DictationController(onTranscript: _onTranscript);
    _dictation.onTranscript = _onTranscript;
    _dictation.addListener(_onDictation);
    draft = emptyDraft(options.date ?? todayKey())
        .copyWith(words: options.words ?? '');
    _wantsSpeak = (options.mode ?? CaptureMode.speak) == CaptureMode.speak;
    _wasSupported = voiceSupported;
    mode = _wantsSpeak && voiceSupported ? CaptureMode.speak : CaptureMode.type;
    voiceNotice = _wantsSpeak && !voiceSupported;
    // Today's mic: start recording as soon as the sheet opens. After this build (starting notifies listeners).
    if (options.startRecording) {
      scheduleMicrotask(() {
        if (!disposed && voiceSupported) _autoStart();
      });
    }
  }

  final RecordsBloc _records;
  final CaptureBloc _capture;
  final SaveMomentBloc _saveMoment;

  /// The options the sheet was opened with (frozen for this session).
  final CaptureOptions options;
  late final DictationController _dictation;

  String? get tag => options.tag;

  late Draft draft;
  CaptureStage stage = CaptureStage.capture;
  List<Question> questions = const [];
  int qIndex = 0;

  /// The follow-up's "Type or say something else" field.
  String other = '';
  bool confirmClose = false;
  bool saving = false;
  String saveError = '';
  bool usedVoice = false;

  /// Seconds recorded so far (the waveform's timer).
  int seconds = 0;
  NotedField? editingRow;
  late CaptureMode mode;

  /// She asked for Speak where voice is not available: say so above the typing box.
  late bool voiceNotice;

  DictationTarget target = DictationTarget.words;
  String _prefix = '';
  late final bool _wantsSpeak;
  bool _autoStarted = false;
  bool _wasRecording = false;
  late bool _wasSupported;
  Timer? _tick;

  bool get voiceSupported => _dictation.supported;
  bool get recording => _dictation.recording;
  String get dictationError => _dictation.error;
  bool get recordingOther => recording && target == DictationTarget.other;

  /// The note is about another day.
  bool get past => draft.date != todayKey();

  Question? get question =>
      stage == CaptureStage.questions && qIndex < questions.length
      ? questions[qIndex]
      : null;

  String _signpostFor = '';
  String? _signpost;

  /// The fixed 999 / 111 line when anything she said looks urgent (null otherwise). Never stored.
  String? get signpost {
    final text = [
      draft.words,
      draft.whereText,
      draft.tried,
      draft.when,
      draft.duration,
      draft.stoppedWords,
      other,
    ].join('. ');
    if (text != _signpostFor) {
      _signpostFor = text;
      _signpost = urgentSignpost(text);
    }
    return _signpost;
  }

  // ---- dictation ------------------------------------------------------------------------------

  void _onTranscript(String text) {
    if (target == DictationTarget.words) {
      draft = draft.copyWith(words: _joinWords(_prefix, text));
      if (text.trim().isNotEmpty) usedVoice = true;
    } else {
      other = _joinWords(_prefix, text);
    }
    notify();
  }

  void _onDictation() {
    final rec = recording;
    if (rec != _wasRecording) {
      // Light haptic on start and stop; elapsed timer while recording.
      Haptics.light();
      _wasRecording = rec;
      _tick?.cancel();
      _tick = null;
      if (rec) {
        seconds = 0;
        _tick = Timer.periodic(const Duration(seconds: 1), (_) {
          seconds += 1;
          notify();
        });
      }
    }
    // The first on-device check finished after the sheet opened (RN knew it at once): offer Speak after all.
    if (voiceSupported && !_wasSupported) {
      _wasSupported = true;
      if (_wantsSpeak &&
          stage == CaptureStage.capture &&
          draft.words.isEmpty &&
          mode == CaptureMode.type) {
        mode = CaptureMode.speak;
        voiceNotice = false;
      }
      if (options.startRecording && !_autoStarted) {
        scheduleMicrotask(() {
          if (!disposed) _autoStart();
        });
      }
    }
    notify();
  }

  void _autoStart() {
    if (_autoStarted) return;
    _autoStarted = true;
    startRecording(DictationTarget.words);
  }

  void startRecording(DictationTarget to) {
    target = to;
    _prefix = to == DictationTarget.words ? draft.words.trim() : other.trim();
    _dictation.clearError();
    unawaited(_dictation.start());
  }

  void _stopRecording() {
    if (recording) unawaited(_dictation.stop());
  }

  /// The mic: tap to start, tap to stop (never press-and-hold).
  void toggleMic(DictationTarget to) {
    if (recording) {
      unawaited(_dictation.stop());
    } else {
      startRecording(to);
    }
  }

  /// The sheet went away (closed from here or elsewhere): stop listening.
  void cancelDictation() => unawaited(_dictation.cancel());

  // ---- editing --------------------------------------------------------------------------------

  void edit(Draft next) {
    draft = next;
    notify();
  }

  /// Change the draft from its CURRENT value (two patches in a row compose, like RN's functional setState).
  void patch(Draft Function(Draft d) change) => edit(change(draft));

  void setWords(String words) => edit(draft.copyWith(words: words));

  void setOther(String text) {
    other = text;
    notify();
  }

  void setEditingRow(NotedField? f) {
    editingRow = f;
    notify();
  }

  // ---- flow -----------------------------------------------------------------------------------

  void switchMode(CaptureMode m) {
    if (m == CaptureMode.speak && !voiceSupported) {
      voiceNotice = true;
      notify();
      return;
    }
    _stopRecording();
    mode = m;
    notify();
  }

  /// Her draft with the empty fields filled in from words she actually used ("since Tuesday", "7 out of 10").
  Draft _prefilled() {
    final p = prefillFrom(draft.words);
    final a = answeredOf(draft);
    return draft.copyWith(
      zones: !a.where && p.zones != null ? p.zones : null,
      when: !a.when && p.when != null ? p.when : null,
      duration: draft.duration.trim().isEmpty && p.duration != null
          ? p.duration
          : null,
      tried: draft.tried.trim().isEmpty && p.tried != null ? p.tried : null,
      impacts: !a.impact && p.impacts != null ? p.impacts : null,
      worst: !a.strength && p.worst != null ? p.worst : null,
    );
  }

  void continueFromCapture() {
    if (draft.words.trim().isEmpty || recording) return;
    // Pre-fill only empty fields, only from words Sam actually used.
    final next = _prefilled();
    draft = next;
    final qs = questionsFor(answeredOf(next), tag);
    questions = qs;
    qIndex = 0;
    other = '';
    editingRow = null;
    stage = qs.isNotEmpty ? CaptureStage.questions : CaptureStage.review;
    notify();
  }

  void nextQuestion() {
    if (recording) unawaited(_dictation.cancel());
    other = '';
    if (qIndex + 1 >= questions.length) {
      stage = CaptureStage.review;
    } else {
      qIndex += 1;
    }
    notify();
  }

  /// Back from a follow-up: the question before it, or her words from the first one. Nothing she already
  /// answered is cleared; answering again replaces it.
  void previousQuestion() {
    if (stage != CaptureStage.questions) return;
    if (recording) unawaited(_dictation.cancel());
    other = '';
    if (qIndex > 0) {
      qIndex -= 1;
    } else {
      stage = CaptureStage.capture;
      if (!(voiceSupported && mode == CaptureMode.speak)) {
        mode = CaptureMode.type;
      }
    }
    notify();
  }

  /// A follow-up's ghost answer (Not sure / It varies are saved as values; Skip saves nothing), then move on.
  void chooseEscape(Question q, String a) {
    if (a != 'Skip') {
      switch (q) {
        case Question.strength:
          draft = draft.copyWith(
            clearTypical: true,
            clearWorst: true,
            strengthText: a,
          );
        case Question.where:
          draft = draft.copyWith(zones: const [], whereText: a);
        case Question.when:
          draft = draft.copyWith(when: a);
        case Question.impact:
          draft = draft.copyWith(impacts: [a]);
      }
    }
    nextQuestion();
  }

  /// "Use these words": her words win for this question only.
  void submitOther(Question q) {
    draft = applyOther(q, other, draft);
    nextQuestion();
  }

  /// Every row is already tappable, so "Fix something" doesn't replay the questions (UX #11): it opens the
  /// first row Zeeba Health filled in ("Tap anything to fix it"). The view scrolls to the card.
  void fixSomething() {
    editingRow = firstFilledField(draft);
    notify();
  }

  void addMore() {
    editingRow = null;
    stage = CaptureStage.capture;
    if (!(voiceSupported && mode == CaptureMode.speak)) mode = CaptureMode.type;
    notify();
  }

  void close() {
    unawaited(_dictation.cancel());
    _capture.closeCapture();
  }

  /// X, back, scrim, swipe. With unsaved words: ask "Keep this note?" first; X on that card = keep editing.
  void requestClose() {
    if (saving) return;
    if (confirmClose) {
      confirmClose = false;
      notify();
      return;
    }
    if (hasContent(draft)) {
      if (recording) unawaited(_dictation.stop());
      confirmClose = true;
      notify();
      return;
    }
    close();
  }

  void keepEditing() {
    confirmClose = false;
    notify();
  }

  /// Saves the note. On success the sheet closes and, once it is out of the way, a chip flies to the Doctor tab.
  /// On failure [saveError] holds [failedMessage] and her note stays.
  Future<CaptureSaved?> save({required String failedMessage}) async {
    if (saving || !hasContent(draft)) return null;
    if (recording) unawaited(_dictation.cancel());
    // "Save now" on the first step: the same reading of her words that Continue would have done.
    if (stage == CaptureStage.capture) draft = _prefilled();
    saving = true;
    saveError = '';
    notify();
    try {
      final data = toSymptom(draft, usedVoice ? 'voice' : 'typed', tag);
      final saved = await _records.create(RecordKind.symptom, data);
      _capture.closeCapture();
      final n = noteCount(_records.records.symptom);
      final value = draft.worst ?? draft.typical;
      final hard = (value ?? 0) >= hardDayFrom;
      // The save moment: once the sheet is out of the way, a chip flies to the Doctor tab.
      Timer(
        const Duration(milliseconds: 260),
        () => _saveMoment.entryLanded(value: value),
      );
      return (pending: saved.pending, hard: hard, notes: n);
    } catch (_) {
      saveError = failedMessage;
      saving = false;
      notify();
      return null;
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _dictation.removeListener(_onDictation);
    _dictation.dispose();
    super.dispose();
  }
}
