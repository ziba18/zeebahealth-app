// The one Wren that travels between screens: she is drawn at her size on each screen, and during a change of
// screen there is one Wren in flight between the two places.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

void main() {
  testWidgets(
    'wrenHero draws Wren at its size, and she flies to the next screen',
    (tester) async {
      Widget page(double size, Alignment at) => Scaffold(
        body: Align(
          alignment: at,
          child: wrenHero(
            size: size,
            wren: Wren(size: size, decorative: true, animated: false),
          ),
        ),
      );
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: nav, home: page(132, Alignment.center)),
      );
      await tester.pump();
      expect(find.byType(Wren), findsOneWidget);
      expect(tester.getSize(find.byType(Hero)), const Size(132, 132));
      expect(tester.getSize(find.byType(Wren)).width, greaterThan(60));

      nav.currentState!.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => page(92, Alignment.topLeft)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Mid-flight: the travelling Wren is between the two sizes and away from both resting places.
      final flying = tester.getRect(find.byType(Wren).last);
      expect(flying.width, inInclusiveRange(40, 132));
      expect(flying.top, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.byType(Wren), findsOneWidget);
      expect(tester.getSize(find.byType(Hero)), const Size(92, 92));
      expect(tester.getTopLeft(find.byType(Hero)), Offset.zero);
    },
  );

  // The app's own case: the opening screen is REPLACED by the tabs (go_router `go`), and Today sits inside the
  // tabs' own navigator. The flight has to survive both.
  testWidgets('she flies from a replaced screen into a page inside the tabs', (
    tester,
  ) async {
    Widget wren(double size) => wrenHero(
      size: size,
      wren: Wren(size: size, decorative: true, animated: false),
    );
    final router = AppRouter(
      initialLocation: Routes.splash,
      routes: [
        GoRoute(
          path: Routes.splash,
          name: RouteNames.splash,
          pageBuilder: (_, s) => CustomTransitionPage(
            key: s.pageKey,
            child: Scaffold(body: Center(child: wren(132))),
            transitionsBuilder: (_, a, _, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.today,
                  name: RouteNames.today,
                  pageBuilder: (_, s) => MaterialPage(
                    key: s.pageKey,
                    child: Scaffold(
                      body: Align(
                        alignment: Alignment.topLeft,
                        child: wren(92),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Hero)), const Size(132, 132));

    router.pushNamed(RouteNames.today);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final sizes = [
      for (final e in find.byType(Wren).evaluate())
        tester.getRect(find.byWidget(e.widget)),
    ];
    // One of the Wrens on stage is between the two places: neither centred at 132 nor at the corner at 92.
    expect(
      sizes.any((r) => r.top > 1 && r.width < 131 && r.width > 50),
      isTrue,
      reason: 'no Wren in flight: $sizes',
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(Hero)), Offset.zero);
  });
}
