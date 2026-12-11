// App-wide. The pregnancy tool (11 Dec 2026): an optional tool, like the period tracker. She gives her due date,
// or the first day of her last period and the app counts 40 weeks from it; the app then shows which week she
// is in. Kept on this phone only (pref [PrefKeys.pregnancy]): not sent to the server, not in the report,
// forgotten when the account on this phone changes. (Pregnancy is health information: sending it anywhere
// needs the consent wording, privacy page, DPIA and CONSENT_VERSION changed first. CLAUDE.md.)
//
// The app counts weeks. It never advises, and never says anything about the baby or her health.
import 'dart:async';
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'user_bloc.dart';

class PregnancyBloc extends BaseBloc {
  PregnancyBloc(super.dataManager, this._user) {
    _owner = _user.user?.id;
    _user.addListener(_onUser);
    try {
      final v = dataManager.pref(PrefKeys.pregnancy);
      if (v != null && v.isNotEmpty) {
        final m = jsonDecode(v);
        if (m is Map && m['due'] is String) {
          due = m['due'] as String;
          estimated = m['estimated'] == true;
        }
      }
    } catch (_) {}
  }

  final UserBloc _user;
  String? _owner;

  /// Her due date (YYYY-MM-DD), or null when the tool is not set up.
  String? due;

  /// True when [due] was worked out from her last period, not given by her.
  bool estimated = false;

  bool get isOn => due != null;

  /// Where today falls, or null (not set up, or the date no longer makes sense).
  Gestation? get gestation =>
      due == null ? null : gestationOn(due!, todayKey());

  void _onUser() {
    final id = _user.user?.id;
    if (id == _owner) return;
    final had = _owner != null;
    _owner = id;
    if (had && isOn) clear();
  }

  /// She was given this due date.
  void setDue(String date) => _save(date, false);

  /// Count 40 weeks from the first day of her last period.
  void setFromLastPeriod(String firstDay) =>
      _save(dueFromLastPeriod(firstDay), true);

  void _save(String date, bool est) {
    due = date;
    estimated = est;
    notify();
    unawaited(
      dataManager
          .setPref(
            PrefKeys.pregnancy,
            jsonEncode({'due': date, 'estimated': est}),
          )
          .catchError((_) {}),
    );
  }

  /// Turns the tool off and forgets the date.
  void clear() {
    due = null;
    estimated = false;
    notify();
    unawaited(dataManager.setPref(PrefKeys.pregnancy, null).catchError((_) {}));
  }

  @override
  void dispose() {
    _user.removeListener(_onUser);
    super.dispose();
  }
}
