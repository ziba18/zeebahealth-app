// The "Last 12 weeks" block at the top of the Charts page: the tiles of the "Highlights" dashboard the owner
// approved on 14 Dec 2026, then the ring, the body areas and what pain stopped. Everything is counted from her
// own records by the shared `buildDashboards`; the 12 weeks before are only shown when her record covers them.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'dash_tiles.dart';

class LastTwelveWeeks extends StatelessWidget {
  const LastTwelveWeeks({super.key, required this.d});
  final Dashboards d;

  @override
  Widget build(BuildContext context) {
    if (d.empty) return const SizedBox.shrink();
    final before = d.coversBefore;
    final now = d.last12, was = d.prev12;
    // A count with nothing in it gets no tile.
    final pairs = [
      for (final p in [
        ('dashboards.pain_days', was.painDays, now.painDays),
        ('dashboards.high_days', was.highDays, now.highDays),
        ('dashboards.bleed_days', was.bleedDays, now.bleedDays),
        ('dashboards.stopped_days', was.stoppedDays, now.stoppedDays),
      ])
        if (p.$3 > 0 || (before && p.$2 > 0))
          PairColumnsTile(
            title: p.$1.tr(),
            before: p.$2,
            now: p.$3,
            showBefore: before,
          ),
    ];
    const gap = SizedBox(height: ZSpace.xs);
    final dates = {
      'from': formatShortDate(now.from, YearMode.never),
      'to': formatShortDate(now.to, YearMode.never),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt('dashboards.block_title'.tr(), variant: TxtVariant.title, header: true),
        Txt(
          (before ? 'dashboards.block_dates' : 'dashboards.block_dates_only').tr(
            namedArgs: dates,
          ),
          variant: TxtVariant.secondary,
        ),
        const SizedBox(height: ZSpace.sm),
        for (var i = 0; i < pairs.length; i += 2) ...[
          if (i > 0) gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: pairs[i]),
              const SizedBox(width: ZSpace.xs),
              Expanded(
                child: i + 1 < pairs.length
                    ? pairs[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
        if (now.painDays > 0) ...[
          gap,
          PainRingTile(
            bands: now.bands,
            when: 'dashboards.block_title'.tr(),
          ),
        ],
        if (d.zoneRows.isNotEmpty) ...[
          gap,
          ZoneMixTile(rows: d.zoneRows, showBefore: before),
        ],
        if (d.impactRows.isNotEmpty) ...[
          gap,
          PairedBarsTile(
            title: 'dashboards.impacts_title'.tr(),
            rows: d.impactRows,
            showBefore: before,
          ),
        ],
      ],
    );
  }
}
