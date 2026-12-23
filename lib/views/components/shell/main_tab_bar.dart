// Port of rn_legacy/components/zeeba/MainTabBar.tsx.
//
// 23 Dec 2026: Lovable's bar (its C3 look in C5's colours, kit/marble.dart): flat on the page with a hairline over
// it, the tab she is on in blue with a heavier word, a round ink + in the middle. It was a floating glass capsule
// with a sliding lozenge. Hidden while the keyboard is up.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class _TabSpec {
  const _TabSpec(this.labelKey, this.icon, this.tour);
  final String labelKey;
  final IconName icon;
  final TourTarget? tour;
}

const _tabs = [
  _TabSpec('shell.tab_today', 'sun', null),
  _TabSpec('shell.tab_evidence', 'book-open', TourTarget.tabEvidence),
  _TabSpec('shell.tab_charts', 'bar-chart', TourTarget.tabCharts),
  _TabSpec('shell.tab_doctor', 'file-text', TourTarget.tabDoctor),
];

/// The branch that is the Doctor / Report tab (its glyph hops when a saved entry's chip lands there).
const _doctorTab = 3;

/// The "+" sits in the middle of the capsule, between the second and third tab: five equal slots.
const _slots = 5;

/// The tab bar. [currentIndex] is the tab to show as selected (0 Today, 1 Evidence, 2 Doctor; on Profile pass
/// the tab Profile was opened from, so she is never "nowhere" — V18). [onTap] gets the tapped index.
/// [doctorBump]: bump its value when a saved entry's chip lands on the Doctor tab (the save moment), and the
/// Doctor glyph hops.
class MainTabBar extends StatefulWidget {
  const MainTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.doctorBump,
    this.onAdd,
  });

  /// The round "+" beside the tabs: opens Add (a note, bleeding, a medicine, an appointment, a reminder) from
  /// any tab. Null = no button.
  final VoidCallback? onAdd;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final ValueListenable<int>? doctorBump;

  @override
  State<MainTabBar> createState() => _MainTabBarState();
}

class _MainTabBarState extends State<MainTabBar> {
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.viewInsets.bottom > 0) return const SizedBox.shrink();
    final bottomInset = mq.padding.bottom - 6 > ZSpace.sm
        ? mq.padding.bottom - 6
        : ZSpace.sm;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Content fades out under the floating bar instead of ending on a hard line. 12 pt: short enough never
        // to wash over a pinned footer button (the Doctor tab's share bar).
        Positioned(
          left: 0,
          right: 0,
          top: -12,
          height: 12,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ZColors.canvas.withValues(alpha: 0), ZColors.canvas],
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ZColors.canvas,
            border: Border(top: BorderSide(color: ZColors.hairline)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ZSpace.md,
              ZSpace.xxs,
              ZSpace.md,
              bottomInset,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ZLayout.maxContentWidth,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final tabW =
                                c.maxWidth /
                                (widget.onAdd != null ? _slots : _tabs.length);
                            return Stack(
                              children: [
                                // The tab-bar node covers only the tabs, so it can never reach the platform
                                // without them ("a TabBar cannot be empty") when something clips the tabs away.
                                Semantics(
                                  container: true,
                                  label: 'shell.nav_label'.tr(),
                                  role: SemanticsRole.tabBar,
                                  explicitChildNodes: true,
                                  child: Row(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _tabs.length;
                                        i++
                                      ) ...[
                                        if (i == 2 && widget.onAdd != null)
                                          // The + is drawn over this gap, outside the tab-bar node (a
                                          // tab bar may only hold tabs).
                                          const Expanded(child: SizedBox()),
                                        Expanded(
                                          child: TourTargetBox(
                                            target: _tabs[i].tour,
                                            child: _TabItem(
                                              label: _tabs[i].labelKey.tr(),
                                              icon: _tabs[i].icon,
                                              focused: widget.currentIndex == i,
                                              bump: i == _doctorTab
                                                  ? widget.doctorBump
                                                  : null,
                                              onPressed: () => widget.onTap(i),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (widget.onAdd != null)
                                  Positioned(
                                    top: 0,
                                    bottom: 0,
                                    left: 2 * tabW,
                                    width: tabW,
                                    child: Center(
                                      // The tour's second step points here: the same log page, from any tab.
                                      child: TourTargetBox(
                                        target: TourTarget.noteMore,
                                        child: _AddFab(
                                          onPressed: widget.onAdd!,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The one way in to adding anything, on every tab: a round ink button with a plus, in the middle of the bar.
class _AddFab extends StatelessWidget {
  const _AddFab({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    to: 0.92,
    semanticsLabel: 'add.button_a11y'.tr(),
    onPressed: () {
      KitHaptics.selection();
      onPressed();
    },
    child: Container(
      width: 48,
      height: 48,
      // Lovable's round ink button (its C3 look, chosen by the owner 23 Dec 2026). It was a hexagon.
      decoration: BoxDecoration(color: ZColors.ink, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: ZIcon('plus', size: 24, color: ZColors.onAccent, strokeWidth: 2.2),
    ),
  );
}

/// One tab: a clear, simple glyph with its word always under it. When it becomes the selected tab the glyph
/// springs (a small hop and settle); when a saved entry's chip lands on the Doctor tab it bumps. Still under
/// Reduce Motion.
class _TabItem extends StatefulWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.focused,
    required this.onPressed,
    this.bump,
  });
  final String label;
  final IconName icon;
  final bool focused;
  final VoidCallback onPressed;
  final ValueListenable<int>? bump;

  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController.unbounded(
    vsync: this,
  ); // 0 rest → 1 peak → 0

  @override
  void initState() {
    super.initState();
    widget.bump?.addListener(_onBump);
  }

  @override
  void didUpdateWidget(_TabItem old) {
    super.didUpdateWidget(old);
    if (old.bump != widget.bump) {
      old.bump?.removeListener(_onBump);
      widget.bump?.addListener(_onBump);
    }
    if (widget.focused && !old.focused) _hop(1);
  }

  void _onBump() {
    if ((widget.bump?.value ?? 0) != 0) _hop(1.6);
  }

  void _hop(double peak) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _pop.value = peak;
    springTo(_pop, 0, ZSprings.hop);
  }

  @override
  void dispose() {
    widget.bump?.removeListener(_onBump);
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Selected = accent tint + heavier label, so state never rests on colour alone (WCAG 1.4.1).
    final tint = widget.focused ? ZColors.hero : ZColors.ink2;
    return PressSpring(
      role: SemanticsRole.tab,
      to: 0.94,
      onPressed: widget.onPressed,
      semanticsLabel: widget.label,
      selected: widget.focused,
      child: SizedBox(
        height: ZHeights.tabBar - 4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _pop,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, -3 * _pop.value),
                    child: Transform.scale(
                      scale: 1 + 0.2 * _pop.value,
                      child: child,
                    ),
                  ),
                  child: ZIcon(widget.icon, size: 24, color: tint),
                ),
              ),
              const SizedBox(height: 2),
              Txt(
                widget.label,
                variant: TxtVariant.tab,
                maxScale: 1.6,
                maxLines: 1,
                color: tint,
                style: TextStyle(
                  fontSize: 11,
                  height: 13 / 11,
                  fontWeight: widget.focused ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
