import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/guide/tour_overlay.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// A stand-in for the app: one "screen" at a time, chosen by [route], each holding the targets the real
/// screen holds, with the three tab targets always there (as the tab bar is). [without] leaves targets out.
class _App extends StatefulWidget {
  const _App({this.without = const {}});
  final Set<TourTarget> without;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  String route = Routes.today;
  final visits = <String>[];

  void go(String r) {
    visits.add(r);
    setState(() => route = r);
  }

  Widget _box(TourTarget t) => widget.without.contains(t)
      ? const SizedBox.shrink()
      : TourTargetBox(
          target: t,
          child: SizedBox(width: 120, height: 40, child: Text(t.name)),
        );

  @override
  Widget build(BuildContext context) {
    final here = [
      for (final s in tourSteps)
        if (tourRoute(s.screen) == route &&
            s.target != TourTarget.tabEvidence &&
            s.target != TourTarget.tabCharts &&
            s.target != TourTarget.tabDoctor)
          s.target,
    ];
    return MediaQuery(
      // Reduce Motion: the card does not fade, so the test can settle.
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              Text('screen $route'),
              for (final t in here) _box(t),
              const Spacer(),
              Row(
                children: [
                  _box(TourTarget.tabEvidence),
                  _box(TourTarget.tabCharts),
                  _box(TourTarget.tabDoctor),
                ],
              ),
            ],
          ),
          TourOverlay(
            nav: TourNav(path: () => route, go: go),
          ),
        ],
      ),
    );
  }
}

// These tests run the app in design-preview mode: there the tour bloc saves nothing to the phone's memory, so
// everything stays on the test clock (a storage write that starts on it never finishes). What the bloc remembers
// is covered in test/blocs/tour_bloc_test.dart.
Future<void> settleTour(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> begin(WidgetTester tester) async {
  locator<TourBloc>().start();
  await settleTour(tester);
}

Future<void> tapReal(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settleTour(tester);
}

// ignore: library_private_types_in_public_api
_AppState app(WidgetTester tester) => tester.state(find.byType(_App));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  test('every step names a screen the app has', () {
    expect(tourSteps, hasLength(12));
    expect(tourSteps.map((s) => s.screen).toSet(), TourScreen.values.toSet());
    expect(tourSteps.map((s) => s.target).toSet(), hasLength(12));
    expect(tourRoute(TourScreen.charts), Routes.charts);
    expect(tourRoute(TourScreen.evidence), Routes.timeline);
  });

  testWidgets('no tour: draws nothing', (tester) async {
    await tester.runAsync(() => setUpTestApp(preview: true));
    await pumpInApp(tester, const _App());
    expect(find.text('Skip tour'), findsNothing);
    expect(app(tester).visits, isEmpty);
  });

  testWidgets(
    'walks every screen in order, shows each step\'s words, and Done ends it on Today',
    (tester) async {
      await tester.runAsync(() => setUpTestApp(preview: true));
      await pumpInApp(tester, const _App());
      final tour = locator<TourBloc>();
      await begin(tester);

      final seenOn = <String>[];
      for (var i = 0; i < tourSteps.length; i++) {
        final step = tourSteps[i];
        expect(find.text(step.title), findsOneWidget, reason: 'step $i');
        expect(find.text(step.text), findsOneWidget, reason: 'step $i');
        expect(app(tester).route, tourRoute(step.screen), reason: 'step $i');
        // Wren's picture is on every card, in place of the stock icon, beside the title.
        expect(find.byType(Wren), findsOneWidget, reason: 'step $i');
        final wren = tester.getRect(find.byType(Wren));
        final title = tester.getRect(find.text(step.title));
        expect(wren.right, lessThanOrEqualTo(title.left), reason: 'step $i');
        expect((wren.center.dy - title.center.dy).abs(), lessThan(8));
        seenOn.add(app(tester).route);
        final last = i == tourSteps.length - 1;
        expect(find.text('Skip tour'), findsOneWidget);
        if (last) {
          await tapReal(tester, 'Done');
        } else {
          await tester.tap(find.text('Next'));
          await settleTour(tester);
        }
      }
      expect(seenOn.toSet(), {
        Routes.today,
        Routes.timeline,
        Routes.charts,
        Routes.doctor,
        Routes.profile,
      });

      expect(tour.touring, isFalse);
      expect(find.text('Done'), findsNothing);
      expect(find.byType(Wren), findsNothing);
      expect(app(tester).route, Routes.today, reason: 'finishing goes home');
    },
  );

  testWidgets(
    'Skip tour ends it at once and leaves her where she is; replay starts again',
    (tester) async {
      await tester.runAsync(() => setUpTestApp(preview: true));
      await pumpInApp(tester, const _App());
      final tour = locator<TourBloc>();
      await begin(tester);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await settleTour(tester);
      }
      expect(app(tester).route, Routes.timeline);
      await tapReal(tester, 'Skip tour');
      expect(tour.touring, isFalse);
      expect(find.text('Skip tour'), findsNothing);
      expect(find.byType(Wren), findsNothing);
      expect(app(tester).route, Routes.timeline);

      tour.replay();
      await begin(tester);
      expect(find.text(tourSteps.first.title), findsOneWidget);
      expect(app(tester).route, Routes.today);
    },
  );

  testWidgets('a step whose target is not on screen is passed over', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp(preview: true));
    // A new account has no report yet, so "Your report" has nothing to point at.
    await pumpInApp(tester, const _App(without: {TourTarget.doctorReport}));
    await begin(tester);
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.text('Next'));
      await settleTour(tester);
    }
    await settleTour(tester);
    expect(find.text('Your report'), findsNothing);
    expect(find.text('Share it your way'), findsOneWidget);
    expect(app(tester).route, Routes.doctor);
  });

  testWidgets('ending the tour from outside takes the card away', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp(preview: true));
    await pumpInApp(tester, const _App());
    final tour = locator<TourBloc>();
    await begin(tester);
    expect(find.text('Skip tour'), findsOneWidget);
    tour.end();
    await settleTour(tester);
    expect(find.text('Skip tour'), findsNothing);
  });
}
