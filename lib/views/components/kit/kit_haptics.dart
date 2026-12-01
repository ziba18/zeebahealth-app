// The kit's haptics: forwards to lib/utils/platform/haptics.dart (port of rn_legacy/lib/haptics.ts), so every
// kit control fires the same feedback as the rest of the app. Selection on chip / segment toggles, a light
// impact on the main button, nothing on errors; no-ops on web.
import '../../../utils/platform/haptics.dart';

abstract final class KitHaptics {
  static void selection() => Haptics.selection();
  static void light() => Haptics.light();
  static void success() => Haptics.success();
}
