import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';

import '../../support/fakes.dart';
import 'profile_support.dart';

Finder _field(String label) => find
    .byWidgetPredicate((w) => w is Semantics && w.properties.label == label)
    .first;

Future<void> _type(WidgetTester tester, String label, String text) async {
  final f = find.descendant(
    of: _field(label),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  group('Reminders', () {
    testWidgets(
      'turning the daily reminder off and on saves the profile and syncs the phone',
      (tester) async {
        setWindow(tester, 400);
        final server = FakeServer();
        final platform = FakePlatform();
        await setUpProfileApp(tester, server, platform);
        await pumpRouted(tester, '/profile/settings');

        expect(find.text('Reminders'), findsWidgets);
        expect(find.text('When should it arrive?'), findsOneWidget);
        expect(find.text('Evening'), findsOneWidget);

        await tapAndWait(tester, find.text('Daily reminder'));
        expect(server.calls('PATCH', '/me').last.$3, {
          'daily_log_reminder_enabled': false,
        });
        expect(platform.syncs.last, (false, '20:00'));
        expect(locator<UserBloc>().profile!.dailyLogReminderEnabled, isFalse);
        expect(find.text('When should it arrive?'), findsNothing);

        await tapAndWait(tester, find.text('Daily reminder'));
        expect(platform.syncs.last, (true, '20:00'));
        expect(find.text('When should it arrive?'), findsOneWidget);
      },
    );

    testWidgets('choosing a time saves it and reschedules the reminder', (
      tester,
    ) async {
      setWindow(tester, 400);
      final server = FakeServer();
      final platform = FakePlatform();
      await setUpProfileApp(tester, server, platform);
      await pumpRouted(tester, '/profile/settings');

      await tapAndWait(tester, find.text('Morning'));
      expect(server.calls('PATCH', '/me').last.$3, {
        'daily_log_reminder_time': '09:00',
      });
      expect(platform.syncs.last, (true, '09:00'));
      expect(locator<UserBloc>().profile!.dailyLogReminderTime, '09:00');
      expect(find.text('9:00 am'), findsWidgets); // tile + preview

      // Choosing the time already chosen does nothing.
      final before = server.requests.length;
      await tapAndWait(tester, find.text('Morning'));
      expect(server.requests.length, before);
    });

    testWidgets('notifications switch saves', (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/settings');
      await tapAndWait(tester, find.text('Notifications'));
      expect(server.calls('PATCH', '/me').last.$3, {
        'notifications_enabled': false,
      });
    });

    testWidgets('renders at 320 wide', (tester) async {
      setWindow(tester, 320);
      await setUpProfileApp(tester, FakeServer(), FakePlatform());
      await pumpRouted(tester, '/profile/settings');
      expect(tester.takeException(), isNull);
    });
  });

  group('My details', () {
    testWidgets('validates, then PATCHes /me and updates the profile', (
      tester,
    ) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/edit-profile');

      await _type(tester, 'Your name', '   ');
      await tapIn(tester, find.text('Save my details'));
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(server.calls('PATCH', '/me'), isEmpty);

      await _type(tester, 'Your name', ' Samira ');
      expect(find.text('Enter your name.'), findsNothing);
      await _type(tester, 'Year', '1990');
      await tapIn(tester, find.text('Save my details'));
      expect(
        find.text('Check the date of birth — or leave all three boxes empty.'),
        findsOneWidget,
      );

      await _type(tester, 'Day', '31');
      await _type(tester, 'Month', '4x'); // the letter is dropped as typed
      await tapIn(tester, find.text('Save my details'));
      // 31 April does not exist.
      expect(
        find.text('Check the date of birth — or leave all three boxes empty.'),
        findsOneWidget,
      );

      await _type(tester, 'Day', '30');
      await tapAndWait(tester, find.text('Save my details'));
      expect(server.calls('PATCH', '/me').single.$3, {
        'display_name': 'Samira',
        'date_of_birth': '1990-04-30',
        'average_cycle_length': 28,
        'average_period_length': 5,
      });
      expect(locator<UserBloc>().profile!.displayName, 'Samira');
      expect(find.text('Your details are saved.'), findsOneWidget);
    });

    testWidgets('with the period tracker on, the cycle numbers are checked', (
      tester,
    ) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await tester.runAsync(() async {
        locator<PeriodToolBloc>().set(true);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await pumpRouted(tester, '/profile/edit-profile');

      expect(find.text('Usual days between periods'), findsOneWidget);
      await _type(tester, 'Usual days between periods', '70');
      await tapIn(tester, find.text('Save my details'));
      expect(
        find.text('Time between periods should be between 14 and 60 days.'),
        findsOneWidget,
      );
      await _type(tester, 'Usual days between periods', '30');
      await _type(tester, 'Usual period length in days', '0');
      await tapIn(tester, find.text('Save my details'));
      expect(
        find.text('Period length should be between 1 and 15 days.'),
        findsOneWidget,
      );
      await _type(tester, 'Usual period length in days', '6');
      await tapAndWait(tester, find.text('Save my details'));
      final body = server.calls('PATCH', '/me').single.$3 as Map;
      expect(body['average_cycle_length'], 30);
      expect(body['average_period_length'], 6);
    });

    testWidgets(
      'nothing changed: the pill says so and saves nothing; after a save it says so again',
      (tester) async {
        setWindow(tester, 400);
        final server = FakeServer();
        await setUpProfileApp(tester, server, FakePlatform());
        await pumpRouted(tester, '/profile/edit-profile');

        expect(find.text('No changes to save'), findsOneWidget);
        expect(find.text('Save my details'), findsNothing);
        await tester.runAsync(() async {
          await tester.tap(
            find.text('No changes to save'),
            warnIfMissed: false,
          );
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });
        await tester.pumpAndSettle();
        expect(server.calls('PATCH', '/me'), isEmpty);
        // Changed, then put back as it was: nothing to save again.
        await _type(tester, 'Your name', 'Samira');
        expect(find.text('Save my details'), findsOneWidget);
        await _type(tester, 'Your name', 'Sam');
        expect(find.text('No changes to save'), findsOneWidget);

        await _type(tester, 'Your name', 'Samira');
        await tapAndWait(tester, find.text('Save my details'));
        expect(server.calls('PATCH', '/me'), hasLength(1));
        expect(find.text('No changes to save'), findsOneWidget);
      },
    );

    testWidgets(
      'leaving with something changed asks first; Keep editing stays, Discard leaves',
      (tester) async {
        setWindow(tester, 400);
        final server = FakeServer();
        await setUpProfileApp(tester, server, FakePlatform());
        await pumpRouted(tester, '/profile/edit-profile');

        await _type(tester, 'Your name', 'Samira');
        await tapIn(tester, find.byKey(const Key('back:Profile')));
        expect(find.text('Leave without saving?'), findsOneWidget);
        await tapIn(tester, find.text('Keep editing'));
        expect(find.text('Leave without saving?'), findsNothing);
        expect(find.text('My details'), findsWidgets);
        expect(find.text('Samira'), findsOneWidget);

        // The phone's own Back is held and asked about too.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Leave without saving?'), findsOneWidget);
        await tapIn(tester, find.text('Discard'));
        expect(find.text('Leave without saving?'), findsNothing);
        expect(find.byKey(const Key('back:Profile')), findsNothing);
        expect(server.calls('PATCH', '/me'), isEmpty);
        expect(locator<UserBloc>().profile!.displayName, 'Sam');
      },
    );

    testWidgets('with nothing changed, Back leaves without a question', (
      tester,
    ) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/edit-profile');

      await tapIn(tester, find.byKey(const Key('back:Profile')));
      expect(find.text('Leave without saving?'), findsNothing);
      expect(find.byKey(const Key('back:Profile')), findsNothing);
    });

    testWidgets('a failed save shows the RN error', (tester) async {
      setWindow(tester, 400);
      final server = FakeServer();
      await setUpProfileApp(tester, server, FakePlatform());
      await pumpRouted(tester, '/profile/edit-profile');
      // Save can be pressed once something is changed.
      await _type(tester, 'Your name', 'Samira');
      server.offline = true;
      await tapAndWait(tester, find.text('Save my details'));
      expect(
        find.text(
          'Your details couldn’t be saved. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });
  });
}
