// The log page on screen: one page for a day (pain, bleeding, a note), one Save, and no question about whether
// bleeding "started" or "ended".
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/log/log_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  late List<Map<String, dynamic>> posted;
  // The longer forms she asked for, each with the day the page was for.
  late List<(RecordKind, String)> more;

  Future<void> start(
    WidgetTester tester, [
    CaptureOptions options = const CaptureOptions(),
    List<Map<String, dynamic>> onServer = const [],
  ]) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(400 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    posted = [];
    more = [];
    await tester.runAsync(
      () => setUpTestApp(
        adapter: ScriptedAdapter((o) {
          if (o.method == 'POST' && o.path == '/records') {
            final body = (o.data as Map).cast<String, dynamic>();
            posted.add(body);
            return Reply(201, {
              'id': 'n${posted.length}',
              'kind': body['kind'],
              'data': body['data'],
              'created_at': 'now',
            });
          }
          return Reply(200, {'records': onServer, 'next_cursor': null});
        }),
      ),
    );
    await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
    // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
    await tester.runAsync(() async {
      locator<MilestonesBloc>();
      locator<TourBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await pumpInApp(
      tester,
      LogSheet(onMore: (kind, day) => more.add((kind, day))),
    );
    locator<CaptureBloc>().openCapture(options);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text(text).last);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> dataOf(Map<String, dynamic> body) =>
      (body['data'] as Map).cast<String, dynamic>();

  testWidgets(
    'one page for the day: pain, bleeding and a note, then one Save writes them all',
    (tester) async {
      await start(tester);
      // The title row is the day, with "Close" before it; the page's name is read out, not shown.
      expect(find.byKey(const ValueKey('log-day')), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      // A whole page, not a sheet over the page she was on: it starts at the top edge of the screen (a sheet
      // stops short of it and has a grabber first).
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('log-day'))).dy,
        lessThan(20),
      );
      expect(find.text('Log'), findsNothing);
      expect(find.text('Pain'), findsOneWidget);
      // No number until she chooses one.
      expect(find.text('Not recorded'), findsOneWidget);
      expect(find.text('Clear'), findsNothing);
      // The section's name and its first answer.
      expect(find.text('Bleeding'), findsNWidgets(2));
      expect(find.text('Spotting'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Something else'), findsOneWidget);
      // Save is off, and says what it is waiting for.
      expect(
        find.text('Choose a pain number, bleeding, or write a note.'),
        findsOneWidget,
      );
      // She is never asked whether bleeding started, is still going or ended.
      expect(find.text('What’s happening?'), findsNothing);
      expect(find.text('Still going'), findsNothing);
      expect(find.text('Ended'), findsNothing);
      // The follow-ups wait for an answer.
      expect(find.text('Where is it?'), findsNothing);
      expect(find.text('What it stopped'), findsNothing);
      expect(find.text('How heavy? · Optional'), findsNothing);

      await tapPainNumber(tester, 6);
      expect(find.text('6/10'), findsOneWidget);
      expect(find.text('Not recorded'), findsNothing);
      expect(find.text('Clear'), findsOneWidget);
      // Two rows under the number, each closed until she taps it.
      expect(find.text('Where is it?'), findsOneWidget);
      expect(find.text('What it stopped'), findsOneWidget);
      expect(find.text('Did it stop you doing anything?'), findsNothing);
      await tester.tap(find.text('What it stopped'));
      await tester.pumpAndSettle();
      expect(find.text('Did it stop you doing anything?'), findsOneWidget);
      await tester.tap(find.text('Broken sleep'));
      await tester.pumpAndSettle();
      // Her answer shows on the row, so it reads when the row is closed again.
      expect(find.text('Broken sleep'), findsNWidgets(2));
      expect(
        find.text('Choose a pain number, bleeding, or write a note.'),
        findsNothing,
      );

      await tester.ensureVisible(find.text('Spotting'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spotting'));
      await tester.pumpAndSettle();
      // Spotting is not a flow.
      expect(find.text('How heavy? · Optional'), findsNothing);
      await tester.tap(find.text('Bleeding').last);
      await tester.pumpAndSettle();
      expect(find.text('How heavy? · Optional'), findsOneWidget);
      await tester.ensureVisible(find.text('Heavy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Heavy'));
      await tester.pumpAndSettle();

      await tapAndWait(tester, 'Save');

      expect(posted.map((p) => p['kind']), ['period_day', 'symptom']);
      final day = dataOf(posted.first);
      expect(day['date'], todayKey());
      expect(day['status'], 'started');
      expect(day['flow'], 'Heavy');
      final entry = dataOf(posted.last);
      expect(entry['worst'], 6);
      expect(entry['impacts'], ['Broken sleep']);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets('her words alone are a note', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(EditableText), 'Cramps all evening');
    await tester.pumpAndSettle();
    await tapAndWait(tester, 'Save');

    expect(posted.single['kind'], 'symptom');
    final data = dataOf(posted.single);
    expect(data['words'], 'Cramps all evening');
    expect(data['source'], 'typed');
    expect(data['date'], todayKey());
  });

  testWidgets(
    '"Something else" saves what she entered first, then hands over to the longer form',
    (tester) async {
      await start(tester);
      await tapPainNumber(tester, 4);
      await tapAndWait(tester, 'Appointment');

      expect(posted.single['kind'], 'symptom');
      expect(dataOf(posted.single)['worst'], 4);
      expect(more, [(RecordKind.appointment, todayKey())]);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets(
    '"Something else" with nothing entered just opens the longer form',
    (tester) async {
      await start(tester);
      await tapAndWait(tester, 'Medicine or treatment');

      expect(posted, isEmpty);
      expect(more, [(RecordKind.medicine, todayKey())]);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets('the longer form is handed the day the page was for', (
    tester,
  ) async {
    final yesterday = addDays(todayKey(), -1);
    await start(tester, CaptureOptions(date: yesterday));
    await tapAndWait(tester, 'Appointment');
    expect(more, [(RecordKind.appointment, yesterday)]);
  });

  testWidgets(
    '0 is "no pain": it does not ask where it is or what it stopped',
    (tester) async {
      await start(tester);
      await tapPainNumber(tester, 0);
      expect(find.text('0/10'), findsOneWidget);
      expect(find.text('Where is it?'), findsNothing);
      expect(find.text('What it stopped'), findsNothing);
      await tapAndWait(tester, 'Save');
      expect(dataOf(posted.single)['worst'], 0);
    },
  );

  testWidgets(
    'a day whose bleeding is already saved: Save says nothing is new, '
    'and taking the bleeding off says what Save will do',
    (tester) async {
      await start(tester, const CaptureOptions(), [
        {
          'id': 'p1',
          'kind': 'period_day',
          'data': {'date': todayKey(), 'status': 'started', 'flow': 'Light'},
          'created_at': 'now',
        },
      ]);
      expect(
        find.text('On your record for this day. Tap it to take it off.'),
        findsOneWidget,
      );
      // Not "Choose a pain number, bleeding…": bleeding is already chosen.
      expect(
        find.text('Choose a pain number, bleeding, or write a note.'),
        findsNothing,
      );
      expect(
        find.text(
          'Nothing new to save yet. Change the bleeding, or add a pain number or a note.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Bleeding').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bleeding').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Save will take the bleeding off this day.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('a day that is not today is named on the page', (tester) async {
    final yesterday = addDays(todayKey(), -1);
    await start(tester, CaptureOptions(date: yesterday));
    expect(find.text('Yesterday'), findsOneWidget);
    await tapPainNumber(tester, 3);
    await tapAndWait(tester, 'Save');
    expect(dataOf(posted.single)['date'], yesterday);
  });
}
