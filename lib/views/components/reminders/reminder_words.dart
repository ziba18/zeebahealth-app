// The words for one reminder, shared by the reminders screen, Today's card and the add sheet.
import 'package:easy_localization/easy_localization.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../kit/kit_dates.dart';

/// "Today", "Tomorrow", else "Mon 14 Dec".
String reminderDayLabel(DateTime day, DateTime now) {
  final diff = DateTime(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime(now.year, now.month, now.day)).inHours;
  // Hours, rounded: a clock change makes a calendar day 23 or 25 hours long.
  final days = (diff / 24).round();
  if (days == 0) return 'reminders.today'.tr();
  if (days == 1) return 'reminders.tomorrow'.tr();
  return kitFormatDay(dayKey(day));
}

/// Her label, or "Medicine" / "Appointment" when she left it empty.
String reminderTitle(Reminder r) => r.label.trim().isNotEmpty
    ? r.label.trim()
    : (r.kind == ReminderKind.medicine
              ? 'reminders.medicine'
              : 'reminders.appointment')
          .tr();

String reminderLeadLabel(ReminderLead lead) => switch (lead) {
  ReminderLead.atTime => 'reminders.lead_at_time',
  ReminderLead.hourBefore => 'reminders.lead_hour',
  ReminderLead.dayBefore => 'reminders.lead_day',
}.tr();

/// "Every day at 08:00" · "Mon 14 Dec at 14:30" · "Was on Thu 3 Dec".
String reminderDetail(Reminder r, DateTime now) {
  if (r.kind == ReminderKind.medicine) {
    return 'reminders.every_day_at'.tr(namedArgs: {'time': r.time});
  }
  final day = parseDay(r.date ?? '');
  if (day == null) return r.time;
  if (nextEvent(r, now) == null) {
    return 'reminders.was_on'.tr(namedArgs: {'day': kitFormatDay(r.date!)});
  }
  return 'reminders.day_at'.tr(
    namedArgs: {'day': reminderDayLabel(day, now), 'time': r.time},
  );
}

/// "Today at 20:00" for the next time it happens (Today's card, the screen's top card).
String reminderNextLabel(Reminder r, DateTime now) {
  final at = nextEvent(r, now);
  if (at == null) return '';
  return 'reminders.day_at'.tr(
    namedArgs: {
      'day': reminderDayLabel(at, now),
      'time': clock(at.hour, at.minute),
    },
  );
}
