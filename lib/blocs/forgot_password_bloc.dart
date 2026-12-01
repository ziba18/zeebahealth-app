// Page bloc for "forgot password" (rn_legacy/app/(auth)/forgot-password.tsx).
// Two steps: ask for a code by email, then enter the code with a new password. The server answers the first
// step the same way whether or not the address has an account. If email isn't set up on the server (503) the
// screen falls back to the support address.
// Error fields hold locale keys ('auth.…'); [passwordDetail] is the server's own words (shown as they are).
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import 'login_bloc.dart' show emailPattern;
import 'user_bloc.dart';

enum ForgotStep { email, code, unavailable }

final _sixDigits = RegExp(r'^\d{6}$');
final _nonDigit = RegExp(r'\D');
final _mentionsCode = RegExp('code', caseSensitive: false);

class ForgotPasswordBloc extends BaseBloc {
  ForgotPasswordBloc(super.dataManager, this._user);
  final UserBloc _user;

  ForgotStep step = ForgotStep.email;
  String email = '';
  String code = '';
  String password = '';
  String emailError = '';
  String codeError = '';
  String passwordError = '';

  /// The server's 400 detail about the new password (e.g. too common), shown as it is.
  String passwordDetail = '';
  String error = '';
  bool busy = false;

  bool get hasError =>
      error.isNotEmpty ||
      emailError.isNotEmpty ||
      codeError.isNotEmpty ||
      passwordError.isNotEmpty ||
      passwordDetail.isNotEmpty;
  bool get emailReady => emailPattern.hasMatch(email.trim());
  bool get codeReady => code.length == 6 && password.length >= 8;

  void _clearFieldErrors() {
    emailError = '';
    codeError = '';
    passwordError = '';
    passwordDetail = '';
  }

  void setEmail(String v) {
    email = v;
    _clearFieldErrors();
    notify();
  }

  /// Digits only, six at most.
  void setCode(String v) {
    final digits = v.replaceAll(_nonDigit, '');
    code = digits.length > 6 ? digits.substring(0, 6) : digits;
    _clearFieldErrors();
    notify();
  }

  void setPassword(String v) {
    password = v;
    _clearFieldErrors();
    notify();
  }

  void backToEmail() {
    step = ForgotStep.email;
    notify();
  }

  Future<void> requestCode() async {
    final trimmed = email.trim().toLowerCase();
    if (!emailPattern.hasMatch(trimmed)) {
      _clearFieldErrors();
      emailError = 'auth.bad_email';
      notify();
      return;
    }
    busy = true;
    error = '';
    _clearFieldErrors();
    notify();
    try {
      await run(dataManager.post('/auth/forgot-password', {'email': trimmed}));
      email = trimmed;
      step = ForgotStep.code;
    } catch (e) {
      if (e is ApiError && e.status == 503) {
        step = ForgotStep.unavailable;
      } else if (e is ApiError && e.status == 429) {
        error = 'auth.asked_several';
      } else {
        error = 'auth.send_failed';
      }
    } finally {
      busy = false;
      notify();
    }
  }

  /// Saves the new password and signs her in. Returns where to go next, or null (with the errors set).
  Future<String?> finish() async {
    _clearFieldErrors();
    codeError = _sixDigits.hasMatch(code) ? '' : 'auth.enter_six';
    passwordError = password.length < 8 ? 'auth.password_short' : '';
    error = '';
    notify();
    if (codeError.isNotEmpty || passwordError.isNotEmpty) return null;
    busy = true;
    notify();
    try {
      await run(_user.resetPassword(email, code, password));
      if (disposed) return null;
      return routeForSignIn(_user.profile, _user.user);
    } catch (e) {
      busy = false;
      final detail = e is ApiError && e.status == 400 ? e.message : '';
      if (_mentionsCode.hasMatch(detail)) {
        codeError = 'auth.code_wrong';
      } else if (detail.isNotEmpty) {
        passwordDetail = detail;
      } else if (e is ApiError && e.status == 429) {
        error = 'auth.too_many_tries';
      } else {
        error = 'auth.reset_failed';
      }
      notify();
      return null;
    }
  }
}
