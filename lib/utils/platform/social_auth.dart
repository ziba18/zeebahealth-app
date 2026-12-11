// Sign in with Apple / Google (port of rn_legacy/lib/socialAuth.ts).
//
// Two layers:
//  * appleCredential() / googleCredential(): the platform sheet only. They return the tokens the server needs,
//    null when she cancelled, and throw SocialAuthException (message safe to show) on failure.
//  * signInWithApple(user) / signInWithGoogle(user): the RN functions: get the credential, then sign in
//    through UserBloc. Resolve to (signedIn, error); a cancel is (false, null), not an error.
//
// Web: Google needs its own rendered button there (google_sign_in's web build can't start sign-in from our
// button) and the web build is only the design preview, so it behaves like the RN web stub: an error saying
// it needs the app. Apple: iOS only, like RN ([appleSignInAvailable] is false elsewhere; hide the button).
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:zeeba_shared/zeeba_shared.dart' show ApiError;

import '../../blocs/user_bloc.dart';
import '../config.dart';

class SocialCredential {
  final String idToken;

  /// Google only: its iOS ID tokens carry an `at_hash` claim the backend checks against this.
  final String? accessToken;
  final String? displayName;
  const SocialCredential({
    required this.idToken,
    this.accessToken,
    this.displayName,
  });
}

class SocialAuthException implements Exception {
  final String message;
  const SocialAuthException(this.message);
  @override
  String toString() => message;
}

/// Show the Apple button only where this is true (iOS).
bool get appleSignInAvailable =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

const _googleNeedsApp =
    'Google Sign-In requires a dev or release build of Zeeba Health.';
const _googleScopes = ['profile', 'email'];

String? _buildFullName(String? given, String? family) {
  final joined = [
    (given ?? '').trim(),
    (family ?? '').trim(),
  ].where((s) => s.isNotEmpty).join(' ');
  return joined.isEmpty ? null : joined;
}

Future<SocialCredential?> appleCredential() async {
  if (!appleSignInAvailable) {
    throw const SocialAuthException('Apple Sign In is only available on iOS');
  }
  try {
    final c = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.fullName,
        AppleIDAuthorizationScopes.email,
      ],
    );
    final token = c.identityToken;
    if (token == null || token.isEmpty) {
      throw const SocialAuthException('No identity token received from Apple');
    }
    // Apple only returns the user's full name on the FIRST sign-in: pass it along so the backend can seed
    // the profile on account creation.
    return SocialCredential(
      idToken: token,
      displayName: _buildFullName(c.givenName, c.familyName),
    );
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) {
      return null; // user cancelled: not an error
    }
    throw SocialAuthException(e.message);
  } on PlatformException catch (e) {
    // ASAuthorizationError 1000 / authorization-error/unknown: capability missing,
    // wrong team provisioning, or Sign in with Apple not enabled for the App ID.
    if (e.code.contains('authorization-error') ||
        (e.message?.contains('AuthorizationError') ?? false)) {
      throw const SocialAuthException(
        'Sign in with Apple is not set up for this build. '
        'Enable “Sign in with Apple” for com.zeebahealth.app in the Apple Developer '
        'account, then rebuild so Runner.entitlements is signed into the app.',
      );
    }
    throw SocialAuthException(e.message ?? 'Apple Sign-In failed.');
  }
}

/// The OAuth client ids one build signs in to Google with (Google Cloud Console → Credentials).
/// The web id is the "server" client: the audience of the ID token our backend checks.
class GoogleClientIds {
  const GoogleClientIds({this.ios = '', this.android = '', this.web = ''});

  /// What this build was given (dart_defines.json).
  static const fromConfig = GoogleClientIds(
    ios: Config.googleIosClientId,
    android: Config.googleAndroidClientId,
    web: Config.googleWebClientId,
  );

  final String ios;
  final String android;
  final String web;

  /// The platform's own client id; '' where there is none (desktop, or not set).
  String native(TargetPlatform platform) => switch (platform) {
    TargetPlatform.iOS => ios,
    TargetPlatform.android => android,
    _ => '',
  };
}

