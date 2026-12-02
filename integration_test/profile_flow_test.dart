// Integration: Profile, opened from the avatar on Today: her details, reminders and app lock (the phone's lock,
// notifications and links are replaced by a fake), the period tracker tool on and off, treatments /
// appointments / health history (add, open, edit, delete, all reaching the server), where her notes are kept,
// signing out and deleting the account. Friends is off for launch, so it must not be offered.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/profile_platform.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';

import 'support/app.dart';

/// The detail line under the period tracker's own on/off switch.
const _switchDetail =
    'Turn it off if you don’t have periods. Days you have saved stay on your record.';

/// The phone services Profile uses, recorded instead of performed.
class FakePlatform extends ProfilePlatform {
  FakePlatform({this.canLock = false});
  bool canLock;
  bool lockOn = false;
  final syncs = <(bool, String)>[];
  var cancelAll = 0;
  final opened = <String>[];

  @override
  Future<bool> canAppLock() async => canLock;
  @override
  Future<bool> isAppLockOn() async => lockOn;
  @override
  Future<bool> setAppLock(bool on) async => lockOn = on;
  @override
  Future<void> syncDailyLogReminder(bool enabled, String time) async =>
      syncs.add((enabled, time));
  @override
  Future<void> cancelAllScheduledNotifications() async => cancelAll++;
  @override
  Future<void> openUrl(String url) async => opened.add(url);
}

Map<String, dynamic> row(String id, RecordKind kind, RecordData data) => {
  'id': id,
  'kind': kind.wire,
  'data': data.toJson(),
  'created_at': '2026-01-01T00:00:00Z',
};

/// Sam, onboarded, with an evening reminder and [records].
FakeServer samServer([List<Map<String, dynamic>> records = const []]) =>
    FakeServer.onboarded(records: records)
      ..profile.addAll({
        'daily_log_reminder_enabled': true,
        'daily_log_reminder_time': '20:00',
        'notifications_enabled': true,
      });

/// Starts on Today, swaps in [platform], and opens Profile from the avatar.
Future<GoRouter> openProfile(
  WidgetTester tester,
  FakeServer server, {
  FakePlatform? platform,
}) async {
  final router = await launchApp(tester, server);
  locator
    ..unregister<ProfilePlatform>()
    ..registerSingleton<ProfilePlatform>(platform ?? FakePlatform());
  await expectPath(tester, router, Routes.today);
  // launchApp's tourSeen pref lands after TourBloc has read it, so the first-visit tour can still open.
  if (find.text('Skip tour').evaluate().isNotEmpty) {
    await tapText(tester, 'Skip tour');
  }
  await tapOn(tester, find.bySemanticsLabel('Profile and settings'));
  await expectPath(tester, router, Routes.profile);
  return router;
}

/// The text field labelled [label] (the record and details forms label each field for screen readers).
Finder field(String label) => find.descendant(
  of: find
      .byWidgetPredicate((w) => w is Semantics && w.properties.label == label)
      .first,
  matching: find.byType(EditableText),
);

Future<void> typeIn(WidgetTester tester, String label, String text) async {
  // An optional question with no answer waits behind its "+ label" chip: ask for it first.
  if (field(label).evaluate().isEmpty) await tapText(tester, label);
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
  await settle(tester, frames: 3);
}

Future<void> waitOutToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await settle(tester);
}

