// App lock: Face ID, Touch ID or the phone's passcode before the app shows anything, on launch and
// each time it comes back from the background. A per-phone choice (Profile), off by default, kept in
// the phone's prefs. The check is the phone's own; the app never sees a fingerprint, face or passcode.
// (port of rn_legacy/lib/appLock.ts). Web: never available (no device lock to ask).
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../locator.dart';

const _key = 'zeeba_app_lock';
final _auth = LocalAuthentication();

/// The choice in force, for listeners (PrivacyCover). Seeded by [isAppLockOn].
final ValueNotifier<bool> appLockOn = ValueNotifier<bool>(false);

Future<bool> isAppLockOn() async {
  if (kIsWeb) return false;
  try {
    final on = locator<DataManager>().pref(_key) == '1';
    appLockOn.value = on;
    return on;
  } catch (_) {
    return false;
  }
}

/// True when the phone has a passcode or biometrics to lock with.
Future<bool> canAppLock() async {
  if (kIsWeb) return false;
  try {
    return await _auth.isDeviceSupported();
  } catch (_) {
    return false;
  }
}

/// The phone's own check (biometrics with passcode fallback). False if cancelled or unavailable.
Future<bool> unlockWithDevice([
  String promptMessage = 'Unlock Zeeba Health',
]) async {
  if (kIsWeb) return false;
  try {
    return await _auth.authenticate(
      localizedReason: promptMessage,
      biometricOnly: false,
    );
  } catch (_) {
    return false;
  }
}

/// Turn the lock on or off; either way she proves it is her first. Resolves to the state now in force.
Future<bool> setAppLock(bool on) async {
  final was = await isAppLockOn();
  if (!await unlockWithDevice(on ? 'Turn on app lock' : 'Turn off app lock')) {
    return was;
  }
  try {
    await locator<DataManager>().setPref(_key, on ? '1' : '0');
  } catch (_) {
    return was;
  }
  appLockOn.value = on;
  return on;
}
