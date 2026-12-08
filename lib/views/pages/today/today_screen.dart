// Today — rebuilt 11 Nov 2026 around ONE obvious action ("Wren guides you" brief). Port of
// rn_legacy/app/(tabs)/today/index.tsx (its _layout.tsx was only a header-less stack on the canvas).
//   Wren greets her by name and says, in plain words, where today stands.
//   RECORD  the check-in card: one number is a full entry; after it, a clear "Done for today".
//   PROVE   "N days on your record": a total that only goes up, with one knitted stitch per recorded day.
//   REACH   the way into her report, and her next appointment.
// The three pillars are still here (design/BRAND.md §1) but no longer as a numbered form.
// Returns after a gap say what she has ("Your record holds 23 days."), never what she missed. No streaks.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/milestones_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/timeline_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/bleeding/log_bleeding_sheet.dart';
import '../../components/reminders/reminder_words.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../components/capture/record_strip.dart';
import '../../components/capture/report_card.dart';
import '../../components/capture/today_cards.dart';
import '../../components/capture/today_charts.dart';
import '../../components/kit/kit.dart';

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

  @override
  void dispose() {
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
    final today = todayKey();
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
      subtitle: short ? null : longDate(today),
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
        const _DiaryRow(),
        const _NextReminder(),
        // Her record as pictures, first thing on the main screen (hidden until there is something to draw, so a
        // new record still opens on the check-in). Adding is one tap away on every tab: the + in the bar.
        if (loadedFor != null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.md),
            child: Rise(
              index: 1,
              child: TodayCharts(onSeeAll: () => context.go(Routes.charts)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.md),
          child: Rise(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CheckInCard(first: firstRun),
                if (chatEnabled)
                  Button(
                    label: 'today.talk_instead'.tr(),
                    variant: ButtonVariant.text,
                    small: true,
                    semanticsHint: 'today.talk_hint'.tr(),
                    onPressed: () => context.push(Routes.chat),
                  ),
              ],
            ),
          ),
        ),
        if (loading && loadedFor == null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: SkeletonCards(count: 2, label: 'today.loading_notes'.tr()),
          )
        else if (loadedFor != null) ...[
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.md),
            child: Rise(index: 2, child: _Strip()),
          ),
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.md),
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
  Widget build(BuildContext context) =>
      RecordStrip(days: context.select((TodayBloc b) => b.days));
}

class _Report extends StatelessWidget {
  const _Report();

  @override
  Widget build(BuildContext context) => ReportCard(
    next: context.select((TodayBloc b) => b.nextAppt),
    count: context.select((TodayBloc b) => b.notes),
  );
}

/// Her next medicine or appointment reminder, when she has set one (Profile → Tools). One quiet row: tap to
/// see them all. Nothing here when there is none: Today stays about today.
class _NextReminder extends StatelessWidget {
  const _NextReminder();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<RemindersBloc>();
    final r = bloc.next;
    if (r == null) return const SizedBox.shrink();
    final when = reminderNextLabel(r, bloc.now);
    final title = reminderTitle(r);
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: PressScale(
        onPressed: () => context.push(Routes.reminders),
        haptic: PressHaptic.selection,
        semanticsLabel: '${'reminders.today_card'.tr()}. $when. $title',
        child: ZCard(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpace.md,
            vertical: ZSpace.sm,
          ),
          child: Row(
            children: [
              ZIcon('bell', size: 20, color: ZColors.accent),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: Txt(
                  '$when · $title',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ZIcon('chevron-right', size: 18, color: ZColors.ink3),
            ],
          ),
        ),
      ),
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
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: PressScale(
        onPressed: () {
          locator<TimelineSession>().mode = TimelineMode.day;
          context.go(Routes.timeline);
        },
        haptic: PressHaptic.selection,
        semanticsLabel: label,
        child: ZCard(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpace.md,
            vertical: ZSpace.sm,
          ),
          child: Row(
            children: [
              ZIcon('book-open', size: 20, color: ZColors.accent),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: Txt(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              ZIcon('chevron-right', size: 18, color: ZColors.ink3),
            ],
          ),
        ),
      ),
    );
  }
}
