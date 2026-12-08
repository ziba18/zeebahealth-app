// Icon — port of rn_legacy/components/ui/Icon.tsx: inline Lucide icons (MIT, https://github.com/lucide-icons/lucide).
// All icons use a 24-unit viewBox, stroke-based, no fill. Same names as RN: `ZIcon('chevron-left')`.
//
// Performance: the path data (icon_data.dart, generated from the RN file) is parsed ONCE per icon name into
// dart:ui Paths and kept in a static cache; each ZIcon is a CustomPaint that scales the canvas and strokes those
// Paths. Synchronous on the first frame, no picture decoding, and `shouldRepaint` only on a real change, so icons
// in long lists stay cheap at 120 Hz.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'icon_data.dart';
import 'svg_path.dart';

/// Icon names are the RN `IconName` strings ('chevron-left', 'check-circle', …). See [iconNames].
typedef IconName = String;

/// Every available icon name.
Iterable<IconName> get iconNames => iconPathData.keys;

/// The one icon stroke weight in the design system (points, at any size).
const double iconStroke = 1.75;

class _IconShapes {
  _IconShapes(this.stroked, this.filled);
  final ui.Path stroked;
  final ui.Path filled;
}

final Map<String, _IconShapes> _cache = {};

_IconShapes? _shapesFor(String name) {
  final hit = _cache[name];
  if (hit != null) return hit;
  final data = iconPathData[name];
  if (data == null) return null;
  final stroked = ui.Path();
  final filled = ui.Path();
  for (final d in data) {
    if (d.startsWith('*')) {
      filled.addPath(parseSvgPath(d.substring(1)), Offset.zero);
    } else {
      stroked.addPath(parseSvgPath(d), Offset.zero);
    }
  }
  return _cache[name] = _IconShapes(stroked, filled);
}

class ZIcon extends StatelessWidget {
  const ZIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = iconStroke,
  });

  final IconName name;

  /// 20 (inline / rows), 24 (default, tab bar, buttons) or 32 (large).
  final double size;

  /// Null = the ink of the palette showing.
  final Color? color;

  /// Visual stroke width in points, independent of size (Lucide's "absoluteStrokeWidth").
  /// The design system uses 1.75 everywhere — don't override it in new code.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final shapes = _shapesFor(name);
    assert(shapes != null, 'ZIcon: unknown icon "$name"');
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: shapes == null
            ? null
            : CustomPaint(
                painter: _IconPainter(
                  shapes,
                  color ?? ZColors.ink,
                  strokeWidth,
                ),
              ),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.shapes, this.color, this.strokeWidth);
  final _IconShapes shapes;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    // The paths are in the 24-unit viewBox; compensate so the stroke on screen is exactly `strokeWidth` points.
    canvas.drawPath(
      shapes.stroked,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = strokeWidth / s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      shapes.filled,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.shapes != shapes ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
