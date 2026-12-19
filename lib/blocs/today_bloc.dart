// Page bloc of Today (GetIt factory, provided by TodayScreen): what Today shows, worked out from her records.
// Logging is not here any more (18 Dec 2026): the slider with its own Save is gone, and the log page
// (blocs/log_bloc.dart, components/log/) is the one place a day is added to.
//
// Counts only go up ("N days on your record"); a gap is never counted against her (no streaks).
import 'package:zeeba_shared/zeeba_shared.dart';

import 'add_appointment_bloc.dart' show nextAppointment;
import 'records_bloc.dart';
import 'user_bloc.dart';

class TodayBloc extends BaseBloc {
  TodayBloc(super.dataManager, this._records, this._user) {
    _records.addListener(_onRecords);
    _user.addListener(_onUser);
    _derive();
  }

  final RecordsBloc _records;
  final UserBloc _user;

  // ---- derived from her records (cached until they change) ----

  /// Every day with anything on the record, oldest first.
  List<DayOnRecord> days = const [];

  /// Today's notes, oldest first.
  List<Rec<SymptomData>> todays = const [];

  /// Today's bleeding as her record holds it, and how heavy (null = not said). For Today's log card.
  DayBleed bleedToday = DayBleed.none;
  String? flowToday;

  /// A medicine she started today or a result dated today (exact dates only), newest first: they are on
  /// Today's list too, so what she just logged is there to see. An appointment is not: "At a glance" under
  /// the list already shows her next appointment, today's included.
  List<FeedItem> othersToday = const [];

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
    othersToday = [
      for (final i in itemsOnDay(buildFeed(b), today))
        if (i is MedicineItem || i is HistoryItem) i,
    ];
    // A day with only bleeding on it is a logged day too.
    loggedToday = todays.isNotEmpty || bleedToday != DayBleed.none;
    hardToday = todays.any((r) => (peakOf(r.data) ?? 0) >= hardDayFrom);
    firstRun = _records.loadedFor != null && days.isEmpty;
    away = days.isEmpty ? 0 : diffDays(days.last.date, today);
    nextAppt = nextAppointment(b.appointment);
    notes = noteCount(b.symptom);
  }

  /// Retry after a failed first load.
  void retry() {
    final id = userId;
    if (id != null) _records.load(id);
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    _user.removeListener(_onUser);
    super.dispose();
  }
}
