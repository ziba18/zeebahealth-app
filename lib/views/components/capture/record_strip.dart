// PROVE on Today: "N days on your record" — a total that only ever goes up — with a small knitted strip under it,
// one stitch for each day she recorded, coloured by that day's highest number on the app's pain ramp. Port of
// rn_legacy/components/zeeba/capture/RecordStrip.tsx.
// Only recorded days are drawn, so there are no gaps to look at and nothing to feel behind on (no streaks, ever:
// scratchpad research gamification.md §6). Counts and dates only; nothing here interprets her health.
// The stitches are painted in one CustomPainter; only the newest one is a widget, so it can pop in.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const _stitchW = 16.0;
const _stitchH = 18.0;
const _rowStep = 13.0; // rows overlap, the way knitted rows sit into each other
const _maxRows = 3;

BoxDecoration get _cardDecoration => BoxDecoration(
  color: ZColors.surface,
  borderRadius: BorderRadius.all(Radius.circular(ZRadii.card)),
  border: Border.fromBorderSide(BorderSide(color: ZColors.cardBorder)),
  boxShadow: [
    BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0A101228)),
    BoxShadow(offset: Offset(0, 6), blurRadius: 18, color: Color(0x0F101228)),
  ],
);

({Color color, bool faint}) _look(DayOnRecord day) {
  final w = day.worst;
  if (w != null) return (color: severityRamp[severityStep(w)], faint: false);
  if (day.bleeding) return (color: ZColors.clay, faint: false);
  return (color: ZColors.borderStrong, faint: true);
}

/// One knit stitch at [origin]: a small "V" made of two leaning loops.
void _paintStitch(Canvas canvas, Offset origin, Color color) {
  final paint = Paint()..color = color;
  // A knit stitch is a "V": the left loop leans out to the left, the right loop to the right.
  for (final (left, angle) in [(2.0, -24.0), (_stitchW - 2 - 6.5, 24.0)]) {
    final center = origin + Offset(left + 6.5 / 2, 1 + 16 / 2);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 6.5, height: 16),
        const Radius.circular(3.25),
      ),
      paint,
    );
    canvas.restore();
  }
}

class _KnitPainter extends CustomPainter {
  _KnitPainter(this.rows, this.skipLast);
  final List<List<DayOnRecord>> rows;

  /// The newest stitch is drawn as a widget (it pops in).
  final bool skipLast;

  @override
  void paint(Canvas canvas, Size size) {
    for (var r = 0; r < rows.length; r++) {
      for (var i = 0; i < rows[r].length; i++) {
        if (skipLast && r == rows.length - 1 && i == rows[r].length - 1) {
          continue;
        }
        final look = _look(rows[r][i]);
        _paintStitch(
          canvas,
          Offset(i * _stitchW, r * _rowStep),
          look.faint ? look.color.withValues(alpha: 0.45) : look.color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_KnitPainter old) =>
      old.rows != rows || old.skipLast != skipLast;
}

class _GhostPainter extends CustomPainter {
  const _GhostPainter();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 12; i++) {
      _paintStitch(canvas, Offset(i * _stitchW, 0), ZColors.chartTrack);
    }
  }

  @override
  bool shouldRepaint(_GhostPainter old) => false;
}

class _OneStitch extends StatelessWidget {
  const _OneStitch(this.day);
  final DayOnRecord day;

  @override
  Widget build(BuildContext context) {
    final look = _look(day);
    return SizedBox(
      width: _stitchW,
      height: _stitchH,
      child: CustomPaint(
        painter: _SinglePainter(
          look.faint ? look.color.withValues(alpha: 0.45) : look.color,
        ),
      ),
    );
  }
}

class _SinglePainter extends CustomPainter {
  _SinglePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintStitch(canvas, Offset.zero, color);

  @override
  bool shouldRepaint(_SinglePainter old) => old.color != color;
}

class RecordStrip extends StatelessWidget {
  const RecordStrip({super.key, required this.days});

