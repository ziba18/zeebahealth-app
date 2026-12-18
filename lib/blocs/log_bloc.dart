// One opening of the log page (GetIt factory with the frozen CaptureOptions; LogSheet makes a fresh one each time
// it opens). The ONE place a day's entry is made, whichever button she came from (18 Dec 2026, owner: "I hate the
// bleeding log and today log … reconstruct the whole thing"). Before it: a slider on Today, a five-step note
// sheet, a bleeding sheet with a status question, and an Add sheet of eight tiles that led to them.
//
//   Pain      one number, 0 to 10. With it: where it is, and what it stopped (both optional).
//   Bleeding  bleeding or spotting, and how heavy. She is never asked "started / still going / ended": that is
//             worked out from the days beside it (shared planBleedingDay), as Flo and Clue do.
//   Note      her own words, typed or spoken.
//   One Save.
//
// What Save writes is what the older screens wrote, so her charts and her report read old and new entries alike:
//   - a number alone is the quick entry (`source: 'quick'`, `worst`, no words), as Today's slider wrote it;
//   - anything more is a note (shared `toSymptom`), with empty fields filled from words she actually used, as
//     the note sheet's "Save now" did;
//   - bleeding is one `period_day` per date.
//
// Voice is on-device only (utils/platform/dictation.dart).
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/dictation.dart';
import '../utils/platform/haptics.dart';
import 'capture_bloc.dart';
import 'records_bloc.dart';
import 'save_moment_bloc.dart';

/// How heavy, as offered on the log page. ('None' is an older answer: it reads as "not said".)
const logFlows = <String>['Light', 'Medium', 'Heavy'];

/// The two answers of the bleeding question, as chip values.
const logBleedBleeding = 'bleeding';
const logBleedSpotting = 'spotting';

/// What a successful save did (the view fires the haptic and shows the toast).
typedef LogSaved = ({
  /// The day it was saved for.
  String date,

  /// An entry (a number, a note, or both) was written.
  bool entry,

  /// The pain number on that entry, if it has one.
  num? pain,

  /// What the day's bleeding was changed to; null when she did not change it.
  DayBleed? bleeding,

  /// It is on this phone and still waiting to be sent.
  bool pending,

  /// The number was an 8 or worse (the toast is warmer; never confetti).
  bool hard,
});

String _joinWords(String prefix, String more) {
  final m = more.trim();
  if (m.isEmpty) return prefix;
  return prefix.isNotEmpty ? '$prefix $m' : m;
}

class LogBloc extends BaseBloc {
  LogBloc(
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
    _wasSupported = voiceSupported;
    date = options.date ?? todayKey();
    words = options.words ?? '';
    _readDay();
    bleed = _savedBleed;
    flow = _savedFlow;
    // "Speak": start recording as soon as the page opens. After this build (starting notifies listeners).
    if (options.startRecording) {
      scheduleMicrotask(() {
        if (!disposed && voiceSupported) _autoStart();
      });
    }
  }

  final RecordsBloc _records;
  final CaptureBloc _capture;
  final SaveMomentBloc _saveMoment;

  /// The options the page was opened with (frozen for this opening).
  final CaptureOptions options;
  late final DictationController _dictation;

  // ---- the day --------------------------------------------------------------------------------

  /// The day this entry is for.
  late String date;

  /// The calendar for an older day is open.
  bool choosingDate = false;

  bool get isToday => date == todayKey();

  // ---- pain -----------------------------------------------------------------------------------

  /// The number she chose; null = she gave none.
  int? pain;
  List<String> zones = const [];
  List<String> impacts = const [];

  /// The body picture is open.
  bool whereOpen = false;

  /// The answers to "Did it stop you doing anything?" are open.
  bool stoppedOpen = false;

  // ---- bleeding -------------------------------------------------------------------------------

  /// Her choice for this day. Opens as what her record already holds for it.
  DayBleed bleed = DayBleed.none;

  /// How heavy (one of [logFlows]); null = not said. Only with [DayBleed.bleeding].
  String? flow;

  DayBleed _savedBleed = DayBleed.none;
  String? _savedFlow;
  String _savedNote = '';

  /// She changed the bleeding answer herself (so choosing another day keeps it).
  bool _bleedTouched = false;

  /// The chip value of [bleed] (null = neither).
  String? get bleedValue => switch (bleed) {
    DayBleed.bleeding => logBleedBleeding,
    DayBleed.spotting => logBleedSpotting,
    DayBleed.none => null,
  };

