// The tabs scaffold. Port of rn_legacy/app/(tabs)/_layout.tsx (+ components/zeeba/MainTabBar.tsx in
// views/components/shell/main_tab_bar.dart). Its side effects (records follow the signed-in user, the offline
// notice and quiet refresh, sending queued notes on resume) live in MainShellBloc.
//
// Tabs (flow D, 8 Dec 2026): Home · Records · + · Charts · Report. Branch 4 (Profile) is reached from the avatar (HeaderAvatar) top-left
// on every tab; the tab bar draws only the first four and, on Profile, keeps the tab it came from tinted.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/main_shell_bloc.dart';
import '../../../blocs/save_moment_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/quick_actions.dart';
import '../../components/capture/save_flight.dart';
import '../../components/guide/milestone_host.dart';
import '../../components/guide/tour_overlay.dart';
import '../../components/kit/kit.dart';
import '../../components/log/log_sheet.dart';
import '../../components/shell/main_tab_bar.dart';
import 'tab_arrivals.dart';

/// The tabs scaffold: Today · Evidence · For my doctor (Profile is reached from the avatar), plus the
/// overlays that sit above every tab (capture sheet, save flight, milestones, tour).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<MainShellBloc>(),
    child: _MainShellView(shell: shell),
  );
}

class _MainShellView extends StatefulWidget {
  const _MainShellView({required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<_MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<_MainShellView>
    with SingleTickerProviderStateMixin {
  static const _visibleTabs = 4;

  // Changing tab: the page she lands on fades in and rises a few points (180 ms). Opacity and a transform
  // only, so nothing is laid out again; under Reduce Motion it does not run.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 370),
    value: 1,
  );
  late final Animation<double> _enterCurve = CurvedAnimation(
    parent: _enter,
    curve: Curves.easeOutCubic,
  );

  late final MainShellBloc _bloc = context.read<MainShellBloc>();
  int _seenStaleNotice = 0;

  /// The last visible tab she was on: Profile keeps it tinted.
  int _origin = 0;

  /// The visible tab whose own page was last on top, and whether the page on top before this move was a
  /// tab's own page (or Profile's): see [_noteArrival].
  int _rootTab = todayTab;
  bool _topWasRoot = true;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_onBloc);
    if (widget.shell.currentIndex < _visibleTabs) {
      _origin = widget.shell.currentIndex;
      _rootTab = widget.shell.currentIndex;
    }
    QuickActions.pending.addListener(_onQuickAction);
    QuickActions.start();
    // One may already be waiting (she tapped a widget button, then signed in or the app started cold).
    WidgetsBinding.instance.addPostFrameCallback((_) => _onQuickAction());
  }

  // A button on the home-screen widget: land on Today, then open the log pages on what the button said (Pain:
  // the number; Bleeding: how heavy; Note: the box to write in). Back from there is the first page, "what to
  // log", so nothing else is out of reach.
  void _onQuickAction() {
    final action = QuickActions.pending.value;
    if (action == null || !mounted) return;
    QuickActions.pending.value = null;
    widget.shell.goBranch(0, initialLocation: true);
    context.read<CaptureBloc>().openCapture(
      CaptureOptions(
        mode: CaptureMode.type,
        start: switch (action) {
          QuickAction.pain => LogStart.pain,
          QuickAction.bleeding => LogStart.bleeding,
          QuickAction.note => LogStart.note,
        },
      ),
    );
  }

  @override
  void didUpdateWidget(_MainShellView old) {
    super.didUpdateWidget(old);
    if (old.shell.currentIndex != widget.shell.currentIndex &&
        !MediaQuery.disableAnimationsOf(context)) {
      _enter.forward(from: 0);
    }
    _noteArrival(old.shell.currentIndex);
    if (widget.shell.currentIndex < _visibleTabs) {
      _origin = widget.shell.currentIndex;
    }
  }

