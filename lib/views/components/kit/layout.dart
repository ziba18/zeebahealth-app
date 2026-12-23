// Port of rn_legacy/components/zeeba/kit-parts/layout.tsx.

import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import 'controls.dart';
import 'icon.dart';
import 'kit_haptics.dart';
import 'motion.dart' show Rise;
import 'press_spring.dart';
import 'sheet.dart' show RoundIconButton;
import 'tour_target.dart';
import 'txt.dart';

// ---- Screen structure ---------------------------------------------------------------------

/// ScreenLarge's back affordance (RN `back={{ label, onPress }}`).
class ScreenBack {
  const ScreenBack(this.label, {this.onPressed});
  final String label;
  final VoidCallback? onPressed;
}

/// Tab-root / pushed screen: safe-area top, canvas, large title (34/41) with an optional right accessory
/// ("+"), optional subtitle (greeting, 8 below the title), 16 gutter, content capped at 600 wide. Pass `back`
/// for pushed screens to show a BackChevron: the round button pinned at the top left, there however far the
/// page has scrolled. Tab roots pass `left` (HeaderAvatar): it sits in
/// the top-left corner with the title under it, and `right` then moves up to the top-right corner of that row.
///
/// Content: `children` (a stretched Column, like an RN View) and/or `slivers` (for lists that can grow: use
/// SliverList.builder there). The scroll ends with 80 pt of clearance so a toast never covers the last action,
/// plus the keyboard height when it is up. When the large title scrolls away a small centred title fades in on a
/// translucent bar.
class ScreenLarge extends StatefulWidget {
  const ScreenLarge({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleChild,
    this.left,
    this.right,
    this.back,
    this.children = const [],
    this.slivers = const [],
    this.scroll = true,
    this.padding,
    this.scrollController,
    this.footer,
    this.wide = false,
    this.brand = false,
    this.grouped = false,
    this.rise = true,
    this.barTitle,
    this.logHead = true,
  });

  final String title;

  /// What the small bar says in place of [title] once the page has scrolled, while it holds a value. Records
  /// names the stretch of time of the row under the bar ("Previous 7 days", "August"), the way the Photos app
  /// names the days on screen in its own bar.
  final ValueListenable<String?>? barTitle;

  /// A string subtitle (body, ink2) …
  final String? subtitle;

  /// … or any widget under the title.
  final Widget? subtitleChild;

  /// The profile avatar on tab roots. It sits on the title's own line, at the far end (9 Dec 2026: it used to
  /// have a row to itself above the title, which the owner read as an empty gap).
  final Widget? left;
  final Widget? right;
  final ScreenBack? back;
  final List<Widget> children;

  /// Extra slivers after `children` (scroll screens only).
  final List<Widget> slivers;
  final bool scroll;

  /// Replaces the content padding (RN `contentStyle`). Default: 16 gutter, 80 bottom.
  final EdgeInsets? padding;
  final ScrollController? scrollController;

  /// Pinned under the scroll area (rare — e.g. a share bar).
  final Widget? footer;

  /// Desktop web only: lets the content run to a wider column (two-column screens).
  final bool wide;

  /// Small ZEEBA HEALTH wordmark above the title (sign in / register), so the auth screens carry the brand.
  final bool brand;

  /// iOS inset-grouped screens (Settings and its pages). Same canvas as every screen since 11 Nov 2026; kept so
  /// callers need not change.
  final bool grouped;

  /// Sections fade up in turn when the page opens (scrolling pages only). False where a page does its own.
  final bool rise;

  /// The head of the log pages (Juno's, measured in the app on 18 Dec 2026): the title is on the round back
  /// button's own line, in bold 26, with [subtitle] under it in the grey of the log's "2 of 4" and [right] at
  /// the row's end, where the log pages have their round close button. EVERY page with a way [back] has it
  /// since 19 Dec 2026: before that only a form, a saved entry and a period's days did, and Profile, its
  /// pages and the period tracker had a large title on a line of its own under the button (a tester counted
  /// two frames). False keeps that large title, for a reading page whose title is a sentence ("Endometriosis:
  /// what doctors look for" would be drawn very small on one line).
  final bool logHead;

  @override
  State<ScreenLarge> createState() => _ScreenLargeState();
}

class _ScreenLargeState extends State<ScreenLarge> {
  // A pushed page: the round back button is 44 across; the small title bar ends 8 under it.
  static const double _backSize = 44;
  static const double _backBelow = 8;

  /// Where a pushed page's title row starts, under the status bar: where the log pages' does (10 under the
  /// status bar; 26 under the top edge of a window that has none), so a form opened from the log pages has
  /// its back button and its title where theirs were. Until 19 Dec 2026 it was 4, and the title jumped.
  double get _backTop {
    final inset = MediaQuery.paddingOf(context).top;
    return (inset > 16 ? 0 : 16 - inset) + 10;
  }

