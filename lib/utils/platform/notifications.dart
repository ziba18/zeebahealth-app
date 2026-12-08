// Local notifications: the daily log reminder (port of rn_legacy/lib/notifications.ts).
// Web: every function is a no-op (the web build is the design preview; browsers can't schedule a daily
// notification for a closed tab anyway).
//
// No remote push: the RN registerForPushNotifications also fetched an Expo push token, which was never
// used by the server (and was skipped in every build without an EAS project id). Only its permission part
// is ported, as [requestNotificationPermission].
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:zeeba_shared/zeeba_shared.dart';

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

// Fixed ids, so scheduling again replaces rather than duplicates. (RN used string identifiers; the
// plugin wants ints. The RN ones are removed natively, see [cancelPredictedCycleReminders].)
const _dailyLogReminderId = 1001;
const _dailyLogPayload = 'daily_log_reminder';

/// The identifiers the RN build (expo-notifications) scheduled under. iOS keeps a repeating
/// UNCalendarNotificationTrigger across an app update, so they are removed by identifier through a small
/// native channel (ios/Runner/AppDelegate.swift). The RN daily reminder is removed too: this build schedules
/// its own under [_dailyLogReminderId], and both would fire. On Android the RN alarms pointed at Expo's
/// receivers, which are gone from this build, so they can't show anything.
const _legacyIds = [
  'period-reminder',
  'ovulation-reminder',
  'daily-log-reminder',
];
const _native = MethodChannel('com.zeebahealth.app/native');

// Android requires an explicit notification channel for any notification to display.
const _channel = AndroidNotificationChannel(
  'default',
  'Default',
  importance: Importance.defaultImportance,
  enableLights: true,
  ledColor: Color(0xFF8F3830),
);

/// Bumped each time she taps a daily log reminder: while the app runs, or once at launch when the tap
/// opened the app (cold start). The app shell listens and goes to Today (where capture starts). A listener
/// added after a cold-start tap sees `value > 0` and should act on it once.
final ValueNotifier<int> dailyLogReminderTaps = ValueNotifier<int>(0);

/// Bumped when she taps a medicine or appointment reminder (same rules as [dailyLogReminderTaps]). The app
/// shell opens the reminders screen.
final ValueNotifier<int> reminderTaps = ValueNotifier<int>(0);
const _reminderPayload = 'reminder';

bool _ready = false;
Future<void>? _initFuture;

/// Called once at bootstrap (main.dart, background phase). Sets up the plugin and time zones, clears the
/// reminders older builds scheduled from a cycle prediction, and routes reminder taps.
Future<void> initNotifications() => _initFuture ??= _init();

Future<void> _init() async {
  if (kIsWeb) return;
  try {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown zone name: tz.local stays UTC; times would be off, so keep going rather than fail.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // Permissions are asked when she turns the reminder on, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final r = launch!.notificationResponse;
      if (r != null) _onResponse(r);
    }
  } catch (_) {
    // Notifications not supported in this environment.
  }
  await cancelPredictedCycleReminders();
}

void _onResponse(NotificationResponse r) {
  if (r.payload == _dailyLogPayload) dailyLogReminderTaps.value++;
  if (r.payload == _reminderPayload) reminderTaps.value++;
}

Future<bool> _ensureReady() async {
  if (kIsWeb) return false;
  await initNotifications();
  return _ready;
}

/// True when the phone lets this app show notifications (never asks).
Future<bool> notificationPermissionGranted() async {
  if (!await _ensureReady()) return false;
  try {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final opts = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return opts?.isEnabled ?? false;
  } catch (_) {
    return false;
  }
}

/// Creates the Android channel and asks for permission if not yet granted. True when granted.
/// (The permission half of RN registerForPushNotifications.)
Future<bool> requestNotificationPermission() async {
  if (!await _ensureReady()) return false;
  try {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(_channel);
      if (await android?.areNotificationsEnabled() ?? false) return true;
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (await notificationPermissionGranted()) return true;
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true, badge: true) ??
        false;
  } catch (_) {
    return false;
  }
}