void main() {
  initIntegration();

  flow('the avatar opens Profile; back returns to Today; no Friends', (
    tester,
  ) async {
    final router = await openProfile(tester, samServer());
    expect(find.text('Sam'), findsOneWidget);
    expect(find.text('sam@example.com'), findsOneWidget);
    expect(find.text('Edit my details'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Period tracker'), findsOneWidget);
    expect(find.text('Treatments tried'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    expect(find.text('Friends'), findsNothing);
    router.go(Routes.friends);
    await expectPath(tester, router, Routes.profile);

    await tapText(tester, 'Today');
    await expectPath(tester, router, Routes.today);
    expectNoErrors(tester);
  });

  flow('where her notes are kept, and the legal links', (tester) async {
    final platform = FakePlatform();
    await openProfile(tester, samServer(), platform: platform);
    expect(
      find.text(
        'Voice notes are turned into text on your phone. The sound is not sent anywhere.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'You can delete your account and everything you’ve saved from Profile.',
      ),
      findsOneWidget,
    );
    await tapText(tester, 'Privacy policy');
    expect(platform.opened.single, endsWith('/privacy'));
  });

  flow('edit my details: a blank name is refused, then the new name saves', (
    tester,
  ) async {
    final server = samServer();
    final router = await openProfile(tester, server);
    await tapText(tester, 'Edit my details');
    await expectPath(tester, router, Routes.editProfile);

    await typeIn(tester, 'Your name', '   ');
    await tapText(tester, 'Save my details');
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(server.sent('PATCH', '/me'), isEmpty);

    await typeIn(tester, 'Your name', ' Samira ');
    await tapText(tester, 'Save my details');
    expect(server.profile['display_name'], 'Samira');
    expect(locator<UserBloc>().profile!.displayName, 'Samira');
    expect(find.text('Your details are saved.'), findsOneWidget);
    expectNoErrors(tester);
  });

  flow('reminders: off, on, and a new time reach the server and the phone', (
    tester,
  ) async {
    final server = samServer();
    final platform = FakePlatform();
    final router = await openProfile(tester, server, platform: platform);
    await tapText(tester, 'Reminders');
    await expectPath(tester, router, Routes.settings);
    expect(find.text('WHEN SHOULD IT ARRIVE?'), findsOneWidget);

    await tapText(tester, 'Daily reminder');
    expect(server.profile['daily_log_reminder_enabled'], false);
    expect(platform.syncs.last, (false, '20:00'));
    expect(find.text('WHEN SHOULD IT ARRIVE?'), findsNothing);

    await tapText(tester, 'Daily reminder');
    expect(platform.syncs.last, (true, '20:00'));
    await tapText(tester, 'Morning');
    expect(server.profile['daily_log_reminder_time'], '09:00');
    expect(platform.syncs.last, (true, '09:00'));

    await tapText(tester, 'Notifications');
    expect(server.profile['notifications_enabled'], false);
    expectNoErrors(tester);
  });

  flow('app lock: hidden where the phone can’t lock', (tester) async {
    await openProfile(tester, samServer());
    expect(find.text('App lock'), findsNothing);
  });

  flow('app lock: switched on through the phone', (tester) async {
    final platform = FakePlatform(canLock: true);
    await openProfile(tester, samServer(), platform: platform);
    expect(find.text('App lock'), findsOneWidget);
    await tapText(tester, 'App lock');
    expect(platform.lockOn, isTrue);
  });

  flow('Tools → period tracker: switch on, then off again', (tester) async {
    final router = await openProfile(tester, samServer());
    expect(find.text('For when you have periods. Off for now'), findsOneWidget);
    await tapText(tester, 'Period tracker');
    await expectPath(tester, router, Routes.periodTracker);
    expect(find.text('This tool is off'), findsOneWidget);

    await tapText(tester, 'Turn on the period tracker');
    expect(locator<PeriodToolBloc>().isOn, isTrue);
    expect(find.text('This tool is off'), findsNothing);

    await tapOn(tester, find.text(_switchDetail));
    expect(locator<PeriodToolBloc>().isOn, isFalse);
    expect(find.text('This tool is off'), findsOneWidget);

    await tapText(tester, 'Profile');
    await expectPath(tester, router, Routes.profile);
    expect(find.text('For when you have periods. Off for now'), findsOneWidget);
    expectNoErrors(tester);
  });

  flow('treatments: add one, open it, edit it, delete it', (tester) async {
    final server = samServer();
    final router = await openProfile(tester, server);
    await tapText(tester, 'Treatments tried');
    await expectPath(tester, router, Routes.records('medicines'));

    // Add.
    await tapText(tester, 'Add a treatment');
    expect(
      find.text('Add a name and when you started to save.'),
      findsOneWidget,
    );
    await typeIn(tester, 'Name', ' Naproxen ');
    await tapOn(tester, find.text('Around').first);
    await tapOn(tester, find.text('2025').first);
    await tapText(tester, 'Apr');
    await tapText(tester, 'Helped');
    await tapText(tester, 'Save');
    final added = server.records.single;
    expect(added['kind'], 'medicine');
    expect((added['data'] as Map)['name'], 'Naproxen');
    expect((added['data'] as Map)['started'], '2025-04-01');
    expect(find.text('Treatment saved.'), findsOneWidget);
    await waitOutToast(tester);

    // Open and edit.
    await tapText(tester, 'Naproxen');
    await expectPath(
      tester,
      router,
      Routes.recordDetail('medicines', added['id'] as String),
    );
    await tapText(tester, 'No');
    await tapText(tester, 'Save');
    expect(server.sent('PUT', '/records/${added['id']}'), hasLength(1));
    expect((server.records.single['data'] as Map)['helped'], 'No');
    await waitOutToast(tester);

    // Delete.
    await tapText(tester, 'Naproxen');
    await tapText(tester, 'Delete entry');
    expect(find.text('Delete this entry?'), findsOneWidget);
    await tapText(tester, 'Delete');
    expect(server.sent('DELETE', '/records/${added['id']}'), hasLength(1));
    expect(server.records, isEmpty);
    expect(find.text('Naproxen'), findsNothing);
    expectNoErrors(tester);
  });

  flow('appointments: Save waits for a change, then the edit is saved', (
    tester,
  ) async {
    final server = samServer([
      row(
        'a1',
        RecordKind.appointment,
        AppointmentData(date: '2025-02-03', who: 'Dr Patel'),
      ),
    ]);
    final router = await openProfile(tester, server);
    await tapText(tester, 'Appointments');
    await expectPath(tester, router, Routes.records('appointments'));
    await tapText(tester, 'Dr Patel');
    expect(find.text('AFTER THE APPOINTMENT'), findsOneWidget);

    await tapText(tester, 'Save');
    expect(server.sent('PUT', '/records/a1'), isEmpty);
    await typeIn(tester, 'Anything else', 'Asked for a scan');
    await tapText(tester, 'Save');
    expect(server.sent('PUT', '/records/a1'), hasLength(1));
    expect((server.records.single['data'] as Map)['notes'], 'Asked for a scan');
    expect(find.text('Appointment saved.'), findsOneWidget);
    expectNoErrors(tester);
  });

  flow('health history: unsaved edits ask first, urgent words show 999 / 111, '
      'delete after confirming', (tester) async {
    final server = samServer([
      row(
        'h1',
        RecordKind.history,
        HistoryData(
          type: 'Test or scan',
          date: '2023-03-01',
          datePrecision: 'month',
          told: 'MRI was clear',
        ),
      ),
    ]);
    final router = await openProfile(tester, server);
    await tapText(tester, 'Health history');
    await expectPath(tester, router, Routes.records('history'));
    await tapText(tester, 'Test or scan');

    await typeIn(tester, 'Result', 'Fine');
    await tapOn(tester, find.text('Health history').first);
    expect(find.text('Discard changes?'), findsOneWidget);
    await tapText(tester, 'Discard');
    expect(find.text('1 saved'), findsOneWidget);
    expect(server.sent('PUT', '/records/h1'), isEmpty);

    // Delete after confirming.
    await tapText(tester, 'Test or scan');
    await tapText(tester, 'Delete entry');
    expect(find.text('Delete this entry?'), findsOneWidget);
    await tapText(tester, 'Delete');
    expect(server.sent('DELETE', '/records/h1'), hasLength(1));
    expect(find.text('No health history yet.'), findsOneWidget);

    // A new entry: urgent words show where to get help now.
    await tapText(tester, 'Add to health history');
    expect(find.textContaining('999'), findsNothing);
    await typeIn(
      tester,
      'What I was told',
      "bleeding won't stop and I'm soaking a pad every hour",
    );
    expect(find.textContaining('999'), findsOneWidget);
    expect(server.records, isEmpty);
    expectNoErrors(tester);
  });

  flow('sign out asks first, then goes to Welcome without deleting', (
    tester,
  ) async {
    final server = samServer();
    final router = await openProfile(tester, server);
    await tapText(tester, 'Sign out');
    expect(find.text('Sign out of Zeeba Health?'), findsOneWidget);
    await tapOn(tester, find.text('Sign out').last);
    await expectPath(tester, router, Routes.welcome);
    expect(locator<UserBloc>().user, isNull);
    expect(
      await tester.runAsync(
        () => locator<DataManager>().tokens.storedAccessToken(),
      ),
      isNull,
    );
    expect(server.sent('DELETE', '/me'), isEmpty);
  });

  flow('delete account: offline keeps her signed in; online deletes it', (
    tester,
  ) async {
    final server = samServer();
    final platform = FakePlatform();
    final router = await openProfile(tester, server, platform: platform);

    server.offline = true;
    await tapText(tester, 'Delete account');
    expect(find.text('Delete your account?'), findsOneWidget);
    await tapOn(tester, find.text('Delete account').last);
    expect(
      find.text(
        'We couldn’t delete your account. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(locator<UserBloc>().user, isNotNull);
    await waitOutToast(tester);

    server.offline = false;
    if (find.text('Delete your account?').evaluate().isEmpty) {
      await tapText(tester, 'Delete account');
    }
    await tapOn(tester, find.text('Delete account').last);
    await expectPath(tester, router, Routes.welcome);
    expect(server.sent('DELETE', '/me'), isNotEmpty);
    expect(platform.cancelAll, 1);
    expect(locator<UserBloc>().user, isNull);
  });
}
