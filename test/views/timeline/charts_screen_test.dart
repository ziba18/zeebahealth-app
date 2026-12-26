import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/dashboards/dash_tiles.dart';
import 'package:zeebahealth/views/components/dashboards/my_record.dart';
import 'package:zeebahealth/views/pages/timeline/charts_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'timeline_harness.dart';

Future<void> _pump(WidgetTester tester, {double width = 390}) async {
  tester.view.physicalSize = Size(width, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpInApp(
    tester,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: const ChartsScreen(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  for (final width in const [390.0, 320.0]) {
    testWidgets('her week shows from one daily answer at ${width.toInt()}', (
      tester,
    ) async {
      await setUpTimeline(tester, records: Buckets());
      final path = locator<PathBloc>();
      await tester.runAsync(() async {
        await path.clear();
        path
          ..addTrack('tired')
          ..addTrack('hours');
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await _pump(tester, width: width);
      expect(find.byKey(const ValueKey('week-answers')), findsNothing);
      await tester.runAsync(() async {
        path.setDay('2026-09-24', {'tired': 2, 'hours': 2});
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('Your week'), findsOneWidget);
      expect(find.text('1 of 1 day'), findsOneWidget);
      expect(find.text('0 of 1 day'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'cycle history: her logged periods as bars, by the day each started, with no average or next date',
    (tester) async {
      // Seed: four logged periods, the newest 18–23 Sep 2026 (6 days).
      await setUpTimeline(tester);
      final semantics = tester.ensureSemantics();
      await _pump(tester);

      expect(find.text('Days in each period'), findsOneWidget);
      expect(find.text('From one start to the next'), findsOneWidget);
      // One row per period in the first card; the oldest has no "since", so the second has one fewer.
      final days = find.descendant(
        of: find.byKey(const ValueKey('chart-period-days')),
        // "From 18 Sep" rows, not the card's title "From one start to the next" (no longer in capitals).
        matching: find.textContaining(RegExp(r'From \d')),
      );
      final gaps = find.descendant(
        of: find.byKey(const ValueKey('chart-period-gaps')),
        // "From 18 Sep" rows, not the card's title "From one start to the next" (no longer in capitals).
        matching: find.textContaining(RegExp(r'From \d')),
      );
      // 4 weeks (28 Aug–24 Sep): only the period that started 18 Sep.
      expect(tester.widgetList(days), hasLength(1));
      expect(tester.widgetList(gaps), hasLength(1));
      // 12 weeks (3 Jul–24 Sep): 24 Jul, 21 Aug and 18 Sep. The charts follow the range.
      await tester.tap(find.text('12 weeks'));
      await tester.pumpAndSettle();
      expect(tester.widgetList(days), hasLength(3));
      expect(tester.widgetList(gaps), hasLength(3));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('chart-period-days')),
          matching: find.text('From 18 Sep'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'From 18 Sep: 6 days')),
        findsOneWidget,
      );
      for (final word in [
        'average',
        'Average',
        'regular',
        'next period',
        'expected',
      ]) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      semantics.dispose();
    },
  );

  testWidgets('bleeding and no pain number: one card about pain, not four', (
    tester,
  ) async {
    await setUpTimeline(tester);
    final records = locator<RecordsBloc>()..clearSampleData();
    await tester.runAsync(
      () => records.savePeriodDays([
        PeriodDayData(date: '2026-09-22', status: 'started', isStart: true),
      ]),
    );
    await _pump(tester);
    expect(find.byKey(const ValueKey('charts-no-pain')), findsOneWidget);
    // One count with nothing beside it is no chart: "Your year" says it.
    expect(find.text('Last 12 weeks'), findsNothing);
    expect(find.text('Log pain'), findsOneWidget);
    expect(find.text('No pain numbers in these dates.'), findsNothing);
    expect(find.text('Bleeding level, day by day'), findsOneWidget);
    expect(find.text('Pain level, month by month'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the period tracker off the cycle cards are not shown', (
    tester,
  ) async {
    await setUpTimeline(tester);
    await tester.runAsync(() async {
      locator<PeriodToolBloc>().set(false);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await _pump(tester);
    expect(find.text('Days in each period'), findsNothing);
    expect(find.text('From one start to the next'), findsNothing);
    // The rest of the page is unchanged.
    expect(find.textContaining('Counts of what you recorded'), findsOneWidget);
  });
  testWidgets(
    'Last 12 weeks block: four counts, the ring, body areas and what pain stopped, from her own records',
    (tester) async {
      // Seed: 18 days with pain from 8 Jul, first bleeding 26 Jun. Her record does not cover the whole 12 weeks
      // before (10 Apr to 2 Jul), so that side is left out: no grey column, no change pill, no zero.
      await setUpTimeline(tester);
      await _pump(tester);
      expect(find.text('Last 12 weeks'), findsWidgets);
      expect(find.text('3 Jul to 24 Sep'), findsOneWidget);
      expect(find.byType(PairColumnsTile), findsNWidgets(4));
      expect(find.text('Days with pain of 7 or more'), findsOneWidget);
      expect(find.text('Days of bleeding'), findsOneWidget);
      expect(find.text('Days pain stopped me'), findsOneWidget);
      expect(find.text('Last 12 wks'), findsNWidgets(4));
      expect(find.text('12 wks before'), findsNothing);
      expect(find.textContaining('↑'), findsNothing);
      expect(find.byType(PainRingTile), findsOneWidget);
      expect(find.text('days with pain'), findsOneWidget);
      expect(find.text('Where the pain was'), findsOneWidget);
      expect(find.text('What pain stopped, by entries'), findsOneWidget);
      // The chart that was already here stays.
      expect(find.text('Pain level, month by month'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Last 12 weeks block: with a record that covers the 12 weeks before, each count sits beside it',
    (tester) async {
      await setUpTimeline(tester);
      final rb = locator<RecordsBloc>();
      rb.records = sampleBucketsWithRecent();
      rb.notify();
      await _pump(tester);
      expect(
        find.text('3 Jul to 24 Sep, beside the 12 weeks before'),
        findsOneWidget,
      );
      expect(find.text('12 wks before'), findsNWidgets(4));
      // Days with pain: 33 in the 12 weeks before, 24 in the last 12. A count of days, never a percentage.
      expect(find.text('↓ 9 days'), findsOneWidget);
      expect(find.text('no change'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'My record block: length of the record, months as columns, stopped or not, appointments with their outcome',
    (tester) async {
      await setUpTimeline(tester);
      await _pump(tester);
      expect(find.text('My record'), findsOneWidget);
      expect(find.text('On record for'), findsOneWidget);
      expect(find.byType(MonthColumnsTile), findsOneWidget);
      expect(find.text('Days with pain, month by month'), findsOneWidget);
      expect(find.text('Month not finished'), findsOneWidget);
      expect(find.byType(SplitBarTile), findsOneWidget);
      expect(find.text('Stopped me'), findsOneWidget);
      expect(find.byType(AppointmentsTile), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Last 12 weeks block: nothing in the last 12 weeks, no block', (
    tester,
  ) async {
    await setUpTimeline(tester, records: const Buckets());
    await _pump(tester);
    expect(find.byType(DashTile), findsNothing);
    expect(find.text('Last 12 weeks'), findsNothing);
    expect(find.text('Where the pain was'), findsNothing);
  });

  final out = Platform.environment['CHART_PICTURE'];
  testWidgets('picture', skip: out == null, (tester) async {
    await tester.runAsync(() async {
      for (final family in [
        '.SF Pro Text',
        '.SF Pro Display',
        '.SF Pro Rounded',
        'Roboto',
      ]) {
        final loader = FontLoader(family)
          ..addFont(
            Future.value(
              ByteData.sublistView(
                File('/System/Library/Fonts/Supplemental/Arial.ttf')
                    .readAsBytesSync(),
              ),
            ),
          );
        await loader.load();
      }
    });
    await setUpTimeline(tester);
    await _pump(tester);
    tester.view.physicalSize = const Size(390, 2600);
    await tester.pump();
    await expectLater(
      find.byType(ChartsScreen),
      matchesGoldenFile('$out/charts_page.png'),
    );
  });

  testWidgets('the row of names goes down to each part of the page', (
    tester,
  ) async {
    await setUpTimeline(tester);
    await _pump(tester);
    expect(find.byKey(const ValueKey('charts-jumps')), findsOneWidget);
    final card = find.byKey(const ValueKey('year-card'));
    final before = tester.getTopLeft(card).dy;
    final chip = find.descendant(
      of: find.byKey(const ValueKey('charts-jumps')),
      matching: find.text('Your year'),
    );
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(card).dy;
    expect(after, lessThanOrEqualTo(before));
    expect(after, greaterThanOrEqualTo(0));
    // The switch over the dots.
    await tester.tap(
      find.descendant(of: card, matching: find.text('Bleeding')).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('with bleeding in the last'), findsOneWidget);
    // Something she tracks has its own dots.
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('year-what')),
        matching: find.text('Tiredness'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('days you answered'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
