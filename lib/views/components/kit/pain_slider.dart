// The app's 0–10 scale as a slider (owner, 10 Nov 2026). Port of rn_legacy/components/zeeba/kit-parts/PainSlider.tsx.
// Research behind each choice:
//  - 0–10 numeric scale with verbal anchors at the ends only (IMMPACT core measure; "No pain" … "Worst pain
//    imaginable"). No words in between: mild/moderate/severe are labels of ours, not hers.
//  - Snaps to whole numbers and always shows the number (phone sliders are valid but suffer finger slip and
//    imprecision; a visible integer fixes both). Each step gives a selection haptic.
//  - Nothing pre-selected: no thumb until she touches it, so a default position can't anchor her answer.
//  - Redesigned 15 Dec 2026 (developer): the track is eleven separate segments, one per whole number, each in
//    its step of the pain ramp and filled up to her number, with the digits printed under them in both sizes, so
//    it reads as eleven answers to tap and not as a line to aim at. The thumb carries the digit, so colour is
//    never the only signal. Tap a segment or a digit, or drag.
//  - With `readout`, her number sits in a disc of its ramp colour between the minus and plus buttons.
//  - VoiceOver / TalkBack: an adjustable control (swipe up/down); web: arrow keys, Home/End, Delete.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'controls.dart' show OnGrey;
import 'field_label.dart';
import 'icon.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';

// Two sizes. `large` is Today's check-in: a thumb you can't miss and (with `readout`) the number very big
// between a minus and a plus button, so the same
// answer can be given by dragging, by tapping the track, or by tapping a button (WCAG 2.5.7: never drag-only).
enum PainSliderSize { regular, large }

/// How the track is drawn.
/// `segments` (15 Dec 2026): eleven segments with the digits under them, minus and plus beside the readout.
/// `dots` (18 Dec 2026; owner: "make it exactly like the apps I told you"): the slider of Juno's "How bad is
/// it?" page, measured in the app itself that night (Juno 3.16.1; it runs on a Mac at 77% of its phone size,
/// so every size here is the Mac measurement divided by 0.77). One pill-shaped track 44 high with a white dot
/// at each whole number, a larger one at the even numbers; a pale fill from the left end to a white round
/// knob; two centred lines over it. Juno's first line is a word for the number ("Moderate") in a colour and
/// its second is "5/10"; ours is the number itself in the pain colour, then how to answer, because the scale
/// has words at its two ends only (they are under the track). Juno starts at 5; ours starts with nothing
/// chosen. Still whole numbers, still tap or drag.
/// `line` (18 Dec 2026, late evening; owner: "use the chatgpt and the lovable for designing everything"): the
/// slider in ChatGPT's picture of the Log page (her chat "Records UI Mockup"; Miro board, section 9, picture D)
/// and in Lovable's `.pain-slider`: one thin line filled in the pain colour up to a white thumb, a tick and its
/// digit under each whole number, the number read large at the start of the line as "7/10" in the pain colour,
/// "Not recorded" before she chooses. Still nothing pre-selected, still whole numbers, still tap or drag.
enum PainSliderLook { segments, dots, line }

class _Dims {
  const _Dims(this.thumb, this.track, this.hit, this.num, this.digits);
  final double thumb, track, hit, num, digits;
}

const _dims = {
  PainSliderSize.regular: _Dims(34, 12, 48, 14, 20),
  PainSliderSize.large: _Dims(46, 18, 58, 19, 20),
};

/// The `dots` look: a 44 pt track in a 48 pt touch area, no digits under it. The first number is half the
/// track's height in from its left end and the last one as far from its right end (`thumb` here is that
/// measure, the track's height); the white knob itself is [_dotKnob] across.
const _dotDims = _Dims(44, 44, 48, 0, 0);
const _dotKnob = 38.0;

/// The `line` look: a 26 pt white thumb on an 8 pt line, the ticks and digits in the 22 pt under it.
const _lineDims = _Dims(26, 8, 44, 0, 22);

/// The gap between two segments of the track.
const _gap = 3.0;

