// The guided tour's picture, drawn with the flow_showcase package: a softly blurred screen with a spotlight on
// ONE control and a card that says what it is, with Next, dots for each step, and "Skip tour" always there, so
// nobody is ever trapped. Since 7 Dec 2026 the tour walks through the whole app (Today → Evidence → Charts →
// For my doctor → Profile): before each step this file opens the screen the step is on and scrolls its target into
// view. Steps and memory live in blocs/tour_bloc.dart (+ shared domain/tour.dart).
//
// Mounted once in MainShell's overlay Stack; it draws nothing itself (the card is an entry in the root overlay,
// above the tab bar). While the tour runs MainShell ignores touches, so a tap that lands inside the spotlight
// cannot press the thing underneath by mistake.
//
// What flow_showcase does not offer, and how it is done here:
//   - a step on another screen → [AppTour] prepares the step (route, scroll) before showing it;
//   - telling "skipped" from "finished" → [AppTour.skipped];
//   - a target that is not on screen (a new account has no report yet) → that step is passed over;
//   - a picture in the card → [AppTour] lays the knitted Wren (assets/wren/wren-knitted.png, the kit's Wren)
//     over the card's stock "tap" icon on every step, in an entry of its own just above the card.
import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:flow_showcase/flow_showcase.dart';
// The card's widget is not exported; it is only used here to find the card's icon, where Wren goes.
// ignore: implementation_imports
import 'package:flow_showcase/src/overlay/flow_showcase_overlay.dart'
    show FlowShowcaseOverlay;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/records_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/go_router.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../kit/kit.dart';

/// A layer that fills the window, above the app, for the guides' spotlight and card.
///
/// flow_showcase measures what it points at in the window's coordinates and draws in its overlay's own. On a
/// phone the two are the same. On a tablet or in a wide browser window the app is a 600-point column in the
/// middle (material_app_child.dart) and the navigator's overlay is inside that column, so every spotlight sat
/// (window width - 600) / 2 to the right of its target (seen in the web preview, 18 Dec 2026). An overlay that
/// fills the window has the window's coordinates, so they agree again. It holds nothing and takes no touches
/// while no guide is running.
class TourLayer extends StatefulWidget {
  const TourLayer({super.key});

  static final _inside = GlobalKey(debugLabel: 'tour-layer');

  /// A place inside the layer to show a guide from, or [fallback] where the layer is not mounted (a test of
  /// one screen): then the guide goes in the nearest top overlay, as before.
  static BuildContext contextOr(BuildContext fallback) =>
      _inside.currentContext ?? fallback;

  @override
  State<TourLayer> createState() => _TourLayerState();
}

class _TourLayerState extends State<TourLayer> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (_) => SizedBox.shrink(key: TourLayer._inside),
  );

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}

/// The screen a step's target lives on, as a route.
String tourRoute(TourScreen screen) => switch (screen) {
  TourScreen.today => Routes.today,
  TourScreen.evidence => Routes.timeline,
  TourScreen.charts => Routes.charts,
  TourScreen.doctor => Routes.doctor,
  TourScreen.profile => Routes.profile,
};

/// A flow_showcase walk whose steps may be on different screens.
///
/// [prepare] is called before a step is shown: it opens the step's screen and answers whether the target is
/// there to point at. A step whose target is missing is passed over; if none is left the walk ends.
class AppTour extends FlowShowcaseController {
  AppTour({
    required super.steps,
    required this.prepare,
    this.wren,
    super.onComplete,
    super.style,
  }) : super(useRootOverlay: true);

  final Future<bool> Function(int index) prepare;

  /// Whether the step's card carries Wren's picture. Null = never.
  final bool Function(int index)? wren;

  /// Wren's width on the card. The stock icon underneath is 30 across.
  static const wrenSize = 46.0;

  /// True when she pressed "Skip tour" (as opposed to reaching the end).
  bool skipped = false;

  int _at = -1;
  bool _busy = false;
  bool _closed = false;

  /// Next (and the first step).
  @override
  void show(BuildContext context) => unawaited(_goTo(context, _at + 1));

