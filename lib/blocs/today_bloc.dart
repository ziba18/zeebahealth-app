// Page bloc of Today (GetIt factory, provided by TodayScreen). Port of the state in
// rn_legacy/app/(tabs)/today/index.tsx and of the check-in card (CheckInCard in
// rn_legacy/components/zeeba/capture/TodayCards.tsx).
//
// Today is built around ONE obvious action: the check-in. One number is a complete entry (a `source: 'quick'`
// symptom with `worst` and NO words). After it, "Done for today". Counts only go up ("N days on your record");
// a gap is never counted against her (no streaks).
import 'package:zeeba_shared/zeeba_shared.dart';

import 'add_appointment_bloc.dart' show nextAppointment;
import 'records_bloc.dart';
import 'save_moment_bloc.dart';
import 'user_bloc.dart';

/// What a successful check-in saved (the view shows the toast and fires the haptic).
typedef CheckInSaved = ({int value, bool pending, bool hard});

class TodayBloc extends BaseBloc {
  TodayBloc(super.dataManager, this._records, this._user, this._saveMoment) {
    _records.addListener(_onRecords);
    _user.addListener(_onUser);
    _derive();
  }

  final RecordsBloc _records;
  final UserBloc _user;
  final SaveMomentBloc _saveMoment;

  // ---- derived from her records (cached until they change) ----

  /// Every day with anything on the record, oldest first.
  List<DayOnRecord> days = const [];

  /// Today's notes, oldest first.
  List<Rec<SymptomData>> todays = const [];

  /// Today's bleeding as her record holds it, and how heavy (null = not said). For Today's log card.
  DayBleed bleedToday = DayBleed.none;
  String? flowToday;

  bool loggedToday = false;

  /// One of today's entries is an 8 or worse (Wren and the line under it get warmer; never confetti).
  bool hardToday = false;

  /// Days since the last day on the record (0 when nothing is on it).
  int away = 0;

  /// Loaded, and nothing on the record yet.
  bool firstRun = false;

  String? name;

  /// Her next appointment (today or later, exact dates only), for the Reach card.
  Rec<AppointmentData>? nextAppt;

  /// Notes ready for the doctor.
  int notes = 0;

  String get loadError => _records.error;
  String? get loadedFor => _records.loadedFor;
  bool get recordsLoading => _records.loading;
  String? get userId => _user.user?.id;

  // ---- the check-in card ----

  /// The number she is choosing (nothing pre-selected). Non-null = she is choosing (Wren leans in to listen).
  int? value;
  bool saving = false;
  String error = '';

  /// "Add another number" after today is already on the record.
  bool adding = false;

  /// "Done for today": today is on the record and she is not adding another number.
  bool get done => todays.isNotEmpty && !adding;

  // ---- the bleeding sheet ----
  bool bleeding = false;

  // Records only change on load / save / edit, so deriving on every change is cheap and never per frame.
  void _onRecords() {
    _derive();
    notify();
  }

  void _onUser() {
    final n = _user.profile?.displayName;
    if (n == name) return;
    name = n;
    notify();
  }

  void _derive() {
    final b = _records.records;
    name = _user.profile?.displayName;
    final today = todayKey();
    days = daysOnRecord(b.symptom, b.periodDay);
    final list = b.symptom.where((r) => r.data.date == today).toList()
      ..sort(compareNotesNewestFirst);
    todays = list.reversed.toList();
    final bleedDay = b.periodDay
        .where((r) => r.data.date == today)
        .firstOrNull
        ?.data;
    bleedToday = dayBleedOf(bleedDay);
    flowToday = dayFlowOf(bleedDay);
    // A day with only bleeding on it is a logged day too.
    loggedToday = todays.isNotEmpty || bleedToday != DayBleed.none;
    hardToday = todays.any((r) => (peakOf(r.data) ?? 0) >= hardDayFrom);
    firstRun = _records.loadedFor != null && days.isEmpty;
    away = days.isEmpty ? 0 : diffDays(days.last.date, today);
    nextAppt = nextAppointment(b.appointment);
    notes = noteCount(b.symptom);
  }

  void setValue(int? n) {
    value = n;
    notify();
  }

  void startAdding() {
    adding = true;
    notify();
  }

  void cancelAdding() {
    value = null;
    adding = false;
    notify();
  }

  void openBleeding() {
    bleeding = true;
    notify();
  }

  void closeBleeding() {
    bleeding = false;
    notify();
  }

  /// Retry after a failed first load.
  void retry() {
    final id = userId;
    if (id != null) _records.load(id);
  }

  /// Saves the chosen number as today's quick entry. [from] is where the number is on screen (the chip flies
  /// from it to the Doctor tab). Returns what was saved, or null (nothing chosen, already saving, or failed:
  /// [error] then holds the RN copy, passed in as [failedMessage]).
  Future<CheckInSaved?> log({
    TourRect? from,
    required String failedMessage,
  }) async {
    final v = value;
    if (v == null || saving) return null;
    saving = true;
    error = '';
    notify();
    try {
      final saved = await _records.create(
        RecordKind.symptom,
        SymptomData(
          date: todayKey(),
          words: '',
          where: '',
          typical: null,
          worst: v,
          score: v,
          duration: '',
          stopped: null,
          stoppedWords: '',
          source: 'quick',
          createdAt: noteStamp(todayKey()),
        ),
      );
      final hard = v >= hardDayFrom;
      _saveMoment.entryLanded(from: from, value: v);
      value = null;
      adding = false;
      return (value: v, pending: saved.pending, hard: hard);
    } catch (_) {
      error = failedMessage;
      return null;
    } finally {
      saving = false;
      notify();
    }
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    _user.removeListener(_onUser);
    super.dispose();
  }
}
