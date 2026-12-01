import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/guide/tour_overlay.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// Four marked targets with a button underneath, and the overlay on top (as in MainShell's Stack).
class _Page extends StatelessWidget {
  const _Page({required this.onTap});
  final VoidCallback onTap;

  Widget _box(TourTarget t, double top, double left) => Positioned(
    top: top,
    left: left,
    child: TourTargetBox(
      target: t,
      child: SizedBox(width: 80, height: 40, child: Text(t.name)),
    ),
  );

  @override
  Widget build(BuildContext context) => MediaQuery(
    // Reduce Motion: the spotlight jumps and the ring does not loop, so the test can settle.
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const SizedBox.expand(),
        _box(TourTarget.avatar, 20, 16),
        _box(TourTarget.checkin, 120, 16),
        _box(TourTarget.tabEvidence, 520, 120),
        _box(TourTarget.tabDoctor, 520, 220),
        Positioned(
          top: 300,
          left: 200,
          child: GestureDetector(
            onTap: onTap,
            child: const SizedBox(width: 120, height: 60, child: Text('Under')),
          ),
        ),
        const TourOverlay(),
      ],
    ),
  );
}

/// Runs [fn] on the real clock (it writes the phone's memory, which the fake test clock never finishes), then
/// lets the screen settle.
Future<void> act(WidgetTester tester, void Function() fn) async {
  await tester.runAsync(() async {
    fn();
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });
  await tester.pumpAndSettle();
}

Future<void> tapReal(WidgetTester tester, String text) =>
    act(tester, () => tester.tap(find.text(text)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets('no tour: draws nothing and taps reach the screen underneath', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp());
    var taps = 0;
    await pumpInApp(tester, _Page(onTap: () => taps++));
    expect(find.text('Skip tour'), findsNothing);
    await tester.tap(find.text('Under'));
    expect(taps, 1);
  });

  testWidgets(
    'shows each step\'s words, advances, and Done ends and remembers it',
    (tester) async {
      await tester.runAsync(() => setUpTestApp());
      var taps = 0;
      await pumpInApp(tester, _Page(onTap: () => taps++));
      final tour = locator<TourBloc>();
      expect(tour.wanted, isTrue);
      await act(tester, tour.start);

      expect(find.text('Start here. Slide or tap a number.'), findsOneWidget);
      expect(find.text('Skip tour'), findsOneWidget);
      expect(find.bySemanticsLabel('Step 1 of 4'), findsOneWidget);

      // While the tour runs the dim takes every touch (RN), so nothing underneath is pressed by mistake.
      await tester.tap(find.text('Under'), warnIfMissed: false);
      expect(taps, 0);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Your entries turn into charts here.'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Your report for the doctor is here.'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Your profile and settings are here.'), findsOneWidget);
      expect(
        find.text('Skip tour'),
        findsNothing,
        reason: 'the last step has only Done',
      );

      await tapReal(tester, 'Done');
      expect(tour.step, isNull);
      expect(find.text('Done'), findsNothing);
      expect(tour.seen, isTrue);

      await tester.tap(find.text('Under'));
      expect(taps, 1);
    },
  );

  testWidgets(
    'Skip tour ends it at once; replay starts again from the first step',
    (tester) async {
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(tester, _Page(onTap: () {}));
      final tour = locator<TourBloc>();
      await act(tester, tour.start);
      await tapReal(tester, 'Skip tour');
      expect(tour.step, isNull);
      expect(find.text('Skip tour'), findsNothing);

      tour.replay();
      expect(tour.wanted, isTrue);
      await act(tester, tour.start);
      expect(find.text('Start here. Slide or tap a number.'), findsOneWidget);
    },
  );

  testWidgets('a step whose target is not on screen is skipped', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(
          disableAnimations: true,
          size: Size(800, 600),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 40,
              left: 16,
              child: TourTargetBox(
                target: TourTarget.avatar,
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
            const TourOverlay(),
          ],
        ),
      ),
    );
    await tester.runAsync(() async {
      locator<TourBloc>().start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('Your profile and settings are here.'), findsOneWidget);
  });
}
