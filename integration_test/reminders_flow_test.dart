// Integration: the one "Add" sheet on Today, and her own medicine / appointment reminders: add from the sheet,
// see the next one on Today, pause, rename, delete, and nothing left behind after sign-out. Reminders stay on
// the phone: the server must never hear of them.
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/reminders_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';

import 'support/app.dart';

Future<GoRouter> _today(WidgetTester tester, FakeServer server) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  final router = await launchApp(tester, server);
  await tester.runAsync(() async => locator<TourBloc>().end());
  await settle(tester);
  await expectPath(tester, router, Routes.today);
  return router;
}

Future<void> _openAdd(WidgetTester tester) async {
  await tapOn(tester, find.bySemanticsLabel('Add something'));
  expect(find.text('How you feel'.toUpperCase()), findsOneWidget);
}

void main() {
  initIntegration();

  flow('Add on Today offers every kind of entry; a symptom opens the note', (
    tester,
  ) async {
    await _today(tester, FakeServer.onboarded());
    await _openAdd(tester);
    for (final t in [
      'Pain or a symptom',
      'Say it out loud',
      'A medicine or treatment',
      'Health history',
      'A medicine time',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    await tapText(tester, 'Pain or a symptom');
    await settle(tester);
    expect(locator<CaptureBloc>().open, isTrue);
    expectNoErrors(tester);
  });

  flow('Add → a medicine opens the new-treatment form', (tester) async {
    final router = await _today(tester, FakeServer.onboarded());
    await _openAdd(tester);
    await tester.ensureVisible(find.text('A medicine or treatment'));
    await tapText(tester, 'A medicine or treatment');
    await expectPath(
      tester,
      router,
      Routes.recordDetail(kindInfo[RecordKind.medicine]!.slug, 'new'),
    );
    expectNoErrors(tester);
  });

  flow(
    'a medicine reminder: two taps to save, shown on Today, paused, deleted',
    (tester) async {
      final server = FakeServer.onboarded();
      final router = await _today(tester, server);
      final bloc = locator<RemindersBloc>();
      final before = server.log.length;

      await _openAdd(tester);
      await tester.ensureVisible(find.text('A medicine time'));
      await tapText(tester, 'A medicine time');
      await settle(tester);
      expect(find.text('Add a medicine reminder'), findsOneWidget);
      await tapText(tester, 'Evening · 20:00');
      await tester.ensureVisible(find.text('Save reminder'));
      await tapText(tester, 'Save reminder');
      await settle(tester);

      expect(bloc.state.items.single.time, '20:00');
      expect(bloc.state.items.single.kind, ReminderKind.medicine);
      expect(
        locator<DataManager>().pref(PrefKeys.reminders),
        contains('"20:00"'),
      );
      // Today now carries the next one; tapping it opens the list.
      expect(find.textContaining('at 20:00 · Medicine'), findsOneWidget);
      await tapOn(tester, find.textContaining('at 20:00 · Medicine'));
      await expectPath(tester, router, Routes.reminders);
      expect(find.text('Every day at 20:00'), findsOneWidget);
      expect(find.text('MEDICINES'), findsOneWidget);

      // Pause it: no longer "next".
      await tapOn(tester, find.bySemanticsLabel('Medicine, reminder on'));
      await settle(tester);
      expect(bloc.state.items.single.on, isFalse);
      expect(bloc.next, isNull);

      // Open it, name it, save; then delete with the second tap.
      await tapText(tester, 'Every day at 20:00');
      await settle(tester);
      expect(find.text('Change reminder'), findsOneWidget);
      await tester.ensureVisible(find.text('Delete reminder'));
      await tapText(tester, 'Delete reminder');
      await tapText(tester, 'Tap again to delete');
      await settle(tester);
      expect(bloc.state.items, isEmpty);
      expect(locator<DataManager>().pref(PrefKeys.reminders), isNull);

      // Nothing about reminders ever reached the server.
      expect(
        server.log.skip(before).where((r) => r.path.contains('remind')),
        isEmpty,
      );
      expectNoErrors(tester);
    },
  );

  flow('an appointment reminder for tomorrow, and sign-out leaves none', (
    tester,
  ) async {
    final router = await _today(tester, FakeServer.onboarded());
    final bloc = locator<RemindersBloc>();
    await tapOn(tester, find.bySemanticsLabel('Profile and settings'));
    await expectPath(tester, router, Routes.profile);
    await tester.ensureVisible(find.text('Medicine & appointments'));
    await tapText(tester, 'Medicine & appointments');
    await expectPath(tester, router, Routes.reminders);
    expect(bloc.state.items, isEmpty);
    expect(find.textContaining('Nothing set yet'), findsOneWidget);

    await tapOn(tester, find.bySemanticsLabel('Add an appointment reminder'));
    await settle(tester);
    await tapText(tester, 'Tomorrow');
    await tester.ensureVisible(find.text('The day before'));
    await tapText(tester, 'At the time');
    await tester.ensureVisible(find.text('Save reminder'));
    await tapText(tester, 'Save reminder');
    await settle(tester);

    final r = bloc.state.items.single;
    final now = DateTime.now();
    expect(r.kind, ReminderKind.appointment);
    expect(r.lead, ReminderLead.atTime);
    expect(r.date, dayKey(DateTime(now.year, now.month, now.day + 1)));
    expect(find.text('APPOINTMENTS'), findsOneWidget);
    expect(find.textContaining('Tomorrow at'), findsWidgets);

    await tester.runAsync(() => locator<UserBloc>().signOut());
    await settle(tester);
    expect(bloc.state.items, isEmpty);
    expect(locator<DataManager>().pref(PrefKeys.reminders), isNull);
  });
}
