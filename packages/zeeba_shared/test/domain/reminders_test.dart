import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  final now = DateTime(2026, 12, 7, 10, 30);
  const med = Reminder(
    id: 1,
    kind: ReminderKind.medicine,
    time: '20:00',
    label: 'Naproxen',
  );
  const early = Reminder(id: 2, kind: ReminderKind.medicine, time: '08:00');
  const appt = Reminder(
    id: 3,
    kind: ReminderKind.appointment,
    time: '14:30',
    date: '2026-12-09',
    label: 'Dr Patel',
  );

  test('clock and day parsing reject nonsense', () {
    expect(parseClock('08:05'), (hour: 8, minute: 5));
    expect(parseClock('24:00'), isNull);
    expect(parseClock('8.05'), isNull);
    expect(parseDay('2026-02-30'), isNull);
    expect(parseDay('2026-12-09'), DateTime(2026, 12, 9));
    expect(clock(8, 5), '08:05');
    expect(dayKey(DateTime(2026, 1, 3)), '2026-01-03');
  });

  test('a medicine comes round every day; an appointment happens once', () {
    expect(nextEvent(med, now), DateTime(2026, 12, 7, 20));
    expect(
      nextEvent(early, now),
      DateTime(2026, 12, 8, 8),
      reason: 'today has passed',
    );
    expect(nextEvent(appt, now), DateTime(2026, 12, 9, 14, 30));
    expect(
      nextEvent(appt, DateTime(2026, 12, 9, 14, 30)),
      isNull,
      reason: 'over',
    );
  });

  test('the alert fires at the medicine time, or ahead of the appointment', () {
    expect(nextAlert(med, now), DateTime(2026, 12, 7, 20));
    expect(nextAlert(appt, now), DateTime(2026, 12, 9, 13, 30));
    expect(
      nextAlert(appt.copyWith(lead: ReminderLead.dayBefore), now),
      DateTime(2026, 12, 8, 14, 30),
    );
    expect(
      nextAlert(appt.copyWith(lead: ReminderLead.atTime), now),
      DateTime(2026, 12, 9, 14, 30),
    );
    // Made too late for "the day before": nothing fires (the screen says so), nothing fires late.
    expect(
      nextAlert(
        appt.copyWith(lead: ReminderLead.dayBefore),
        DateTime(2026, 12, 8, 18),
      ),
      isNull,
    );
    expect(nextAlert(med.copyWith(on: false), now), isNull);
  });

  test('soonest first; what is next skips the ones switched off', () {
    final past = appt.copyWith(date: '2026-12-01');
    expect(sortReminders([appt, past, early, med], now).map((r) => r.id), [
      1,
      2,
      3,
      3,
    ]);
    expect(nextReminder([appt, early, med], now)!.id, 1);
    expect(nextReminder([appt, early, med.copyWith(on: false)], now)!.id, 2);
    expect(nextReminder([past], now), isNull);
    expect(nextReminder(const [], now), isNull);
  });

  test(
    'a notification never carries her label unless she switched names on',
    () {
      expect(
        reminderNotification(med, showNames: false).body,
        'Time for your medicine.',
      );
      expect(
        reminderNotification(med, showNames: true).body,
        'Time for Naproxen.',
      );
      expect(
        reminderNotification(early, showNames: true).body,
        'Time for your medicine.',
      );
      expect(
        reminderNotification(appt, showNames: false).body,
        'Your appointment is in 1 hour, at 14:30.',
      );
      expect(
        reminderNotification(
          appt.copyWith(lead: ReminderLead.dayBefore),
          showNames: true,
        ).body,
        'Your appointment with Dr Patel is tomorrow at 14:30.',
      );
      for (final r in [med, appt]) {
        final n = reminderNotification(r, showNames: false);
        expect('${n.title} ${n.body}', isNot(contains(r.label)));
      }
    },
  );

  test('saved and read back; damaged entries are dropped, never guessed', () {
    final state = RemindersState(
      items: [med, appt.copyWith(on: false)],
      showNames: true,
    );
    final back = RemindersState.decode(state.encode());
    expect(back.showNames, isTrue);
    expect(
      back.items.map((r) => r.toJson()),
      state.items.map((r) => r.toJson()),
    );
    expect(back.nextId, 2);

    expect(RemindersState.decode(null).items, isEmpty);
    expect(RemindersState.decode('not json').items, isEmpty);
    expect(RemindersState.decode('[]').items, isEmpty);
    final mixed = RemindersState.decode(
      '{"items":[{"id":1,"kind":"medicine","time":"08:00"},'
      '{"id":1,"kind":"medicine","time":"09:00"},' // same id twice
      '{"id":2,"kind":"appointment","time":"10:00"},' // no date
      '{"id":3,"kind":"medicine","time":"25:00"},'
      '{"id":4,"kind":"surgery","time":"10:00"},'
      '{"id":5000,"kind":"medicine","time":"10:00"},"x"]}',
    );
    expect(mixed.items.map((r) => (r.id, r.time)), [(1, '08:00')]);
    expect(mixed.showNames, isFalse);
  });

  test('notification ids stay clear of the daily reminder (1001)', () {
    expect(med.notificationId, 2001);
    expect(
      const Reminder(
        id: 999,
        kind: ReminderKind.medicine,
        time: '08:00',
      ).notificationId,
      2999,
    );
  });
}
