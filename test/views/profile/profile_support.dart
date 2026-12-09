// Shared set-up for the Profile + records widget tests: a scripted server with records and a profile, a fake
// ProfilePlatform (app lock, reminders, links), and a small go_router with the real Profile / record screens and
// stand-ins for the other tabs.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/profile_platform.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/components/kit/kit.dart' show dismissToast;
import 'package:zeebahealth/views/pages/profile/edit_profile_screen.dart';
import 'package:zeebahealth/views/pages/profile/friends_screen.dart';
import 'package:zeebahealth/views/pages/profile/profile_screen.dart';
import 'package:zeebahealth/views/pages/profile/record_detail_screen.dart';
import 'package:zeebahealth/views/pages/profile/records_list_screen.dart';
import 'package:zeebahealth/views/pages/profile/settings_screen.dart';
import 'package:zeebahealth/views/pages/timeline/timeline_record_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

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

  /// (file name, title, csv) for each export; [csvFails] makes the next one throw.
  final csvs = <(String, String, String)>[];
  bool csvFails = false;
  @override
  Future<bool> shareCsv(String csv, String fileName, String title) async {
    if (csvFails) throw StateError('no share sheet');
    csvs.add((fileName, title, csv));
    return false;
  }
}

/// The scripted server. Records are kept in [rows] and change with POST / PUT / DELETE.
class FakeServer {
  FakeServer({List<Map<String, dynamic>>? rows, this.offline = false})
    : rows = rows ?? [];
  final List<Map<String, dynamic>> rows;
  bool offline;
  final requests = <(String, String, Object?)>[];
  var _seq = 0;
  Map<String, dynamic> profile = {
    'id': 'u1',
    'display_name': 'Sam',
    'average_cycle_length': 28,
    'average_period_length': 5,
    'daily_log_reminder_enabled': true,
    'daily_log_reminder_time': '20:00',
    'notifications_enabled': true,
    'onboarding_complete': true,
  };

  late final adapter = ScriptedAdapter((o) {
    requests.add((o.method, o.path, o.data));
    if (offline) return const Reply.offline();
    if (o.method == 'GET' && o.path == '/records') {
      return Reply(200, {'records': rows, 'next_cursor': null});
    }
    if (o.method == 'POST' && o.path == '/records') {
      final body = (o.data as Map).cast<String, dynamic>();
      final row = {
        'id': 'n${++_seq}',
        'kind': body['kind'],
        'data': body['data'],
        'created_at': 'now',
      };
      rows.add(row);
      return Reply(201, row);
    }
    if (o.method == 'PUT' && o.path.startsWith('/records/')) {
      return const Reply(200, {});
    }
    if (o.method == 'DELETE' && o.path.startsWith('/records/')) {
      return const Reply(204);
    }
    if (o.method == 'PATCH' && o.path == '/me') {
      profile = {...profile, ...(o.data as Map).cast<String, dynamic>()};
      return Reply(200, profile);
    }
    if (o.method == 'DELETE' && o.path == '/me') return const Reply(204);
    return const Reply(404);
  });

  Iterable<(String, String, Object?)> calls(String method, String path) =>
      requests.where((r) => r.$1 == method && r.$2 == path);
}

Map<String, dynamic> row(String id, RecordKind kind, RecordData data) => {
  'id': id,
  'kind': kind.wire,
  'data': data.toJson(),
  'created_at': '2026-01-01T00:00:00Z',
};

/// Registers the app on [server], signs "Sam" in, loads her records and swaps in [platform].
Future<void> setUpProfileApp(
  WidgetTester tester,
  FakeServer server,
  FakePlatform platform,
) async {
  await tester.runAsync(() async {
    await setUpTestApp(adapter: server.adapter);
    locator
      ..unregister<ProfilePlatform>()
      ..registerSingleton<ProfilePlatform>(platform);
    // Create every app-wide bloc here, on the real clock: some of them (milestones) write to the phone's storage
    // when records arrive, and a write started under the widget-test clock never finishes (Hive.close in
    // tearDown would then wait for ever).
    mainProviders;
    final user = locator<UserBloc>();
    user.setUser(const AuthUser({'id': 'u1', 'email': 'sam@example.com'}));
    user.setProfile(Profile(server.profile));
    await locator<RecordsBloc>().load('u1');
    // load() and the blocs listening to it write without waiting; let those writes land.
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
}

Widget _stub(String name) => Center(child: Text('STUB $name'));

GoRouter testRouter(String initial) => AppRouter(
  initialLocation: initial,
  routes: [
    GoRoute(
      path: Routes.welcome,
      name: RouteNames.welcome,
      builder: (_, _) => _stub('welcome'),
    ),
    GoRoute(
      path: Routes.today,
      name: RouteNames.today,
      builder: (_, _) => _stub('today'),
    ),
    GoRoute(
      path: Routes.timeline,
      name: RouteNames.timeline,
      builder: (_, _) => _stub('timeline'),
      routes: [
        GoRoute(
          path: 'period-tracker',
          name: RouteNames.periodTracker,
          builder: (_, s) =>
              _stub('tracker from ${s.uri.queryParameters['from']}'),
        ),
        GoRoute(
          path: 'record/:kind/:id',
          name: RouteNames.timelineRecord,
          builder: (_, s) => TimelineRecordScreen(
            kind: s.pathParameters['kind']!,
            id: s.pathParameters['id']!,
          ),
        ),
      ],
    ),
    GoRoute(
      path: Routes.doctor,
      name: RouteNames.doctor,
      builder: (_, _) => _stub('doctor'),
    ),
    GoRoute(
      path: '/doctor/learn/:page',
      name: RouteNames.learn,
      builder: (_, s) => _stub('learn ${s.pathParameters['page']}'),
    ),
    GoRoute(
      path: Routes.profile,
      name: RouteNames.profile,
      builder: (_, _) => const ProfileScreen(),
      routes: [
        GoRoute(
          path: 'edit-profile',
          name: RouteNames.editProfile,
          builder: (_, _) => const EditProfileScreen(),
        ),
        GoRoute(
          path: 'friends',
          name: RouteNames.friends,
          builder: (_, _) => const FriendsScreen(),
        ),
        GoRoute(
          path: 'settings',
          name: RouteNames.settings,
          builder: (_, _) => const SettingsScreen(),
        ),
        GoRoute(
          path: 'records/:kind',
          name: RouteNames.records,
          builder: (_, s) => RecordsListScreen(kind: s.pathParameters['kind']!),
          routes: [
            GoRoute(
              path: ':id',
              name: RouteNames.recordDetail,
              builder: (_, s) => RecordDetailScreen(
                kind: s.pathParameters['kind']!,
                id: s.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Pumps [router] inside the app's providers, theme, strings and toast host.
Future<GoRouter> pumpRouted(WidgetTester tester, String initial) async {
  final router = testRouter(initial);
  await pumpInApp(tester, Router.withConfig(config: router));
  return router;
}

/// Sets the test window to [width] × [height] logical pixels for this test.
void setWindow(WidgetTester tester, double width, [double height = 1600]) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  // Reduce Motion: Wren's breathing loops for ever otherwise, and pumpAndSettle would never settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  // The toast lives in a global notifier: don't let one test's toast cover the next test's buttons.
  addTearDown(dismissToast);
}

/// Taps [f] after scrolling it into view, then lets the app settle.
Future<void> tapIn(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Taps [f] and lets the scripted server answer (real async), then settles.
Future<void> tapAndWait(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(f);
    await Future<void>.delayed(const Duration(milliseconds: 150));
  });
  await tester.pumpAndSettle();
}
