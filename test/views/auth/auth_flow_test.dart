import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/config.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/dashboards/dash_tiles.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'auth_harness.dart';

const _tokens = {
  'access_token': 'a',
  'refresh_token': 'r',
  'token_type': 'bearer',
};
const _me = {
  'id': 'u1',
  'email': 'sam@example.com',
  'health_consent_version': consentVersion,
};
const _done = {'id': 'u1', 'display_name': 'Sam', 'onboarding_complete': true};

/// A server where sign-in works and /auth/me + /me answer with [me] / [profile].
Reply Function(dynamic) _server(
  Map<String, dynamic> me,
  Map<String, dynamic> profile, {
  Reply? login,
}) => (o) {
  final path = o.path as String;
  if (path == '/auth/login') return login ?? const Reply(200, _tokens);
  if (path == '/auth/me') return Reply(200, me);
  if (path == '/me') return Reply(200, profile);
  return const Reply(200, {});
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  Future<void> setUp(
    WidgetTester tester,
    Reply Function(dynamic o) server,
  ) async {
    await tester.runAsync(() async {
      await setUpTestApp(adapter: ScriptedAdapter((o) => server(o)));
      await quietAuthSideEffects();
    });
  }

  group('splash', () {
    testWidgets('signed out → welcome', (tester) async {
      await setUp(tester, (_) => const Reply(401));
      await tester.runAsync(() => locator<UserBloc>().signOut());
      final router = await pumpRouted(tester, Routes.splash);
      expect(location(router), Routes.welcome);
      expect(find.text('Welcome to'), findsOneWidget);
    });

    final cases =
        <String, (Map<String, dynamic>, Map<String, dynamic>, String)>{
          'verification required → verify email': (
            {..._me, 'verification_required': true},
            _done,
            Routes.verifyEmail,
          ),
          'old consent version → consent': (
            {..._me, 'health_consent_version': '2026-01'},
            _done,
            Routes.consent,
          ),
          'no real name → name question': (
            _me,
            {'id': 'u1', 'display_name': 'zjj7zv89nt'},
            Routes.onboardingName,
          ),
          'name but onboarding unfinished → first question': (
            _me,
            {'id': 'u1', 'display_name': 'Sam'},
            Routes.onboardingBasics,
          ),
          'onboarding complete → Today': (_me, _done, Routes.today),
        };
    for (final c in cases.entries) {
      testWidgets('signed in: ${c.key}', (tester) async {
        final (me, profile, route) = c.value;
        await setUp(tester, _server(me, profile));
        await tester.runAsync(() => locator<UserBloc>().init());
        final router = await pumpRouted(tester, Routes.splash);
        expect(location(router), route);
      });
    }
  });

  testWidgets(
    'welcome warms the server once, shows three cards, Sign up for free → sign-up',
    (tester) async {
      await setUp(tester, (_) => const Reply(200, {}));
      final router = await pumpRouted(tester, Routes.welcome);
      expect(warmCalls, 1);
      expect(find.text('Welcome to'), findsOneWidget);
      expect(
        find.text('Pain dismissed? Put it on the record in seconds'),
        findsOneWidget,
      );
      // Each card carries one dashboard tile with example numbers (never an empty chart).
      expect(find.byType(WeekLinesTile), findsOneWidget);
      expect(find.text('▲ 3 higher than the 7 days before'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('See the pattern in your own charts'), findsOneWidget);
      expect(find.byType(PairColumnsTile), findsNWidgets(2));
      expect(find.text('↑ 27 days'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('And hand your doctor dated evidence'), findsOneWidget);
      expect(find.byType(PainRingTile), findsOneWidget);
      expect(find.text('57'), findsOneWidget);
      await tester.tap(find.text('Sign up for free'));
      await tester.pumpAndSettle();
      expect(location(router), Routes.register);
      expect(
        warmCalls,
        1,
        reason: 'the auth screens wake the server once, like the RN layout',
      );
      expect(find.text('Sign Up'), findsOneWidget);
    },
  );

  testWidgets(
    'intro pages (no longer linked from welcome): Next, Next, Continue → sign-up',
    (tester) async {
      await setUp(tester, (_) => const Reply(200, {}));
      final router = await pumpRouted(tester, Routes.intro);
      expect(
        find.text('Say or type how you feel. We add the date.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(
        find.text('See how often, and how bad, in clear charts.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Take one clear page to your doctor.'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(location(router), Routes.register);
      expect(find.text('Sign Up'), findsOneWidget);
    },
  );

  group('login', () {
    testWidgets('empty form shows what to fill in', (tester) async {
      await setUp(tester, (_) => const Reply(200, {}));
      await pumpRouted(tester, Routes.login);
      await tapAndWait(tester, find.text('Sign in'));
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
    });

    testWidgets(
      '401 shows the RN wrong-password copy and stays on the screen',
      (tester) async {
        await setUp(
          tester,
          _server(
            _me,
            _done,
            login: const Reply(401, {'detail': 'Invalid credentials'}),
          ),
        );
        final router = await pumpRouted(tester, Routes.login);
        await tester.enterText(
          find.byType(TextField).at(0),
          'Sam@Example.com ',
        );
        await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
        await tester.pump();
        await tapAndWait(tester, find.text('Sign in'));
        expect(
          find.text('The email or password is not right.'),
          findsOneWidget,
        );
        expect(location(router), Routes.login);
      },
    );

    testWidgets('offline shows the connection copy', (tester) async {
      await setUp(tester, (o) => const Reply.offline());
      await pumpRouted(tester, Routes.login);
      await tester.enterText(find.byType(TextField).at(0), 'sam@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password1');
      await tester.pump();
      await tapAndWait(tester, find.text('Sign in'));
      expect(
        find.text(
          'We couldn’t sign you in. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'success goes where routeAfterSignIn says (lower-cased, trimmed email)',
      (tester) async {
        Map<dynamic, dynamic>? body;
        await setUp(tester, (o) {
          if (o.path == '/auth/login') body = o.data as Map;
          return _server(_me, _done)(o);
        });
        final router = await pumpRouted(tester, Routes.login);
        await tester.enterText(
          find.byType(TextField).at(0),
          ' Sam@Example.com ',
        );
        await tester.enterText(find.byType(TextField).at(1), 'password1');
        await tester.pump();
        await tapAndWait(tester, find.text('Sign in'));
        expect(body, {'email': 'sam@example.com', 'password': 'password1'});
        expect(location(router), Routes.today);
      },
    );
  });

  group('register', () {
    testWidgets('validation copy on the email form', (tester) async {
      await setUp(tester, (_) => const Reply(200, {}));
      await pumpRouted(tester, Routes.register);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Sign up'), findsOneWidget);

      await tapAndWait(tester, find.text('Create account'));
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Choose a password.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'not-an-email');
      await tester.enterText(find.byType(TextField).at(1), 'short');
      await tester.pump();
      await tapAndWait(tester, find.text('Create account'));
      expect(find.text('That email doesn’t look right.'), findsOneWidget);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
    });

    testWidgets('an email already in use (400) says so on the email field', (
      tester,
    ) async {
      await setUp(
        tester,
        (o) => o.path == '/auth/register'
            ? const Reply(400, {'detail': 'taken'})
            : const Reply(200, {}),
      );
      await pumpRouted(tester, Routes.register);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'sam@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password1');
      await tester.pump();
      await tapAndWait(tester, find.text('Create account'));
      expect(
        find.text(
          'There is already an account with this email. Try signing in.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a new account with no name goes to the name question', (
      tester,
    ) async {
      await setUp(tester, (o) {
        if (o.path == '/auth/register') return const Reply(201, _tokens);
        return _server(_me, const {'id': 'u1'})(o);
      });
      final router = await pumpRouted(tester, Routes.register);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'sam@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password1');
      await tester.pump();
      await tapAndWait(tester, find.text('Create account'));
      expect(location(router), Routes.onboardingName);
    });
  });

  group('consent', () {
    testWidgets(
      'both switches start off; agreeing posts the current consentVersion and moves on',
      (tester) async {
        Object? posted;
        await setUp(tester, (o) {
          if (o.path == '/auth/consent') {
            posted = o.data;
            return const Reply(200, _me);
          }
          return _server(
            {..._me, 'health_consent_version': null},
            const {'id': 'u1', 'display_name': 'Sam'},
          )(o);
        });
        await tester.runAsync(() => locator<UserBloc>().init());
        final router = await pumpRouted(tester, Routes.consent);
        expect(find.text('Your health information'), findsOneWidget);

        await tapAndWait(tester, find.text('Agree and continue'));
        expect(posted, isNull, reason: 'disabled until both are on');

        await tester.tap(find.text('I am 16 or over'));
        await tester.pumpAndSettle();
        await tapAndWait(tester, find.text('Agree and continue'));
        expect(posted, isNull);

        await tester.tap(
          find.text(
            'I agree to Zeeba Health storing the health information I record',
          ),
        );
        await tester.pumpAndSettle();
        await tapAndWait(tester, find.text('Agree and continue'));
        expect(posted, {'version': consentVersion});
        expect(location(router), Routes.onboardingBasics);
      },
    );

    testWidgets('a failed save shows the RN copy', (tester) async {
      await setUp(
        tester,
        (o) => o.path == '/auth/consent'
            ? const Reply.offline()
            : const Reply(200, {}),
      );
      await pumpRouted(tester, Routes.consent);
      await tester.tap(find.text('I am 16 or over'));
      await tester.tap(
        find.text(
          'I agree to Zeeba Health storing the health information I record',
        ),
      );
      await tester.pumpAndSettle();
      await tapAndWait(tester, find.text('Agree and continue'));
      expect(
        find.text(
          'We couldn’t save that. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Not now signs out and goes to welcome', (tester) async {
      await setUp(tester, _server(_me, _done));
      await tester.runAsync(() => locator<UserBloc>().init());
      final router = await pumpRouted(tester, Routes.consent);
      await tapAndWait(tester, find.text('Not now, sign me out'));
      expect(locator<UserBloc>().session, isNull);
      expect(location(router), Routes.welcome);
    });
  });

  group('verify email', () {
    testWidgets(
      'shows her address; a wrong code (400) says so; a right one moves on',
      (tester) async {
        var codeOk = false;
        await setUp(tester, (o) {
          if (o.path == '/auth/verify-email') {
            return codeOk
                ? const Reply(200, _me)
                : const Reply(400, {'detail': 'bad code'});
          }
          return _server({..._me, 'verification_required': true}, _done)(o);
        });
        await tester.runAsync(() => locator<UserBloc>().init());
        final router = await pumpRouted(tester, Routes.verifyEmail);
        expect(
          find.text('We sent a six-digit code to sam@example.com.'),
          findsOneWidget,
        );

        await tapAndWait(tester, find.text('Confirm email'));
        expect(
          find.text('Enter the six digits from the email.'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextField), '12a3456');
        await tester.pump();
        await tapAndWait(tester, find.text('Confirm email'));
        expect(
          find.text('That code isn’t right or has run out. Ask for a new one.'),
          findsOneWidget,
        );

        codeOk = true;
        await tapAndWait(tester, find.text('Confirm email'));
        expect(location(router), Routes.today);
      },
    );

    testWidgets('can’t be backed out of (PopScope)', (tester) async {
      await setUp(tester, (_) => const Reply(200, {}));
      await pumpRouted(tester, Routes.verifyEmail);
      final scope = tester.widget<PopScope>(find.byType(PopScope).first);
      expect(scope.canPop, isFalse);
    });
  });

  group('forgot password', () {
    testWidgets('503 falls back to the support address', (tester) async {
      await setUp(
        tester,
        (o) => o.path == '/auth/forgot-password'
            ? const Reply(503)
            : const Reply(200, {}),
      );
      await pumpRouted(tester, Routes.forgotPassword);
      await tester.enterText(find.byType(TextField), 'sam@example.com');
      await tester.pump();
      await tapAndWait(tester, find.text('Email me a code'));
      expect(
        find.textContaining(
          'Resetting a password by email isn’t switched on yet.',
        ),
        findsOneWidget,
      );
      expect(find.text(supportEmail), findsOneWidget);
    });

    testWidgets(
      'code step: digits only, server detail on the password, code errors on the code',
      (tester) async {
        var reply = const Reply(400, {
          'detail': 'That password is too common.',
        });
        await setUp(
          tester,
          (o) =>
              o.path == '/auth/reset-password' ? reply : const Reply(200, {}),
        );
        await pumpRouted(tester, Routes.forgotPassword);
        await tester.enterText(find.byType(TextField), 'Sam@Example.com');
        await tester.pump();
        await tapAndWait(tester, find.text('Email me a code'));
        expect(
          find.text(
            'If sam@example.com has an account, we’ve emailed it a six-digit code.',
          ),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextField).at(0), '12-34-56');
        await tester.enterText(find.byType(TextField).at(1), 'password1');
        await tester.pump();
        await tapAndWait(tester, find.text('Save and sign in'));
        expect(find.text('That password is too common.'), findsOneWidget);

        reply = const Reply(400, {'detail': 'Invalid or expired code'});
        await tapAndWait(tester, find.text('Save and sign in'));
        expect(
          find.text('That code isn’t right or has run out. Ask for a new one.'),
          findsOneWidget,
        );
      },
    );
  });

  group('no overflow', () {
    final pages = {
      'welcome': Routes.welcome,
      'intro': Routes.intro,
      'login': Routes.login,
      'register': Routes.register,
      'forgot password': Routes.forgotPassword,
      'verify email': Routes.verifyEmail,
      'consent': Routes.consent,
    };
    for (final size in [phone, narrow]) {
      for (final p in pages.entries) {
        testWidgets(
          '${p.key} at ${size.width.toInt()}×${size.height.toInt()}',
          (tester) async {
            await setUp(tester, (_) => const Reply(200, {}));
            await pumpRouted(tester, p.value, size: size);
            expect(tester.takeException(), isNull);
          },
        );
      }
      testWidgets('register email form at ${size.width.toInt()}', (
        tester,
      ) async {
        await setUp(tester, (_) => const Reply(200, {}));
        await pumpRouted(tester, '${Routes.register}?with=email', size: size);
        expect(find.text('Sign up'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
