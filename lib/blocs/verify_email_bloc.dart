// Page bloc for "check your email" (rn_legacy/app/(auth)/verify-email.tsx): confirms the email on a password
// account with the six-digit code sent at sign-up. Error fields hold locale keys ('auth.…').
import 'package:zeeba_shared/zeeba_shared.dart';

import '../router/sign_in_route.dart';
import 'user_bloc.dart';

final _sixDigits = RegExp(r'^\d{6}$');
final _nonDigit = RegExp(r'\D');

class VerifyEmailBloc extends BaseBloc {
  VerifyEmailBloc(super.dataManager, this._user);
  final UserBloc _user;

  String code = '';
  String codeError = '';
  String note = '';
  String error = '';
  bool busy = false;

  /// Her address, when known.
  String? get email {
    final e = _user.user?.email;
    return e == null || e.isEmpty ? null : e;
  }

  /// Digits only, six at most.
  void setCode(String v) {
    final digits = v.replaceAll(_nonDigit, '');
    code = digits.length > 6 ? digits.substring(0, 6) : digits;
    codeError = '';
    notify();
  }

  /// Returns where to go next, or null (with the errors set).
  Future<String?> confirm() async {
    if (!_sixDigits.hasMatch(code)) {
      codeError = 'auth.enter_six';
      notify();
      return null;
    }
    busy = true;
    error = '';
    note = '';
    notify();
    try {
      final json = await run(
        dataManager.post('/auth/verify-email', {'code': code}),
      );
      if (disposed || json == null) return null;
      final user = AuthUser((json as Map).cast<String, dynamic>());
      _user.setUser(user);
      return routeForSignIn(_user.profile, user);
    } catch (e) {
      busy = false;
      if (e is ApiError && e.status == 400) {
        codeError = 'auth.code_wrong';
      } else if (e is ApiError && e.status == 429) {
        error = 'auth.too_many_tries';
      } else {
        error = 'auth.verify_check_failed';
      }
      notify();
      return null;
    }
  }

  Future<void> resend() async {
    error = '';
    note = '';
    codeError = '';
    notify();
    try {
      await run(dataManager.post('/auth/verify-email/resend'));
      note = 'auth.verify_resent';
    } catch (e) {
      error = e is ApiError && e.status == 429
          ? 'auth.verify_asked_several'
          : 'auth.send_failed';
    }
    notify();
  }

  Future<void> signOut() => _user.signOut();
}
