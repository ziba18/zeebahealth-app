// Motion kit (11 Nov 2026): the small set of moving pieces every screen shares, so the app moves in one voice.
// Port of rn_legacy/components/zeeba/motion.tsx. Built on AnimationController (no animation packages).
// Everything here stands still under Reduce Motion (MediaQuery.disableAnimations).
//
//   Pop            scale 0.9 → 1 with a fade, once on mount
//   Rise           fade + short rise, staggered by `index`
//   PressScale     a pressable that springs to 0.97, with a haptic
//   Confetti       a one-off celebration burst (milestones only, never for a symptom entry)
//   CountUp        a number that counts up to its value
//   ProgressSteps  segmented progress for onboarding
//   Pulse          a soft halo behind the one thing to tap next
//   WrenSays       Wren with a speech bubble
import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/router/routes.dart';

import '../../../styles/tokens.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';
import 'wren.dart';

bool _reduce(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Scale 0.9 → 1 with a fade, once on mount. For things that arrive: a card, a tick, a bubble.
class Pop extends StatefulWidget {
  const Pop({
    super.key,
    this.delay = Duration.zero,
    this.from = 0.9,
    required this.child,
  });
  final Duration delay;
  final double from;
  final Widget child;

  @override
  State<Pop> createState() => _PopState();
}

class _PopState extends State<Pop> with TickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _o = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 370),
  );
  late final Animation<double> _oc = CurvedAnimation(
    parent: _o,
    curve: Curves.easeOutCubic,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_reduce(context)) {
      _t.value = 1;
      _o.value = 1;
      return;
    }
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      springTo(_t, 1, ZSprings.arrive);
      _o.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _t.dispose();
    _o.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _oc,
    child: AnimatedBuilder(
      animation: _t,
      builder: (context, child) => Transform.scale(
        scale: widget.from + (1 - widget.from) * _t.value,
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Fade + rise, staggered by `index` (60 ms apart, capped so long lists never lag).
class Rise extends StatefulWidget {
  const Rise({
    super.key,
    this.index = 0,
    this.delay = Duration.zero,
    this.distance = 14,
    required this.child,
  });
  final int index;
  final Duration delay;
  final double distance;
  final Widget child;

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends State<Rise> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _c = CurvedAnimation(
    parent: _t,
    curve: Curves.easeOutCubic,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_reduce(context)) {
      _t.value = 1;
      return;
    }
    _timer = Timer(
      widget.delay + Duration(milliseconds: widget.index.clamp(0, 8) * 60),
      () {
        if (mounted) _t.forward();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _c,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, widget.distance * (1 - _c.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

enum PressHaptic { selection, light, none }

/// A pressable that presses in with a spring. Use for cards and big choices; `Button` already has its own.
class PressScale extends StatelessWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onPressed,
    this.to = 0.97,
    this.haptic = PressHaptic.light,
    this.disabled = false,
    this.semanticsLabel,
    this.semanticsHint,
    this.selected,
    this.checked,
    this.button = true,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final double to;
  final PressHaptic haptic;
  final bool disabled;
  final String? semanticsLabel;
  final String? semanticsHint;
  final bool? selected;
  final bool? checked;
  final bool button;

  @override
  Widget build(BuildContext context) => PressSpring(
    to: to,
    disabled: disabled,
    semanticsLabel: semanticsLabel,
    semanticsHint: semanticsHint,
    selected: selected,
    checked: checked,
    button: button,
    onPressed: () {
      if (haptic == PressHaptic.selection) {
        KitHaptics.selection();
      } else if (haptic == PressHaptic.light) {
        KitHaptics.light();
      }
      onPressed?.call();
    },
    child: child,
  );
}

// Fixed celebration colours (brand raspberry and peach, Wren's pink, a warm gold, the mint from dark mode).
const _confettiColors = [
  Color(0xFFC81E55),
  Color(0xFFFF9468),
  Color(0xFFFFC857),
  Color(0xFFF08BA3),
  Color(0xFF8FE3C8),
  Color(0xFF7A1F3A),
];

class _Piece {
  _Piece(
    this.dx,
    this.peak,
    this.fall,
    this.spin,
    this.size,
    this.color,
    this.round,
    this.delay,
  );
  final double dx, peak, fall, spin, size;
  final Color color;
  final bool round;
  final double delay;
}

/// A single celebration burst. Bump `fire` to play it. It fills the space it is given and ignores touches:
/// put it in a Stack as `Positioned.fill(child: Confetti(fire: n))` over the area to cover.
/// For milestones of the record only: never for a symptom entry.
class Confetti extends StatefulWidget {
  const Confetti({
    super.key,
    required this.fire,
    this.count = 36,
    this.originY = 0.36,
  });
  final int fire;
  final int count;
  final double originY;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  List<_Piece> _pieces = const [];
  bool _running = false;

  @override
  void didUpdateWidget(Confetti old) {
    super.didUpdateWidget(old);
    if (widget.fire != old.fire && widget.fire != 0 && !_reduce(context)) {
      _play();
    }
  }

  void _play() {
    final r = math.Random();
    _pieces = List.generate(widget.count, (i) {
      final angle = (-math.pi / 2) + (r.nextDouble() - 0.5) * math.pi * 1.15;
      final power = 110 + r.nextDouble() * 150;
      return _Piece(
        math.cos(angle) * power * 1.15,
        math.sin(angle) * power - 40,
        180 + r.nextDouble() * 220,
        (r.nextDouble() - 0.5) * 1080,
        7 + r.nextDouble() * 7,
        _confettiColors[i % _confettiColors.length],
        i % 3 == 0,
        r.nextDouble() * 0.08,
      );
    });
    setState(() => _running = true);
    _t.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted) setState(() => _running = false);
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_running || _reduce(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_t, _pieces, widget.originY),
          ),
        ),
      ),
    );
  }
}

