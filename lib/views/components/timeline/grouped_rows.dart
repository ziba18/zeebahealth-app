// iOS-style inset-grouped rows used by the period run screen and the period tracker: one white card per
// section, 56 pt rows, hairline dividers. A local port of the parts of rn_legacy/components/zeeba/records/
// GroupedRows.tsx those two screens use (Group, GroupRow, GroupHeading, GroupFooter, GroupSwitchRow). The shared
// records/ component belongs to the Profile port; switch to it once it lands and delete this file.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Switch;

import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';

const _rowPad = ZSpace.md;

/// The leading glyph sits in a 32 pt tinted tile, like iOS Settings.
const _glyph = 32.0;

/// Section heading over a group: small uppercase ink-2, 8 above the card.
class GroupHeading extends StatelessWidget {
  const GroupHeading({super.key, required this.title, this.top = 0});
  final String title;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: top,
      bottom: ZSpace.xs,
      left: ZSpace.xxs,
      right: ZSpace.xxs,
    ),
    child: Txt(title, variant: TxtVariant.groupLabel, header: true),
  );
}

/// The white card holding a section's rows. `clayEdge` draws the 4 pt bleeding edge ONCE down the card's left
/// side (bleeding rows only), and the rows and dividers start after it.
class Group extends StatelessWidget {
  const Group({
    super.key,
    required this.children,
    this.clayEdge = false,
    this.withIcons = false,
  });
  final List<Widget> children;
  final bool clayEdge;

  /// Rows lead with a glyph: dividers start under the label.
  final bool withIcons;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.circular(ZRadii.card),
        border: Border.all(color: ZColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            color: Color(0x0A101228),
          ),
          BoxShadow(
            offset: Offset(0, 6),
            blurRadius: 18,
            color: Color(0x0D101228),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: clayEdge ? 4 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Container(
                      height: 0.5,
                      margin: EdgeInsets.only(
                        left: withIcons
                            ? _rowPad + _glyph + ZSpace.sm
                            : _rowPad,
                      ),
                      color: ZColors.hairline,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
          if (clayEdge)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: ZColors.clay),
            ),
        ],
      ),
    );
  }
}

/// One row: label (17 ink) with an optional secondary line and her own words, and a chevron when it navigates.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.label,
    this.detail,
    this.quote,
    required this.onPressed,
    this.semanticsLabel,
  });
  final String label;
  final String? detail;

  /// Sam's own words for this row (e.g. a period-day note), shown as a serif Quote.
  final String? quote;
  final VoidCallback onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      scale: false,
      onPressed: () {
        Haptics.selection();
        onPressed();
      },
      semanticsLabel:
          semanticsLabel ??
          [
            label,
            detail,
            quote,
          ].whereType<String>().where((s) => s.isNotEmpty).join('. '),
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : const Color(0x00000000),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _rowPad,
            vertical: ZSpace.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt(label, variant: TxtVariant.body),
                    if (detail != null && detail!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Txt(detail!, variant: TxtVariant.secondary),
                    ],
                    if (quote != null && quote!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Quote(quote!, maxLines: 2),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              const ZIcon('chevron-right', size: 20, color: ZColors.ink3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Footer note under a group (13 pt, ink2).
class GroupFooter extends StatelessWidget {
  const GroupFooter(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: ZSpace.xs,
      left: ZSpace.md,
      right: ZSpace.md,
    ),
    child: Txt(text, variant: TxtVariant.caption, color: ZColors.ink2),
  );
}

/// A row with a switch. The whole row is the target (56 pt or taller), not only the small switch; the switch
/// itself only shows the state.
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
    return PressSpring(
      scale: false,
      onPressed: () {
        Haptics.selection();
        onChanged(!value);
      },
      button: false,
      checked: value,
      semanticsLabel: detail != null ? '$label. $detail' : label,
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : const Color(0x00000000),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _rowPad,
            vertical: ZSpace.sm,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: _glyph,
                  height: _glyph,
                  decoration: BoxDecoration(
                    color: ZColors.accentTint,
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
                  children: [
                    Txt(label, variant: TxtVariant.body),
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
                  child: Switch(
                    value: value,
                    onChanged: (_) {},
                    activeTrackColor: ZColors.accent,
                    activeThumbColor: ZColors.white,
                    inactiveTrackColor: ZColors.borderStrong,
                    inactiveThumbColor: ZColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
