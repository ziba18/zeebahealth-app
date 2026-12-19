// Page bloc for the Records tab: the list (every entry, newest first, grouped by how long ago, with search)
// and the calendar (month + DaySheet) behind the header button. Charts are not here: they are the Charts tab.
// The feed, the list groups and the calendar marks are derived from RecordsBloc and cached here until the
// records (or the search / month) change; never rebuilt on every frame.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'period_tool_bloc.dart';
import 'records_bloc.dart';
import 'user_bloc.dart';

/// Records view choices remembered for the session (not persisted): the list or the calendar, and the search.
/// One instance for the app's life (a GetIt lazy singleton), read by each new TimelineBloc.
class TimelineSession {
  TimelineMode mode = defaultTimelineMode;

  /// What she typed in the search box ('' = no search).
  String query = '';
}

enum DayBleeding { bleeding, spotting, noneFlow }

/// What the calendar draws (9 Dec 2026): everything, or one layer at a time so a month of bleeding, of pain
/// numbers or of notes can be read on its own. It only hides drawing: every day still opens in full.
///
/// `cycle` (only offered while the period tracker is on): her logged bleeding plus the day of her cycle, counted
/// from each period start she logged up to the day before the next one (or today). A count of her own days:
/// nothing is drawn after today, so it never shows a next period.
enum CalendarShow { all, bleeding, pain, notes, cycle }

/// What the month grid draws on one day (logged states only, never predictions).
class DayMark {
  DayMark({
    this.bleeding,
    this.notes = 0,
    this.worst,
    this.hasEntries = false,
    this.cycleDay,
    this.flow,
    this.params = const [],
  });
  DayBleeding? bleeding;

  /// How heavy she said it was: shades the clay. Only the period tracker sets it.
  String? flow;

  /// What else is on the day, drawn as small ticks under it. Only the period tracker sets it.
  List<CycleParam> params;

  /// Symptom notes that day (from noteCount).
  int notes;

  /// Highest 0-10 strength noted that day: tints the day's disc on the ramp (the number is also in the spoken label).
  num? worst;

  /// Anything at all on the day (incl. appointments) — future days are only tappable if true.
  bool hasEntries;

  /// Days since the first day of the period she logged before this day, counting that day as 1. Only set on the
  /// calendar's Cycle layer; null before her first logged period and on any day after today.
  int? cycleDay;
}

/// The month summary sentence parts ("Notes on 3 days this month." …).
typedef MonthCounts = ({int noteDays, int bleedingDays, int spottingDays});

class TimelineBloc extends BaseBloc {
  TimelineBloc(
    super.dataManager,
    this._records,
    this._user,
    this._tool,
    this._session,
  ) {
    final t = parseKey(todayKey());
    monthYear = t.y;
    month0 = t.m0;
    _records.addListener(_onRecords);
    _tool.addListener(_onTool);
  }

  final RecordsBloc _records;
  final UserBloc _user;
  final PeriodToolBloc _tool;
  final TimelineSession _session;

  // ---- session choices -------------------------------------------------------------------------

  TimelineMode get mode => _session.mode;

  void setMode(TimelineMode m) {
    if (m == _session.mode) return;
    _session.mode = m;
    notify();
  }

  /// The header button: the calendar, and back to the list.
  void toggleCalendar() => setMode(
    mode == TimelineMode.month ? TimelineMode.list : TimelineMode.month,
  );

  /// She has come to Records from another tab: the list, from its newest entry, with no search left in the
  /// box, and the calendar back on this month for when she opens it. (The page is kept alive while she is on
  /// the other tabs. 19 Dec 2026, a tester: after logging an entry, Records opened on the calendar, on a
  /// month browsed to earlier, and the new entry was nowhere to be seen.)
  void startAfresh() {
    final t = parseKey(todayKey());
    final unchanged =
        _session.mode == TimelineMode.list &&
        _session.query.isEmpty &&
        monthYear == t.y &&
        month0 == t.m0 &&
        day == null;
    if (unchanged) return;
    _session
      ..mode = TimelineMode.list
      ..query = '';
    _groups = null;
    monthYear = t.y;
    month0 = t.m0;
    day = null;
    notify();
  }

