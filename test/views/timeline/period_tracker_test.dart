import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/period_tracker_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/period/cycle_ring.dart';
import 'package:zeebahealth/views/components/period/cycle_strips.dart';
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
    'off: says so, offers to switch it on, and points to the + button',
    (tester) async {
      await setUpTimeline(tester);
      await _setTool(tester, false);
      await pumpTimeline(tester, '${Routes.periodTracker}?from=Profile');
      expect(find.text('This tool is off'), findsOneWidget);
      expect(
        find.text(
          'Any bleeding can still go on your record without it: use the + button.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CycleWheelTracker), findsNothing);
      expect(find.byKey(const Key('back:Profile')), findsOneWidget);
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
      // The wheel says the day once; the words under it are her last period.
      expect(find.text('Day 7 since your last period started'), findsNothing);
      expect(find.text('Last period: 18–23 Sep, 6 days.'), findsOneWidget);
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
          'The estimate comes from the days you log. Don’t use it to plan or avoid pregnancy.',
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

  testWidgets(
    'cycle by cycle: a strip for each logged cycle, the current one stopping at today',
    (tester) async {
      await setUpTimeline(tester);
      await _setTool(tester, true);
      await pumpTimeline(tester, Routes.periodTracker, width: 320);
      await tester.scrollUntilVisible(
        find.text('Cycle by cycle'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final strips = tester.widget<CycleStrips>(find.byType(CycleStrips));
      final now = strips.cycles.first;
      expect((now.start, now.end, now.length), ('2026-09-18', '2026-09-24', 7));
      expect(now.current, isTrue);
      expect(find.text('Since 18 Sep'), findsOneWidget);
      expect(find.text('Day 7 today'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('more than four cycles: the older ones wait behind Show all', (
    tester,
  ) async {
    await setUpTimeline(
      tester,
      records: Buckets(
        periodDay: [
          for (var i = 0; i < 6; i++)
            periodDay('p$i', addDays('2026-09-18', -28 * i)),
        ],
      ),
    );
    await _setTool(tester, true);
    await pumpTimeline(tester, Routes.periodTracker, width: 320);
    final oldest = find.byKey(ValueKey('cycle-${addDays('2026-09-18', -140)}'));
    await tester.scrollUntilVisible(
      find.text('Show all 6 cycles'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(oldest, findsNothing);
    await tester.tap(find.text('Show all 6 cycles'));
    await tester.pumpAndSettle();
    expect(oldest, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('how to use', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('How to use the period tracker'));
      await settle(tester);
    }

    // The card and its button must be on the screen whole, on a small phone too.
    void cardOnScreen(WidgetTester tester, String title, String button) {
      final screen =
          Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
      for (final t in [title, button]) {
        final r = tester.getRect(find.text(t));
        expect(
          screen.contains(r.topLeft) && screen.contains(r.bottomRight),
          isTrue,
          reason: '$title / $t at $r',
        );
      }
    }

    for (final (w, h) in [(390.0, 844.0), (375.0, 667.0), (320.0, 568.0)]) {
      testWidgets('four steps, each card whole on a ${w.toInt()} × '
          '${h.toInt()} screen', (tester) async {
        final semantics = tester.ensureSemantics();
        await setUpTimeline(tester);
        await _setTool(tester, true);
        await pumpTimeline(tester, Routes.periodTracker, width: w);
        tester.view.physicalSize = Size(w * 3, h * 3);
        await tester.pumpAndSettle();
        await open(tester);
        cardOnScreen(tester, 'Where you are today', 'Next');
        expect(find.text('Skip'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await settle(tester);
        cardOnScreen(tester, 'Log a day', 'Next');
        await tester.tap(find.text('Next'));
        await settle(tester);
        cardOnScreen(tester, 'Fill in past days', 'Next');
        await tester.tap(find.text('Next'));
        await settle(tester);
        cardOnScreen(tester, 'Each cycle, day by day', 'Done');
        await tester.tap(find.text('Done'));
        await settle(tester);
        expect(find.text('Each cycle, day by day'), findsNothing);
        expect(find.byType(CycleStrips), findsOneWidget); // still on the page
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }

    testWidgets('before her first period: only the two parts on screen', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await setUpTimeline(tester, records: const Buckets());
      await _setTool(tester, true);
      await pumpTimeline(tester, Routes.periodTracker);
      await open(tester);
      // No wheel yet: the one button under the words is "Log today".
      expect(find.text('Log a day'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(find.text('Fill in past days'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Back closes the guide and stays on the page', (tester) async {
      final semantics = tester.ensureSemantics();
      await setUpTimeline(tester);
      await _setTool(tester, true);
      await pumpTimeline(tester, Routes.periodTracker);
      await open(tester);
      expect(find.text('Where you are today'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Where you are today'), findsNothing);
      expect(find.byType(PeriodTracker), findsOneWidget);
      semantics.dispose();
    });

    // What it remembers is in test/blocs/period_guide_test.dart: a disk write on the test clock never finishes.
    testWidgets('plays by itself the first time the page is idle', (
      tester,
    ) async {
      await setUpTimeline(tester);
      await _setTool(tester, true);
      SharedEnv.isPreview = false; // in the design preview it never does
      addTearDown(() => SharedEnv.isPreview = true);
      await pumpTimeline(tester, Routes.periodTracker);
      expect(find.text('Skip'), findsNothing);
      SharedEnv.isPreview = true; // nothing is written to the disk from here
      await tester.pump(const Duration(milliseconds: 950));
      await settle(tester);
      expect(find.text('Where you are today'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await settle(tester);
      expect(find.text('Where you are today'), findsNothing);
    });
  });

  testWidgets(
    'a tap on a calendar day opens the log page for that day; nothing '
    'is marked or saved on the tracker itself',
    (tester) async {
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
      expect(find.text('Tap a day to open its log page.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('day-2026-09-10')));
      await tester.pumpAndSettle();
      // One way to log: no draft, no Save or Undo here.
      expect(find.textContaining('Not saved yet'), findsNothing);
      expect(find.text('Undo'), findsNothing);
      expect(rb.records.periodDay.length, before);
      expect(locator<CaptureBloc>().open, isTrue);
      expect(locator<CaptureBloc>().options.date, '2026-09-10');
    },
  );

  testWidgets('no wheel yet: one button, and it opens the log page for today', (
    tester,
  ) async {
    await setUpTimeline(tester, records: const Buckets());
    await _setTool(tester, true);
    await pumpTimeline(tester, Routes.periodTracker);
    expect(find.text('My period started today'), findsNothing);
    await tester.tap(find.text('Log today'));
    await tester.pumpAndSettle();
    expect(locator<CaptureBloc>().open, isTrue);
    expect(locator<CaptureBloc>().options.date, '2026-09-24');
  });

  testWidgets('the wheel\'s button opens the log page for the chosen day', (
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
        matching: find.text('Log this day'),
      ),
    );
    await tester.pumpAndSettle();
    // The tracker has no bleeding sheet of its own: the one log page opens, for that day.
    expect(ctx.read<PeriodTrackerBloc>().sheetFor, isNull);
    expect(locator<CaptureBloc>().open, isTrue);
    expect(locator<CaptureBloc>().options.date, '2026-09-24');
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
