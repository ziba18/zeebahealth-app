// "Your year" on Charts (26 Dec 2026): twelve months, a dot a day, in the colour of her highest pain number, or her
// bleeding days with the switch over it.
//
// Copied from: Daylio's "Year in Pixels" (one square a day, a row of letters for the months, the colour of the
// day's mood, a key under it). Not copied: its months run across and its days down (thirty-one rows would be the
// height of the phone), its mood faces, and its averages. A day with nothing logged is a pale dot, a day still to
// come is not drawn.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class YearCard extends StatefulWidget {
  const YearCard({super.key, required this.year});
  final YearDots year;

  @override
  State<YearCard> createState() => _YearCardState();
}

class _YearCardState extends State<YearCard> {
  late bool _bleeding =
      widget.year.painDays == 0 && widget.year.bleedingDays > 0;

  static String _days(int n) => (n == 1 ? 'dashboards.day' : 'dashboards.days')
      .tr(namedArgs: {'n': '$n'});

  @override
  Widget build(BuildContext context) {
    final y = widget.year;
    final total = _bleeding ? y.bleedingDays : y.painDays;
    final sentence = (_bleeding ? 'year.sum_bleeding' : 'year.sum_pain').tr(
      namedArgs: {'days': _days(total)},
    );
    final spoken = [
      for (final m in y.months)
        if ((_bleeding ? m.bleeding.length : m.painDays) case final n
            when n > 0)
          '${monthNames[m.month0]}: ${_days(n)}',
    ].join('. ');
    final last = parseKey(todayKey()).d;
    return ZCard(
      key: const ValueKey('year-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt('year.title'.tr(), variant: TxtVariant.groupLabel),
          const SizedBox(height: ZSpace.xxs),
          Txt(sentence, variant: TxtVariant.body),
          const SizedBox(height: ZSpace.sm),
          SegmentedControl<bool>(
            semanticsLabel: 'year.switch'.tr(),
            options: [
              SegmentOption(false, 'log.pain'.tr()),
              SegmentOption(true, 'log.bleeding'.tr()),
            ],
            value: _bleeding,
            onChanged: (v) => setState(() => _bleeding = v),
          ),
          const SizedBox(height: ZSpace.md),
          Semantics(
            label: '$sentence $spoken.',
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: Column(
                  children: [
                    for (final (i, m) in y.months.indexed)
                      _MonthRow(
                        month: m,
                        bleeding: _bleeding,
                        upTo: i == y.months.length - 1 ? last : m.days,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          Wrap(
            spacing: ZSpace.md,
            runSpacing: 6,
            children: _bleeding
                ? [
                    _Key(ZColors.clay, 'log.bleeding'.tr()),
                    _Key(
                      ZColors.clay,
                      'log.bleeding_spotting'.tr(),
                      ring: true,
                    ),
                    _Key(ZColors.chartTrack, 'year.nothing'.tr()),
                  ]
                : [
                    for (var s = 0; s < 5; s++)
                      _Key(
                        severityRamp[s],
                        '${painMixRanges[s].$1}–${painMixRanges[s].$2}',
                      ),
                    _Key(ZColors.chartTrack, 'year.nothing'.tr()),
                  ],
          ),
        ],
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.month,
    required this.bleeding,
    required this.upTo,
  });
  final YearMonth month;
  final bool bleeding;

  /// The last day drawn: today in the month that holds it.
  final int upTo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 17,
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: Txt(
            monthNames[month.month0].substring(0, 3),
            maxLines: 1,
            maxScale: 1.1,
            style: ZFont.regular.copyWith(
              fontSize: 13,
              height: 16 / 13,
              color: ZColors.ink2,
            ),
          ),
        ),
        Expanded(
          child: CustomPaint(
            size: const Size(double.infinity, 17),
            painter: _Dots(month, bleeding, upTo),
          ),
        ),
      ],
    ),
  );
}

class _Dots extends CustomPainter {
  const _Dots(this.month, this.bleeding, this.upTo);
  final YearMonth month;
  final bool bleeding;
  final int upTo;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 31;
    final r = math.min(step * 0.42, 6.5);
    final fill = Paint();
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = ZColors.clay;
    for (var d = 1; d <= upTo; d++) {
      final c = Offset((d - 0.5) * step, size.height / 2);
      if (bleeding && month.bleeding[d] == false) {
        canvas.drawCircle(c, r - 0.7, ring);
        continue;
      }
      final pain = month.pain[d];
      final on = bleeding ? month.bleeding[d] == true : pain != null;
      fill.color = !on
          ? ZColors.chartTrack
          : bleeding
          ? ZColors.clay
          : severityRamp[severityStep(pain!)];
      canvas.drawCircle(c, on ? r : r * 0.62, fill);
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      old.month != month || old.bleeding != bleeding || old.upTo != upTo;
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label, {this.ring = false});
  final Color color;
  final String label;
  final bool ring;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ring ? null : color,
          border: ring ? Border.all(color: color, width: 1.4) : null,
        ),
      ),
      const SizedBox(width: 6),
      Txt(label, variant: TxtVariant.caption),
    ],
  );
}
