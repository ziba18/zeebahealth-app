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
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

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

/// False on web (see the note at the top). The button may still be shown; tapping it explains.
bool get googleSignInAvailable => !kIsWeb;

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

Future<void>? _googleInit;

/// iOS Google Sign-In aborts the process (uncaught NSException) when neither
/// `--dart-define=GOOGLE_IOS_CLIENT_ID` nor `GIDClientID` in Info.plist is set.
/// Check the Dart defines here before calling into the native SDK.
void _ensureGoogleConfiguredForPlatform() {
  if (Config.googleWebClientId.isEmpty) {
    throw const SocialAuthException(
      'Google Sign-In is not configured for this build. '
      'Add GOOGLE_WEB_CLIENT_ID to dart_defines.json '
      '(see dart_defines.json.example) and restart with '
      '--dart-define-from-file=dart_defines.json.',
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS &&
      Config.googleIosClientId.isEmpty) {
    throw const SocialAuthException(
      'Google Sign-In is not configured for this build. '
      'Add GOOGLE_IOS_CLIENT_ID and GOOGLE_WEB_CLIENT_ID to dart_defines.json '
      '(see dart_defines.json.example), run scripts/sync_google_signin_ios.sh, '
      'and restart with --dart-define-from-file=dart_defines.json.',
    );
  }
  if (defaultTargetPlatform == TargetPlatform.android &&
      Config.googleAndroidClientId.isEmpty) {
    throw const SocialAuthException(
      'Google Sign-In is not configured for this build. '
      'Add GOOGLE_ANDROID_CLIENT_ID and GOOGLE_WEB_CLIENT_ID to dart_defines.json '
      '(see dart_defines.json.example) and restart with '
      '--dart-define-from-file=dart_defines.json.',
    );
  }
}

String? get _googleNativeClientId {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return Config.googleIosClientId.isEmpty ? null : Config.googleIosClientId;
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return Config.googleAndroidClientId.isEmpty
        ? null
        : Config.googleAndroidClientId;
  }
  return null;
}

// Configure once. The web client id is the backend's token audience, so it is the server client id on every
// platform; iOS/Android also need their own native client ids.
Future<void> _ensureGoogle() {
  _ensureGoogleConfiguredForPlatform();
  return _googleInit ??= GoogleSignIn.instance.initialize(
    clientId: _googleNativeClientId,
    serverClientId: Config.googleWebClientId.isEmpty
        ? null
        : Config.googleWebClientId,
  );
}

Future<SocialCredential?> googleCredential() async {
  if (!googleSignInAvailable) throw const SocialAuthException(_googleNeedsApp);
  try {
    await _ensureGoogle();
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

Future<SocialSignInResult> signInWithGoogle(UserBloc user) async {
  try {
    final c = await googleCredential();
    if (c == null) return (signedIn: false, error: null);
    await user.loginWithGoogle(
      c.idToken,
      displayName: c.displayName,
      accessToken: c.accessToken,
    );
    return (signedIn: true, error: null);
  } catch (e) {
    return (signedIn: false, error: e);
  }
}
