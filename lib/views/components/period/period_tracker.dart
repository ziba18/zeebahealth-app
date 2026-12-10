// The period tracker: one optional tool, not a tab. It reads and writes the same bleeding days as "Add bleeding"
// on Today and the Evidence calendar, so there is one record, not two.
//   top       where she is now, in her own logged facts, and one tap for today
//   wheel     her day on a ring she can scrub, with "Add bleeding" for the day she stops on
//   calendar  tap days to mark or unmark them, then Save (the "edit period dates" pattern from Flo and Clue)
//   history   each period she logged: dates, length, days since the one before, her highest pain number
// Logged facts, plus (since 9 Dec 2026, owner-approved) an estimate of the next period and the ovulation window
// from her own logged cycles, always worded and drawn as an estimate. No fertile window, no "regular / irregular".
// Off for women who don't have periods; bleeding can still be recorded from Today either way.
// Port of rn_legacy/components/zeeba/period/PeriodTracker.tsx; state in PeriodTrackerBloc.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/period_tracker_bloc.dart';
import '../../../blocs/timeline_bloc.dart' show DayEstimate;
import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../bleeding/log_bleeding_sheet.dart';
import '../kit/kit.dart';
import '../timeline/grouped_rows.dart';
import '../timeline/month_calendar.dart';
import '../timeline/timeline_nav.dart';
import 'cycle_ring.dart';
import 'cycle_wheel_tracker.dart';

String _days(int n) => n == 1
    ? 'period.n_day'.tr(namedArgs: {'n': '$n'})
    : 'period.n_days'.tr(namedArgs: {'n': '$n'});

class PeriodTracker extends StatelessWidget {
  const PeriodTracker({super.key, required this.from});
  final String from;

  @override
  Widget build(BuildContext context) {
    final on = context.select((PeriodTrackerBloc b) => b.on);
    final back = ScreenBack(from, onPressed: () => goBack(context, from));
    final title = 'period.title'.tr();
    if (!on) {
      return ScreenLarge(title: title, back: back, children: const [_Off()]);
    }
    final hasPeriods = context.select(
      (PeriodTrackerBloc b) => b.periods.isNotEmpty,
    );
    return ScreenLarge(
      title: title,
      back: back,
      children: [
        const _Now(),
        if (hasPeriods) const _Ring(),
        const CycleEstimateSection(),
        GroupHeading(title: 'period.your_days'.tr(), top: ZSpace.xl),
        const _Calendar(),
        if (hasPeriods) const _History(),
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
        GroupFooter('period.est_footer'.tr()),
        // Unmounted while a page is pushed on top (see the note in timeline_screen.dart).
        if (ModalRoute.isCurrentOf(context) ?? true) const _Sheet(),
      ],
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
  const _Now();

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
      clayEdge: true,
      padding: const EdgeInsets.fromLTRB(
        ZSpace.lg + 4,
        ZSpace.lg,
        ZSpace.lg,
        ZSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ZIcon('droplet', size: 18, color: ZColors.clay),
              const SizedBox(width: ZSpace.xs),
              Flexible(
                child: Txt(
                  formatDay(today),
                  variant: TxtVariant.eyebrow,
                  color: ZColors.ink2,
                ),
              ),
            ],
          ),
          const SizedBox(height: ZSpace.sm),
          Txt(headline, variant: TxtVariant.hero, header: true),
          const SizedBox(height: ZSpace.sm),
          Txt(line, variant: TxtVariant.secondary),
          const SizedBox(height: ZSpace.sm + ZSpace.xs),
          if (todayLogged)
            Button(
              label: 'period.add_flow_today'.tr(),
              icon: 'pencil',
              variant: ButtonVariant.secondary,
              onPressed: () => bloc.openSheet(today),
            )
          else ...[
            Button(
              label: yesterdayLogged
                  ? 'period.still_bleeding'.tr()
                  : 'period.started_today'.tr(),
              icon: 'droplet',
              loading: saving && !changed,
              disabled: saving || changed,
              onPressed: () => _saveToday(context),
            ),
            const SizedBox(height: ZSpace.xs),
            Button(
              label: 'period.add_instead'.tr(),
              variant: ButtonVariant.text,
              small: true,
              onPressed: () => bloc.openSheet(today),
            ),
          ],
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) {
    final start = context.select(
      (PeriodTrackerBloc b) => b.periods.first.start,
    );
    final today = todayKey();
    // The same map until her records change, so this only rebuilds when they do.
    final logged = context.select((PeriodTrackerBloc b) => b.logged);
    final day = diffDays(start, today) + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupHeading(title: 'period.where_in_cycle'.tr(), top: ZSpace.xl),
        if (CycleWheelData.fits(day))
          ZCard(
            padding: const EdgeInsets.all(ZSpace.sm),
            child: CycleWheelTracker(
              // A new period start is a new wheel: it opens on today again.
              key: ValueKey(start),
              data: CycleWheelData(
                start: start,
                today: day,
                logged: {
                  for (var d = 1; d <= math.max(textbookDays, day); d++)
                    if (logged.containsKey(addDays(start, d - 1))) d,
                },
              ),
              onLog: context.read<PeriodTrackerBloc>().openSheet,
            ),
          )
        else
          // Too long since her last period for the wheel: the still ring says it has no place for today.
          CycleRing(day: day, bleedingToday: logged.containsKey(today)),
      ],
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

/// What her record shows, and each period she logged.
class _History extends StatelessWidget {
  const _History();

