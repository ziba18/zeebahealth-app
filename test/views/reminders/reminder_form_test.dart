// The reminder form: the time stepper, and the warning for an appointment whose alert time has gone.
// (Saving is covered end to end in integration_test/profile_flow_test.dart: storage writes do not finish on
// the widget-test clock.)
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/views/components/reminders/reminder_sheet.dart';

import '../../support/app_harness.dart';

void main() {
  setUp(() => setUpTestApp(preview: true));

  testWidgets('the stepper wraps at midnight and moves minutes in fives', (
    tester,
  ) async {
    var h = 23, m = 55;
    await pumpInApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => TimeStepper(
          hour: h,
          minute: m,
          onChanged: (nh, nm) => setState(() {
            h = nh;
            m = nm;
          }),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('One hour later'));
    await tester.pump();
    expect(h, 0);
    await tester.tap(find.bySemanticsLabel('Five minutes later'));
    await tester.pump();
    expect(m, 0);
    await tester.tap(find.bySemanticsLabel('Five minutes earlier'));
    await tester.pump();
    expect(m, 55);
    await tester.tap(find.bySemanticsLabel('One hour earlier'));
    await tester.pump();
    expect(h, 23);
    expect(find.text('23'), findsOneWidget);
    expect(find.text('55'), findsOneWidget);
  });

  testWidgets('a medicine reminder is ready to save as it opens', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: ReminderForm(kind: ReminderKind.medicine, onDone: () {}),
      ),
    );
    expect(find.text('Save reminder'), findsOneWidget);
    expect(find.text('Morning · 08:00'), findsOneWidget);
    expect(find.text('Remind me'), findsNothing, reason: 'appointments only');
    await tester.tap(find.text('Evening · 20:00'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);
    expect(find.text('Delete reminder'), findsNothing);
  });

  testWidgets('an appointment that is over cannot be saved and says why', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: ReminderForm(
          kind: ReminderKind.appointment,
          existing: const Reminder(
            id: 3,
            kind: ReminderKind.appointment,
            time: '09:00',
            date: '2020-01-02',
            label: 'Dr Patel',
          ),
          onDone: () {},
        ),
      ),
    );
    expect(
      find.text('That time has already passed. Choose a later day or time.'),
      findsOneWidget,
    );
    expect(find.text('Delete reminder'), findsOneWidget);
    expect(find.text('1 hour before'), findsOneWidget);
  });

  testWidgets('opened from an appointment, its name and day are filled in', (
    tester,
  ) async {
    final day = addDays(todayKey(), 5);
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: ReminderForm(
          kind: ReminderKind.appointment,
          label: 'Dr Hall',
          date: day,
          onDone: () {},
        ),
      ),
    );
    expect(find.text('Dr Hall'), findsOneWidget);
    expect(find.text('Another day'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
