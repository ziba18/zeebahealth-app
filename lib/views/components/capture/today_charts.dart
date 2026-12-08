// Today → "Your last 4 weeks": the three drawn charts from Evidence → Overview, on the main screen (7 Dec 2026).
// One card at a time, switched with a segmented control, so Today stays short. The same numbers and the same
// wording rules as Overview (counts of her own entries, no verdict, no "normal"); nothing here is new data.
// Hidden until she has something to draw: a new record keeps the calm first-run Today.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/records_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/overview_charts.dart';

enum _Chart { painWeeks, bleeding, painLevels }

class TodayCharts extends StatefulWidget {
  const TodayCharts({super.key, required this.onSeeAll});

  /// Opens Evidence, where every chart and the full record live.
  final VoidCallback onSeeAll;

  @override
  State<TodayCharts> createState() => _TodayChartsState();
}

class _TodayChartsState extends State<TodayCharts> {
  _Chart? _picked;

  // Built once per set of records and per day (the charts cover the four weeks up to today).
  Object? _for;
  String? _day;
  ChartsModel? _model;

  ChartsModel _charts(Buckets records) {
    final today = todayKey();
    if (_model == null || !identical(_for, records) || _day != today) {
      _for = records;
      _day = today;
      _model = buildCharts(
        buildPatterns(
          SummaryInput.fromBuckets(records),
          today,
          PatternsRange.w4,
        ),
        records.periodDay.map((r) => r.data),
      );
    }
    return _model!;
  }

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    final c = _charts(records);
    if (c.numberDays == 0 && c.bleedingDays == 0) {
      return const SizedBox.shrink();
    }
    // Start on a chart that has something in it.
    final chart =
        _picked ?? (c.numberDays > 0 ? _Chart.painWeeks : _Chart.bleeding);
    // Keyed: switching chart draws the new one in from the start.
    final card = KeyedSubtree(
      key: ValueKey(chart),
      child: switch (chart) {
        _Chart.painWeeks => PainBarsCard(c: c),
        _Chart.bleeding => BleedingLineCard(c: c),
        _Chart.painLevels => PainPieCard(c: c),
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Txt(
                'today.charts_title'.tr(),
                variant: TxtVariant.headline,
              ),
            ),
            Button(
              label: 'today.charts_all'.tr(),
              variant: ButtonVariant.text,
              small: true,
              onPressed: widget.onSeeAll,
            ),
          ],
        ),
        const SizedBox(height: ZSpace.xs),
        SegmentedControl<_Chart>(
          semanticsLabel: 'today.charts_title'.tr(),
          options: [
            SegmentOption(_Chart.painWeeks, 'today.charts_pain_weeks'.tr()),
            SegmentOption(_Chart.bleeding, 'today.charts_bleeding'.tr()),
            SegmentOption(_Chart.painLevels, 'today.charts_pain_levels'.tr()),
          ],
          value: chart,
          onChanged: (v) => setState(() => _picked = v),
        ),
        const SizedBox(height: ZSpace.sm),
        // Under Reduce Motion the card simply changes: AnimatedSize must not be given a zero duration (it
        // would finish inside its own layout).
        if (MediaQuery.disableAnimationsOf(context))
          card
        else
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: card,
          ),
      ],
    );
  }
}