  final ValueNotifier<double> _barOpacity = ValueNotifier(0);
  final ValueNotifier<double> _pull = ValueNotifier(0);

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final o = ((n.metrics.pixels - 36) / 32).clamp(0.0, 1.0);
    if (o != _barOpacity.value) _barOpacity.value = o;
    // Pulled down past the top: the large title grows a little (up to 12%), like iOS.
    final pull = (-n.metrics.pixels).clamp(0.0, 140.0) / 140.0;
    if (pull != _pull.value) _pull.value = pull;
    return false;
  }

  @override
  void dispose() {
    _barOpacity.dispose();
    _pull.dispose();
    super.dispose();
  }

  Widget _head() {
    final w = widget;
    if (w.logHead && w.back != null) {
      // Under the title, in the grey of the log pages' "2 of 4" ("3 saved").
      final Widget? under =
          w.subtitleChild ??
          (w.subtitle == null
              ? null
              : Txt(
                  w.subtitle!,
                  maxScale: 1.4,
                  style: ZFont.regular.copyWith(
                    fontSize: 16,
                    height: 20 / 16,
                    color: ZColors.ink2,
                  ),
                ));
      return Padding(
        // The pinned button is 4 nearer the edge than the page's cards, as on the log pages; the title
        // starts 13 after it, and 22 lie between this row and the first card.
        padding: EdgeInsetsDirectional.only(top: _backTop, bottom: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: _backSize - 4 + 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _backSize,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      // A long title on a narrow phone is drawn smaller, on one line.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Txt(
                          w.title,
                          header: true,
                          maxLines: 1,
                          maxScale: 1.3,
                          style: ZFont.display.copyWith(
                            fontSize: 26,
                            height: 32 / 26,
                            letterSpacing: -0.4,
                            color: ZColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (under != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: under,
                    ),
                ],
              ),
            ),
            if (w.right != null) ...[
              const SizedBox(width: ZSpace.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _backSize),
                child: Center(widthFactor: 1, heightFactor: 1, child: w.right),
              ),
            ],
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.sm, bottom: ZSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The way back is pinned over the page (see build): this is its room.
          if (w.back != null) SizedBox(height: _backTop + _backSize),
          if (w.brand)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: ZSpace.xs),
                child: Txt(
                  'kit.brand'.tr(),
                  variant: TxtVariant.caption,
                  color: ZColors.accent,
                  style: const TextStyle(
                    fontSize: 13,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                // RN shrinks the large title to fit two lines (adjustsFontSizeToFit); here it wraps to two lines.
                Expanded(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _pull,
                    builder: (context, pull, child) =>
                        pull <= 0 || MediaQuery.disableAnimationsOf(context)
                        ? child!
                        : Transform.scale(
                            scale: 1 + 0.12 * Curves.easeOut.transform(pull),
                            alignment: AlignmentDirectional.centerStart.resolve(
                              Directionality.of(context),
                            ),
                            child: child,
                          ),
                    child: Txt(
                      w.title,
                      variant: TxtVariant.largeTitle,
                      header: true,
                      maxLines: 2,
                    ),
                  ),
                ),
                if (w.right != null) ...[
                  const SizedBox(width: ZSpace.xs),
                  w.right!,
                ],
                if (w.left != null) ...[
                  const SizedBox(width: ZSpace.xs),
                  w.left!,
                ],
              ],
            ),
          ),
          if (w.subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs),
              child: Txt(
                w.subtitle!,
                variant: TxtVariant.body,
                color: ZColors.ink2,
              ),
            )
          else if (w.subtitleChild != null)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs),
              child: w.subtitleChild,
            ),
        ],
      ),
    );
  }

  // A page opened on top of a tab covers the tab bar, and the tab's own page under it grows by the bar's
  // height. A tab scrolled to its end was pushed down by that much and stayed there when she came back (seen
  // on the report tab, whose last rows each open a page; 19 Dec 2026). The page now ends with exactly the
  // room the bar gave up, so the place she was at does not move. The height with the bar showing is the
  // shortest this page has been on this screen.
  double _shortest = double.infinity;
  double _screenHeight = 0;

  double _roomGivenUp(double viewport, double screenHeight) {
    if (screenHeight != _screenHeight) {
      _screenHeight = screenHeight;
      _shortest = viewport;
    }
    if (viewport < _shortest) _shortest = viewport;
    return viewport - _shortest;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final maxW = w.wide && kIsWeb ? 1040.0 : ZLayout.maxContentWidth;
    final backTop = _backTop;
    // The small bar's title is centred on the back button's own line.
    final barTop = w.back != null ? backTop - _backBelow : 0.0;
    final pad =
        w.padding ??
        const EdgeInsets.fromLTRB(
          ZLayout.gutter,
          0,
          ZLayout.gutter,
          ZHeights.toastClearance,
        );
    Widget content;
    if (w.scroll) {
      content = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          controller: w.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                left: pad.left,
                right: pad.right,
                top: pad.top,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  // Every scrolling page arrives the same way: its sections fade up one after another (12 Dec
                  // 2026). Opacity and a transform only; once, when the page is first built.
                  children: [
                    _head(),
                    for (final (i, child) in w.children.indexed)
                      w.rise ? Rise(index: i > 7 ? 7 : i, child: child) : child,
                  ],
                ),
              ),
            ),
            for (final s in w.slivers)
              SliverPadding(
                padding: EdgeInsets.only(left: pad.left, right: pad.right),
                sliver: s,
              ),
            SliverToBoxAdapter(child: _KeyboardPad(base: pad.bottom)),
            // A tab's own page: the room the tab bar gives up while a page covers it (see _roomGivenUp).
            if (w.back == null)
              SliverLayoutBuilder(
                builder: (context, constraints) => SliverToBoxAdapter(
                  child: SizedBox(
                    height: _roomGivenUp(
                      constraints.viewportMainAxisExtent,
                      MediaQuery.sizeOf(context).height,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    } else {
      content = Padding(
        padding: EdgeInsets.only(
          left: pad.left,
          right: pad.right,
          top: pad.top,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_head(), ...w.children],
        ),
      );
    }
    content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: content,
      ),
    );
    return Material(
      color: ZColors.canvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: content),
                  if (w.scroll)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      // Taller on a pushed page, so the round back button fits inside the bar.
                      height: w.back != null
                          ? backTop + _backSize + _backBelow
                          : 44,
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: ValueListenableBuilder<double>(
                            valueListenable: _barOpacity,
                            builder: (context, o, child) => o <= 0
                                ? const SizedBox.shrink()
                                : Opacity(opacity: o, child: child),
                            child: w.barTitle == null
                                ? _NavBar(title: w.title, top: barTop)
                                : ValueListenableBuilder<String?>(
                                    valueListenable: w.barTitle!,
                                    builder: (context, t, _) => _NavBar(
                                      title: t ?? w.title,
                                      top: barTop,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  // The page fades out over its pinned button, as the log pages do (Juno's): no line there.
                  if (w.footer != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 24,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                ZColors.canvas.withValues(alpha: 0),
                                ZColors.canvas,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  // The way back: pinned at the top left, over the page and over the small title bar. It
                  // sits 4 nearer the edge than the page's cards, as the log pages' round buttons do.
                  if (w.back != null)
                    Positioned(
                      top: backTop,
                      left: 0,
                      right: 0,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxW),
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: pad.left > 4 ? pad.left - 4 : 0,
                              right: pad.right,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: BackChevron(
                                label: w.back!.label,
                                onPressed: w.back!.onPressed,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (w.footer != null)
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxW),
                  child: Container(
                    width: double.infinity,
                    // The bottom inset is the phone's own (the home indicator) on a page that covers the tab
                    // bar; under the tab bar it is 0.
                    padding: EdgeInsets.fromLTRB(
                      ZLayout.gutter,
                      ZSpace.sm,
                      ZLayout.gutter,
                      ZSpace.sm + MediaQuery.paddingOf(context).bottom,
                    ),
                    color: ZColors.canvas,
                    child: w.footer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The scroll's bottom clearance plus the keyboard (only this rebuilds while the keyboard animates).
///
/// It also keeps the field she is typing in above the keyboard. The page does not shrink when the keyboard
/// opens (the keyboard lies over its lower part), so Flutter's own "show the caret" thinks a field under the
/// keyboard is on screen. Seen on a phone, 10 Dec 2026: the medicine name was typed blind.
class _KeyboardPad extends StatefulWidget {
  const _KeyboardPad({required this.base});
  final double base;

  @override
  State<_KeyboardPad> createState() => _KeyboardPadState();
}

class _KeyboardPadState extends State<_KeyboardPad> {
  double _inset = 0;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_reveal);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset > _inset) _reveal();
    _inset = inset;
  }

  // Once the keyboard has stopped moving (it reports its height in steps), bring the focused field to the upper
  // part of what is left of the screen, if the keyboard covers it.
  void _reveal() {
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final media = MediaQuery.of(context);
      final keyboard = media.viewInsets.bottom;
      final field = FocusManager.instance.primaryFocus?.context;
      if (keyboard <= 0 || field == null) return;
      // Only a field in the same scroll view as this pad.
      final mine = Scrollable.maybeOf(context);
      if (mine == null || Scrollable.maybeOf(field) != mine) return;
      final box = field.findRenderObject();
      if (box is! RenderBox || !box.attached) return;
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      if (bottom + ZSpace.md <= media.size.height - keyboard) return;
      Scrollable.ensureVisible(
        field,
        alignment: 0.2,
        duration: media.disableAnimations ? Duration.zero : ZMotion.base,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    FocusManager.instance.removeListener(_reveal);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: widget.base + MediaQuery.viewInsetsOf(context).bottom);
}

/// The small centred title on a solid canvas bar with a hairline.
///
/// No blur: a BackdropFilter here re-blurred everything scrolling under it on every frame of every scroll, on
/// every screen (the costliest paint in the app at 120 Hz), to tint a 44 pt strip over a near-white page. The
/// tab bar dropped its blur for the same reason (shell/main_tab_bar.dart).
class _NavBar extends StatelessWidget {
  const _NavBar({required this.title, this.top = 0});
  final String title;

  /// Room over the title (a pushed page's bar starts above the back button's line).
  final double top;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZColors.canvas,
      border: Border(
        bottom: BorderSide(color: ZColors.borderStrong, width: 0.5),
      ),
    ),
    child: Padding(
      padding: EdgeInsets.only(top: top),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: 0.6,
          child: Txt(
            title,
            variant: TxtVariant.headline,
            maxLines: 1,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

/// Tab path → its visible title, so Profile's BackChevron can name the tab it came from.
String _tabTitleFor(String path) {
  if (path.startsWith(Routes.timeline)) return 'kit.tab_evidence'.tr();
  if (path.startsWith(Routes.charts)) return 'kit.tab_charts'.tr();
  if (path.startsWith(Routes.doctor)) return 'kit.tab_doctor'.tr();
  return 'kit.tab_today'.tr();
}

/// RN lib/humanName.ts: treat machine-made handles (Apple relay ids, auto handles) as "no name".
bool _isHumanName(String? n) {
  if (n == null) return false;
  final v = n.trim();
  if (v.isEmpty || v.length > 60) return false;
  if (RegExp(r'[._]').hasMatch(v)) return false;
  if (RegExp(r'\d').hasMatch(v)) return false;
  if (RegExp(
    r'^[0-9a-f-]{16,}$',
    caseSensitive: false,
  ).hasMatch(v.replaceAll(RegExp(r'\s'), ''))) {
    return false;
  } // A single lowercase token with no vowels reads as a random handle, not a name.
  if (!RegExp(r'\s').hasMatch(v) &&
      v == v.toLowerCase() &&
      v.length >= 6 &&
      !RegExp('[aeiou]', caseSensitive: false).hasMatch(v)) {
    return false;
  }
  return true;
}

/// 48 avatar (initial) that opens Profile. Top-left on every tab, above the title (owner, 26 Nov 2026).
/// Opens `/profile?from=<tab title>` so Profile's BackChevron can name the tab it came from.
class HeaderAvatar extends StatelessWidget {
  const HeaderAvatar({super.key, this.tour = false});

  /// Today only: the guided tour points at this one.
  final bool tour;

  @override
  Widget build(BuildContext context) {
    final name = context.select((UserBloc b) => b.profile?.displayName);
    final email = context.select((UserBloc b) => b.user?.email);
    final source = _isHumanName(name) ? name!.trim() : email;
    final initial = (source == null || source.isEmpty ? 'A' : source[0])
        .toUpperCase();
    return TourTargetBox(
      target: tour ? TourTarget.avatar : null,
      child: PressSpring(
        to: 0.94,
        onPressed: () {
          KitHaptics.selection();
          final from = _tabTitleFor(GoRouterState.of(context).uri.path);
          context.pushNamed(
            RouteNames.profile,
            queryParameters: {'from': from},
          );
        },
        semanticsLabel: 'kit.avatar_label'.tr(),
        semanticsHint: 'kit.avatar_hint'.tr(),
        child: SizedBox.square(
          dimension: 48,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: ZColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: ZColors.hairline),
                  boxShadow: const [
                    BoxShadow(
                      offset: Offset(0, 1),
                      blurRadius: 2,
                      color: Color(0x0F101228),
                    ),
                    BoxShadow(
                      offset: Offset(0, 4),
                      blurRadius: 10,
                      color: Color(0x0F101228),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Txt(
                  initial,
                  style: ZFont.semibold.copyWith(
                    fontSize: 17,
                    height: 22 / 17,
                    color: ZColors.ink,
                  ),
                ),
              ),
              // A small gear on the corner says what this opens, without relying on the initial alone.
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: ZColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: ZColors.hairline),
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 1),
                        blurRadius: 2,
                        color: Color(0x1F000000),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: ZIcon('settings', size: 12, color: ZColors.ink2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The way back from a pushed page: a round grey button with a chevron, 44 across. Juno's back button and
/// the log pages' own (kit/sheet.dart RoundIconButton). ScreenLarge pins it at the top left. There is no word
/// beside it; a screen reader reads "Back to {label}". Before 19 Dec 2026 it was a white pill with a shadow
/// and the name of the page behind it, a look of this app's own making.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    key: ValueKey('back:$label'),
    icon: 'chevron-left',
    iconSize: 22,
    label: 'kit.back_to'.tr(namedArgs: {'label': label}),
    onPressed:
        onPressed ??
        () {
          if (context.canPop()) context.pop();
        },
  );
}

/// Section heading, title 22/28, 12 below.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.right});
  final String title;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Txt(
              title,
              variant: TxtVariant.title,
              header: true,
              maxLines: 1,
            ),
          ),
          if (right != null) ...[const SizedBox(width: ZSpace.sm), right!],
        ],
      ),
    );
  }
}

// ---- Cards --------------------------------------------------------------------------------

/// RN CardTone. `standard` is RN 'default' (a Dart keyword).
enum CardTone {
  standard,
  sunken,
  selected,
  error,
  hero,
  coral,
  blue,
  green,
  plain,
}

// Depth: white cards sit on the white page with a hairline edge and a soft, NEUTRAL two-layer shadow (no colour
// in a shadow: colour is for her data).
const _depthCard = [
  BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x08000000)),
  BoxShadow(offset: Offset(0, 8), blurRadius: 24, color: Color(0x0D000000)),
];
const _depthHero = [
  BoxShadow(offset: Offset(0, 2), blurRadius: 4, color: Color(0x0A000000)),
  BoxShadow(offset: Offset(0, 18), blurRadius: 40, color: Color(0x14000000)),
];