  /// Her bleeding answer differs from what her record holds for this day.
  bool get bleedingChanged =>
      bleed != _savedBleed ||
      (bleed == DayBleed.bleeding && flow != _savedFlow);

  /// This day already had bleeding on her record when the page opened (so clearing it removes that).
  bool get hadBleeding => _savedBleed != DayBleed.none;

  /// Save would take this day's bleeding off her record.
  bool get removesBleeding => hadBleeding && bleed == DayBleed.none;

  /// Words saved with this day's bleeding by the older "Bleeding" form ('' when none). They live on the
  /// bleeding record, so taking the bleeding off the day takes them with it: the page says so first.
  String get savedBleedingNote => _savedNote;

  // ---- her words ------------------------------------------------------------------------------

  String words = '';
  bool usedVoice = false;

  /// Seconds recorded so far (the waveform's timer).
  int seconds = 0;

  // ---- saving and closing ---------------------------------------------------------------------

  bool saving = false;
  String saveError = '';
  bool confirmClose = false;

  /// "Where is it?" and "Did it stop you doing anything?" are asked about a number above 0. Without one
  /// they are not on the page, so they are not on the entry either (her answers are kept in case she goes
  /// back to a number).
  bool get asksAboutPain => (pain ?? 0) > 0;
  List<String> get _zonesToSave => asksAboutPain ? zones : const [];
  List<String> get _impactsToSave => asksAboutPain ? impacts : const [];

  /// There is something to write as an entry: a number, where, what it stopped, or words.
  bool get hasEntry =>
      pain != null ||
      _zonesToSave.isNotEmpty ||
      _impactsToSave.isNotEmpty ||
      words.trim().isNotEmpty;

  /// Anything Save would write.
  bool get dirty => hasEntry || bleedingChanged;

  bool get canSave => dirty && !recording && !saving;

  // ---- dictation ------------------------------------------------------------------------------

  String _prefix = '';
  bool _autoStarted = false;
  bool _wasRecording = false;
  late bool _wasSupported;
  Timer? _tick;

  bool get voiceSupported => _dictation.supported;
  bool get recording => _dictation.recording;
  String get dictationError => _dictation.error;

  String _signpostFor = '';
  String? _signpost;

  /// The fixed 999 / 111 line when her words look urgent (null otherwise). Never stored.
  String? get signpost {
    if (words != _signpostFor) {
      _signpostFor = words;
      _signpost = urgentSignpost(words);
    }
    return _signpost;
  }

