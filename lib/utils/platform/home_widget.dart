// The home-screen widget (7 Dec 2026). The widget itself is native (android/…/ReminderWidgetProvider.kt and
// ios/ZeebaWidget/); this file hands it what to show through the flow_widget package, which keeps the values
// where the native side can read them (Android: SharedPreferences "flutter_flow_widget"; iOS: the App Group's
// UserDefaults).
//
// What goes on a home screen can be read by anyone who picks the phone up, so the widget carries only:
//   - the times of her next medicine / appointment reminders (up to 8, the next 7 days)
//   - "Medicine" / "Appointment", or her own label when she switched "Show names" on
//   - the app's light / dark choice
//   - the words on its three buttons (Pain, Note, Bleeding: the same for everyone; they only open the app)
// Never a symptom, a pain number, bleeding, a note or anything from her record. Cleared at sign-out.
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flow_widget/flow_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'app_appearance.dart';

/// The App Group the iOS widget shares with the app (must exist on the Apple account and be in both targets'
/// entitlements; until then iOS keeps the values in the app's own defaults and the widget shows its empty state).
const homeWidgetAppGroup = 'group.com.zeebahealth.app';

/// The registered widget name (Dart side) and what each platform calls it.
const homeWidgetName = 'ZeebaReminders';
const _androidProvider = 'com.zeebahealth.app.ReminderWidgetProvider';
const _iosKind = 'ZeebaRemindersWidget';

/// One line on the widget.
class WidgetEntry {
  const WidgetEntry({
    required this.at,
    required this.kind,
    required this.title,
  });
  final DateTime at;
  final ReminderKind kind;
  final String title;

  Map<String, Object?> toJson() => {
    'at': at.millisecondsSinceEpoch,
    'kind': kind.name,
    'title': title,
  };
}

/// What the widget shows next: every reminder that is on, each time it happens in the next [days] days,
/// soonest first, at most [max]. A medicine repeats daily, so it appears once per day. Pure (tested).
List<WidgetEntry> widgetEntries(
  RemindersState state,
  DateTime now, {
  required String medicineWord,
  required String appointmentWord,
  int days = 7,
  int max = 8,
}) {
  final until = now.add(Duration(days: days));
  final out = <WidgetEntry>[];
  for (final r in state.items.where((r) => r.on)) {
    final label = state.showNames ? r.label.trim() : '';
    final title = label.isNotEmpty
        ? label
        : r.kind == ReminderKind.medicine
        ? medicineWord
        : appointmentWord;
    var at = nextEvent(r, now);
    while (at != null && !at.isAfter(until)) {
      out.add(WidgetEntry(at: at, kind: r.kind, title: title));
      if (r.kind != ReminderKind.medicine) break;
      at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.length > max ? out.sublist(0, max) : out;
}

/// The words the native widget shows (it has no access to the app's strings).
class WidgetWords {
  const WidgetWords({
    required this.heading,
    required this.empty,
    required this.medicine,
    required this.appointment,
    required this.today,
    required this.tomorrow,
    required this.more,
    required this.pain,
    required this.note,
    required this.bleeding,
  });
  final String heading, empty, medicine, appointment, today, tomorrow, more;

  /// The three buttons that start an entry.
  final String pain, note, bleeding;
}

class HomeWidget {
  HomeWidget._();
  static bool _ready = false;
  static Future<void>? _init;

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> _ensure() => _init ??= () async {
    if (!_supported) return;
    try {
      await FlowWidget.initialize(
        options: const FlowWidgetOptions(
          appGroupId: homeWidgetAppGroup,
          // The Android widget is plain RemoteViews (no Compose in this app's build).
          useGlance: false,
        ),
      );
      await FlowWidget.registerConfig(
        const FlowWidgetConfig(
          name: homeWidgetName,
          displayName: 'Zeeba Health',
          androidProviderFullyQualifiedName: _androidProvider,
          iosKind: _iosKind,
        ),
      );
      _ready = true;
    } catch (_) {
      // No widget support here (tests, an old OS): the app works without it.
    }
  }();

  /// Hands the widget her next reminders and redraws it.
  static Future<void> push(
    RemindersState state,
    WidgetWords words, {
    DateTime? now,
  }) async {
    await _ensure();
    if (!_ready) return;
    try {
      final entries = widgetEntries(
        state,
        now ?? DateTime.now(),
        medicineWord: words.medicine,
        appointmentWord: words.appointment,
      );
      await FlowWidget.saveBatch(
        entries: [
          for (final e in {
            'entries': jsonEncode([for (final e in entries) e.toJson()]),
            'theme': AppAppearance.instance.mode.value.name,
            'w_heading': words.heading,
            'w_empty': words.empty,
            'w_today': words.today,
            'w_tomorrow': words.tomorrow,
            'w_more': words.more,
            'w_pain': words.pain,
            'w_note': words.note,
            'w_bleeding': words.bleeding,
          }.entries)
            FlowWidgetDataEntry(
              key: e.key,
              value: FlowWidgetValue.box(e.value),
            ),
        ],
      );
      await FlowWidget.update(name: homeWidgetName);
    } catch (_) {
      // The widget is a convenience: never let it break saving a reminder.
    }
  }

  /// Android: asks the launcher to place the widget (it shows its own confirmation). No such thing on iOS.
  static Future<void> requestPin() async {
    await _ensure();
    if (!_ready) return;
    try {
      await FlowWidget.requestPinWidget(name: homeWidgetName);
    } catch (_) {}
  }

  /// Sign-out and account deletion: nothing of hers stays on the home screen.
  static Future<void> clear() async {
    await _ensure();
    if (!_ready) return;
    try {
      await FlowWidget.clearData();
      await FlowWidget.update(name: homeWidgetName);
    } catch (_) {}
  }
}

/// The default hand-over (locator): the words come from the app's strings.
Future<void> pushHomeWidget(RemindersState state) => HomeWidget.push(
  state,
  WidgetWords(
    heading: 'reminders.widget_heading'.tr(),
    empty: 'reminders.widget_empty'.tr(),
    medicine: 'reminders.medicine'.tr(),
    appointment: 'reminders.appointment'.tr(),
    today: 'reminders.today'.tr(),
    tomorrow: 'reminders.tomorrow'.tr(),
    more: 'reminders.widget_more'.tr(),
    pain: 'reminders.widget_pain'.tr(),
    note: 'reminders.widget_note'.tr(),
    bleeding: 'reminders.widget_bleeding'.tr(),
  ),
);
