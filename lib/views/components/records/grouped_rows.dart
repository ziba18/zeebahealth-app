// The grouped list of Profile and its pages: one card per section, 56 pt rows, a hairline between them inset
// past the leading glyph. The card is the same grey card as the log pages and the forms (Juno's: a grey fill,
// no outline, no shadow, a white tile for the picture), so every card in the app is one card. Before
// 19 Dec 2026 it was a white card with an outline and a shadow.
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const double _rowPad = ZSpace.md;

/// The leading glyph sits in a 32 pt tinted tile, like iOS Settings.
const double _glyph = 32;

/// Divider inset = row padding + glyph tile + gap, so it starts under the label.
const double _dividerInset = _rowPad + _glyph + ZSpace.sm;

/// The group card's look (also used by slivered lists: RecordsList): the grey card, no outline, no shadow.
BoxDecoration get groupDecoration => BoxDecoration(
  color: ZColors.sunken,
  borderRadius: BorderRadius.circular(ZRadii.card),
);

/// Section heading over a group: 15/20 600 ink-2, 8 above the card. With [icon]: a glyph before a larger title
/// (Profile's "Settings").
class GroupHeading extends StatelessWidget {
  const GroupHeading({super.key, required this.title, this.icon, this.top = 0});
  final String title;
  final IconName? icon;

  /// Space above (RN `style={{ marginTop }}`).
  final double top;

  @override
  Widget build(BuildContext context) {
    if (icon != null) {
      return Padding(
        padding: EdgeInsets.only(
          top: top,
          bottom: ZSpace.sm,
          left: ZSpace.xxs,
          right: ZSpace.xxs,
        ),
        child: Row(
          children: [
            ZIcon(icon!, size: 22, color: ZColors.ink),
            const SizedBox(width: ZSpace.xs),
            Flexible(
              child: Txt(title, variant: TxtVariant.section, header: true),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(
        top: top,
        bottom: ZSpace.xs,
        left: ZSpace.xxs,
        right: ZSpace.xxs,
      ),
      child: Txt(title, variant: TxtVariant.groupLabel, header: true),
    );
  }
}

/// True when [w] is a row with a leading glyph (its divider then starts under the label).
bool _hasIcon(Widget w) =>
    (w is GroupRow && w.icon != null) ||
    (w is GroupSwitchRow && w.icon != null);

/// The white card holding a section's rows. Children should be `GroupRow`s / `GroupSwitchRow`s.
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.semanticsLabel});
  final List<Widget> children;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: groupDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              GroupDivider(
                inset: _hasIcon(children[i]) ? _dividerInset : _rowPad,
              ),
            children[i],
          ],
        ],
      ),
    );
    return semanticsLabel == null
        ? card
        : Semantics(container: true, label: semanticsLabel, child: card);
  }
}

/// The hairline between rows.
class GroupDivider extends StatelessWidget {
  const GroupDivider({super.key, this.inset = _rowPad});
  final double inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: inset),
    child: SizedBox(height: 1, child: ColoredBox(color: ZColors.hairline)),
  );
}

/// A row's pressed background (sunken) over the whole row.
class _RowPress extends StatefulWidget {
  const _RowPress({
    required this.onPressed,
    required this.child,
    required this.semantics,
  });
  final VoidCallback onPressed;
  final Widget child;
  final Widget Function(Widget child) semantics;

  @override
  State<_RowPress> createState() => _RowPressState();
}

class _RowPressState extends State<_RowPress> {
  final _pressed = ValueNotifier(false);

