// Port of rn_legacy/components/zeeba/MainTabBar.tsx.
//
// Three tabs: Lucide 24 / 1.75 stroke, 11/13 label always visible. A floating glass capsule; the selected tab
// sits on a soft accent lozenge that slides between tabs, its glyph springs, and changing tab gives a selection
// tick. Hidden while the keyboard is up.
//
// Glass: in RN the capsule sits in a dock with a SOLID canvas background, below the scene (the scene never
// scrolls under it), so the blur only ever blurred plain canvas. Here the capsule is the same translucent fill
// over the same canvas, without a BackdropFilter: identical on screen and free at 120 Hz.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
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

class _MainTabBarState extends State<MainTabBar>
    with SingleTickerProviderStateMixin {
  // The selected tab's lozenge slides between tabs with a gentle spring.
  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );

  @override
  void didUpdateWidget(MainTabBar old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _slide.value = widget.currentIndex.toDouble();
      } else {
        springTo(_slide, widget.currentIndex.toDouble(), ZSprings.lozenge);
      }
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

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
        ColoredBox(
          color: ZColors.canvas,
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
                        clipBehavior: Clip.antiAlias,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: kIsWeb
                              ? ZColors.tabBar
                              : ZColors.tabBarTranslucent,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: ZColors.glassEdge),
                          boxShadow: const [
                            BoxShadow(
                              offset: Offset(0, 10),
                              blurRadius: 28,
                              color: Color(0x1A000000),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final tabW =
                                c.maxWidth /
                                (widget.onAdd != null ? _slots : _tabs.length);
                            double slot(double tab) => widget.onAdd == null
                                ? tab
                                : tab <= 1
                                ? tab
                                // Between tab 1 and 2 the lozenge crosses the + (two slots).
                                : tab < 2
                                ? 1 + (tab - 1) * 2
                                : tab + 1;
                            return Stack(
                              children: [
                                // The selected tab sits on a soft accent lozenge, like iOS 26's tab bar.
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  left: 0,
                                  width: tabW,
                                  child: AnimatedBuilder(
                                    animation: _slide,
                                    builder: (context, child) =>
                                        Transform.translate(
                                          offset: Offset(
                                            slot(_slide.value) * tabW,
                                            0,
                                          ),
                                          child: child,
                                        ),
                                    // A soft two-tone lozenge with a faint glow, so the selected tab reads at a
                                    // glance without shouting.
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            ZColors.accentTint,
                                            // A touch of the accent's warm end, in either palette.
                                            Color.lerp(
                                              ZColors.accentTint,
                                              ZColors.accent2,
                                              0.14,
                                            )!,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(26),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            offset: Offset(0, 2),
                                            blurRadius: 8,
                                            color: Color(0x14000000),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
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

/// The one way in to adding anything, on every tab: a hexagonal accent button with a plus, in the middle of the bar.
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
      width: ZHeights.tabBar - 2,
      height: ZHeights.tabBar - 2,
      // A soft-cornered hexagon (owner, 8 Dec 2026), point up.
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ZColors.accent2, ZColors.accent],
        ),
        shape: const StarBorder.polygon(sides: 6, pointRounding: 0.35),
        shadows: const [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 12,
            color: Color(0x33000000),
          ),
        ],
      ),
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
    final tint = widget.focused ? ZColors.accent : ZColors.ink3;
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
