// Boots the whole app for an integration test: the real router (with its sign-in redirects), shell, tab bar,
// overlays and every page, on temporary storage and the in-memory [FakeServer]. Animations are off (Reduce
// Motion) so steps settle quickly; Wren's idle movement still runs, so steps use [settle], never pumpAndSettle.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/path_chat_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/material_app_child.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/styles/app_theme.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../test/support/app_harness.dart';
import '../../test/support/fakes.dart';
import '../../test/views/auth/auth_harness.dart' show quietAuthSideEffects;
import 'fake_server.dart';

export 'package:flutter_test/flutter_test.dart';
export 'package:material_ui/material_ui.dart';

export 'fake_server.dart';

/// Call first in every integration test file's main().
void initIntegration() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async {
    dismissToast();
    await disposeTestStorage();
  });
}

/// Daily reminders the app asked to schedule during the test (on, time). Nothing reaches the OS.
final reminderSyncs = <(bool, String)>[];

/// A typical phone (iPhone 14/15/16).
const phoneSize = Size(390, 844);

/// Starts the app on [server]. [signedIn]: a saved session exists (the splash restores it), otherwise she starts
/// signed out on the welcome screen. [tourSeen]: Wren's first-visit tour on Today is already done.
Future<GoRouter> launchApp(
  WidgetTester tester,
  FakeServer server, {
  bool signedIn = true,
  bool tourSeen = true,
  Size size = phoneSize,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  reminderSyncs.clear();
  await tester.runAsync(() async {
    await setUpTestApp(adapter: server.adapter);
    await quietAuthSideEffects();
    final dm = locator<DataManager>();
    if (tourSeen) await dm.setPref(tourPrefKey, '1');
    if (!signedIn) await dm.tokens.clear();
    // No real notification scheduling (on a phone that would raise the system permission prompt mid-test).
    locator.unregister<PathChatBloc>();
    locator.registerFactoryParam<PathChatBloc, bool, void>(
      (edit, _) => PathChatBloc(
        locator(),
        locator<UserBloc>(),
        locator<RecordsBloc>(),
        locator<PeriodToolBloc>(),
        locator<PathBloc>(),
        edit: edit,
        sync: (on, at) async => reminderSyncs.add((on, at)),
      ),
    );
    locator.registerSingleton<GoRouterProvider>(
      GoRouterProvider(locator<UserBloc>()),
    );
    await locator<UserBloc>().init();
  });
  await tester.runAsync(preloadTestStrings);
  loadTestStrings();
  final router = locator<GoRouterProvider>().router;
  await tester.pumpWidget(
    MultiProvider(
      providers: mainProviders,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: router,
        builder: (context, child) => MaterialAppChild(child: child!),
      ),
    ),
  );
  await settle(tester);
  return router;
}

/// Lets the fake server answer (real async) and the UI catch up. Bounded, so Wren's idle loop can't hang it.
Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

/// Scrolls [finder] into view, taps it and settles.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  expect(finder, findsWidgets, reason: 'nothing to tap: $finder');
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder.first, warnIfMissed: false);
  await settle(tester);
}

/// Taps the widget showing exactly [text].
Future<void> tapText(WidgetTester tester, String text) =>
    tapOn(tester, find.text(text));

/// Types [text] into the [index]th text field on screen.
Future<void> typeInto(WidgetTester tester, int index, String text) async {
  final field = find.byType(TextField).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 100));
}

/// The path the router is showing.
String currentPath(GoRouter router) =>
    router.routerDelegate.currentConfiguration.last.matchedLocation;

/// Waits (up to [timeout]) until the router shows [path]; fails with where it is otherwise.
Future<void> expectPath(
  WidgetTester tester,
  GoRouter router,
  String path, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final end = DateTime.now().add(timeout);
  while (currentPath(router) != path && DateTime.now().isBefore(end)) {
    await settle(tester, frames: 3);
  }
  expect(currentPath(router), path);
}

/// Fails on any uncaught Flutter error so far (an exception, an overflow, a semantics assertion).
void expectNoErrors(WidgetTester tester, [String where = '']) {
  final e = tester.takeException();
  expect(e, isNull, reason: '$where threw: $e');
}

/// One user flow. Semantics are on, as with VoiceOver/TalkBack, so semantics assertions fail the test too.
void flow(String description, Future<void> Function(WidgetTester) body) =>
    testWidgets(description, body, semanticsEnabled: true);
