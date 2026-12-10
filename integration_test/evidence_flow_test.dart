// Integration: Evidence. Overview / Notes / Calendar, a note's detail (edit and delete reach the server), a
// bleeding day (edit and delete), a period's page, and the optional period tracker: switched on from
// Profile → Tools, reached from Evidence → Calendar, never on Today, and switched off again.
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';

import 'support/app.dart';

/// [launchApp] with the app in the foreground and no tour. The headless test binding doesn't report the app as
/// resumed, so the privacy cover would sit over every screen; and launchApp saves "tour seen" after TourBloc
/// has already read it.
Future<GoRouter> _launch(WidgetTester tester, FakeServer server) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  final router = await launchApp(tester, server);
  if (locator<TourBloc>().touring) {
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

/// Scrolls the page until [finder] is built (lists build lazily).
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await settle(tester, frames: 3);
  }
  expect(finder, findsWidgets);
}

const _words = 'It’s a dragging ache, like a weight low down.';

String _day(int ago) => addDays(todayKey(), -ago);

Map<String, dynamic> _row(String id, String kind, RecordData data, int ago) => {
  'id': id,
  'kind': kind,
  'data': data.toJson(),
  'created_at': '${_day(ago)}T09:00:00.000Z',
};

/// Eight days of notes (enough for charts) and a four-day period that started five days ago.
List<Map<String, dynamic>> _seed({bool periods = true}) => [
  _row(
    'n1',
    'symptom',
    SymptomData(
      date: _day(1),
      words: _words,
      worst: 7,
      score: 7,
      typical: 4,
      zones: const ['Lower tummy'],
      duration: 'Since Tuesday',
    ),
    1,
  ),
  for (var i = 2; i <= 8; i++)
    _row(
      'n$i',
      'symptom',
      SymptomData(date: _day(i), words: 'Cramps, day $i.', worst: 3, score: 3),
      i,
    ),
  if (periods)
    for (var i = 5; i >= 2; i--)
      _row(
        'p$i',
        'period_day',
        PeriodDayData(
          date: _day(i),
          status: i == 5 ? 'started' : 'ongoing',
          isStart: i == 5,
          flow: 'Medium',
          note: '',
        ),
        i,
      ),
];

