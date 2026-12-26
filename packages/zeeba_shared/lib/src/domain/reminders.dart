// Reminders she sets herself for a medicine or a doctor's appointment (7 Dec 2026). Pure Dart rules; the app
// keeps the list on this phone only (pref `zeeba.reminders.v1`), schedules local notifications from it
// (utils/platform/notifications.dart) and shows the next one on the home-screen widget.
//
// What this is NOT: it never suggests a medicine, a dose or a time, and never says a dose was missed. It is an
// alarm with her own label on it. Nothing here is sent to the server or added to her report.
//
// Privacy: a notification can be read on a locked phone by anyone holding it, so by default it does not carry
// the medicine's name or who the appointment is with. She can switch names on ([RemindersState.showNames]).
import 'dart:convert';

import '../models/records.dart';

enum ReminderKind { medicine, appointment }

/// When an appointment reminder fires, relative to the appointment.
enum ReminderLead {
  /// At the appointment time.
  atTime(Duration.zero),
  hourBefore(Duration(hours: 1)),

  /// 24 hours before.
  dayBefore(Duration(hours: 24));

  const ReminderLead(this.before);
  final Duration before;
}

class Reminder {
  const Reminder({
    required this.id,
    required this.kind,
    required this.time,
    this.label = '',
    this.date,
    this.lead = ReminderLead.hourBefore,
    this.on = true,
  });

  /// 1, 2, 3… in the order they were made. The notification id is derived from it ([notificationId]).
  final int id;
  final ReminderKind kind;

  /// Her own words: the medicine's name, or who / where the appointment is. May be empty.
  final String label;

  /// "HH:mm", 24-hour, phone-local. Medicine: every day at this time. Appointment: the appointment's time.
  final String time;

  /// Appointment only: "YYYY-MM-DD".
  final String? date;

  /// Appointment only.
  final ReminderLead lead;
  final bool on;

  /// Notification ids 2001…2999 belong to these reminders (1001 is the daily log reminder).
  int get notificationId => 2000 + id;

  Reminder copyWith({
    String? label,
    String? time,
    String? date,
    ReminderLead? lead,
    bool? on,
  }) => Reminder(
    id: id,
    kind: kind,
    label: label ?? this.label,
    time: time ?? this.time,
    date: date ?? this.date,
    lead: lead ?? this.lead,
    on: on ?? this.on,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'label': label,
    'time': time,
    if (date != null) 'date': date,
    if (kind == ReminderKind.appointment) 'lead': lead.name,
    'on': on,
  };

  /// Null when the entry cannot be read (a damaged or future-format entry is dropped, never guessed).
  static Reminder? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'], time = j['time'];
    final kind = ReminderKind.values
        .where((k) => k.name == j['kind'])
        .firstOrNull;
    if (id is! int || id < 1 || id > 999 || kind == null) return null;
    if (time is! String || parseClock(time) == null) return null;
    final date = j['date'];
    if (kind == ReminderKind.appointment &&
        (date is! String || parseDay(date) == null)) {
      return null;
    }
    return Reminder(
      id: id,
      kind: kind,
      label: j['label'] is String ? j['label'] as String : '',
      time: time,
      date: kind == ReminderKind.appointment ? date as String : null,
      lead:
          ReminderLead.values.where((l) => l.name == j['lead']).firstOrNull ??
          ReminderLead.hourBefore,
      on: j['on'] != false,
    );
  }
}

/// (hour, minute) of "HH:mm", or null.
({int hour, int minute})? parseClock(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final h = int.parse(m[1]!), min = int.parse(m[2]!);
  return h > 23 || min > 59 ? null : (hour: h, minute: min);
}

/// "YYYY-MM-DD" as a local calendar day, or null. Rejects days that do not exist (30 Feb).
DateTime? parseDay(String s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final t = DateTime(y, mo, d);
  return t.year == y && t.month == mo && t.day == d ? t : null;
}

