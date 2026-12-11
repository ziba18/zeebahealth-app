// Wren, the knitted hot-water bottle. Port of rn_legacy/components/zeeba/Wren.tsx.
// Since 23 Nov 2026 (owner: "keep wren knitted everywhere") Wren is ONE picture: the knitted plush made in ChatGPT
// (design/gpt-images-2026-11-23/zeeba-gpt-10-wren-knitted.png), cut out from its white background. The drawn,
// posed Wren this replaces is in git (`git show 6ca38f4:components/zeeba/Wren.tsx`).
// The props are unchanged, so every screen keeps working. A photograph has one pose (one mitten waving, one
// down), so `mood` no longer changes the face or the arms: it only changes how Wren moves (asleep = slower
// breathing, wave = a small sway). `pointAt` is accepted and ignored.
// Rules that still hold: Wren reacts to recording, never to the pain number; never on the Doctor tab or the PDF.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'kit_haptics.dart';
import 'press_spring.dart';

enum WrenMood {
  idle,
  happy,
  listening,
  comfort,
  proud,
  sleepy,
  wave,
  point,
  thinking,
}

enum WrenPointAt { left, right, up, down }

const _source = 'assets/wren/wren-knitted.png';

/// Height ÷ width of the picture, for callers that lay Wren out by height.
const double wrenAspect = 720 / 717;

/// The one Wren that travels between screens (12 Dec 2026): the Wren of the opening screen, the welcome screen
/// and "You're all set" flies to her place beside the greeting on Today, instead of one Wren vanishing and
/// another appearing. Use at most once per screen.
const wrenHeroTag = 'zeeba-wren';

/// [wren] at [size], taking part in that flight. The picture scales with the box while it travels, since the
/// two ends are different sizes.
Widget wrenHero({required double size, required Widget wren}) =>
    SizedBox.square(
      dimension: size,
      child: Hero(
        tag: wrenHeroTag,
        // A straight, eased line. (The default bends the path into an arc, which read as a wobble next to the
        // page fading in.)
        createRectTween: (a, b) => RectTween(begin: a, end: b),
        // She travels as a still picture: a moving Wren here would start her breathing and hop again from
        // the beginning mid-flight, and the picture is already decoded, so nothing loads on the way.
        flightShuttleBuilder: (_, _, _, _, _) => const FittedBox(
          child: RepaintBoundary(
            child: Wren(size: 160, decorative: true, animated: false),
          ),
        ),
        child: FittedBox(child: wren),
      ),
    );

class Wren extends StatefulWidget {
  const Wren({
    super.key,
    this.mood = WrenMood.idle,
    this.size = 120,
    this.animated = true,
    this.decorative = false,
    this.pointAt,
    this.interactive = false,
    this.onPressed,
  });

  final WrenMood mood;

  /// Rendered width in points. Height follows the picture (about the same as the width).
  final double size;

  /// Breathing and the other small movements (off automatically under Reduce Motion).
  final bool animated;

  /// Hidden from screen readers: use when nearby text already says the same thing.
  final bool decorative;

  /// Kept for callers; the picture has one pose.
  final WrenPointAt? pointAt;

  /// Tapping Wren gives a little hop. Off by default.
  final bool interactive;
  final VoidCallback? onPressed;

  @override
  State<Wren> createState() => _WrenState();
}

class _WrenState extends State<Wren> with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(vsync: this);
  late final Animation<double> _breathCurve = CurvedAnimation(
    parent: _breath,
    curve: Curves.easeInOutSine,
  );
  late final AnimationController _hop = AnimationController.unbounded(
    vsync: this,
  );
  bool _moving = false;

  Duration get _breathDuration => Duration(
    milliseconds: widget.mood == WrenMood.sleepy
        ? 3200
        : widget.mood == WrenMood.happy || widget.mood == WrenMood.proud
        ? 1500
        : 2100,
  );

  // Breathing: slower asleep, a touch quicker when happy or proud.
  void _syncBreath() {
    _moving = widget.animated && !MediaQuery.disableAnimationsOf(context);
    if (!_moving) {
      _breath.stop();
      _breath.value = 0;
      return;
    }
    _breath.duration = _breathDuration;
    _breath.repeat(reverse: true);
  }

  Future<void> _doHop() async {
    if (!_moving) return;
    _hop.value = 0;
    try {
      await _hop
          .animateTo(
            1,
            duration: const Duration(milliseconds: 370),
            curve: Curves.easeOutQuad,
          )
          .orCancel;
      await springTo(_hop, 0, ZSprings.wrenLand).orCancel;
    } on TickerCanceled {
      // disposed or re-hopped
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBreath();
  }

  @override
  void didUpdateWidget(Wren old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood || old.animated != widget.animated) {
      _syncBreath();
    } // A new mood gets a small hop, so Wren still visibly answers what she did.
    if (old.mood != widget.mood) _doHop();
  }

  @override
  void dispose() {
    _breath.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final h = size * wrenAspect;
    final sway = widget.mood == WrenMood.wave
        ? 2.5
        : widget.mood == WrenMood.sleepy
        ? 0.0
        : 1.0;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final image = Image.asset(
      _source,
      width: size,
      height: h,
      fit: BoxFit.contain,
      // One decoded picture for every Wren up to 192 wide (was one per size): a Wren of a new size no longer
      // decodes the image again, which showed as a blank frame and a hitch when she landed on Today.
      cacheWidth: ((size <= 192 ? 192 : size) * dpr).round(),
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    final figure = RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_breathCurve, _hop]),
        builder: (context, child) {
          final b = _breathCurve.value;
          final dy = -size * 0.012 * b - size * 0.09 * _hop.value;
          final rot = (-sway + 2 * sway * b) * math.pi / 180;
          // Origin at the bottom centre (RN transformOrigin '50% 100%').
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(1, 1 + 0.018 * b, 1)
                ..rotateZ(rot),
              child: child,
            ),
          );
        },
        child: image,
      ),
    );
    final box = SizedBox(width: size, height: h, child: figure);
    final label = 'kit.wren_label'.tr();
    if (widget.interactive || widget.onPressed != null) {
      return Semantics(
        excludeSemantics: widget.decorative,
        child: PressSpring(
          scale: false,
          button: widget.onPressed != null && !widget.decorative,
          semanticsLabel: widget.decorative ? null : label,
          onPressed: () {
            KitHaptics.light();
            _doHop();
            widget.onPressed?.call();
          },
          child: box,
        ),
      );
    }
    if (widget.decorative) return ExcludeSemantics(child: box);
    return Semantics(image: true, label: label, child: box);
  }
}
