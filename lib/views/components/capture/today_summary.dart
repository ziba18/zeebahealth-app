// The lower half of Today. 14 Dec 2026 (owner's Miro note: "summarise the Today page"): ONE card, "At a
// glance", in place of the row of shortcut pills, the three-number "Your record" card and the two "For your
// doctor" rows. 15 Dec 2026 (developer): the lines stand side by side as circles with a caption under each,
// one of the clay icons the owner approved in every circle. 21 Dec 2026 (owner: "Cards like Juno, keep tab
// bar"): the card is Juno's grey card with no outline, and each picture sits in Juno's white tile (56 across,
// corners of 13, the log pages' tile) where it sat in a pink circle. The full sentence is still read out by a screen
// reader; the caption is the short form of it:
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
    padding: const EdgeInsets.only(bottom: ZSpace.xs),
    child: Row(
      children: [
        Expanded(child: Txt(title, variant: TxtVariant.title, header: true)),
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

  /// The strongest pain number of the last four weeks, or null.
  num? _strongest() {
    final from = addDays(todayKey(), -27);
    num? strongest;
    for (final d in widget.days) {
      final w = d.worst;
      if (w != null && d.date.compareTo(from) >= 0) {
        if (strongest == null || w > strongest) strongest = w;
      }
    }
    return strongest;
  }

  String _held() {
    final n = widget.days.length;
    return (n == 1 ? 'today.glance_days_one' : 'today.glance_days_other').tr(
      namedArgs: {'n': '$n'},
    );
  }

  /// The whole sentence about her record, for a screen reader.
  String _recordLine() {
    if (widget.days.isEmpty) return 'today.strip_empty_title'.tr();
    final strongest = _strongest();
    return strongest == null
        ? _held()
        : 'today.glance_record'.tr(
            namedArgs: {'days': _held(), 'n': jsNum(strongest)},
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
    final nothing = 'today.glance_nothing'.tr();
    final items = <Widget>[
      _GlanceItem(
        icon: ClayIconName.record,
        title: 'today.record_heading'.tr(),
        caption: widget.days.isEmpty ? nothing : _held(),
        spoken: _recordLine(),
        onPressed: () => context.pushNamed(RouteNames.timeline),
      ),
      _GlanceItem(
        icon: ClayIconName.reach,
        title: 'today.row_report'.tr(),
        caption: count > 0
            ? notesLabel(count)
            : (widget.days.isEmpty
                  ? nothing
                  : 'today.glance_first_entries'.tr()),
        spoken: count > 0
            ? 'today.row_report_ready'.tr(
                namedArgs: {'notes': notesLabel(count)},
              )
            : 'today.row_report_empty'.tr(),
        onPressed: () => context.pushNamed(RouteNames.doctor),
      ),
      if (next != null)
        _GlanceItem(
          icon: ClayIconName.calendar,
          title: who,
          caption: when,
          spoken:
              (next.data.date == today ? 'today.appt_today' : 'today.appt_next')
                  .tr(),
          onPressed: () =>
              openRecord(context, 'appointments', next.id, from: 'Today'),
        )
      else
        _GlanceItem(
          icon: ClayIconName.calendar,
          title: 'today.row_appointment'.tr(),
          caption: 'today.row_add'.tr(),
          spoken: 'today.row_appointment_none'.tr(),
          action: true,
          onPressed: () => setState(() => _adding = true),
        ),
      if (widget.reminderTitle != null)
        _GlanceItem(
          icon: ClayIconName.bell,
          title: widget.reminderTitle!,
          caption: widget.reminderWhen ?? '',
          spoken: 'reminders.today_card'.tr(),
          onPressed: () => context.pushNamed(RouteNames.reminders),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayHeading('today.glance_heading'.tr()),
        // Juno's grey card with white tiles in it (its Home and Pacing cards), no outline, no shadow.
        // Since 23 Dec 2026 no card: a hairline over it, as over every row of this page (kit/marble.dart).
        Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: ZColors.hairline)),
          ),
          padding: const EdgeInsets.symmetric(vertical: ZSpace.md),
          // Side by side, each a circle with its caption under it; three, or four once she has a reminder.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final item in items) Expanded(child: item)],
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

/// One part of the glance card: a clay icon in Juno's white tile, what it is, and a short caption under it (in the
/// accent colour when the caption names an action, "Add").
class _GlanceItem extends StatelessWidget {
  const _GlanceItem({
    required this.icon,
    required this.title,
    required this.caption,
    required this.spoken,
    required this.onPressed,
    this.action = false,
  });
  final ClayIconName icon;
  final String title, caption;

  /// The full sentence, for a screen reader.
  final String spoken;
  final bool action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    to: 0.94,
    onPressed: onPressed,
    semanticsLabel: '$title. $spoken${action ? '. $caption' : ''}',
    builder: (context, pressed, child) =>
        Opacity(opacity: pressed ? 0.6 : 1, child: child),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZSpace.xxs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Juno's white tile on its grey card: 56 across, corners of 13 (kit/tile_row.dart).
          ClayTile(icon, size: 56, radius: 13),
          const SizedBox(height: ZSpace.xs),
          Txt(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            maxScale: 1.4,
            style: ZFont.semibold.copyWith(
              fontSize: 14,
              height: 18 / 14,
              color: ZColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Txt(
            caption,
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            maxScale: 1.4,
            color: action ? ZColors.accent : ZColors.ink2,
            style: action ? const TextStyle(fontWeight: FontWeight.w600) : null,
          ),
        ],
      ),
    ),
  );
}
