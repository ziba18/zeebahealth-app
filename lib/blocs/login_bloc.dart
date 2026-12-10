// Page bloc for the sign-in screen (rn_legacy/app/(auth)/login.tsx state and handleLogin).
// Error fields hold locale keys ('auth.…'); the view translates them.
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import 'user_bloc.dart';

final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

class LoginBloc extends BaseBloc {
  LoginBloc(super.dataManager, this._user);
  final UserBloc _user;

  String email = '';
  String password = '';
  String emailError = '';
  String passwordError = '';
  String error = '';

  bool get hasError =>
      emailError.isNotEmpty || passwordError.isNotEmpty || error.isNotEmpty;
  bool get ready => emailPattern.hasMatch(email.trim()) && password.isNotEmpty;

  void setEmail(String v) {
    email = v;
    emailError = '';
    notify();
  }

  void setPassword(String v) {
    password = v;
    passwordError = '';
    notify();
  }

  /// Signs in. Returns where to go next, or null (with the errors set).
  Future<String?> submit() async {
    if (loading) return null;
    final trimmed = email.trim();
    emailError = trimmed.isEmpty
        ? 'auth.enter_email'
        : !emailPattern.hasMatch(trimmed)
        ? 'auth.bad_email'
        : '';
    passwordError = password.isEmpty ? 'auth.enter_password' : '';
    error = '';
    notify();
    if (emailError.isNotEmpty || passwordError.isNotEmpty) return null;

    loading = true;
    try {
      await run(_user.login(trimmed.toLowerCase(), password));
      if (disposed) return null;
      return routeForSignIn(_user.profile, _user.user);
    } catch (e) {
      loading = false;
      if (e is ApiError && e.status == 401) {
        passwordError = 'auth.login_wrong';
      } else if (e is ApiError && e.status == 429) {
        // The server is slowing sign-in attempts down: say so, rather than blaming her connection.
        error = 'auth.too_many_tries';
      } else if (e is ApiError && e.status == 422) {
        emailError = 'auth.bad_email';
      } else {
        error = 'auth.login_failed';
      }
      notify();
      return null;
    }
  }
}
