// Keeps an error from leaving the app on a broken screen in release builds.
// (port of rn_legacy/lib/crashGuard.ts)
//
// The RN app routed fatal JS errors away from React Native's native crash path (on iOS 26 that path
// corrupted the Hermes heap and the app died with a SIGSEGV that hid the original message; TestFlight
// build 22, 2026-09-25; react-native#54859) and showed them on screen instead, so the app stays open and
// we can read what went wrong. Flutter does not crash on a Dart error, but a build error leaves a grey box
// where the screen was; in release builds that becomes the full-screen error (ErrorScreen + retry) instead.
// Development builds keep Flutter's red error screen and console output.

import 'package:flutter/foundation.dart';

/// The error the root shows full-screen (ErrorScreen with "Try again" → [clearFatalError]); null = none.
final ValueNotifier<Object?> fatalError = ValueNotifier<Object?>(null);

void clearFatalError() => fatalError.value = null;

bool _installed = false;

/// Call once in main(), right after WidgetsFlutterBinding.ensureInitialized().
void installCrashGuard() {
  if (_installed) return;
  _installed = true;
  if (kDebugMode) return; // dev keeps the red screen

  FlutterError.onError = (details) {
    FlutterError.presentError(details); // console / device log
    // A picture that failed to load is not a broken screen (the widget shows its own fallback).
    if (details.library == 'image resource service') return;
    fatalError.value = details.exception;
  };

  // Uncaught async errors (a Future nobody awaited). RN treated the equivalent (an unhandled promise
  // rejection) as non-fatal, and the app stays usable after one, so these are only logged.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };
}