({Color bg, Color border, List<BoxShadow>? shadow}) _tone(CardTone tone) =>
    switch (tone) {
      CardTone.sunken => (
        bg: ZColors.sunken,
        border: ZColors.sunken,
        shadow: null,
      ),
      CardTone.selected || CardTone.blue => (
        bg: ZColors.accentTint,
        border: ZColors.accentTint,
        shadow: null,
      ),
      CardTone.error || CardTone.coral => (
        bg: ZColors.errorTint,
        border: ZColors.error,
        shadow: null,
      ),
      CardTone.green => (
        bg: ZColors.savedTint,
        border: ZColors.savedTint,
        shadow: null,
      ),
      CardTone.hero => (
        bg: ZColors.surface,
        border: ZColors.cardBorder,
        shadow: _depthHero,
      ),
      CardTone.plain => (
        bg: ZColors.surface,
        border: ZColors.cardBorder,
        shadow: null,
      ),
      CardTone.standard => (
        bg: ZColors.surface,
        border: ZColors.cardBorder,
        shadow: _depthCard,
      ),
    };

/// White card, hairline border, radius 20, padding 16, soft resting shadow. `tone: CardTone.hero` swaps in the
/// one permitted bigger shadow (Today hero / document preview only). `clayEdge` draws the 4 px bleeding edge on
/// the left. To scroll it into view (RN onLayout), give it a GlobalKey and call Scrollable.ensureVisible.
class ZCard extends StatelessWidget {
  const ZCard({
    super.key,
    required this.child,
    this.tone = CardTone.standard,
    this.clayEdge = false,
    this.padding,
    this.borderColor,
    this.color,
  });

