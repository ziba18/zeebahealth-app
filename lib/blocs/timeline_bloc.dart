// Page bloc for the Evidence tab (rn_legacy/app/(tabs)/timeline/index.tsx): Overview (dashboard + charts) ·
// Notes (filterable feed grouped by week) · Calendar (month + DaySheet).
// The feed, the list groups, the calendar marks and the patterns model are derived from RecordsBloc and cached
// here until the records (or the filter / month / range) change; never rebuilt on every frame.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'period_tool_bloc.dart';
import 'records_bloc.dart';
import 'user_bloc.dart';

/// Timeline view choices remembered for the session (not persisted): Overview/Notes/Calendar and the filter.
/// Port of the zustand store in rn_legacy/components/zeeba/timeline/session.ts: one instance for the app's
/// life (a GetIt lazy singleton), read by each new TimelineBloc.
class TimelineSession {
  TimelineMode mode = defaultTimelineMode;
  TimelineFilter filter = defaultTimelineFilter;
  FocusWeek? focusWeek;
}

enum DayBleeding { bleeding, spotting, noneFlow }

/// What an estimated day is (shared domain/period/cycle_estimate.dart). Estimates only ever sit on days from
/// today on that have nothing logged on them.
enum DayEstimate { period, ovulation }

/// Lays [e]'s days onto [marks]: from [today] on, and never over a day she logged bleeding on.
void addEstimateMarks(
  Map<String, DayMark> marks,
  CycleEstimate? e,
  String today,
) {
  if (e == null) return;
  void put(Iterable<String> keys, DayEstimate kind) {
    for (final k in keys) {
      if (k.compareTo(today) < 0) continue;
      final m = marks.putIfAbsent(k, DayMark.new);
      if (m.bleeding == null) m.estimate = kind;
    }
  }

  put(e.ovulationKeys, DayEstimate.ovulation);
  // The period wins where the two meet (very short cycles).
  put(e.periodKeys, DayEstimate.period);
}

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
    this.estimate,
  });
  DayBleeding? bleeding;

  /// Symptom notes that day (from noteCount).
  int notes;

  /// Highest 0-10 strength noted that day: tints the day's disc on the ramp (the number is also in the spoken label).
  num? worst;

  /// Anything at all on the day (incl. appointments) — future days are only tappable if true.
  bool hasEntries;

  /// Days since the first day of the period she logged before this day, counting that day as 1. Only set on the
  /// calendar's Cycle layer; null before her first logged period and on any day after today.
  int? cycleDay;

  /// An ESTIMATE for a day that has not happened yet (period tracker and the Cycle layer only): drawn dashed or
  /// hollow, never in the solid colours of what she logged, and spoken as "estimated".
  DayEstimate? estimate;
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
  TimelineFilter get filter => _session.filter;
  FocusWeek? get focusWeek => _session.focusWeek;

  void setMode(TimelineMode m) {
    if (m == _session.mode) return;
    _session.mode = m;
    // RN's Overview keeps its range in the component, so it starts at 4 weeks each time it is shown.
    if (m != TimelineMode.patterns) range = PatternsRange.w4;
    notify();
  }

  void setFilter(TimelineFilter f) {
    if (f == _session.filter) return;
    _session.filter = f;
    _groups = null;
    notify();
  }

  void setFocusWeek(FocusWeek? w) {
    _session.focusWeek = w;
    notify();
  }

  /// Overview card → the Notes list filtered to what it counts.
  void openFiltered(TimelineFilter f) {
    _session.filter = f;
    _session.mode = TimelineMode.list;
    _groups = null;
    range = PatternsRange.w4;
    notify();
  }

  /// Overview week bar → the Notes list (Symptoms), scrolled to that week.
  void openWeek(FocusWeek w) {
    _session.filter = TimelineFilter.symptoms;
    _session.focusWeek = w;
    _session.mode = TimelineMode.list;
    _groups = null;
    range = PatternsRange.w4;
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
  List<TimelineFilter>? _options;
  Map<String, DayMark>? _marks;
  PatternsModel? _patterns;
  PatternsRange? _patternsRange;
  String? _patternsToday;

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
    _options = null;
    _estimate = null;
    _marks = null;
    _patterns = null;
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
      ),
    );
  }

  /// Filter chips: area chips only appear once a note belongs to them (no dead chips).
  List<TimelineFilter> get filterOptions {
    _check();
    return _options ??= timelineFilters
        .where((f) => !areaFilters.contains(f) || feed.any((i) => inArea(i, f)))
        .toList();
  }

  /// The Notes list: the filtered feed, runs of bleeding days merged, grouped by week (or month / year).
  List<FeedGroup> get groups {
    _check();
    return _groups ??= groupFeed(mergeBleedingRuns(filterFeed(feed, filter)));
  }

  // ---- calendar ----------------------------------------------------------------------------------

  late int monthYear;
  late int month0;

  /// Day sheet: the date key, or null when closed.
  String? day;

  /// The "Add bleeding" sheet: null closed; otherwise the preset date ('' = today).
  String? bleedingFor;

  /// The day the Diary's day page shows. Never in the future.
  String diaryDay = todayKey();

  bool get diaryIsToday => diaryDay.compareTo(todayKey()) >= 0;

  void shiftDiaryDay(int n) => setDiaryDay(addDays(diaryDay, n));

  void setDiaryDay(String key) {
    final today = todayKey();
    final next = key.compareTo(today) > 0 ? today : key;
    if (next == diaryDay) return;
    diaryDay = next;
    notify();
  }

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

  void openBleeding([String? date]) {
    bleedingFor = date ?? '';
    notify();
  }

  void closeBleeding() {
    bleedingFor = null;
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
    addEstimateMarks(out, cycleEstimate.estimate, today);
    return out;
  }

  /// Her estimate (or how far she is from one), from the periods she logged.
  CycleEstimateResult get cycleEstimate {
    _check();
    return _estimate ??= estimateCycle(loggedPeriods(_b.periodDay, _b.symptom));
  }

  CycleEstimateResult? _estimate;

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

  // ---- overview (patterns) -----------------------------------------------------------------------

  PatternsRange range = PatternsRange.w4;

  void setRange(PatternsRange r) {
    if (r == range) return;
    range = r;
    notify();
  }

  PatternsModel get patterns {
    _check();
    final today = todayKey();
    if (_patterns == null ||
        _patternsRange != range ||
        _patternsToday != today) {
      _patternsRange = range;
      _patternsToday = today;
      _patterns = buildPatterns(SummaryInput.fromBuckets(_b), today, range);
    }
    return _patterns!;
  }

  /// Her records as numbers, for the drawn charts on Overview (same dates as [patterns]).
  ChartsModel get charts {
    final m = patterns;
    if (!identical(_chartsFor, m)) {
      _chartsFor = m;
      _charts = buildCharts(m, _b.periodDay.map((r) => r.data));
    }
    return _charts!;
  }

  PatternsModel? _chartsFor;
  ChartsModel? _charts;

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
