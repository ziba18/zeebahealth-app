// Bottom sheet. Port of rn_legacy/components/zeeba/kit-parts/Sheet.tsx (and its useReduceMotion hook).
//
// Two ways in, the same sheet:
//  - `ZSheet(visible: …, onClose: …)` — the RN API, declarative. Put it anywhere in the page's tree (it takes no
//    space). It draws into the ROOT overlay through an OverlayPortal, so it covers the tab bar like the RN Modal,
//    while staying part of the page's widget tree: its content rebuilds with the page's state and can read the
//    page's providers (page blocs) with context.select / context.read. Android back closes it (PopScope on the
//    page's route). Use this when porting `<Sheet visible={x} onClose={…}>`.
//  - `showZSheet(context, builder: (context, close) => …)` — imperative, for one-off sheets. It pushes a
//    transparent route on the root navigator, so back closes it; content only sees app-wide providers and
//    rebuilds on its own state (use a StatefulBuilder or a widget with its own state). Completes when it closes.
//
// Behaviour carried over from RN: 28 top radius, grabber, "✕ Close" pill top-right, scrim (tap closes), sticky
// header and footer slots, swipe down on the grabber/title row to dismiss (> 80 pt or a fast flick), opens with
// a gentle spring (no overshoot), a plain 200 ms fade under Reduce Motion, closes with a 200 ms fade-out, dismisses
// any toast on open, shrinks to the space above the keyboard (its header stays on screen) with the iOS "Done" bar,
// and a hairline appears under the sticky header once the body scrolls.
// On web the sheet disappears at once on close (RN did the same to avoid a dead first tap on an invisible layer).
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';
import 'icon.dart';
import 'press_spring.dart';
import 'toast.dart';
import 'txt.dart';

/// True when the user asked the OS to reduce motion (then sheets fade instead of sliding). RN `useReduceMotion`.
bool reduceMotionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// 20 pt glyph before the sheet title (e.g. clay droplet on Log bleeding).
class ZSheetTitleIcon {
  const ZSheetTitleIcon(this.name, {this.color});
  final IconName name;
  final Color? color;
}

/// The declarative sheet (RN `<Sheet>`). See the file comment.
class ZSheet extends StatefulWidget {
  const ZSheet({
    super.key,
    required this.visible,
    required this.onClose,
    required this.child,
    this.title,
    this.center,
    this.header,
    this.footer,
    this.full = false,
    this.page = false,
    this.bare = false,
    this.roundClose = true,
    this.scroll = true,
    this.closeLabel,
    this.scrollController,
    this.titleIcon,
    this.keepToast = false,
  });

  final bool visible;

  /// A sheet that opens puts away the app's one message ("Saved."), so it never sits over the sheet. True
  /// leaves it: the log pages coming back after a form opened from them was saved must not take that
  /// form's "saved" message away (19 Dec 2026, a tester: the pages came back in silence).
  final bool keepToast;

  /// Called on Close, Android back, scrim tap and swipe-down on the grabber/header. Set visible=false in it.
  final VoidCallback onClose;
  final Widget child;

  /// Sheet title (title 22/28).
  final String? title;

  /// A page-like title row (the log page): this control sits in the middle of the row and the close control
  /// moves to the start, as plain words. The [title] is then read out by a screen reader, not shown.
  final Widget? center;

  /// Sticky content under the title row (e.g. a DatePill or progress label). Doesn't scroll.
  final Widget? header;

  /// Sticky footer (e.g. the primary Save button). Doesn't scroll; sits above the keyboard.
  final Widget? footer;

  /// Fill the screen height (capture sheet). Default: hug content up to the top inset.
  final bool full;

