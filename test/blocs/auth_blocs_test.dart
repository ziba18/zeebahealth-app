import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/consent_bloc.dart';
import 'package:zeebahealth/blocs/forgot_password_bloc.dart';
import 'package:zeebahealth/blocs/login_bloc.dart';
import 'package:zeebahealth/blocs/onboarding_last_period_bloc.dart';
import 'package:zeebahealth/blocs/onboarding_ready_bloc.dart';
import 'package:zeebahealth/blocs/onboarding_reminders_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/register_bloc.dart';
import 'package:zeebahealth/blocs/social_auth_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/blocs/verify_email_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/router/sign_in_route.dart';
import 'package:zeebahealth/utils/config.dart';

import '../support/fakes.dart';

const _tokens = {'access_token': 'a', 'refresh_token': 'r'};
const _me = {
  'id': 'u1',
  'email': 'sam@example.com',
  'health_consent_version': consentVersion,
};
const _profile = {
  'id': 'u1',
  'display_name': 'Sam',
  'onboarding_complete': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;
  late List<({String method, String path, Object? body})> log;

  Future<UserBloc> start(
    Reply? Function(String method, String path) server,
  ) async {
    log = [];
    dm = await testDataManager();
    await dm.hive.prefs.put('zeeba_install_marker', '1');
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      log.add((method: o.method, path: o.path, body: o.data));
      return server(o.method, o.path) ??
          switch (o.path) {
            '/auth/me' => const Reply(200, _me),
            '/me' => const Reply(200, _profile),
            _ => const Reply(200, {}),
          };
    });
    return UserBloc(dm);
  }

  tearDown(disposeTestStorage);

  group('routeForSignIn', () {
    test('maps every step to its route, in the RN order', () {
      expect(
        routeForSignIn(null, const AuthUser({'verification_required': true})),
        RouteNames.verifyEmail,
      );
      expect(
        routeForSignIn(null, const AuthUser({'health_consent_version': 'old'})),
        RouteNames.consent,
      );
      expect(
        routeForSignIn(const Profile(_profile), const AuthUser(_me)),
        RouteNames.today,
      );
      expect(
        routeForSignIn(
          const Profile({'display_name': 'a1b2'}),
          const AuthUser(_me),
        ),
        RouteNames.onboardingName,
      );
      expect(
        routeForSignIn(
          const Profile({'display_name': 'Sam'}),
          const AuthUser(_me),
        ),
        RouteNames.onboardingBasics,
      );
    });
  });

  group('LoginBloc', () {
    test('validates before calling the server', () async {
      final user = await start((_, _) => null);
      final b = LoginBloc(dm, user);
      expect(await b.submit(), isNull);
      expect(b.emailError, 'auth.enter_email');
      expect(b.passwordError, 'auth.enter_password');
      b
        ..setEmail('nope')
        ..setPassword('x');
      expect(await b.submit(), isNull);
      expect(b.emailError, 'auth.bad_email');
      expect(log, isEmpty);
    });

    test(
      '401 → wrong password; other failures → connection copy; success → route',
      () async {
        var reply = const Reply(401, {'detail': 'bad'});
        final user = await start((m, p) => p == '/auth/login' ? reply : null);
        final b = LoginBloc(dm, user)
          ..setEmail(' Sam@Example.com ')
          ..setPassword('password1');
        expect(await b.submit(), isNull);
        expect(b.passwordError, 'auth.login_wrong');
        expect(b.loading, isFalse);

        reply = const Reply(500);
        expect(await b.submit(), isNull);
        expect(b.error, 'auth.login_failed');

        reply = const Reply(200, _tokens);
        expect(await b.submit(), RouteNames.today);
        expect(log.lastWhere((r) => r.path == '/auth/login').body, {
          'email': 'sam@example.com',
          'password': 'password1',
        });
      },
    );
  });

  test('RegisterBloc: password rules and an email already in use', () async {
    final user = await start(
      (m, p) =>
          p == '/auth/register' ? const Reply(400, {'detail': 'exists'}) : null,
    );
    final b = RegisterBloc(dm, user)
      ..setEmail('sam@example.com')
      ..setPassword('short');
    expect(await b.submit(), isNull);
    expect(b.passwordError, 'auth.password_short');
    b.setPassword('password1');
    expect(await b.submit(), isNull);
    expect(b.emailError, 'auth.email_taken');
  });

  test(
    'ConsentBloc posts the current consentVersion and stores the returned user',
    () async {
      final user = await start(
        (m, p) => p == '/auth/consent'
            ? Reply(200, {..._me, 'email': 'new@x.com'})
            : null,
      );
      final b = ConsentBloc(dm, user);
      expect(await b.accept(), isNull, reason: 'both switches start off');
      expect(log, isEmpty);
      b
        ..setAdult(true)
        ..setAgree(true);
      await b.accept();
      expect(log.single.body, {'version': consentVersion});
      expect(user.user!.email, 'new@x.com');
    },
  );

  test(
    'VerifyEmailBloc: code is digits only, six at most; resend 429 copy',
    () async {
      final user = await start(
        (m, p) => p == '/auth/verify-email/resend' ? const Reply(429) : null,
      );
      final b = VerifyEmailBloc(dm, user)..setCode('1a2-3 4567');
      expect(b.code, '123456');
      await b.resend();
      expect(b.error, 'auth.verify_asked_several');
    },
  );

  group('ForgotPasswordBloc', () {
    test('503 → unavailable; 429 → asked several times', () async {
      var reply = const Reply(503);
      final user = await start(
        (m, p) => p == '/auth/forgot-password' ? reply : null,
      );
      final b = ForgotPasswordBloc(dm, user)..setEmail('Sam@Example.com');
      await b.requestCode();
      expect(b.step, ForgotStep.unavailable);
      reply = const Reply(429);
      b.step = ForgotStep.email;
      await b.requestCode();
      expect(b.error, 'auth.asked_several');
    });

    test('a 400 that mentions the code marks the code; any other 400 detail goes on the password', () async {
      var reply = const Reply(400, {'detail': 'Code expired'});
      final user = await start(
        (m, p) => p == '/auth/reset-password' ? reply : null,
      );
      final b = ForgotPasswordBloc(dm, user)
        ..setCode('123456')
        ..setPassword('password1');
      await b.finish();
      expect(b.codeError, 'auth.code_wrong');
      reply = const Reply(400, {'detail': 'Too common.'});
      await b.finish();
      expect(b.passwordDetail, 'Too common.');
    });
  });

  test('SocialAuthBloc: preview explains; a failure names the provider; success routes', () async {
    final user = await start((_, _) => null);
    String note(SocialProvider p) => 'note ${p.name}';
    String failed(SocialProvider p, String m) => '${p.name}: $m';

    final preview = SocialAuthBloc(dm, user, previewWeb: true);
    expect(
      await preview.signIn(
        SocialProvider.apple,
        previewNote: note,
        failed: failed,
      ),
      isNull,
    );
    expect(preview.note, 'note apple');

    final failing = SocialAuthBloc(
      dm,
      user,
      google: (_) async => (signedIn: false, error: 'boom'),
      previewWeb: false,
    );
    expect(
      await failing.signIn(
        SocialProvider.google,
        previewNote: note,
        failed: failed,
      ),
      isNull,
    );
    expect(failing.error, 'google: boom');

    final ok = SocialAuthBloc(
      dm,
      user,
      apple: (u) async {
        await u.login('a@b.co', 'x');
        return (signedIn: true, error: null);
      },
      previewWeb: false,
    );
    dm.api.dio.httpClientAdapter = ScriptedAdapter(
      (o) => switch (o.path) {
        '/auth/login' => const Reply(200, _tokens),
        '/auth/me' => const Reply(200, _me),
        _ => const Reply(200, _profile),
      },
    );
    expect(
      await ok.signIn(SocialProvider.apple, previewNote: note, failed: failed),
      RouteNames.today,
    );
  });

  test('OnboardingLastPeriodBloc: "No" turns the tool off and moves on; "Yes" asks for the date', () async {
    await start((_, _) => null);
    final records = RecordsBloc(dm);
    final tool = PeriodToolBloc(dm, records);
    final b = OnboardingLastPeriodBloc(dm, records, tool);
    expect(b.answered(), isFalse, reason: 'nothing chosen yet');
    b.setAnswer(PeriodAnswer.no);
    expect(b.answered(), isTrue);
    expect(tool.choice, 'off');
    b.setAnswer(PeriodAnswer.yes);
    expect(b.answered(), isFalse);
    expect(b.askDate, isTrue);
    expect(tool.choice, 'on');
    b.choose('2999-01-01');
    expect(b.selected, isNull);
    expect(b.error, 'onboarding.future_day');
  });

  test('OnboardingRemindersBloc: saves the chosen time, syncs the reminder, finishes onboarding', () async {
    final user = await start((_, _) => null);
    final synced = <String>[];
    final b = OnboardingRemindersBloc(
      dm,
      user,
      sync: (on, at) async => synced.add('$on $at'),
    )..toggleTime('14:00');
    expect(await b.finish(true), isTrue);
    expect(log.firstWhere((r) => r.method == 'PATCH').body, {
      'notifications_enabled': true,
      'daily_log_reminder_enabled': true,
      'daily_log_reminder_time': '14:00',
      'onboarding_complete': true,
    });
    expect(synced, ['true 14:00']);
    b.toggleTime('14:00');
    expect(
      b.time,
      isNull,
      reason: 'tapping the chosen time again un-chooses it',
    );
  });

  test('OnboardingReadyBloc: three ticks, then one celebration (Reduce Motion: at once)', () async {
    final user = await start((_, _) => null);
    final reduced = OnboardingReadyBloc(dm, user)..start(reduceMotion: true);
    expect((reduced.ticked, reduced.done, reduced.fire), (3, true, 1));

    final b = OnboardingReadyBloc(dm, user)..start(reduceMotion: false);
    expect(b.done, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(b.ticked, 1);
    await Future<void>.delayed(const Duration(milliseconds: 1700));
    expect((b.ticked, b.done, b.fire), (3, true, 1));
    b.dispose();
  });
}
