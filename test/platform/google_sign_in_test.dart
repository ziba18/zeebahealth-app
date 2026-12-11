import 'dart:convert';

// Google sign-in on every platform the app is built for: iOS, Android, desktop and the web preview.
//
// The native Google SDK is replaced by [FakeGoogle] (the plugin's own platform interface), the platform by
// debugDefaultTargetPlatformOverride, and the build's client ids by a [GoogleClientIds] value, so each test
// says exactly which build it stands for. Nothing here talks to Google or to our server.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/config.dart';
import 'package:zeebahealth/utils/platform/social_auth.dart';

import '../support/fakes.dart';

// One Google Cloud project (111) with a client for each platform, and a web client from another (999).
const _ios = '111-iosiosios.apps.googleusercontent.com';
const _android = '111-androidandroid.apps.googleusercontent.com';
const _web = '111-webwebweb.apps.googleusercontent.com';
const _otherProjectWeb = '999-webwebweb.apps.googleusercontent.com';
const _ids = GoogleClientIds(ios: _ios, android: _android, web: _web);

const _sam = GoogleSignInUserData(
  email: 'sam@example.com',
  id: 'g-1',
  displayName: 'Sam Example',
);

/// Stands in for the native Google SDK.
class FakeGoogle extends GoogleSignInPlatform {
  final inits = <InitParameters>[];
  int sheets = 0;

  /// Thrown by the next start of the SDK, once.
  Object? initError;

  /// Thrown when the account sheet is opened (a cancel, Google refusing, …).
  Object? sheetError;
  String? idToken = 'id-token';

  /// The access token the SDK hands over without asking again; null = it would have to ask.
  String? accessToken = 'access-token';
  Object? accessTokenError;
  bool canAuthenticate = true;

  @override
  Future<void> init(InitParameters params) async {
    inits.add(params);
    final e = initError;
    initError = null;
    if (e != null) throw e;
  }

  @override
  bool supportsAuthenticate() => canAuthenticate;

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    sheets++;
    if (sheetError != null) throw sheetError!;
    return AuthenticationResults(
      user: _sam,
      authenticationTokens: AuthenticationTokenData(idToken: idToken),
    );
  }

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async {
    if (accessTokenError != null) throw accessTokenError!;
    // The app must never open a second Google prompt just to get the access token.
    expect(params.request.promptIfUnauthorized, isFalse);
    final t = accessToken;
    return t == null ? null : ClientAuthorizationTokenData(accessToken: t);
  }

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) => null;
  @override
  bool authorizationRequiresUserInteraction() => false;
  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;
  @override
  Future<void> signOut(SignOutParams params) async {}
  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