  /// A whole page, not a sheet (the log pages; owner, 18 Dec 2026: "why does a half page show up? I just want
  /// to go to a whole new page like other apps do"). It fills the screen from the top edge, with square
  /// corners, no grabber and nothing of the page under it showing. It comes UP from the bottom edge and covers
  /// the tab bar, as Juno's "Log a symptom" does (seen in the app itself, 18 Dec 2026). Nothing outside it
  /// closes it: the close control in its title row does, and Android's back.
  final bool page;

  /// With [page]: the child draws the whole page itself, its own title row and its own pinned button
  /// included (the log pages copy Juno's, which have a round back button, the title, "2 of 4" and a round
  /// close). No title row, no padding and no footer are added here; [onClose] is then Android's back only.
  final bool bare;

  /// How Juno draws its own small sheets ("Log date", "Body location", 18 Dec 2026): a round grey button with
  /// a cross, and no line over the footer's button. Every sheet since 19 Dec 2026: before that only the log
  /// pages' sheets had it and the others had a "Close" pill, which a test agent counted as two designs. False
  /// brings the pill back.
  final bool roundClose;

  /// Set false when children manage their own scrolling.
  final bool scroll;

  /// Close-button label for screen readers. Default "Close".
  final String? closeLabel;

  /// The body scroll view, e.g. to `jumpTo(0)` when the content changes step (RN `scrollRef`).
  final ScrollController? scrollController;
  final ZSheetTitleIcon? titleIcon;

  @override
  State<ZSheet> createState() => _ZSheetState();
}

class _ZSheetState extends State<ZSheet> {
  // The portal is shown once, after the first frame (OverlayPortalController.show must not run during build),
  // and stays attached for the widget's life; while the sheet is not mounted it renders nothing there.
  final _portal = OverlayPortalController();
  late bool _mounted = widget.visible;

  // It waits until its page is really on screen. A page opened by its own address (a browser refresh, a link)
  // has the tab under it built but never laid out, and a portal attached there stopped every tap and scroll on
  // the page on top (22 Dec 2026: "What you track", opened over Today). A covered page has its tickers off.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_portal.isShowing || !TickerMode.valuesOf(context).enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_portal.isShowing) _portal.show();
    });
  }

  @override
  void didUpdateWidget(ZSheet old) {
    super.didUpdateWidget(old);
    // Re-opened before the fade ended: keep it mounted.
    if (widget.visible) _mounted = true;
  }

  void _hidden() {
    if (!mounted || widget.visible) return;
    setState(() => _mounted = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.visible,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.visible) widget.onClose();
      },
      child: OverlayPortal(
        controller: _portal,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (context) => !_mounted
            ? const SizedBox.shrink()
            : _SheetFrame(
                visible: widget.visible,
                onClose: widget.onClose,
                onHidden: _hidden,
                title: widget.title,
                center: widget.center,
                header: widget.header,
                footer: widget.footer,
                full: widget.full,
                page: widget.page,
                bare: widget.bare,
                roundClose: widget.roundClose,
                scroll: widget.scroll,
                closeLabel: widget.closeLabel,
                scrollController: widget.scrollController,
                titleIcon: widget.titleIcon,
                keepToast: widget.keepToast,
                child: widget.child,
              ),
        child: const SizedBox.shrink(),
      ),
    );
  }
}

/// Imperative sheet. `builder` gets a `close` callback; the future completes once the sheet has gone.
Future<void> showZSheet(
  BuildContext context, {
  required Widget Function(BuildContext context, VoidCallback close) builder,
  String? title,
  Widget? header,
  Widget? footer,
  bool full = false,
  bool scroll = true,
  String? closeLabel,
  ScrollController? scrollController,
  ZSheetTitleIcon? titleIcon,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    _ZSheetRoute(
      (context, onClose, visible, onHidden) => _SheetFrame(
        visible: visible,
        onClose: onClose,
        onHidden: onHidden,
        title: title,
        header: header,
        footer: footer,
        full: full,
        scroll: scroll,
        closeLabel: closeLabel,
        scrollController: scrollController,
        titleIcon: titleIcon,
        child: Builder(builder: (context) => builder(context, onClose)),
      ),
    ),
  );
}