  /// A dot was pressed.
  @override
  void jumpTo(BuildContext context, int index) {
    if (index == _at || index < 0 || index >= steps.length) return;
    unawaited(_goTo(context, index));
  }

  Future<void> _goTo(BuildContext context, int from) async {
    if (_busy || _closed) return; // a second tap while a screen is opening
    _busy = true;
    try {
      var i = from;
      while (i < steps.length && !await prepare(i)) {
        if (_closed) return;
        i++;
      }
      if (_closed) return;
      if (i >= steps.length || !context.mounted) {
        _closed = true;
        _removeWren();
        _removeShade();
        super.skip(); // takes the card away and calls onComplete; [skipped] stays false
        return;
      }
      _at = i;
      _removeWren();
      // Drawn on the layer that fills the window, so the spotlight lands on its target (see [TourLayer]).
      final layer = TourLayer.contextOr(context);
      _removeShade();
      // Before the card, so the card is above it.
      if (_ownShade) _addShade(layer, i);
      super.jumpTo(layer, i);
      if (wren?.call(i) ?? false) _addWren(layer, i);
    } finally {
      _busy = false;
    }
  }

  // ---- The dimmed screen, where this file draws it (the web) ----------------------------------------

  OverlayEntry? _shade;

  /// A step before this one was already dimmed: the next one does not fade in again.
  bool _shaded = false;

  void _removeShade() {
    final entry = _shade;
    if (entry != null && entry.mounted) entry.remove();
    _shade = null;
  }

  void _addShade(BuildContext context, int i) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final fade = _shaded ? Duration.zero : style.fadeDuration;
    _shaded = true;
    final entry = OverlayEntry(
      builder: (_) => _Shade(target: steps[i].key, fade: fade),
    );
    _shade = entry;
    overlay.insert(entry);
  }

  // ---- Wren on the card ---------------------------------------------------------------------------

  OverlayEntry? _wren;

  void _removeWren() {
    final entry = _wren;
    if (entry != null && entry.mounted) entry.remove();
    _wren = null;
  }

  /// Once the card for step [i] is laid out, finds its icon and puts Wren over it.
  void _addWren(BuildContext context, int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_closed || _at != i || !context.mounted) return;
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay == null) return;
      final icon = _cardIcon(overlay.context);
      if (icon == null) return;
      final centre = icon.localToGlobal(icon.size.center(Offset.zero));
      final still = style.fadeDuration == Duration.zero;
      _removeWren();
      final entry = OverlayEntry(
        builder: (_) => Positioned(
          left: centre.dx - wrenSize / 2,
          top: centre.dy - wrenSize / 2,
          width: wrenSize,
          height: wrenSize,
          // Never in the way of the card's buttons.
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: style.fadeDuration,
              builder: (_, t, child) => Opacity(opacity: t, child: child),
              // The card-coloured disc hides the stock icon; Wren sits on it.
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ZColors.raised,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Wren(
                    size: wrenSize - 4,
                    decorative: true,
                    animated: !still,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      _wren = entry;
      overlay.insert(entry);
    });
  }

  /// The icon at the top left of the card on screen, or null.
  static RenderBox? _cardIcon(BuildContext overlay) {
    Element? find(Element from, bool Function(Widget) test) {
      Element? hit;
      void visit(Element e) {
        if (hit != null) return;
        if (test(e.widget)) {
          hit = e;
          return;
        }
        e.visitChildren(visit);
      }

      from.visitChildren(visit);
      return hit;
    }

    final card = find(overlay as Element, (w) => w is FlowShowcaseOverlay);
    if (card == null) return null;
    final box = find(card, (w) => w is Icon)?.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  @override
  void skip() {
    if (_closed) return;
    skipped = true;
    _closed = true;
    _removeWren();
    _removeShade();
    super.skip();
  }

  @override
  void dispose() {
    _closed = true;
    _removeWren();
    _removeShade();
    super.dispose();
  }
}

