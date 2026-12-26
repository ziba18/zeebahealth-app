// Today — rebuilt 11 Nov 2026 around ONE obvious action ("Wren guides you" brief). Port of
// rn_legacy/app/(tabs)/today/index.tsx (its _layout.tsx was only a header-less stack on the canvas).
//   Wren greets her by name and says, in plain words, where today stands.
//   Today's log      (18 Dec 2026, owner: "I hate the … today log") what is on her record for today, one card
//                    row for each thing, and "+ Add", which opens the log pages (components/log/): a copy of
//                    Juno's "Today" lists. The slider with its own Save and the row of eight round buttons
//                    are gone: there is one way to add to a day.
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
import '../../../blocs/doctor_bloc.dart';
import '../../../blocs/milestones_bloc.dart';
import '../../../blocs/path_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/capture/today_summary.dart';
import '../../components/dashboards/dash_tiles.dart';
import '../../components/kit/kit.dart';
import '../../components/log/today_log_card.dart';
import '../../components/path/path_today.dart';
import '../../components/reminders/reminder_words.dart';
import '../../components/timeline/day_sheet.dart';
import '../../components/timeline/timeline_nav.dart' show afterSheet;
import '../../components/today/medicines_today.dart';
import '../../components/today/visit_today.dart';
import '../../components/today/week_strip.dart';
import '../timeline/timeline_screen.dart' show openTimelineItem;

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
    final hour = DateTime.now()
        .hour; // time of day only — dates always come from todayKey()

    final loadError = context.select((TodayBloc b) => b.loadError);
    final loadedFor = context.select((TodayBloc b) => b.loadedFor);
    final loading = context.select((TodayBloc b) => b.recordsLoading);
    final canRetry = context.select((TodayBloc b) => b.userId != null);
    final focused = TickerMode.valuesOf(context).enabled;
    final wanted = context.select((TourBloc b) => b.wanted);
    final captureOpen = context.select((CaptureBloc b) => b.open);
    final celebrating = context.select((MilestonesBloc b) => b.celebrating);
    _syncTour(
      focused && wanted && loadedFor != null && !captureOpen && !celebrating,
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
        // The last seven days, a way back to each (Flo, Juno, Medisafe; 26 Dec 2026).
        if (loadedFor != null) const _Week(),
        // Her path first (owner, 22 Dec 2026): when her period might come and what to look out for.
        const Rise(index: 1, child: PathNow()),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.md),
          child: Rise(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Today's log draws its own heading, with "+ Add" at its end (Juno's "Today  + Add").
                // One way to log, here and in the real app. (The preview-only "Talk it through instead" button
                // under this card was a second one that launch builds never had: chat is off.)
                const TodayLogCard(),
              ],
            ),
          ),
        ),
        // What she is taking, to tick once taken (Juno, Medisafe; 26 Dec 2026).
        const Rise(index: 3, child: MedicinesToday()),
        // A visit within the week, and the one she has just had (Juno, Guava; 26 Dec 2026).
        const Rise(index: 3, child: VisitToday()),
        const Rise(index: 3, child: PathToday()),
        if (loading && loadedFor == null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.lg),
            child: SkeletonCards.circles(label: 'today.loading_notes'.tr()),
          )
        else if (loadedFor != null) ...[
          const Padding(
            padding: EdgeInsets.only(top: ZSpace.lg),
            child: Rise(index: 4, child: _Glance()),
          ),
          // The "Home" dashboard's line tile (owner, 14 Dec 2026): her highest pain number each day, the last 7
          // days against the 7 before. Only when the last 7 days hold a pain number; otherwise nothing is drawn.
          const Rise(index: 5, child: _WeekPain()),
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
    // Someone who only gives the daily answers is not new here, and has logged today (23 Dec 2026).
    final answers = context.select((PathBloc b) => b.checks.isNotEmpty);
    final answered = context.select(
      (PathBloc b) => b.day(todayKey()).isNotEmpty,
    );
    final firstRun = context.select((TodayBloc b) => b.firstRun) && !answers;
    final loggedToday =
        context.select((TodayBloc b) => b.loggedToday) || answered;
    final hardToday = context.select((TodayBloc b) => b.hardToday);
    final away = context.select((TodayBloc b) => b.away);
    final days = context.select((TodayBloc b) => b.days.length);

    final mood = loggedToday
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
        : days == 0
        ? ''
        : away >= 7
        ? 'today.state_back'.tr(namedArgs: {'holds': _holds(days)})
        : 'today.state_add'.tr(namedArgs: {'holds': _holds(days)});

    // While a celebration's Wren is on screen this one steps aside (one Wren per screen). The tour has no Wren
    // of its own, so this one stays.
    final celebrationUp = context.select((MilestonesBloc b) => b.showing);
    return Opacity(
      opacity: celebrationUp ? 0 : 1,
      // Wren in the middle, her name under her (Lovable's C3, kit/marble.dart). The speech bubble is gone.
      child: Column(
        children: [
          // She arrives from the opening screen, or from "You're all set".
          wrenHero(
            size: short ? 80 : 96,
            wren: Wren(mood: mood, size: short ? 80 : 96, decorative: true),
          ),
          const SizedBox(height: ZSpace.xs),
          Txt(
            hello(name, hour),
            variant: TxtVariant.title,
            header: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 25),
          ),
          if (state.isNotEmpty) ...[
            const SizedBox(height: ZSpace.xxs),
            Txt(
              state,
              variant: TxtVariant.secondary,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// The last seven days. A day with entries opens them; any other day opens the log pages for that day.
class _Week extends StatefulWidget {
  const _Week();

  @override
  State<_Week> createState() => _WeekState();
}

class _WeekState extends State<_Week> {
  String? _open;

  void _then(VoidCallback fn) {
    setState(() => _open = null);
    // One sheet at a time: this one is out of the way first.
    Future<void>.delayed(afterSheet, () {
      if (mounted) fn();
    });
  }

  void _log(String day, [LogStart? start]) =>
      context.read<CaptureBloc>().openCapture(
        CaptureOptions(date: day, mode: CaptureMode.type, start: start),
      );

  /// The sheet has something to show for this day. (Today's own medicines are on the page already.)
  bool _hasSheet(StripDay d, List<FeedItem> feed, PathBloc path) =>
      !d.empty ||
      itemsOnDay(feed, d.date).isNotEmpty ||
      (d.date != todayKey() && path.medicinesOn(d.date).isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final records = context.select((RecordsBloc b) => b.records);
    final path = context.watch<PathBloc>();
    // Nothing on her record yet: seven empty days would say nothing.
    if (records.symptom.isEmpty &&
        records.periodDay.isEmpty &&
        path.checks.isEmpty) {
      return const SizedBox.shrink();
    }
    final open = _open;
    final feed = buildFeed(records);
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: Column(
        children: [
          WeekStrip(
            days: buildWeekStrip(
              symptoms: records.symptom,
              periodDays: records.periodDay,
              answered: (d) => path.day(d).isNotEmpty,
              today: todayKey(),
            ),
            onDay: (d) => _hasSheet(d, feed, path)
                ? setState(() => _open = d.date)
                : _log(d.date),
          ),
          if (ModalRoute.isCurrentOf(context) ?? true)
            DaySheet(
              day: open,
              items: open == null ? const [] : itemsOnDay(feed, open),
              onClose: () => setState(() => _open = null),
              onOpenItem: (item) =>
                  _then(() => openTimelineItem(context, item, from: 'Today')),
              onLog: (d) => _then(() => _log(d)),
              onAnswers: (d) => _then(() => _log(d, LogStart.path)),
            ),
        ],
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
    final days = context.select((TodayBloc b) => b.days);
    final next = context.select((TodayBloc b) => b.nextAppt);
    // "My report" shows the number the Report page itself shows, for the time span chosen there. Until 18 Dec
    // 2026 this row counted every note she ever wrote, so Today said "57 notes" and the report it opens "32".
    final doctor = locator<DoctorBloc>();
    return ListenableBuilder(
      listenable: doctor,
      builder: (context, _) => TodayGlance(
        days: days,
        notes: doctor.doc.entries,
        next: next,
        reminderTitle: r == null ? null : reminderTitle(r),
        reminderWhen: r == null ? null : reminderNextLabel(r, reminders.now),
      ),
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