typedef _FrameBuilder = Widget Function(
  BuildContext context,
  VoidCallback onClose,
  bool visible,
  VoidCallback onHidden,
);

class _ZSheetRoute extends PopupRoute<void> {
  _ZSheetRoute(this.frame);
  final _FrameBuilder frame;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _RouteSheetHost(frame: frame);
}

class _RouteSheetHost extends StatefulWidget {
  const _RouteSheetHost({required this.frame});
  final _FrameBuilder frame;

  @override
  State<_RouteSheetHost> createState() => _RouteSheetHostState();
}

class _RouteSheetHostState extends State<_RouteSheetHost> {
  bool _visible = true;
  bool _popped = false;

  void _close() {
    if (_visible) setState(() => _visible = false);
  }

  void _hidden() {
    if (_popped || !mounted) return;
    _popped = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_visible,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: widget.frame(context, _close, _visible, _hidden),
  );
}

/// The sheet itself: scrim, animation, drag, keyboard. Shared by both entry points.
class _SheetFrame extends StatefulWidget {
  const _SheetFrame({
    required this.visible,
    required this.onClose,
    required this.onHidden,
    required this.child,
    this.title,
    this.center,
    this.header,
    this.footer,
    this.full = false,
    this.page = false,
    this.bare = false,
    this.roundClose = true,
    this.scroll = true,
    this.closeLabel,
    this.scrollController,
    this.titleIcon,
    this.keepToast = false,
  });

