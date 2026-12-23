// Port of rn_legacy/components/zeeba/kit-parts/controls.tsx.
//
// Layout note for porters: an RN column stretches its children across by default. A Flutter Column centres
// them, so a `Button` in a Column only fills the width under `crossAxisAlignment: CrossAxisAlignment.stretch`
// (ScreenLarge's content column already does this).
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use (cupertino_ui is not a direct dependency yet; this is the same widget)
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'icon.dart';
import 'kit_dates.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';

// Sizes for this audience (11 Nov 2026 review): the same as the first-run screens, so the app is one app.
// Main buttons 56, every other button 48, chips 44 inside a 48 touch area, segmented control 40 inside 48.
abstract final class _Size {
  static const primary = 56.0,
      secondary = 48.0,
      text = 48.0,
      chip = 44.0,
      segmented = 40.0,
      icon = 48.0;
}

const _medium15 = TextStyle(
  fontWeight: FontWeight.w500,
  fontSize: 15,
  height: 20 / 15,
);

// ---- Button -------------------------------------------------------------------------------

enum ButtonVariant { primary, secondary, text, destructive, destructiveOutline }

/// primary — 56, accent fill. One per screen/sheet.
/// secondary — 48, accent text. Light: the page's white with a 1px outline (18 Dec 2026: on the neutral palette
///   the tint is a pale grey, so the button looked switched off beside a disabled one). Dark: the soft accent tint.
/// text — 48, accent text, no fill (links such as "Type instead", "Add more").
/// destructive — 48 text-style button in error red ("Delete note" on a note, "Delete entry" on other records). Confirm with ConfirmCard.
/// destructiveOutline — 48 outline in error red; ConfirmCard's confirm action (N21).
/// Disabled primary = sunken fill + ink2 text (still readable, clearly inactive).
class Button extends StatelessWidget {
  const Button({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.disabled = false,
    this.loading = false,
    this.semanticsLabel,
    this.semanticsHint,
    this.alignStart = false,
    this.small = false,
    this.padding,
  });

  final String label;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final IconName? icon;
  final bool disabled;
  final bool loading;
  final String? semanticsLabel;
  final String? semanticsHint;

  /// Text/destructive buttons often sit left-aligned under content (RN `align="start"`).
  final bool alignStart;

  /// Text variant only: a quieter 15/500 label (e.g. "Type instead" under the hero mic).
  final bool small;