  @override
  void dispose() {
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.semantics(
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => _pressed.value = true,
        onTapUp: (_) => _pressed.value = false,
        onTapCancel: () => _pressed.value = false,
        onTap: widget.onPressed,
        child: ValueListenableBuilder<bool>(
          valueListenable: _pressed,
          builder: (context, p, child) => ColoredBox(
            // One step darker than the grey card under it.
            color: p ? ZColors.hairline : const Color(0x00000000),
            child: child,
          ),
          child: ConstrainedBox(
            // 56 pt rows: a large, forgiving target for every setting.
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _rowPad,
                vertical: ZSpace.sm,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// One row: optional glyph tile, label (17 ink) with an optional secondary line, an optional trailing value
/// (ink-3) and a chevron when it navigates.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    this.icon,
    required this.label,
    this.detail,
    this.quote,
    this.value,
    required this.onPressed,
    this.chevron = true,
    this.semanticsLabel,
    this.danger = false,
  });

  final IconName? icon;
  final String label;
  final String? detail;

  /// Sam's own words for this row (e.g. a period-day note), in quotation marks.
  final String? quote;
  final String? value;
  final VoidCallback onPressed;
  final bool chevron;
  final String? semanticsLabel;

  /// The label and glyph in error red (Delete account).
  final bool danger;

  @override
  Widget build(BuildContext context) {
    // Under ~280 px (200% zoom) the decorative icon goes and the gap closes, so words are not broken mid-word.
    final tight = MediaQuery.sizeOf(context).width < 280;
    final label =
        semanticsLabel ??
        [
          this.label,
          detail,
          quote,
          value,
        ].where((s) => s != null && s.isNotEmpty).join('. ');
    return _RowPress(
      onPressed: () {
        KitHaptics.selection();
        onPressed();
      },
      semantics: (child) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: child,
      ),
      child: Row(
        children: [
          if (icon != null && !tight) ...[
            Container(
              width: _glyph,
              height: _glyph,
              decoration: BoxDecoration(
                color: danger ? ZColors.errorTint : ZColors.surface,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: ZIcon(
                icon!,
                size: 18,
                color: danger ? ZColors.error : ZColors.accent,
              ),
            ),
            SizedBox(width: tight ? ZSpace.xs : ZSpace.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(this.label, color: danger ? ZColors.error : null),
                if (detail != null && detail!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Txt(detail!, variant: TxtVariant.secondary),
                ],
                if (quote != null && quote!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Txt(
                    '“${curly(quote!)}”',
                    variant: TxtVariant.secondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (value != null && value!.isNotEmpty) ...[
            SizedBox(width: tight ? ZSpace.xs : ZSpace.sm),
            Txt(
              value!,
              color: ZColors.ink3,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (chevron) ...[
            SizedBox(width: tight ? ZSpace.xs : ZSpace.sm),
            ZIcon('chevron-right', size: 20, color: ZColors.ink3),
          ],
        ],
      ),
    );
  }
}

/// A grey rounded group of form fields, a hairline between each, the boxes and chips inside it white. Copied
/// from Juno's own forms (its "Add medication" pages and the cards of its log pages, seen in the app on
/// 19 Dec 2026): a grey card with no outline and no shadow. Before that it was a white card with an outline.
/// A label between a form's cards ("After the appointment"): the log pages' own small grey label ("Something
/// else": medium 15, 6 in from the cards' edge, 20 over it and 10 under it). [FieldGroup] gives it no card:
/// until 19 Dec 2026 the words sat in a grey card by themselves and read as a question with nothing to answer.
class FieldHeading extends StatelessWidget {
  const FieldHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: Txt(
      text,
      header: true,
      maxScale: 1.4,
      style: ZFont.medium.copyWith(
        fontSize: 15,
        height: 20 / 15,
        color: ZColors.ink2,
      ),
    ),
  );
}

class FieldGroup extends StatelessWidget {
  const FieldGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // One grey card per question, the card of the log pages (26 corners, 16 inside, 12 apart): Juno asks one
    // thing in one card. Before 19 Dec 2026 a form was one tall card split by hairlines, which a test agent
    // read as a different design from the log pages.
    // OnGrey: the chips, option rows and text boxes inside are plain white, with no outline.
    return OnGrey(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++)
            if (children[i] is FieldHeading)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : ZSpace.lg),
                child: children[i],
              )
            else
              Container(
                margin: EdgeInsets.only(
                  top: i == 0
                      ? 0
                      : (children[i - 1] is FieldHeading ? 10 : ZSpace.sm),
                ),
                padding: const EdgeInsets.all(ZSpace.md),
                decoration: BoxDecoration(
                  color: ZColors.sunken,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: children[i],
              ),
        ],
      ),
    );
  }
}

/// Footer note under a group (13 pt, ink2 — ink3 fails AA on the sunken background).
class GroupFooter extends StatelessWidget {
  const GroupFooter(this.text, {super.key, this.top = ZSpace.xs});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, left: ZSpace.md, right: ZSpace.md),
    child: Txt(text, variant: TxtVariant.caption, color: ZColors.ink2),
  );
}

/// One choice in a short list (reminder time): a full-width 56 pt row, ticked when chosen.
class GroupChoiceRow extends StatelessWidget {
  const GroupChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    void tap() {
      if (!selected) {
        KitHaptics.selection();
        onPressed();
      }
    }

    return _RowPress(
      onPressed: tap,
      semantics: (child) => Semantics(
        label: label,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        excludeSemantics: true,
        onTap: tap,
        child: child,
      ),
      child: Row(
        children: [
          Expanded(
            child: Txt(
              label,
              style: selected
                  ? const TextStyle(fontWeight: FontWeight.w600)
                  : null,
            ),
          ),
          if (selected)
            ZIcon('check', size: 22, color: ZColors.accent, strokeWidth: 2.4),
        ],
      ),
    );
  }
}

/// A row with a native-style switch, for settings groups. The whole row is the target (56 pt or taller), not
/// only the small switch, the same as the two rows on the consent screen; the switch itself only shows the state.
class GroupSwitchRow extends StatelessWidget {
  const GroupSwitchRow({
    super.key,
    required this.label,
    this.detail,
    required this.value,
    required this.onChanged,
    this.icon,
  });
  final String label;
  final String? detail;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconName? icon;

  @override
  Widget build(BuildContext context) {
    void tap() {
      KitHaptics.selection();
      onChanged(!value);
    }

    return _RowPress(
      onPressed: tap,
      semantics: (child) => Semantics(
        label: detail != null ? '$label. $detail' : label,
        toggled: value,
        excludeSemantics: true,
        onTap: tap,
        child: child,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: _glyph,
              height: _glyph,
              decoration: BoxDecoration(
                color: ZColors.surface,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: ZIcon(icon!, size: 18, color: ZColors.accent),
            ),
            const SizedBox(width: ZSpace.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(label),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Txt(detail!, variant: TxtVariant.secondary),
                ],
              ],
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          IgnorePointer(
            child: ExcludeSemantics(
              child: Switch.adaptive(
                value: value,
                onChanged: (_) {},
                activeTrackColor: ZColors.accent,
                inactiveTrackColor: ZColors.borderStrong,
                thumbColor: WidgetStatePropertyAll(ZColors.white),
                trackOutlineColor: const WidgetStatePropertyAll(
                  Color(0x00000000),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
