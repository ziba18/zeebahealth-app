// Page bloc for the health-information consent screen (rn_legacy/app/(auth)/consent.tsx).
// Explicit consent to store health information (UK GDPR Article 9), asked once before anything is recorded.
// Both switches start off, nothing is pre-ticked, and the server will not save a record until this has been
// agreed. Changing `consentVersion` (utils/config.dart) asks everyone again.
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import '../utils/config.dart';
import 'user_bloc.dart';

class ConsentBloc extends BaseBloc {
  ConsentBloc(super.dataManager, this._user);
  final UserBloc _user;

  bool adult = false;
  bool agree = false;
  bool saving = false;

  /// Locale key, or ''.
  String error = '';

  bool get canAccept => adult && agree;

  void setAdult(bool v) {
    adult = v;
    notify();
  }

  void setAgree(bool v) {
    agree = v;
    notify();
  }

  /// Records her yes on the server with the current wording's version. Returns where to go next, or null.
  Future<String?> accept() async {
    if (!canAccept || saving) return null;
    saving = true;
    error = '';
    notify();
    try {
      final json = await run(
        dataManager.post('/auth/consent', {'version': consentVersion}),
      );
      if (disposed || json == null) return null;
      final user = AuthUser((json as Map).cast<String, dynamic>());
      _user.setUser(user);
      return routeForSignIn(_user.profile, user);
    } catch (_) {
      saving = false;
      error = 'auth.consent_failed';
      notify();
      return null;
    }
  }

  /// "Not now, sign me out".
  Future<void> decline() => _user.signOut();
}