/// The dimmed screen behind a guide's card, and the clear part over what the card points at.
const _shadeColor = Color(0x73101014);
const _shadeBlur = 5.0;

/// Small corners: the spotlight is cut exactly at the target's edge, and round corners would clip text that
/// reaches into them (the ends of the pain scale).
const _spotRadius = 10.0;

/// On the web this file dims the screen itself. The package cuts its spotlight with Path.combine, and in a
/// browser that came out with no hole whenever the target lay wholly inside the window: the card pointed at a
/// control as blurred as the rest (seen in the preview, 18 Dec 2026; a target that ran off an edge did get its
/// hole). Phones draw the package's own picture, as before.
const bool _ownShade = kIsWeb;

/// The dimmed, softly blurred screen with a clear hole over [target]: the package's picture, drawn with the
/// hole as a second shape in the same path (even-odd), which every renderer fills the same way. It sits under
/// the package's card and takes no touches.
class _Shade extends StatelessWidget {
  const _Shade({required this.target, required this.fade});

  final GlobalKey target;

  /// Zero = already there (the step before was dimmed too).
  final Duration fade;

  @override
  Widget build(BuildContext context) {
    final box = target.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return const SizedBox.shrink();
    final hole = box.localToGlobal(Offset.zero) & box.size;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: fade == Duration.zero ? 1 : 0, end: 1),
        duration: fade,
        builder: (_, t, child) => Opacity(opacity: t, child: child),
        child: ClipPath(
          clipper: _HoleClipper(hole),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: _shadeBlur, sigmaY: _shadeBlur),
            child: const ColoredBox(
              color: _shadeColor,
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _HoleClipper extends CustomClipper<Path> {
  const _HoleClipper(this.hole);

  final Rect hole;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(
      RRect.fromRectAndRadius(hole, const Radius.circular(_spotRadius)),
    );

  @override
  bool shouldReclip(_HoleClipper oldClipper) => oldClipper.hole != hole;
}

/// The look of every guide's card and spotlight (this tour, and the period tracker's own guide).
FlowShowcaseStyle tourStyle(BuildContext context, {required String skipLabel}) {
  // The tour is twelve steps, so the card has twelve dots beside its Next button: 232 across at the
  // package's fixed size (12 wide, 8 apart; flow_showcase 1.0.2 has no setting for it). With the card's full
  // edges that row fits a 393-wide phone and no narrower one: on a 375- or 360-wide phone the last dots ran
  // under the button (a tester, 19 Dec 2026). So every phone narrower than 393 has the tighter edges, which
  // makes the row fit down to 360 wide. Narrower than that (320 wide, or a larger phone with the display
  // zoomed) the card has the tightest edges and a smaller Next button (styles/showcase_theme.dart, `tight`),
  // which leaves the dots exactly their 232. The lasting answer is smaller dots, which the package's
  // version 1.1 can draw (`stepIndicatorDotSize`) and 1.0.2 cannot.
  final width = MediaQuery.sizeOf(context).width;
  final narrow = width < 393;
  final tight = width < 360;
  return FlowShowcaseStyle(
    // Where this file dims the screen itself ([_Shade]), the package's own dimming draws nothing.
    overlayColor: _ownShade ? const Color(0x00000000) : _shadeColor,
    blurSigma: _ownShade ? 0 : _shadeBlur,
    spotlightBorderRadius: _spotRadius,
    tooltipBorderRadius: 24,
    tooltipPadding: EdgeInsets.symmetric(
      horizontal: tight
          ? 8
          : narrow
          ? 14
          : 20,
      vertical: 18,
    ),
    tooltipMargin: EdgeInsets.symmetric(
      horizontal: tight
          ? 4
          : narrow
          ? 6
          : 16,
    ),
    fadeDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 370),
    nextButtonLabel: 'guide.next'.tr(),
    skipButtonLabel: skipLabel,
  );
}

/// How the tour changes screen. The app's router by default; a test gives its own.
class TourNav {
  const TourNav({required this.path, required this.go});