/// '1018190665932-abc….apps.googleusercontent.com' → '1018190665932', the number of the Google Cloud project
/// the client belongs to. Null when [clientId] is not shaped like a client id.
String? googleProjectNumber(String clientId) =>
    RegExp(r'^(\d+)-[a-z0-9]+\.apps\.googleusercontent\.com$')
        .firstMatch(clientId.trim())
        ?.group(1);

const _googleNotSetUp =
    'Google Sign-In is not set up correctly for this build. '
    'Use your email for now.';

/// What is wrong with this build's Google client ids on [platform], or null when they can work.
///
/// Checked before the native SDK is called, for two reasons:
///  * iOS Google Sign-In aborts the process (uncaught NSException) when no client id is set at all;
///  * Google refuses the sign-in with `invalid_audience` ("The audience client and the client need to be in
///    the same project") when the platform's client id and the web id come from different Google Cloud
///    projects. That only shows after she has picked her account, as a wall of error text.
String? googleConfigProblem(GoogleClientIds ids, TargetPlatform platform) {
  if (ids.web.isEmpty) {
    return 'Google Sign-In is not configured for this build. '
        'Add GOOGLE_WEB_CLIENT_ID to dart_defines.json '
        '(see dart_defines.json.example) and restart with '
        '--dart-define-from-file=dart_defines.json.';
  }
  final name = switch (platform) {
    TargetPlatform.iOS => 'IOS',
    TargetPlatform.android => 'ANDROID',
    _ => null,
  };
  if (name == null) return null; // desktop: the web id alone
  final native = ids.native(platform);
  if (native.isEmpty) {
    return 'Google Sign-In is not configured for this build. '
        'Add GOOGLE_${name}_CLIENT_ID and GOOGLE_WEB_CLIENT_ID to dart_defines.json '
        '(see dart_defines.json.example)'
        '${platform == TargetPlatform.iOS ? ', run scripts/sync_google_signin_ios.sh,' : ''} '
        'and restart with --dart-define-from-file=dart_defines.json.';
  }
  final nativeProject = googleProjectNumber(native);
  final webProject = googleProjectNumber(ids.web);
  if (nativeProject != null &&
      webProject != null &&
      nativeProject != webProject) {
    return '$_googleNotSetUp (GOOGLE_${name}_CLIENT_ID is from Google Cloud project '
        '$nativeProject and GOOGLE_WEB_CLIENT_ID from $webProject: both must come from the same project.)';
  }
  return null;
}

Future<void>? _googleInit;

/// Tests only: forget that the SDK was configured, so the next sign-in configures it again.
@visibleForTesting
void resetGoogleSignInForTest() => _googleInit = null;

// Configure once. The web client id is the backend's token audience, so it is the server client id on every
// platform; iOS/Android also need their own native client ids.
Future<void> _ensureGoogle(GoogleClientIds ids) {
  final problem = googleConfigProblem(ids, defaultTargetPlatform);
  if (problem != null) throw SocialAuthException(problem);
  final native = ids.native(defaultTargetPlatform);
  return _googleInit ??= GoogleSignIn.instance
      .initialize(
        clientId: native.isEmpty ? null : native,
        serverClientId: ids.web,
      )
      .catchError((Object e) {
        _googleInit = null; // a failed start must not be remembered: let the next tap try again
        throw e;
      });
}