  final Widget child;
  final CardTone tone;
  final bool clayEdge;

  /// Default 16 all round (24 on the left with the clay edge).
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = _tone(tone);
    return _CardBox(
      bg: color ?? t.bg,
      border: borderColor ?? t.border,
      shadow: t.shadow,
      clayEdge: clayEdge,
      padding: padding,
      // On the grey card, chips, option rows and text boxes are plain white with no outline.
      child: tone == CardTone.sunken && color == null
          ? OnGrey(child: child)
          : child,
    );
  }
}

class _CardBox extends StatelessWidget {
  const _CardBox({
    required this.bg,
    required this.border,
    required this.shadow,
    required this.clayEdge,
    required this.child,
    this.padding,
  });
  final Color bg, border;
  final List<BoxShadow>? shadow;
  final bool clayEdge;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ZRadii.card),
        border: Border.all(color: border),
        boxShadow: shadow,
      ),
      child: Stack(
        children: [
          Padding(
            padding:
                padding ??
                EdgeInsets.fromLTRB(
                  clayEdge ? ZSpace.lg + 4 : ZSpace.md,
                  ZSpace.md,
                  ZSpace.md,
                  ZSpace.md,
                ),
            child: child,
          ),
          if (clayEdge)
            Positioned(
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

/// A screen-reader action on a PressableCard (RN accessibilityActions + onAccessibilityAction).
class CardAction {
  const CardAction(this.label, this.onInvoke);
  final String label;
  final VoidCallback onInvoke;
}

/// Tappable Card with a chevron-right (ink3, 20) and a pressed state (springs to 0.98, sunken fill).
class PressableCard extends StatelessWidget {
  const PressableCard({
    super.key,
    required this.child,
    required this.onPressed,
    this.chevron = true,
    this.clayEdge = false,
    this.flat = false,
    this.semanticsLabel,
    this.semanticsHint,
    this.actions = const [],
    this.padding,
  });

  final Widget child;
  final VoidCallback onPressed;
  final bool chevron;
  final bool clayEdge;

  /// The flat grey card of the log pages (Juno's rows): no outline and no shadow.
  final bool flat;
  final String? semanticsLabel;
  final String? semanticsHint;

  /// Extra screen-reader actions; the default action is still onPressed.
  final List<CardAction> actions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final card = PressSpring(
      to: 0.98,
      onPressed: onPressed,
      semanticsLabel: semanticsLabel,
      semanticsHint: semanticsHint,
      builder: (context, pressed, child) => flat
          ? _CardBox(
              bg: pressed ? ZColors.hairline : ZColors.sunken,
              border: pressed ? ZColors.hairline : ZColors.sunken,
              shadow: null,
              clayEdge: clayEdge,
              padding: padding,
              child: OnGrey(child: child!),
            )
          : _CardBox(
              bg: pressed ? ZColors.sunken : ZColors.surface,
              border: ZColors.cardBorder,
              shadow: _depthCard,
              clayEdge: clayEdge,
              padding: padding,
              child: child!,
            ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48 - ZSpace.md * 2),
        child: Row(
          children: [
            Expanded(child: child),
            if (chevron) ...[
              const SizedBox(width: ZSpace.sm),
              ZIcon('chevron-right', size: 20, color: ZColors.ink3),
            ],
          ],
        ),
      ),
    );
    if (actions.isEmpty) return card;
    return Semantics(
      customSemanticsActions: {
        for (final a in actions)
          CustomSemanticsAction(label: a.label): a.onInvoke,
      },
      child: card,
    );
  }
}

/// The screen's one big number: a 48 pt numeral (omit `big` for a sentence-only state), a headline line and a
/// secondary sub-line. Pass `onPressed` to make the whole card a PressableCard.
class HeroNumber extends StatelessWidget {
  const HeroNumber({
    super.key,
    this.big,
    required this.line,
    required this.sub,
    this.onPressed,
    this.semanticsHint,
  });
  final String? big;
  final String line;
  final String sub;
  final VoidCallback? onPressed;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final win = MediaQuery.sizeOf(context);
    // Under ~240 pt wide (200% text) 17 pt "appointment" no longer fits the column and breaks mid-word.
    final narrow = win.width < 240;
    // 320-wide phones: a smaller numeral tile lets the text sit beside it instead of dropping underneath.
    final compact = win.width < 360 && win.width >= 240;
    // SE-class heights: one row (small numeral + the line), no sub-line, so the capture prompt stays on the first screen.
    final short = win.height < 640 && !narrow;
    final tile = short
        ? 48.0
        : compact
        ? 60.0
        : 76.0;
    final numSize = short
        ? (28.0, 32.0)
        : compact
        ? (36.0, 40.0)
        : (48.0, 52.0);
    final body = LayoutBuilder(
      builder: (context, c) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt(
              line,
              variant: TxtVariant.headline,
              style: narrow
                  ? const TextStyle(fontSize: 15, height: 20 / 15)
                  : null,
            ),
            if (!short) ...[
              const SizedBox(height: ZSpace.xxs),
              Txt(sub, variant: TxtVariant.secondary),
            ],
          ],
        );
        final numeral = big == null
            ? null
            : Container(
                constraints: BoxConstraints(minWidth: tile),
                height: tile,
                padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
                decoration: BoxDecoration(
                  color: ZColors.accentTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Txt(
                    big!,
                    variant: TxtVariant.numeral,
                    style: TextStyle(
                      fontSize: numSize.$1,
                      height: numSize.$2 / numSize.$1,
                    ),
                  ),
                ),
              );
        // The text drops under the numeral on very narrow screens instead of being squeezed to one letter wide.
        final basis = short ? 90.0 : 130.0;
        if (numeral == null) return text;
        if (c.maxWidth - tile - ZSpace.md < basis) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              numeral,
              const SizedBox(height: ZSpace.xxs),
              text,
            ],
          );
        }
        return Row(
          children: [
            numeral,
            const SizedBox(width: ZSpace.md),
            Expanded(child: text),
          ],
        );
      },
    );
    if (onPressed == null) return ZCard(child: body);
    return PressableCard(
      onPressed: onPressed!,
      chevron: !narrow,
      semanticsHint: semanticsHint,
      semanticsLabel: short ? '${big ?? ''} $line. $sub' : null,
      child: body,
    );
  }
}