  /// The app's router.
  factory TourNav.router() {
    final router = locator<GoRouterProvider>().router;
    return TourNav(
      path: () => router.routerDelegate.currentConfiguration.uri.path,
      // The tour holds its screens as paths (it compares them with where she is); the jump itself is by name.
      go: (path) => router.pushNamed(RouteNames.forPath(path)!),
    );
  }

  final String Function() path;
  final void Function(String route) go;
}

class TourOverlay extends StatefulWidget {
  const TourOverlay({super.key, this.nav});

  /// Null = the app's router.
  final TourNav? nav;

  @override
  State<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<TourOverlay> {
  late final TourBloc _bloc = context.read<TourBloc>();
  late final TourNav _nav = widget.nav ?? TourNav.router();
  AppTour? _tour;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    _bloc.removeListener(_sync);
    _tour?.dispose();
    _tour = null;
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    if (_bloc.touring && _tour == null) {
      _begin();
    } else if (!_bloc.touring && _tour != null) {
      // Ended from outside (signed out, a test): take the card away without the finishing steps.
      _tour?.dispose();
      _tour = null;
    }
  }

  void _begin() {
    final today = todayKey();
    final loggedToday = locator<RecordsBloc>().records.symptom.any(
      (r) => r.data.date == today,
    );
    final tour = AppTour(
      steps: [
        for (final s in tourSteps)
          FlowShowcaseStep(
            key: TourTargets.keyFor(s.target),
            // Straight after her first entry the card already reads "Done for today": say that, not
            // "start here" (10 Dec 2026, seen on a phone).
            title: s.target == TourTarget.checkin && loggedToday
                ? 'Today is on your record'
                : s.title,
            content: s.target == TourTarget.checkin && loggedToday
                ? 'Each day starts here. This button opens the log: pain, bleeding and a note. You can add more any time.'
                : s.text,
          ),
      ],
      prepare: _prepare,
      // Wren takes the place of the stock icon on every card (developer's instruction, 7 Dec 2026), the two
      // steps on the For my doctor screen included. She is on the tour's card only, never in the report.
      wren: (_) => true,
      onComplete: _finished,
      style: tourStyle(context, skipLabel: 'guide.skip_tour'.tr()),
    );
    _tour = tour;
    // The card goes in the app's top overlay, above the tab bar (useRootOverlay finds it from here).
    tour.show(context);
  }

  void _finished() {
    final tour = _tour;
    _tour = null;
    if (!mounted) return;
    _bloc.end();
    // Finished (not skipped): bring her back to where recording starts. Skipped: leave her where she is.
    if (tour != null && !tour.skipped) {
      _nav.go(Routes.today);
    }
  }

  /// Opens the step's screen, waits for its target and scrolls it into view. False = nothing to point at.
  Future<bool> _prepare(int index) async {
    final step = tourSteps[index];
    final route = tourRoute(step.screen);
    if (_nav.path() != route) _nav.go(route);
    // A few tries: the screen may be opening for the first time, or its records may still be loading.
    for (var i = 0; i < 10; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_bloc.touring) return false;
      final onScreen = _nav.path() == route;
      final target = TourTargets.keyFor(step.target).currentContext;
      if (onScreen && target != null && target.mounted) {
        await _reveal(target);
        if (!mounted) return false;
        final rect = TourTargets.measure(step.target);
        if (rect != null && !rect.isEmpty) return true;
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    return false;
  }

  /// Scrolls [target] into view only when part of it is outside its list (so Today does not jump for a target
  /// that is already showing).
  Future<void> _reveal(BuildContext target) async {
    final scrollable = Scrollable.maybeOf(target);
    final box = target.findRenderObject();
    final port = scrollable?.context.findRenderObject();
    if (box is! RenderBox || port is! RenderBox) return;
    if (!box.hasSize || !port.hasSize) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final view = port.localToGlobal(Offset.zero) & port.size;
    if (rect.top >= view.top + 8 && rect.bottom <= view.bottom - 8) return;
    await Scrollable.ensureVisible(target, alignment: 0.3);
    await WidgetsBinding.instance.endOfFrame;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
