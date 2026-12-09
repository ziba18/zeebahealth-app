// Integration: Today. The one-tap pain number, a typed note with the follow-up questions and the body map, the
// noted card and save, Add bleeding, the first-run tour, the first milestone, and the chat being off.
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/config.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/capture/body_map.dart';

import 'support/app.dart';

/// [launchApp] with the app in the foreground and, unless [tourSeen] is false, no tour. The headless test binding starts with no lifecycle state reported
/// as resumed, so the privacy cover (which hides the app in the app switcher) would sit over every screen.
Future<GoRouter> _launch(
  WidgetTester tester,
  FakeServer server, {
  bool tourSeen = true,
}) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  final router = await launchApp(tester, server, tourSeen: tourSeen);
  // launchApp saves "tour seen" after TourBloc has already read it, so end the tour here too.
  if (tourSeen && locator<TourBloc>().touring) {
    await tester.runAsync(() async => locator<TourBloc>().end());
    await settle(tester);
  }
  return router;
}

/// Scrolls [finder] to the middle of the screen (clear of the header and the tab bar), taps it and settles.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  expect(finder, findsWidgets, reason: 'nothing to tap: $finder');
  final target = finder.first;
  if (Scrollable.maybeOf(tester.element(target)) != null) {
    Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  }
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(target);
  await settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

/// The middle cell of a body-map region, as a fraction of the picture (0–1 across, 0–1 down).
Offset _centreOf(String name, String view) {
  final ids = bodyRegions
      .where((r) => r.name == name && r.view == view)
      .map((r) => r.id)
      .toSet();
  final cells = <(int, int)>[];
  for (var y = 0; y < bodyGrid.length; y++) {
    for (var x = 0; x < bodyGrid[y].length; x++) {
      if (ids.contains(bodyGrid[y].codeUnitAt(x) - 48)) cells.add((x, y));
    }
  }
  final (cx, cy) = cells[cells.length ~/ 2];
  return Offset((cx + 0.5) / gridW, (cy + 0.5) / gridH);
}

/// Taps [name] on the body map shown on screen.
Future<void> _tapBodyPart(WidgetTester tester, String name, String view) async {
  final map = find.byType(BodyMap);
  await tester.ensureVisible(map);
  await tester.pump(const Duration(milliseconds: 100));
  final box = tester.getRect(map);
  final f = _centreOf(name, view);
  await tester.tapAt(
    box.topLeft + Offset(f.dx * box.width, f.dy * box.width / bodyAspect),
  );
  await settle(tester);
}

/// If the first-record milestone card is up, closes it with "Carry on".
Future<void> _carryOnIfMilestone(WidgetTester tester) async {
  await settle(tester);
  if (find.text('Carry on').evaluate().isNotEmpty) {
    await _tapText(tester, 'Carry on');
  }
}

