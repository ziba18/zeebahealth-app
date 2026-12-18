// The period tracker: one optional tool, not a tab. It reads and writes the same bleeding days as "Add bleeding"
// on Today and the Evidence calendar, so there is one record, not two.
//   top       her day on a ring she can scrub, with everything she recorded on it (cycle_wheel_tracker.dart), with "Add bleeding" for the day she stops on, her last period in
//             words, and one tap for today (before her first period: the words and the tap only)
//   calendar  tap days to mark or unmark them, then Save (the "edit period dates" pattern from Flo and Clue)
//   record    three facts from her own periods, then each cycle as a strip of days with her pain numbers on it
//             (cycle_strips.dart, 15 Dec 2026)
//   guide     how to use the page, once by itself and again from the "?" beside the title (period_guide.dart)
// Logged facts only: no estimate of the next period or of ovulation, no fertile window, no "regular / irregular"
// (owner, 12 Dec 2026: predictions rejected).
// Off for women who don't have periods; bleeding can still be recorded from Today either way.
// Port of rn_legacy/components/zeeba/period/PeriodTracker.tsx; state in PeriodTrackerBloc.
import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/period_tracker_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import '../timeline/grouped_rows.dart';
import '../timeline/month_calendar.dart';
import '../timeline/timeline_nav.dart';
import 'cycle_ring.dart';
import 'cycle_strips.dart';
import 'cycle_wheel_tracker.dart';
import 'period_guide.dart';

String _days(int n) => n == 1
    ? 'period.n_day'.tr(namedArgs: {'n': '$n'})
    : 'period.n_days'.tr(namedArgs: {'n': '$n'});

class PeriodTracker extends StatefulWidget {
  const PeriodTracker({super.key, required this.from});
  final String from;

  @override
  State<PeriodTracker> createState() => _PeriodTrackerState();
}

class _PeriodTrackerState extends State<PeriodTracker> {
  final _targets = PeriodGuideTargets();
  PeriodGuide? _guide;
  Timer? _guideTimer;

  @override
  void dispose() {
    _guideTimer?.cancel();
    _guide?.dispose();
    super.dispose();
  }

  /// The first time the tracker is on screen and idle, the guide plays by itself (as Today does with the tour).
  void _syncGuide(bool ready) {
    if (!ready) {
      _guideTimer?.cancel();
      _guideTimer = null;
      return;
    }
    _guideTimer ??= Timer(const Duration(milliseconds: 900), () {
      _guideTimer = null;
      if (mounted) _startGuide();
    });
  }

  void _startGuide() {
    if (_guide != null) return;
    final bloc = context.read<PeriodTrackerBloc>();
    final today = todayKey();
    final latest = bloc.periods.firstOrNull;
    bloc.guideShown();
    final guide = PeriodGuide(
      targets: _targets,
      wheel:
          latest != null &&
          CycleWheelData.fits(diffDays(latest.start, today) + 1),
      todayLogged: bloc.logged.containsKey(today),
      onEnd: () {
        if (mounted) setState(() => _guide = null);
      },
    );
    setState(() => _guide = guide);
    guide.start(context);
  }

  @override
  Widget build(BuildContext context) {
    final on = context.select((PeriodTrackerBloc b) => b.on);
    final back = ScreenBack(
      widget.from,
      onPressed: () => goBack(context, widget.from),
    );
    final title = 'period.title'.tr();
    final here =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    final wanted = context.select((PeriodTrackerBloc b) => b.guideWanted);
    final busy = context.select(
      (PeriodTrackerBloc b) => b.sheetFor != null || b.saving || b.changed,
    );
    _syncGuide(on && here && wanted && !busy && _guide == null);
    if (!on) {
      return ScreenLarge(title: title, back: back, children: const [_Off()]);
    }
    final guiding = _guide != null;
    if (guiding && !here) {
      // Something else opened over the page (a reminder she tapped): the card goes with the page.
      WidgetsBinding.instance.addPostFrameCallback((_) => _guide?.close());
    }
    final hasPeriods = context.select(
      (PeriodTrackerBloc b) => b.periods.isNotEmpty,
    );
    return PopScope(
      canPop: !guiding,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _guide?.close();
      },
      // A tap inside the spotlight must not press what is under it.
      child: IgnorePointer(
        ignoring: guiding,
        child: ScreenLarge(
          title: title,
          back: back,
          right: ZIconButton(
            icon: 'help',
            label: 'period.guide_open'.tr(),
            onPressed: _startGuide,
          ),
          children: [
            _Now(targets: _targets),
            GroupHeading(title: 'period.your_days'.tr(), top: ZSpace.xl),
            KeyedSubtree(key: _targets.calendar, child: const _Calendar()),
            if (hasPeriods) _History(targets: _targets),
            const SizedBox(height: ZSpace.xl),
            Group(
              withIcons: true,
              children: [
                GroupSwitchRow(
                  icon: 'droplet',
                  label: title,
                  detail: 'period.switch_detail'.tr(),
                  value: true,
                  onChanged: (v) {
                    if (!v) context.read<PeriodTrackerBloc>().setOn(false);
                  },
                ),
              ],
            ),
            GroupFooter('period.no_predict'.tr()),
            // Unmounted while a page is pushed on top (see the note in timeline_screen.dart).
            if (ModalRoute.isCurrentOf(context) ?? true) const _Sheet(),
          ],
        ),
      ),
    );
  }
}

