// Page bloc for Profile → Reminders (port of the state in rn_legacy/app/(tabs)/profile/settings.tsx).
// Updates the screen straight away and saves in the background; the phone's daily reminder follows the switch
// and the chosen time.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'profile_platform.dart';
import 'user_bloc.dart';

class SettingsBloc extends BaseBloc {
  SettingsBloc(super.dataManager, this._user, this._platform) {
    _user.addListener(_onUser);
  }

  final UserBloc _user;
  final ProfilePlatform _platform;

  Map<String, dynamic> get _p => _user.profile?.json ?? const {};

  // RN reads these with `?? true` (a profile without them counts as on), unlike Profile's own row.
  bool get notificationsOn => _p['notifications_enabled'] as bool? ?? true;
  bool get reminderOn => _p['daily_log_reminder_enabled'] as bool? ?? true;

  /// 'HH:MM'. The server may send 'HH:MM:SS'; only the hours and minutes are compared with the choices.
  String get reminderTime {
    final t = _p['daily_log_reminder_time'] as String? ?? '20:00';
    return t.length > 5 ? t.substring(0, 5) : t;
  }

  void _onUser() => notify();

  // Update the screen straight away and save in the background.
  void _persist(Map<String, dynamic> updates) {
    final current = _user.profile;
    if (current != null) _user.setProfile(current.merge(updates));
    unawaited(dataManager.updateProfile(updates).then((_) {}, onError: (_) {}));
  }

  void setNotifications(bool v) => _persist({'notifications_enabled': v});

  void setReminder(bool v) {
    final time = reminderTime;
    _persist({'daily_log_reminder_enabled': v});
    unawaited(_platform.syncDailyLogReminder(v, time).catchError((_) {}));
  }

  void setReminderTime(String value) {
    if (reminderTime == value) return;
    _persist({'daily_log_reminder_time': value});
    unawaited(_platform.syncDailyLogReminder(true, value).catchError((_) {}));
  }

  @override
  void dispose() {
    _user.removeListener(_onUser);
    super.dispose();
  }
}