  @override
  Widget build(BuildContext context) {
    final periods = context.select((PeriodTrackerBloc b) => b.periods);
    final lengths = periods.map((p) => p.days).toList();
    final gaps = periods.map((p) => p.gap).whereType<int>().toList();
    final title = 'period.title'.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupHeading(title: 'period.record_shows'.tr(), top: ZSpace.xl),
        Group(
          children: [
            _Fact(
              label: 'period.periods_logged'.tr(),
              value: '${periods.length}',
            ),
            _Fact(label: 'period.how_long'.tr(), value: spanText(lengths)),
            if (gaps.isNotEmpty)
              _Fact(label: 'period.start_to_start'.tr(), value: spanText(gaps)),
          ],
        ),
        GroupHeading(title: 'period.your_periods'.tr(), top: ZSpace.xl),
        Group(
          clayEdge: true,
          children: [
            for (final p in periods)
              () {
                final range = formatRange(p.start, p.end);
                final detail = [
                  _days(p.days),
                  p.flows,
                  if (p.worstPain != null)
                    'period.pain_up_to'.tr(
                      namedArgs: {'n': jsNum(p.worstPain!)},
                    ),
                  if (p.gap != null)
                    'period.since_before'.tr(
                      namedArgs: {'days': _days(p.gap!)},
                    ),
                ].where((s) => s.isNotEmpty).join(' · ');
                return GroupRow(
                  key: ValueKey(p.start),
                  label: range,
                  detail: detail,
                  semanticsLabel: '$range. $detail',
                  onPressed: () => openPeriod(context, p.start, from: title),
                );
              }(),
          ],
        ),
        GroupFooter('period.in_report'.tr()),
      ],
    );
  }
}