String clock(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// The moment the thing itself happens next: the medicine time today (or tomorrow if it has passed), or the
/// appointment. Null for an appointment that is over. Local wall-clock time.
DateTime? nextEvent(Reminder r, DateTime now) {
  final c = parseClock(r.time);
  if (c == null) return null;
  if (r.kind == ReminderKind.medicine) {
    final today = DateTime(now.year, now.month, now.day, c.hour, c.minute);
    return today.isAfter(now)
        ? today
        : DateTime(now.year, now.month, now.day + 1, c.hour, c.minute);
  }
  final d = r.date == null ? null : parseDay(r.date!);
  if (d == null) return null;
  final at = DateTime(d.year, d.month, d.day, c.hour, c.minute);
  return at.isAfter(now) ? at : null;
}

/// When the notification should fire next, or null when there is nothing left to fire (switched off, the
/// appointment is over, or its alert time has already passed).
DateTime? nextAlert(Reminder r, DateTime now) {
  if (!r.on) return null;
  final event = nextEvent(r, now);
  if (event == null) return null;
  if (r.kind == ReminderKind.medicine) return event;
  final at = event.subtract(r.lead.before);
  return at.isAfter(now) ? at : null;
}

/// The list as it should be shown: what happens soonest first; appointments that are over last.
List<Reminder> sortReminders(Iterable<Reminder> all, DateTime now) {
  final far = DateTime(9999);
  return [...all]..sort((a, b) {
    final c = (nextEvent(a, now) ?? far).compareTo(nextEvent(b, now) ?? far);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
}

/// The next thing coming up among the reminders that are on (for Today and the home-screen widget).
Reminder? nextReminder(Iterable<Reminder> all, DateTime now) => sortReminders(
  all.where((r) => r.on && nextEvent(r, now) != null),
  now,
).firstOrNull;

/// What the notification says. Without [showNames] it never carries her label.
({String title, String body}) reminderNotification(
  Reminder r, {
  required bool showNames,
}) {
  final name = showNames ? r.label.trim() : '';
  if (r.kind == ReminderKind.medicine) {
    return (
      title: 'Zeeba Health',
      body: name.isEmpty ? 'Time for your medicine.' : 'Time for $name.',
    );
  }
  final when = switch (r.lead) {
    ReminderLead.atTime => 'now',
    ReminderLead.hourBefore => 'in 1 hour, at ${r.time}',
    ReminderLead.dayBefore => 'tomorrow at ${r.time}',
  };
  return (
    title: 'Zeeba Health',
    body: name.isEmpty
        ? 'Your appointment is $when.'
        : 'Your appointment with $name is $when.',
  );
}

/// Everything kept on the phone.
class RemindersState {
  const RemindersState({this.items = const [], this.showNames = false});
  final List<Reminder> items;

  /// Notifications and the home-screen widget may show her labels. Off unless she switches it on.
  final bool showNames;

  /// The id for the next reminder she adds (never reuses a number while any reminder holds it).
  int get nextId {
    var n = 1;
    final used = {for (final r in items) r.id};
    while (used.contains(n)) {
      n++;
    }
    return n;
  }

  RemindersState copyWith({List<Reminder>? items, bool? showNames}) =>
      RemindersState(
        items: items ?? this.items,
        showNames: showNames ?? this.showNames,
      );

  String encode() => jsonEncode({
    'v': 1,
    'showNames': showNames,
    'items': [for (final r in items) r.toJson()],
  });

  /// Unreadable text = an empty list (never a crash at launch).
  static RemindersState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const RemindersState();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const RemindersState();
      final seen = <int>{};
      return RemindersState(
        showNames: j['showNames'] == true,
        items: [
          for (final e in (j['items'] is List ? j['items'] as List : const []))
            if (Reminder.fromJson(e) case final r? when seen.add(r.id)) r,
        ],
      );
    } catch (_) {
      return const RemindersState();
    }
  }
}

/// The most reminders she can keep (ids stay inside the notification range; iOS allows 64 pending in all).
const maxReminders = 40;

String _same(String s) => s.trim().toLowerCase();

/// The reminder she set for the medicine called [name]: matched by name, as that is all a reminder holds.
Reminder? medicineReminder(List<Reminder> items, String name) => items
    .where(
      (r) => r.kind == ReminderKind.medicine && _same(r.label) == _same(name),
    )
    .firstOrNull;

/// The reminder she set for this appointment: the same day and the same name (or one with no name).
Reminder? visitReminder(List<Reminder> items, AppointmentData a) {
  final names = {_same(a.who), _same(a.seenBy ?? ''), ''};
  return items
      .where(
        (r) =>
            r.kind == ReminderKind.appointment &&
            r.date == a.date &&
            names.contains(_same(r.label)),
      )
      .firstOrNull;
}
