// Integration: signing up, agreeing to consent, the four onboarding questions, signing in, a wrong password,
// resetting a password, email verification and signing out, through the real router and its redirects.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/config.dart';
import 'package:zeebahealth/utils/locator.dart';

import 'support/app.dart';

void main() {
  initIntegration();

  flow(
    'new account: welcome → intro → sign up → consent → onboarding → Today',
    (tester) async {
      final server = FakeServer(email: 'old@example.com');
      final router = await launchApp(tester, server, signedIn: false);
      await expectPath(tester, router, Routes.welcome);
      expect(find.text('Your symptoms,\non the record.'), findsOneWidget);

      // Intro pages.
      await tapText(tester, 'Get started');
      await expectPath(tester, router, Routes.intro);
      expect(
        find.text('Say or type how you feel. We add the date.'),
        findsOneWidget,
      );
      await tapText(tester, 'Next');
      expect(
        find.text('See how often, and how bad, in clear charts.'),
        findsOneWidget,
      );
      await tapText(tester, 'Next');
      expect(find.text('Take one clear page to your doctor.'), findsOneWidget);
      await tapText(tester, 'Continue');

      // Sign up with email.
      await expectPath(tester, router, Routes.register);
      expect(find.text('Create your account'), findsOneWidget);
      await tapText(tester, 'Continue with email');
      await typeInto(tester, 0, 'Sam@Example.com');
      await typeInto(tester, 1, 'password1');
      await tapText(tester, 'Create account');
      expect(server.sent('POST', '/auth/register').single.body, {
        'email': 'sam@example.com',
        'password': 'password1',
      });

      // Consent comes before any health data, and needs both switches.
      await expectPath(tester, router, Routes.consent);
      expect(find.text('Your health information'), findsOneWidget);
      await tapText(tester, 'Agree and continue');
      expect(server.sent('POST', '/auth/consent'), isEmpty);
      await tapText(tester, 'I am 16 or over');
      await tapText(
        tester,
        'I agree to Zeeba Health storing the health information I record',
      );
      await tapText(tester, 'Agree and continue');
      expect(server.sent('POST', '/auth/consent').single.body, {
        'version': consentVersion,
      });

      // The first conversation: her name typed, the rest chosen.
      await expectPath(tester, router, Routes.onboardingChat);
      expect(find.text('What should I call you?'), findsOneWidget);
      await typeInto(tester, 0, '  Sam ');
      await tapOn(tester, find.byKey(const ValueKey('chat-send')));
      for (final o in [
        '18_25',
        'yes',
        '4_5',
        'pain',
        'before',
        'none',
        'long_hours',
        '1_2',
        'predict',
      ]) {
        await tapOn(tester, find.byKey(ValueKey('option-$o')));
      }
      await tapOn(tester, find.byKey(const ValueKey('chat-send')));
      await tapOn(tester, find.byKey(const ValueKey('option-choose_day')));
      await tapOn(tester, find.text('${parseKey(todayKey()).d}').last);
      await tapOn(tester, find.byKey(const ValueKey('option-09:00')));

      await expectPath(tester, router, Routes.onboardingPath);
      expect(server.profile['display_name'], 'Sam');
      expect(server.profile['onboarding_complete'], true);
      expect(reminderSyncs, [(true, '09:00')]);
      expect(locator<PeriodToolBloc>().isOn, isTrue);
      final period = server.records.single;
      expect(period['kind'], 'period_day');
      expect((period['data'] as Map)['date'], todayKey());
      await tapText(tester, 'Go to Today');
      await expectPath(tester, router, Routes.today);
      expectNoErrors(tester, 'sign-up flow');
    },
  );

  flow('people without periods: never asked why, no period tool', (
    tester,
  ) async {
    final server = FakeServer(profile: {'id': 'u1', 'display_name': 'Sam'});
    final router = await launchApp(tester, server);
    await expectPath(tester, router, Routes.onboardingChat);
    for (final o in [
      '18_25',
      'stopped',
      'tired',
      'all_time',
      'none',
      'home',
      'none',
      'patterns',
    ]) {
      await tapOn(tester, find.byKey(ValueKey('option-$o')));
    }
    await tapOn(tester, find.byKey(const ValueKey('chat-send')));
    await tapOn(tester, find.byKey(const ValueKey('option-no')));
    await expectPath(tester, router, Routes.onboardingPath);
    expect(locator<PeriodToolBloc>().isOn, isFalse);
    expect(server.records, isEmpty);
    expect(reminderSyncs, [(false, '20:00')]);
    expectNoErrors(tester);
  });

  flow('sign in: empty form, wrong password, then the right one → Today', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    final router = await launchApp(tester, server, signedIn: false);
    await expectPath(tester, router, Routes.welcome);
    router.go(Routes.login);
    await settle(tester);

    await tapText(tester, 'Sign in');
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await typeInto(tester, 0, 'sam@example.com');
    await typeInto(tester, 1, 'wrong-password');
    await tapText(tester, 'Sign in');
    expect(find.text('The email or password is not right.'), findsOneWidget);
    expect(currentPath(router), Routes.login);

    await typeInto(tester, 1, 'password1');
    await tapText(tester, 'Sign in');
    await expectPath(tester, router, Routes.today);
    expect(locator<UserBloc>().session, isNotNull);
    expectNoErrors(tester);
  });

  flow('no connection: sign-in says so and stays put', (tester) async {
    final server = FakeServer.onboarded();
    final router = await launchApp(tester, server, signedIn: false);
    router.go(Routes.login);
    await settle(tester);
    server.offline = true;
    await typeInto(tester, 0, 'sam@example.com');
    await typeInto(tester, 1, 'password1');
    await tapText(tester, 'Sign in');
    expect(
      find.text(
        'We couldn’t sign you in. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(currentPath(router), Routes.login);
  });

  flow('forgot password: code by email, new password, signed in', (
    tester,
  ) async {
    final server = FakeServer.onboarded();
    final router = await launchApp(tester, server, signedIn: false);
    router.go(Routes.forgotPassword);
    await settle(tester);
    await typeInto(tester, 0, 'Sam@Example.com');
    await tapText(tester, 'Email me a code');
    expect(
      find.text(
        'If sam@example.com has an account, we’ve emailed it a six-digit code.',
      ),
      findsOneWidget,
    );
    await typeInto(tester, 0, '999999');
    await typeInto(tester, 1, 'newpassword1');
    await tapText(tester, 'Save and sign in');
    expect(
      find.text('That code isn’t right or has run out. Ask for a new one.'),
      findsOneWidget,
    );
    await typeInto(tester, 0, FakeServer.code);
    await tapText(tester, 'Save and sign in');
    await expectPath(tester, router, Routes.today);
    expect(server.password, 'newpassword1');
    expectNoErrors(tester);
  });

  flow('email verification gates the app until the right code', (tester) async {
    final server = FakeServer.onboarded()..verificationRequired = true;
    final router = await launchApp(tester, server);
    await expectPath(tester, router, Routes.verifyEmail);
    expect(
      find.text('We sent a six-digit code to sam@example.com.'),
      findsOneWidget,
    );
    await typeInto(tester, 0, '000000');
    await tapText(tester, 'Confirm email');
    expect(
      find.text('That code isn’t right or has run out. Ask for a new one.'),
      findsOneWidget,
    );
    await typeInto(tester, 0, FakeServer.code);
    await tapText(tester, 'Confirm email');
    await expectPath(tester, router, Routes.today);
  });

  flow('consent "Not now" signs out to welcome', (tester) async {
    final server = FakeServer.onboarded()..consented = false;
    final router = await launchApp(tester, server);
    await expectPath(tester, router, Routes.consent);
    await tapText(tester, 'Not now, sign me out');
    await expectPath(tester, router, Routes.welcome);
    expect(locator<UserBloc>().session, isNull);
  });

  flow('a returning, onboarded user opens straight on Today', (tester) async {
    final router = await launchApp(tester, FakeServer.onboarded());
    await expectPath(tester, router, Routes.today);
    expectNoErrors(tester);
  });
}
