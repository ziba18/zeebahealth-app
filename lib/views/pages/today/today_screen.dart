// Today — rebuilt 11 Nov 2026 around ONE obvious action ("Wren guides you" brief). Port of
// rn_legacy/app/(tabs)/today/index.tsx (its _layout.tsx was only a header-less stack on the canvas).
//   Wren greets her by name and says, in plain words, where today stands.
//   RECORD  the check-in card: one number is a full entry; after it, a clear "Done for today".
//   Your record      three numbers of her own entries (12 Dec 2026: the "Prove" card was rejected by the owner).
//   For your doctor  her report and her next appointment, one row each (was the "Reach" card).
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

import '../../../blocs/about_bloc.dart';
import '../../../blocs/capture_bloc.dart';
import '../../../blocs/pregnancy_bloc.dart';
import '../../../blocs/milestones_bloc.dart';
import '../../../blocs/period_tool_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../../blocs/timeline_bloc.dart';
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
import '../../components/kit/kit.dart';
import '../profile/pregnancy_screen.dart' show gestationWords;
import '../../components/period/period_tracker.dart' show cycleEstimateNextText;
import '../../components/reminders/reminder_words.dart';
import '../../components/timeline/timeline_nav.dart' show openPeriodTracker;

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
        const _Shortcuts(),
        if (loading && loadedFor == null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: SkeletonCards(count: 2, label: 'today.loading_notes'.tr()),
          )
        else if (loadedFor != null) ...[
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.lg),
            child: Rise(index: 2, child: _Strip()),
          ),
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.lg),
            child: Rise(index: 3, child: _Report()),
          ),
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

class _Strip extends StatelessWidget {
  const _Strip();

  @override
  Widget build(BuildContext context) => RecordSummary(
    days: context.select((TodayBloc b) => b.days),
    notes: context.select((TodayBloc b) => b.notes),
  );
}

class _Report extends StatelessWidget {
  const _Report();

  @override
  Widget build(BuildContext context) => DoctorRows(
    next: context.select((TodayBloc b) => b.nextAppt),
    count: context.select((TodayBloc b) => b.notes),
  );
}

/// One line of small shortcuts under the check-in (it wraps when the words need it): today's records, her next
/// reminder, her next period as an estimate. Each shows only when it has something to say.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: ZSpace.lg),
    // No Wrap spacing: a pill that is not shown must leave no gap, so each pill carries its own.
    child: Wrap(
      children: [
        _DiaryRow(),
        _NextReminder(),
        _NextPeriodEstimate(),
        _PregnancyWeek(),
      ],
    ),
  );
}

/// A pill as wide as its words: a shortcut, not a section. 44 high so it is easy to tap.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.color,
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });
  final String icon;
  final Color color;
  final String label;
  final VoidCallback onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: ZSpace.xs, bottom: ZSpace.xs),
    child: PressScale(
      onPressed: onPressed,
      haptic: PressHaptic.selection,
      semanticsLabel: semanticsLabel ?? label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.only(left: ZSpace.sm, right: ZSpace.xs),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: ZColors.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZIcon(icon, size: 18, color: color),
            const SizedBox(width: ZSpace.xs),
            Flexible(
              child: Txt(
                label,
                variant: TxtVariant.secondary,
                color: ZColors.ink,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: ZSpace.xxs),
            ZIcon('chevron-right', size: 16, color: ZColors.ink3),
          ],
        ),
      ),
    ),
  );
}

/// Her next medicine or appointment reminder, when she has set one (Profile → Tools). Tap to see them all.
/// Nothing here when there is none: Today stays about today.
class _NextReminder extends StatelessWidget {
  const _NextReminder();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<RemindersBloc>();
    final r = bloc.next;
    if (r == null) return const SizedBox.shrink();
    final when = reminderNextLabel(r, bloc.now);
    final title = reminderTitle(r);
    return _Pill(
      icon: 'bell',
      color: ZColors.teal,
      label: '$when · $title',
      semanticsLabel: '${'reminders.today_card'.tr()}. $when. $title',
      onPressed: () => context.pushNamed(RouteNames.reminders),
    );
  }
}

/// Flow D: what today's Diary page holds so far, one tap from the page itself. A count of her own entries.
class _DiaryRow extends StatelessWidget {
  const _DiaryRow();

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    if (context.select((RecordsBloc b) => b.loadedFor) == null) {
      return const SizedBox.shrink();
    }
    final today = todayKey();
    final n =
        records.symptom.where((r) => r.data.date == today).length +
        records.periodDay.where((r) => r.data.date == today).length;
    final count = n == 0
        ? 'today.diary_row_none'.tr()
        : n == 1
        ? 'today.diary_row_one'.tr()
        : 'today.diary_row_many'.tr(namedArgs: {'n': '$n'});
    final label = '${'today.diary_row'.tr()} · $count';
    return _Pill(
      icon: 'book-open',
      color: ZColors.gold,
      label: label,
      onPressed: () {
        locator<TimelineSession>().mode = TimelineMode.day;
        context.pushNamed(RouteNames.timeline);
      },
    );
  }
}

/// Her next period, as an estimate, when the period tracker is on and she has logged enough cycles for one
/// (9 Dec 2026, owner-approved). One small pill that opens the tracker, where the basis and the caveat are.
/// Nothing here otherwise: no setup prompt on Today, and never for someone who does not have periods.
class _NextPeriodEstimate extends StatelessWidget {
  const _NextPeriodEstimate();

  @override
  Widget build(BuildContext context) {
    if (!context.select((PeriodToolBloc b) => b.isOn)) {
      return const SizedBox.shrink();
    }
    final records = context.select((RecordsBloc b) => b.records);
    final e = estimateCycle(loggedPeriods(records.periodDay, records.symptom))
        .estimate;
    if (e == null) return const SizedBox.shrink();
    final label = 'today.next_period'.tr(
      namedArgs: {'when': cycleEstimateNextText(e, todayKey())},
    );
    return _Pill(
      icon: 'droplet',
      color: ZColors.clay,
      label: label,
      onPressed: () => openPeriodTracker(context, from: 'Today'),
    );
  }
}

/// Which week of pregnancy she is in, while the pregnancy tool is on (Profile → Tools). One small pill that opens
/// the tool. When she said in onboarding that she is pregnant and has not set it up, the pill offers to.
class _PregnancyWeek extends StatelessWidget {
  const _PregnancyWeek();

  @override
  Widget build(BuildContext context) {
    final g = context.select((PregnancyBloc b) => b.gestation);
    final on = context.select((PregnancyBloc b) => b.isOn);
    final saidPregnant = context.select(
      (AboutBloc b) => b.lifeStage == 'Pregnancy',
    );
    if (g == null && (on || !saidPregnant)) return const SizedBox.shrink();
    return _Pill(
      icon: 'heart',
      color: ZColors.clay,
      label: g != null
          ? 'pregnancy.today_pill'.tr(namedArgs: {'when': gestationWords(g)})
          : 'pregnancy.today_set_up'.tr(),
      onPressed: () => context.pushNamed(RouteNames.pregnancy),
    );
  }
}
