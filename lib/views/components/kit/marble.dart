// The look the owner chose on 23 Dec 2026: "i like the design in c3 but the colors in c5" (Miro, section 12).
//
// COPIED FROM LOVABLE, NOT DRAWN HERE: project "Zeeba Health pages", src/routes/looks.tsx and src/styles.css.
//   The design (C3, "Pomegranate Marble", `.look-marble`): one arch on a white box with fine branching veins,
//   serif headings, Wren in the middle, rows with a hairline between them and no card, thin bars.
//   The colours (C5, "Painted Scarf", `.look-scarf`): blue 153CC5, crimson B90F36, gold DCAA32, ink 101014, white.
// Its phones are 300 wide; sizes here are its own times 1.31 (a 393 phone), and never under 13 for words.
// Not copied: its 7 to 10 point words, and the veins' wine red (gold here, as C5's own line drawing is).
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'icon.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';

/// Lovable's marble veins (its `Ornament kind="marble"`, drawn in a box 280 by 220), over the whole of [child].
class Marble extends StatelessWidget {
  const Marble({super.key, required this.child, this.opacity = 0.55});
  final Widget child;
  final double opacity;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Veins(ZColors.thread.withValues(alpha: opacity)),
    child: child,
  );
}

class _Veins extends CustomPainter {
  const _Veins(this.color);
  final Color color;

  static const _strong = <List<double>>[
    [-10, 15, 60, 50, 87, 42, 125, 83, 141, 120, 197, 134, 227, 176, 290, 191],
    [87, 42, 96, 0],
    [125, 83, 75, 111, 63, 148, 14, 173],
    [197, 134, 230, 103, 277, 108],
    [141, 120, 135, 160, 174, 198, 161, 225],
  ];
  static const _fine = <List<double>>[
    [-10, 20, 58, 55, 84, 49, 119, 87, 136, 124, 192, 139, 222, 183, 290, 196],
    [72, 112, 58, 144, 11, 166],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 280, y = size.height / 220;
    void draw(List<List<double>> lines, double width) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width;
      for (final l in lines) {
        final path = Path()..moveTo(l[0] * x, l[1] * y);
        for (var i = 2; i < l.length; i += 2) {
          path.lineTo(l[i] * x, l[i + 1] * y);
        }
        canvas.drawPath(path, paint);
      }
    }

    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    draw(_strong, 1.3);
    draw(_fine, 0.8);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Veins old) => old.color != color;
}

/// The small spaced label over a heading, with a picture before it when there is one.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.icon, this.color});
  final String text;
  final IconName? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? ZColors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          ZIcon(icon!, size: 17, color: c),
          const SizedBox(width: 9),
        ],
        Flexible(
          child: Txt(
            text,
            maxScale: 1.4,
            style: ZFont.medium.copyWith(
              fontSize: 13,
              height: 18 / 13,
              letterSpacing: 1.1,
              color: c,
            ),
          ),
        ),
      ],
    );
  }
}

/// A row with a hairline over it and no card: its words, a quiet line under them, and at the end a value, a
/// plus or an arrow.
class LineRow extends StatelessWidget {
  const LineRow({
    super.key,
    required this.label,
    required this.onPressed,
    this.caption,
    this.captionLines,
    this.value,
    this.valueColor,
    this.add,
    this.semanticsLabel,
    this.semanticsHint,
  });
  final String label;
  final VoidCallback onPressed;
  final String? caption;
  final int? captionLines;

  /// At the row's end: her number, large in [valueColor]; without a colour, a quiet count.
  final String? value;
  final Color? valueColor;

  /// "Add", with a plus after it, in place of the arrow.
  final String? add;
  final String? semanticsLabel;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: () {
      KitHaptics.selection();
      onPressed();
    },
    scale: false,
    semanticsLabel: semanticsLabel ?? [label, ?value, ?caption].join('. '),
    semanticsHint: semanticsHint,
    builder: (context, pressed, child) =>
        Opacity(opacity: pressed ? 0.5 : 1, child: child),
    child: Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ZColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(
                  label,
                  maxScale: 1.4,
                  style: ZFont.medium.copyWith(
                    fontSize: 16,
                    height: 22 / 16,
                    color: ZColors.ink,
                  ),
                ),
                if (caption != null)
                  Txt(
                    caption!,
                    maxLines: captionLines,
                    maxScale: 1.4,
                    style: ZFont.regular.copyWith(
                      fontSize: 14,
                      height: 19 / 14,
                      color: ZColors.ink2,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          if (value != null) ...[
            Txt(
              value!,
              maxLines: 1,
              maxScale: 1.3,
              style: ZFont.rounded.copyWith(
                fontSize: valueColor == null ? 17 : 24,
                height: valueColor == null ? 22 / 17 : 30 / 24,
                color: valueColor ?? ZColors.ink,
              ),
            ),
            const SizedBox(width: ZSpace.xs),
          ],
          if (add != null) ...[
            Txt(
              add!,
              maxLines: 1,
              maxScale: 1.3,
              style: ZFont.medium.copyWith(
                fontSize: 15,
                height: 20 / 15,
                color: ZColors.ink,
              ),
            ),
            const SizedBox(width: ZSpace.xxs),
            ZIcon('plus', size: 17, color: ZColors.ink),
          ] else
            ZIcon('chevron-right', size: 19, color: ZColors.ink2),
        ],
      ),
    ),
  );
}