/// Icon-in-an-accent-tint-circle + label tile, built to sit two across (put two in a Row of Expanded, or a
/// Wrap with half-width SizedBoxes); a one-tap shortcut.
class QuickTile extends StatelessWidget {
  const QuickTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconName icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      onPressed: () {
        KitHaptics.selection();
        onPressed();
      },
      semanticsLabel: label,
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpace.sm,
          vertical: ZSpace.xs,
        ),
        decoration: BoxDecoration(
          color: pressed ? ZColors.canvas : ZColors.surface,
          borderRadius: BorderRadius.circular(ZRadii.row + 4),
          border: Border.all(color: ZColors.cardBorder),
        ),
        child: child,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: ZColors.accentTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: ZIcon(icon, size: 18, color: ZColors.accent),
          ),
          const SizedBox(width: ZSpace.xs),
          Expanded(
            child: Txt(
              label,
              variant: TxtVariant.secondary,
              color: ZColors.ink,
              maxScale: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Rows & text helpers ------------------------------------------------------------------

/// One row of "Here's what I noted" / entry detail: caption label, her exact phrase in the serif (optional),
/// the app's tidy value in body INK (grey label, ink content — V4), chevron when tappable. When the row is empty
/// and `addLabel` is given, it shows an AddFieldChip instead ("+ Add where").
class NotedRow extends StatelessWidget {
  const NotedRow({
    super.key,
    required this.label,
    this.quote,
    this.value,
    this.onPressed,
    this.addLabel,
    this.first = false,
  });
  final String label;
  final String? quote;
  final String? value;
  final VoidCallback? onPressed;
  final String? addLabel;

  /// Omit the top divider (first row in a card).
  final bool first;

  @override
  Widget build(BuildContext context) {
    final q = quote?.trim() ?? '';
    final v = value?.trim() ?? '';
    final empty = q.isEmpty && v.isEmpty;
    Widget row(Widget child) => Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(vertical: ZSpace.sm),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: ZColors.hairline)),
            ),
      child: child,
    );
    if (empty && addLabel != null && onPressed != null) {
      return row(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt(label, variant: TxtVariant.caption),
            const SizedBox(height: ZSpace.xxs),
            AddFieldChip(label: addLabel!, onPressed: onPressed!, onGrey: true),
          ],
        ),
      );
    }
    final inner = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt(label, variant: TxtVariant.caption),
              if (!(empty && addLabel != null)) ...[
                if (q.isNotEmpty) ...[
                  const SizedBox(height: ZSpace.xxs),
                  // Her words in the page's own letters (the slanted serif was this app's invention).
                  Txt('“${curly(q)}”', variant: TxtVariant.body),
                ],
                if (v.isNotEmpty) ...[
                  const SizedBox(height: ZSpace.xxs),
                  Txt(v, variant: TxtVariant.body),
                ],
              ],
            ],
          ),
        ),
        if (onPressed != null && !(empty && addLabel != null)) ...[
          const SizedBox(width: ZSpace.sm),
          ZIcon('chevron-right', size: 20, color: ZColors.ink3),
        ],
      ],
    );
    if (onPressed == null) return row(inner);
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: [
        label,
        quote,
        value,
      ].where((s) => s != null && s.isNotEmpty).join('. '),
      semanticsHint: 'kit.edit'.tr(),
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.7 : 1, child: child),
      child: row(inner),
    );
  }
}

