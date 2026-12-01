import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/period/cycle_ring.dart';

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
      expect(find.byType(CycleRing), findsNothing);
      expect(find.text('Profile'), findsOneWidget); // back label
      await tester.runAsync(() async {
        await tester.tap(find.text('Turn on the period tracker'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('This tool is off'), findsNothing);
      expect(find.byType(CycleRing), findsOneWidget);
    },
  );

  testWidgets('never asked and no period days: off', (tester) async {
    await setUpTimeline(tester, records: const Buckets());
    await pumpTimeline(tester, Routes.periodTracker);
    expect(find.text('This tool is off'), findsOneWidget);
  });

  testWidgets(
    'on: her day from her own log, the ring in textbook words, no predictions',
    (tester) async {
      // Seed: last period 18–23 Sep, today 24 Sep → 6 days since it started; on the ring that is day 7.
      await setUpTimeline(tester);
      await _setTool(tester, true);
      await pumpTimeline(tester, Routes.periodTracker, width: 320);
      expect(tester.takeException(), isNull);
      expect(
        find.text('6 days since your last period started'),
        findsOneWidget,
      );
      final ring = tester.widget<CycleRing>(find.byType(CycleRing));
      expect(ring.day, 7);
      expect(ring.hasMarker, isTrue);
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
      // Never a prediction, never "fertile", never "you are ovulating", never regular/irregular.
      for (final w in [
        'fertile',
        'ovulating',
        'Next period',
        'expected',
        'irregular',
        'Regular',
      ]) {
        expect(find.textContaining(w), findsNothing, reason: w);
      }
      expect(
        find.text(
          'This shows the days you logged. It doesn’t predict your next period.',
        ),
        findsOneWidget,
      );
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
}

Future<void> pumpInRing(WidgetTester tester, int day, bool bleedingToday) =>
    pumpInApp(
      tester,
      SingleChildScrollView(
        child: CycleRing(day: day, bleedingToday: bleedingToday),
      ),
    );
