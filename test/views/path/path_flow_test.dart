// The first conversation, her path and the board of everything she tracks (22 Dec 2026).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/path_chat_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/pages/onboarding/chat_screen.dart';
import 'package:zeebahealth/views/pages/path/path_screen.dart';
import 'package:zeebahealth/views/pages/path/tracking_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  setUp(() => PathChatBloc.pace = Duration.zero);
  tearDown(disposeTestStorage);

  Future<void> start(WidgetTester tester, Size size) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await setUpTestApp(preview: true);
      await locator<RecordsBloc>().load('preview-sam');
    });
  }

  Future<void> routed(WidgetTester tester) async {
    loadTestStrings();
    GoRoute page(String path, String name, Widget child) => GoRoute(
      path: path,
      name: name,
      builder: (_, _) => Scaffold(body: child),
    );
    final router = GoRouter(
      initialLocation: Routes.onboardingChat,
      routes: [
        page(
          Routes.onboardingChat,
          RouteNames.onboardingChat,
          const OnboardingChatScreen(),
        ),
        page(
          Routes.onboardingPath,
          RouteNames.onboardingPath,
          const PathScreen(reveal: true),
        ),
        page(Routes.today, RouteNames.today, const Text('today')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: mainProviders,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: key);
  }

  Future<void> type(WidgetTester tester, String words) async {
    await tester.enterText(find.byKey(const ValueKey('chat-text')), words);
    await tester.pump();
    await tap(tester, 'chat-send');
  }

  for (final size in const [Size(393, 852), Size(375, 667), Size(320, 568)]) {
    testWidgets(
      'the conversation at ${size.width.toInt()}: chosen and typed answers, then her path',
      (tester) async {
        await start(tester, size);
        await routed(tester);
        await type(tester, 'I’m Ana');
        expect(find.text('Nice to meet you, Ana.'), findsOneWidget);
        await tap(tester, 'option-yes');
        await type(tester, 'they are irregular');
        // Typed: tiredness is matched, so the next question is about when.
        await type(tester, 'I am exhausted all the time');
        expect(
          find.text('When do you notice feeling tired most?'),
          findsOneWidget,
        );
        await tap(tester, 'option-before');
        await tap(tester, 'option-pain');
        await tap(tester, 'option-bloating');
        await tap(tester, 'chat-send');
        await tap(tester, 'option-long_hours');
        await tap(tester, 'option-3_4');
        await tap(tester, 'option-not_sure');
        await tester.runAsync(() async {
          await tester.tap(find.byKey(const ValueKey('option-no')));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(PathScreen), findsOneWidget);
        final path = locator<PathBloc>();
        expect(path.plan.main, PathFocus.tired);
        expect(path.plan.beforePeriod, contains(PathFocus.tired));
        expect(path.tracks, containsAll(['tired', 'bloating', 'drinks']));
        // Every part of the page is laid out without running over.
        await tester.dragUntilVisible(
          find.byKey(const ValueKey('path-tracking')),
          find.byType(Scrollable).first,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('path-go')));
        await tester.pumpAndSettle();
        expect(find.text('today'), findsOneWidget);
      },
    );
  }

  testWidgets('her last period goes on the record with all its days', (
    tester,
  ) async {
    await start(tester, const Size(393, 852));
    await routed(tester);
    await type(tester, 'Ana');
    for (final o in ['yes', '4_5', 'timing', 'none']) {
      await tap(tester, 'option-$o');
    }
    if (find.byKey(const ValueKey('option-home')).evaluate().isEmpty) {
      await tap(tester, 'chat-send');
    }
    await tap(tester, 'option-home');
    await tap(tester, 'option-none');
    await type(tester, '2 January');
    expect(find.text('How many days did it last?'), findsOneWidget);
    await type(tester, 'blue');
    expect(find.textContaining('Try “5 days”'), findsOneWidget);
    await tap(tester, 'option-5');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('option-no')));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final year = todayKey().substring(0, 4);
    final days = [
      for (final r in locator<RecordsBloc>().records.periodDay)
        if (r.data.date.startsWith('$year-01'))
          '${r.data.date.substring(8)} ${r.data.status}',
    ]..sort();
    expect(days, [
      '02 started',
      '03 ongoing',
      '04 ongoing',
      '05 ongoing',
      '06 ongoing',
    ]);
  });

  testWidgets('a tap on an answer asks that question again', (tester) async {
    await start(tester, const Size(393, 852));
    await routed(tester);
    await type(tester, 'Ana');
    await tap(tester, 'option-stopped');
    // No periods: other choices for what bothers her.
    expect(find.byKey(const ValueKey('option-flushes')), findsOneWidget);
    await tester.tap(find.text('They’ve stopped'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('option-on_off')), findsOneWidget);
    await tap(tester, 'option-yes');
    await tap(tester, 'option-4_5');
    expect(find.byKey(const ValueKey('option-heavy')), findsOneWidget);
  });

  testWidgets('words that need help now bring up the fixed 999 / 111 line', (
    tester,
  ) async {
    await start(tester, const Size(393, 852));
    await routed(tester);
    await type(tester, 'Ana');
    await type(tester, 'I want to kill myself');
    expect(find.byKey(const ValueKey('chat-urgent')), findsOneWidget);
  });

  for (final width in const [393.0, 320.0]) {
    testWidgets('the board at ${width.toInt()}: add her own, stop one', (
      tester,
    ) async {
      await start(tester, Size(width, 852));
      loadTestStrings();
      await pumpInApp(tester, const TrackingScreen());
      final path = locator<PathBloc>();
      expect(find.byKey(const ValueKey('board-tired')), findsOneWidget);
      await tap(tester, 'track-add');
      await tester.enterText(find.byType(TextField).last, 'Sore knees');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('track-own-add')));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(path.tracks, contains('own:Sore knees'));
      await tap(tester, 'board-own:Sore knees');
      // Nothing answered yet, then one day: its dot is there.
      expect(find.byKey(const ValueKey('track-year')), findsNothing);
      expect(find.textContaining('No answers yet'), findsOneWidget);
      await tester.runAsync(() async {
        path.setDay(todayKey(), {'own:Sore knees': 2});
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.tap(find.bySemanticsLabel('Close').last);
      await tester.pumpAndSettle();
      await tap(tester, 'board-own:Sore knees');
      expect(find.byKey(const ValueKey('track-year')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('track-stop')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('track-stop')));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(path.tracks, isNot(contains('own:Sore knees')));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('what the app already asks is not added a second time', (
    tester,
  ) async {
    await start(tester, const Size(393, 852));
    loadTestStrings();
    await pumpInApp(tester, const TrackingScreen());
    final path = locator<PathBloc>();
    final before = path.tracks.length;
    await tap(tester, 'track-add');
    for (final name in ['PAIN', ' tiredness ']) {
      await tester.enterText(find.byType(TextField).last, name);
      await tester.pumpAndSettle();
      expect(find.text('You already track ${name.trim()}'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('track-own-add')));
      await tester.pumpAndSettle();
    }
    expect(path.tracks.length, before);
  });

  testWidgets('a question to the app is answered, and asked again', (
    tester,
  ) async {
    await start(tester, const Size(393, 852));
    await routed(tester);
    await type(tester, 'Ana');
    await tap(tester, 'option-stopped');
    await type(tester, 'what is the weather like?');
    expect(find.textContaining('I can’t answer questions'), findsOneWidget);
    expect(find.byKey(const ValueKey('option-flushes')), findsOneWidget);
    await type(tester, 'I am bleeding a little');
    expect(find.textContaining('something to see a GP about'), findsOneWidget);
  });

  testWidgets('what she answers is kept, and is gone after signing out', (
    tester,
  ) async {
    await start(tester, const Size(393, 852));
    final path = locator<PathBloc>();
    await tester.runAsync(() async {
      path
        ..addTrack('stress')
        ..setDay('2026-09-24', {'stress': 2, 'tired': 3});
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(path.day('2026-09-24'), {'stress': 2, 'tired': 3});
    expect(path.latest('stress'), (date: '2026-09-24', level: 2));
    await tester.runAsync(() async {
      path.setDay('2026-09-24', {'stress': null});
      await path.clear();
    });
    expect(path.has, isFalse);
    expect(path.tracks, isEmpty);
  });
}
