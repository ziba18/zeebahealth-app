// Shared iOS-style press-in: scale to 0.97 with a quick spring, back on release. Web-safe.
// Port of rn_legacy/components/zeeba/kit-parts/pressSpring.ts (usePressSpring + AnimatedPressable) as one widget.
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// RN Animated springs, converted to stiffness/damping (mass 1) with RN's own formula
/// (SpringConfig.fromBouncinessAndSpeed / fromOrigamiTensionAndFriction), so timings match the RN app.
abstract final class ZSprings {
  /// speed 40, bounciness 4: every press-in.
  static const press = SpringDescription(
    mass: 1,
    stiffness: 936.8,
    damping: 47.0,
  );

  /// speed 28, bounciness 9: PainSlider's number pop.
  static const pop = SpringDescription(
    mass: 1,
    stiffness: 682.0,
    damping: 32.0,
  );

  /// speed 14, bounciness 7: motion Pop.
  static const arrive = SpringDescription(
    mass: 1,
    stiffness: 384.6,
    damping: 27.7,
  );

  /// speed 16, bounciness 6: the toast settling.
  static const toast = SpringDescription(
    mass: 1,
    stiffness: 427.1,
    damping: 30.7,
  );

  /// speed 12, bounciness 14: a tab glyph's hop.
  static const hop = SpringDescription(
    mass: 1,
    stiffness: 342.1,
    damping: 17.2,
  );

  /// speed 10, bounciness 4: ProgressSteps segment fill.
  static const segment = SpringDescription(
    mass: 1,
    stiffness: 299.6,
    damping: 28.5,
  );

  /// speed 12, bounciness 0: a dragged sheet springing back.
  static const settle = SpringDescription(
    mass: 1,
    stiffness: 342.1,
    damping: 36.9,
  );

  /// friction 4, tension 120: Wren landing after a hop.
  static const wrenLand = SpringDescription(
    mass: 1,
    stiffness: 519.8,
    damping: 13.0,
  );

  /// stiffness 230, damping 30: the sheet opening (no overshoot).
  static const sheet = SpringDescription(mass: 1, stiffness: 230, damping: 30);

  /// stiffness 320, damping 30: the tab bar's selected lozenge.
  static const lozenge = SpringDescription(
    mass: 1,
    stiffness: 320,
    damping: 30,
  );
}

/// Runs [controller] (unbounded) to [target] with a spring, keeping its current velocity.
TickerFuture springTo(
  AnimationController controller,
  double target,
  SpringDescription spring,
) => controller.animateWith(
  SpringSimulation(spring, controller.value, target, controller.velocity),
);

/// A pressable area that springs to [to] while pressed (the RN `AnimatedPressable` + `usePressSpring`).
///
/// - [builder] gets `pressed` for pressed-state styling (dim, sunken fill); only that part rebuilds.
/// - [scale] false = no spring, only the pressed state (RN plain `Pressable` with a pressed style).
/// - Semantics: a button with [semanticsLabel] (replaces the children's text, like RN accessibilityLabel),
///   [semanticsHint], [selected] / [checked]. Keyboard (web/desktop): focusable, Enter/Space activate.
class PressSpring extends StatefulWidget {
  const PressSpring({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.to = 0.97,
    this.disabled = false,
    this.scale = true,
    this.semanticsLabel,
    this.semanticsHint,
    this.selected,
    this.checked,
    this.inMutuallyExclusiveGroup = false,
    this.button = true,
    this.excludeChildSemantics,
    this.role,
    this.liveRegion,
  }) : assert(child != null || builder != null);

  final Widget? child;
  final Widget Function(BuildContext context, bool pressed, Widget? child)?
  builder;
  final VoidCallback? onPressed;
  final double to;
  final bool disabled;
  final bool scale;
  final String? semanticsLabel;
  final String? semanticsHint;
  final bool? selected;
  final bool? checked;
  final bool inMutuallyExclusiveGroup;
  final bool button;

  /// Defaults to true when [semanticsLabel] is given.
  final bool? excludeChildSemantics;

  /// A specific semantics role (e.g. SemanticsRole.tab for tab bars and segmented controls).
  final SemanticsRole? role;

  /// True for a button whose words change by themselves (a form's date pill): a screen reader says the new
  /// words.
  final bool? liveRegion;

  @override
  State<PressSpring> createState() => _PressSpringState();
}

class _PressSpringState extends State<PressSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  final ValueNotifier<bool> _pressed = ValueNotifier(false);

  bool get _enabled => !widget.disabled && widget.onPressed != null;

  void _down() {
    if (!_enabled) return;
    _pressed.value = true;
    if (widget.scale) springTo(_scale, widget.to, ZSprings.press);
  }

  void _up() {
    if (!_pressed.value) return;
    _pressed.value = false;
    if (widget.scale) springTo(_scale, 1, ZSprings.press);
  }

  void _activate() {
    if (_enabled) widget.onPressed!();
  }

  @override
  void didUpdateWidget(PressSpring old) {
    super.didUpdateWidget(old);
    if (!_enabled && _pressed.value) _up();
  }

  @override
  void dispose() {
    _scale.dispose();
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.builder == null
        ? widget.child!
        : ValueListenableBuilder<bool>(
            valueListenable: _pressed,
            builder: (context, pressed, child) =>
                widget.builder!(context, pressed && _enabled, child),
            child: widget.child,
          );
    if (widget.scale) {
      content = ScaleTransition(scale: _scale, child: content);
    }
    return Semantics(
      container: true,
      button: widget.button && widget.role == null,
      role: widget.role,
      enabled: !widget.disabled,
      label: widget.semanticsLabel,
      hint: widget.semanticsHint,
      selected: widget.selected,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
      liveRegion: widget.liveRegion,
      onTap: _enabled ? _activate : null,
      excludeSemantics:
          widget.excludeChildSemantics ?? widget.semanticsLabel != null,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _down(),
          onTapUp: (_) => _up(),
          onTapCancel: _up,
          onTap: _enabled ? _activate : null,
          child: content,
        ),
      ),
    );
  }
}
