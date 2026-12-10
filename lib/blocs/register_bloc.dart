// Page bloc for create-account (rn_legacy/app/(auth)/register.tsx state and handleRegister).
// Error fields hold locale keys ('auth.…'); the view translates them.
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import '../utils/platform/analytics.dart';
import 'login_bloc.dart' show emailPattern;
import 'user_bloc.dart';

enum RegisterStep { choose, email }

class RegisterBloc extends BaseBloc {
  RegisterBloc(super.dataManager, this._user);
  final UserBloc _user;

  RegisterStep step = RegisterStep.choose;
  String email = '';
  String password = '';
  String emailError = '';
  String passwordError = '';
  String error = '';

  bool get hasError =>
      error.isNotEmpty || emailError.isNotEmpty || passwordError.isNotEmpty;
  bool get ready => emailPattern.hasMatch(email.trim()) && password.length >= 8;

  /// "Continue with email" opens the short form on the same route.
  void showEmailForm() {
    step = RegisterStep.email;
    notify();
  }

  /// Back from the email form to the choice of how to sign up.
  void backToChoose() {
    step = RegisterStep.choose;
    emailError = '';
    passwordError = '';
    error = '';
    notify();
  }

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

  /// Creates the account. Returns where to go next, or null (with the errors set).
  Future<String?> submit() async {
    if (loading) return null;
    final trimmed = email.trim();
    emailError = trimmed.isEmpty
        ? 'auth.enter_email'
        : !emailPattern.hasMatch(trimmed)
        ? 'auth.bad_email'
        : '';
    passwordError = password.isEmpty
        ? 'auth.choose_password'
        : password.length < 8
        ? 'auth.password_short'
        : '';
    error = '';
    notify();
    if (emailError.isNotEmpty || passwordError.isNotEmpty) return null;

    loading = true;
    try {
      // No name here: the server allows an account without one, and routeAfterSignIn then sends her to
      // the name question, where Wren asks it.
      await run(_user.register(trimmed.toLowerCase(), password));
      if (disposed) return null;
      track(AnalyticsEvent.signupCompleted, {'method': 'email'});
      return routeForSignIn(_user.profile, _user.user);
    } catch (e) {
      loading = false;
      if (e is ApiError && e.status == 400) {
        // 400 is "already registered" or the server's own password rule (too common, or her email name).
        // Before 10 Dec 2026 both read "that email already has an account".
        if (e.message.toLowerCase().contains('password')) {
          passwordError = 'auth.password_refused';
        } else {
          emailError = 'auth.email_taken';
        }
      } else if (e is ApiError && e.status == 429) {
        error = 'auth.too_many_tries';
      } else if (e is ApiError && e.status == 422) {
        emailError = 'auth.bad_email';
      } else {
        error = 'auth.register_failed';
      }
      notify();
      return null;
    }
  }
}
