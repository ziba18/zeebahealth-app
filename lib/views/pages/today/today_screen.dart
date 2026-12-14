// Today — rebuilt 11 Nov 2026 around ONE obvious action ("Wren guides you" brief). Port of
// rn_legacy/app/(tabs)/today/index.tsx (its _layout.tsx was only a header-less stack on the canvas).
//   Wren greets her by name and says, in plain words, where today stands.
//   RECORD  the check-in card: one number is a full entry; after it, a clear "Done for today".
//   At a glance      ONE card (14 Dec 2026, owner: "summarise the Today page"): her record, her report, her next
//                    appointment and her next reminder, a line each. It replaced the shortcut pills, the
//                    three-number "Your record" card and the two "For your doctor" rows.
// The three pillars are still here (design/BRAND.md §1) but no longer as a numbered form.
// Returns after a gap say what she has ("Your record holds 23 days."), never what she missed. No streaks.
// Kept minimal (9 Dec 2026, "it's so crowded"): greeting, the check-in, one line of small shortcuts, the record
// strip, the report. Her charts are on the Charts tab only; nothing else gets a full-width row here.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/milestones_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../../utils/platform/quick_actions.dart';
import '../../components/bleeding/log_bleeding_sheet.dart';
import '../../components/capture/today_cards.dart';
import '../../components/capture/today_summary.dart';
import '../../components/dashboards/dash_tiles.dart';
import '../../components/kit/kit.dart';
import '../../components/reminders/reminder_words.dart';

/// "Wednesday 24 September": the date under the title, so "today" is never in doubt.
String longDate(String key) {
  final p = parseKey(key);
  final weekday =
      DateTime(p.y, p.m0 + 1, p.d, 12).weekday %
      7; // 0 = Sunday, as JS getDay()
  return 'today.long_date'.tr(
    namedArgs: {
      'weekday': 'today.weekday_$weekday'.tr(),
      'day': '${p.d}',
      'month': monthNames[p.m0],
    },
  );
}

String hello(String? name, int hour) {
  // 00:00-04:59 is neither morning nor evening for someone awake with symptoms.
  final part =
      (hour < 5
              ? 'today.part_hello'
              : hour < 12
              ? 'today.part_morning'
              : hour < 18
              ? 'today.part_afternoon'
              : 'today.part_evening')
          .tr();
  final first = isHumanName(name) ? name!.trim().split(RegExp(r'\s+'))[0] : '';
  return first.isNotEmpty
      ? 'today.hello_named'.tr(namedArgs: {'part': part, 'name': first})
      : 'today.hello_plain'.tr(namedArgs: {'part': part});
}

String _holds(int n) => (n == 1 ? 'today.holds_one' : 'today.holds_other').tr(
  namedArgs: {'n': '$n'},
);

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => WebPageTitle(
    title: 'today.title'.tr(),
    child: ChangeNotifierProvider(
      create: (_) => locator<TodayBloc>(),
      child: const _TodayView(),
    ),
  );
}

class _TodayView extends StatefulWidget {
  const _TodayView();

  @override
  State<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<_TodayView> {
  final _scroll = ScrollController();
  Timer? _tourTimer;
  late final TodayBloc _today = context.read<TodayBloc>();

  @override
  void initState() {
    super.initState();
    QuickActions.painRequested.addListener(_onPainRequested);
    _today.addListener(_onPainRequested);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPainRequested());
  }

