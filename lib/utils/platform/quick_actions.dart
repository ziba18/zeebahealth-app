// The home-screen widget's buttons (10 Dec 2026): Pain, Note, Bleeding. A tap opens the app and the native side
// (android/…/MainActivity.kt) holds which one until the app takes it here. The tabs shell acts on it
// (views/pages/shell/main_shell.dart), so nothing happens until she is signed in and past the app lock's cover.
// Android: MainActivity.kt. iOS: SceneDelegate.swift (the buttons open zeebahealth://widget/<action>).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum QuickAction { pain, note, bleeding }

class _OnResume with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) QuickActions.check();
  }
}

class QuickActions {
  QuickActions._();

  static const _native = MethodChannel('com.zeebahealth.app/native');
  static bool _listening = false;

  /// The button she tapped, until something acts on it (then set it back to null).
  static final pending = ValueNotifier<QuickAction?>(null);

  /// "Pain" was tapped: Today shows its pain slider even when today already has an entry (Today sets it back).
  static final painRequested = ValueNotifier<bool>(false);

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Start listening for taps that arrive while the app is open, and take one that opened it.
  static Future<void> start() async {
    if (!_supported) return;
    if (!_listening) {
      _listening = true;
      _native.setMethodCallHandler((call) async {
        if (call.method == 'widgetAction') await _take();
      });
      // Also every time the app comes to the front: a tap that landed while the app was still starting has
      // no listener to hear it, but it is still held on the native side.
      WidgetsBinding.instance.addObserver(_OnResume());
    }
    await _take();
  }

  /// Ask the native side again (cheap; nothing happens when no button was tapped).
  static Future<void> check() => _supported ? _take() : Future.value();

  static Future<void> _take() async {
    try {
      final name = await _native.invokeMethod<String>('takeWidgetAction');
      final action = QuickAction.values.where((a) => a.name == name);
      if (action.isNotEmpty) pending.value = action.first;
    } catch (_) {
      // No widget on this platform or build: nothing to take.
    }
  }
}
