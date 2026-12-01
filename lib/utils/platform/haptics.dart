// Haptics per the spec (iOS convention): selection on chip / segment toggles, a light
// impact on record start/stop, success on save and PDF created, nothing on errors.
// No-ops on web, and never throws. (port of rn_legacy/lib/haptics.ts)
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class Haptics {
  static bool get _enabled => !kIsWeb;

  static void selection() {
    if (_enabled) HapticFeedback.selectionClick().catchError((_) {});
  }

  static void light() {
    if (_enabled) HapticFeedback.lightImpact().catchError((_) {});
  }

  static void success() {
    // iOS: UINotificationFeedbackGenerator .success (same as expo-haptics); Android maps it to a short pattern.
    if (_enabled) HapticFeedback.successNotification().catchError((_) {});
  }
}
