// Port of rn_legacy/components/zeeba/onboarding/TimeArt.tsx.
// Three tiny skies for the reminder times: sunrise, midday, night. Fixed colours (pictures, like Wren and the
// ClayIcons), so they look the same in light and dark. Decorative: the label beside them says the time.
// Drawn with a CustomPainter in the RN 48-unit viewBox (paths parsed once, kept static).
import 'package:flutter/widgets.dart';

// The kit's SVG path parser (not part of the kit's public barrel).
import '../kit/svg_path.dart';

/// RN `TimeOfDay` (renamed: Material already has a `TimeOfDay`).
enum PartOfDay { morning, afternoon, evening }

/// "09:00" → morning, "14:00" → afternoon, "20:00" → evening.
PartOfDay partOfDay(String value) {
  final hour = int.tryParse(value.split(':').first) ?? 0;
  return hour < 12
      ? PartOfDay.morning
      : hour < 18
      ? PartOfDay.afternoon
      : PartOfDay.evening;
}

const _sky = {
  PartOfDay.morning: [Color(0xFFFFC9A3), Color(0xFFFF9FB6)],
  PartOfDay.afternoon: [Color(0xFF6DBDF2), Color(0xFFBFE6FF)],
  PartOfDay.evening: [Color(0xFF2A2C63), Color(0xFF5A3F87)],
};

const _star =
    'M0 -3.2 L0.9 -0.9 L3.2 0 L0.9 0.9 L0 3.2 L-0.9 0.9 L-3.2 0 L-0.9 -0.9 Z';
final _starPath = parseSvgPath(_star);
final _cloud = parseSvgPath(
  'M5 40 a6 6 0 0 1 8 -5 a8 8 0 0 1 15 2 a5 5 0 0 1 3 9 H8 a5 5 0 0 1 -3 -6 Z',
);
final _moon = parseSvgPath(
  'M27 11 A13 13 0 1 0 38.5 29.5 A10.8 10.8 0 1 1 27 11 Z',
);

class TimeArt extends StatelessWidget {
  const TimeArt({super.key, required this.time, this.size = 48});
  final PartOfDay time;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _TimeArtPainter(time)),
      ),
    ),
  );
}

class _TimeArtPainter extends CustomPainter {
  _TimeArtPainter(this.time);
  final PartOfDay time;

  static const _sun = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF3C4), Color(0xFFFFB93B)],
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48);
    const box = Rect.fromLTWH(0, 0, 48, 48);
    canvas.clipRRect(RRect.fromRectAndRadius(box, const Radius.circular(15)));
    final sky = _sky[time]!;
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(box),
    );
    Paint sunPaint(Offset c, double r) =>
        Paint()
          ..shader = _sun.createShader(Rect.fromCircle(center: c, radius: r));
    switch (time) {
      case PartOfDay.morning:
        canvas.drawCircle(
          const Offset(24, 35),
          17,
          Paint()..color = const Color(0x38FFFFFF),
        );
        canvas.drawCircle(
          const Offset(24, 35),
          11,
          sunPaint(const Offset(24, 35), 11),
        );
        canvas.drawRect(
          const Rect.fromLTRB(0, 35, 48, 48),
          Paint()..color = const Color(0xFFF0719A),
        );
        canvas.drawLine(
          const Offset(0, 35),
          const Offset(48, 35),
          Paint()
            ..color = const Color(0x80FFFFFF)
            ..strokeWidth = 1.2,
        );
        final line = Paint()
          ..color = const Color(0x73FFFFFF)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(10, 41), const Offset(22, 41), line);
        canvas.drawLine(const Offset(27, 44), const Offset(38, 44), line);
      case PartOfDay.afternoon:
        canvas.drawCircle(
          const Offset(25, 21),
          16,
          Paint()..color = const Color(0x40FFFFFF),
        );
        canvas.drawCircle(
          const Offset(25, 21),
          10.5,
          sunPaint(const Offset(25, 21), 10.5),
        );
        canvas.drawPath(_cloud, Paint()..color = const Color(0xF2FFFFFF));
      case PartOfDay.evening:
        canvas.drawPath(_moon, Paint()..color = const Color(0xFFFFE9A6));
        void star(double x, double y, double s, double o) {
          canvas.save();
          canvas.translate(x, y);
          canvas.scale(s);
          canvas.drawPath(
            _starPath,
            Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: o),
          );
          canvas.restore();
        }

        star(12, 13, 1, 0.95);
        star(38, 14, 0.7, 0.8);
        star(11, 34, 0.6, 0.7);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TimeArtPainter old) => old.time != time;
}
