// Port of rn_legacy/components/zeeba/onboarding/ChoiceCard.tsx.
// The answers on a question screen: big cards with a picture and a word, and a tick that springs in when chosen.
//   ChoiceCard  full-width row (56 pt or taller): picture, label, optional second line, tick on the right
//   ChoiceTile  half-width tile for a grid, when there are too many answers to stack without scrolling
// Both give a selection tick on the phone's haptics and say "selected" to a screen reader.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart' hide BigButton;

enum ChoiceRole { checkbox, radio }

const _shadow = [
  BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0A000000)),
  BoxShadow(offset: Offset(0, 6), blurRadius: 18, color: Color(0x0D000000)),
];

/// Empty ring, or the accent disc with a tick that pops in.
class Tick extends StatelessWidget {
  const Tick({super.key, required this.on, this.size = 26});
  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? ZColors.accent : null,
      border: Border.all(
        color: on ? ZColors.accent : ZColors.borderStrong,
        width: 1.5,
      ),
    ),
    child: on
        ? Pop(
            from: 0.75,
            child: ZIcon(
              'check',
              size: size * 0.62,
              color: ZColors.onAccent,
              strokeWidth: 2.6,
            ),
          )
        : null,
  );
}

class _Picture extends StatelessWidget {
  const _Picture({
    this.icon,
    this.art,
    required this.selected,
    this.small = false,
  });
  final IconName? icon;
  final Widget? art;
  final bool selected;
  final bool small;

  @override
  Widget build(BuildContext context) {
    if (art != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        child: Center(widthFactor: 1, heightFactor: 1, child: art),
      );
    }
    if (icon == null) return const SizedBox.shrink();
    final d = small ? 32.0 : 40.0;
    return Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? ZColors.accent : ZColors.accentTint,
        borderRadius: BorderRadius.circular(small ? 11 : 13),
      ),
      child: ZIcon(
        icon!,
        size: small ? 19 : 22,
        color: selected ? ZColors.onAccent : ZColors.accent,
      ),
    );
  }
}

BoxDecoration _cardDecoration(bool selected, double radius) => BoxDecoration(
  color: selected ? ZColors.accentTint : ZColors.surface,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(
    color: selected ? ZColors.accent : ZColors.cardBorder,
    width: 2,
  ),
  boxShadow: _shadow,
);

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.label,
    this.detail,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.art,
    this.role = ChoiceRole.radio,
    this.disabled = false,
    this.dense = false,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onPressed;
  final IconName? icon;
  final Widget? art;
  final ChoiceRole role;
  final bool disabled;

  /// A shorter row (52 pt, small picture) for a list of many answers, so more of them fit without scrolling.
  final bool dense;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: disabled ? 0.5 : 1,
    child: PressScale(
      haptic: PressHaptic.selection,
      disabled: disabled,
      semanticsLabel: detail != null ? '$label. $detail' : label,
      checked: selected,
      onPressed: onPressed,
      child: Container(
        constraints: BoxConstraints(minHeight: dense ? 52 : 64),
        padding: EdgeInsets.symmetric(
          vertical: dense ? ZSpace.xs : ZSpace.sm,
          horizontal: ZSpace.md - 2,
        ),
        decoration: _cardDecoration(selected, dense ? 16 : 20),
        child: Row(
          children: [
            if (icon != null || art != null) ...[
              _Picture(icon: icon, art: art, selected: selected, small: dense),
              const SizedBox(width: ZSpace.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Txt(
                    label,
                    style: ZFont.semibold.copyWith(
                      fontSize: 17,
                      height: 22 / 17,
                      letterSpacing: -0.3,
                      color: ZColors.ink,
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 1),
                    Txt(detail!, variant: TxtVariant.secondary),
                  ],
                ],
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            Tick(on: selected),
          ],
        ),
      ),
    ),
  );
}

class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    this.detail,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.art,
    this.role = ChoiceRole.checkbox,
    this.disabled = false,
    this.center = false,
    this.compact = false,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onPressed;
  final IconName? icon;
  final Widget? art;
  final ChoiceRole role;
  final bool disabled;

  /// Picture above, words centred (time-of-day cards).
  final bool center;

  /// Tighter, for short phones, so more tiles fit without scrolling.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final labelStyle = ZFont.semibold.copyWith(
      fontSize: 15,
      height: 19 / 15,
      letterSpacing: -0.2,
      color: ZColors.ink,
    );
    final words = Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Txt(
          label,
          style: labelStyle,
          textAlign: center ? TextAlign.center : null,
        ),
        if (detail != null)
          Txt(
            detail!,
            variant: TxtVariant.caption,
            textAlign: center ? TextAlign.center : null,
          ),
      ],
    );
    final Widget body;
    if (center) {
      body = Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.md - ZSpace.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: _Picture(icon: icon, art: art, selected: selected),
                ),
                const SizedBox(height: 6),
                words,
              ],
            ),
          ),
          Positioned(
            top: 6 - ZSpace.sm,
            right: 6 - ZSpace.sm,
            child: Tick(on: selected, size: 20),
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Picture(
                icon: icon,
                art: art,
                selected: selected,
                small: compact,
              ),
              Tick(on: selected, size: compact ? 22 : 24),
            ],
          ),
          SizedBox(height: compact ? 2 : 6),
          words,
        ],
      );
    }
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: PressScale(
        haptic: PressHaptic.selection,
        disabled: disabled,
        semanticsLabel: detail != null ? '$label, $detail' : label,
        checked: selected,
        onPressed: onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 0 : 92),
          padding: compact
              ? const EdgeInsets.symmetric(
                  horizontal: ZSpace.sm,
                  vertical: ZSpace.xs + 2,
                )
              : const EdgeInsets.all(ZSpace.sm),
          decoration: _cardDecoration(selected, compact ? 18 : 20),
          child: body,
        ),
      ),
    );
  }
}
