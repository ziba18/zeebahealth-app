// The phone services the Profile screens use (app lock, scheduled reminders, opening the legal pages), behind
// one small class so the Profile blocs never call a plugin directly and tests can swap in a fake
// (registered in utils/locator/profile_blocs.dart).
import 'package:url_launcher/url_launcher.dart';

import '../utils/platform/app_lock.dart' as lock;
import '../utils/platform/notifications.dart' as notifications;
import '../utils/platform/shared_pdf.dart' as files;

class ProfilePlatform {
  const ProfilePlatform();

  /// True when the phone has a passcode or biometrics to lock with (never on web).
  Future<bool> canAppLock() => lock.canAppLock();
  Future<bool> isAppLockOn() => lock.isAppLockOn();

  /// Asks the phone's own check first; resolves to the state now in force.
  Future<bool> setAppLock(bool on) => lock.setAppLock(on);

  Future<void> syncDailyLogReminder(bool enabled, String time) =>
      notifications.syncDailyLogReminder(enabled, time);

  /// Account deletion: nothing of hers stays scheduled on the phone.
  Future<void> cancelAllScheduledNotifications() =>
      notifications.cancelAllScheduledNotifications();

  /// Her records as a CSV file through the share sheet. True when it went to the clipboard instead (web).
  Future<bool> shareCsv(String csv, String fileName, String title) async =>
      await files.shareRecordsCsv(csv, fileName, title) ==
      files.TextShareResult.copied;

  /// RN `Linking.openURL(url).catch(() => {})`.
  Future<void> openUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