  final bool visible;
  final bool keepToast;
  final VoidCallback onClose;
  final VoidCallback onHidden;
  final Widget child;
  final String? title;
  final Widget? center;
  final Widget? header;
  final Widget? footer;
  final bool full;
  final bool page;
  final bool bare;
  final bool roundClose;
  final bool scroll;
  final String? closeLabel;
  final ScrollController? scrollController;
  final ZSheetTitleIcon? titleIcon;

  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame>
    with TickerProviderStateMixin {
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
  ); // 0 hidden → 1 shown
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );
  // Sticky-edge hairline under the title/header once the body scrolls (V14).
  final ValueNotifier<bool> _scrolled = ValueNotifier(false);
  Timer? _fallback;
  bool _reduce = false;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    if (!_opened && widget.visible) _open();
  }

  @override
  void didUpdateWidget(_SheetFrame old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) _open();
    if (!widget.visible && old.visible) _close();
  }

  void _open() {
    _opened = true;
    _fallback?.cancel();
    if (!widget.keepToast) dismissToast();
    _drag.value = 0;
    _scrolled.value = false;
    // Settles with a gentle spring (no overshoot, so the sheet never lifts off the bottom edge); a plain fade
    // under Reduce Motion.
    if (_reduce) {
      _progress.animateTo(1, duration: ZMotion.fast, curve: Curves.easeOutQuad);
    } else {
      springTo(_progress, 1, ZSprings.sheet);
    }
  }

  void _close() {
    // Release focus / keyboard at once. On web, unmount immediately (no exit animation); on native, after the
    // 200 ms fade, with a timer fallback in case the animation never completes (review 1, UX #5).
    FocusManager.instance.primaryFocus?.unfocus();
    if (kIsWeb) {
      _progress.value = 0;
      // After this frame, never now: _close runs from didUpdateWidget, which is during build, and onHidden makes
      // the owner rebuild (or pops a route). Asking for that mid-build throws in a debug build ("setState() or
      // markNeedsBuild() called during build") and left a red error page over the app every time a sheet was
      // closed in the web preview (found 18 Dec 2026).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.visible) widget.onHidden();
      });
      return;
    }
    var done = false;
    void finish() {
      if (done) return;
      done = true;
      _fallback?.cancel();
      if (mounted && !widget.visible) widget.onHidden();
    }

    _progress
        .animateTo(0, duration: ZMotion.fast, curve: Curves.easeOutQuad)
        .whenCompleteOrCancel(finish);
    _fallback = Timer(ZMotion.fast + const Duration(milliseconds: 120), finish);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    final v = _drag.value + d.delta.dy;
    _drag.value = v < 0 ? 0 : v;
  }

  void _onDragEnd(DragEndDetails d) {
    if (_drag.value > 80 || d.velocity.pixelsPerSecond.dy > 800) {
      widget.onClose();
    } else {
      springTo(_drag, 0, ZSprings.settle);
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical && n.depth == 0) {
      final s = n.metrics.pixels > 2;
      if (s != _scrolled.value) _scrolled.value = s;
    }
    return false;
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _progress.dispose();
    _drag.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  /// The title row of a page-like sheet: the close control at the start, as plain words, and the sheet's own
  /// control in the middle (ChatGPT's picture of the Log page, "Close · Today"; Lovable's `.sheet-header`).
  Widget _centredRow(String closeLabel) {
    final title = widget.title;
    final middle = title == null
        ? widget.center!
        : Semantics(
            container: true,
            header: true,
            label: title,
            child: widget.center,
          );
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.only(left: ZLayout.gutter - ZSpace.sm),
            child: _CloseButton(
              label: closeLabel,
              onPressed: widget.onClose,
              plain: true,
            ),
          ),
        ),
        // The same room is kept on both sides, so the control is in the middle of the sheet.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 104),
          child: middle,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final height = mq.size.height;
    final insets = mq.padding;
    // Keyboard height: the sheet SHRINKS to the space above the keyboard (its header — e.g. Speak/Type — stays
    // on screen) instead of being pushed up off the top.
    final kb = mq.viewInsets.bottom;
    final ios = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    const doneBar = 44.0;
    final kbSpace = kb > 0 ? kb + (ios ? doneBar : 0) : 0.0;
    final page = widget.page;
    // A page reaches the top edge of the screen (its title row is moved down past the status bar); a sheet
    // stops short of it.
    final maxHeight = page
        ? height - kbSpace
        : height - insets.top - ZSpace.xs - kbSpace;
    final bottomPad = kb > 0
        ? ZSpace.sm
        : (insets.bottom > ZSpace.lg ? insets.bottom : ZSpace.lg);
    final closeLabel = widget.closeLabel ?? 'kit.close'.tr();

    final grabberAndTitle = GestureDetector(
      behavior: HitTestBehavior.opaque,
      // A page is not dragged away: it is closed with its close control.
      onVerticalDragUpdate: page ? null : _onDragUpdate,
      onVerticalDragEnd: page ? null : _onDragEnd,
      onVerticalDragCancel: page
          ? null
          : () => springTo(_drag, 0, ZSprings.settle),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (page)
            // No grabber on a page: room for the status bar, then the title row.
            SizedBox(height: insets.top + ZSpace.xs)
          else
            SizedBox(
              height: 20,
              child: Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: ZColors.borderStrong,
                    borderRadius: BorderRadius.circular(ZRadii.pill),
                  ),
                ),
              ),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: widget.center != null
                ? _centredRow(closeLabel)
                : Padding(
                    padding: const EdgeInsets.only(
                      left: ZLayout.gutter,
                      right: ZSpace.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              if (widget.titleIcon != null) ...[
                                ZIcon(
                                  widget.titleIcon!.name,
                                  size: 20,
                                  color: widget.titleIcon!.color ?? ZColors.ink,
                                ),
                                const SizedBox(width: ZSpace.xs),
                              ],
                              if (widget.title != null)
                                Flexible(
                                  child: Txt(
                                    widget.title!,
                                    variant: TxtVariant.title,
                                    header: true,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: ZSpace.sm),
                        if (widget.roundClose)
                          Padding(
                            padding: const EdgeInsets.only(right: ZSpace.xxs),
                            child: RoundIconButton(
                              icon: 'x',
                              label: closeLabel,
                              onPressed: widget.onClose,
                            ),
                          )
                        else
                          _CloseButton(
                            label: closeLabel,
                            onPressed: widget.onClose,
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );

    final Widget body = widget.scroll
        ? NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(
                ZLayout.gutter,
                ZSpace.xs,
                ZLayout.gutter,
                ZSpace.xl,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: widget.child,
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              ZLayout.gutter,
              ZSpace.xs,
              ZLayout.gutter,
              ZSpace.xl,
            ),
            child: widget.child,
          );

    final sheet = page && widget.bare
        ? Container(
            width: double.infinity,
            height: maxHeight < 0 ? 0 : maxHeight,
            color: ZColors.canvas,
            child: Material(
              type: MaterialType.transparency,
              child: widget.child,
            ),
          )
        : Container(
            width: double.infinity,
            height: widget.full || page ? maxHeight : null,
            constraints: BoxConstraints(
              maxHeight: maxHeight < 0 ? 0 : maxHeight,
            ),
            padding: EdgeInsets.only(
              bottom: widget.footer != null ? 0 : bottomPad,
            ),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ZColors.canvas,
              borderRadius: page
                  ? null
                  : BorderRadius.vertical(top: Radius.circular(ZRadii.sheet)),
              boxShadow: page ? null : ZShadows.sheet,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  grabberAndTitle,
                  if (widget.header != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: ZLayout.gutter,
                        right: ZLayout.gutter,
                        bottom: ZSpace.sm,
                      ),
                      child: widget.header,
                    ),
                  SizedBox(
                    height: 0,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      maxHeight: 1,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _scrolled,
                        builder: (context, s, child) => AnimatedOpacity(
                          opacity: s ? 1 : 0,
                          duration: const Duration(milliseconds: 370),
                          child: child,
                        ),
                        child: ColoredBox(
                          color: ZColors.hairline,
                          child: SizedBox(height: 1, width: double.infinity),
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    fit: widget.full || page ? FlexFit.tight : FlexFit.loose,
                    child: body,
                  ),
                  if (widget.footer != null)
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        ZLayout.gutter,
                        ZSpace.sm,
                        ZLayout.gutter,
                        bottomPad,
                      ),
                      decoration: BoxDecoration(
                        color: ZColors.canvas,
                        border: widget.roundClose
                            ? null
                            : Border(top: BorderSide(color: ZColors.hairline)),
                      ),
                      child: widget.footer,
                    ),
                ],
              ),
            ),
          );

    return IgnorePointer(
      // While closing (native fade), nothing inside takes touches.
      ignoring: !widget.visible,
      child: BlockSemantics(
        child: FocusScope(
          autofocus: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, child) => Opacity(
                    opacity: _progress.value.clamp(0.0, 1.0),
                    child: child,
                  ),
                  // On web a plain tap target, not a button: the Close pill is the keyboard/screen-reader way out,
                  // so the scrim is not a second "Close" Tab stop.
                  // A page has the page colour beside it where the window is wider than the page (a tablet,
                  // a browser), and a tap there does nothing. On a phone the page covers the screen by
                  // itself, and the page it rises over stays in view until it is covered (Juno).
                  child: page
                      ? ColoredBox(
                          color: mq.size.width > ZLayout.maxContentWidth
                              ? ZColors.canvas
                              : const Color(0x00000000),
                        )
                      : Semantics(
                          button: !kIsWeb,
                          label: kIsWeb ? null : closeLabel,
                          onTap: kIsWeb ? null : widget.onClose,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTap: widget.onClose,
                            child: ColoredBox(color: ZColors.scrim),
                          ),
                        ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(bottom: kbSpace),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ZLayout.maxContentWidth,
                      ),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_progress, _drag]),
                        builder: (context, child) {
                          final p = _progress.value;
                          // A sheet and a page both come up from the bottom edge (a page as a cover over
                          // the whole screen: Juno's "Log a symptom").
                          final offset = _reduce
                              ? Offset(0, _drag.value)
                              : Offset(0, (1 - p) * height + _drag.value);
                          final moved = Transform.translate(
                            offset: offset,
                            child: child,
                          );
                          return _reduce
                              ? Opacity(
                                  opacity: p.clamp(0.0, 1.0),
                                  child: moved,
                                )
                              : moved;
                        },
                        child: Semantics(
                          scopesRoute: true,
                          explicitChildNodes: true,
                          child: sheet,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // iOS "Done" bar on top of the keyboard, like Notes and Messages: one tap puts it away.
              if (kb > 0 && ios)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: kb,
                  height: doneBar,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
                    decoration: BoxDecoration(
                      color: ZColors.tabBar,
                      border: Border(
                        top: BorderSide(color: ZColors.hairline, width: 0.5),
                      ),
                    ),
                    alignment: Alignment.centerRight,
                    child: PressSpring(
                      scale: false,
                      onPressed: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      semanticsLabel: 'kit.done_hide_keyboard'.tr(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpace.xs,
                          vertical: ZSpace.xxs,
                        ),
                        child: Txt(
                          'kit.done'.tr(),
                          variant: TxtVariant.headline,
                          color: ZColors.accent,
                        ),
                      ),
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

/// A round grey button with one line icon: the back and close buttons of the log pages and of their small
/// sheets. Copied from Juno's (seen in the app, 18 Dec 2026): a 44 pt circle in the light grey fill, the icon
/// in the middle. A screen reader reads [label].
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.fill,
    this.iconColor,
    this.size = 44,
    this.iconSize = 20,
  });
  final IconName icon;
  final String label;
  final VoidCallback onPressed;

  /// Default: the grey fill (white, for a button that sits on a grey card).
  final Color? fill;
  final Color? iconColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: onPressed,
    to: 0.94,
    semanticsLabel: label,
    builder: (context, pressed, child) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pressed ? ZColors.hairline : (fill ?? ZColors.sunken),
      ),
      child: child,
    ),
    child: ZIcon(icon, size: iconSize, color: iconColor ?? ZColors.ink),
  );
}