  /// The search over the list: a date ("24 Sep", "24/09") or words from a record.
  String get query => _session.query;

  void setQuery(String q) {
    if (q == _session.query) return;
    _session.query = q;
    _groups = null;
    notify();
  }

  // ---- load state --------------------------------------------------------------------------------

  /// First load still running.
  bool get waiting => _records.loading && _records.loadedFor == null;

  /// A failed first load must not fall through to the empty states ("Add a note"): the record may be fine.
  bool get failed =>
      _records.error.isNotEmpty && _records.loadedFor == null && !waiting;
  String get loadError => _records.loadedFor == null ? _records.error : '';

  bool get periodToolOn => _tool.isOn;

  // ---- derived data ------------------------------------------------------------------------------

  Buckets? _src;
  List<FeedItem>? _feed;
  List<FeedGroup>? _groups;
  String? _groupsDay;
  Map<String, DayMark>? _marks;

  Buckets get _b => _records.records;

  void _onRecords() {
    if (!identical(_src, _b)) _invalidate();
    notify();
  }

  void _onTool() {
    if (!periodToolOn && calendarShow == CalendarShow.cycle) {
      calendarShow = CalendarShow.all;
      _shown = null;
    }
    notify();
  }

  void _invalidate() {
    _src = _b;
    _feed = null;
    _groups = null;
    _marks = null;
  }

  void _check() {
    if (!identical(_src, _b)) _invalidate();
  }

  List<Rec<SymptomData>> get symptoms => _b.symptom;

  List<FeedItem> get feed {
    _check();
    return _feed ??= buildFeed(
      Buckets(
        symptom: _b.symptom,
        periodDay: _b.periodDay,
        appointment: _b.appointment,
        medicine: _b.medicine,
        history: _b.history,
      ),
    );
  }

  /// The list: the feed (narrowed by the search), runs of bleeding days merged, grouped by how long ago
  /// (Today, Yesterday, Previous 7 days, Previous 30 days, then a month at a time). Rebuilt when the day changes,
  /// so a page left open overnight does not keep yesterday under "Today".
  List<FeedGroup> get groups {
    _check();
    final today = todayKey();
    if (_groupsDay != today) _groups = null;
    _groupsDay = today;
    return _groups ??= groupFeedByRecency(
      mergeBleedingRuns(searchFeed(feed, query)),
      today,
    );
  }

  // ---- calendar ----------------------------------------------------------------------------------

  late int monthYear;
  late int month0;

  /// Day sheet: the date key, or null when closed.
  String? day;

  void shiftMonth(int n) {
    final t = month0 + n;
    monthYear += (t / 12).floor();
    month0 = ((t % 12) + 12) % 12;
    notify();
  }

  void openDay(String key) {
    day = key;
    notify();
  }

  void closeDay() {
    day = null;
    notify();
  }

  /// That day's entries (DaySheet). Approximate-date records never land on a day.
  List<FeedItem> itemsOn(String day) => itemsOnDay(feed, day);

  Map<String, DayMark> get marks {
    _check();
    return _marks ??= _buildMarks();
  }

  CalendarShow calendarShow = CalendarShow.all;
  Map<String, DayMark>? _shown;

  void setCalendarShow(CalendarShow s) {
    if (s == calendarShow) return;
    calendarShow = s;
    _shown = null;
    notify();
  }

  /// [marks] with only the chosen layer left to draw. `hasEntries` is kept, so a day stays tappable and its
  /// spoken label (built from these) names only what is shown.
  Map<String, DayMark> get shownMarks {
    final all = marks;
    if (calendarShow == CalendarShow.all) return all;
    final today = todayKey();
    if (_shown != null && identical(_shownFrom, all) && _shownDay == today) {
      return _shown!;
    }
    _shownFrom = all;
    _shownDay = today;
    if (calendarShow == CalendarShow.cycle) return _shown = _cycleMarks(all);
    return _shown = {
      for (final e in all.entries)
        e.key: DayMark(
          bleeding: calendarShow == CalendarShow.bleeding
              ? e.value.bleeding
              : null,
          worst: calendarShow == CalendarShow.pain ? e.value.worst : null,
          notes: calendarShow == CalendarShow.notes ? e.value.notes : 0,
          hasEntries: e.value.hasEntries,
        ),
    };
  }

