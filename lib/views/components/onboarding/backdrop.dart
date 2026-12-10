// Port of rn_legacy/components/zeeba/onboarding/Backdrop.tsx.
// The calm moving background behind the first-run screens: three very soft glows that drift slowly.
// Each glow is one radial gradient moved with plain transforms (one AnimatedBuilder per glow with the glow as
// its `child`, so only the transform changes per frame). They stand still under Reduce Motion.
// Light colours only: the Flutter tokens (ZColors) have one palette; RN's dark values are noted beside them.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color, required this.opacity});
  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.42),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
    ),
  );
}

/// A soft pool of light for Wren or a picture to stand on, so it lifts off the moving background.
/// Must be a direct child of a `Stack`: it fills the stack and overflows it, centred, at [size].
class Halo extends StatelessWidget {
  const Halo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: OverflowBox(
          minWidth: size,
          maxWidth: size,
          minHeight: size,
          maxHeight: size,
          // Light: a white lift behind the art. Dark: a faint warm one (#FFB08A at 0.2, as in RN); white at
          // 0.95 on the dark page was a hard grey disc (seen on a phone, 10 Dec 2026).
          child: _Glow(
            size: size,
            color: ZTheme.dark
                ? const Color(0xFFFFB08A)
                : const Color(0xFFFFFFFF),
            opacity: ZTheme.dark ? 0.2 : 0.95,
          ),
        ),
      ),
    ),
  );
}

enum GlowStrength { full, soft }

/// `strength`: full for the welcome and celebration screens, soft for screens with a form or a question
/// (one faint glow at the top, so the content stays the loudest thing).
class GlowBackdrop extends StatefulWidget {
  const GlowBackdrop({super.key, this.strength = GlowStrength.full});
  final GlowStrength strength;

  @override
  State<GlowBackdrop> createState() => _GlowBackdropState();
}

class _GlowBackdropState extends State<GlowBackdrop>
    with TickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9000),
  );
  late final AnimationController _b = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 13000),
  );
  late final Animation<double> _ea = CurvedAnimation(
    parent: _a,
    curve: Curves.easeInOutSine,
  );
  late final Animation<double> _eb = CurvedAnimation(
    parent: _b,
    curve: Curves.easeInOutSine,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _a
        ..stop()
        ..value = 0.5;
      _b
        ..stop()
        ..value = 0.5;
    } else {
      if (!_a.isAnimating) _a.repeat(reverse: true);
      if (!_b.isAnimating) _b.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Widget _blob(
    Animation<double> v,
    double left,
    double top,
    double x,
    double y,
    double s,
    Widget glow,
  ) => Positioned(
    left: left,
    top: top,
    child: AnimatedBuilder(
      animation: v,
      child: glow,
      builder: (context, child) {
        final t = v.value;
        return Transform.translate(
          offset: Offset(-x + 2 * x * t, y - 2 * y * t),
          child: Transform.scale(scale: 1 + (s - 1) * t, child: child),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = math.min(size.width, 600.0);
    final k = widget.strength == GlowStrength.soft ? 0.55 : 1.0;
    final big = w * 1.25;
    final mid = w * 1.05;
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ClipRect(
            child: RepaintBoundary(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // RN dark: #C81E55 at 0.34.
                  _blob(
                    _ea,
                    -big * 0.38,
                    -big * 0.42,
                    18,
                    14,
                    1.1,
                    _Glow(
                      size: big,
                      color: const Color(0xFFE8628A),
                      opacity: 0.30 * k,
                    ),
                  ),
                  if (widget.strength == GlowStrength.full) ...[
                    // RN dark: #FF9468 at 0.2.
                    _blob(
                      _eb,
                      w - mid * 0.56,
                      size.height * 0.22,
                      -22,
                      20,
                      1.14,
                      _Glow(
                        size: mid,
                        color: const Color(0xFFFFB08A),
                        opacity: 0.3,
                      ),
                    ),
                    // RN dark: #5B5FD6 at 0.16.
                    _blob(
                      _ea,
                      -mid * 0.5,
                      size.height * 0.56,
                      24,
                      -16,
                      1.08,
                      _Glow(
                        size: mid,
                        color: const Color(0xFFF9B4C6),
                        opacity: 0.26,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