void main() {
  initIntegration();

  flow(
    'Records: Day, Charts, Overview, Notes and Calendar each show her record',
    (tester) async {
      final router = await _launch(
        tester,
        FakeServer.onboarded(records: _seed()),
      );
      await _tap(tester, find.bySemanticsLabel('Records'));
      await expectPath(tester, router, Routes.timeline);

      // The day page is the default: one section per kind of entry, then the Charts tab for all charts.
      expect(find.text('Pain and symptoms'), findsOneWidget);
      expect(find.text('Appointments'), findsOneWidget);
      expectNoErrors(tester, 'day');
      await _tap(tester, find.bySemanticsLabel('Charts'));
      await expectPath(tester, router, Routes.charts);
      expectNoErrors(tester, 'charts tab');
      await _tap(tester, find.bySemanticsLabel('Records'));

      await _tapText(tester, 'Overview');
      expect(find.textContaining('of the last 28 days.'), findsOneWidget);
      await _tapText(tester, 'Last 12 weeks');
      expect(find.textContaining('of the last 84 days.'), findsOneWidget);
      expectNoErrors(tester, 'overview');

      await _tapText(tester, 'Notes');
      await _scrollTo(tester, find.textContaining('dragging ache'));
      expectNoErrors(tester, 'notes');

      await _tapText(tester, 'Calendar');
      expect(find.textContaining('Bleeding on 4 days.'), findsOneWidget);
      expect(find.text('Period tracker'), findsOneWidget);
      expectNoErrors(tester, 'calendar');
    },
  );

  flow('a note opens from Notes; editing a row and deleting reach the server', (
    tester,
  ) async {
    final server = FakeServer.onboarded(records: _seed());
    final router = await _launch(tester, server);
    await _tap(tester, find.bySemanticsLabel('Records'));
    await _tapText(tester, 'Notes');
    await _scrollTo(tester, find.textContaining('dragging ache'));
    await _tap(tester, find.textContaining('dragging ache'));
    await expectPath(tester, router, '/timeline/entry/n1');

    expect(find.text('“$_words”'), findsOneWidget);
    debugPrint(
      'TEXTS ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}',
    );
    expect(find.text('Lower tummy'), findsOneWidget);
    expect(find.text('4/10 usually · 7/10 at worst'), findsOneWidget);

    await _tapText(tester, 'Since Tuesday');
    await tester.enterText(find.byType(EditableText).last, 'Since Monday');
    await settle(tester);
    await _tapText(tester, 'Done');
    final put = server.sent('PUT', '/records/n1').single;
    expect(((put.body as Map)['data'] as Map)['duration'], 'Since Monday');
    expect(find.text('Since Monday'), findsOneWidget);

    await _tapText(tester, 'Delete entry');
    expect(find.text('Delete this note?'), findsOneWidget);
    await _tapText(tester, 'Delete');
    expect(server.sent('DELETE', '/records/n1'), hasLength(1));
    expect(server.records.where((r) => r['id'] == 'n1'), isEmpty);
    await expectPath(tester, router, Routes.timeline);
    expect(find.text('Note deleted.'), findsOneWidget);
    expectNoErrors(tester, 'entry detail');
  });

  flow('a bleeding day can be changed and deleted', (tester) async {
    final server = FakeServer.onboarded(records: _seed());
    final router = await _launch(tester, server);
    router.go('${Routes.bleedingDay(_day(3))}?from=Evidence');
    await settle(tester);
    expect(find.text('Bleeding'), findsWidgets);

    await _tapText(tester, 'Ended');
    await _tapText(tester, 'Save');
    final put = server.sent('PUT', '/records/p3').single;
    expect(((put.body as Map)['data'] as Map)['status'], 'ended');

    router.go('${Routes.bleedingDay(_day(3))}?from=Evidence');
    await settle(tester);
    await _tapText(tester, 'Delete entry');
    expect(find.text('Delete this bleeding entry?'), findsOneWidget);
    await _tapText(tester, 'Delete');
    expect(server.sent('DELETE', '/records/p3'), hasLength(1));
    expectNoErrors(tester, 'bleeding day');
  });

  flow('a period opens on its own page with its length', (tester) async {
    final router = await _launch(
      tester,
      FakeServer.onboarded(records: _seed()),
    );
    router.go('${Routes.period(_day(5))}?from=Evidence');
    await settle(tester);
    expect(find.textContaining('4 days'), findsWidgets);
    expectNoErrors(tester, 'period page');
  });

  flow(
    'period tracker: off by default without periods; on from Profile → Tools; reached from Calendar; off again',
    (tester) async {
      final server = FakeServer.onboarded(records: _seed(periods: false));
      final router = await _launch(tester, server);
      expect(locator<PeriodToolBloc>().isOn, isFalse);

      // Never on Today, and not on Calendar while off.
      expect(find.text('Period tracker'), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Records'));
      await _tapText(tester, 'Calendar');
      expect(find.text('Period tracker'), findsNothing);
      expect(find.text('Add bleeding'), findsWidgets);

      // Profile → Tools → Period tracker → switch it on.
      await _tap(tester, find.bySemanticsLabel('Profile and settings').first);
      await expectPath(tester, router, Routes.profile);
      expect(find.text('Tools'), findsWidgets);
      await _tapText(tester, 'Period tracker');
      await expectPath(tester, router, Routes.periodTracker);
      expect(find.text('This tool is off'), findsOneWidget);
      await _tapText(tester, 'Turn on the period tracker');
      expect(locator<PeriodToolBloc>().isOn, isTrue);
      expect(find.text('This tool is off'), findsNothing);
      expect(
        find.textContaining('Don’t use it to plan or avoid pregnancy.'),
        findsOneWidget,
      );

      // Mark today and save: one period_day record, the same kind "Add bleeding" writes.
      await _tap(tester, find.byKey(ValueKey('day-${todayKey()}')));
      expect(find.text('Add 1 day. Not saved yet.'), findsOneWidget);
      await _tapText(tester, 'Save');
      final saved = server.records.where((r) => r['kind'] == 'period_day');
      expect(saved, hasLength(1));
      expect((saved.single['data'] as Map)['date'], todayKey());

      // Evidence → Calendar now offers the tracker.
      router.go(Routes.timeline);
      await settle(tester);
      await _tapText(tester, 'Calendar');
      await _tapText(tester, 'Period tracker');
      await expectPath(tester, router, Routes.periodTracker);

      // Switch it off: the saved day stays on her record.
      await _tap(tester, find.bySemanticsLabel(RegExp('^Period tracker')).last);
      expect(locator<PeriodToolBloc>().isOn, isFalse);
      expect(
        server.records.where((r) => r['kind'] == 'period_day'),
        hasLength(1),
      );
      router.go(Routes.today);
      await settle(tester);
      expect(find.text('Period tracker'), findsNothing);
      expectNoErrors(tester, 'period tracker');
    },
  );
}