/// The Google account sheet. [ids] and [isWeb] are parameters only so tests can stand in for each platform.
Future<SocialCredential?> googleCredential({
  GoogleClientIds ids = GoogleClientIds.fromConfig,
  bool isWeb = kIsWeb,
}) async {
  if (isWeb) throw const SocialAuthException(_googleNeedsApp);
  try {
    await _ensureGoogle(ids);
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw const SocialAuthException(_googleNeedsApp);
    }
    final account = await GoogleSignIn.instance.authenticate(
      scopeHint: _googleScopes,
    );
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const SocialAuthException('No identity token received from Google');
    }
    // Google's iOS ID tokens carry an `at_hash` claim; the backend checks it against the access token, so
    // send that too. Never prompts again here: null when the platform would need to ask.
    String? accessToken;
    try {
      accessToken = (await account.authorizationClient.authorizationForScopes(
        _googleScopes,
      ))?.accessToken;
    } catch (_) {}
    // Google returns the display name on every sign-in; the backend only uses it to seed a profile that
    // doesn't have a name yet, so it's safe to pass along on every call without clobbering an edited name.
    return SocialCredential(
      idToken: idToken,
      accessToken: accessToken,
      displayName: account.displayName,
    );
  } on GoogleSignInException catch (e) {
    // Cancellation isn't an error, just a no-op return.
    if (e.code == GoogleSignInExceptionCode.canceled) return null;
    throw SocialAuthException(e.description ?? 'Google Sign-In failed.');
  } on PlatformException catch (e) {
    // What the native SDK could not put into a GoogleSignInException (e.g. Google's token server refusing the
    // request). Its text is a dump of nested native errors: keep that for the run console, not for her.
    if (kDebugMode) debugPrint('Google Sign-In: $e');
    if ('${e.code} ${e.message}'.contains('invalid_audience')) {
      throw const SocialAuthException(_googleNotSetUp);
    }
    throw const SocialAuthException(
      'Google could not finish signing you in. Try again, or use your email instead.',
    );
  }
}

typedef SocialSignInResult = ({bool signedIn, Object? error});

Future<SocialSignInResult> signInWithApple(UserBloc user) async {
  try {
    final c = await appleCredential();
    if (c == null) return (signedIn: false, error: null);
    await user.loginWithApple(c.idToken, c.displayName);
    return (signedIn: true, error: null);
  } catch (e) {
    return (signedIn: false, error: e);
  }
}

/// [credential] is a parameter only so tests can stand in for the account sheet.
Future<SocialSignInResult> signInWithGoogle(
  UserBloc user, {
  Future<SocialCredential?> Function() credential = googleCredential,
}) async {
  SocialCredential? c;
  try {
    c = await credential();
    if (c == null) return (signedIn: false, error: null);
    await user.loginWithGoogle(
      c.idToken,
      displayName: c.displayName,
      accessToken: c.accessToken,
    );
    return (signedIn: true, error: null);
  } catch (e) {
    // Google gave the phone a token and OUR server refused it (401). The server keeps the reason to itself,
    // so in a debug run say what the token looks like: almost always its audience is not in the server's
    // GOOGLE_WEB_CLIENT_ID list. Never the token itself, and nothing that identifies her.
    if (kDebugMode && c != null && e is ApiError && e.status == 401) {
      debugPrint(
        'Google sign-in refused by the server: ${googleTokenFacts(c)}',
      );
    }
    return (signedIn: false, error: e);
  }
}

/// What a developer needs to know about a Google ID token the server refused: who it was issued for, and the
/// claims the server checks. Client ids are public; the email, name and the token itself are left out.
@visibleForTesting
String googleTokenFacts(
  SocialCredential c, {
  String webClientId = Config.googleWebClientId,
}) {
  try {
    final part = c.idToken.split('.')[1];
    final claims = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(part))),
    ) as Map<String, dynamic>;
    final aud = '${claims['aud']}';
    final facts = [
      'aud=$aud',
      aud == webClientId
          ? 'aud matches GOOGLE_WEB_CLIENT_ID of this build: add that id to the SERVER\'s '
                'GOOGLE_WEB_CLIENT_ID (comma-separated list) if it is not there'
          : 'aud is NOT this build\'s GOOGLE_WEB_CLIENT_ID ($webClientId)',
      'iss=${claims['iss']}',
      'email_verified=${claims['email_verified']}',
      claims['at_hash'] == null
          ? 'no at_hash'
          : 'at_hash present, access token ${c.accessToken == null ? 'NOT sent (server will refuse)' : 'sent'}',
    ];
    return facts.join('; ');
  } catch (_) {
    return 'the token could not be read';
  }
}