/// One plain fact from her record: words on the left, her number on the right. Not a button.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpace.md,
          vertical: ZSpace.sm,
        ),
        child: Row(
          children: [
            Expanded(child: Txt(label, variant: TxtVariant.body)),
            const SizedBox(width: ZSpace.md),
            Txt(
              value,
              variant: TxtVariant.body,
              color: ZColors.ink2,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final day = context.select((PeriodTrackerBloc b) => b.sheetFor);
    return LogBleedingSheet(
      visible: day != null,
      date: day,
      onClose: context.read<PeriodTrackerBloc>().closeSheet,
    );
  }
}

/// "Estimates": when her next period may start and the estimated ovulation window, from her own logged cycles
/// (shared cycle_estimate.dart). A range, the basis in one line, and the caveat, every time. With too few
/// periods logged it says how many more are needed and shows no dates at all: nothing is made up.
class CycleEstimateSection extends StatelessWidget {
  const CycleEstimateSection({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.select((PeriodTrackerBloc b) => b.estimate);
    final e = result.estimate;
    final today = todayKey();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupHeading(title: 'period.est_title'.tr(), top: ZSpace.xl),
        ZCard(
          padding: const EdgeInsets.all(ZSpace.lg),
          child: e == null
              ? Txt(
                  (result.periodsNeeded == 1
                          ? 'period.est_need_one'
                          : 'period.est_need_many')
                      .tr(namedArgs: {'n': '${result.periodsNeeded}'}),
                  variant: TxtVariant.secondary,
                  color: ZColors.ink,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _EstimateRow(
                      key: const ValueKey('est-period'),
                      swatch: const EstimateSwatch(DayEstimate.period),
                      label: 'period.est_next'.tr(),
                      value: cycleEstimateNextText(e, today),
                    ),
                    const SizedBox(height: ZSpace.md),
                    _EstimateRow(
                      key: const ValueKey('est-ovulation'),
                      swatch: const EstimateSwatch(DayEstimate.ovulation),
                      label: 'period.est_ovulation'.tr(),
                      value: formatRange(e.ovulationFrom, e.ovulationTo),
                    ),
                    const SizedBox(height: ZSpace.md),
                    Txt(
                      (e.shortest == e.longest
                              ? 'period.est_basis_same'
                              : 'period.est_basis')
                          .tr(
                            namedArgs: {
                              'n': '${e.cyclesUsed}',
                              'low': '${e.shortest}',
                              'high': '${e.longest}',
                            },
                          ),
                      variant: TxtVariant.caption,
                      color: ZColors.ink2,
                    ),
                    const SizedBox(height: ZSpace.xs),
                    Txt(
                      'period.est_caveat'.tr(),
                      variant: TxtVariant.caption,
                      color: ZColors.ink2,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// "19–23 Oct" (or one day when her cycles were all the same length); once the whole range has gone by it says
/// so in plain words and makes no comment on why.
String cycleEstimateNextText(CycleEstimate e, String today) {
  final range = e.nextEarliest == e.nextLatest
      ? 'period.est_around'.tr(namedArgs: {'day': formatDay(e.nextLikely)})
      : formatRange(e.nextEarliest, e.nextLatest);
  return e.passed(today)
      ? 'period.est_passed'.tr(namedArgs: {'range': range})
      : range;
}

class _EstimateRow extends StatelessWidget {
  const _EstimateRow({
    super.key,
    required this.swatch,
    required this.label,
    required this.value,
  });
  final Widget swatch;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: swatch),
        const SizedBox(width: ZSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt(label, variant: TxtVariant.eyebrow, color: ZColors.ink2),
              const SizedBox(height: 2),
              Txt(value, variant: TxtVariant.headline),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The calendar's own mark for an estimated day, small: a dashed clay ring (period) or a hollow bar in the
/// ovulation colour. Used in the estimate card and in the calendar keys.
class EstimateSwatch extends StatelessWidget {
  const EstimateSwatch(this.kind, {super.key});
  final DayEstimate kind;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 20,
    height: 20,
    child: CustomPaint(painter: _EstimateSwatchPainter(kind, ZTheme.dark)),
  );
}

class _EstimateSwatchPainter extends CustomPainter {
  _EstimateSwatchPainter(this.kind, this.dark);
  final DayEstimate kind;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (kind == DayEstimate.period) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = ZColors.clay;
      final rect = Rect.fromCircle(center: c, radius: size.width / 2 - 1.5);
      const dashes = 10;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          rect,
          i * 2 * math.pi / dashes,
          math.pi / dashes,
          false,
          paint,
        );
      }
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: size.width - 2, height: 6),
          const Radius.circular(3),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..color = CyclePhaseColors.of('ovulation'),
      );
    }
  }

  @override
  bool shouldRepaint(_EstimateSwatchPainter o) =>
      o.kind != kind || o.dark != dark;
}