  // Offline: the screen shows the copy kept on this phone. Say so once.
  void _onBloc() {
    if (_bloc.staleNoticeSeq == _seenStaleNotice) return;
    _seenStaleNotice = _bloc.staleNoticeSeq;
    showToast('shell.offline'.tr(), notice: true);
  }

  /// Land on the tab's ROOT, always (RN UX #6): a detail pushed into a tab from elsewhere (Today → an Evidence
  /// entry) could otherwise be what a later tap reopens, stale ("This note isn't here any more"). So every tab
  /// press resets that tab's stack to its root, whether or not it is the current tab.
  void _onTap(int i) {
    if (i != widget.shell.currentIndex) KitHaptics.selection();
    widget.shell.goBranch(i, initialLocation: true);
  }

  // The + in the bar: the log pages, for today. There is one way to add to a day, and this is it. Another day is
  // logged from that day itself (the calendar in Records, "Log this day"), or by tapping the day on the log's
  // first page.
  void _openAdd() {
    final capture = context.read<CaptureBloc>();
    if (capture.justClosed) return;
    capture.openCapture(const CaptureOptions(mode: CaptureMode.type));
  }

  // "Something else" on the log page: a medicine, an appointment or a result has a form of its own, which
  // opens on the day the log page was for. The log pages have stepped aside as she left them, with nothing
  // saved. Left without saving, they come back: closing Juno's "Add medication" goes back to where it was
  // opened, and a test agent landed on Today with no way to choose something else (19 Dec 2026). Saved, they
  // come back too when they hold something of hers ([hers]: a tick, a number, words), so she can finish the
  // log; with nothing of hers on them she is on the tab she started from.
  void _openRecordForm(RecordKind kind, String day, bool hers) {
    const titles = ['Today', 'Records', 'Charts', 'For my doctor'];
    final current = widget.shell.currentIndex;
    final capture = context.read<CaptureBloc>();
    GoRouter.of(context)
        .pushNamed<Object?>(
          RouteNames.recordDetail,
          pathParameters: {'kind': kindInfo[kind]!.slug, 'id': 'new'},
          queryParameters: {
            'from': current < _visibleTabs ? titles[current] : 'Profile',
            'date': day,
          },
        )
        .then((saved) {
          // Something else opened the log meanwhile (a widget button): those pages stay.
          if (!capture.suspended) return;
          if (saved == true && !hers) {
            capture.closeCapture();
          } else {
            capture.resumeCapture();
          }
        });
  }

  /// The four tabs' own pages show the tab bar. EVERY page opened on top of one covers it, as the log pages
  /// do: a saved entry, a record's form, a period's days, the period tracker, the questions and the reading
  /// pages of the report. In Juno a page opened from a tab fills the screen (its "Add medication" pages,
  /// with one button pinned at the bottom), and the bar is only ever under the four tabs. Until 19 Dec 2026
  /// three kinds of page covered it and the rest did not: a tester met the tracker with the bar still
  /// showing, and "Records" lit under it when it had been opened from Profile. The page on top is read the
  /// way AppRouter reads it.
  bool _coversBar() {
    final name = _topName();
    return name != null && !_tabPages.contains(name);
  }

  /// The name of the page on top (null before the router has one).
  String? _topName() {
    final shown = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration;
    if (shown == null || shown.isEmpty) return null;
    return shown.last.route.name;
  }