/// The disc that holds her number in the readout.
const _disc = 84.0;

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
    this.look = PainSliderLook.segments,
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

  /// See [PainSliderLook]. With `dots`, [size] is not used.
  final PainSliderLook look;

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

  bool get _dots => widget.look == PainSliderLook.dots;
  bool get _line => widget.look == PainSliderLook.line;
  _Dims get _d => _dots ? _dotDims : (_line ? _lineDims : _dims[widget.size]!);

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
        if (widget.readout && _dots)
          // "Clear" sits at the end of the number's line. On a line of its own under the track it pushed
          // everything below it down by a finger's height when a number was chosen (a tester, 19 Dec 2026).
          Stack(
            alignment: Alignment.topCenter,
            children: [
              _plainReadout(
                v,
                // The pill's own room is kept free at both sides, so the number stays in the middle and the
                // two never meet, on a narrow phone with large letters either.
                side: widget.clearable && v != null
                    ? _clearWidth(context) + ZSpace.xs
                    : 0.0,
              ),
              if (widget.clearable && v != null)
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  child: _clearPill(name),
                ),
            ],
          ),
        if (widget.readout && _line) _lineReadout(v, name),
        if (widget.readout && !_dots && !_line)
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
                    height: _disc,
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
                              // Her number in a disc of its own ramp colour (the same colour as the thumb); the
                              // colour eases from one step of the ramp to the next.
                              child: AnimatedContainer(
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : ZMotion.fast,
                                width: _disc,
                                height: _disc,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: severityRamp[severityStep(v)],
                                ),
                                child: Txt.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '$v'),
                                      TextSpan(
                                        text: '/10',
                                        style: ZFont.rounded.copyWith(
                                          fontSize: 15,
                                          height: 20 / 15,
                                          color: severityFg[severityStep(v)],
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxScale: 1.2,
                                  style: ZFont.roundedBold.copyWith(
                                    fontSize: 40,
                                    height: 46 / 40,
                                    color: severityFg[severityStep(v)],
                                  ),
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
                // Tests set a number with a tap on the track (test/support/app_harness.dart, tapPainNumber).
                key: const ValueKey('pain-slider-track'),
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
                          : (_dots
                                ? _dotTrack(d, v)
                                : (_line ? _lineTrack(d, v) : _track(d, v))),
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
                Flexible(child: Txt(minLabel, variant: TxtVariant.caption)),
                const SizedBox(width: ZSpace.xs),
                Flexible(
                  child: Txt(
                    maxLabel,
                    variant: TxtVariant.caption,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ),
        // The `line` and `dots` looks have their "Clear" at the end of the number's line.
        if (widget.clearable && v != null && !((_line || _dots) && widget.readout))
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _clearPill(name),
          ),
      ],
    );
  }

  static TextStyle get _clearStyle =>
      ZFont.medium.copyWith(fontSize: 15, height: 20 / 15, color: ZColors.ink);

  /// How wide the "Clear" pill is: its word, and 14 at each side.
  double _clearWidth(BuildContext context) {
    final word = TextPainter(
      // As Txt draws it: the body style under the pill's own.
      text: TextSpan(
        text: 'kit.clear'.tr(),
        style: txtStyle(TxtVariant.body).merge(_clearStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      maxLines: 1,
    )..layout();
    final width = word.width + 28;
    word.dispose();
    return width;
  }

  /// The small "Clear" pill: it takes the chosen number off again.
  Widget _clearPill(String name) => PressSpring(
      scale: false,
      onPressed: () => _set(null),
      semanticsLabel: 'kit.clear_name'.tr(namedArgs: {'name': name}),
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.6 : 1, child: child),
      // A small grey pill, as every quiet choice in a sheet is (it was a word in caption size: a
      // tester took it for a label, 19 Dec 2026). A finger's height to press.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZHeights.minHit),
        child: Center(
          widthFactor: 1,
          child: Builder(
            builder: (context) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: OnGrey.of(context)
                    ? ZColors.surface
                    : ZColors.sunken,
                borderRadius: BorderRadius.circular(ZRadii.pill),
              ),
              child: Txt('kit.clear'.tr(), maxScale: 1.3, style: _clearStyle),
            ),
          ),
        ),
      ),
    );

  /// The `dots` look's readout, centred over the track as Juno's is. Before she has chosen: "0 to 10" and,
  /// under it, how to answer (never a default number). Once she has: her number alone, large, in the pain
  /// colour, in the same room, so nothing under it moves. (Until 19 Dec 2026 the number was the size of the
  /// words and "Slide, or tap the line" stayed under it: a tester read the number as small print.)
  Widget _plainReadout(int? v, {double side = 0}) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: v == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Txt(
                    'kit.slider_range'.tr(),
                    maxScale: 1.3,
                    textAlign: TextAlign.center,
                    style: ZFont.roundedBold.copyWith(
                      fontSize: 20,
                      height: 26 / 20,
                      color: ZColors.ink2,
                    ),
                  ),
                  Txt(
                    'kit.slider_hint_dots'.tr(),
                    maxScale: 1.3,
                    textAlign: TextAlign.center,
                    style: ZFont.medium.copyWith(
                      fontSize: 14,
                      height: 18 / 14,
                      color: ZColors.ink2,
                    ),
                  ),
                ],
              )
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: Center(
                  child: ScaleTransition(
                    scale: _pop,
                    // Drawn smaller before it is ever cut, where the room beside "Clear" is short.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Txt(
                        '$v/10',
                        maxScale: 1.3,
                        textAlign: TextAlign.center,
                        style: ZFont.roundedBold.copyWith(
                          fontSize: 34,
                          height: 44 / 34,
                          color: ZColors.data,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    ),
  );

  /// The `line` look's readout: her number as "7/10" at the start of the line, large, in the pain colour
  /// (ChatGPT's picture of the Log page; Lovable's `.pain-value`). Before she has chosen: "Not recorded"
  /// (Lovable), never a default number. With `clearable`, a quiet "Clear" sits at the end of the same line
  /// (Lovable has it at the end of the part's name, one line up).
  Widget _lineReadout(int? v, String name) => SizedBox(
    height: 56,
    child: Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: v == null
                  ? Txt(
                      'kit.slider_unset'.tr(),
                      maxScale: 1.3,
                      style: ZFont.regular.copyWith(
                        fontSize: 19,
                        height: 24 / 19,
                        color: ZColors.ink2,
                      ),
                    )
                  : ScaleTransition(
                      scale: _pop,
                      alignment: Alignment.centerLeft,
                      child: Txt(
                        '$v/10',
                        maxScale: 1.2,
                        style: ZFont.medium.copyWith(
                          fontSize: 44,
                          height: 52 / 44,
                          letterSpacing: -1.5,
                          color: ZColors.data,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        if (widget.clearable && v != null)
          PressSpring(
            scale: false,
            onPressed: () => _set(null),
            semanticsLabel: 'kit.clear_name'.tr(namedArgs: {'name': name}),
            builder: (context, pressed, child) =>
                Opacity(opacity: pressed ? 0.6 : 1, child: child),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: ZHeights.minHit,
                minWidth: ZHeights.minHit,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                widthFactor: 1,
                child: Txt(
                  'kit.clear'.tr(),
                  variant: TxtVariant.secondary,
                  color: ZColors.ink2,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  /// The `line` look's track: one thin rounded line, filled in the pain colour up to a white thumb, and under
  /// it a tick and its digit for each whole number. Tapping a digit works: it is part of the track's hit area.
  Widget _lineTrack(_Dims d, int? v) {
    final usable = (_width - d.thumb) < 1 ? 1.0 : _width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _LineTrackPainter(dims: d, value: v, width: _width),
            ),
          ),
        ),
        for (var n = 0; n <= 10; n++)
          Positioned(
            top: d.hit,
            left: xOf(n) - 14,
            width: 28,
            child: Center(
              child: Txt(
                '$n',
                maxScale: 1.2,
                style: ZFont.regular.copyWith(
                  fontSize: 13,
                  height: 16 / 13,
                  color: ZColors.ink2,
                ),
              ),
            ),
          ),
        if (v != null)
          Positioned(
            top: (d.hit - d.thumb) / 2 - 4,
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
                  color: ZColors.white,
                  border: Border.all(color: ZColors.hairline),
                  boxShadow: const [
                    BoxShadow(
                      offset: Offset(0, 1),
                      blurRadius: 2,
                      color: Color(0x2E000000),
                    ),
                    BoxShadow(
                      offset: Offset(0, 3),
                      blurRadius: 8,
                      color: Color(0x1F000000),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The `dots` look's track: one pill, a dot at each whole number, a pale fill up to a white knob.
  Widget _dotTrack(_Dims d, int? v) {
    final usable = (_width - d.thumb) < 1 ? 1.0 : _width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _DotTrackPainter(dims: d, value: v, width: _width),
            ),
          ),
        ),
        if (v != null)
          Positioned(
            top: (d.hit - _dotKnob) / 2,
            left: xOf(v) - _dotKnob / 2,
            width: _dotKnob,
            height: _dotKnob,
            child: AnimatedBuilder(
              animation: Listenable.merge([_pop, _dragging]),
              builder: (context, child) => Transform.scale(
                scale: _pop.value * (_dragging.value ? 1.08 : 1),
                child: child,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ZColors.white,
                  boxShadow: const [
                    BoxShadow(
                      offset: Offset(0, 1),
                      blurRadius: 2,
                      color: Color(0x29000000),
                    ),
                    BoxShadow(
                      offset: Offset(0, 3),
                      blurRadius: 8,
                      color: Color(0x1A000000),
                    ),
                  ],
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
        // Eleven segments, faint in their ramp colour; vivid up to her number.
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _TrackPainter(dims: d, value: v, width: _width),
            ),
          ),
        ),
        // The digits under the segments, the chosen one in ink. Tapping a digit works: it is part of the
        // track's hit area.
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
    final pitch = usable / 10;
    final w = (pitch - _gap).clamp(2.0, double.infinity);
    final top = (d.hit - d.track) / 2;
    final r = Radius.circular(d.track / 2);
    final v = value;
    for (var n = 0; n <= 10; n++) {
      final rr = RRect.fromRectAndRadius(
        Rect.fromLTWH(xOf(n) - w / 2, top, w, d.track),
        r,
      );
      final colour = severityRamp[severityStep(n)];
      final on = v != null && n <= v;
      canvas.drawRRect(rr, Paint()..color = ZColors.chartTrack);
      canvas.drawRRect(
        rr,
        Paint()..color = on ? colour : colour.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.value != value || old.width != width || old.dims != dims;
}

class _DotTrackPainter extends CustomPainter {
  _DotTrackPainter({
    required this.dims,
    required this.value,
    required this.width,
  });
  final _Dims dims;
  final int? value;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final d = dims;
    final usable = (width - d.thumb) < 1 ? 1.0 : width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    final top = (d.hit - d.track) / 2;
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, width, d.track),
      Radius.circular(d.track / 2),
    );
    canvas.drawRRect(pill, Paint()..color = ZColors.hairline);
    final v = value;
    if (v != null && v > 0) {
      // A pale fill from the left end to the middle of the knob, a little stronger for a higher number.
      canvas.save();
      canvas.clipRRect(pill);
      canvas.drawRect(
        Rect.fromLTWH(0, top, xOf(v), d.track),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFF8DCE3),
            const Color(0xFFEDAABB),
            v / 10,
          )!,
      );
      canvas.restore();
    }
    // A dot at each whole number: larger at the even ones.
    final dot = Paint()..color = ZColors.white;
    for (var n = 0; n <= 10; n++) {
      canvas.drawCircle(
        Offset(xOf(n), top + d.track / 2),
        n.isEven ? 3 : 1.5,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_DotTrackPainter old) =>
      old.value != value || old.width != width || old.dims != dims;
}

class _LineTrackPainter extends CustomPainter {
  _LineTrackPainter({
    required this.dims,
    required this.value,
    required this.width,
  });
  final _Dims dims;
  final int? value;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final d = dims;
    final usable = (width - d.thumb) < 1 ? 1.0 : width - d.thumb;
    double xOf(int n) => d.thumb / 2 + (n / 10) * usable;
    // The line sits a little above the middle of the touch area, so the ticks have room under it.
    final top = (d.hit - d.track) / 2 - 4;
    final r = Radius.circular(d.track / 2);
    final start = xOf(0) - d.track / 2;
    final end = xOf(10) + d.track / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(start, top, end, top + d.track), r),
      Paint()..color = ZColors.hairline,
    );
    final v = value;
    if (v != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(start, top, xOf(v) + d.track / 2, top + d.track),
          r,
        ),
        Paint()..color = ZColors.data,
      );
    }
    final tick = Paint()
      ..color = ZColors.borderStrong
      ..strokeWidth = 1;
    for (var n = 0; n <= 10; n++) {
      canvas.drawLine(
        Offset(xOf(n), d.hit - 9),
        Offset(xOf(n), d.hit - 4),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_LineTrackPainter old) =>
      old.value != value || old.width != width || old.dims != dims;
}