  void _onTranscript(String text) {
    words = _joinWords(_prefix, text);
    if (text.trim().isNotEmpty) usedVoice = true;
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
    // The first on-device check finished after the page opened: "Speak" can start now.
    if (voiceSupported && !_wasSupported) {
      _wasSupported = true;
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
    startRecording();
  }

  void startRecording() {
    _prefix = words.trim();
    _dictation.clearError();
    unawaited(_dictation.start());
  }

  /// The mic: tap to start, tap to stop (never press-and-hold).
  void toggleMic() {
    if (recording) {
      unawaited(_dictation.stop());
    } else {
      startRecording();
    }
  }

  /// The page went away (closed from here or elsewhere): stop listening.
  void cancelDictation() => unawaited(_dictation.cancel());

  // ---- editing --------------------------------------------------------------------------------

  /// What her record holds for [date] now.
  void _readDay() {
    final existing = _records.records.periodDay
        .where((r) => r.data.date == date)
        .firstOrNull
        ?.data;
    _savedBleed = dayBleedOf(existing);
    _savedFlow = dayFlowOf(existing);
    _savedNote = existing?.note.trim() ?? '';
  }

  void toggleChoosingDate() {
    choosingDate = !choosingDate;
    notify();
  }

  /// Another day. What she has entered stays; the bleeding answer shows that day's own, unless she has
  /// already chosen one here.
  void chooseDate(String key) {
    date = key;
    choosingDate = false;
    _readDay();
    if (!_bleedTouched) {
      bleed = _savedBleed;
      flow = _savedFlow;
    }
    notify();
  }

  void setPain(int? n) {
    pain = n;
    notify();
  }

  void setZones(List<String> next) {
    zones = next;
    notify();
  }

  void setImpacts(List<String> next) {
    impacts = next;
    notify();
  }

  void toggleWhere() {
    whereOpen = !whereOpen;
    notify();
  }

  void toggleStopped() {
    stoppedOpen = !stoppedOpen;
    notify();
  }

  /// [value] is [logBleedBleeding], [logBleedSpotting], or null for neither.
  void setBleed(String? value) {
    bleed = switch (value) {
      logBleedBleeding => DayBleed.bleeding,
      logBleedSpotting => DayBleed.spotting,
      _ => DayBleed.none,
    };
    // Spotting is not a flow level, and "neither" has none.
    if (bleed != DayBleed.bleeding) flow = null;
    _bleedTouched = true;
    notify();
  }

  void setFlow(String? next) {
    flow = next;
    _bleedTouched = true;
    notify();
  }

  void setWords(String next) {
    words = next;
    notify();
  }

  // ---- closing --------------------------------------------------------------------------------

  void close() {
    unawaited(_dictation.cancel());
    _capture.closeCapture();
  }

  /// X, back, scrim, swipe. With something entered: ask "Keep this?" first; X on that card = keep editing.
  void requestClose() {
    if (saving) return;
    if (confirmClose) {
      confirmClose = false;
      notify();
      return;
    }
    if (dirty) {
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

  // ---- saving ---------------------------------------------------------------------------------

  /// The entry Save writes, or null when she entered only bleeding.
  SymptomData? _entry() {
    if (!hasEntry) return null;
    final text = words.trim();
    final n = pain;
    final zones = _zonesToSave;
    final impacts = _impactsToSave;
    if (n != null && text.isEmpty && zones.isEmpty && impacts.isEmpty) {
      // One number is a complete entry: exactly what Today's slider wrote.
      return SymptomData(
        date: date,
        words: '',
        where: '',
        typical: null,
        worst: n,
        score: n,
        duration: '',
        stopped: null,
        stoppedWords: '',
        source: 'quick',
        createdAt: noteStamp(date),
      );
    }
    final draft = Draft(
      date: date,
      words: text,
      zones: zones,
      worst: n,
      impacts: impacts,
    );
    // Only empty fields, only from words she actually used ("8 out of 10", "since Tuesday").
    final p = prefillFrom(text);
    final a = answeredOf(draft);
    final filled = draft.copyWith(
      zones: !a.where && p.zones != null ? p.zones : null,
      when: p.when,
      duration: p.duration,
      tried: p.tried,
      impacts: !a.impact && p.impacts != null ? p.impacts : null,
      worst: !a.strength && p.worst != null ? p.worst : null,
    );
    return toSymptom(filled, usedVoice ? 'voice' : 'typed', options.tag);
  }

  /// Saves the day. On success the page closes and, once it is out of the way, a chip flies to the Report tab
  /// (when a pain number was saved). On failure [saveError] holds [failedMessage] and what she entered stays.
  Future<LogSaved?> save({required String failedMessage}) async {
    if (saving || !dirty) return null;
    if (recording) unawaited(_dictation.cancel());
    saving = true;
    saveError = '';
    notify();
    try {
      DayBleed? changedTo;
      if (bleedingChanged) {
        final plan = planBleedingDay(
          _records.records.periodDay,
          date,
          bleed,
          flow: flow,
        );
        if (plan.save.isNotEmpty) await _records.savePeriodDays(plan.save);
        for (final d in plan.remove) {
          await _records.deletePeriodDay(d);
        }
        changedTo = bleed;
        // It is on her record now: if the entry below fails, trying again does not write the day twice.
        _readDay();
      }
      final entry = _entry();
      var pending = false;
      if (entry != null) {
        final rec = await _records.create(RecordKind.symptom, entry);
        pending = rec.pending;
      }
      if (changedTo != null && changedTo != DayBleed.none) {
        pending =
            pending ||
            _records.records.periodDay.any(
              (r) => r.data.date == date && r.pending,
            );
      }
      final value = entry == null ? null : worstOf(entry);
      final saved = (
        date: date,
        entry: entry != null,
        pain: value,
        bleeding: changedTo,
        pending: pending,
        hard: (value ?? 0) >= hardDayFrom,
      );
      _capture.closeCapture();
      if (value != null) {
        // The save moment: once the page is out of the way, a chip flies to the Report tab.
        Timer(
          const Duration(milliseconds: 440),
          () => _saveMoment.entryLanded(value: value),
        );
      }
      return saved;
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
