// One opening of the log pages (GetIt factory with the frozen CaptureOptions; LogSheet makes a fresh one each time
// it opens). The ONE place a day's entry is made, whichever button she came from (18 Dec 2026, owner: "I hate the
// bleeding log and today log … reconstruct the whole thing"). Before it: a slider on Today, a five-step note
// sheet, a bleeding sheet with a status question, and an Add sheet of eight tiles that led to them.
//
//   Pain      one number, 0 to 10. With it: where it is, and what it stopped (both optional).
//   Bleeding  bleeding or spotting, and how heavy. She is never asked "started / still going / ended": that is
//             worked out from the days beside it (shared planBleedingDay), as Flo and Clue do.
//   Note      her own words, typed or spoken. With it or with pain: how long it has been going on (optional).
//   One Save.
//
// The pages are Juno's (see the note at the top of views/components/log/log_sheet.dart): what to log, how
// strong, which day, anything to add ([LogStep]). She ticks what she is logging on the first page; a page that
// has nothing to ask about what she ticked is left out, and the count ("2 of 4") says how many there are.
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
import 'path_bloc.dart';
import 'records_bloc.dart';
import 'save_moment_bloc.dart';

/// How heavy, as offered on the log page. ('None' is an older answer: it reads as "not said".)
const logFlows = <String>['Light', 'Medium', 'Heavy'];

/// The two answers of the bleeding question, as chip values.
const logBleedBleeding = 'bleeding';
const logBleedSpotting = 'spotting';

/// The pages of the log, in order.
enum LogStep {
  /// What to log: pain, bleeding, a note; or one of the longer forms.
  pick,

  /// How strong the pain is; how heavy the bleeding.
  rate,

  /// Which day; how long it has been going on; for pain above 0, where it is and what it stopped.
  when,

  /// Her own words. Save is here.
  more,
}

