// Page bloc for the last question, a daily reminder (rn_legacy/app/(auth)/onboarding/reminders.tsx). She picks
// a time, sees what the reminder will look like, then chooses "Turn on reminder" (the phone asks its own
// permission question next) or "Not now".
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/analytics.dart';
import '../utils/platform/notifications.dart' as notifications;
import 'user_bloc.dart';

// Stored when the reminder is off (as before), so Settings has a time ready if it's turned on.
const _defaultTime = '20:00';

typedef ReminderSync = Future<void> Function(bool enabled, String time);

class OnboardingRemindersBloc extends BaseBloc {
  OnboardingRemindersBloc(super.dataManager, this._user, {ReminderSync? sync})
    : _sync = sync ?? notifications.syncDailyLogReminder;
  final UserBloc _user;
  final ReminderSync _sync;

  /// Nothing pre-selected: choosing a time is the "yes"; "Not now" is the "no". 'HH:MM' or null.
  String? time;

  /// Which button is finishing: 'on', 'off' or null.
  String? finishing;

  /// Locale key, or ''.
  String error = '';

  /// Her first name, when we have a real one.
  String get firstName {
    final n = _user.profile?.displayName;
    return isHumanName(n) ? n!.trim().split(RegExp(r'\s+')).first : '';
  }

  /// Tapping the chosen time again un-chooses it.
  void toggleTime(String value) {
    time = time == value ? null : value;
    notify();
  }

  /// Saves the answer and finishes onboarding. True when the view should go on to the celebration.
  Future<bool> finish(bool enabled) async {
    if (finishing != null) return false;
    final at = enabled && time != null ? time! : _defaultTime;
    finishing = enabled ? 'on' : 'off';
    error = '';
    notify();
    try {
      await run(
        dataManager.patch('/me', {
          'notifications_enabled': enabled,
          'daily_log_reminder_enabled': enabled,
          'daily_log_reminder_time': at,
          'onboarding_complete': true,
        }),
      );
      // Asks for notification permission when turning the reminder on; not critical if refused.
      try {
        await run(_sync(enabled, at));
      } catch (_) {}
      await run(_user.fetchProfile());
      track(AnalyticsEvent.onboardingCompleted, {'reminder': enabled});
      return !disposed;
    } catch (_) {
      error = 'onboarding.remind_failed';
      finishing = null;
      notify();
      return false;
    }
  }
}