Matcher _failsWith(Object message) => throwsA(
  isA<SocialAuthException>().having((e) => e.message, 'message', message),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogle google;

  setUp(() {
    google = FakeGoogle();
    GoogleSignInPlatform.instance = google;
    resetGoogleSignInForTest();
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('googleProjectNumber', () {
    test('reads the project number in front of the dash', () {
      expect(googleProjectNumber(_ios), '111');
      expect(googleProjectNumber(' $_otherProjectWeb '), '999');
    });
    test('is null for anything that is not a client id', () {
      expect(googleProjectNumber(''), isNull);
      expect(googleProjectNumber('111-abc'), isNull);
      expect(googleProjectNumber('abc.apps.googleusercontent.com'), isNull);
    });
  });

  // The same behaviour is expected on both phones; only the platform's own client id differs.
  for (final (platform, name, nativeId) in [
    (TargetPlatform.iOS, 'IOS', _ios),
    (TargetPlatform.android, 'ANDROID', _android),
  ]) {
    group('${platform.name}:', () {
      setUp(() => debugDefaultTargetPlatformOverride = platform);

      test('starts the SDK with its own client id and the web id as the server client', () async {
        final c = await googleCredential(ids: _ids, isWeb: false);
        expect(google.inits.single.clientId, nativeId);
        expect(google.inits.single.serverClientId, _web);
        expect(c!.idToken, 'id-token');
        expect(c.accessToken, 'access-token');
        expect(c.displayName, 'Sam Example');
      });

      test('starts the SDK once, however often she signs in', () async {
        await googleCredential(ids: _ids, isWeb: false);
        await googleCredential(ids: _ids, isWeb: false);
        expect(google.inits, hasLength(1));
        expect(google.sheets, 2);
      });

      test('closing the Google sheet is not an error', () async {
        google.sheetError = const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
        );
        expect(await googleCredential(ids: _ids, isWeb: false), isNull);
      });

      test('client ids from two Google Cloud projects: says so before Google is opened', () async {
        // The TestFlight failure of 4 Dec 2026: Google answered invalid_audience ("The audience client and
        // the client need to be in the same project") after she had already picked her account.
        const mixed = GoogleClientIds(
          ios: _ios,
          android: _android,
          web: _otherProjectWeb,
        );
        await expectLater(
          googleCredential(ids: mixed, isWeb: false),
          _failsWith(
            allOf(
              contains('not set up correctly'),
              contains('GOOGLE_${name}_CLIENT_ID'),
              contains('111'),
              contains('999'),
            ),
          ),
        );
        expect(google.inits, isEmpty);
        expect(google.sheets, 0);
      });

      test('no client id for this platform: explains, SDK untouched', () async {
        // Matters most on iOS, where the SDK kills the app when it has no client id.
        await expectLater(
          googleCredential(ids: const GoogleClientIds(web: _web), isWeb: false),
          _failsWith(contains('GOOGLE_${name}_CLIENT_ID')),
        );
        expect(google.inits, isEmpty);
      });

      test('no web client id: explains, SDK untouched', () async {
        await expectLater(
          googleCredential(
            ids: const GoogleClientIds(ios: _ios, android: _android),
            isWeb: false,
          ),
          _failsWith(contains('GOOGLE_WEB_CLIENT_ID')),
        );
        expect(google.inits, isEmpty);
      });

      test('Google refusing the audience is put in plain words, not a native error dump', () async {
        google.sheetError = PlatformException(
          code: 'org.openid.appauth.oauth_token: -61440',
          message: 'invalid_audience: The audience client and the client need to be in the same project.',
          details: {'NSUnderlyingError': 'domain: org.openid.appauth…'},
        );
        await expectLater(
          googleCredential(ids: _ids, isWeb: false),
          _failsWith(
            allOf(
              contains('not set up correctly'),
              isNot(contains('PlatformException')),
              isNot(contains('openid')),
            ),
          ),
        );
      });

      test('any other native failure asks her to try again', () async {
        google.sheetError = PlatformException(code: 'network', message: 'x');
        await expectLater(
          googleCredential(ids: _ids, isWeb: false),
          _failsWith(
            allOf(contains('Try again'), isNot(contains('PlatformException'))),
          ),
        );
      });

      test("the SDK's own error keeps its description", () async {
        google.sheetError = const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError,
          description: 'Wrong SHA-1',
        );
        await expectLater(
          googleCredential(ids: _ids, isWeb: false),
          _failsWith('Wrong SHA-1'),
        );
      });

      test('no ID token from Google is an error', () async {
        google.idToken = null;
        await expectLater(
          googleCredential(ids: _ids, isWeb: false),
          _failsWith(contains('No identity token')),
        );
      });

      test('still signs in when the access token is not on offer', () async {
        google.accessToken = null;
        expect(
          (await googleCredential(ids: _ids, isWeb: false))!.accessToken,
          isNull,
        );
        google.accessTokenError = PlatformException(code: 'x');
        final c = await googleCredential(ids: _ids, isWeb: false);
        expect(c!.idToken, 'id-token');
        expect(c.accessToken, isNull);
      });

      test(
        'a device that cannot show the sheet says a real build is needed',
        () async {
          google.canAuthenticate = false;
          await expectLater(
            googleCredential(ids: _ids, isWeb: false),
            _failsWith(contains('requires a dev or release build')),
          );
          expect(google.sheets, 0);
        },
      );

      test(
        'a failed start is not remembered: the next tap starts again',
        () async {
          google.initError = const GoogleSignInException(
            code: GoogleSignInExceptionCode.unknownError,
            description: 'No connection',
          );
          await expectLater(
            googleCredential(ids: _ids, isWeb: false),
            _failsWith('No connection'),
          );
          expect(await googleCredential(ids: _ids, isWeb: false), isNotNull);
          expect(google.inits, hasLength(2));
        },
      );
    });
  }

  group('desktop (macOS):', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);

    test('needs only the web client id', () async {
      final c = await googleCredential(
        ids: const GoogleClientIds(web: _web),
        isWeb: false,
      );
      expect(google.inits.single.clientId, isNull);
      expect(google.inits.single.serverClientId, _web);
      expect(c!.idToken, 'id-token');
    });
  });

  group('web (the design preview):', () {
    test('explains that it needs the app, and never opens Google', () async {
      await expectLater(
        googleCredential(ids: _ids, isWeb: true),
        _failsWith(contains('requires a dev or release build')),
      );
      expect(google.inits, isEmpty);
      expect(google.sheets, 0);
    });
  });

  // The whole path: Google sheet → POST /auth/google → signed in.
  group('signInWithGoogle, to the server:', () {
    late DataManager dm;
    late List<({String path, Object? body})> sent;
    late int googleStatus;

    Future<UserBloc> start() async {
      sent = [];
      googleStatus = 200;
      dm = await testDataManager();
      await dm.hive.prefs.put('zeeba_install_marker', '1');
      dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
        sent.add((path: o.path, body: o.data));
        return switch (o.path) {
          '/auth/google' =>
            googleStatus == 200
                ? const Reply(200, {'access_token': 'a', 'refresh_token': 'r'})
                : Reply(googleStatus, const {'detail': 'Invalid Google token'}),
          '/auth/me' => const Reply(200, {
            'id': 'u1',
            'email': 'sam@example.com',
            'health_consent_version': consentVersion,
          }),
          '/me' => const Reply(200, {
            'id': 'u1',
            'display_name': 'Sam',
            'onboarding_complete': true,
          }),
          _ => const Reply(200, {}),
        };
      });
      return UserBloc(dm);
    }

    tearDown(disposeTestStorage);

    Future<SocialSignInResult> signIn(UserBloc user) => signInWithGoogle(
      user,
      credential: () => googleCredential(ids: _ids, isWeb: false),
    );

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      test(
        '${platform.name}: sends the ID token, access token and name, and she is signed in',
        () async {
          debugDefaultTargetPlatformOverride = platform;
          final user = await start();
          final res = await signIn(user);
          expect(res.error, isNull);
          expect(res.signedIn, isTrue);
          final post = sent.firstWhere((r) => r.path == '/auth/google');
          expect(post.body, {
            'id_token': 'id-token',
            'display_name': 'Sam Example',
            'access_token': 'access-token',
          });
          expect(user.session, isNotNull);
          expect(user.user?.id, 'u1');
        },
      );

      test('${platform.name}: closing the sheet sends nothing', () async {
        debugDefaultTargetPlatformOverride = platform;
        google.sheetError = const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
        );
        final user = await start();
        final res = await signIn(user);
        expect(res.signedIn, isFalse);
        expect(res.error, isNull);
        expect(sent.where((r) => r.path == '/auth/google'), isEmpty);
      });

      test(
        '${platform.name}: the server refusing the token is an error, not a sign-in',
        () async {
          debugDefaultTargetPlatformOverride = platform;
          final user = await start();
          googleStatus = 401;
          final res = await signIn(user);
          expect(res.signedIn, isFalse);
          expect(res.error, isNotNull);
          expect(user.session, isNull);
        },
      );
    }

    test(
      'web: an error that it needs the app; the server is never called',
      () async {
        final user = await start();
        final res = await signInWithGoogle(
          user,
          credential: () => googleCredential(ids: _ids, isWeb: true),
        );
        expect(res.signedIn, isFalse);
        expect('${res.error}', contains('requires a dev or release build'));
        expect(sent.where((r) => r.path == '/auth/google'), isEmpty);
      },
    );
  });

  test('a token the server refused is described for the developer, without the token or her email', () {
    String token(Map<String, dynamic> claims) =>
        'h.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll('=', '')}.s';
    final same = googleTokenFacts(
      SocialCredential(
        idToken: token({
          'aud': 'web-1.apps.googleusercontent.com',
          'iss': 'https://accounts.google.com',
          'email': 'someone@example.com',
          'email_verified': true,
        }),
      ),
      webClientId: 'web-1.apps.googleusercontent.com',
    );
    expect(same, contains('aud matches GOOGLE_WEB_CLIENT_ID of this build'));
    expect(same, contains('no at_hash'));
    expect(same, isNot(contains('someone@example.com')));

    final other = googleTokenFacts(
      SocialCredential(
        idToken: token({
          'aud': 'old.apps.googleusercontent.com',
          'at_hash': 'x',
        }),
      ),
      webClientId: 'web-1.apps.googleusercontent.com',
    );
    expect(other, contains('aud is NOT this build'));
    expect(other, contains('access token NOT sent'));
    expect(
      googleTokenFacts(const SocialCredential(idToken: 'garbage')),
      'the token could not be read',
    );
  });
}