  /// Tells Records and Profile when she comes to them from another tab, so they start afresh
  /// (tab_arrivals.dart). An arrival is a move from one tab's own page to another's. Coming back is not one:
  /// from a page opened on top (many of those live under another tab's route, so the shell's index changes
  /// under them: a form opened from the log is under Profile, the period tracker under Records), or to a tab
  /// from Profile, which was opened over it.
  void _noteArrival(int was) {
    final now = widget.shell.currentIndex;
    final top = _topName();
    final onRoot =
        top != null && (_tabPages.contains(top) || top == RouteNames.profile);
    if (was != now &&
        onRoot &&
        _topWasRoot &&
        (now >= _visibleTabs || now != _rootTab)) {
      // After this frame: the page she has come to is being built in it.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => tabArrivals.arrive(now),
      );
    }
    if (onRoot && now < _visibleTabs) _rootTab = now;
    _topWasRoot = onRoot;
  }

  /// The pages the bar belongs to.
  static const _tabPages = {
    RouteNames.today,
    RouteNames.timeline,
    RouteNames.charts,
    RouteNames.doctor,
  };

  @override
  void dispose() {
    _enter.dispose();
    QuickActions.pending.removeListener(_onQuickAction);
    _bloc.removeListener(_onBloc);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.shell.currentIndex;
    // While the tour is showing, nothing underneath can be pressed (a tap inside its spotlight would otherwise
    // reach the control it points at). The tour's own card sits in the root overlay, outside this.
    final touring = context.select((TourBloc b) => b.touring);
    // Android's Back on a tab's first screen: go to Home (from Profile, to the tab she came from) rather than
    // close the app. Only Back on Home leaves. Screens pushed inside a tab pop first, as before. (On a phone,
    // 10 Dec 2026: Back on Report closed the app.)
    return PopScope(
      canPop: current == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onTap(current >= _visibleTabs ? _origin : 0);
      },
      child: _shellBody(context, current, touring),
    );
  }

  Widget _shellBody(BuildContext context, int current, bool touring) {
    // Profile and its pages are not a tab: they cover the bar too, as a full page with a round back button.
    // With the bar showing, the tab she had come from stayed lit under a page that is not that tab (a test
    // agent, 19 Dec 2026).
    final fullPage = _coversBar() || current >= _visibleTabs;
    return ColoredBox(
      color: ZColors.canvas,
      child: Stack(
        children: [
          IgnorePointer(
            ignoring: touring,
            child: Column(
              children: [
                // The tab bar owns the bottom safe area; the screens above it only keep the top one. A page
                // that covers the bar keeps the bottom one too, for its own pinned button.
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: !fullPage,
                    child: FadeTransition(
                      opacity: _enterCurve,
                      child: AnimatedBuilder(
                        animation: _enterCurve,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, 8 * (1 - _enterCurve.value)),
                          child: child,
                        ),
                        child: widget.shell,
                      ),
                    ),
                  ),
                ),
                // Under a page that covers it, the bar slides away below the screen and cannot be pressed.
                ClipRect(
                  child: AnimatedAlign(
                    alignment: Alignment.topCenter,
                    heightFactor: fullPage ? 0 : 1,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : ZMotion.base,
                    curve: Curves.easeOutCubic,
                    child: IgnorePointer(
                      ignoring: fullPage,
                      child: ExcludeSemantics(
                        excluding: fullPage,
                        child: MainTabBar(
                          currentIndex: current < _visibleTabs
                              ? current
                              : _origin,
                          onTap: _onTap,
                          // The save moment's bump (RN useSaveMoment(st => st.bump)): pulses the Doctor tab when a chip lands.
                          doctorBump: locator<SaveMomentBloc>().doctorBump,
                          onAdd: _openAdd,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // ───────────────────────────────── OVERLAY SLOT ─────────────────────────────────
          // Overlays that sit above every tab, in this order (RN app/(tabs)/_layout.tsx):
          //   LogSheet()       — components/log/log_sheet.dart: the one log page, opened by CaptureBloc
          //   SaveFlight()     — the save moment (a chip flies to the Doctor tab)
          //   MilestoneHost()  — milestones of the record
          //   TourOverlay()    — the guided tour through every tab (flow_showcase; targets from kit/tour_target.dart)
          // ────────────────────────────────────────────────────────────────────────────────
          LogSheet(onMore: _openRecordForm),
          const SaveFlight(),
          const MilestoneHost(),
          const TourOverlay(),
        ],
      ),
    );
  }
}
