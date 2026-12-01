// Page bloc for the Apple / Google buttons (rn_legacy/components/auth/SocialAuthButtons.tsx state).
// The platform sheets live in utils/platform/social_auth.dart; this keeps which one is busy, the error and
// the design-preview note, and answers where to go after a sign-in.
import 'package:flutter/foundation.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import '../utils/config.dart';
import '../utils/platform/analytics.dart';
import '../utils/platform/social_auth.dart' as social;
import 'user_bloc.dart';

enum SocialProvider { apple, google }

typedef SocialSignIn = Future<social.SocialSignInResult> Function(
  UserBloc user,
);

class SocialAuthBloc extends BaseBloc {
  SocialAuthBloc(
    super.dataManager,
    this._user, {
    SocialSignIn? apple,
    SocialSignIn? google,
    bool? previewWeb,
  }) : _apple = apple ?? social.signInWithApple,
       _google = google ?? social.signInWithGoogle,
       previewWeb = previewWeb ?? (kIsWeb && isPreview);

  final UserBloc _user;
  final SocialSignIn _apple;
  final SocialSignIn _google;

  /// The web build is only the design preview: the Apple button is drawn there too, so the whole stack can be
  /// reviewed. It never signs anyone in (see [signIn]).
  final bool previewWeb;

  SocialProvider? busy;
  String error = '';
  String note = '';

  /// Shows the Apple button: on iOS (Apple's rule), and in the web design preview.
  bool get showApple => social.appleSignInAvailable || previewWeb;

  /// Signs in with [provider]. Returns the route to replace the screen with, or null (cancelled, failed, preview).
  /// [previewNote] / [failed] build the view's translated strings.
  Future<String?> signIn(
    SocialProvider provider, {
    required String Function(SocialProvider p) previewNote,
    required String Function(SocialProvider p, String message) failed,
  }) async {
    error = '';
    note = '';
    if (previewWeb) {
      note = previewNote(provider);
      notify();
      return null;
    }
    busy = provider;
    notify();
    final res = await run(
      provider == SocialProvider.apple ? _apple(_user) : _google(_user),
    );
    busy = null;
    if (res == null) return null; // closed while signing in
    if (res.error != null) {
      error = failed(provider, '${res.error}');
      notify();
      return null;
    }
    notify();
    if (!res.signedIn) return null;
    final profile = _user.profile;
    // Social sign-in doubles as sign-up; an unfinished onboarding is the closest signal.
    if (profile == null || !profile.onboardingComplete) {
      track(AnalyticsEvent.signupCompleted, {'method': provider.name});
    }
    return routeForSignIn(profile, _user.user);
  }
}