  // The widget's "Pain" button: the slider, at the top, even when today already has an entry. Waits for her
  // records, because until they load there is no telling whether today has one.
  void _onPainRequested() {
    if (!QuickActions.painRequested.value || !mounted) return;
    if (_today.loadedFor == null) return;
    QuickActions.painRequested.value = false;
    if (_today.loggedToday && !_today.adding) _today.startAdding();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    QuickActions.painRequested.removeListener(_onPainRequested);
    _today.removeListener(_onPainRequested);
    _tourTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  // The guided tour: the first time she reaches Today (or when she asks for it again in Settings). It waits until
  // Today is on screen and nothing else is open, so it never starts on top of a sheet or a celebration.
  // "On screen" = this tab is the visible one (go_router keeps other tabs offstage with tickers off).
  void _syncTour(bool ready) {
    if (!ready) {
      _tourTimer?.cancel();
      _tourTimer = null;
      return;
    }
    _tourTimer ??= Timer(const Duration(milliseconds: 900), () {
      _tourTimer = null;
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      context.read<TourBloc>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TodayBloc>();
    // iPhone SE-class heights: drop the date line and shrink Wren a little, so the Save button is on the first
    // screen. Measured without the status bar and home indicator.
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final short = size.height - pad.top - pad.bottom < 700;
    final hour = DateTime.now()
        .hour; // time of day only — dates always come from todayKey()

    final loadError = context.select((TodayBloc b) => b.loadError);
    final loadedFor = context.select((TodayBloc b) => b.loadedFor);
    final loading = context.select((TodayBloc b) => b.recordsLoading);
    final canRetry = context.select((TodayBloc b) => b.userId != null);
    final firstRun = context.select((TodayBloc b) => b.firstRun);
    final bleeding = context.select((TodayBloc b) => b.bleeding);
    final focused = TickerMode.valuesOf(context).enabled;
    final wanted = context.select((TourBloc b) => b.wanted);
    final captureOpen = context.select((CaptureBloc b) => b.open);
    final celebrating = context.select((MilestonesBloc b) => b.celebrating);
    _syncTour(
      focused &&
          wanted &&
          loadedFor != null &&
          !captureOpen &&
          !bleeding &&
          !celebrating,
    );

    return ScreenLarge(
      title: 'today.title'.tr(),
      subtitle: null,
      // Today staggers its own sections (Rise below): no second fade on top of them.
      rise: false,
      left: const HeaderAvatar(tour: true),
      scrollController: _scroll,
      children: [
        if (loadError.isNotEmpty && loadedFor == null) ...[
          InlineError(
            message: loadError,
            onRetry: canRetry ? bloc.retry : null,
          ),
          const SizedBox(height: ZSpace.md),
        ],
        _Greeting(short: short, hour: hour),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.md),
          child: Rise(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The same plain heading as the sections below (12 Dec 2026: the card's own "RECORD" label
                // and icon are gone, with the Prove and Reach ones).
                TodayHeading(
                  'today.checkin_heading'.tr(),
                  trailing: formatDay(todayKey()),
                ),
                CheckInCard(first: firstRun),
                if (chatEnabled)
                  Button(
                    label: 'today.talk_instead'.tr(),
                    variant: ButtonVariant.text,
                    small: true,
                    semanticsHint: 'today.talk_hint'.tr(),
                    onPressed: () => context.pushNamed(RouteNames.chat),
                  ),
              ],
            ),
          ),
        ),
        if (loading && loadedFor == null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.lg),
            child: SkeletonCards.circles(label: 'today.loading_notes'.tr()),
          )
        else if (loadedFor != null) ...[
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.lg),
            child: Rise(index: 2, child: _Glance()),
          ),
          // The "Home" dashboard's line tile (owner, 14 Dec 2026): her highest pain number each day, the last 7
          // days against the 7 before. Only when the last 7 days hold a pain number; otherwise nothing is drawn.
          const Rise(index: 3, child: _WeekPain()),
        ],
        Padding(
          padding: const EdgeInsets.only(
            top: ZSpace.xl,
            left: ZSpace.md,
            right: ZSpace.md,
          ),
          child: Txt(
            'today.footer'.tr(),
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
        ),
        LogBleedingSheet(visible: bleeding, onClose: bloc.closeBleeding),
      ],
    );
  }
}

/// Wren and the line under it. Wren reacts to the act of recording and the time of day, never to the number: a
/// hard day gets warmth.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.short, required this.hour});
  final bool short;
  final int hour;

  @override
  Widget build(BuildContext context) {
    final name = context.select((TodayBloc b) => b.name);
    final loaded = context.select((TodayBloc b) => b.loadedFor != null);
    final firstRun = context.select((TodayBloc b) => b.firstRun);
    final loggedToday = context.select((TodayBloc b) => b.loggedToday);
    final hardToday = context.select((TodayBloc b) => b.hardToday);
    final away = context.select((TodayBloc b) => b.away);
    final days = context.select((TodayBloc b) => b.days.length);
    final choosing = context.select((TodayBloc b) => b.value != null);

    final mood = choosing
        ? WrenMood.listening
        : loggedToday
        ? (hardToday ? WrenMood.comfort : WrenMood.happy)
        : hour >= 22 || hour < 5
        ? WrenMood.sleepy
        : firstRun || hour < 12
        ? WrenMood.wave
        : WrenMood.idle;
    // Today's state in plain words. After a gap it says what she has, never what she missed.
    final state = !loaded
        ? ''
        : firstRun
        ? 'today.state_first'.tr()
        : loggedToday
        ? (hardToday ? 'today.state_logged_hard' : 'today.state_logged').tr()
        : away >= 7
        ? 'today.state_back'.tr(namedArgs: {'holds': _holds(days)})
        : 'today.state_add'.tr(namedArgs: {'holds': _holds(days)});

    // While a celebration's Wren is on screen this one steps aside (one Wren per screen). The tour has no Wren
    // of its own, so this one stays.
    final celebrationUp = context.select((MilestonesBloc b) => b.showing);
    return Opacity(
      opacity: celebrationUp ? 0 : 1,
      child: WrenSays(
        text: hello(name, hour),
        mood: mood,
        size: short ? 80 : 92,
        side: WrenSaysSide.left,
        // She arrives from the opening screen, or from "You're all set".
        hero: true,
        textVariant: TxtVariant.title,
        header: true,
        child: state.isNotEmpty
            ? Txt(state, variant: TxtVariant.secondary)
            : null,
      ),
    );
  }
}

/// The one card under the check-in: her record, her report, her next appointment and her next reminder.
class _Glance extends StatelessWidget {
  const _Glance();

  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<RemindersBloc>();
    final r = reminders.next;
    return TodayGlance(
      days: context.select((TodayBloc b) => b.days),
      notes: context.select((TodayBloc b) => b.notes),
      next: context.select((TodayBloc b) => b.nextAppt),
      reminderTitle: r == null ? null : reminderTitle(r),
      reminderWhen: r == null ? null : reminderNextLabel(r, reminders.now),
    );
  }
}

/// "Pain over time": the last 7 days against the 7 before, counted from her own records. Opens her charts.
class _WeekPain extends StatelessWidget {
  const _WeekPain();

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    final week = buildDashboards(
      records.symptom.map((r) => r.data),
      records.periodDay.map((r) => r.data),
      todayKey(),
    ).week;
    if (!week.hasNow) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: WeekLinesTile(
        week: week,
        onTap: () => context.pushNamed(RouteNames.charts),
      ),
    );
  }
}
