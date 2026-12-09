// The app's 0–10 scale as a slider (owner, 10 Nov 2026). Port of rn_legacy/components/zeeba/kit-parts/PainSlider.tsx.
// Research behind each choice:
//  - 0–10 numeric scale with verbal anchors at the ends only (IMMPACT core measure; "No pain" … "Worst pain
//    imaginable"). No words in between: mild/moderate/severe are labels of ours, not hers.
//  - Snaps to whole numbers and always shows the number (phone sliders are valid but suffer finger slip and
//    imprecision; a visible integer fixes both). Each step gives a selection haptic.
//  - Nothing pre-selected: no thumb until she touches it, so a default position can't anchor her answer.
//  - The track is the pain ramp, filled up to her number; the thumb carries the digit, so colour is never the
//    only signal. Tap anywhere on the track, or drag.
//  - VoiceOver / TalkBack: an adjustable control (swipe up/down); web: arrow keys, Home/End, Delete.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'field_label.dart';
import 'icon.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';

// Two sizes. `large` is Today's check-in: a thumb you can't miss, the digits printed under the track so it is
// plain where to tap, and (with `readout`) the number very big between a minus and a plus button, so the same
// answer can be given by dragging, by tapping the track, or by tapping a button (WCAG 2.5.7: never drag-only).
enum PainSliderSize { regular, large }

class _Dims {
  const _Dims(this.thumb, this.track, this.hit, this.num, this.digits);
  final double thumb, track, hit, num, digits;
}

const _dims = {
  PainSliderSize.regular: _Dims(34, 10, 52, 14, 0),
  PainSliderSize.large: _Dims(46, 18, 58, 19, 20),
};

/// A 56 pt round minus / plus button beside the big number.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.disabled,
  });
  final String icon;
  final String label;
  final VoidCallback onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.4 : 1,
      child: PressSpring(
        onPressed: onPressed,
        disabled: disabled,
        to: 0.92,
        semanticsLabel: label,
        builder: (context, pressed, child) => Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pressed ? ZColors.hairline : ZColors.sunken,
          ),
          alignment: Alignment.center,
          child: child,
        ),
        child: ZIcon(icon, size: 24, color: ZColors.ink),
      ),
    );
  }
}

class PainSlider extends StatefulWidget {
  const PainSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.showLabel = true,
    this.minLabel,
    this.maxLabel,
    this.readout = false,
    this.clearable = false,
    this.size = PainSliderSize.regular,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  /// Read by screen readers; shown above as a FieldLabel unless showLabel is false.
  final String? label;
  final bool showLabel;

  /// One line under the visible label saying what the number means ("How strong it is most of the time").
  final String? hint;

  /// Default "None" / "Worst imaginable".
  final String? minLabel;
  final String? maxLabel;

  /// Large "6/10" readout above the track, between a minus and a plus button (the Today check-in).
  final bool readout;

  /// Small "Clear" link once a number is set (fields where no answer is a valid answer).
  final bool clearable;

  /// `large`: bigger thumb and track, digits under the track (the Today check-in).
  final PainSliderSize size;

  @override
  State<PainSlider> createState() => _PainSliderState();
}

