// Loading placeholder: card-shaped bars that breathe (opacity 0.55 ↔ 1). Static under Reduce Motion.
// Announced once as "Loading" and hidden from screen readers otherwise.
// Port of rn_legacy/components/zeeba/kit-parts/Skeleton.tsx.
// `SkeletonCards.circles` (15 Dec 2026) is the shape of Today's "At a glance" card: a heading bar, then one card
// with a row of discs, two short bars under each.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';

class SkeletonCards extends StatefulWidget {
  const SkeletonCards({super.key, this.count = 2, this.label})
    : circles = false;

  /// One card holding `count` discs side by side, under a heading bar.
  const SkeletonCards.circles({super.key, this.count = 3, this.label})
    : circles = true;
  final int count;
  final bool circles;

  /// Default "Loading".
  final String? label;

  @override
  State<SkeletonCards> createState() => _SkeletonCardsState();
}

class _SkeletonCardsState extends State<SkeletonCards>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: 0.55,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor, [double height = 14]) =>
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: widthFactor,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: ZColors.sunken,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        );
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(ZSpace.md),
      decoration: BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.circular(ZRadii.card),
        border: Border.all(color: ZColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(0.38, 12),
          const SizedBox(height: ZSpace.sm),
          bar(0.92),
          const SizedBox(height: ZSpace.sm),
          bar(0.70),
        ],
      ),
    );
    Widget centred(double width, [double height = 12]) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: ZColors.sunken,
        borderRadius: BorderRadius.circular(7),
      ),
    );
    final glance = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: ZSpace.xxs, bottom: ZSpace.sm),
          child: centred(110, 16),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpace.xs,
            vertical: ZSpace.md,
          ),
          decoration: BoxDecoration(
            color: ZColors.surface,
            borderRadius: BorderRadius.circular(ZRadii.card),
            border: Border.all(color: ZColors.hairline),
          ),
          child: Row(
            children: [
              for (var i = 0; i < widget.count; i++)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: ZColors.sunken,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: ZSpace.sm),
                      centred(68, 14),
                      const SizedBox(height: ZSpace.xs),
                      centred(48),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return Semantics(
      label: widget.label ?? 'kit.loading'.tr(),
      liveRegion: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: FadeTransition(
          opacity: _opacity,
          child: widget.circles
              ? glance
              : Column(
                  children: [
                    for (var i = 0; i < widget.count; i++) ...[
                      if (i > 0) const SizedBox(height: ZSpace.sm),
                      card,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
