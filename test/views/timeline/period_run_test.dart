// The page for one period (a run of bleeding days in a row). It is a page of the log, as a saved entry's page
// is: the log's title row, one grey card, a white block with a row for each day, and the pinned "Done" pill.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';
import 'package:zeebahealth/views/components/log/log_parts.dart';

import '../../support/fakes.dart';
import 'timeline_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  Buckets three() => Buckets(
    periodDay: [
      periodDay('p1', '2026-09-18', status: 'started', flow: 'Heavy'),
      periodDay('p2', '2026-09-19', flow: 'Medium'),
      periodDay('p3', '2026-09-20'),
    ],
  );

  testWidgets('one grey card, a row for each day, and the pinned Done pill', (
    tester,
  ) async {
    await setUpTimeline(tester, records: three());
    await pumpTimeline(tester, Routes.period('2026-09-18'));
    await tester.pumpAndSettle();

    expect(find.text('Period'), findsWidgets);
    // The card is named by its days and ends in how many there are.
    expect(find.byType(LogCard), findsOneWidget);
    expect(find.text('18–20 Sep'), findsOneWidget);
    expect(find.text('3 days'), findsOneWidget);
    // A row a day, ending in how heavy she said it was; "Add" where she did not say.
    expect(find.byType(LogAskRow), findsNWidgets(3));
    expect(find.text('Fri 18 Sep'), findsOneWidget);
    expect(find.text('Sat 19 Sep'), findsOneWidget);
    expect(find.text('Sun 20 Sep'), findsOneWidget);
    expect(find.text('Heavy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    // The log pages' own pinned pill.
    expect(find.widgetWithText(BigPill, 'Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a day opens the log pages for that day', (tester) async {
    await setUpTimeline(tester, records: three());
    await pumpTimeline(tester, Routes.period('2026-09-18'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('period-day-2026-09-19')));
    await tester.pumpAndSettle();
    expect(locator<CaptureBloc>().open, isTrue);
    expect(locator<CaptureBloc>().options.date, '2026-09-19');
    // Straight to the question about that day's bleeding, not to the page that asks what to log.
    expect(locator<CaptureBloc>().options.start, LogStart.bleeding);
  });

  testWidgets('a spotting day says so, and old words stay under their day', (
    tester,
  ) async {
    await setUpTimeline(
      tester,
      records: Buckets(
        periodDay: [
          Rec<PeriodDayData>(
            id: 'p1',
            data: PeriodDayData(
              date: '2026-09-18',
              status: 'started',
              isStart: true,
              flow: 'Heavy',
              note: 'Clots all morning',
            ),
            createdAt: '2026-09-18T09:00:00.000Z',
          ),
          periodDay('p2', '2026-09-19', status: 'spotting'),
        ],
      ),
    );
    await pumpTimeline(tester, Routes.period('2026-09-18'));
    await tester.pumpAndSettle();

    expect(find.text('Spotting'), findsOneWidget);
    expect(find.text('“Clots all morning”'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
  });

  testWidgets('a day taken off stays on the page and says "No bleeding"', (
    tester,
  ) async {
    final rb = await setUpTimeline(tester, records: three());
    await pumpTimeline(tester, Routes.period('2026-09-18'));
    await tester.pumpAndSettle();
    expect(find.byType(LogAskRow), findsNWidgets(3));

    // The middle day's bleeding is taken off, as the log pages do it.
    rb.records = Buckets(
      periodDay: [
        periodDay('p1', '2026-09-18', status: 'started', flow: 'Heavy'),
        periodDay('p3', '2026-09-20'),
      ],
    );
    rb.notify();
    await tester.pumpAndSettle();

    // The page keeps its three days: the one taken off says so, and the card counts the two that are left.
    // (It used to shrink to "18 Sep · 1 day", and the other days looked lost.)
    expect(find.byType(LogAskRow), findsNWidgets(3));
    expect(find.text('Sat 19 Sep'), findsOneWidget);
    expect(find.text('No bleeding'), findsOneWidget);
    expect(find.text('18–20 Sep'), findsOneWidget);
    expect(find.text('2 of 3 days'), findsOneWidget);

    // The day the page was opened from is taken off too: still the same three rows.
    rb.records = Buckets(periodDay: [periodDay('p3', '2026-09-20')]);
    rb.notify();
    await tester.pumpAndSettle();
    expect(find.byType(LogAskRow), findsNWidgets(3));
    expect(find.text('No bleeding'), findsNWidgets(2));
    expect(find.text('1 of 3 days'), findsOneWidget);
    expect(find.byKey(const ValueKey('period-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Done goes back to Records', (tester) async {
    await setUpTimeline(tester, records: three());
    final router = await pumpTimeline(tester, Routes.timeline);
    await tester.pumpAndSettle();
    router.push(Routes.period('2026-09-18'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('period-card')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('period-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('period-card')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
