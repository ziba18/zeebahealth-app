// Her reminders: kept on the phone, and every change reaches the notification schedule and the home widget.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/reminders_bloc.dart';
import 'package:zeebahealth/utils/platform/home_widget.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  final now = DateTime(2026, 12, 7, 10);
  final scheduled = <RemindersState>[];
  final widgets = <RemindersState>[];
  var asked = 0;
  var allow = true;

  RemindersBloc bloc() => RemindersBloc(
    dm,
    schedule: (s) async => scheduled.add(s),
    widget: (s) async => widgets.add(s),
    askPermission: () async {
      asked++;
      return allow;
    },
    clock: () => now,
  );

  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(disposeTestStorage);
  setUp(() async {
    SharedEnv.init(apiUrl: 'http://test');
    dm = await testDataManager();
    scheduled.clear();
    widgets.clear();
    asked = 0;
    allow = true;
  });

  test(
    'adding saves, asks once for permission, schedules and feeds the widget',
    () async {
      final b = bloc();
      final r = await b.add(
        kind: ReminderKind.medicine,
        time: '20:00',
        label: ' Iron ',
      );
      expect(r!.id, 1);
      expect(r.label, 'Iron');
      expect(asked, 1);
      expect(scheduled.last.items.single.time, '20:00');
      expect(widgets.last.items, hasLength(1));
      // A new bloc on the same storage reads it back.
      expect(bloc().state.items.single.label, 'Iron');
      expect(b.next!.id, 1);
    },
  );

  test('an appointment needs a real day; a bad time is refused', () async {
    final b = bloc();
    expect(await b.add(kind: ReminderKind.appointment, time: '09:00'), isNull);
    expect(
      await b.add(
        kind: ReminderKind.appointment,
        time: '09:00',
        date: '2026-02-30',
      ),
      isNull,
    );
    expect(await b.add(kind: ReminderKind.medicine, time: '25:00'), isNull);
    expect(b.state.items, isEmpty);
    expect(scheduled, isEmpty);
  });

  test(
    'permission refused: the reminder is still kept, and the screen is told',
    () async {
      allow = false;
      final b = bloc();
      await b.add(kind: ReminderKind.medicine, time: '08:00');
      expect(b.state.items, hasLength(1));
      expect(b.notificationsAllowed, isFalse);
    },
  );

  test('toggle, change, delete and show names each sync again', () async {
    final b = bloc();
    await b.add(kind: ReminderKind.medicine, time: '08:00');
    await b.add(
      kind: ReminderKind.appointment,
      time: '14:30',
      date: '2026-12-09',
      label: 'Dr Patel',
    );
    await b.toggle(1, false);
    expect(scheduled.last.items.first.on, isFalse);
    expect(b.next!.id, 2, reason: 'a paused reminder is not "next"');
    await b.update(b.state.items.last.copyWith(time: '15:00'));
    expect(bloc().state.items.last.time, '15:00');
    await b.setShowNames(true);
    expect(widgets.last.showNames, isTrue);
    await b.remove(1);
    expect(b.state.items.single.id, 2);
    expect(scheduled, hasLength(6));
  });

  test('sign-out clears the list, the schedule and the widget', () async {
    final b = bloc();
    await b.add(kind: ReminderKind.medicine, time: '08:00');
    await b.setShowNames(true);
    await b.clear();
    expect(b.state.items, isEmpty);
    expect(scheduled.last.items, isEmpty);
    expect(widgets.last.items, isEmpty);
    expect(dm.pref(PrefKeys.reminders), isNull);
    expect(bloc().state.showNames, isFalse);
  });

  group('what the home-screen widget is given', () {
    List<WidgetEntry> entries(RemindersState s) => widgetEntries(
      s,
      now,
      medicineWord: 'Medicine',
      appointmentWord: 'Appointment',
    );

    test('never her label unless she switched names on', () {
      const items = [
        Reminder(
          id: 1,
          kind: ReminderKind.medicine,
          time: '20:00',
          label: 'Iron',
        ),
        Reminder(
          id: 2,
          kind: ReminderKind.appointment,
          time: '14:30',
          date: '2026-12-09',
          label: 'Dr Patel',
        ),
      ];
      final hidden = entries(const RemindersState(items: items));
      expect({for (final e in hidden) e.title}, {'Medicine', 'Appointment'});
      final shown = entries(
        const RemindersState(items: items, showNames: true),
      );
      expect({for (final e in shown) e.title}, {'Iron', 'Dr Patel'});
    });

    test('a medicine repeats each day, soonest first, eight at most; paused and past ones are left out', () {
      final list = entries(
        const RemindersState(
          items: [
            Reminder(id: 1, kind: ReminderKind.medicine, time: '08:00'),
            Reminder(id: 2, kind: ReminderKind.medicine, time: '20:00'),
            Reminder(
              id: 3,
              kind: ReminderKind.medicine,
              time: '12:00',
              on: false,
            ),
            Reminder(
              id: 4,
              kind: ReminderKind.appointment,
              time: '09:00',
              date: '2026-12-01',
            ),
          ],
        ),
      );
      expect(list, hasLength(8));
      expect(list.first.at, DateTime(2026, 12, 7, 20));
      expect(list[1].at, DateTime(2026, 12, 8, 8));
      for (var i = 1; i < list.length; i++) {
        expect(list[i].at.isAfter(list[i - 1].at), isTrue);
      }
      expect(list.every((e) => e.kind == ReminderKind.medicine), isTrue);
    });
  });
}