/// Piecewise-linear interpolation (RN Animated.interpolate with clamping).
double _lerp(double t, List<double> input, List<double> output) {
  if (t <= input.first) return output.first;
  for (var i = 1; i < input.length; i++) {
    if (t <= input[i]) {
      final span = input[i] - input[i - 1];
      final f = span == 0 ? 1.0 : (t - input[i - 1]) / span;
      return output[i - 1] + (output[i] - output[i - 1]) * f;
    }
  }
  return output.last;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.pieces, this.originY) : super(repaint: t);
  final Animation<double> t;
  final List<_Piece> pieces;
  final double originY;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final ox = size.width / 2, oy = size.height * originY;
    for (final p in pieces) {
      final d = p.delay;
      final a = _lerp(v, [0, d + 0.02, 0.75, 1], [0, 1, 1, 0]);
      if (a <= 0) continue;
      final x = _lerp(v, [0, d, 0.45, 1], [0, 0, p.dx * 0.82, p.dx]);
      final y = _lerp(v, [0, d, 0.32, 1], [0, 0, p.peak, p.peak + p.fall]);
      final w = p.size, h = p.round ? p.size : p.size * 0.5;
      canvas.save();
      // RN anchors the piece's top-left at the origin, then transforms around its centre.
      canvas.translate(ox + x + w / 2, oy + y + h / 2);
      canvas.rotate(p.spin * v * math.pi / 180);
      final paint = Paint()..color = p.color.withValues(alpha: a);
      final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(p.round ? w / 2 : 2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.pieces != pieces || old.originY != originY;
}

/// A number that counts up to `value` (once, and again whenever the value changes).
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    this.duration = const Duration(milliseconds: 650),
    this.from,
    this.format,
    this.variant = TxtVariant.metric,
    this.color,
    this.style,
  });

  final num value;
  final Duration duration;
  final num? from;
  final String Function(num n)? format;
  final TxtVariant variant;
  final Color? color;
  final TextStyle? style;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _c = CurvedAnimation(
    parent: _t,
    curve: Curves.easeOutCubic,
  );
  late num _start = widget.from ?? 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  @override
  void didUpdateWidget(CountUp old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _start = _shown(old.value);
      _t.duration = widget.duration;
      _run();
    }
  }

  void _run() {
    if (_reduce(context) || !widget.value.isFinite) {
      _t.value = 1;
      return;
    }
    _t.forward(from: 0);
  }

  num _shown(num target) =>
      _t.value >= 1 ? target : (_start + (target - _start) * _c.value).round();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.format ?? (n) => '$n';
    return Semantics(
      label: f(widget.value),
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Txt(
          f(_shown(widget.value)),
          variant: widget.variant,
          color: widget.color,
          style: widget.style,
        ),
      ),
    );
  }
}

class _Segment extends StatefulWidget {
  const _Segment({required this.filled});
  final bool filled;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.filled ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Segment old) {
    super.didUpdateWidget(old);
    if (old.filled == widget.filled) return;
    final to = widget.filled ? 1.0 : 0.0;
    if (_reduce(context)) {
      _t.value = to;
    } else {
      springTo(_t, to, ZSprings.segment);
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: ColoredBox(
      color: ZColors.sunken,
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) => Transform(
          alignment: Alignment.centerLeft,
          transform: Matrix4.diagonal3Values(_t.value.clamp(0.0, 1.2), 1, 1),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ZColors.accent,
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          child: SizedBox.expand(),
        ),
      ),
    ),
  );
}

/// Segmented progress: one segment per step; the current one fills with a spring. `current` starts at 1.
class ProgressSteps extends StatelessWidget {
  const ProgressSteps({super.key, required this.total, required this.current});
  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'kit.step_of'.tr(
        namedArgs: {'step': '$current', 'total': '$total'},
      ),
      value: '$current',
      excludeSemantics: true,
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: _Segment(filled: i + 1 <= current)),
            ],
          ],
        ),
      ),
    );
  }
}

/// A soft halo that breathes behind its child: "tap this next". One per screen at most.
class Pulse extends StatefulWidget {
  const Pulse({
    super.key,
    this.active = true,
    this.color,
    this.radius = ZRadii.pill,
    required this.child,
  });
  final bool active;