/// What a successful save did (the view fires the haptic and shows the toast).
typedef LogSaved = ({
  /// The day it was saved for.
  String date,

  /// An entry (a number, a note, or both) or her daily answers were written.
  bool entry,

  /// Only her daily answers were written: they stay on this phone, so "your record" would not be true.
  bool phoneOnly,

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
    this._path,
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
    _startWhereAsked();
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

  /// Her path: the other things she tracks each day (null in tests that are not about them).
  final PathBloc? _path;

  /// The options the page was opened with (frozen for this opening).
  final CaptureOptions options;
  late final DictationController _dictation;

  // ---- the day --------------------------------------------------------------------------------

  /// The day this entry is for.
  late String date;

  /// The calendar for an older day is open.
  bool choosingDate = false;

  bool get isToday => date == todayKey();

  // ---- the pages ------------------------------------------------------------------------------

  /// The page showing.
  LogStep step = LogStep.pick;

  /// The last move was to a later page (it comes in from the right) or back to an earlier one.
  bool forward = true;

  /// She ticked Pain on the first page.
  bool pickPain = false;

  /// She ticked Note on the first page.
  bool _pickNote = false;

  /// She ticked Bleeding on the first page (or came from a button that is about bleeding).
  bool _pickBleed = false;

  /// She has ticked, chosen or written something herself in this opening. What a button chose for her on
  /// the way in (the tracker's "Log this day" opens with Bleeding ticked) is not hers yet.
  bool _acted = false;

  /// Bleeding is ticked: she is logging it now, or changing what her record holds for this day. Bleeding that
  /// is already on her record is NOT ticked when the pages open (19 Dec 2026, a tester: ticked, a note logged
  /// later the same day was asked how heavy the bleeding was all over again).
  bool get pickBleed => _pickBleed;

  /// Note is ticked: she asked for one, or there are words already.
  bool get pickNote => _pickNote || words.trim().isNotEmpty;

  /// "How you've been" is ticked: the things she tracks beside pain and bleeding (22 Dec 2026).
  bool pickPath = false;

  /// What that card asks about (tracker ids, in her order). Empty: there is no card.
  List<String> get tracks => _path?.tracks ?? const [];

  /// Her answers for this day, tracker id → 0 to 3.
  Map<String, int> levels = const {};
  Map<String, int> _savedLevels = const {};
  bool _levelsTouched = false;

  /// The answers that differ from what is saved for this day (null = taken off).
  Map<String, int?> get _levelChanges => {
    for (final id in {...levels.keys, ..._savedLevels.keys})
      if (levels[id] != _savedLevels[id]) id: levels[id],
  };
  bool get levelsChanged => _levelChanges.isNotEmpty;

  /// This day already has answers.
  bool get hadLevels => tracks.any(_savedLevels.containsKey);

  bool get anyPicked => pickPain || pickBleed || pickPath || pickNote;

  /// The pages of this log: the first, then only those with something to ask about what she ticked. Save is
  /// on the last of them. With nothing ticked yet the count is the full four. (19 Dec 2026, two testers:
  /// bleeding alone walked four pages, one holding only the day and one a note she had not asked for. Now it
  /// is two: what to log, how heavy.)
  List<LogStep> get steps => [
    LogStep.pick,
    // How strong, how heavy. Nothing to rate for a note alone.
    if (pickPain || pickBleed || pickPath || !anyPicked) LogStep.rate,
    // About the pain itself: how long, where, what it stopped. 0 is her saying "no pain": there is nothing
    // more to ask about it.
    if ((pickPain && pain != 0) || !anyPicked) LogStep.when,
    // Her words: the last page of a pain log (Juno's four end on "Anything else?"), or the note she ticked.
    if (pickPain || pickNote || !anyPicked) LogStep.more,
  ];

  /// "2" of "2 of 4".
  int get stepNumber => steps.indexOf(step) + 1;

  /// Save is on this page.
  bool get isLastStep => steps.last == step;

  /// "Save now", beside Continue: she has given a number, and the pages after this one are all optional. Not while a
  /// note she ticked is still empty. (26 Dec 2026: a pain number took seven taps.)
  bool get canSaveNow =>
      !isLastStep &&
      step != LogStep.pick &&
      pickPain &&
      pain != null &&
      canSave &&
      !(pickNote && words.trim().isEmpty);

  /// All she is doing is taking this day's saved bleeding off ("No bleeding this day", on the page that asks
  /// how heavy).
  bool get onlyRemovesBleeding =>
      removesBleeding && !pickPain && !pickPath && !pickNote;

  /// The button at the bottom of the page is on.
  bool get canContinue {
    if (isLastStep) return canSave;
    return switch (step) {
      LogStep.pick => anyPicked,
      // A number is asked for once she has said she is logging pain; how heavy the bleeding is stays
      // optional.
      LogStep.rate => !pickPain || pain != null,
      LogStep.when || LogStep.more => true,
    };
  }

  /// One of the small sheets is up (the day, how long, where, what it stopped).
  bool get smallSheetOpen =>
      choosingDate || sinceOpen || whereOpen || stoppedOpen || howLongOpen;

  void _closeSmallSheets() {
    choosingDate = false;
    sinceOpen = false;
    whereOpen = false;
    stoppedOpen = false;
    howLongOpen = false;
  }

  /// Puts away whichever small sheet is up.
  void closeSmallSheets() {
    if (!smallSheetOpen) return;
    _closeSmallSheets();
    notify();
  }

  /// To the next page.
  void next() {
    if (!canContinue || isLastStep || saving) return;
    final route = steps;
    final i = route.indexOf(step);
    if (i < 0 || i + 1 >= route.length) return;
    step = route[i + 1];
    forward = true;
    _closeSmallSheets();
    notify();
  }

  /// To the page before. False on the first page (there is none).
  bool back() {
    if (saving) return true;
    final route = steps;
    final i = route.indexOf(step);
    if (i <= 0) return false;
    if (recording) unawaited(_dictation.stop());
    step = route[i - 1];
    forward = false;
    _closeSmallSheets();
    notify();
    return true;
  }

  void togglePain() {
    pickPain = !pickPain;
    // Unticked: the number goes with it (where it is and what it stopped are only saved with a number).
    if (!pickPain) setPain(null);
    _acted = true;
    notify();
  }

  /// Ticked: she is logging bleeding for this day, or, on a day that already has it, changing it (the next
  /// page shows what her record holds, and the way to take it off). Unticked: the day's bleeding is left as
  /// her record holds it.
  void toggleBleed() {
    if (_pickBleed) {
      _pickBleed = false;
      since = null;
      bleed = _savedBleed;
      flow = _savedFlow;
      _bleedTouched = false;
    } else {
      _pickBleed = true;
      if (_savedBleed == DayBleed.none) {
        bleed = DayBleed.bleeding;
        flow = null;
      }
    }
    _acted = true;
    notify();
  }

  /// Unticked: what is saved for the day stays as it is.
  void togglePath() {
    pickPath = !pickPath;
    if (!pickPath) {
      levels = _savedLevels;
      _levelsTouched = false;
    }
    _acted = true;
    notify();
  }

  /// One of the four answers; null takes it off again.
  void setLevel(String id, int? level) {
    levels = {
      for (final e in levels.entries)
        if (e.key != id) e.key: e.value,
      id: ?level,
    };
    pickPath = true;
    _levelsTouched = true;
    _acted = true;
    notify();
  }

  /// Unticked: her words go with it.
  void toggleNote() {
    if (pickNote) {
      if (recording) unawaited(_dictation.cancel());
      _pickNote = false;
      words = '';
      usedVoice = false;
    } else {
      _pickNote = true;
    }
    _acted = true;
    notify();
  }

  /// Opens on the page the button she pressed was about ([CaptureOptions.start]), or on the note when she
  /// came with words or to speak.
  void _startWhereAsked() {
    switch (options.start) {
      case LogStart.pain:
        pickPain = true;
        step = LogStep.rate;
      case LogStart.bleeding:
        // Straight to "How heavy". On a day that already has bleeding, what her record holds is there to
        // change, with the way to take it off under it.
        _pickBleed = true;
        if (_savedBleed == DayBleed.none) bleed = DayBleed.bleeding;
        step = LogStep.rate;
      case LogStart.path:
        if (tracks.isEmpty) return;
        pickPath = true;
        step = LogStep.rate;
      case LogStart.note:
        _pickNote = true;
        step = LogStep.more;
      case null:
        if (words.trim().isNotEmpty || options.startRecording) {
          _pickNote = true;
          step = LogStep.more;
        }
    }
  }

  // ---- pain -----------------------------------------------------------------------------------

  /// The number she chose; null = she gave none.
  int? pain;
  List<String> zones = const [];
  List<String> impacts = const [];

  /// The body picture is open.
  bool whereOpen = false;

  /// The answers to "Did it stop you doing anything?" are open.
  bool stoppedOpen = false;

  /// "How long": her words for how long it has been going on ("Since Tuesday"); '' = not said. Saved on the
  /// entry (`duration`), as the saved note's "How long" is.
  String howLong = '';

  /// The "How long" box is open.
  bool howLongOpen = false;

  // ---- bleeding -------------------------------------------------------------------------------

  /// Her choice for this day. Opens as what her record already holds for it.
  DayBleed bleed = DayBleed.none;

  /// How heavy (one of [logFlows]); null = not said. Only with [DayBleed.bleeding].
  String? flow;

  DayBleed _savedBleed = DayBleed.none;
  String? _savedFlow;
  String _savedNote = '';

  /// She answered about the bleeding herself: how heavy, spotting, or none this day (so choosing another day
  /// keeps her answer). A tick alone is not an answer: it starts from what the chosen day's record holds.
  bool _bleedTouched = false;

  /// What her record holds for this day's bleeding: [logBleedSpotting], one of [logFlows], or
  /// [logBleedBleeding] when how heavy was not said. Null when it holds none.
  String? get savedHeaviness => switch (_savedBleed) {
    DayBleed.spotting => logBleedSpotting,
    DayBleed.bleeding => _savedFlow ?? logBleedBleeding,
    DayBleed.none => null,
  };

  /// The first day of this bleeding, when it began before [date]: the days between are saved with it. Null = not
  /// asked for. (Flo's and Clue's "period started on", 26 Dec 2026: five days of a period were five logs.)
  String? since;

  /// The calendar for [since] is open.
  bool sinceOpen = false;

  /// How far back that calendar goes.
  static const sinceReach = 20;

  /// The days Save will add before [date].
  List<String> get sinceDays => since == null || bleed == DayBleed.none
      ? const []
      : bleedingDaysToFill(_records.records.periodDay, since!, date);

  /// Asked only while the day before has no bleeding on her record: otherwise the start is known.
  bool get asksSince =>
      pickBleed &&
      bleed != DayBleed.none &&
      (since != null ||
          bleedingDaysToFill(
            _records.records.periodDay,
            addDays(date, -1),
            date,
          ).isNotEmpty);

  void toggleSince() {
    sinceOpen = !sinceOpen;
    notify();
  }

  /// [date] itself: it began that day, so there is nothing to add.
  void setSince(String key) {
    since = key.compareTo(date) < 0 ? key : null;
    sinceOpen = false;
    _acted = true;
    notify();
  }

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

  /// The day's bleeding is on her record and she has not changed it: there is nothing new about it to save.
  bool get bleedingAsSaved => hadBleeding && !bleedingChanged;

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

  /// "How long" is asked on the page about the pain (a number above 0), and saved on that entry. By itself
  /// it is not an entry: pain needs a number. A note says it in her own words; the saved entry's page has a
  /// "How long" row for one added later.
  bool get asksHowLong => pickPain && asksAboutPain;
  String get _howLongToSave => asksHowLong ? howLong.trim() : '';

  /// There is something to write as an entry: a number, where, what it stopped, or words.
  bool get hasEntry =>
      pain != null ||
      _zonesToSave.isNotEmpty ||
      _impactsToSave.isNotEmpty ||
      words.trim().isNotEmpty;

  /// Anything Save would write.
  bool get dirty =>
      hasEntry || bleedingChanged || sinceDays.isNotEmpty || levelsChanged;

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
    _savedLevels = _path?.day(date) ?? const {};
    if (!_levelsTouched) levels = _savedLevels;
  }

  void toggleChoosingDate() {
    choosingDate = !choosingDate;
    notify();
  }

  /// Another day (the pill on the first page). What she has entered stays. Bleeding shows that day's own:
  /// what its record holds, or, ticked on a day with none, bleeding with how heavy not said. An answer she
  /// has already given here is kept.
  void chooseDate(String key) {
    date = key;
    since = null;
    choosingDate = false;
    _readDay();
    if (!_bleedTouched) {
      if (_pickBleed && _savedBleed == DayBleed.none) {
        bleed = DayBleed.bleeding;
        flow = null;
      } else {
        bleed = _savedBleed;
        flow = _savedFlow;
      }
    }
    notify();
  }

  /// The last pain she logged before this one, on [date] or earlier: its number and where it was. Null when there is
  /// none, or it was a 0. (Verity's "Use last pain log", 26 Dec 2026.) What it stopped is not offered: that is a
  /// different answer every day, and it goes to her doctor as evidence.
  ({int pain, List<String> zones})? get lastPain {
    Rec<SymptomData>? last;
    for (final r in _records.records.symptom) {
      if ((worstOf(r.data) ?? 0) <= 0 || r.data.date.compareTo(date) > 0) {
        continue;
      }
      if (last == null || compareNotesNewestFirst(r, last) < 0) last = r;
    }
    return last == null
        ? null
        : (
            pain: worstOf(last.data)!.round(),
            zones: last.data.zones ?? const [],
          );
  }

  /// The places came from [useLastPain], not from her on the page about the pain.
  bool _zonesFromLast = false;
  bool get asLastPain => _zonesFromLast && pain == lastPain?.pain;

  /// The same number and places as last time; pressed again, both are taken off.
  void useLastPain() {
    final last = lastPain;
    if (last == null) return;
    final off = asLastPain;
    pain = off ? null : last.pain;
    zones = off ? const [] : last.zones;
    _zonesFromLast = !off;
    _acted = true;
    notify();
  }

  void setPain(int? n) {
    pain = n;
    // Another number is not "the same as last time" any more: the places she has not seen go too.
    if (_zonesFromLast && n != lastPain?.pain) {
      zones = const [];
      _zonesFromLast = false;
    }
    _acted = true;
    notify();
  }

  void setZones(List<String> next) {
    zones = next;
    _zonesFromLast = false;
    _acted = true;
    notify();
  }

  void setImpacts(List<String> next) {
    impacts = next;
    _acted = true;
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

  void toggleHowLong() {
    howLongOpen = !howLongOpen;
    notify();
  }

  void setHowLong(String next) {
    howLong = next;
    _acted = true;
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
    // "Neither" on a day that has bleeding is still about bleeding: it takes it off.
    _pickBleed = bleed != DayBleed.none || hadBleeding;
    _bleedTouched = true;
    _acted = true;
    notify();
  }

  void setFlow(String? next) {
    flow = next;
    _pickBleed = true;
    _bleedTouched = true;
    _acted = true;
    notify();
  }

  /// Puts back what her record holds for the day ("No bleeding this day" unticked again).
  void restoreBleeding() {
    bleed = _savedBleed;
    flow = _savedFlow;
    _bleedTouched = false;
    _acted = true;
    notify();
  }

  /// The one answer of the bleeding card: [logBleedSpotting], one of [logFlows], or null for bleeding whose
  /// heaviness she has not said.
  String? get heaviness => switch (bleed) {
    DayBleed.spotting => logBleedSpotting,
    DayBleed.bleeding => flow,
    DayBleed.none => null,
  };

  void setHeaviness(String? value) {
    if (value == logBleedSpotting) {
      bleed = DayBleed.spotting;
      flow = null;
    } else {
      bleed = DayBleed.bleeding;
      flow = value;
    }
    _pickBleed = true;
    _bleedTouched = true;
    _acted = true;
    notify();
  }

  void setWords(String next) {
    words = next;
    _acted = true;
    notify();
  }

  // ---- closing --------------------------------------------------------------------------------

  void close() {
    unawaited(_dictation.cancel());
    _capture.closeCapture();
  }

  /// "Something else" on the first page: these pages step aside for that record's own form, exactly as she
  /// left them. Nothing is saved (the one Save is the only thing that writes her record) and nothing is
  /// thrown away: [CaptureBloc.resumeCapture] brings them back.
  void setAside() {
    if (saving) return;
    if (recording) unawaited(_dictation.stop());
    _closeSmallSheets();
    confirmClose = false;
    _capture.suspendCapture();
  }

  /// Something of hers is on these pages: what she ticked, chose or wrote in this opening, or the words she
  /// came in with. A form opened from "Something else" brings the pages back after it is saved while this is
  /// true, so a tick is still there for her to go on from. What a button chose for her on the way in is not
  /// hers yet; neither is a tick on bleeding her record already holds, with nothing about it changed.
  bool get holdsHers =>
      (_acted && (pickPain || _pickNote || dirty)) || words.trim().isNotEmpty;

  /// Closing asks first when something she ENTERED would be lost: a pain number, an answer about the
  /// bleeding, how long, where, what it stopped, or words (those she came in with too). A tick alone is not
  /// asked about: one tap puts it back. (Found by the test agents on 19 Dec 2026, a round at a time: the
  /// tracker's "Log this day" asked "Leave without saving?" before anything had been entered; so did a tick
  /// on bleeding her record already held; so did a tick on Note with nothing written.)
  bool get asksBeforeClosing =>
      words.trim().isNotEmpty ||
      (_acted &&
          (pain != null ||
              (_bleedTouched && bleedingChanged) ||
              sinceDays.isNotEmpty ||
              (_levelsTouched && levelsChanged) ||
              zones.isNotEmpty ||
              impacts.isNotEmpty ||
              howLong.trim().isNotEmpty));

  /// The close button, and the phone's Back on the first page. With something she entered on the pages: ask
  /// first (the small "Leave without saving?" sheet); asked again while that is up = keep editing.
  void requestClose() {
    if (saving) return;
    if (confirmClose) {
      confirmClose = false;
      notify();
      return;
    }
    if (asksBeforeClosing) {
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
    final long = _howLongToSave;
    if (n != null &&
        text.isEmpty &&
        zones.isEmpty &&
        impacts.isEmpty &&
        long.isEmpty) {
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
      duration: long,
    );
    // Only empty fields, only from words she actually used ("8 out of 10", "since Tuesday").
    final p = prefillFrom(text);
    final a = answeredOf(draft);
    final filled = draft.copyWith(
      zones: !a.where && p.zones != null ? p.zones : null,
      when: p.when,
      // What she typed under "How long" stands; her words fill it only when she left it empty.
      duration: long.isEmpty ? p.duration : null,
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
      if (bleedingChanged || sinceDays.isNotEmpty) {
        final plan = sinceDays.isEmpty
            ? planBleedingDay(
                _records.records.periodDay,
                date,
                bleed,
                flow: flow,
              )
            : planBleedingSince(
                _records.records.periodDay,
                since!,
                date,
                bleed,
                flow: flow,
              );
        if (plan.save.isNotEmpty) await _records.savePeriodDays(plan.save);
        for (final d in plan.remove) {
          await _records.deletePeriodDay(d);
        }
        changedTo = bleed;
        since = null;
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
      // Kept on this phone, so it cannot fail; last, once the rest is on her record.
      final answered = levelsChanged;
      if (answered) _path?.setDay(date, _levelChanges);
      final value = entry == null ? null : worstOf(entry);
      final saved = (
        date: date,
        entry: entry != null || answered,
        phoneOnly: answered && entry == null && changedTo == null,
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