/// The cross AND the word: a cross alone is a guess for someone new to phones.
class _CloseButton extends StatelessWidget {
  const _CloseButton({
    required this.label,
    required this.onPressed,
    this.plain = false,
  });
  final String label;
  final VoidCallback onPressed;

  /// No grey pill behind it: the cross and the word as plain text, at the start of a page-like sheet whose
  /// title sits in the middle (ChatGPT's and Lovable's "Close").
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final word = label.toLowerCase().startsWith('close')
        ? 'kit.close'.tr()
        : label;
    if (plain) {
      return PressSpring(
        scale: false,
        onPressed: onPressed,
        semanticsLabel: label,
        builder: (context, pressed, child) =>
            Opacity(opacity: pressed ? 0.6 : 1, child: child),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZIcon('x', size: 18, color: ZColors.ink),
                const SizedBox(width: 4),
                Txt(
                  word,
                  maxScale: 1.4,
                  style: TextStyle(
                    fontSize: 17,
                    height: 22 / 17,
                    fontWeight: FontWeight.w400,
                    color: ZColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: label,
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.6 : 1, child: child),
      child: Padding(
        // RN hitSlop 4: 40 tall pill in a 48 touch area.
        padding: const EdgeInsets.only(top: 4, bottom: 4, right: ZSpace.xxs),
        child: Container(
          height: 40,
          padding: const EdgeInsets.only(left: ZSpace.sm, right: ZSpace.md),
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(ZRadii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZIcon('x', size: 18, color: ZColors.ink),
              const SizedBox(width: 4),
              Txt(
                word,
                maxScale: 1.4,
                style: TextStyle(
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w600,
                  color: ZColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