/// The tool is off: say what it is and offer to switch it on. Bleeding can still be recorded from Today.
class _Off extends StatelessWidget {
  const _Off();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ZCard(
        padding: const EdgeInsets.all(ZSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(
              'period.off_title'.tr(),
              variant: TxtVariant.title,
              header: true,
            ),
            const SizedBox(height: ZSpace.md),
            Txt(
              'period.off_body'.tr(),
              variant: TxtVariant.body,
              color: ZColors.ink2,
            ),
            const SizedBox(height: ZSpace.md),
            Button(
              label: 'period.turn_on'.tr(),
              icon: 'droplet',
              onPressed: () => context.read<PeriodTrackerBloc>().setOn(true),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(
          top: ZSpace.lg,
          left: ZSpace.xs,
          right: ZSpace.xs,
        ),
        child: Txt('period.off_footer'.tr(), variant: TxtVariant.secondary),
      ),
    ],
  );
}

/// Where she is now, from her own days, and one tap for today.
class _Now extends StatelessWidget {
  const _Now({required this.targets});
  final PeriodGuideTargets targets;

  Future<void> _saveToday(BuildContext context) async {
    final bloc = context.read<PeriodTrackerBloc>();
    if (await bloc.save(bloc.withToday)) {
      Haptics.success();
      showToast('period.saved_today'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PeriodTrackerBloc>();
    final latest = context.select(
      (PeriodTrackerBloc b) => b.periods.firstOrNull,
    );
    final today = todayKey();
    final todayLogged = context.select(
      (PeriodTrackerBloc b) => b.logged.containsKey(today),
    );
    final yesterdayLogged = context.select(
      (PeriodTrackerBloc b) => b.logged.containsKey(addDays(today, -1)),
    );
    final saving = context.select((PeriodTrackerBloc b) => b.saving);
    final changed = context.select((PeriodTrackerBloc b) => b.changed);
    final inPeriod = latest != null && latest.end == today;
    final headline = latest == null
        ? 'period.none_yet'.tr()
        : inPeriod
        ? 'period.in_period'.tr(
            namedArgs: {'n': '${diffDays(latest.start, today) + 1}'},
          )
        // The same count as the ring under it ("Day 7"): the first day of the period is day 1. It used to say
        // "6 days since…" right above "Day 7".
        : 'period.day_since'.tr(
            namedArgs: {'n': '${diffDays(latest.start, today) + 1}'},
          );
    // The wheel already says "Day 7": the words are the headline only when there is no wheel.
    final wheel =
        latest != null &&
        CycleWheelData.fits(diffDays(latest.start, today) + 1);
    final line = latest == null
        ? 'period.none_yet_line'.tr()
        : inPeriod
        ? 'period.started_on'.tr(namedArgs: {'day': formatDay(latest.start)})
        : 'period.last_period'.tr(
            namedArgs: {
              'range': formatRange(latest.start, latest.end),
              'days': _days(latest.days),
            },
          );
    return ZCard(
      padding: const EdgeInsets.all(ZSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (latest != null) ...[
            _Ring(dialKey: targets.ring),
            const SizedBox(height: ZSpace.md),
            Container(height: 1, color: ZColors.hairline),
            const SizedBox(height: ZSpace.md),
          ],
          if (!wheel) ...[
            Txt(headline, variant: TxtVariant.title, header: true),
            const SizedBox(height: ZSpace.xs),
          ],
          Txt(
            line,
            variant: TxtVariant.secondary,
            textAlign: wheel ? TextAlign.center : null,
          ),
          const SizedBox(height: ZSpace.sm),
          if (todayLogged)
            Button(
              key: targets.today,
              label: 'period.add_flow_today'.tr(),
              icon: 'pencil',
              variant: ButtonVariant.secondary,
              onPressed: () => bloc.openSheet(today),
            )
          else ...[
            Button(
              key: targets.today,
              label: yesterdayLogged
                  ? 'period.still_bleeding'.tr()
                  : 'period.started_today'.tr(),
              icon: 'droplet',
              loading: saving && !changed,
              disabled: saving || changed,
              onPressed: () => _saveToday(context),
            ),
            // The wheel's own button opens the same sheet.
            if (!wheel) ...[
              const SizedBox(height: ZSpace.xs),
              Button(
                label: 'period.add_instead'.tr(),
                variant: ButtonVariant.text,
                small: true,
                onPressed: () => bloc.openSheet(today),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.dialKey});
  final Key dialKey;

  @override
  Widget build(BuildContext context) {
    final start = context.select(
      (PeriodTrackerBloc b) => b.periods.first.start,
    );
    final today = todayKey();
    // The same map until her records change, so this only rebuilds when they do.
    final logged = context.select((PeriodTrackerBloc b) => b.logged);
    final logs = context.select((PeriodTrackerBloc b) => b.logs);
    final day = diffDays(start, today) + 1;
    if (!CycleWheelData.fits(day)) {
      // Too long since her last period for the wheel: the still ring says it has no place for today.
      return CycleRing(
        key: dialKey,
        day: day,
        bleedingToday: logged.containsKey(today),
        bare: true,
      );
    }
    return CycleWheelTracker(
      // A new period start is a new wheel: it opens on today again.
      key: ValueKey(start),
      dialKey: dialKey,
      data: CycleWheelData(
        start: start,
        today: day,
        logged: {
          for (var d = 1; d <= math.max(textbookDays, day); d++)
            if (logged.containsKey(addDays(start, d - 1))) d,
        },
        logs: {for (var d = 1; d <= day; d++) d: ?logs[addDays(start, d - 1)]},
      ),
      onLog: context.read<PeriodTrackerBloc>().openSheet,
    );
  }
}

/// Tap days to mark or unmark them, then Save.
class _Calendar extends StatelessWidget {
  const _Calendar();

  Future<void> _save(BuildContext context) async {
    final bloc = context.read<PeriodTrackerBloc>();
    if (await bloc.save(bloc.wanted)) {
      Haptics.success();
      showToast('period.saved_days'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PeriodTrackerBloc>();
    final y = context.select((PeriodTrackerBloc b) => b.monthYear);
    final m0 = context.select((PeriodTrackerBloc b) => b.month0);
    final marks = context.select((PeriodTrackerBloc b) => b.marks);
    final adding = context.select((PeriodTrackerBloc b) => b.adding);
    final removing = context.select((PeriodTrackerBloc b) => b.removing);
    final saving = context.select((PeriodTrackerBloc b) => b.saving);
    final error = context.select((PeriodTrackerBloc b) => b.error);
    final changed = adding + removing > 0;
    final changeText = [
      if (adding > 0) 'period.add_n'.tr(namedArgs: {'days': _days(adding)}),
      if (removing > 0)
        (adding > 0 ? 'period.remove_n_lower' : 'period.remove_n').tr(
          namedArgs: {'days': _days(removing)},
        ),
    ].join(', ');
    return ZCard(
      padding: const EdgeInsets.all(ZSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthCalendar(
            year: y,
            month0: m0,
            marks: marks,
            onPrev: () => bloc.shiftMonth(-1),
            onNext: () => bloc.shiftMonth(1),
            onDayPressed: (k) {
              if (bloc.toggle(k)) Haptics.selection();
            },
            dayHint: 'period.day_hint'.tr(),
          ),
          const SizedBox(height: ZSpace.sm),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpace.xs,
              0,
              ZSpace.xs,
              ZSpace.xs,
            ),
            child: changed
                ? Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Txt(
                          'period.not_saved'.tr(
                            namedArgs: {'change': changeText},
                          ),
                          variant: TxtVariant.secondary,
                          color: ZColors.ink,
                        ),
                        const SizedBox(height: ZSpace.xs),
                        Row(
                          children: [
                            Expanded(
                              child: Button(
                                label: 'period.undo'.tr(),
                                variant: ButtonVariant.secondary,
                                disabled: saving,
                                onPressed: bloc.undo,
                              ),
                            ),
                            const SizedBox(width: ZSpace.xs),
                            Expanded(
                              flex: 2,
                              child: Button(
                                label: 'period.save'.tr(),
                                icon: 'check',
                                loading: saving,
                                onPressed: () => _save(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Txt(
                    'period.tap_hint'.tr(),
                    variant: TxtVariant.caption,
                    color: ZColors.ink2,
                  ),
          ),
          if (error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
              child: InlineError(message: 'period.$error'.tr()),
            ),
        ],
      ),
    );
  }
}

/// What her record shows, then each cycle she logged, day by day.
class _History extends StatelessWidget {
  const _History({required this.targets});
  final PeriodGuideTargets targets;

  @override
  Widget build(BuildContext context) {
    final periods = context.select((PeriodTrackerBloc b) => b.periods);
    final cycles = context.select((PeriodTrackerBloc b) => b.cycles);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupHeading(title: 'period.record_shows'.tr(), top: ZSpace.xl),
        CycleFacts(periods: periods),
        GroupHeading(title: 'period.cycle_by_cycle'.tr(), top: ZSpace.xl),
        CycleStrips(
          cycles: cycles,
          from: 'period.title'.tr(),
          firstKey: targets.cycle,
        ),
        GroupFooter('period.in_report'.tr()),
      ],
    );
  }
}

/// Bleeding is logged on the log page (components/log/log_sheet.dart, 18 Dec 2026). When the tracker asks to add
/// bleeding for a day, that page opens for the day; the tracker has no bleeding sheet of its own any more.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final day = context.select((PeriodTrackerBloc b) => b.sheetFor);
    if (day != null) {
      final bloc = context.read<PeriodTrackerBloc>();
      final capture = context.read<CaptureBloc>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (bloc.sheetFor == null) return;
        bloc.closeSheet();
        capture.openCapture(
          CaptureOptions(date: day, mode: CaptureMode.type),
        );
      });
    }
    return const SizedBox.shrink();
  }
}
