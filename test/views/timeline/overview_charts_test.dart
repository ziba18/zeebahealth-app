import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/views/components/timeline/overview_charts.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

const _today = '2026-12-07';

Rec<PeriodDayData> _p(String date, {String? status, String? flow}) => Rec(
  id: 'p$date',
  data: PeriodDayData(date: date, status: status, flow: flow),
  createdAt: '${date}T09:00:00Z',
);

Rec<SymptomData> _s(String date, num worst) => Rec(
  id: 's$date',
  data: SymptomData(date: date, words: 'pain', worst: worst, score: worst),
  createdAt: '${date}T10:00:00Z',
);

ChartsModel _charts({bool empty = false}) {
  final input = SummaryInput(
    symptoms: empty
        ? const []
        : [
            _s('2026-12-07', 8),
            _s('2026-12-06', 5),
            _s('2026-12-05', 2),
            _s('2026-12-02', 9),
            _s('2026-11-27', 6),
            _s('2026-11-26', 4),
            _s('2026-11-20', 7),
            _s('2026-11-12', 3),
          ],
    periodDays: empty
        ? const []
        : [
            _p('2026-11-12', status: 'spotting'),
            _p('2026-11-30', status: 'started', flow: 'Light'),
            _p('2026-12-01', status: 'ongoing', flow: 'Heavy'),
            _p('2026-12-02', status: 'ongoing', flow: 'Heavy'),
            _p('2026-12-03', status: 'ongoing', flow: 'Medium'),
            _p('2026-12-04', status: 'ongoing'),
            _p('2026-12-05', status: 'ended', flow: 'Light'),
          ],
    medicines: const [],
    history: const [],
    appointments: const [],
  );
  final m = buildPatterns(input, _today, PatternsRange.w4);
  return buildCharts(m, input.periodDays.map((r) => r.data));
}

Widget _page(ChartsModel c) => SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BleedingLineCard(c: c),
        const SizedBox(height: 12),
        PainBarsCard(c: c),
        const SizedBox(height: 12),
        PainPieCard(c: c),
      ],
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  for (final width in [390.0, 320.0]) {
    testWidgets(
      'the three charts say what they draw, with no overflow at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.runAsync(() => setUpTestApp());
        await pumpInApp(tester, _page(_charts()));

        expect(find.text('BLEEDING LEVEL, DAY BY DAY'), findsOneWidget);
        expect(
          find.text(
            'Heavy on 2 days, Medium on 1 day, Light on 2 days, Spotting on 1 day, no level given on 1 day.',
          ),
          findsOneWidget,
        );
        // The reference line is the middle of the app's scale; it is never called normal or standard.
        expect(find.text('Middle of the scale (Medium)'), findsOneWidget);
        expect(
          find.textContaining(RegExp('normal|standard', caseSensitive: false)),
          findsNothing,
        );

        expect(find.text('STRONGEST PAIN EACH WEEK'), findsOneWidget);
        expect(
          find.text(
            'Strongest pain number: 9 out of 10. A number on 4 of 4 weeks.',
          ),
          findsOneWidget,
        );

        expect(find.text('DAYS BY PAIN NUMBER'), findsOneWidget);
        expect(
          find.text('You gave a pain number on 8 of these 28 days.'),
          findsOneWidget,
        );
        expect(find.text('Pain 7–10'), findsOneWidget);
        // The days with no pain number have their own slice and row: 28 days, 8 with a number.
        expect(find.text('No number'), findsOneWidget);
        expect(find.text('20 days'), findsOneWidget);
        expect(find.text('3 days'), findsNWidgets(2)); // 7–10 and 4–6
        expect(find.text('2 days'), findsOneWidget); // 0–3

        // A screen reader gets the words, not the drawing.
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Days by pain number\. .*pain 7 to 10 on 3 days'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('nothing logged: each card says so in one line', (tester) async {
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(tester, _page(_charts(empty: true)));
    expect(find.text('No bleeding logged in these dates.'), findsOneWidget);
    expect(find.text('No pain numbers in these dates.'), findsNWidgets(2));
    expect(find.byType(CustomPaint).evaluate().length, lessThan(3));
  });

  // Not a check: writes a picture of the charts for a person to look at, when asked for with
  //   CHART_PICTURE=/some/folder flutter test test/views/timeline/overview_charts_test.dart
  final out = Platform.environment['CHART_PICTURE'];
  testWidgets('picture', skip: out == null, (tester) async {
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('.SF Pro Text', '/System/Library/Fonts/Supplemental/Arial.ttf'),
        ('.SF Pro Display', '/System/Library/Fonts/Supplemental/Arial.ttf'),
        ('Roboto', '/System/Library/Fonts/Supplemental/Arial.ttf'),
      ]) {
        final loader = FontLoader(family)
          ..addFont(
            Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
          );
        await loader.load();
      }
    });
    tester.view.physicalSize = const Size(390 * 2, 1000 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(
      tester,
      RepaintBoundary(
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: _page(_charts()),
        ),
      ),
    );
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('$out/charts.png'),
    );
  });
}
