import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/period_tracker_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/period/cycle_ring.dart';
import 'package:zeebahealth/views/components/period/cycle_wheel_tracker.dart';
import 'package:zeebahealth/views/components/period/period_tracker.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'timeline_harness.dart';

Future<void> _setTool(WidgetTester tester, bool on) =>
    tester.runAsync(() async {
      locator<PeriodToolBloc>().set(on);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'off: says so, offers to switch it on, and points to Bleeding on Today',
    (tester) async {
      await setUpTimeline(tester);
      await _setTool(tester, false);
      await pumpTimeline(tester, '${Routes.periodTracker}?from=Profile');
      expect(find.text('This tool is off'), findsOneWidget);
      expect(
        find.text(
          'Any bleeding can still go on your record without it: use Bleeding on Today.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CycleWheelTracker), findsNothing);
      expect(find.text('Profile'), findsOneWidget); // back label
      await tester.runAsync(() async {
        await tester.tap(find.text('Turn on the period tracker'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('This tool is off'), findsNothing);
      expect(find.byType(CycleWheelTracker), findsOneWidget);
    },
  );

  testWidgets('never asked and no period days: off', (tester) async {
    await setUpTimeline(tester, records: const Buckets());
    await pumpTimeline(tester, Routes.periodTracker);
    expect(find.text('This tool is off'), findsOneWidget);
  });

  testWidgets(
    'on: her day from her own log, the ring in textbook words, and no estimates',
    (tester) async {
      // Seed: last period 18–23 Sep, today 24 Sep → 6 days since it started; on the ring that is day 7.
      await setUpTimeline(tester);
      await _setTool(tester, true);
      await pumpTimeline(tester, Routes.periodTracker, width: 320);
      expect(tester.takeException(), isNull);
      expect(find.text('Day 7 since your last period started'), findsOneWidget);
      final wheel = tester.widget<CycleWheelTracker>(
        find.byType(CycleWheelTracker),
      );
      expect(wheel.data.today, 7);
      expect(wheel.data.totalDays, 28);
      // Red only on the days she logged: 18–23 Sep.
      expect(wheel.data.logged, {1, 2, 3, 4, 5, 6});
      expect(find.byType(CycleRing), findsNothing);
      expect(find.text('Day 7'), findsOneWidget);
      expect(find.text('Textbook: follicular'), findsOneWidget);
      expect(
        find.text(
          'In a textbook 28-day cycle, day 7 falls in the follicular phase.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'A textbook pattern, not a reading of your body. Real cycles differ. Don’t use it to plan or avoid pregnancy.',
        ),
        findsOneWidget,
      );
      // No predictions (owner, 12 Dec 2026): the seed has three even 28-day cycles, and still nothing is
      // estimated from them.
      expect(find.textContaining('estimated'), findsNothing);
      expect(find.text('Estimates'), findsNothing);
      expect(find.textContaining('Next period'), findsNothing);
      expect(
        find.textContaining('Don’t use it to plan or avoid pregnancy.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'This shows the days you logged. It doesn’t predict your next period.',
        ),
        findsOneWidget,
      );
      // Still never "fertile", never "you are ovulating", never regular/irregular, never a promise.
      for (final w in [
        'fertile',
        'ovulating',
        'expected',
        'irregular',
        'Regular',
        'will start',
      ]) {
        expect(find.textContaining(w), findsNothing, reason: w);
      }
    },
  );

  testWidgets('tapping days marks them; Save writes period_day records', (
    tester,
  ) async {
    final rb = await setUpTimeline(tester);
    await _setTool(tester, true);
    await pumpTimeline(tester, Routes.periodTracker);
    final before = rb.records.periodDay.length;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('day-2026-09-10')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('day-2026-09-10')));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 day. Not saved yet.'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(rb.records.periodDay.length, before + 1);
    expect(
      rb.records.periodDay.any(
        (r) => r.data.date == '2026-09-10' && r.data.status == 'started',
      ),
      isTrue,
    );
  });

  testWidgets('the wheel\'s button opens Add bleeding for the chosen day', (
    tester,
  ) async {
    await setUpTimeline(tester);
    await _setTool(tester, true);
    await pumpTimeline(tester, Routes.periodTracker);
    await tester.scrollUntilVisible(
      find.text('Day 7'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(CycleWheelTracker));
    expect(ctx.read<PeriodTrackerBloc>().sheetFor, isNull);
    await tester.tap(
      find.descendant(
        of: find.byType(CycleWheelTracker),
        matching: find.text('Add bleeding'),
      ),
    );
    await tester.pumpAndSettle();
    expect(ctx.read<PeriodTrackerBloc>().sheetFor, '2026-09-24');
  });

  testWidgets('more than 40 days since her last period: the still ring, which '
      'says it has no place for today', (tester) async {
    await setUpTimeline(
      tester,
      records: Buckets(periodDay: [periodDay('p1', '2026-08-01')]),
    );
    await _setTool(tester, true);
    await pumpTimeline(tester, Routes.periodTracker);
    expect(find.byType(CycleWheelTracker), findsNothing);
    expect(tester.widget<CycleRing>(find.byType(CycleRing)).hasMarker, isFalse);
  });

  group('cycle ring wording', () {
    testWidgets(
      'day ≤ 28 has a marker and the textbook line; past 28 there is no marker',
      (tester) async {
        await setUpTimeline(tester, records: const Buckets());
        await pumpInRing(tester, 14, false);
        expect(
          tester.widget<CycleRing>(find.byType(CycleRing)).hasMarker,
          isTrue,
        );
        expect(
          find.text(
            'In a textbook 28-day cycle, day 14 falls in the ovulation phase.',
          ),
          findsOneWidget,
        );

        await pumpInRing(tester, 3, false);
        expect(
          find.text('In a textbook 28-day cycle, day 3 falls in the period.'),
          findsOneWidget,
        );

        await pumpInRing(tester, 20, true);
        expect(
          find.text(
            'You logged bleeding today. In a textbook 28-day cycle, day 20 falls in the luteal phase.',
          ),
          findsOneWidget,
        );

        await pumpInRing(tester, 28, false);
        expect(
          tester.widget<CycleRing>(find.byType(CycleRing)).hasMarker,
          isTrue,
        );

        await pumpInRing(tester, 35, false);
        expect(
          tester.widget<CycleRing>(find.byType(CycleRing)).hasMarker,
          isFalse,
        );
        expect(
          find.text(
            'The ring covers a textbook 28 days, so it has no place for today. Longer gaps are common and worth showing your doctor.',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining('Don’t use it to plan or avoid pregnancy.'),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('no day after today is marked, in this month or the next', (
    tester,
  ) async {
    await setUpTimeline(tester);
    await _setTool(tester, true);
    final semantics = tester.ensureSemantics();
    await pumpTimeline(tester, Routes.periodTracker);
    expect(find.bySemanticsLabel(RegExp('estimated')), findsNothing);
    tester
        .element(find.byType(PeriodTracker))
        .read<PeriodTrackerBloc>()
        .shiftMonth(1);
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('estimated')), findsNothing);
    semantics.dispose();
  });
}

Future<void> pumpInRing(WidgetTester tester, int day, bool bleedingToday) =>
    pumpInApp(
      tester,
      SingleChildScrollView(
        child: CycleRing(day: day, bleedingToday: bleedingToday),
      ),
    );