/// Cancels the period/ovulation reminders older builds scheduled from a cycle prediction (and the old
/// build's daily reminder, which this build replaces with its own; see [_legacyIds]).
Future<void> cancelPredictedCycleReminders() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await _native.invokeMethod<void>('removeLegacyNotifications', _legacyIds);
  } catch (_) {
    // Nothing scheduled under these ids, or the channel is missing: ignore.
  }
}

/// Schedules (or replaces, since it reuses a fixed id) a repeating local notification at the given
/// local time ("HH:mm") to nudge the user to log today's symptoms/mood.
Future<void> scheduleDailyLogReminder(String time) async {
  final parts = time.split(':');
  if (parts.length < 2) return;
  final hour = int.tryParse(parts[0]), minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return;
  if (!await _ensureReady()) return;
  try {
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _dailyLogReminderId,
      title: 'Zeeba Health',
      body: "If today's worth noting, I'm here. Two minutes is plenty.",
      payload: _dailyLogPayload,
      scheduledDate: at,
      matchDateTimeComponents:
          DateTimeComponents.time, // every day at this time
      // Inexact: a gentle nudge doesn't need the exact minute, and it keeps the app off the
      // SCHEDULE_EXACT_ALARM permission (Android may deliver it a few minutes late in Doze).
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.defaultImportance,
          color: const Color(0xFF8F3830),
          vibrationPattern: Int64List.fromList([0, 250, 250, 250]),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        ),
      ),
    );
  } catch (_) {
    // Scheduling not supported in this environment
  }
}

Future<void> cancelDailyLogReminder() async {
  if (!await _ensureReady()) return;
  try {
    await _plugin.cancel(id: _dailyLogReminderId);
  } catch (_) {
    // Nothing scheduled under this id: ignore
  }
}

/// Brings the OS-scheduled daily reminder in line with the user's profile preference. Safe to call on
/// every app start / settings change: scheduling reuses a fixed id so it replaces rather than duplicates.
Future<void> syncDailyLogReminder(bool enabled, String time) async {
  if (kIsWeb) return;
  if (!enabled) {
    await cancelDailyLogReminder();
    return;
  }
  if (!await requestNotificationPermission()) return;
  await scheduleDailyLogReminder(time);
}

/// Account deletion: nothing of hers stays scheduled on the phone.
Future<void> cancelAllScheduledNotifications() async {
  if (!await _ensureReady()) return;
  try {
    await _plugin.cancelAll();
  } catch (_) {
    // ignore
  }
}

/// Brings the phone's scheduled notifications in line with her medicine and appointment reminders
/// (domain/reminders.dart). Everything in the id range 2001…2999 is replaced each time, so a reminder she
/// deleted or switched off can never fire. Never asks for permission (the reminders screen does, when she
/// adds the first one); without it the phone simply shows nothing.
///   medicine     every day at its time
///   appointment  once, at the appointment time less its lead
Future<void> syncReminders(RemindersState state, {DateTime? now}) async {
  if (!await _ensureReady()) return;
  try {
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.id > 2000 && p.id < 3000) await _plugin.cancel(id: p.id);
    }
    final t = now ?? DateTime.now();
    for (final r in state.items) {
      final at = nextAlert(r, t);
      if (at == null) continue;
      final text = reminderNotification(r, showNames: state.showNames);
      await _plugin.zonedSchedule(
        id: r.notificationId,
        title: text.title,
        body: text.body,
        payload: _reminderPayload,
        scheduledDate: tz.TZDateTime(
          tz.local,
          at.year,
          at.month,
          at.day,
          at.hour,
          at.minute,
        ),
        matchDateTimeComponents: r.kind == ReminderKind.medicine
            ? DateTimeComponents.time
            : null,
        // Inexact, as for the daily reminder: no SCHEDULE_EXACT_ALARM permission. Android may show it a few
        // minutes late when the phone is dozing; the reminders screen says so.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            importance: Importance.defaultImportance,
            // Hidden on a locked screen unless she chose to show names.
            visibility: state.showNames
                ? NotificationVisibility.private
                : NotificationVisibility.public,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            presentBadge: false,
          ),
        ),
      );
    }
  } catch (_) {
    // Scheduling not supported in this environment.
  }
}