  /// Overrides the horizontal padding (RN `style={{ paddingHorizontal }}`).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final inactive = disabled || loading;
    final v = variant;
    final solid =
        v == ButtonVariant.primary ||
        v == ButtonVariant.secondary ||
        v == ButtonVariant.destructiveOutline;
    final fg = switch (v) {
      ButtonVariant.primary => inactive ? ZColors.ink2 : ZColors.onAccent,
      ButtonVariant.secondary => inactive ? ZColors.ink3 : ZColors.accent,
      ButtonVariant.destructive ||
      ButtonVariant.destructiveOutline => ZColors.error,
      ButtonVariant.text => ZColors.accent,
    };
    final minH = v == ButtonVariant.primary
        ? _Size.primary
        : v == ButtonVariant.secondary || v == ButtonVariant.destructiveOutline
        ? _Size.secondary
        : _Size.text;
    final hPad = alignStart
        ? EdgeInsets.zero
        : padding ??
              EdgeInsets.symmetric(
                horizontal: v == ButtonVariant.primary
                    ? ZSpace.xl
                    : solid
                    ? ZSpace.lg
                    : ZSpace.xs,
              );

    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignStart
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        if (loading)
          Padding(
            padding: const EdgeInsets.only(right: ZSpace.xs),
            child: CupertinoActivityIndicator(color: fg),
          )
        else if (icon != null)
          Padding(
            padding: const EdgeInsets.only(right: ZSpace.xs),
            child: ZIcon(icon!, size: 20, color: fg),
          ),
        Flexible(
          child: Txt(
            label,
            variant: TxtVariant.headline,
            color: fg,
            textAlign: TextAlign.center,
            style: small ? _medium15 : null,
          ),
        ),
      ],
    );

    final button = PressSpring(
      onPressed: () {
        if (v == ButtonVariant.primary) KitHaptics.light();
        onPressed();
      },
      disabled: inactive,
      // The filled and tinted buttons press in with a spring (0.97); text links only dim.
      scale: solid,
      semanticsLabel: semanticsLabel ?? label,
      semanticsHint: semanticsHint,
      builder: (context, pressed, child) {
        final bg = switch (v) {
          ButtonVariant.primary =>
            inactive
                ? ZColors.sunken
                : pressed
                ? ZColors.actionPressed
                : ZColors.action,
          ButtonVariant.secondary =>
            inactive
                ? ZColors.sunken
                : ZTheme.dark
                ? ZColors.accentTint
                : pressed
                ? ZColors.sunken
                : ZColors.surface,
          ButtonVariant.destructiveOutline =>
            pressed ? ZColors.errorTint : const Color(0x00000000),
          _ => const Color(0x00000000),
        };
        final opacity = switch (v) {
          ButtonVariant.secondary => pressed ? 0.8 : 1.0,
          ButtonVariant.destructiveOutline => inactive ? 0.5 : 1.0,
          ButtonVariant.text || ButtonVariant.destructive =>
            inactive
                ? 0.5
                : pressed
                ? 0.6
                : 1.0,
          ButtonVariant.primary => 1.0,
        };
        return Opacity(
          opacity: opacity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              // The one main action: flat ink in the light palette (both ends of the gradient are the same).
              color: v == ButtonVariant.primary && !inactive ? null : bg,
              gradient: v == ButtonVariant.primary && !inactive
                  ? (pressed ? ZGradients.accentPressed : ZGradients.accent)
                  : null,
              borderRadius: BorderRadius.circular(ZRadii.pill),
              border: v == ButtonVariant.destructiveOutline
                  ? Border.all(color: ZColors.error)
                  : v == ButtonVariant.secondary && !inactive && !ZTheme.dark
                  ? Border.all(color: ZColors.borderStrong)
                  : null,
              // A soft lift under the one main action.
              boxShadow: v == ButtonVariant.primary && !inactive
                  ? const [
                      BoxShadow(
                        offset: Offset(0, 1),
                        blurRadius: 2,
                        color: Color(0x14000000),
                      ),
                      BoxShadow(
                        offset: Offset(0, 8),
                        blurRadius: 20,
                        color: Color(0x24000000),
                      ),
                    ]
                  : null,
            ),
            child: child,
          ),
        );
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minH),
        child: Padding(
          padding: hPad,
          child: Center(widthFactor: 1, heightFactor: 1, child: labelRow),
        ),
      ),
    );
    return alignStart
        ? Align(alignment: AlignmentDirectional.centerStart, child: button)
        : button;
  }
}

/// 48×48 icon-only button. Interactive glyphs are ink (or pass `color`). `filled` (accent circle) is
/// deprecated for header "+" — use `GreyPill`, the one "+ Add" pill (review 1, V16: one add treatment).
class ZIconButton extends StatelessWidget {
  const ZIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.label,
    this.filled = false,
    this.color,
    this.size = 24,
  });

  final IconName icon;
  final VoidCallback onPressed;
  final String label;
  final bool filled;
  final Color? color;

  /// 20, 24 or 32.
  final double size;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      onPressed: onPressed,
      scale: false,
      semanticsLabel: label,
      builder: (context, pressed, child) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled
              ? (pressed ? ZColors.accentPressed : ZColors.accent)
              : (pressed ? ZColors.sunken : null),
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: _Size.icon,
        child: Center(
          child: ZIcon(
            icon,
            size: size,
            color: color ?? (filled ? ZColors.onAccent : ZColors.ink),
          ),
        ),
      ),
    );
  }
}

// ---- Chips --------------------------------------------------------------------------------

/// RN Chip `accessibilityRole`.
enum ChipRole { button, radio, checkbox }

/// 44-tall pill, filled and with no outline, as Juno's are: grey on a white page or sheet, white on a grey
/// card. Selected = a solid accent fill with onAccent words (18 Dec 2026: the pale accentTint fill with a
/// 2px ring read as "not chosen" beside the white ones once the palette went neutral). Until 19 Dec 2026 a
/// chip on white was white with an outline: two testers read it as a second kind of control beside the
/// white-on-grey ones of the log pages and the forms.
/// `ghost` is for the always-offered non-answers: "Not sure", "It varies", "Skip".
class ZChip extends StatelessWidget {
  const ZChip({
    super.key,
    required this.label,
    this.selected = false,
    required this.onPressed,
    this.ghost = false,
    this.disabled = false,
    this.role = ChipRole.button,
    this.dot,
  });