  Map<String, DayMark>? _shownFrom;
  String? _shownDay;

  /// The Cycle layer: bleeding as she logged it, and on every day from a logged period start to the day before
  /// the next start (or today) which day of that cycle it is. The same counting as the cycle ring.
  Map<String, DayMark> _cycleMarks(Map<String, DayMark> all) {
    final out = {
      for (final e in all.entries)
        e.key: DayMark(
          bleeding: e.value.bleeding,
          hasEntries: e.value.hasEntries,
        ),
    };
    final today = todayKey();
    // Oldest first. A run of spotting alone does not start a cycle (loggedPeriods leaves it out).
    final starts = [
      for (final p in loggedPeriods(_b.periodDay, _b.symptom).reversed)
        if (p.start.compareTo(today) <= 0) p.start,
    ];
    for (var i = 0; i < starts.length; i++) {
      final last = i + 1 < starts.length ? addDays(starts[i + 1], -1) : today;
      final n = diffDays(starts[i], last) + 1;
      for (var d = 1; d <= n; d++) {
        out.putIfAbsent(addDays(starts[i], d - 1), DayMark.new).cycleDay = d;
      }
    }
    return out;
  }

  /// The Cycle layer needs the period tracker: switching the tool off puts the calendar back on All.
  List<CalendarShow> get calendarLayers => [
    for (final s in CalendarShow.values)
      if (s != CalendarShow.cycle || periodToolOn) s,
  ];

  Map<String, DayMark> _buildMarks() {
    final out = <String, DayMark>{};
    DayMark get(String k) => out.putIfAbsent(k, DayMark.new);
    for (final item in feed) {
      if (item.precision == 'exact') get(item.date).hasEntries = true;
    }
    final byDay = <String, List<Rec<SymptomData>>>{};
    for (final s in _b.symptom) {
      byDay.putIfAbsent(s.data.date, () => []).add(s);
    }
    byDay.forEach((k, list) {
      get(k).notes = noteCount(list);
      final worsts = list.map((r) => worstOf(r.data)).whereType<num>().toList();
      if (worsts.isNotEmpty) {
        get(k).worst = worsts.reduce((a, b) => a > b ? a : b);
      }
    });
    for (final p in _b.periodDay) {
      final d = p.data;
      get(d.date).bleeding = bleedingStatus(d) == 'spotting'
          ? DayBleeding.spotting
          : d.flow == 'None'
          ? DayBleeding.noneFlow
          : DayBleeding.bleeding;
    }
    return out;
  }

  /// Counts for the month on screen (days with notes / bleeding / spotting).
  MonthCounts get monthCounts {
    final prefix = '$monthYear-${(month0 + 1).toString().padLeft(2, '0')}-';
    var noteDays = 0, bleedingDays = 0, spottingDays = 0;
    marks.forEach((k, m) {
      if (!k.startsWith(prefix)) return;
      if (m.notes > 0) noteDays++;
      if (m.bleeding == DayBleeding.bleeding) {
        bleedingDays++;
      } else if (m.bleeding == DayBleeding.spotting) {
        spottingDays++;
      }
    });
    return (
      noteDays: noteDays,
      bleedingDays: bleedingDays,
      spottingDays: spottingDays,
    );
  }

  /// Retry is offered only when there is a signed-in user to load for.
  bool get canRetry => (_user.user?.id ?? '').isNotEmpty;

  Future<void> retry() async {
    final id = _user.user?.id ?? '';
    if (id.isNotEmpty) await _records.load(id);
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    _tool.removeListener(_onTool);
    super.dispose();
  }
}
