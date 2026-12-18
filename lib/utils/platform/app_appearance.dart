// Light only (owner, 20 Nov 2026: "keep everything in light mode for now. the dark mode is so ugly and
// annoying"). While [AppAppearance.darkModeEnabled] is false the app is light whatever the phone is set to and
// whatever was chosen before, and Profile does not offer the choice. The developer's side had switched dark back
// on on 7 Dec 2026 (following the phone); it was switched off again on 18 Dec 2026.
//
// The machinery below is kept for the day she asks for a dark look: the app then follows the phone's appearance
// setting unless she picks one in Profile → Settings → Appearance (pref `zeeba.appearance`, this phone only).
//
// Colours are read when a widget builds (styles/tokens.dart: ZTheme, ZColors, ZType), so a change of palette
// refreshes the screen in place: every widget is asked to build again and every painted thing to paint again.
// Nothing is thrown away, so a half-typed note, the scroll position and the open sheet all stay as they were.
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../styles/tokens.dart';

enum AppearanceMode { system, light, dark }

class AppAppearance with WidgetsBindingObserver {
  AppAppearance._();
  static final AppAppearance instance = AppAppearance._();

  /// Off = light only (see the top of this file). Not a setting she can reach: it changes when the owner asks for
  /// a dark look. Tests turn it on to exercise the switch.
  static bool darkModeEnabled = false;

  /// What the home-screen widget is told: her choice, or plain light while dark is off.
  AppearanceMode get shown =>
      darkModeEnabled ? mode.value : AppearanceMode.light;

  /// Her choice. Listen to redraw a control that shows it.
  final ValueNotifier<AppearanceMode> mode = ValueNotifier(
    AppearanceMode.system,
  );

  DataManager? _data;
  bool _observing = false;

  /// Call once before the first frame. [data] is where the choice is kept (null in tests: nothing is saved).
  void init([DataManager? data]) {
    _data = data;
    try {
      final saved = data?.pref(PrefKeys.appearance);
      mode.value = AppearanceMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => AppearanceMode.system,
      );
    } catch (_) {
      mode.value = AppearanceMode
          .system; // the phone's memory can't be read: follow the phone
    }
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    _apply(refresh: false);
  }

  void setMode(AppearanceMode m) {
    if (m == mode.value) return;
    mode.value = m;
    _data?.setPref(
      PrefKeys.appearance,
      m == AppearanceMode.system ? null : m.name,
    );
    _apply();
  }

  /// System → Light → Dark → System.
  void cycle() => setMode(
    AppearanceMode.values[(mode.value.index + 1) %
        AppearanceMode.values.length],
  );

  @override
  void didChangePlatformBrightness() => _apply();

  bool get _wantsDark => !darkModeEnabled
      ? false
      : switch (mode.value) {
          AppearanceMode.light => false,
          AppearanceMode.dark => true,
          AppearanceMode.system =>
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark,
        };

  void _apply({bool refresh = true}) {
    final changed = ZTheme.apply(dark: _wantsDark);
    // Status-bar icons: light on the dark page, dark on the light page.
    SystemChrome.setSystemUIOverlayStyle(
      ZTheme.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );
    if (changed && refresh) _refreshEverything();
  }

  /// Every widget builds again and every render object paints again, with the new palette.
  static void _refreshEverything() {
    void visit(Element e) {
      e.markNeedsBuild();
      final r = e.renderObject;
      if (r != null && r.attached) r.markNeedsPaint();
      e.visitChildren(visit);
    }

    void run() {
      final root = WidgetsBinding.instance.rootElement;
      if (root == null) return;
      visit(root);
    }

    // Never in the middle of a build or layout.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle ||
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.postFrameCallbacks) {
      run();
      WidgetsBinding.instance.scheduleFrame();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        run();
        WidgetsBinding.instance.scheduleFrame();
      });
    }
  }

  /// Tests: back to light, following the phone, saving nothing.
  @visibleForTesting
  void reset() {
    darkModeEnabled = false;
    _data = null;
    mode.value = AppearanceMode.system;
    ZTheme.apply(dark: false);
  }
}
