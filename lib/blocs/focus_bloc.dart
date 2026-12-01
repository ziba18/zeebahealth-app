// App-wide. Port of the store in rn_legacy/lib/focus.ts (pure logic in shared domain/focus.dart).
// "What brings you here?" — the areas she chose in onboarding. Kept on this phone (pref `focusPrefKey`; not
// health data sent anywhere); used to put her topics first on Today. Changeable any time by re-running the step.
import 'dart:async';
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

class FocusBloc extends BaseBloc {
  FocusBloc(super.dataManager) {
    // RN read AsyncStorage once at start-up; prefs are already open here, so read straight away. A missing or
    // unreadable value means none chosen.
    try {
      final v = dataManager.pref(focusPrefKey);
      if (v != null && v.isNotEmpty) {
        final parsed = jsonDecode(v);
        if (parsed is List) {
          areas = List.unmodifiable(parsed.whereType<String>());
        }
      }
    } catch (_) {}
  }

  /// FocusArea values she chose.
  List<String> areas = const [];

  /// Today's four topic tiles: her chosen areas first, then [defaults], no repeats.
  List<String> topics(List<String> defaults) => topicsFor(areas, defaults);

  void set(List<String> next) {
    areas = List.unmodifiable(next);
    notify();
    unawaited(
      dataManager.setPref(focusPrefKey, jsonEncode(next)).catchError((_) {}),
    );
  }
}
