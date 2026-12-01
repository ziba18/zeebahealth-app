// App-wide (singleton in the locator). Port of rn_legacy/stores/authStore.ts + hooks/useAuth.ts (session
// restore at launch). Views read it with `context.select((UserBloc b) => b.user)`.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/config.dart';

class UserBloc extends BaseBloc with WidgetsBindingObserver {
  UserBloc(super.dataManager) {
    dataManager.onSessionExpired = () => unawaited(signOut());
  }

  /// The access token she is signed in with; null = signed out.
  String? session;
  AuthUser? user;
  Profile? profile;
  bool isInitialized = false;

  /// Run on sign-out and account deletion with the id of the account that is leaving, to remove what other
  /// blocs keep of hers on the phone (chats, period tool choice, last shared PDF). Registered in locator.dart.
  final List<Future<void> Function(String? userId)> signOutHooks = [];

  /// Run once per sign-in when the profile says onboarding is done (daily reminder sync). Registered in locator.dart.
  Future<void> Function(Profile profile)? onReady;

  void _set({
    String? session,
    AuthUser? user,
    Profile? profile,
    bool clear = false,
  }) {
    if (clear) {
      this.session = null;
      this.user = null;
      this.profile = null;
    } else {
      this.session = session ?? this.session;
      this.user = user ?? this.user;
      this.profile = profile ?? this.profile;
    }
    isInitialized = true;
    loading = false;
    notify();
    _afterChange();
  }

  void setProfile(Profile p) => _set(profile: p);
  void setUser(AuthUser u) => _set(user: u);

  bool _readyFired = false;

  void _afterChange() {
    final u = user, p = profile;
    if (SharedEnv.isPreview || session == null || u == null || p == null)
      return;
    // Keep a copy of who is signed in on the phone, so the app can open with no connection.
    unawaited(dataManager.offlineCache.writeSession(u, p));
    if (p.onboardingComplete && !_readyFired) {
      _readyFired = true;
      unawaited(onReady?.call(p).catchError((_) {}));
    }
  }

  Future<void> fetchProfile() async {
    try {
      setProfile(await dataManager.fetchProfile());
    } catch (_) {}
  }

  void _signedIn(SignedIn s) =>
      _set(session: s.token, user: s.user, profile: s.profile);

  Future<void> login(String email, String password) async =>
      _signedIn(await dataManager.login(email, password));
  Future<void> register(
    String email,
    String password, [
    String? displayName,
  ]) async =>
      _signedIn(await dataManager.register(email, password, displayName));
  Future<void> loginWithApple(String idToken, [String? displayName]) async =>
      _signedIn(await dataManager.loginWithApple(idToken, displayName));
  Future<void> loginWithGoogle(
    String idToken, {
    String? displayName,
    String? accessToken,
  }) async => _signedIn(
    await dataManager.loginWithGoogle(
      idToken,
      displayName: displayName,
      accessToken: accessToken,
    ),
  );

  /// Finish "forgot password": the emailed code plus a new password signs her in.
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async =>
      _signedIn(await dataManager.resetPassword(email, code, newPassword));

  Future<void> _wipeLocal() async {
    // Notes still waiting to send, the copy of her records and her tokens belong to this account; so do her
    // chats (they live only on this phone, and signing out hands the phone back), the period tool choice and
    // the last shared PDF.
    final leaving = user?.id;
    await dataManager.wipeLocal();
    for (final hook in signOutHooks) {
      await hook(leaving);
    }
    _readyFired = false;
  }

  Future<void> signOut() async {
    await _wipeLocal();
    _set(clear: true);
  }

  /// Deletes the account and all its data on the server, then signs out.
  Future<void> deleteAccount() async {
    await dataManager.deleteAccount();
    await _wipeLocal();
    _set(clear: true);
  }

  // ---------- Session restore at launch (was hooks/useAuth.ts) ----------

  bool _initStarted = false;

  /// True while she is signed in from the phone's copy (or waiting on the sign-in screen with a saved session)
  /// because the server could not be reached at launch. Checked again when the app comes forward and every 30 s.
  bool _unconfirmed = false;
  Timer? _retryTimer;

  Future<void> _confirmWithServer(String token, {Duration? timeout}) async {
    final s = await dataManager.fetchSession(timeout: timeout);
    _set(session: token, user: s.user, profile: s.profile);
  }

  Future<void> _rejectSession() async {
    await dataManager.tokens.clear();
    await dataManager.offlineCache.clear();
    _set(clear: true);
  }

  Future<void> _tryAgain() async {
    if (!_unconfirmed) return;
    final token = await dataManager.tokens.storedAccessToken();
    if (token == null) {
      _stopRetrying();
      return;
    }
    try {
      await _confirmWithServer(token);
      _stopRetrying();
    } catch (e) {
      if (isOfflineError(e)) return; // still no connection: stay as we are
      _stopRetrying();
      await _rejectSession();
    }
  }

  void _stopRetrying() {
    _unconfirmed = false;
    _retryTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_tryAgain());
  }

  /// Called once at bootstrap (main.dart, background phase). SplashScreen waits for `isInitialized`.
  Future<void> init() async {
    if (_initStarted) return;
    _initStarted = true;

    // Design preview: signed in as "Sam" immediately, no tokens, no network.
    if (SharedEnv.isPreview) {
      _set(
        session: 'design-preview',
        user: const AuthUser({
          'id': previewUserId,
          'email': previewEmail,
          'email_verified': true,
          'health_consent_version': consentVersion,
        }),
        profile: previewProfile,
      );
      return;
    }

    final token = await dataManager.tokens.storedAccessToken();
    if (token == null) {
      _set(clear: true);
      return;
    }

    // With a copy on the phone, give the server a few seconds and then open from the copy, so a sleeping
    // server never holds her on the opening screen. With no copy there is nothing to open, so wait properly.
    final saved = dataManager.offlineCache.readSession();
    try {
      await _confirmWithServer(
        token,
        timeout: saved != null ? const Duration(seconds: 6) : null,
      );
    } catch (e) {
      if (!isOfflineError(e)) {
        // The server answered and refused this session: sign out for real.
        await _rejectSession();
        return;
      }
      // No connection, or the server is not answering. She stays signed in: being offline is not being signed out.
      _unconfirmed = true;
      if (saved != null) {
        _set(session: token, user: saved.user, profile: saved.profile);
      } else {
        _set(clear: true); // this phone holds no copy yet: sign-in screen, session kept for the next try
      }
      WidgetsBinding.instance.addObserver(this);
      _retryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed)
          unawaited(_tryAgain());
      });
    }
  }

  @override
  void dispose() {
    _stopRetrying();
    super.dispose();
  }
}
