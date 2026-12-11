import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/pages/timeline/charts_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'timeline_harness.dart';

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 6000);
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
}
