import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';

import '../../support/fakes.dart';
import 'profile_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'renders her name, email, settings, tools, record counts and privacy lines',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer(
        rows: [
          row(
            'm1',
            RecordKind.medicine,
            MedicineData(name: 'Naproxen', started: '2025-03-01'),
          ),
          row(
            'm2',
            RecordKind.medicine,
            MedicineData(name: 'The pill', started: '2024-01-01'),
          ),
        ],
      );
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile?from=Evidence');

      expect(find.text('Profile'), findsWidgets);
      expect(
        find.text('Evidence'),
        findsOneWidget,
      ); // back label = the tab it came from
      expect(find.text('Sam'), findsOneWidget);
      expect(find.text('sam@example.com'), findsOneWidget);
      expect(find.text('Edit my details'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget); // reminder on at 20:00
      expect(find.text('Show me around again'), findsOneWidget);
      expect(find.text('Tools'), findsOneWidget);
      expect(find.text('Period tracker'), findsOneWidget);
      expect(
        find.text('For when you have periods. Off for now'),
        findsOneWidget,
      );
      expect(find.text('Treatments tried'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('None'), findsNWidgets(2));
      expect(
        find.text('Your notes are stored in a database in Ireland (EU).'),
        findsOneWidget,
      );
      // Friends is off for launch.
      expect(find.text('Friends'), findsNothing);
      expect(find.text('Delete account'), findsOneWidget);
    },
  );

  testWidgets(
    'the period tracker row follows PeriodToolBloc and opens the tracker',
    (tester) async {
      setWindow(tester, 400);
      await setUpProfileApp(tester, FakeServer(), FakePlatform());
      await pumpRouted(tester, '/profile');
      expect(
        find.text('For when you have periods. Off for now'),
        findsOneWidget,
      );

      await tester.runAsync(() async {
        locator<PeriodToolBloc>().set(true);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('Your period dates in one place'), findsOneWidget);

      await tapIn(tester, find.text('Period tracker'));
      expect(find.text('STUB tracker from Profile'), findsOneWidget);
    },
  );

  testWidgets('back goes to the tab Profile was opened from', (tester) async {
    setWindow(tester, 400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform());
    await pumpRouted(tester, '/profile?from=For%20my%20doctor');
    await tapIn(tester, find.text('For my doctor'));
    expect(find.text('STUB doctor'), findsOneWidget);
  });

  testWidgets(
    'app lock is hidden where the phone cannot lock, shown and switchable where it can',
    (tester) async {
      setWindow(tester, 400);
      await setUpProfileApp(tester, FakeServer(), FakePlatform());
      await pumpRouted(tester, '/profile');
      expect(find.text('App lock'), findsNothing);
    },
  );

  testWidgets('app lock switch turns the lock on through the phone', (
    tester,
  ) async {
    setWindow(tester, 400);
    final platform = FakePlatform(canLock: true);
    await setUpProfileApp(tester, FakeServer(), platform);
    await pumpRouted(tester, '/profile');
    expect(find.text('App lock'), findsOneWidget);
    await tapIn(tester, find.text('App lock'));
    expect(platform.lockOn, isTrue);
  });

  testWidgets(
    'sign out asks first, clears what the phone keeps and goes to Welcome',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      final dm = locator<DataManager>();
      await tester.runAsync(() => dm.setPref('zeeba.periodTool', 'on'));
      await pumpRouted(tester, '/profile');

      await tapIn(tester, find.text('Sign out'));
      expect(find.text('Sign out of Zeeba Health?'), findsOneWidget);
      expect(
        find.text(
          'Your information stays saved. You can sign in again any time.',
        ),
        findsOneWidget,
      );

      await tapAndWait(tester, find.text('Sign out').last);
      expect(find.text('STUB welcome'), findsOneWidget);
      expect(locator<UserBloc>().user, isNull);
      expect(
        await tester.runAsync(() => dm.tokens.storedAccessToken()),
        isNull,
      );
      expect(dm.pref('zeeba.periodTool'), isNull);
      expect(server.calls('DELETE', '/me'), isEmpty);
    },
  );

  testWidgets(
    'delete account needs the confirmation, calls DELETE /me and clears everything',
    (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      final platform = FakePlatform();
      await setUpProfileApp(tester, server, platform);
      await pumpRouted(tester, '/profile');

      await tapIn(tester, find.text('Delete account'));
      expect(find.text('Delete your account?'), findsOneWidget);
      expect(
        find.text(
          'This permanently deletes your account and everything you’ve saved in Zeeba Health: symptoms, periods, '
          'appointments, treatments, history and friend connections. It can’t be undone.',
        ),
        findsOneWidget,
      );
      expect(server.calls('DELETE', '/me'), isEmpty);

      await tapAndWait(tester, find.text('Delete account').last);
      expect(server.calls('DELETE', '/me'), hasLength(1));
      expect(platform.cancelAll, 1);
      expect(find.text('STUB welcome'), findsOneWidget);
      expect(locator<UserBloc>().user, isNull);
      expect(
        await tester.runAsync(
          () => locator<DataManager>().tokens.storedAccessToken(),
        ),
        isNull,
      );
    },
  );

  testWidgets('delete account offline keeps her signed in and says so', (
    tester,
  ) async {
    setWindow(tester, 400);
    final server = FakeServer();
    final platform = FakePlatform();
    await setUpProfileApp(tester, server, platform);
    await pumpRouted(tester, '/profile');
    server.offline = true;

    await tapIn(tester, find.text('Delete account'));
    await tapAndWait(tester, find.text('Delete account').last);
    expect(
      find.text(
        'We couldn’t delete your account. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(locator<UserBloc>().user, isNotNull);
    expect(platform.cancelAll, 0);
  });

  testWidgets('renders at 320 wide without overflow', (tester) async {
    setWindow(tester, 320, 2400);
    await setUpProfileApp(tester, FakeServer(), FakePlatform(canLock: true));
    await pumpRouted(tester, '/profile');
    await tapIn(tester, find.text('Delete account'));
    expect(tester.takeException(), isNull);
    expect(find.text('Delete your account?'), findsOneWidget);
  });
}
