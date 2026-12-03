// Dashboard building blocks (Midnight direction B's tiles, used in both appearances). Port of
// rn_legacy/components/zeeba/dash/Dash.tsx. Also used by Doctor (ReportDashboard, SectionHeader) and Timeline
// (PatternsView): import this file from there.
// Tile: small caps label, one big rounded number, an optional visual. Gauge: a 0–10 arc. MiniBars: one bar per
// day. All colours are tokens.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.note,
    this.child,
    this.onPressed,
    this.semanticsLabel,
    this.count,
    this.countFrom,
  });

  final String label;
  final String value;

  /// The same number as [value], as a number: it then counts up (from [countFrom], default 0) instead of just
  /// appearing.
  final num? count;
  final num? countFrom;
  final String? unit;

  /// One short line under the number (accent-coloured fact, e.g. "4 missed work").
  final String? note;

  /// The visual under the number (Gauge, MiniBars); pinned to the bottom of the tile.
  final Widget? child;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tall = child != null;
    final number = count != null
        ? CountUp(
            value: count!,
            from: countFrom ?? 0,
            duration: const Duration(milliseconds: 800),
          )
        : Txt(value, variant: TxtVariant.metric);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: ZSpace.xxs,
      children: [
        Row(
          spacing: ZSpace.xxs,
          children: [
            Expanded(child: Txt(label, variant: TxtVariant.eyebrow)),
            if (onPressed != null)
              const ZIcon('chevron-right', size: 14, color: ZColors.ink3),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            number,
            if (unit != null)
              Flexible(
                child: Txt(
                  unit!,
                  variant: TxtVariant.secondary,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: ZColors.ink2,
                  ),
                ),
              ),
          ],
        ),
        if (note != null)
          Txt(
            note!,
            variant: TxtVariant.caption,
            color: ZColors.accent,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        if (tall) ...[
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs),
            child: child,
          ),
        ],
      ],
    );
    final a11y =
        semanticsLabel ??
        '$label: $value${unit != null ? ' ${unit!.trim()}' : ''}${note != null ? '. $note' : ''}';
    final box = Container(
      constraints: BoxConstraints(minHeight: tall ? 132 : 0),
      padding: const EdgeInsets.all(ZSpace.md),
      decoration: BoxDecoration(
        color: ZColors.raised,
        borderRadius: BorderRadius.circular(ZRadii.tile),
        border: Border.all(color: ZColors.cardBorder),
        // Same depth as kit Card: a soft two-layer shadow.
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            color: Color(0x0A101228),
          ),
          BoxShadow(
            offset: Offset(0, 6),
            blurRadius: 18,
            color: Color(0x0F101228),
          ),
        ],
      ),
      child: tall ? IntrinsicHeight(child: body) : body,
    );
    if (onPressed != null) {
      return PressScale(
        onPressed: onPressed,
        haptic: PressHaptic.selection,
        semanticsLabel: a11y,
        child: box,
      );
    }
    return Semantics(
      label: a11y,
      container: true,
      excludeSemantics: true,
      child: box,
    );
  }
}

/// Two tiles side by side, the same height.
class TileRow extends StatelessWidget {
  const TileRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ZSpace.sm,
      children: [for (final c in children) Expanded(child: c)],
    ),
  );
}

/// Semicircle gauge for a 0–10 value.
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.value,
    this.max = 10,
    this.height = 64,
  });
  final num value;
  final num max;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _GaugePainter((value / max).clamp(0, 1).toDouble()),
        ),
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.frac);
  final double frac;

  // viewBox 0 0 140 76, preserveAspectRatio xMidYMax meet: scale to fit, centred, sitting on the bottom.
  static const _w = 140.0,
      _h = 76.0,
      _r = 62.0,
      _cx = 70.0,
      _cy = 70.0,
      _sw = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / _w, size.height / _h);
    final dx = (size.width - _w * s) / 2;
    final dy = size.height - _h * s;
    canvas
      ..save()
      ..translate(dx, dy)
      ..scale(s);
    final rect = Rect.fromCircle(center: const Offset(_cx, _cy), radius: _r);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _sw
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      paint..color = ZColors.chartTrack,
    );
    if (frac > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * frac,
        false,
        paint..color = ZColors.accent,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.frac != frac;
}

/// One bar per day; empty days are short track stubs. [values] are 0–10, null = no note.
class MiniBars extends StatelessWidget {
  const MiniBars({super.key, required this.values, this.labels});
  final List<num?> values;
  final List<String>? labels;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              for (final v in values)
                Expanded(
                  child: Opacity(
                    opacity: v != null ? 0.45 + (v / 10) * 0.55 : 1,
                    child: Container(
                      height: v != null ? 10 + (v / 10) * 26 : 6,
                      decoration: BoxDecoration(
                        color: v != null ? ZColors.accent : ZColors.chartTrack,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (labels != null) ...[
          const SizedBox(height: 4),
          Row(
            spacing: 4,
            children: [
              for (final l in labels!)
                Expanded(
                  child: Txt(
                    l,
                    variant: TxtVariant.caption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10, height: 12 / 10),
                  ),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

/// Section title over cards, with an optional trailing link ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: ZSpace.xxs,
      right: ZSpace.xxs,
      bottom: ZSpace.xs,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: Txt(title, variant: TxtVariant.section, header: true)),
        if (action != null && onAction != null)
          PressSpring(
            scale: false,
            onPressed: onAction,
            semanticsLabel: action,
            builder: (context, pressed, child) =>
                Opacity(opacity: pressed ? 0.5 : 1, child: child),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Txt(
                action!,
                variant: TxtVariant.body,
                color: ZColors.accent,
              ),
            ),
          ),
      ],
    ),
  );
}