  /// A small disc before the words, when the chip is also the key to a colour in a drawing.
  final Color? dot;
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final bool ghost;
  final bool disabled;
  final ChipRole role;

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? ZColors.onAccent
        : ghost
        ? ZColors.ink2
        : ZColors.ink;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: PressSpring(
        onPressed: () {
          KitHaptics.selection();
          onPressed();
        },
        disabled: disabled,
        semanticsLabel: label,
        // button → selected (aria-pressed); radio / checkbox → checked.
        selected: role == ChipRole.button ? selected : null,
        checked: role == ChipRole.button ? null : selected,
        inMutuallyExclusiveGroup: role == ChipRole.radio,
        builder: (context, pressed, child) {
          // The ground behind a chip is its edge: a plain white pill on a grey card, a grey pill on the
          // white page or a sheet. Never see-through, never outlined.
          final onGrey = OnGrey.of(context);
          final fill = selected
              ? ZColors.accent
              : pressed
              ? ZColors.hairline
              : (onGrey ? ZColors.surface : ZColors.sunken);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(ZRadii.pill),
              // A border in the chip's own colour, 1px chosen or not, so a chip never changes size. Ghost
              // answers are told apart by ink2 text.
              border: Border.all(color: fill),
            ),
            child: child,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 2,
          ), // RN hitSlop top/bottom 2 → 48 touch height
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _Size.chip),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
              child: Center(
                widthFactor: 1,
                // Selected keeps weight 500 so neighbours never reflow (V25); the solid fill marks it.
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dot != null) ...[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Txt(
                        label,
                        maxScale: 1.6,
                        style: _medium15.copyWith(color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One full-width answer: the words, and a circle to tick at the end. 56 tall. Selected = a 2px accent ring
/// and the circle filled with a tick, so colour is never the only signal. One answer or several, the mark
/// is the same circle as on the first log page (Juno ticks several symptoms with circles): until
/// 19 Dec 2026 "several" drew a square box, and a tester met squares in "What it stopped" one page after
/// the circles. A screen reader still hears which kind it is.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.multi = false,
  });
  final String label;
  final bool selected;
  final bool multi;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: () {
      KitHaptics.selection();
      onPressed();
    },
    scale: false,
    semanticsLabel: label,
    checked: selected,
    inMutuallyExclusiveGroup: !multi,
    builder: (context, pressed, child) {
      // An answer is a card to tick, as on the first log page (Juno's): a grey card with no outline on a
      // white page or sheet, a white one inside a grey card, and the chosen one has a 2 pt ring. (Until
      // 19 Dec 2026 an answer on white was a white row with a thin outline: a tester read it as a second
      // kind of control.)
      final onGrey = OnGrey.of(context);
      final fill = pressed && !selected
          ? ZColors.hairline
          : (onGrey ? ZColors.surface : ZColors.sunken);
      return AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 370),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(ZRadii.tile),
          border: Border.all(color: selected ? ZColors.accent : fill, width: 2),
        ),
        child: child,
      );
    },
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        // The ring is always 2 wide (in the card's own colour until it is chosen), so the row never
        // changes size.
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpace.md - 2,
          vertical: ZSpace.sm - 2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Txt(
                label,
                maxScale: 1.6,
                style: _medium15.copyWith(
                  fontSize: 16,
                  color: selected ? ZColors.accent : ZColors.ink,
                ),
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? ZColors.accent : null,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? ZColors.accent : ZColors.borderStrong,
                  width: 2,
                ),
              ),
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 370),
                curve: Curves.easeOutBack,
                child: ZIcon(
                  'check',
                  size: 15,
                  color: ZColors.onAccent,
                  strokeWidth: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// RN `ChipOption = string | { value, label?, ghost? }`. Use `ChipOption.list(['a', 'b'])` for plain strings.
class ChipOption {
  const ChipOption(this.value, {this.label, this.ghost});
  final String value;
  final String? label;

  /// null = decided by ChipGroup's `ghosts` list.
  final bool? ghost;

  String get shown => label ?? value;

  static List<ChipOption> list(List<String> values) => [
    for (final v in values) ChipOption(v),
  ];
}

/// Answer VALUES (not display copy) that render as ghost chips by default; screens pass these exact strings
/// as option values, so they stay in code rather than kit.json.
const defaultGhosts = ['Not sure', 'It varies', 'Skip'];

/// A set of Chips, single- or multi-select. Selection haptic is built into Chip.
///
/// `scroll`: horizontal scroll row (filters) instead of wrapping; scrolls the selected chip into view.
/// `bleed` (with `scroll`): bleed the row to the screen edges (cancels the 16 gutter) and fade the right edge
/// into `fadeColor` (default canvas). Use for every chip scroller on a screen.
class ChipGroup extends StatefulWidget {
  /// Single choice. `allowDeselect`: tapping the chosen chip again clears it.
  const ChipGroup.single({
    super.key,
    required this.options,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool allowDeselect = false,
    this.scroll = false,
    this.bleed = false,
    this.rows = false,
    this.fadeColor,
    this.ghosts,
    this.semanticsLabel,
  }) : multi = false,
       _single = value,
       _onSingle = onChanged,
       _allowDeselect = allowDeselect, // ignore: prefer_initializing_formals
       _values = const [],
       _onMulti = null,
       _exclusive = null;

  /// Multiple choice. `exclusive`: values that clear every other selection when chosen (and are cleared by
  /// any other). Default: the ghosts.
  const ChipGroup.multi({
    super.key,
    required this.options,
    required List<String> values,
    required ValueChanged<List<String>> onChanged,
    List<String>? exclusive,
    this.scroll = false,
    this.bleed = false,
    this.rows = false,
    this.fadeColor,
    this.ghosts,
    this.semanticsLabel,
  }) : multi = true,
       _values = values, // ignore: prefer_initializing_formals
       _onMulti = onChanged,
       _exclusive = exclusive, // ignore: prefer_initializing_formals
       _single = null,
       _onSingle = null,
       _allowDeselect = false;

  final List<ChipOption> options;
  final bool multi;
  final bool scroll;
  final bool bleed;

  /// Full-width option rows, one under another, each with a radio or tick at the end, instead of pills that
  /// wrap (12 Dec 2026, after MyFitnessPal's forms). For the main question of a form: easier to read and to hit
  /// than a cloud of chips. Short optional extras stay as chips.
  final bool rows;
  final Color? fadeColor;

  /// Values rendered as ghost chips. Defaults to Not sure / It varies / Skip.
  final List<String>? ghosts;
  final String? semanticsLabel;

  final String? _single;
  final ValueChanged<String?>? _onSingle;
  final bool _allowDeselect;
  final List<String> _values;
  final ValueChanged<List<String>>? _onMulti;
  final List<String>? _exclusive;

  @override
  State<ChipGroup> createState() => _ChipGroupState();
}

class _ChipGroupState extends State<ChipGroup> {
  final _scroll = ScrollController();
  final Map<String, GlobalKey> _keys = {};

  List<String> get _ghosts => widget.ghosts ?? defaultGhosts;
  String? get _firstSelected => widget.multi
      ? (widget._values.isEmpty ? null : widget._values.first)
      : widget._single;

  bool _isSelected(String v) =>
      widget.multi ? widget._values.contains(v) : widget._single == v;

  void _toggle(String v) {
    if (widget.multi) {
      final exclusive = widget._exclusive ?? _ghosts;
      final cur = widget._values;
      if (cur.contains(v)) {
        widget._onMulti!(cur.where((x) => x != v).toList());
      } else if (exclusive.contains(v)) {
        widget._onMulti!([v]);
      } else {
        widget._onMulti!([...cur.where((x) => !exclusive.contains(x)), v]);
      }
    } else {
      if (widget._single == v) {
        if (widget._allowDeselect) widget._onSingle!(null);
      } else {
        widget._onSingle!(v);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.scroll) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(_firstSelected, animated: false),
      );
    }
  }

  @override
  void didUpdateWidget(ChipGroup old) {
    super.didUpdateWidget(old);
    final was = old.multi
        ? (old._values.isEmpty ? null : old._values.first)
        : old._single;
    if (widget.scroll && was != _firstSelected) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(_firstSelected, animated: true),
      );
    }
  }

  /// Scroll the (first) selected chip into the middle of the row.
  void _reveal(String? v, {required bool animated}) {
    if (!mounted || v == null || !_scroll.hasClients) return;
    final ctx = _keys[v]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.5,
      duration: animated ? ZMotion.base : Duration.zero,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rows) {
      return Semantics(
        label: widget.semanticsLabel,
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, o) in widget.options.indexed) ...[
              if (i > 0) const SizedBox(height: ZSpace.xs),
              OptionRow(
                key: ValueKey(o.value),
                label: o.shown,
                selected: _isSelected(o.value),
                multi: widget.multi,
                onPressed: () => _toggle(o.value),
              ),
            ],
          ],
        ),
      );
    }
    final chips = <Widget>[
      for (final o in widget.options)
        KeyedSubtree(
          key: widget.scroll
              ? (_keys[o.value] ??= GlobalKey())
              : ValueKey(o.value),
          child: ZChip(
            label: o.shown,
            ghost: o.ghost ?? _ghosts.contains(o.value),
            selected: _isSelected(o.value),
            role: widget.multi ? ChipRole.checkbox : ChipRole.radio,
            onPressed: () => _toggle(o.value),
          ),
        ),
    ];

    if (widget.scroll) {
      final fade = widget.fadeColor ?? ZColors.canvas;
      final row = SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: widget.bleed
            ? const EdgeInsets.only(
                left: ZLayout.gutter,
                right: ZLayout.gutter + ZSpace.xxl,
              )
            : const EdgeInsets.only(right: ZSpace.xxl),
        child: Row(children: _gap(chips)),
      );
      Widget out = Stack(
        children: [
          row,
          if (widget.bleed)
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: ZSpace.xxl,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        fade.withValues(alpha: 0),
                        fade.withValues(alpha: 0.9),
                        fade,
                      ],
                      stops: const [0, 0.6, 1],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
      // Cancel the screen gutter so the row runs edge to edge.
      if (widget.bleed) out = _Bleed(child: out);
      return Semantics(
        label: widget.semanticsLabel,
        container: true,
        child: out,
      );
    }
    return Semantics(
      label: widget.semanticsLabel,
      container: true,
      child: Wrap(spacing: ZSpace.xs, runSpacing: ZSpace.xs, children: chips),
    );
  }

  List<Widget> _gap(List<Widget> items) => [
    for (var i = 0; i < items.length; i++) ...[
      if (i > 0) const SizedBox(width: ZSpace.xs),
      items[i],
    ],
  ];
}

