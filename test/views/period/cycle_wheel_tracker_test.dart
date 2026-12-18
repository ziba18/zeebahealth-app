// The cycle wheel: day 1 is at 12 o'clock, only the ring scrubs (and never scrolls the page), and the button in
// the middle hands back the chosen day.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/views/components/period/cycle_wheel_tracker.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../timeline/timeline_harness.dart';

const _data = CycleWheelData(
  start: '2026-12-01',
  today: 12,
  logged: {1, 2, 3, 4, 5},
);

final _scroll = ScrollController();

Future<void> _pump(
  WidgetTester tester,
  CycleWheelData data, {
  ValueChanged<int>? onDayChanged,
  ValueChanged<String>? onLog,
  Key? boundary,
}) => pumpInApp(
  tester,
  Builder(
    builder: (context) => MediaQuery(
      // Today's marker breathes for ever; Reduce Motion stills it so the test can settle.
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: SingleChildScrollView(
        controller: _scroll,
        child: RepaintBoundary(
          key: boundary,
          child: Container(
            color: const Color(0xFFFFFFFF),
            // Taller than the screen, so the page could scroll if the wheel let a touch through.
            height: 1400,
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 40),
            child: SizedBox(
              width: 320,
              child: CycleWheelTracker(
                data: data,
                onDayChanged: onDayChanged,
                onLog: onLog,
              ),
            ),
          ),
        ),
      ),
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

  testWidgets('her logged days first, then the textbook pattern, nothing past '
      'day 28', (tester) async {
    await setUpTimeline(tester, records: const Buckets());
    loadTestStrings();
    const long = CycleWheelData(
      start: '2026-12-01',
      today: 32,
      logged: {1, 2, 3},
    );
    expect(long.totalDays, 32);
    expect(_data.totalDays, 28);
    expect(long.keyOf(32), '2027-01-01');
    expect(CycleWheelData.fits(40), isTrue);
    expect(CycleWheelData.fits(41), isFalse);
    expect(wheelBadge(3, long), 'Bleeding logged');
    // Day 4 is a textbook period day she did not log: it is not shown as hers.
    expect(wheelBadge(4, long), 'Textbook: period');
    expect(wheelBadge(14, long), 'Textbook: ovulation');
    expect(wheelBadge(28, long), 'Textbook: luteal');
    expect(wheelBadge(29, long), 'Past the textbook 28 days');
    expect(
      wheelLine(14, long),
      'In a textbook 28-day cycle, day 14 falls in the ovulation phase.',
    );
    expect(
      wheelLine(30, long),
      'The textbook pattern stops at day 28. Longer gaps are common and worth showing your doctor.',
    );
    expect(wheelLine(32, long), contains('it has no place for today'));
    // Never a forecast about her body.
    for (var d = 1; d <= 32; d++) {
      final words = '${wheelBadge(d, long)} ${wheelLine(d, long)}'
          .toLowerCase();
      for (final w in ['fertile', 'pregnan', 'ovulating', 'next period']) {
        expect(words.contains(w), isFalse, reason: '$w on day $d');
      }
    }
  });

  testWidgets('scrubbing the ring changes the day; the middle does not', (
    tester,
  ) async {
    await setUpTimeline(tester, records: const Buckets());
    final changes = <int>[];
    final logged = <String>[];
    await _pump(tester, _data, onDayChanged: changes.add, onLog: logged.add);
    expect(tester.takeException(), isNull);
    expect(find.text('Day 12'), findsOneWidget);
    expect(find.text('Today · ${formatDay('2026-12-12')}'), findsOneWidget);
    expect(find.text('Textbook: follicular'), findsOneWidget);
    expect(
      find.textContaining('Don’t use it to plan or avoid pregnancy.'),
      findsOneWidget,
    );

    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(CycleWheelTracker),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(box.size, const Size(320, 320));
    const radius = 320 / 2 - 18 / 2 - 14;
    // Just right of 12 o'clock is day 1; 3 o'clock is day 8 of 28.
    await tester.tapAt(box.center + const Offset(8, -radius));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Bleeding logged'), findsOneWidget);
    expect(
      find.text('In a textbook 28-day cycle, day 1 falls in the period.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Edit this day'));
    expect(logged, ['2026-12-01']);

    await tester.tapAt(box.center + const Offset(radius, 4));
    await tester.pumpAndSettle();
    expect(find.text('Day 8'), findsOneWidget);
    await tester.tap(find.text('Add bleeding'));
    expect(logged.last, '2026-12-08');

    // A drag down the side of the ring passes through each day in turn, and the page stays where it is.
    changes.clear();
    final gesture = await tester.startGesture(
      box.center + const Offset(radius, 4),
    );
    await gesture.moveTo(box.center + const Offset(radius * 0.7, radius * 0.7));
    // Just past 6 o'clock is day 15 of 28.
    await gesture.moveTo(box.center + const Offset(-4, radius));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Day 15'), findsOneWidget);
    expect(changes.last, 15);
    expect(_scroll.offset, 0);

    // Day 15 has not come yet (today is day 12): nothing to put on her record.
    logged.clear();
    await tester.tap(find.text('Add bleeding'));
    expect(logged, isEmpty);

    // A drag that starts in the middle is not a scrub: the page scrolls instead.
    changes.clear();
    await tester.dragFrom(
      box.center + const Offset(0, -30),
      const Offset(0, -80),
    );
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(_scroll.offset, greaterThan(0));
  });

  testWidgets(
    'everything she recorded: words for the day, chips for the cycle, '
    'one thing at a time',
    (tester) async {
      await setUpTimeline(tester, records: const Buckets());
      final data = CycleWheelData(
        start: '2026-12-01',
        today: 12,
        logged: const {1, 2, 3},
        logs: {
          1: DayLog()
            ..bleeding = true
            ..flow = 'Heavy'
            ..pain = 8,
          2: DayLog()..bleeding = true,
          3: DayLog()..spotting = true,
          12: DayLog()
            ..pain = 3
            ..tiredness = 6
            ..appointments.add('GP'),
        },
      );
      expect(wheelBadge(1, data), 'Heavy bleeding');
      expect(wheelBadge(2, data), 'Bleeding logged');
      expect(wheelBadge(3, data), 'Spotting logged');
      expect(data.bled(3), isFalse); // spotting is not part of the band
      await _pump(tester, data);
      expect(tester.takeException(), isNull);
      expect(find.text('Pain 3/10'), findsOneWidget);
      expect(find.text('Tiredness 6/10'), findsOneWidget);
      expect(find.text('Appointment: GP'), findsOneWidget);
      // Only what this cycle holds gets a chip.
      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('Notes'), findsNothing);
      await tester.tap(find.text('Pain'));
      await tester.pumpAndSettle();
      // Showing one thing on the ring never hides the rest of the day's record.
      expect(find.text('Tiredness 6/10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('picture for review', (tester) async {
    final out = Platform.environment['WHEEL_PNG'];
    if (out == null) return;
    await setUpTimeline(tester, records: const Buckets());
    final key = GlobalKey();
    await _pump(tester, _data, boundary: key);
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
