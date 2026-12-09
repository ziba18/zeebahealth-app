// /timeline/charts?from=<screen title>: every chart of her record on one page (8 Dec 2026). Reached from
// "All charts" on Today and from Evidence → Overview. Before this, "All charts" only switched to the Evidence
// tab, which reopens on whichever view she last used (often Notes or the Calendar), so no charts appeared.
//
// Everything here is a count or a number she entered herself, over the last 4 or 12 weeks. No trend, no
// comparison between things, no verdict, no "normal", no prediction.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/records_bloc.dart';
import '../../../styles/tokens.dart';
import '../../components/kit/kit.dart';
import '../../components/timeline/overview_charts.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  PatternsRange _range = PatternsRange.w4;

  // Built once per set of records, range and day.
  Object? _for;
  PatternsRange? _forRange;
  String? _day;
  PatternsModel? _m;
  ChartsModel? _c;

  void _build(Buckets records) {
    final today = todayKey();
    if (_m != null &&
        identical(_for, records) &&
        _forRange == _range &&
        _day == today) {
      return;
    }
    _for = records;
    _forRange = _range;
    _day = today;
    _m = buildPatterns(SummaryInput.fromBuckets(records), today, _range);
    _c = buildCharts(_m!, records.periodDay.map((r) => r.data));
  }

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    _build(records);
    final m = _m!, c = _c!;
    final empty = m.notes == 0 && c.bleedingDays == 0;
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
    return ScreenLarge(
      title: 'timeline.charts_title'.tr(),
      subtitle: 'timeline.charts_dates'.tr(
        namedArgs: {
          'from': formatShortDate(m.from, YearMode.never),
          'to': formatShortDate(m.to, YearMode.never),
        },
      ),
      left: const HeaderAvatar(),
      children: [
        TourTargetBox(
          target: TourTarget.chartsRange,
          child: SegmentedControl<PatternsRange>(
            semanticsLabel: 'timeline.charts_range'.tr(),
            options: [
              for (final r in patternsRanges) SegmentOption(r.value, r.label),
            ],
            value: _range,
            onChanged: (r) => setState(() => _range = r),
          ),
        ),
        if (empty)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            // The tour points here on an account with nothing to draw yet.
            child: TourTargetBox(
              target: TourTarget.chartsFirst,
              child: EmptyState(
                message: 'timeline.charts_empty'.tr(),
                icon: 'bar-chart',
              ),
            ),
          )
        else ...[
          card(
            0,
            TourTargetBox(
              target: TourTarget.chartsFirst,
              child: PainLineCard(days: m.days),
            ),
          ),
          card(1, PainBarsCard(c: c)),
          card(2, PainPieCard(c: c)),
          card(3, BleedingLineCard(c: c)),
          card(
            4,
            CountBarsCard(
              color: ZColors.teal,
              title: 'timeline.where_title'.tr(),
              sentence: m.zones.isEmpty
                  ? 'timeline.where_none'.tr()
                  : 'timeline.chart_where_sentence'.tr(),
              rows: [
                for (final z in m.zones.take(6))
                  (label: z.label, count: z.days, of: m.totalDays),
              ],
            ),
          ),
          card(
            5,
            CountBarsCard(
              title: 'timeline.affected_title'.tr(),
              sentence: m.impacts.isEmpty
                  ? 'timeline.affected_none'.tr()
                  : 'timeline.chart_affected_sentence'.tr(),
              color: ZColors.gold,
              rows: [
                for (final i in m.impacts)
                  (label: i.label, count: i.days, of: m.totalDays),
              ],
            ),
          ),
          card(
            6,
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