/// Facts in secondary ink2 joined with " · " (empties skipped).
class FactLine extends StatelessWidget {
  const FactLine({super.key, required this.parts, this.maxLines, this.style});
  final List<String?> parts;
  final int? maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = parts
        .whereType<String>()
        .where((p) => p.trim().isNotEmpty)
        .join(' · ');
    if (text.isEmpty) return const SizedBox.shrink();
    return Txt(
      text,
      variant: TxtVariant.secondary,
      maxLines: maxLines,
      style: style,
    );
  }
}

/// RN EmptyState `action`.
class EmptyAction {
  const EmptyAction(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;
}

/// Calm empty state: one line in ink2, optional single action. No guilt. `illustration` is for a quiet,
/// wordless picture only. `icon`: a 32 pt ink3 glyph above the line. `fill`: centre it vertically in the
/// remaining space (put it in an Expanded / SliverFillRemaining) instead of hanging from the top (V30).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.action,
    this.icon,
    this.illustration,
    this.fill = false,
  });
  final String message;
  final EmptyAction? action;
  final IconName? icon;
  final Widget? illustration;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final glyph =
        illustration ??
        (icon != null ? ZIcon(icon!, size: 32, color: ZColors.ink3) : null);
    final col = Padding(
      padding: EdgeInsets.only(
        top: ZSpace.xxxl,
        bottom: fill ? 80 : ZSpace.xxxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: fill
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (glyph != null) ...[glyph, const SizedBox(height: ZSpace.lg)],
          Txt(
            message,
            variant: TxtVariant.body,
            color: ZColors.ink2,
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[
            const SizedBox(height: ZSpace.lg),
            SizedBox(
              width: double.infinity,
              child: Button(label: action!.label, onPressed: action!.onPressed),
            ),
          ],
        ],
      ),
    );
    return fill ? Center(child: col) : col;
  }
}

