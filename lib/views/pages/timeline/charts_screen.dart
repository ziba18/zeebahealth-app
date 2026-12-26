// The Charts tab: every chart of her record on one page (8 Dec 2026), and since 18 Dec 2026 the only place
// charts are: the Records tab's "Summary" view drew three of these same cards and is gone.
//
// Everything here is a count or a number she entered herself, over the last 4 or 12 weeks. No trend, no
// comparison between things, no verdict, no "normal", no prediction.
// At the top (14 Dec 2026): the "Last 12 weeks" dashboard block the owner approved, each count beside the same
// count for the 12 weeks before, as plain numbers of days and entries.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/path_bloc.dart';
import '../../../blocs/period_tool_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../styles/tokens.dart';
import '../../components/capture/today_summary.dart' show StatCell;
import '../../components/dashboards/before_after_card.dart';
import '../../components/dashboards/last_twelve_weeks.dart';
import '../../components/dashboards/my_record.dart';
import '../../components/kit/kit.dart';
import '../../components/path/path_patterns_card.dart';
import '../../components/path/week_answers_card.dart';
import '../../components/timeline/overview_charts.dart';
import '../../components/timeline/year_card.dart';

/// What the row of names at the top of the page goes to, in the page's order.
enum _Jump { patterns, week, weeks12, record, year, treatments, days }

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  PatternsRange _range = PatternsRange.w4;

  final _scroll = ScrollController();

  /// The blocks of the page, for the row of names at the top.
  final _blocks = {for (final j in _Jump.values) j: GlobalKey()};

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _logPain() => context.read<CaptureBloc>().openCapture(
    const CaptureOptions(start: LogStart.pain),
  );

  /// Down to a block, its heading just under the small bar.
  void _jump(_Jump to) {
    final box = _blocks[to]!.currentContext?.findRenderObject();
    if (box == null || !_scroll.hasClients) return;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    final target = (top - 64 - MediaQuery.paddingOf(context).top).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: ZMotion.sheet,
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// She picked a range herself: the page no longer picks one for her.
  bool _chosen = false;
  String _last = '';

  // Built once per set of records, range and day.
  Object? _for;
  PatternsRange? _forRange;
  String? _day;
  PatternsModel? _m;
  ChartsModel? _c;

  /// The last 12 weeks beside the 12 before (the dashboard block at the top). Always 12 weeks: it does not
  /// follow the 4 / 12 weeks choice below it.
  Dashboards? _d;

  /// The "My record" block under it: six months, month by month (15 Dec 2026).
  DashRecord? _r;

  /// Her last twelve months a dot a day, and her treatments with the weeks before and after their start.
  YearDots? _y;
  Buckets? _yFor;
  DayChecks? _yChecks;
  List<String>? _yTracks;
  String _yDay = '';
  List<BeforeAfter> _ba = const [];

  /// Her last six logged periods, oldest first (period tracker's own list). Not tied to the range above: a
  /// 4-week window holds one period at most, and these two cards are about one period beside the next.
  List<LoggedPeriod> _periods = const [];

  void _build(Buckets records) {
    final today = todayKey();
    if (_m != null &&
        identical(_for, records) &&
        _forRange == _range &&
        _day == today) {
      return;
    }
    if (!identical(_for, records) || _day != today) {
      _d = buildDashboards(
        records.symptom.map((r) => r.data),
        records.periodDay.map((r) => r.data),
        today,
      );
      _r = buildDashRecord(
        records.symptom.map((r) => r.data),
        records.periodDay.map((r) => r.data),
        today,
      );
      _ba = buildBeforeAfter(
        records.medicine,
        records.symptom.map((r) => r.data),
        today,
      );
    }
    _for = records;
    _day = today;
    _m = buildPatterns(SummaryInput.fromBuckets(records), today, _range);
    _c = buildCharts(_m!, records.periodDay.map((r) => r.data));
    // Charts opens on 4 weeks. When those hold nothing but the 12 weeks do, it opens on 12 weeks instead
    // (15 Dec 2026: the page was blank for anyone whose last entry was over four weeks old). Only until she
    // picks a range herself.
    if (!_chosen &&
        _range == PatternsRange.w4 &&
        _m!.notes == 0 &&
        _c!.bleedingDays == 0) {
      final m12 = buildPatterns(
        SummaryInput.fromBuckets(records),
        today,
        PatternsRange.w12,
      );
      final c12 = buildCharts(m12, records.periodDay.map((r) => r.data));
      if (m12.notes > 0 || c12.bleedingDays > 0) {
        _range = PatternsRange.w12;
        _m = m12;
        _c = c12;
      }
    }
    _forRange = _range;
    // The newest day with a note or bleeding on it, for the empty page ("Your last entry was …").
    _last = [
      ...records.symptom.map((r) => r.data.date),
      ...records.periodDay.map((r) => r.data.date),
    ].fold<String>('', (a, b) => b.compareTo(a) > 0 ? b : a);
    // The periods that fall in the chosen weeks (any day of the period inside them), oldest first. Before
    // 9 Dec 2026 this was always her last six, so both ranges drew the same two charts. A period's gap still
    // counts from the start before it, even when that start is outside the range.
    final m = _m!;
    _periods = loggedPeriods(records.periodDay, records.symptom)
        .where(
          (p) => p.end.compareTo(m.from) >= 0 && p.start.compareTo(m.to) <= 0,
        )
        .toList()
        .reversed
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    _build(records);
    final m = _m!, c = _c!;
    final empty = m.notes == 0 && c.bleedingDays == 0;
    // Cycle history (9 Dec 2026): only while the period tracker is on, and only her own counts. Each bar is a
    // period she logged, named by the day it started. No average, no "regular", no next date.
    final periods = context.select((PeriodToolBloc b) => b.isOn)
        ? _periods
        : const <LoggedPeriod>[];
    final gaps = [
      for (final p in periods)
        if (p.gap != null) p,
    ];
    int most(Iterable<int> v) => v.fold(1, (a, b) => a > b ? a : b);
    String started(LoggedPeriod p) => 'timeline.chart_period_from'.tr(
      namedArgs: {'day': formatShortDate(p.start, YearMode.never)},
    );
    final recorded = [
      for (final w in m.weeks)
        (
          label: 'timeline.chart_week_of'.tr(
            namedArgs: {'from': formatShortDate(w.from, YearMode.never)},
          ),
          count: w.noteDays,
          of: 7,
        ),
    ];
    // Keyed by the range: changing it draws every chart in again.
    Widget card(int i, Widget child) => Padding(
      key: ValueKey('${_range.name}-$i'),
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: FadeIn(index: i, child: child),
    );
    final path = context.watch<PathBloc>();
    if (_y == null ||
        !identical(_yFor, records) ||
        !identical(_yChecks, path.checks) ||
        !identical(_yTracks, path.tracks) ||
        _yDay != todayKey()) {
      _yFor = records;
      _yChecks = path.checks;
      _yTracks = path.tracks;
      _yDay = todayKey();
      _y = buildYearDots(
        records.symptom.map((r) => r.data),
        records.periodDay.map((r) => r.data),
        _yDay,
        tracks: path.tracks,
        checks: path.checks,
      );
    }
    final jumps = [
      if (path.patterns.any((p) => p.ready)) _Jump.patterns,
      if (buildWeekAnswers(path.tracks, path.checks, todayKey()).isNotEmpty)
        _Jump.week,
      if (!_d!.empty) _Jump.weeks12,
      if (_r!.months.isNotEmpty || records.appointment.isNotEmpty) _Jump.record,
      if (!_y!.empty) _Jump.year,
      if (_ba.isNotEmpty) _Jump.treatments,
      if (!empty || periods.isNotEmpty) _Jump.days,
    ];
    Widget block(_Jump j, Widget child) =>
        KeyedSubtree(key: _blocks[j], child: child);
    return ScreenLarge(
      title: 'timeline.charts_title'.tr(),
      scrollController: _scroll,
      // Each chart card fades in by itself (FadeIn below): no second fade on top.
      rise: false,
      left: const HeaderAvatar(),
      children: [
        // The page is long: a row of its parts, a tap goes there. Copied from Airbnb's listing page (the names of
        // its sections in one row); not copied: its row stays at the top while the page moves.
        if (jumps.length > 2)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.md),
            child: SingleChildScrollView(
              key: const ValueKey('charts-jumps'),
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                spacing: ZSpace.xs,
                children: [
                  for (final j in jumps)
                    ZChip(
                      label: 'timeline.jump_${j.name}'.tr(),
                      onPressed: () => _jump(j),
                    ),
                ],
              ),
            ),
          ),
        // The patterns she asked to see in the first conversation (22 Dec 2026), from her own answers.
        block(_Jump.patterns, const PathPatternsBlock()),
        // Her daily answers this week, from the first one on.
        block(_Jump.week, const WeekAnswersBlock()),
        // Owner, 14 Dec 2026: the "Highlights" dashboard first. Counts of her own entries, 12 weeks beside 12.
        if (!_d!.empty)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.lg),
            child: block(_Jump.weeks12, LastTwelveWeeks(d: _d!)),
          ),
        // The second approved dashboard: her record month by month, and her appointments with their outcome.
        if (_r!.months.isNotEmpty || records.appointment.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.lg),
            child: block(
              _Jump.record,
              MyRecord(r: _r!, appointments: records.appointment),
            ),
          ),
        if (!_y!.empty)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.lg),
            child: block(_Jump.year, YearCard(year: _y!)),
          ),
        if (_ba.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.lg),
            child: block(_Jump.treatments, BeforeAfterCard(rows: _ba)),
          ),
        // The switch, with its name over it and its dates under it, as on the Report page (18 Dec 2026). The
        // dates were under the page title, above two blocks they do not belong to: "Last 12 weeks" and "My
        // record" say their own.
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.sm),
          child: block(
            _Jump.days,
            Txt('timeline.charts_range'.tr(), variant: TxtVariant.groupLabel),
          ),
        ),
        TourTargetBox(
          target: TourTarget.chartsRange,
          child: SegmentedControl<PatternsRange>(
            semanticsLabel: 'timeline.charts_range'.tr(),
            options: [
              for (final r in patternsRanges) SegmentOption(r.value, r.label),
            ],
            value: _range,
            onChanged: (r) => setState(() {
              _chosen = true;
              _range = r;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.sm),
          child: Txt(
            'timeline.charts_dates'.tr(
              namedArgs: {
                'from': formatShortDate(m.from, YearMode.never),
                'to': formatShortDate(m.to, YearMode.never),
              },
            ),
            variant: TxtVariant.caption,
          ),
        ),
        if (empty && periods.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            // The tour points here on an account with nothing to draw yet.
            child: TourTargetBox(
              target: TourTarget.chartsFirst,
              // Never a bare page: what is missing, and one button that fixes it.
              child: EmptyState(
                illustration: const ClayIcon(ClayIconName.prove, size: 72),
                message: _last.isEmpty
                    ? 'timeline.charts_empty'.tr()
                    : 'timeline.charts_empty_old'.tr(
                        namedArgs: {'date': formatDay(_last)},
                      ),
                action: EmptyAction('timeline.charts_empty_add'.tr(), _logPain),
              ),
            ),
          )
        else if (!empty) ...[
          // The range in three numbers before any chart (12 Dec 2026, after MyFitnessPal's Progress): counts of
          // her own days only.
          Padding(
            key: ValueKey('${_range.name}-stats'),
            padding: const EdgeInsets.only(top: ZSpace.md),
            child: ZCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatCell(
                    label: 'timeline.stat_recorded'.tr(),
                    value: '${m.noteDays}',
                    unit: 'timeline.stat_of_days'.tr(
                      namedArgs: {'total': '${m.totalDays}'},
                    ),
                  ),
                  StatCell(
                    label: 'timeline.stat_pain_days'.tr(),
                    value: '${c.numberDays}',
                    unit: 'timeline.stat_with_number'.tr(),
                  ),
                  StatCell(
                    label: 'timeline.stat_bleeding'.tr(),
                    value: '${c.bleedingDays}',
                    unit: 'timeline.stat_days'.tr(),
                  ),
                ],
              ),
            ),
          ),
          // No pain number in these weeks: one card that says so and opens the log, not the same line in four.
          if (c.numberDays == 0)
            card(
              0,
              TourTargetBox(
                target: TourTarget.chartsFirst,
                child: ZCard(
                  key: const ValueKey('charts-no-pain'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt(
                        'timeline.charts_no_pain'.tr(),
                        variant: TxtVariant.groupLabel,
                      ),
                      const SizedBox(height: ZSpace.xxs),
                      Txt(
                        'timeline.charts_no_pain_line'.tr(),
                        variant: TxtVariant.secondary,
                      ),
                      const SizedBox(height: ZSpace.sm),
                      GreyPill(
                        label: 'timeline.charts_log_pain'.tr(),
                        onPressed: _logPain,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            card(
              0,
              TourTargetBox(
                target: TourTarget.chartsFirst,
                child: PainLineCard(days: c.painDays),
              ),
            ),
            // Asked for by the owner (Miro, 14 Dec 2026): her pain days as one stacked bar a month.
            card(1, PainMixCard(rows: buildPainMix(c.painDays))),
            card(2, PainBarsCard(c: c)),
            card(3, PainPieCard(c: c)),
          ],
          // A chart is drawn once there is something to draw.
          if (c.bleedingDays > 0) card(4, BleedingLineCard(c: c)),
          if (m.zones.isNotEmpty)
            card(
              5,
              CountBarsCard(
                color: ZColors.teal,
                title: 'timeline.where_title'.tr(),
                sentence: 'timeline.chart_where_sentence'.tr(),
                rows: [
                  for (final z in m.zones.take(6))
                    (label: z.label, count: z.days, of: m.totalDays),
                ],
              ),
            ),
          if (m.impacts.isNotEmpty)
            card(
              6,
              CountBarsCard(
                title: 'timeline.affected_title'.tr(),
                sentence: 'timeline.chart_affected_sentence'.tr(),
                color: ZColors.gold,
                rows: [
                  for (final i in m.impacts)
                    (label: i.label, count: i.days, of: m.totalDays),
                ],
              ),
            ),
          if (m.noteDays > 0)
            card(
              7,
              CountBarsCard(
                title: 'timeline.chart_recorded_title'.tr(),
                sentence: 'timeline.chart_recorded_sentence'.tr(
                  namedArgs: {'n': '${m.noteDays}', 'total': '${m.totalDays}'},
                ),
                color: ZColors.saved,
                rows: recorded,
              ),
            ),
        ],
        if (periods.isNotEmpty) ...[
          card(
            8,
            CountBarsCard(
              key: const ValueKey('chart-period-days'),
              title: 'timeline.chart_period_days_title'.tr(),
              sentence: 'timeline.chart_period_days_sentence'.tr(),
              color: ZColors.clay,
              rows: [
                for (final p in periods)
                  (
                    label: started(p),
                    count: p.days,
                    of: most(periods.map((p) => p.days)),
                  ),
              ],
            ),
          ),
          if (gaps.isNotEmpty)
            card(
              9,
              CountBarsCard(
                key: const ValueKey('chart-period-gaps'),
                title: 'timeline.chart_period_gaps_title'.tr(),
                sentence: 'timeline.chart_period_gaps_sentence'.tr(),
                color: CyclePhaseColors.of('follicular'),
                rows: [
                  for (final p in gaps)
                    (
                      label: started(p),
                      count: p.gap!,
                      of: most(gaps.map((p) => p.gap!)),
                    ),
                ],
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.lg),
          child: Txt(
            'timeline.charts_footer'.tr(),
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