void main() {
  initIntegration();

  flow('first run: one tap on a number is a full entry', (tester) async {
    final server = FakeServer.onboarded();
    final router = await _launch(tester, server);
    await expectPath(tester, router, Routes.today);
    expect(
      find.text('Let’s start your record. One number is enough.'),
      findsOneWidget,
    );
    expect(find.text('How’s your pain right now?'), findsOneWidget);
    expect(find.text('Choose a number first'), findsOneWidget);

    await _tap(tester, find.text('6').last);
    expect(find.text('Save 6/10 to my record'), findsOneWidget);
    await _tapText(tester, 'Save 6/10 to my record');

    final row = server.records.single;
    expect(row['kind'], 'symptom');
    final data = row['data'] as Map;
    expect(data['worst'], 6);
    expect(data['words'], '');
    expect(data['source'], 'quick');
    expect(data['date'], todayKey());
    expect(find.text('Pain 6/10 is on your record.'), findsOneWidget);
    expect(find.text('Done for today'), findsOneWidget);
    expectNoErrors(tester, 'quick log');
  });

  flow(
    'typed note → follow-up questions with the body map → noted card → saved verbatim',
    (tester) async {
      final server = FakeServer.onboarded();
      final router = await _launch(tester, server);
      await expectPath(tester, router, Routes.today);

      await _tapText(tester, 'Write a note instead');
      expect(locator<CaptureBloc>().open, isTrue);
      const words = 'Sharp stabbing pain, 7 out of 10, since Tuesday';
      await tester.enterText(find.byType(EditableText).last, words);
      await settle(tester);
      await _tapText(tester, 'Continue');

      // Only what's missing is asked: where (body map), when, and what it stopped.
      expect(find.text('Where do you feel it?'), findsOneWidget);
      expect(
        find.text(
          'Why I’m asking: doctors usually ask this, so it helps to have it ready.',
        ),
        findsOneWidget,
      );
      await _tapBodyPart(tester, 'Lower tummy', 'front');
      await _tapBodyPart(tester, 'Lower back', 'back');
      expect(find.textContaining('Lower tummy'), findsWidgets);
      await _tapText(tester, 'Continue');

      expect(
        find.text(
          'Is it only around your period, at other times too, or all the time?',
        ),
        findsOneWidget,
      );
      await _tapText(tester, 'All the time');

      expect(
        find.text('Did it stop you doing anything today?'),
        findsOneWidget,
      );
      await _tapText(tester, 'Broken sleep');
      await _tapText(tester, 'Continue');

      expect(find.text('Here’s what I noted.'), findsOneWidget);
      expect(find.text('7/10 at worst'), findsOneWidget);
      expect(find.text('Since Tuesday'), findsOneWidget);
      await _tapText(tester, 'Looks right, save');

      final data = (server.records.single['data'] as Map)
          .cast<String, dynamic>();
      expect(server.records.single['kind'], 'symptom');
      expect(data['words'], words);
      expect(data['zones'], ['Lower tummy', 'Lower back']);
      expect(data['worst'], 7);
      expect(data['when'], 'All the time');
      expect(data['impacts'], ['Broken sleep']);
      expect(data['source'], 'typed');
      expect(locator<CaptureBloc>().open, isFalse);
      expect(
        find.textContaining('ready for your doctor'),
        findsOneWidget,
        reason: 'the saved toast',
      );

      // The first entry earns the first milestone (after the sheet is gone).
      await settle(tester, frames: 20);
      expect(find.text('It’s already on your report'), findsOneWidget);
      await _tapText(tester, 'Carry on');
      expect(find.text('It’s already on your report'), findsNothing);

      // Her note is now on Today as a chip that opens it.
      final chip = find.bySemanticsLabel(RegExp(r'^Note 7/10'));
      expect(chip, findsOneWidget);
      await _tap(tester, chip);
      await expectPath(tester, router, '/timeline/entry/r1');
      expect(
        find.text('“Sharp stabbing pain, 7 out of 10, since Tuesday”'),
        findsOneWidget,
      );
      expectNoErrors(tester, 'typed note');
    },
  );

  flow('closing a note with unsaved words asks first; Discard saves nothing', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    await _launch(tester, server);
    await _tapText(tester, 'Write a note instead');
    await tester.enterText(find.byType(EditableText).last, 'Tired');
    await settle(tester);
    await _tap(tester, find.bySemanticsLabel('Close').last);
    expect(find.text('Keep this note?'), findsOneWidget);
    await _tapText(tester, 'Discard');
    expect(locator<CaptureBloc>().open, isFalse);
    expect(server.records, isEmpty);
  });

  flow('urgent words show the 999 / 111 line before anything is saved', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    await _launch(tester, server);
    await _tapText(tester, 'Write a note instead');
    // Today's footer already names 999; the urgent line adds another.
    final before = find.textContaining('999').evaluate().length;
    await tester.enterText(
      find.byType(EditableText).last,
      "My bleeding won't stop and I'm soaking a pad every hour",
    );
    await settle(tester);
    expect(find.textContaining('999').evaluate().length, greaterThan(before));
    expect(server.records, isEmpty);
  });

  flow('no connection: the note is kept on the phone and says so', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    await _launch(tester, server);
    server.offline = true;
    await _tap(tester, find.text('4').last);
    await _tapText(tester, 'Save 4/10 to my record');
    expect(
      find.text('Saved on this phone. It will send when you’re online.'),
      findsOneWidget,
    );
    expect(locator<DataManager>().outbox.read(), hasLength(1));
  });

  flow('Bleeding on Today opens Add bleeding and saves one period day', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    await _launch(tester, server);
    await _tap(tester, find.bySemanticsLabel('Note bleeding'));
    expect(find.text('Add bleeding'), findsWidgets);
    await _tapText(tester, 'Started today');
    await _tapText(tester, 'Heavy');
    await _tapText(tester, 'Save');
    final row = server.records.single;
    expect(row['kind'], 'period_day');
    expect((row['data'] as Map)['status'], 'started');
    expect((row['data'] as Map)['flow'], 'Heavy');
    expect((row['data'] as Map)['date'], todayKey());
    expect(find.text('Saved. Bleeding logged for today.'), findsOneWidget);
    expectNoErrors(tester, 'bleeding');
  });

  flow(
    'first-run tour: walks Today, Evidence, Charts, Doctor and Profile, then never again',
    (tester) async {
      final router = await _launch(
        tester,
        FakeServer.onboarded(),
        tourSeen: false,
      );
      await settle(tester, frames: 20);
      expect(find.text('Skip tour'), findsOneWidget);
      expect(find.text(tourSteps.first.title), findsOneWidget);
      // Every screen the tour opened. (A step with nothing to point at, such as the report on an empty account,
      // is passed over, so the number of cards is not fixed.)
      final opened = <String>{};
      for (var i = 0; i < tourSteps.length; i++) {
        opened.add(router.routerDelegate.currentConfiguration.uri.path);
        if (find.text('Next').evaluate().isEmpty) break;
        await _tapText(tester, 'Next');
        await settle(tester, frames: 20);
      }
      expect(opened, {'/today', '/timeline', '/charts', '/doctor', '/profile'});
      expect(find.text(tourSteps.last.title), findsOneWidget);
      await _tapText(tester, 'Done');
      await settle(tester, frames: 10);
      expect(find.text('Skip tour'), findsNothing);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/today');
      expect(locator<TourBloc>().seen, isTrue);
      expect(locator<DataManager>().pref(tourPrefKey), isNotNull);
      expectNoErrors(tester, 'tour');
    },
  );

  flow('first-run tour can be skipped', (tester) async {
    await _launch(tester, FakeServer.onboarded(), tourSeen: false);
    await settle(tester, frames: 20);
    await _tapText(tester, 'Skip tour');
    expect(find.text('Skip tour'), findsNothing);
    expect(locator<TourBloc>().seen, isTrue);
  });

  flow('the tab bar moves between Today, Evidence and Doctor', (tester) async {
    final router = await _launch(tester, FakeServer.onboarded());
    await _tap(tester, find.bySemanticsLabel('Records'));
    await expectPath(tester, router, Routes.timeline);
    await _tap(tester, find.bySemanticsLabel('Report'));
    await expectPath(tester, router, Routes.doctor);
    await _tap(tester, find.bySemanticsLabel('Home'));
    await expectPath(tester, router, Routes.today);
    expectNoErrors(tester, 'tabs');
  });

  flow('chat is off in launch builds: no entry on Today, its URL goes back', (
    tester,
  ) async {
    final router = await _launch(tester, FakeServer.onboarded());
    if (chatEnabled) {
      markTestSkipped('built with CHAT_ENABLED: the chat is on');
      return;
    }
    expect(find.text('Talk it through instead'), findsNothing);
    router.go(Routes.chat);
    await settle(tester);
    await expectPath(tester, router, Routes.today);
    await _carryOnIfMilestone(tester);
    expectNoErrors(tester, 'chat off');
  });
}