class _PainSliderState extends State<PainSlider>
    with SingleTickerProviderStateMixin {
  // Each new number lands with a small pop (thumb and readout), so every step is felt and seen.
  late final AnimationController _pop = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  final ValueNotifier<bool> _dragging = ValueNotifier(false);
  double _width = 0;
  int? _live; // the latest value we reported (the parent may not have rebuilt yet mid-drag)

  _Dims get _d => _dims[widget.size]!;

  @override
  void initState() {
    super.initState();
    _live = widget.value;
  }

  @override
  void didUpdateWidget(PainSlider old) {
    super.didUpdateWidget(old);
    _live = widget.value;
    if (old.value != widget.value &&
        widget.value != null &&
        !MediaQuery.disableAnimationsOf(context)) {
      _pop.value = 1.14;
      springTo(_pop, 1, ZSprings.pop);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _dragging.dispose();
    super.dispose();
  }

  int _valueAt(double x) {
    final usable = (_width - _d.thumb) < 1 ? 1.0 : _width - _d.thumb;
    return (((x - _d.thumb / 2) / usable) * 10).round().clamp(0, 10);
  }

  void _set(int? n) {
    if (n == _live) return;
    _live = n;
    KitHaptics.selection();
    widget.onChanged(n);
  }

  void _increment() => _set(_live == null ? 0 : (_live! + 1).clamp(0, 10));
  void _decrement() => _set(_live == null ? 0 : (_live! - 1).clamp(0, 10));

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowUp) {
      _increment();
    } else if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowDown) {
      _decrement();
    } else if (k == LogicalKeyboardKey.home) {
      _set(0);
    } else if (k == LogicalKeyboardKey.end) {
      _set(10);
    } else if (k == LogicalKeyboardKey.delete ||
        k == LogicalKeyboardKey.backspace) {
      _set(null);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    final v = widget.value;
    final name = widget.label ?? 'kit.slider_name'.tr();
    final minLabel = widget.minLabel ?? 'kit.slider_min'.tr();
    final maxLabel = widget.maxLabel ?? 'kit.slider_max'.tr();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.showLabel)
          FieldLabel(label: widget.label!, hint: widget.hint),
        if (widget.readout)
          Row(
            children: [
              _StepButton(
                icon: 'minus',
                label: 'kit.slider_lower'.tr(namedArgs: {'name': name}),
                disabled: v == 0,
                onPressed: _decrement,
              ),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: ExcludeSemantics(
                  child: SizedBox(
                    height: 70,
                    child: Center(
                      child: v == null
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Opacity(
                                    opacity: 0.55,
                                    child: Txt(
                                      'kit.slider_range'.tr(),
                                      style: ZFont.roundedBold.copyWith(
                                        fontSize: 28,
                                        height: 34 / 28,
                                        color: ZColors.ink3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Txt(
                                    'kit.slider_hint'.tr(),
                                    variant: TxtVariant.caption,
                                  ),
                                ],
                              ),
                            )
                          : ScaleTransition(
                              scale: _pop,
                              child: Txt.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: '$v'),
                                    TextSpan(
                                      text: '/10',
                                      style: ZFont.rounded.copyWith(
                                        fontSize: 22,
                                        height: 28 / 22,
                                        color: ZColors.ink2,
                                      ),
                                    ),
                                  ],
                                ),
                                style: ZFont.roundedBold.copyWith(
                                  fontSize: 64,
                                  height: 70 / 64,
                                  color: ZColors.ink,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              _StepButton(
                icon: 'plus',
                label: 'kit.slider_higher'.tr(namedArgs: {'name': name}),
                disabled: v == 10,
                onPressed: _increment,
              ),
            ],
          ),
        Semantics(
          slider: true,
          label: name,
          value: v == null
              ? 'kit.not_chosen'.tr()
              : 'kit.out_of_10'.tr(namedArgs: {'n': '$v'}),
          increasedValue: 'kit.out_of_10'.tr(
            namedArgs: {'n': '${v == null ? 0 : (v + 1).clamp(0, 10)}'},
          ),
          decreasedValue: 'kit.out_of_10'.tr(
            namedArgs: {'n': '${v == null ? 0 : (v - 1).clamp(0, 10)}'},
          ),
          onIncrease: _increment,
          onDecrease: _decrement,
          excludeSemantics: true,
          child: Focus(
            onKeyEvent: _onKey,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: SizedBox(
                height: d.hit + d.digits,
                child: LayoutBuilder(
                  builder: (context, c) {
                    _width = c.maxWidth.floorToDouble();
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      dragStartBehavior: DragStartBehavior.down,
                      onTapDown: (e) => _set(_valueAt(e.localPosition.dx)),
                      // Only a mostly-sideways move is claimed, so the page still scrolls under a vertical swipe.
                      onHorizontalDragStart: (e) {
                        _dragging.value = true;
                        _set(_valueAt(e.localPosition.dx));
                      },
                      onHorizontalDragUpdate: (e) =>
                          _set(_valueAt(e.localPosition.dx)),
                      onHorizontalDragEnd: (_) => _dragging.value = false,
                      onHorizontalDragCancel: () => _dragging.value = false,
                      child: _width <= 0
                          ? const SizedBox.expand()
                          : _track(d, v),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Txt(
                    d.digits > 0 ? minLabel : '0 · $minLabel',
                    variant: TxtVariant.caption,
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
                Flexible(
                  child: Txt(
                    d.digits > 0 ? maxLabel : '$maxLabel · 10',
                    variant: TxtVariant.caption,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.clearable && v != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PressSpring(
              scale: false,
              onPressed: () => _set(null),
              semanticsLabel: 'kit.clear_name'.tr(namedArgs: {'name': name}),
              builder: (context, pressed, child) =>
                  Opacity(opacity: pressed ? 0.6 : 1, child: child),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ZHeights.minHit),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: ZSpace.md,
                    top: ZSpace.xs,
                    bottom: ZSpace.xs,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Txt(
                      'kit.clear'.tr(),
                      variant: TxtVariant.caption,
                      style: TextStyle(
                        color: ZColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _track(_Dims d, int? v) {
    final usable = (_width - d.thumb) < 1 ? 1.0 : _width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    final step = v == null ? 0 : severityStep(v);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Track (the ramp, faint in full; vivid up to her number) and the step ticks, so it reads as 11 whole
        // numbers rather than a continuous line.
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _TrackPainter(dims: d, value: v, width: _width),
            ),
          ),
        ),
        // Large: the digits under the track, the chosen one in ink. Tapping a digit works: it is part of the
        // track's hit area.
        if (d.digits > 0)
          for (var n = 0; n <= 10; n++)
            Positioned(
              top: d.hit - 6,
              left: xOf(n) - 14,
              width: 28,
              child: Center(
                child: Txt(
                  '$n',
                  style: (v == n ? ZFont.roundedBold : ZFont.rounded).copyWith(
                    fontSize: 13,
                    height: 16 / 13,
                    color: v == n ? ZColors.ink : ZColors.ink2,
                  ),
                ),
              ),
            ),
        if (v != null)
          Positioned(
            top: (d.hit - d.thumb) / 2,
            left: xOf(v) - d.thumb / 2,
            width: d.thumb,
            height: d.thumb,
            child: AnimatedBuilder(
              animation: Listenable.merge([_pop, _dragging]),
              builder: (context, child) => Transform.scale(
                scale: _pop.value * (_dragging.value ? 1.1 : 1),
                child: child,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: severityRamp[step],
                  border: Border.all(color: ZColors.surface, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      offset: Offset(0, 1),
                      blurRadius: 2,
                      color: Color(0x2E000000),
                    ),
                    BoxShadow(
                      offset: Offset(0, 4),
                      blurRadius: 10,
                      color: Color(0x2E000000),
                    ),
                  ],
                ),
                child: Center(
                  child: Txt(
                    '$v',
                    style: ZFont.roundedBold.copyWith(
                      fontSize: d.num,
                      height: (d.num + 3) / d.num,
                      color: severityFg[step],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({required this.dims, required this.value, required this.width});
  final _Dims dims;
  final int? value;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final d = dims;
    final usable = (width - d.thumb) < 1 ? 1.0 : width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    final left = d.thumb / 2 - d.track / 2;
    final top = (d.hit - d.track) / 2;
    final trackRect = Rect.fromLTWH(left, top, width - 2 * left, d.track);
    final r = Radius.circular(d.track / 2);
    final rr = RRect.fromRectAndRadius(trackRect, r);
    canvas.drawRRect(rr, Paint()..color = ZColors.chartTrack);
    final shader = const LinearGradient(colors: severityRamp)
        .createShader(trackRect);
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = shader
        ..color = const Color(0x47000000),
    ); // 0.28 opacity
    final v = value;
    if (v != null) {
      final w = xOf(v) - d.thumb / 2 + d.track / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w, d.track), r),
        Paint()..shader = shader,
      );
    }
    for (var n = 0; n <= 10; n++) {
      final on = v != null && n <= v;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(xOf(n) - 1, (d.hit - 4) / 2, 2, 4),
          const Radius.circular(1),
        ),
        Paint()..color = on ? const Color(0x8CFFFFFF) : ZColors.borderStrong,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.value != value || old.width != width || old.dims != dims;
}