/// Lays its child out `2 × gutter` wider than the parent and shifts it left by one gutter (RN negative
/// horizontal margin).
class _Bleed extends StatelessWidget {
  const _Bleed({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth + ZLayout.gutter * 2;
      return SizedBox(
        width: c.maxWidth,
        child: OverflowBox(
          alignment: Alignment.center,
          minWidth: w,
          maxWidth: w,
          fit: OverflowBoxFit.deferToChild,
          child: child,
        ),
      );
    },
  );
}

/// Soft "+ Add where" chip for empty fields on the noted card (never an error). 36 visual / 48 hit.
class AddFieldChip extends StatelessWidget {
  const AddFieldChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.inline = false,
    this.onGrey = false,
  });
  final String label;
  final VoidCallback onPressed;

  /// Takes only its own width, so several can sit side by side in a Wrap (the record forms' optional questions).
  final bool inline;

  /// It sits on a grey card: the pill is white there (grey on the white page).
  final bool onGrey;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: inline ? 1 : null,
      child: PressSpring(
        onPressed: onPressed,
        scale: false,
        semanticsLabel: label,
        builder: (context, pressed, child) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _Size.text),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: pressed
                    ? ZColors.hairline
                    : onGrey
                    ? ZColors.surface
                    : ZColors.sunken,
                borderRadius: BorderRadius.circular(ZRadii.pill),
              ),
              child: child,
            ),
          ),
        ),
        child: SizedBox(
          height: ZHeights.addChip,
          child: Padding(
            padding: const EdgeInsets.only(left: ZSpace.sm, right: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZIcon('plus', size: 18, color: ZColors.ink),
                const SizedBox(width: ZSpace.xxs),
                // Flexible: a long label shortens instead of overflowing a narrow row.
                Flexible(
                  child: Txt(
                    label,
                    maxScale: 1.6,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _medium15.copyWith(color: ZColors.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---- SegmentedControl ---------------------------------------------------------------------

/// One option of a SegmentedControl (RN `T | { value, label }`).
class SegmentOption<T> {
  const SegmentOption(this.value, this.label);
  final T value;
  final String label;
}

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.onCleared,
    this.semanticsLabel,
    this.tall = false,
    this.trackColor,
  });

  final List<SegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// 48 high, not 40: the size of Juno's "Front | Back" control, for the main answer of a card on the log
  /// pages. A word too long for its segment is then drawn smaller, never cut short.
  final bool tall;

  /// The colour of the track. Default: the grey fill, and on a grey card a step darker, to be seen (Juno's
  /// own tracks on its grey cards are).
  final Color? trackColor;

  /// When given, the control holds an optional answer (bleeding on the log page): [value] may match no
  /// segment, and a tap on the chosen segment takes the answer off again. The segments are then read out as
  /// ticked or not, not as tabs.
  final VoidCallback? onCleared;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    // Below ~270 pt (200% text on a small phone) three labels no longer fit at 15 pt.
    final w = MediaQuery.sizeOf(context).width;
    final narrow = w < 270;
    final tiny =
        w < 220; // 200% text on a 390 phone: "Patterns" must not truncate
    // On a phone under 360 wide the four answers of the log's bleeding card ran to the very ends of their
    // segments ("Spotting" and "Heavy" all but touched the track's ends: a tester, 19 Dec 2026). There the
    // words of a tall control are a size smaller, all of them, and keep a little room at each side.
    final snug = tall && !narrow && w < 360;
    // RN hitSlop top/bottom 4: the 40 track sits in a 48 touch area.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        height: tall ? 48 : _Size.segmented,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color:
              trackColor ??
              (OnGrey.of(context) ? ZColors.hairline : ZColors.sunken),
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        // The tab-bar node covers only the segments: a clip that hides them all (a sheet edge, a scroll edge)
        // then hides it too. Around the padding it could reach the platform empty ("a TabBar cannot be empty").
        child: Semantics(
          label: semanticsLabel,
          role: onCleared == null ? SemanticsRole.tabBar : null,
          container: true,
          child: Row(
            children: [
              for (final o in options)
                Expanded(
                  child: _Segment(
                    option: o,
                    selected: o.value == value,
                    narrow: narrow,
                    tiny: tiny,
                    snug: snug,
                    fit: tall,
                    onChanged: onChanged,
                    onCleared: onCleared,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.selected,
    required this.narrow,
    required this.tiny,
    required this.onChanged,
    this.snug = false,
    this.fit = false,
    this.onCleared,
  });
  final SegmentOption<T> option;
  final bool selected, narrow, tiny;

  /// A narrow phone: the words a size smaller, with a little room at each side of the segment.
  final bool snug;

  /// Draw a word that is too long for the segment smaller (not cut short).
  final bool fit;
  final ValueChanged<T> onChanged;
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    final clear = onCleared;
    final Widget words = Txt(
      option.label,
      maxLines: 1,
      maxScale: 1.6,
      style: ZFont.medium.copyWith(
        fontSize: narrow ? (tiny ? 10.5 : 12) : (snug ? 14 : 16),
        height: narrow ? null : (snug ? 19 / 14 : 21 / 16),
        color: selected ? ZColors.ink : ZColors.ink2,
      ),
    );
    return PressSpring(
      role: clear == null ? SemanticsRole.tab : null,
      scale: false,
      semanticsLabel: option.label,
      selected: clear == null ? selected : null,
      checked: clear == null ? null : selected,
      onPressed: () {
        if (!selected) {
          KitHaptics.selection();
          onChanged(option.value);
        } else if (clear != null) {
          KitHaptics.selection();
          clear();
        }
      },
      // Pill like every other control (V9); the white thumb gets a hairline + the one micro-shadow.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? ZColors.surface : null,
          borderRadius: BorderRadius.circular(ZRadii.pill),
          border: Border.all(
            color: selected ? ZColors.hairline : const Color(0x00000000),
            width: 0.5,
          ),
          boxShadow: selected ? ZShadows.thumb : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: snug ? 4 : 1),
          child: Center(
            child: fit ? FittedBox(fit: BoxFit.scaleDown, child: words) : words,
          ),
        ),
      ),
    );
  }
}

// ---- DatePill -----------------------------------------------------------------------------

/// "Today ▾" — 36 pill that opens a date chooser (the caller owns the chooser). `value` is a date key.
class DatePill extends StatelessWidget {
  const DatePill({
    super.key,
    required this.value,
    required this.onPressed,
    this.label,
  });
  final String value;
  final VoidCallback onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text =
        label ??
        kitFormatRelativeDay(
          value,
          today: 'kit.today'.tr(),
          yesterday: 'kit.yesterday'.tr(),
        );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: PressSpring(
        onPressed: onPressed,
        scale: false,
        semanticsLabel: 'kit.date_pill_a11y'.tr(namedArgs: {'text': text}),
        builder: (context, pressed, child) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _Size.text),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: ZHeights.datePill,
              padding: const EdgeInsets.only(left: ZSpace.sm, right: ZSpace.xs),
              // A grey pill with no outline: Juno's day pill ("When did it happen?", seen in the app).
              decoration: BoxDecoration(
                color: pressed ? ZColors.hairline : ZColors.sunken,
                borderRadius: BorderRadius.circular(ZRadii.pill),
              ),
              child: child,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt(
              text,
              maxScale: 1.6,
              style: _medium15.copyWith(color: ZColors.ink),
            ),
            const SizedBox(width: ZSpace.xxs),
            ZIcon('chevron-down', size: 20, color: ZColors.ink),
          ],
        ),
      ),
    );
  }
}

