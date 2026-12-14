// The dashboard tiles (lib/views/components/dashboards/dash_tiles.dart): each shows its numbers when there is
// something to count, and draws nothing at all when there is not.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/views/components/dashboards/dash_tiles.dart';
import 'package:zeebahealth/views/components/dashboards/sample_dashboards.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

const _rows = [
  DashRow('Lower tummy centre', 38, 15),
  DashRow('Lower back', 13, 1),
  DashRow('Legs', 10, 3),
];

Widget _page(List<Widget> tiles) => SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in tiles) ...[t, const SizedBox(height: 12)],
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
    testWidgets('every tile shows its numbers, with no overflow at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(
        tester,
        _page(const [
          WeekLinesTile(week: sampleWeek),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PairColumnsTile(
                  title: 'Days with pain',
                  before: 15,
                  now: 42,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: PairColumnsTile(
                  title: 'Days of bleeding',
                  before: 19,
                  now: 19,
                ),
              ),
            ],
          ),
          PainRingTile(bands: sampleBands, when: 'Last 12 weeks'),
          PainRingTile(bands: [0, 4, 0], sideLegend: true, diameter: 120),
          ZoneMixTile(rows: _rows),
          PairedBarsTile(title: 'What pain stopped, by entries', rows: _rows),
        ]),
      );

      // The 7-day lines: the highest number as the headline, the change as a plain count.
      expect(find.text('Pain over time'), findsOneWidget);
      expect(find.textContaining('/10 highest'), findsOneWidget);
      expect(find.text('▲ 3 higher than the 7 days before'), findsOneWidget);
      expect(find.text('Last 7 days'), findsOneWidget);
      expect(find.text('7 days before'), findsOneWidget);

      // Paired columns: both numbers inside the columns, the change in days in the pill.
      expect(find.text('15'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('↑ 27 days'), findsOneWidget);
      expect(find.text('no change'), findsOneWidget);
      expect(find.text('12 wks before'), findsNWidgets(2));

      // The ring: the total in the middle and each strength with its days. A strength with no days is left out.
      expect(find.text('57'), findsOneWidget);
      expect(find.text('26 days'), findsOneWidget);
      expect(find.text('Pain 7 to 10'), findsOneWidget);
      expect(find.text('Pain 4 to 6'), findsNWidgets(2));
      expect(find.text('4 days'), findsOneWidget);
      expect(find.text('day with pain'), findsNothing);

      // Body areas: the entries in each stretch at the end of its bar.
      expect(find.text('Where the pain was'), findsOneWidget);
      expect(find.text('61'), findsOneWidget);
      expect(find.text('19'), findsNWidgets(3));
      expect(find.text('What pain stopped, by entries'), findsOneWidget);

      // Counts only: no percentage anywhere.
      expect(find.textContaining('%'), findsNothing);
    });
  }

  testWidgets('with nothing to count, a tile draws nothing at all', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(
      tester,
      _page(const [
        WeekLinesTile(
          week: DashWeek(
            dates: ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
            now: [null, null, null, null, null, null, null],
            before: [4, null, null, null, null, null, null],
          ),
        ),
        PairColumnsTile(title: 'Days with pain', before: 0, now: 0),
        PairColumnsTile(
          title: 'Days of bleeding',
          before: 6,
          now: 0,
          showBefore: false,
        ),
        PainRingTile(bands: [0, 0, 0]),
        ZoneMixTile(rows: []),
        PairedBarsTile(title: 'What pain stopped, by entries', rows: []),
      ]),
    );
    expect(find.byType(DashTile), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets(
    'a record that began inside the last 12 weeks shows no "before" column and no change',
    (tester) async {
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(
        tester,
        _page(const [
          PairColumnsTile(
            title: 'Days with pain',
            before: 0,
            now: 9,
            showBefore: false,
          ),
          PairedBarsTile(
            title: 'What pain stopped, by entries',
            rows: _rows,
            showBefore: false,
          ),
        ]),
      );
      expect(find.text('9'), findsOneWidget);
      expect(find.text('Last 12 wks'), findsOneWidget);
      expect(find.text('12 wks before'), findsNothing);
      expect(find.text('12 weeks before'), findsNothing);
      expect(find.textContaining('↑'), findsNothing);
    },
  );
}
