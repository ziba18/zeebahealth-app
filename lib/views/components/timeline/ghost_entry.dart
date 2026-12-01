// Decorative "where your notes will land" card for an empty Timeline: a faded, dashed outline of an entry (date
// line, two text lines, score pill). Hidden from screen readers, no words about the body, so nothing in it can be
// read as a symptom or a finding. Port of rn_legacy/components/zeeba/timeline/GhostEntry.tsx (the RN Evidence
// screen imports it but does not currently show it; kept for parity).
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';

class GhostEntry extends StatelessWidget {
  const GhostEntry({super.key, this.width = 260});
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(width, width * 112 / 260),
        painter: const _GhostPainter(),
      ),
    ),
  );
}

class _GhostPainter extends CustomPainter {
  const _GhostPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 260);
    RRect rr(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    final card = rr(1, 1, 258, 110, 18);
    canvas.drawRRect(card, Paint()..color = ZColors.surface);
    // Dashed outline (6 on, 5 off).
    final stroke = Paint()
      ..color = ZColors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in (Path()..addRRect(card)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 11) {
        canvas.drawPath(metric.extractPath(d, d + 6), stroke);
      }
    }
    canvas.drawCircle(const Offset(28, 26), 7, Paint()..color = ZColors.sunken);
    canvas.drawRRect(rr(44, 21, 84, 10, 5), Paint()..color = ZColors.sunken);
    canvas.drawRRect(rr(20, 46, 200, 10, 5), Paint()..color = ZColors.hairline);
    canvas.drawRRect(rr(20, 64, 150, 10, 5), Paint()..color = ZColors.hairline);
    canvas.drawRRect(
      rr(20, 84, 78, 18, 9),
      Paint()..color = ZColors.accentTint,
    );
  }

  @override
  bool shouldRepaint(_GhostPainter oldDelegate) => false;
}
