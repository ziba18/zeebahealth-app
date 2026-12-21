import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/dashboards/treatment_row.dart';
import 'package:zeebahealth/views/components/kit/kit.dart' show DayChooser;

import '../../support/fakes.dart';
import 'profile_support.dart';

Finder _input(String label) => find.descendant(
  of: find
      .byWidgetPredicate((w) => w is Semantics && w.properties.label == label)
      .first,
  matching: find.byType(EditableText),
);

Future<void> _type(WidgetTester tester, String label, String text) async {
  // An optional question with no answer waits behind its "+ label" chip: ask for it first.
  if (find.byType(EditableText).evaluate().isEmpty ||
      _input(label).evaluate().isEmpty) {
    await tapIn(tester, find.text(label));
  }
  final f = _input(label);
  await tester.ensureVisible(f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

/// A new record asks one question a page (Juno's "Add medication"): "Continue" until the page titled [title].
Future<void> _toPage(WidgetTester tester, String title) async {
  for (var i = 0; i < 8 && find.text(title).evaluate().isEmpty; i++) {
    await tapIn(tester, find.byKey(const ValueKey('record-continue')));
  }
  expect(find.text(title), findsOneWidget);
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'each list shows its own kind, newest first, with approximate dates as "Around …"',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'm1',
            RecordKind.medicine,
            MedicineData(
              name: 'Old pill',
              started: '2019-01-01',
              startedPrecision: 'year',
            ),
          ),
          row(
            'm2',
            RecordKind.medicine,
            MedicineData(
              name: 'Naproxen',
              started: '2025-04-01',
              startedPrecision: 'month',
              dose: '250 mg',
            ),
          ),
          row(
            'm3',
            RecordKind.medicine,
            MedicineData(name: 'Physio', started: '2022-06-10'),
          ),
          row(
            'a1',
            RecordKind.appointment,
            AppointmentData(date: '2025-02-03', who: 'Dr Patel'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines');

      expect(find.text('Treatments tried'), findsWidgets);
      expect(find.text('3 saved'), findsOneWidget);
      expect(find.text('Dr Patel'), findsNothing);
      // Rows of the "Treatments" dashboard: the month she started on the right (the year alone when that is
      // all she gave), the dose under the name.
      expect(find.byType(TreatmentRow), findsNWidgets(3));
      expect(find.text('Apr 2025'), findsOneWidget);
      expect(find.text('250 mg'), findsOneWidget);
      expect(find.text('2019'), findsOneWidget);
      expect(find.text('Jun 2022'), findsOneWidget);
      expect(_y(tester, 'Naproxen'), lessThan(_y(tester, 'Physio')));
      expect(_y(tester, 'Physio'), lessThan(_y(tester, 'Old pill')));
    },
  );

  testWidgets(
    'an empty list shows the RN empty state with its own Add button',
    (tester) async {
      setWindow(tester, 400);
      await setUpProfileApp(tester, FakeServer(), FakePlatform());
      await pumpRouted(tester, '/profile/records/history');
      expect(find.text('No health history yet.'), findsOneWidget);
      expect(find.text('Add to health history'), findsOneWidget);
      expect(
        find.text('Add'),
        findsNothing,
      ); // the header "+" is hidden while the empty state shows its own
    },
  );

  testWidgets(
    'add a treatment: one question a page, Continue waits for the name and the start, "Around" saves month precision',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines');

      await tapIn(tester, find.text('Add a treatment'));
      // Juno's first page: the question as the title, the dots under it, one box.
      expect(find.text('What is it called?'), findsOneWidget);
      expect(find.byKey(const ValueKey('record-dots')), findsOneWidget);
      // The pill names what this page still needs.
      expect(find.text('Add a name'), findsOneWidget);
      await _type(tester, 'Name', ' Naproxen ');
      expect(find.text('Continue'), findsOneWidget);

      // An optional page is passed with Continue, as in Juno.
      await _toPage(tester, 'How much do you take?');
      await _toPage(tester, 'When did you start?');
      expect(find.text('Add when you started'), findsOneWidget);
      // Back goes to the page before, and Continue returns.
      await tapIn(tester, find.byKey(const Key('back:the question before')));
      expect(find.text('How much do you take?'), findsOneWidget);
      await _toPage(tester, 'When did you start?');

      await tapIn(tester, find.text('Around').first);
      expect(find.text('Choose a year'), findsOneWidget);
      await tapIn(tester, find.text('2025').first);
      expect(find.text('Around 2025'), findsOneWidget);
      await tapIn(tester, find.text('Apr'));
      expect(find.text('Around April 2025'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await _toPage(tester, 'Did it help?');
      await tapIn(tester, find.text('Helped'));
      await _toPage(tester, 'Anything to add?');
      await tapAndWait(tester, find.text('Save'));

      final post = server.calls('POST', '/records').single.$3 as Map;
      expect(post['kind'], 'medicine');
      final data = post['data'] as Map;
      expect(data['name'], 'Naproxen');
      expect(data['started'], '2025-04-01');
      expect(data['startedPrecision'], 'month');
      expect(data['helped'], 'Helped');
      expect(find.text('Treatment saved.'), findsOneWidget);
      // Back on the list, with the new row.
      expect(find.text('Naproxen'), findsOneWidget);
      expect(find.text('Apr 2025'), findsOneWidget);
      // Her own answer to "did it help?", as a plain pill on the row.
      expect(
        find.descendant(
          of: find.byType(TreatmentRow),
          matching: find.text('Helped'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'treatments: each row has the name, kind, month started and her own "did it help?" answer',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'm1',
            RecordKind.medicine,
            MedicineData(
              name: 'Birth control pills',
              category: 'The pill',
              started: '2015-06-01',
              startedPrecision: 'month',
              helped: 'No',
            ),
          ),
          row(
            'm2',
            RecordKind.medicine,
            MedicineData(
              name: 'Pain relievers',
              category: 'Painkiller',
              started: '2016-02-01',
              startedPrecision: 'month',
              helped: 'A little',
            ),
          ),
          // No kind and no answer: the row shows only what she entered, with no empty pill.
          row(
            'm3',
            RecordKind.medicine,
            MedicineData(name: 'Heat pad', started: '2020-03-14'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines');

      expect(find.byType(TreatmentRow), findsNWidgets(3));
      expect(find.text('Birth control pills'), findsOneWidget);
      expect(find.text('The pill'), findsOneWidget);
      expect(find.text('Jun 2015'), findsOneWidget);
      expect(find.text('Helped: no'), findsOneWidget);
      expect(find.text('Helped: a little'), findsOneWidget);
      expect(find.text('Mar 2020'), findsOneWidget);
      expect(find.textContaining('Helped'), findsNWidgets(2));
      expect(
        find.text(
          'Your own words, as you entered them. The date is when you started each one.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('treatments: with none saved, no rows and no footnote', (
    tester,
  ) async {
    // setWindow also stills the sleeping Wren of the empty page, so the test clock can settle.
    setWindow(tester, 400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform());
    await pumpRouted(tester, '/profile/records/medicines');
    expect(find.byType(TreatmentRow), findsNothing);
    expect(find.textContaining('Your own words'), findsNothing);
    expect(find.text('Add a treatment'), findsWidgets);
  });

  testWidgets('a stop date before the start date blocks Save', (tester) async {
    setWindow(tester, 400);
    final server = FakeServer(
      rows: [
        row(
          'm1',
          RecordKind.medicine,
          MedicineData(
            name: 'Naproxen',
            started: '2025-04-01',
            startedPrecision: 'month',
          ),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(tester, '/profile/records/medicines/m1');
    expect(
      find.text('Still using'),
      findsNWidgets(2),
    ); // status line + chip: no stop date on a saved record = still using
    await tapIn(tester, find.text('Around').last);
    await tapIn(tester, find.text('2024').last);
    expect(
      find.text('The stop date is before the start date.'),
      findsOneWidget,
    );
  });

  testWidgets('edit an appointment: Save only after a change, then PUT', (
    tester,
  ) async {
    setWindow(tester, 400);
    final server = FakeServer(
      rows: [
        row(
          'a1',
          RecordKind.appointment,
          AppointmentData(
            date: '2025-02-03',
            who: 'Dr Patel',
            told: 'Probably stress',
          ),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(tester, '/profile/records/appointments');
    await tapIn(tester, find.text('Dr Patel'));

    expect(find.text('Appointment'), findsWidgets);
    // The round back button goes to the list (a screen reader hears "Back to Appointments").
    expect(find.byKey(const Key('back:Appointments')), findsOneWidget);
    // A past appointment asks what happened.
    expect(find.text('After the appointment'), findsOneWidget);
    expect(find.text('Why I went · Optional'), findsOneWidget);
    expect(find.text('Referrals and your options'), findsOneWidget);

    // Nothing changed yet: the pinned pill is grey and says so, and pressing it sends nothing.
    expect(find.text('Save'), findsNothing);
    await tapAndWait(tester, find.text('No changes to save'));
    expect(server.calls('PUT', '/records/a1'), isEmpty);

    await _type(tester, 'Anything else', 'Asked for a scan');
    await tapAndWait(tester, find.text('Save'));
    final put = server.calls('PUT', '/records/a1').single.$3 as Map;
    expect((put['data'] as Map)['notes'], 'Asked for a scan');
    expect(find.text('Appointment saved.'), findsOneWidget);
    expect(
      locator<RecordsBloc>().records.appointment.single.data.notes,
      'Asked for a scan',
    );
  });

  testWidgets('leaving with unsaved edits asks "Leave without saving?"', (
    tester,
  ) async {
    setWindow(tester, 400);
    final server = FakeServer(
      rows: [
        row(
          'h1',
          RecordKind.history,
          HistoryData(
            type: 'Test or scan',
            date: '2023-03-01',
            datePrecision: 'month',
            told: 'MRI was clear',
          ),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(tester, '/profile/records/history');
    expect(find.text('Around March 2023 · MRI was clear'), findsOneWidget);
    await tapIn(tester, find.text('Test or scan'));

    await _type(tester, 'Result', 'Fine');
    await tapIn(tester, find.byKey(const Key('back:Health history')));
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tapIn(tester, find.text('Keep editing'));
    expect(find.text('Leave without saving?'), findsNothing);

    await tapIn(tester, find.byKey(const Key('back:Health history')));
    await tapIn(tester, find.text('Discard'));
    expect(find.text('1 saved'), findsOneWidget); // back on the list
    expect(server.calls('PUT', '/records/h1'), isEmpty);
  });

  testWidgets('delete a health-history entry after confirming', (tester) async {
    setWindow(tester, 400);
    final server = FakeServer(
      rows: [
        row(
          'h1',
          RecordKind.history,
          HistoryData(
            type: 'Procedure or surgery',
            date: '2021-01-01',
            datePrecision: 'year',
          ),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(tester, '/profile/records/history');
    await tapIn(tester, find.text('Procedure or surgery'));

    await tapIn(tester, find.text('Delete entry'));
    expect(find.text('Delete this entry?'), findsOneWidget);
    expect(
      find.text(
        "It will be removed from your records and your report. This can't be undone.",
      ),
      findsOneWidget,
    );
    await tapAndWait(tester, find.text('Delete'));
    expect(server.calls('DELETE', '/records/h1'), hasLength(1));
    expect(find.text('Entry deleted.'), findsOneWidget);
    expect(find.text('No health history yet.'), findsOneWidget);
  });

  testWidgets('a new record opened from a day starts on that day', (
    tester,
  ) async {
    setWindow(tester, 400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform());
    await pumpRouted(tester, '/profile/records/medicines/new?date=2025-02-03');
    expect(find.text('Add a name'), findsOneWidget);
    await _type(tester, 'Name', 'Physio');
    // The day she came from is already the start date: its page lets her go on.
    await _toPage(tester, 'When did you start?');
    expect(find.text('Continue'), findsOneWidget);
    await _toPage(tester, 'Anything to add?');
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('urgent words in a record show the 999 / 111 line', (
    tester,
  ) async {
    setWindow(tester, 400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform());
    await pumpRouted(tester, '/profile/records/history/new?date=2025-02-03');
    await tapIn(tester, find.text('Told to me by a doctor'));
    await _toPage(tester, 'What did they tell you?');
    expect(find.textContaining('999'), findsNothing);
    await _type(
      tester,
      'What I was told',
      "bleeding won't stop and I'm soaking a pad every hour",
    );
    expect(find.textContaining('999'), findsOneWidget);
  });

  testWidgets(
    'a record opened from Evidence shows the same detail and goes back to Evidence',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'a1',
            RecordKind.appointment,
            AppointmentData(date: '2025-02-03', who: 'Dr Patel', seenBy: 'GP'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(
        tester,
        '/timeline/record/appointments/a1?from=Evidence',
      );
      expect(find.text('Appointment'), findsWidgets);
      expect(find.byKey(const Key('back:Evidence')), findsOneWidget);
      expect(find.text('Who you saw'), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('back:Evidence')));
      expect(find.text('STUB timeline'), findsOneWidget);
    },
  );

  testWidgets('a crafted "from" is not shown as the back label', (
    tester,
  ) async {
    setWindow(tester, 400);
    final server = FakeServer(
      rows: [
        row(
          'a1',
          RecordKind.appointment,
          AppointmentData(date: '2025-02-03', who: 'X'),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(
      tester,
      '/timeline/record/appointments/a1?from=Click%20here',
    );
    expect(find.byKey(const Key('back:Click here')), findsNothing);
    expect(find.byKey(const Key('back:Records')), findsOneWidget);
  });

  testWidgets('a record that is gone says so', (tester) async {
    setWindow(tester, 400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform());
    await pumpRouted(tester, '/profile/records/appointments/zzz');
    expect(find.text("This entry isn't here any more."), findsOneWidget);
  });

  testWidgets('list and detail render at 320 wide', (tester) async {
    setWindow(tester, 320, 3000);
    final server = FakeServer(
      rows: [
        row(
          'a1',
          RecordKind.appointment,
          AppointmentData(
            date: '2025-02-03',
            who: 'Gynaecology clinic at the hospital',
          ),
        ),
      ],
    );
    await setUpProfileApp(tester, server, FakePlatform());
    await pumpRouted(tester, '/profile/records/appointments');
    expect(tester.takeException(), isNull);
    await tapIn(tester, find.text('Gynaecology clinic at the hospital'));
    await tapIn(tester, find.text('Exact day'));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a form\'s date: "Around" and back to "Exact day" brings the day back, and leaving asks nothing',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'a1',
            RecordKind.appointment,
            AppointmentData(date: '2025-02-03', who: 'Dr Patel'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/appointments');
      await tapIn(tester, find.text('Dr Patel'));

      final day = formatRecordDate('2025-02-03');
      final pill = find.byKey(const ValueKey('record-date-pill'));
      Finder inPill(String words) =>
          find.descendant(of: pill, matching: find.text(words));
      expect(inPill(day), findsOneWidget);
      expect(find.text('No changes to save'), findsOneWidget);

      // "Around" keeps her month, and the year and the months open under the pill.
      await tapIn(tester, find.text('Around'));
      expect(inPill('Around February 2025'), findsOneWidget);
      expect(find.text('Feb'), findsOneWidget);
      expect(find.text('No changes to save'), findsNothing);

      // Back to "Exact day": the day she had is there again, with nothing open under it. (It was thrown
      // away: the line said "Choose a day", and leaving asked about a date she had only looked at.)
      await tapIn(tester, find.text('Exact day'));
      expect(inPill(day), findsOneWidget);
      expect(find.text('Choose a day'), findsNothing);
      expect(find.text('Feb'), findsNothing);
      expect(find.text('No changes to save'), findsOneWidget);

      // And "Around" again brings back what she had there.
      await tapIn(tester, find.text('Around'));
      await tapIn(tester, find.text('2024').first);
      expect(inPill('Around February 2024'), findsOneWidget);
      await tapIn(tester, find.text('Exact day'));
      expect(inPill(day), findsOneWidget);
      await tapIn(tester, find.text('Around'));
      expect(inPill('Around February 2024'), findsOneWidget);
      await tapIn(tester, find.text('Exact day'));
      expect(find.text('No changes to save'), findsOneWidget);

      await tapIn(tester, find.byKey(const Key('back:Appointments')));
      expect(find.text('Leave without saving?'), findsNothing);
      expect(server.calls('PUT', '/records/a1'), isEmpty);
    },
  );

  testWidgets(
    'a form\'s date is one pill in every state: a tap opens what it asks about, and closes it',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines');
      await tapIn(tester, find.text('Add a treatment'));
      await _type(tester, 'Name', 'Naproxen');
      await _toPage(tester, 'When did you start?');

      final pill = find.byKey(const ValueKey('record-date-pill'));
      Finder inPill(String words) =>
          find.descendant(of: pill, matching: find.text(words));
      // Nothing chosen yet: the pill says so. A tap on it opens the days, as "Exact day" does.
      expect(inPill('Not set yet'), findsOneWidget);
      expect(find.text('Jump to a year'), findsNothing);
      await tapIn(tester, pill);
      expect(inPill('Choose a day'), findsOneWidget);
      expect(find.text('Jump to a year'), findsOneWidget);
      // A second tap closes them.
      await tapIn(tester, pill);
      expect(find.text('Jump to a year'), findsNothing);
      expect(inPill('Choose a day'), findsOneWidget);

      // "Around": the same pill, with the year and the months under it. A tap closes those too.
      await tapIn(tester, find.text('Around'));
      expect(inPill('Choose a year'), findsOneWidget);
      expect(find.text('Month, if you know it'), findsOneWidget);
      await tapIn(tester, find.text('2025').first);
      expect(inPill('Around 2025'), findsOneWidget);
      await tapIn(tester, pill);
      expect(find.text('Month, if you know it'), findsNothing);
      expect(inPill('Around 2025'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a treatment\'s stop date: "Still using" is not a button, and the years start where the treatment did',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'm1',
            RecordKind.medicine,
            MedicineData(name: 'Naproxen', started: '2025-04-01'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines/m1');
      expect(
        find.text('Still using'),
        findsNWidgets(2),
      ); // the line and its chip
      expect(find.text('No changes to save'), findsOneWidget);

      // A tap on the line that says "Still using" changes nothing. (It chose "Exact day" for her: her
      // answer changed without a word.)
      await tapIn(tester, find.byKey(const ValueKey('record-date-pill')).last);
      expect(find.text('Still using'), findsNWidgets(2));
      expect(find.text('Jump to a year'), findsNothing);
      expect(find.text('No changes to save'), findsOneWidget);

      // "Exact day" opens the days. The years offered start with the one it started in: in an earlier
      // year every day was greyed out, without a word why.
      await tapIn(tester, find.text('Exact day').last);
      expect(find.text('Jump to a year'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
      expect(find.text('2024'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a form\'s date: leaving "Around March 2020" for "Exact day" opens the days on March 2020',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'h1',
            RecordKind.history,
            HistoryData(
              type: 'Procedure or surgery',
              date: '2020-03-01',
              datePrecision: 'month',
            ),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/history');
      await tapIn(tester, find.text('Procedure or surgery'));
      final pill = find.byKey(const ValueKey('record-date-pill'));
      expect(
        find.descendant(of: pill, matching: find.text('Around March 2020')),
        findsOneWidget,
      );

      // The days open where her approximate date was, not on this month.
      await tapIn(tester, find.text('Exact day'));
      expect(find.text('Jump to a year'), findsOneWidget);
      expect(find.text('March 2020'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a form\'s date: the days come into view when they open under the pinned button',
    (tester) async {
      setWindow(tester, 400, 900);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/records/medicines');
      await tapIn(tester, find.text('Add a treatment'));
      await _type(tester, 'Name', 'Naproxen');
      await _toPage(tester, 'When did you start?');

      // The date's line at the very end of what shows, as far as the page lets it go: on a phone the
      // days then opened under the pinned button, where nothing seemed to have happened.
      final pill = find.byKey(const ValueKey('record-date-pill')).first;
      await Scrollable.ensureVisible(tester.element(pill), alignment: 1);
      await tester.pumpAndSettle();
      await tester.tap(pill);
      await tester.pumpAndSettle();
      expect(find.text('Jump to a year'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(DayChooser)).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.text('Add when you started')).dy,
        ),
      );
      // And the line she tapped is still on the page, over the days.
      expect(tester.getTopLeft(pill).dy, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );
}