/// App/system error (network, mic permission) — never about the body.
class InlineError extends StatelessWidget {
  const InlineError({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: BoxDecoration(
          color: ZColors.errorTint,
          borderRadius: BorderRadius.circular(ZRadii.input),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ZIcon('alert-circle', size: 20, color: ZColors.error),
            const SizedBox(width: ZSpace.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(
                    message,
                    style: ZFont.medium.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      color: ZColors.error,
                    ),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: ZSpace.xxs),
                    Button(
                      label: 'kit.try_again'.tr(),
                      variant: ButtonVariant.text,
                      alignStart: true,
                      onPressed: onRetry!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "If you feel very unwell or you’re worried, contact your GP, NHS 111 or 999." (RN SAFETY_TEXT)
String get safetyText => 'kit.safety_text'.tr();

/// The fixed safety line (Profile + foot of the summary builder). Static: NEVER triggered by content.
class SafetyLine extends StatelessWidget {
  const SafetyLine({super.key, this.style});
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Txt(
    safetyText,
    variant: TxtVariant.secondary,
    textAlign: TextAlign.center,
    style: style,
  );
}

class ConfirmAction {
  const ConfirmAction({
    required this.label,
    required this.onPressed,
    this.variant,
  });
  final String label;
  final VoidCallback onPressed;
  final ButtonVariant? variant;
}

/// In-page confirmation (use instead of a dialog, always). Up to 3 actions, stacked.
/// `destructive` (review 2, N21): a WHITE card with an error hairline; the destructive action (variant
/// destructive, or legacy primary) is a 48 error-outline button and the rest are quiet text buttons beside it,
/// all in one row — the confirm is clearly the main action, Cancel is clearly the way out. Scroll it into view
/// with a GlobalKey + Scrollable.ensureVisible (RN onLayout).
class ConfirmCard extends StatelessWidget {
  const ConfirmCard({
    super.key,
    required this.title,
    this.message,
    required this.actions,
    this.destructive = false,
  });
  final String title;
  final String? message;
  final List<ConfirmAction> actions;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final list = actions.take(3).toList();
    var confirmIdx = -1;
    if (destructive) {
      confirmIdx = list.indexWhere(
        (a) =>
            a.variant == ButtonVariant.destructive ||
            a.variant == ButtonVariant.primary,
      );
      if (confirmIdx < 0) confirmIdx = 0;
    }
    return ZCard(
      borderColor: destructive ? ZColors.error : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(title, variant: TxtVariant.headline),
                if (message != null) ...[
                  const SizedBox(height: ZSpace.xxs),
                  Txt(
                    message!,
                    variant: TxtVariant.secondary,
                    color: ZColors.ink,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: ZSpace.md),
          if (destructive)
            Row(
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const SizedBox(width: ZSpace.xs),
                  if (i == confirmIdx)
                    Expanded(
                      child: Button(
                        label: list[i].label,
                        variant: ButtonVariant.destructiveOutline,
                        onPressed: list[i].onPressed,
                      ),
                    )
                  else
                    Button(
                      label: list[i].label,
                      variant: ButtonVariant.text,
                      onPressed: list[i].onPressed,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpace.md,
                      ),
                    ),
                ],
              ],
            )
          else
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) const SizedBox(height: ZSpace.xs),
              Button(
                label: list[i].label,
                variant: list[i].variant ?? ButtonVariant.secondary,
                onPressed: list[i].onPressed,
              ),
            ],
        ],
      ),
    );
  }
}

/// Small leading glyph + text row (entry cards' top line: "✎ Wed 24 Sep · 14:10"). The text is caption meta so
/// it never competes with the quote or fact line; pass `variant: TxtVariant.secondary` for the old 15 ink2 look.
class GlyphLine extends StatelessWidget {
  const GlyphLine({
    super.key,
    required this.icon,
    required this.text,
    this.clay = false,
    this.variant = TxtVariant.caption,
  });
  final IconName icon;
  final String text;
  final bool clay;
  final TxtVariant variant;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ZIcon(icon, size: 20, color: clay ? ZColors.clay : ZColors.ink),
        const SizedBox(width: ZSpace.xs),
        Flexible(child: Txt(text, variant: variant)),
      ],
    );
  }
}
