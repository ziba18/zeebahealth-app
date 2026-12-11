// The lower half of Today (12 Dec 2026). Replaces the "Prove" and "Reach" cards, which the owner rejected.
// The look follows what works in MyFitnessPal's Today, reviewed on a phone the day before: a plain section
// heading with one link, a compact card of a few big numbers, and list rows with a small action pill, instead
// of tall cards with an eyebrow, an illustration, a sentence and a full-width button each.
//   Your record        three numbers of her own entries; the card opens Records.
//   For your doctor    her report and her next appointment, one row each.
// Counts and dates of what she recorded only: nothing here scores or interprets her health, and there are no
// goals, bars or empty days to feel behind on (no streaks).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/timeline_nav.dart' show openRecord;
import 'appointment_card.dart';

/// A section heading with an optional link at the far end ("Your record ………… See all").
class TodayHeading extends StatelessWidget {
  const TodayHeading(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.trailing,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;

  /// Plain words at the far end (the date over the check-in), when there is no link.
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: ZSpace.xxs,
      right: ZSpace.xxs,
      bottom: ZSpace.xs,
    ),
    child: Row(
      children: [
        Expanded(child: Txt(title, variant: TxtVariant.headline, header: true)),
        if (trailing != null) Txt(trailing!, variant: TxtVariant.caption),
        if (action != null && onAction != null)
          PressSpring(
            scale: false,
            onPressed: onAction,
            semanticsLabel: action,
            builder: (context, pressed, child) =>
                Opacity(opacity: pressed ? 0.5 : 1, child: child),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1,
                child: Txt(
                  action!,
                  variant: TxtVariant.secondary,
                  color: ZColors.accent,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// "Your record": days recorded, notes, and the strongest pain number of the last four weeks.
class RecordSummary extends StatelessWidget {
  const RecordSummary({super.key, required this.days, required this.notes});

  /// Every day with anything on the record, oldest first.
  final List<DayOnRecord> days;

  /// Notes ready for the doctor.
  final int notes;

  @override
  Widget build(BuildContext context) {
    void open() => context.pushNamed(RouteNames.timeline);
    if (days.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodayHeading('today.record_heading'.tr()),
          ZCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt('today.strip_empty_title'.tr(), variant: TxtVariant.body),
                const SizedBox(height: 2),
                Txt(
                  'today.strip_empty_sub'.tr(),
                  variant: TxtVariant.secondary,
                ),
              ],
            ),
          ),
        ],
      );
    }
    final from = addDays(todayKey(), -27);
    num? strongest;
    for (final d in days) {
      final w = d.worst;
      if (w != null && d.date.compareTo(from) >= 0) {
        if (strongest == null || w > strongest) strongest = w;
      }
    }
    final n = days.length;
    final first = formatDay(days.first.date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayHeading(
          'today.record_heading'.tr(),
          action: 'today.see_all'.tr(),
          onAction: open,
        ),
        PressableCard(
          onPressed: open,
          semanticsLabel:
              '${(n == 1 ? 'today.strip_label_one' : 'today.strip_label_other').tr(namedArgs: {'n': '$n', 'date': first})} '
              '${'today.record_notes_label'.tr(namedArgs: {'notes': notesLabel(notes)})} '
              '${strongest == null ? '' : 'today.record_strongest_label'.tr(namedArgs: {'n': jsNum(strongest)})}',
          semanticsHint: 'today.strip_hint'.tr(),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatCell(
                      label: 'today.stat_days'.tr(),
                      value: '$n',
                      unit: (n == 1 ? 'today.unit_day' : 'today.unit_days')
                          .tr(),
                    ),
                    StatCell(
                      label: 'today.stat_notes'.tr(),
                      value: '$notes',
                      unit: 'today.unit_ready'.tr(),
                    ),
                    StatCell(
                      label: 'today.stat_strongest'.tr(),
                      value: strongest == null ? '–' : jsNum(strongest),
                      unit: strongest == null
                          ? 'today.unit_no_number'.tr()
                          : 'today.unit_of_10'.tr(),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpace.sm),
                Txt(
                  'today.record_since'.tr(namedArgs: {'date': first}),
                  variant: TxtVariant.caption,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One number of the record card: a small label, the number, and what it counts.
class StatCell extends StatelessWidget {
  const StatCell({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
  });
  final String label, value, unit;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Txt(label, variant: TxtVariant.caption, maxLines: 2),
        const SizedBox(height: 2),
        // A whole number counts up to its value once (and again when it changes); "–" and the like just show.
        if (int.tryParse(value) case final n?)
          RepaintBoundary(
            child: CountUp(
              value: n,
              duration: const Duration(milliseconds: 520),
              style: ZFont.roundedBold.copyWith(
                fontSize: 30,
                height: 34 / 30,
                color: ZColors.ink,
              ),
            ),
          )
        else
          Txt(
            value,
            style: ZFont.roundedBold.copyWith(
              fontSize: 30,
              height: 34 / 30,
              color: ZColors.ink,
            ),
          ),
        Txt(unit, variant: TxtVariant.caption, maxLines: 1),
      ],
    ),
  );
}

/// "For your doctor": her report, and her next appointment (or the way to add one).
class DoctorRows extends StatefulWidget {
  const DoctorRows({super.key, required this.next, required this.count});

  /// Her next appointment (TodayBloc.nextAppt), or null.
  final Rec<AppointmentData>? next;

  /// Notes ready for the doctor.
  final int count;

  @override
  State<DoctorRows> createState() => _DoctorRowsState();
}

class _DoctorRowsState extends State<DoctorRows> {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    final count = widget.count;
    final today = todayKey();
    final when = next == null
        ? ''
        : next.data.date == today
        ? 'today.when_today'.tr()
        : next.data.date == addDays(today, 1)
        ? 'today.when_tomorrow'.tr()
        : formatDay(next.data.date);
    final who = next == null
        ? ''
        : (next.data.who.trim().isNotEmpty
              ? next.data.who.trim()
              : (next.data.seenBy ?? 'today.appt_fallback'.tr()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayHeading('today.doctor_heading'.tr()),
        _Row(
          icon: 'file-text',
          title: 'today.row_report'.tr(),
          detail: count > 0
              ? 'today.row_report_ready'.tr(
                  namedArgs: {'notes': notesLabel(count)},
                )
              : 'today.row_report_empty'.tr(),
          action: 'today.row_open'.tr(),
          onPressed: () => context.pushNamed(RouteNames.doctor),
        ),
        const SizedBox(height: ZSpace.xs),
        if (next != null)
          _Row(
            icon: 'calendar',
            title: '$who · $when',
            detail:
                (next.data.date == today
                        ? 'today.appt_today'
                        : 'today.appt_next')
                    .tr(),
            action: 'today.row_open'.tr(),
            onPressed: () =>
                openRecord(context, 'appointments', next.id, from: 'Today'),
          )
        else
          _Row(
            icon: 'calendar',
            title: 'today.row_appointment'.tr(),
            detail: 'today.row_appointment_none'.tr(),
            action: 'today.row_add'.tr(),
            onPressed: () => setState(() => _adding = true),
          ),
        AddAppointmentSheet(
          visible: _adding,
          onClose: () => setState(() => _adding = false),
        ),
      ],
    );
  }
}

/// A list row: icon, what it is, one line about it, and a small pill naming what a tap does.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.detail,
    required this.action,
    required this.onPressed,
  });
  final String icon, title, detail, action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    onPressed: onPressed,
    haptic: PressHaptic.selection,
    semanticsLabel: '$title. $detail. $action',
    child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpace.md,
        vertical: ZSpace.sm,
      ),
      decoration: BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.circular(ZRadii.tile),
        border: Border.all(color: ZColors.cardBorder),
      ),
      child: Row(
        children: [
          ZIcon(icon, size: 22, color: ZColors.accent),
          const SizedBox(width: ZSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(
                  title,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Txt(detail, variant: TxtVariant.secondary, maxLines: 2),
              ],
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          Container(
            constraints: const BoxConstraints(minHeight: 36, minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZColors.accentTint,
              borderRadius: BorderRadius.circular(ZRadii.pill),
            ),
            child: Txt(
              action,
              variant: TxtVariant.secondary,
              color: ZColors.accent,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}