  /// Every day on the record, oldest first (TodayBloc.days).
  final List<DayOnRecord> days;

  @override
  Widget build(BuildContext context) {
    final n = days.length;
    final head = Row(
      spacing: ZSpace.xs,
      children: [
        const ClayIcon(ClayIconName.prove, size: 30),
        Expanded(
          child: Txt(
            'today.prove'.tr(),
            variant: TxtVariant.eyebrow,
            color: ZColors.accent,
          ),
        ),
        if (n > 0)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Txt(
                  'today.see_evidence'.tr(),
                  variant: TxtVariant.secondary,
                  color: ZColors.accent,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                ZIcon('chevron-right', size: 16, color: ZColors.accent),
              ],
            ),
          ),
      ],
    );

    if (n == 0) {
      return Semantics(
        container: true,
        label: 'today.strip_empty_label'.tr(),
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(ZSpace.md),
          decoration: _cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head,
              const SizedBox(height: ZSpace.sm),
              Txt('today.strip_empty_title'.tr(), variant: TxtVariant.headline),
              const SizedBox(height: 2),
              Txt('today.strip_empty_sub'.tr(), variant: TxtVariant.secondary),
              const SizedBox(height: ZSpace.md),
              const SizedBox(
                height: _stitchH,
                child: CustomPaint(painter: _GhostPainter()),
              ),
            ],
          ),
        ),
      );
    }

    final first = days.first.date;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      onPressed: () => context.pushNamed(RouteNames.timeline),
      haptic: PressHaptic.selection,
      to: 0.98,
      semanticsLabel:
          (n == 1 ? 'today.strip_label_one' : 'today.strip_label_other').tr(
            namedArgs: {'n': '$n', 'date': formatDay(first, YearMode.always)},
          ),
      semanticsHint: 'today.strip_hint'.tr(),
      child: Container(
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: _cardDecoration,
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head,
              const SizedBox(height: ZSpace.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: ZSpace.xs,
                children: [
                  CountUp(
                    value: n,
                    variant: TxtVariant.numeral,
                    style: ZFont.roundedBold.copyWith(
                      fontSize: 56,
                      height: 60 / 56,
                      color: ZColors.ink,
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Txt(
                        (n == 1
                                ? 'today.strip_days_one'
                                : 'today.strip_days_other')
                            .tr(),
                        variant: TxtVariant.headline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ZSpace.sm),
              _Knit(days: days, n: n),
              const SizedBox(height: ZSpace.sm),
              Txt(
                'today.strip_caption'.tr(
                  namedArgs: {
                    'shade':
                        (dark ? 'today.strip_brighter' : 'today.strip_darker')
                            .tr(),
                  },
                ),
                variant: TxtVariant.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Knit extends StatelessWidget {
  const _Knit({required this.days, required this.n});
  final List<DayOnRecord> days;
  final int n;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final width = c.maxWidth.floorToDouble();
      final perRow = math.max(1, (width / _stitchW).floor());
      final shown = days.length > perRow * _maxRows
          ? days.sublist(days.length - perRow * _maxRows)
          : days;
      final rows = <List<DayOnRecord>>[
        for (var i = 0; i < shown.length; i += perRow)
          shown.sublist(i, math.min(i + perRow, shown.length)),
      ];
      final height = rows.isEmpty
          ? _stitchH
          : (rows.length - 1) * _rowStep + _stitchH;
      final last = rows.isEmpty ? null : rows.last.last;
      return SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _KnitPainter(rows, last != null)),
              ),
            ),
            if (last != null)
              Positioned(
                left: (rows.last.length - 1) * _stitchW,
                top: (rows.length - 1) * _rowStep,
                // The newest stitch pops in again each time a day is added.
                child: Pop(
                  key: ValueKey('${last.date}-$n'),
                  from: 0.6,
                  child: _OneStitch(last),
                ),
              ),
          ],
        ),
      );
    },
  );
}