  /// Null = the accent of the palette showing.
  final Color? color;
  final double radius;
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  // 1500 ms out, then a 500 ms rest, looped: one 2000 ms controller with the rest folded into the curve.
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  late final Animation<double> _c = CurvedAnimation(
    parent: _t,
    curve: const Interval(0, 0.75, curve: Curves.easeOutCubic),
  );

  void _sync() {
    if (widget.active && !_reduce(context)) {
      if (!_t.isAnimating) _t.repeat();
    } else {
      _t.stop();
      _t.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Pulse old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.active && !_reduce(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (on)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, child) {
                    final v = _t.value >= 0.75 ? 1.0 : _c.value;
                    return Opacity(
                      opacity: 0.28 * (1 - v),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(
                          1 + 0.07 * v,
                          1 + 0.38 * v,
                          1,
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.color ?? ZColors.accent,
                      borderRadius: BorderRadius.circular(widget.radius),
                    ),
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}

enum WrenSaysSide { left, top }

/// Wren with a speech bubble. Wren is decorative here (the bubble's text is what a screen reader reads).
/// `side: left`: Wren on the left, bubble to the right (question screens, Today's greeting).
/// `side: top`: Wren above, bubble below, centred (welcome and celebration moments).
/// The bubble pops in again each time `text` changes. Wren never says anything medical.
class WrenSays extends StatelessWidget {
  const WrenSays({
    super.key,
    required this.text,
    this.mood = WrenMood.idle,
    this.pointAt,
    this.size = 88,
    this.side = WrenSaysSide.left,
    this.textVariant = TxtVariant.headline,
    this.header = false,
    this.onWrenPressed,
    this.bubblePadding,
    this.child,
    this.hero = false,
  });

  final String text;
  final WrenMood mood;
  final WrenPointAt? pointAt;
  final double size;
  final WrenSaysSide side;

  /// This Wren is the one that flies in from the screen before (see [wrenHero]). Today's greeting only.
  final bool hero;
  final TxtVariant textVariant;

  /// Mark the bubble's text as the screen's heading.
  final bool header;
  final VoidCallback? onWrenPressed;
  final EdgeInsetsGeometry? bubblePadding;

  /// Extra content inside the bubble, under the text.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final left = side == WrenSaysSide.left;
    final plainWren = Wren(
      mood: mood,
      pointAt: pointAt,
      size: size,
      decorative: true,
      interactive: onWrenPressed == null,
      onPressed: onWrenPressed,
    );
    final wren = hero ? wrenHero(size: size, wren: plainWren) : plainWren;
    final bubble = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: left ? -6 : 0,
          right: left ? null : 0,
          top: left ? 0 : -6,
          bottom: left ? 0 : null,
          child: Align(
            alignment: left ? Alignment.centerLeft : Alignment.topCenter,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: ZColors.surface,
                  borderRadius: BorderRadius.circular(3),
                  border: Border(
                    left: BorderSide(color: ZColors.hairline, width: 0.5),
                    bottom: left
                        ? BorderSide(color: ZColors.hairline, width: 0.5)
                        : BorderSide.none,
                    top: left
                        ? BorderSide.none
                        : BorderSide(color: ZColors.hairline, width: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: () {
            /// Tab path → its visible title, so Profile's BackChevron can name the tab it came from.
            String tabTitleFor(String path) {
              if (path.startsWith(Routes.timeline)) {
                return 'kit.tab_evidence'.tr();
              }
              if (path.startsWith(Routes.charts)) return 'kit.tab_charts'.tr();
              if (path.startsWith(Routes.doctor)) return 'kit.tab_doctor'.tr();
              return 'kit.tab_today'.tr();
            }

            //move to profile screen
            final from = tabTitleFor(GoRouterState.of(context).uri.path);
            context.pushNamed(
              RouteNames.profile,
              queryParameters: {'from': from},
            );
          },
          child: Container(
            padding:
                bubblePadding ??
                const EdgeInsets.symmetric(
                  vertical: ZSpace.sm + 2,
                  horizontal: ZSpace.md,
                ),
            decoration: BoxDecoration(
              color: ZColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ZColors.hairline, width: 0.5),
              boxShadow: const [
                BoxShadow(
                  offset: Offset(0, 1),
                  blurRadius: 2,
                  color: Color(0x0D000000),
                ),
                BoxShadow(
                  offset: Offset(0, 8),
                  blurRadius: 24,
                  color: Color(0x14000000),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(text, variant: textVariant, header: header),
                if (child != null) ...[
                  const SizedBox(height: ZSpace.xs),
                  child!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
    final popped = Pop(key: ValueKey(text), from: 0.92, child: bubble);
    if (left) {
      return Row(
        children: [
          wren,
          const SizedBox(width: ZSpace.xs),
          Expanded(child: popped),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wren,
        const SizedBox(height: ZSpace.sm),
        popped,
      ],
    );
  }
}
