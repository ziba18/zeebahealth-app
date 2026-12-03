// The guided tour's picture: a dimmed screen with a spotlight on ONE control, Wren standing next to it and
// pointing, a bubble of eight words or fewer, and two big buttons ("Skip tour" is always there, so nobody is
// ever trapped). Steps and memory live in blocs/tour_bloc.dart (+ shared domain/tour.dart). Port of
// rn_legacy/components/zeeba/guide/TourOverlay.tsx; mounted once in MainShell's overlay Stack.
//
// How it is drawn: it fills the shell (RN: a full-window Modal) and converts each target's global rectangle
// (kit/tour_target.dart) into its own coordinates; the dim is one path with a rounded hole cut out of it
// (even-odd fill), which glides from one target to the next. Under Reduce Motion the hole jumps and nothing
// loops. While the tour runs, the dim takes every touch, so nothing underneath can be pressed by mistake (as in
// RN); when no tour is running it draws nothing and takes no taps.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/records_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const _dim = Color(0xA8080A16); // rgba(8,10,22,0.66)
const _wren = 96.0;
const _gutter = 16.0;

class TourOverlay extends StatefulWidget {
  const TourOverlay({super.key});

  @override
  State<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<TourOverlay>
    with TickerProviderStateMixin {
  late final TourBloc _bloc = context.read<TourBloc>();
  late final AnimationController _fade = AnimationController(vsync: this);
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late final Animation<double> _glideCurve = CurvedAnimation(
    parent: _glide,
    curve: Curves.easeOutCubic,
  );
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  /// Where the spotlight glides from and to (this widget's coordinates, padded). `_to` is the step's resting place.
  Rect? _from;
  Rect? _to;

  /// The step whose words are on screen.
  int? _shown;
  int? _handled;
  Size? _size;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_onTour);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bloc.step != null) unawaited(_goTo(_bloc.step));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The window changed size (rotation, browser resize): find the target again.
    final size = MediaQuery.sizeOf(context);
    if (_size != null && _size != size && _bloc.step != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_goTo(_bloc.step));
      });
    }
    _size = size;
    _syncRing();
  }

  bool get _reduce => MediaQuery.disableAnimationsOf(context);

  // After the frame that reacts to the change: the overlay has laid out by then, so it can measure.
  void _onTour() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final step = _bloc.step;
      if (step == _handled) return;
      unawaited(_goTo(step));
    });
  }

  void _syncRing() {
    if (_bloc.step == null || _reduce) {
      _ring.stop();
      _ring.value = 0;
    } else if (!_ring.isAnimating) {
      unawaited(_ring.repeat());
    }
  }

  /// Find the step's target, then glide the spotlight to it.
  Future<void> _goTo(int? step) async {
    _handled = step;
    final seq = ++_seq;
    if (step == null) {
      _glide.stop();
      _fade.value = 0;
      setState(() {
        _from = null;
        _to = null;
        _shown = null;
      });
      _syncRing();
      return;
    }
    final meta = tourSteps[step];
    final target = meta.target;
    // A couple of tries: the screen may still be settling when the tour opens.
    Rect? r;
    for (var i = 0; i < 4 && r == null; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted || seq != _seq) return;
      r = _measure(target);
    }
    if (!mounted || seq != _seq) return;
    if (r == null) {
      _bloc.next(); // nothing to point at: move on rather than point at nothing
      return;
    }
    final to = r.inflate(meta.pad);
    final start = _to;
    final reduce = _reduce;
    setState(() {
      _shown = step;
      _from = start ?? to;
      _to = to;
    });
    _syncRing();
    if (start == null || reduce) {
      _glide.value = 1;
      _fade.duration = Duration(milliseconds: reduce ? 0 : 220);
      unawaited(_fade.animateTo(1, curve: Curves.easeOutCubic));
      return;
    }
    _glide.value = 0;
    unawaited(_glide.forward());
  }

  /// The target's rectangle in this overlay's coordinates (the shell may not start at the window's corner).
  Rect? _measure(TourTarget t) {
    final global = TourTargets.measure(t);
    final box = context.findRenderObject();
    if (global == null ||
        global.width <= 0 ||
        global.height <= 0 ||
        box is! RenderBox ||
        !box.hasSize) {
      return null;
    }
    final topLeft = box.globalToLocal(global.topLeft);
    return topLeft & global.size;
  }

  @override
  void dispose() {
    _bloc.removeListener(_onTour);
    _fade.dispose();
    _glide.dispose();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = context.select((TourBloc b) => b.step);
    // Today's first step reads differently once today is already on the record (the slider is put away then).
    final doneToday = context.select(
      (RecordsBloc b) =>
          b.records.symptom.any((r) => r.data.date == todayKey()),
    );
    if (step == null) return const SizedBox.shrink();

    final shown = _shown;
    final meta = shown != null ? tourSteps[shown] : null;
    final from = _from, to = _to;

    return Positioned.fill(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _bloc.end();
        },
        child: FadeTransition(
          opacity: _fade,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              return Stack(
                children: [
                  // The dim takes every touch, so nothing underneath can be pressed by mistake.
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: RepaintBoundary(
                        child: meta != null && from != null && to != null
                            ? CustomPaint(
                                size: size,
                                painter: _DimPainter(
                                  _glideCurve,
                                  from,
                                  to,
                                  meta.radius,
                                ),
                              )
                            : const ColoredBox(color: _dim),
                      ),
                    ),
                  ),
                  if (meta != null && from != null && to != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _RingPainter(
                              _glideCurve,
                              _ring,
                              from,
                              to,
                              meta.radius,
                              pulse: !_reduce,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (meta != null && to != null)
                    _callout(
                      size,
                      to,
                      shown!,
                      shown == 0 && doneToday
                          ? 'guide.tour_today_done'.tr()
                          : meta.text,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // Wren stands between the bubble and the target, on whichever side has more room, and points at the target.
  Widget _callout(Size size, Rect target, int shown, String text) {
    final insets = MediaQuery.paddingOf(context);
    final w = size.width, h = size.height;
    const wrenH = _wren * wrenAspect;
    final spaceBelow = h - insets.bottom - target.bottom;
    final spaceAbove = target.top - insets.top;
    final below = spaceBelow >= wrenH + 150 || spaceBelow >= spaceAbove;
    final wrenLeft = (target.center.dx - _wren / 2).clamp(
      _gutter,
      (w - _gutter - _wren).clamp(_gutter, double.infinity),
    );
    final last = shown == tourSteps.length - 1;
    final tailLeft = (wrenLeft - _gutter + _wren / 2 - 8).clamp(
      26.0,
      (w - _gutter * 2 - 42).clamp(26.0, double.infinity),
    );

    final wren = Padding(
      padding: EdgeInsets.only(left: wrenLeft - _gutter),
      child: SizedBox(
        width: _wren,
        child: Wren(
          mood: WrenMood.point,
          pointAt: below ? WrenPointAt.up : WrenPointAt.down,
          size: _wren,
          decorative: true,
        ),
      ),
    );
    final bubble = Pop(
      key: ValueKey(shown),
      from: 0.94,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _Bubble(
                text: text,
                shown: shown,
                last: last,
                onSkip: _bloc.end,
                onNext: last ? _bloc.end : _bloc.next,
              ),
              Positioned(
                left: tailLeft,
                top: below ? -7 : null,
                bottom: below ? null : -7,
                child: Transform.rotate(
                  angle: 0.785398, // 45°
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: ZColors.surface,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: below
          ? [wren, const SizedBox(height: 4), bubble]
          : [bubble, const SizedBox(height: 4), wren],
    );
    return Positioned(
      left: 0,
      right: 0,
      top: below
          ? (target.bottom + 6).clamp(
              0.0,
              (h - insets.bottom - 300).clamp(0.0, double.infinity),
            )
          : null,
      bottom: below
          ? null
          : (h - target.top + 6).clamp(
              0.0,
              (h - insets.top - 300).clamp(0.0, double.infinity),
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        child: column,
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.shown,
    required this.last,
    required this.onSkip,
    required this.onNext,
  });
  final String text;
  final int shown;
  final bool last;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: ZColors.cardBorder),
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 2),
              blurRadius: 6,
              color: Color(0x1F000000),
            ),
            BoxShadow(
              offset: Offset(0, 16),
              blurRadius: 40,
              color: Color(0x47000000),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt(
              text,
              variant: TxtVariant.title,
              header: true,
              style: const TextStyle(
                fontSize: 22,
                height: 28 / 22,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: ZSpace.sm),
            Semantics(
              container: true,
              label: 'guide.tour_step_a11y'.tr(
                namedArgs: {
                  'n': '${shown + 1}',
                  'total': '${tourSteps.length}',
                },
              ),
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 0; i < tourSteps.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      width: i == shown ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == shown ? ZColors.accent : ZColors.hairline,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: ZSpace.sm + ZSpace.xxs),
            Row(
              children: [
                if (!last) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Button(
                      label: 'guide.skip_tour'.tr(),
                      variant: ButtonVariant.text,
                      onPressed: onSkip,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpace.md,
                      ),
                    ),
                  ),
                  const SizedBox(width: ZSpace.xs),
                ],
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Button(
                      label: (last ? 'guide.done' : 'guide.next').tr(),
                      onPressed: onNext,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Rect _lerpRect(Rect a, Rect b, double t) => Rect.lerp(a, b, t)!;

RRect _rrect(Rect r, double radius) {
  final rad = radius.clamp(0, (r.shortestSide / 2)).toDouble();
  return RRect.fromRectAndRadius(r, Radius.circular(rad));
}

/// The dim with a rounded hole (even-odd fill).
class _DimPainter extends CustomPainter {
  _DimPainter(this.t, this.from, this.to, this.radius) : super(repaint: t);
  final Animation<double> t;
  final Rect from;
  final Rect to;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = _lerpRect(from, to, t.value);
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(_rrect(hole, radius));
    canvas.drawPath(path, Paint()..color = _dim);
  }

  @override
  bool shouldRepaint(_DimPainter old) =>
      old.from != from || old.to != to || old.radius != radius || old.t != t;
}

/// A white ring round the spotlight, and a slow pulse out of it: "this one".
class _RingPainter extends CustomPainter {
  _RingPainter(
    this.t,
    this.ring,
    this.from,
    this.to,
    this.radius, {
    required this.pulse,
  }) : super(repaint: Listenable.merge([t, ring]));
  final Animation<double> t;
  final Animation<double> ring;
  final Rect from;
  final Rect to;
  final double radius;
  final bool pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = _lerpRect(from, to, t.value);
    final rad = radius.clamp(0, hole.height / 2).toDouble();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFFFFFFFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(hole.deflate(1.25), Radius.circular(rad)),
      stroke,
    );
    if (!pulse) return;
    // 1400 ms out, then a 400 ms rest (RN loop of timing + delay).
    final v = (ring.value * 1800 / 1400).clamp(0.0, 1.0);
    final e = Curves.easeOutCubic.transform(v);
    final opacity = 0.7 * (1 - e);
    if (opacity <= 0) return;
    final scale = 1 + 0.12 * e;
    final grown = Rect.fromCenter(
      center: hole.center,
      width: hole.width * scale,
      height: hole.height * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        grown.deflate(1.25 * scale),
        Radius.circular(rad * scale),
      ),
      stroke
        ..strokeWidth = 2.5 * scale
        ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.from != from ||
      old.to != to ||
      old.radius != radius ||
      old.pulse != pulse ||
      old.t != t ||
      old.ring != ring;
}