// ---- DayTitle -----------------------------------------------------------------------------

/// "Today ⌄" as the title of a page-like sheet: the day in semibold with a small arrow; a tap opens the day
/// chooser (the caller owns it). ChatGPT's picture of the Log page, 18 Dec 2026 (Miro board, section 9).
/// `value` is a date key.
class DayTitle extends StatelessWidget {
  const DayTitle({
    super.key,
    required this.value,
    required this.onPressed,
    this.open = false,
  });
  final String value;
  final VoidCallback onPressed;

  /// The day chooser is showing: the arrow points up.
  final bool open;

  @override
  Widget build(BuildContext context) {
    final text = kitFormatRelativeDay(
      value,
      today: 'kit.today'.tr(),
      yesterday: 'kit.yesterday'.tr(),
    );
    return PressSpring(
      onPressed: onPressed,
      scale: false,
      semanticsLabel: 'kit.date_pill_a11y'.tr(namedArgs: {'text': text}),
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.6 : 1, child: child),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _Size.text),
        // A long day name on a narrow phone shrinks to fit: it never runs under the close control.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Txt(
                text,
                maxScale: 1.4,
                style: ZFont.semibold.copyWith(
                  fontSize: 17,
                  height: 22 / 17,
                  color: ZColors.ink,
                ),
              ),
              const SizedBox(width: ZSpace.xxs),
              ZIcon(
                open ? 'chevron-up' : 'chevron-down',
                size: 18,
                color: ZColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says that what is inside sits on a grey card. A chip, an option row and a text box drawn there are plain
/// white with no outline: the grey card is their edge (Juno's white pills, rows and boxes on its grey cards,
/// seen in the app, 19 Dec 2026). On the white page they keep their outline. A white box inside a grey card
/// turns it off again with `OnGrey(value: false)`.
class OnGrey extends InheritedWidget {
  const OnGrey({super.key, this.value = true, required super.child});
  final bool value;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnGrey>()?.value ?? false;

  @override
  bool updateShouldNotify(OnGrey oldWidget) => oldWidget.value != value;
}

/// Juno's one wide button, pinned at the bottom of a page or a small sheet: a 56 pt pill. Crimson with white
/// words (23 Dec 2026, kit/marble.dart; it was black); grey with white words while it cannot be pressed (its
/// words then say what it is waiting for);
/// [quiet] is the light grey pill with black words ("Keep editing").
/// NOT Juno's: the grey of the button that cannot be pressed is darker than Juno's pale one. Its words say
/// what it is waiting for, so they have to be readable: white on this grey is 4.5 to 1 (it was 3.2 to 1 on
/// the outline grey, which a tester measured on 19 Dec 2026).
class BigPill extends StatelessWidget {
  const BigPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.quiet = false,
    this.spoken,
    this.hint,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool loading;
  final bool quiet;

  /// What a screen reader says, when it is more than the words on the pill; and what pressing it will do.
  final String? spoken;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final fg = quiet ? ZColors.ink : ZColors.onAccent;
    return PressSpring(
      onPressed: onPressed,
      disabled: !enabled || loading,
      to: 0.98,
      semanticsLabel: spoken ?? label,
      semanticsHint: hint,
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.lg),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: quiet
              ? (pressed ? ZColors.hairline : ZColors.sunken)
              : !enabled
              ? Color.lerp(ZColors.borderStrong, ZColors.ink2, 0.5)
              : (pressed ? ZColors.actionPressed : ZColors.action),
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: child,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            CupertinoActivityIndicator(color: fg),
            const SizedBox(width: ZSpace.xs),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Txt(
                label,
                maxLines: 1,
                maxScale: 1.3,
                style: ZFont.semibold.copyWith(
                  fontSize: 18,
                  height: 24 / 18,
                  color: fg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Juno's small grey pill with a plus: "+ Add" beside a heading (32 high), and the wider "+ Log a symptom"
/// under the picture of an empty list (40 high, [large]).
class GreyPill extends StatelessWidget {
  const GreyPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.spoken,
    this.large = false,
    this.disabled = false,
    this.plus = true,
    this.roomFor,
  });
  final String label;
  final VoidCallback onPressed;

  /// The other wording this pill can have ("Done" where it says "Change"). It keeps the room of the wider
  /// of the two, so what stands beside it is laid out the same way whichever it says.
  final String? roomFor;

  /// The "+" before the words (a pill that adds something). False for one that does something else
  /// ("Change", "Done").
  final bool plus;

  /// Cannot be pressed just now: paler.
  final bool disabled;

  /// What a screen reader says, when the short label alone would not tell her ("Add to today").
  final String? spoken;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final words = ZFont.semibold.copyWith(
      fontSize: large ? 16 : 14,
      height: large ? 21 / 16 : 19 / 14,
      color: ZColors.ink,
    );
    var room = 0.0;
    final other = roomFor;
    if (other != null) {
      // As Txt draws it: the page's text style, the body style and the pill's own, one over the other.
      final painter = TextPainter(
        text: TextSpan(
          text: other,
          style: DefaultTextStyle.of(context).style
              .merge(txtStyle(TxtVariant.body))
              .merge(words),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        maxLines: 1,
      )..layout();
      room = painter.width;
      painter.dispose();
    }
    return _pill(words, room);
  }

  Widget _pill(TextStyle words, double room) => PressSpring(
    onPressed: onPressed,
    disabled: disabled,
    to: 0.96,
    semanticsLabel: spoken ?? label,
    builder: (context, pressed, child) => ConstrainedBox(
      // A finger needs 44 even where the pill is 32.
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        widthFactor: 1,
        child: Opacity(
          opacity: disabled ? 0.5 : 1,
          child: Container(
            constraints: BoxConstraints(minHeight: large ? 40 : 32),
            padding: EdgeInsets.symmetric(horizontal: large ? 18 : 12),
            // Grey on the white page; white inside a grey card.
            decoration: BoxDecoration(
              color: pressed
                  ? ZColors.hairline
                  : (OnGrey.of(context) ? ZColors.surface : ZColors.sunken),
              borderRadius: BorderRadius.circular(ZRadii.pill),
            ),
            child: child,
          ),
        ),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (plus) ...[
          ZIcon(
            'plus',
            size: large ? 16 : 14,
            color: ZColors.ink,
            strokeWidth: 2,
          ),
          SizedBox(width: large ? 8 : 5),
        ],
        // Words longer than the room there is end in "…" (a long label on a narrow phone with large text):
        // they never run past the pill.
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: room),
            child: Txt(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              maxScale: 1.3,
              style: words,
            ),
          ),
        ),
      ],
    ),
  );
}
