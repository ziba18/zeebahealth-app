// The lower half of Today. 14 Dec 2026 (owner's Miro note: "summarise the Today page"): ONE card, "At a
// glance", in place of the row of shortcut pills, the three-number "Your record" card and the two "For your
// doctor" rows. Each line is one of the clay icons the owner approved, what it is, one line about it, and a
// chevron (or a small "Add" pill when there is nothing to open yet):
//   Your record     how many days it holds and the strongest pain number of the last four weeks → Records
//   My report       how many notes are ready → For my doctor
//   Appointment     her next one, or the way to add one
//   Reminder        her next reminder, only when she has set one
// Counts and dates of what she recorded only: nothing here scores or interprets her health, and there are no
// goals, bars or empty days to feel behind on (no streaks). The three big numbers live on Charts, which opens
// with them.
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

/// "At a glance": her record, her report, her next appointment and her next reminder, one line each.
class TodayGlance extends StatefulWidget {
  const TodayGlance({
    super.key,
    required this.days,
    required this.notes,
    required this.next,
    this.reminderTitle,
    this.reminderWhen,
  });

  /// Every day with anything on the record, oldest first.
  final List<DayOnRecord> days;

  /// Notes ready for the doctor.
  final int notes;

  /// Her next appointment (TodayBloc.nextAppt), or null.
  final Rec<AppointmentData>? next;

  /// Her next reminder, in words, when she has set one.
  final String? reminderTitle, reminderWhen;

  @override
  State<TodayGlance> createState() => _TodayGlanceState();
}

class _TodayGlanceState extends State<TodayGlance> {
  bool _adding = false;

  String _recordLine() {
    final days = widget.days;
    if (days.isEmpty) return 'today.strip_empty_title'.tr();
    final from = addDays(todayKey(), -27);
    num? strongest;
    for (final d in days) {
      final w = d.worst;
      if (w != null && d.date.compareTo(from) >= 0) {
        if (strongest == null || w > strongest) strongest = w;
      }
    }
    final n = days.length;
    final held = (n == 1 ? 'today.glance_days_one' : 'today.glance_days_other')
        .tr(namedArgs: {'n': '$n'});
    return strongest == null
        ? held
        : 'today.glance_record'.tr(
            namedArgs: {'days': held, 'n': jsNum(strongest)},
          );
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    final count = widget.notes;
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
    final rows = <Widget>[
      _GlanceRow(
        icon: ClayIconName.record,
        title: 'today.record_heading'.tr(),
        detail: _recordLine(),
        onPressed: () => context.pushNamed(RouteNames.timeline),
      ),
      _GlanceRow(
        icon: ClayIconName.reach,
        title: 'today.row_report'.tr(),
        detail: count > 0
            ? 'today.row_report_ready'.tr(
                namedArgs: {'notes': notesLabel(count)},
              )
            : 'today.row_report_empty'.tr(),
        onPressed: () => context.pushNamed(RouteNames.doctor),
      ),
      if (next != null)
        _GlanceRow(
          icon: ClayIconName.calendar,
          title: '$who · $when',
          detail:
              (next.data.date == today ? 'today.appt_today' : 'today.appt_next')
                  .tr(),
          onPressed: () =>
              openRecord(context, 'appointments', next.id, from: 'Today'),
        )
      else
        _GlanceRow(
          icon: ClayIconName.calendar,
          title: 'today.row_appointment'.tr(),
          detail: 'today.row_appointment_none'.tr(),
          action: 'today.row_add'.tr(),
          onPressed: () => setState(() => _adding = true),
        ),
      if (widget.reminderTitle != null)
        _GlanceRow(
          icon: ClayIconName.bell,
          title: widget.reminderTitle!,
          detail:
              '${'reminders.today_card'.tr()} · ${widget.reminderWhen ?? ''}',
          onPressed: () => context.pushNamed(RouteNames.reminders),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayHeading('today.glance_heading'.tr()),
        ZCard(
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Padding(
                    // The rule starts under the words, not under the icon.
                    padding: const EdgeInsets.only(left: 40 + ZSpace.sm),
                    child: SizedBox(
                      height: 1,
                      child: ColoredBox(color: ZColors.hairline),
                    ),
                  ),
                rows[i],
              ],
            ],
          ),
        ),
        AddAppointmentSheet(
          visible: _adding,
          onClose: () => setState(() => _adding = false),
        ),
      ],
    );
  }
}

/// One line of the glance card: a clay icon, what it is, one line about it, and a chevron (or a small pill
/// naming what a tap does, when there is nothing to open yet).
class _GlanceRow extends StatelessWidget {
  const _GlanceRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onPressed,
    this.action,
  });
  final ClayIconName icon;
  final String title, detail;
  final String? action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    scale: false,
    onPressed: onPressed,
    semanticsLabel: '$title. $detail${action == null ? '' : '. $action'}',
    builder: (context, pressed, child) =>
        Opacity(opacity: pressed ? 0.55 : 1, child: child),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZSpace.sm),
        child: Row(
          children: [
            ClayIcon(icon, size: 40),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Txt(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Txt(detail, variant: TxtVariant.secondary, maxLines: 2),
                ],
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            if (action != null)
              Container(
                constraints: const BoxConstraints(minHeight: 32, minWidth: 56),
                padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZColors.accentTint,
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                ),
                child: Txt(
                  action!,
                  variant: TxtVariant.secondary,
                  color: ZColors.accent,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            else
              ZIcon('chevron-right', size: 20, color: ZColors.ink3),
          ],
        ),
      ),
    ),
  );
}
