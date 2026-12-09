// What `pushNamed` does to the stack, by route name (AppRouter in lib/router/go_router.dart).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';

GoRoute _r(String path, String name) => GoRoute(
  path: path,
  name: name,
  builder: (_, _) => Text(name, textDirection: TextDirection.ltr),
);

Future<AppRouter> _pump(WidgetTester tester, String initial) async {
  final router = AppRouter(
    initialLocation: initial,
    routes: [
      _r(Routes.splash, RouteNames.splash),
      _r(Routes.welcome, RouteNames.welcome),
      _r(Routes.login, RouteNames.login),
      _r(Routes.register, RouteNames.register),
      _r(Routes.forgotPassword, RouteNames.forgotPassword),
      _r(Routes.onboardingName, RouteNames.onboardingName),
      _r(Routes.onboardingBasics, RouteNames.onboardingBasics),
      _r(Routes.today, RouteNames.today),
      _r(Routes.reminders, RouteNames.reminders),
      _r('/timeline/entry/:id', RouteNames.entry),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    WidgetsApp.router(routerConfig: router, color: const Color(0xFF000000)),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> _open(
  WidgetTester tester,
  AppRouter router,
  String name, {
  Map<String, String> path = const {},
  Map<String, dynamic> query = const {},
}) async {
  router.pushNamed(name, pathParameters: path, queryParameters: query);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a page goes on top, with a way back', (tester) async {
    final router = await _pump(tester, Routes.welcome);
    await _open(tester, router, RouteNames.login);
    await _open(tester, router, RouteNames.forgotPassword);
    expect(find.text(RouteNames.forgotPassword), findsOneWidget);
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text(RouteNames.login), findsOneWidget);
  });

  testWidgets('a root replaces the stack', (tester) async {
    final router = await _pump(tester, Routes.welcome);
    await _open(tester, router, RouteNames.login);
    await _open(tester, router, RouteNames.today);
    expect(find.text(RouteNames.today), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('sign in and sign up swap places', (tester) async {
    final router = await _pump(tester, Routes.welcome);
    await _open(tester, router, RouteNames.login);
    await _open(tester, router, RouteNames.register);
    await _open(tester, router, RouteNames.login);
    expect(find.text(RouteNames.login), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text(RouteNames.welcome), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('anything opened from the splash replaces it', (tester) async {
    final router = await _pump(tester, Routes.splash);
    await _open(tester, router, RouteNames.reminders);
    expect(find.text(RouteNames.reminders), findsOneWidget);
    expect(find.text(RouteNames.splash), findsNothing);
    expect(router.state.uri.path, Routes.reminders);
  });

  testWidgets(
    'the second onboarding step: on top after the first, a landing otherwise',
    (tester) async {
      final router = await _pump(tester, Routes.welcome);
      await _open(tester, router, RouteNames.login);
      await _open(tester, router, RouteNames.onboardingBasics);
      expect(router.canPop(), isFalse);

      await _open(tester, router, RouteNames.onboardingName);
      await _open(tester, router, RouteNames.onboardingBasics);
      expect(router.canPop(), isTrue);
    },
  );

  testWidgets('path and query values travel by name', (tester) async {
    final router = await _pump(tester, Routes.today);
    await _open(
      tester,
      router,
      RouteNames.entry,
      path: {'id': 'a b/c'},
      query: {'from': 'Today'},
    );
    expect(router.state.pathParameters['id'], 'a b/c');
    expect(router.state.uri.queryParameters['from'], 'Today');
    expect(router.canPop(), isTrue);
  });
}
