// Bootstrap (blueprint): defines → shared env → essential setup in parallel (storage + DI, localization,
// display mode) → providers + localization + App. Background work (session restore, notifications) starts
// after, without holding the first frame.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'app.dart';
import 'blocs/user_bloc.dart';
import 'router/go_router.dart';
import 'utils/config.dart';
import 'utils/locale_loader.dart';
import 'utils/locator.dart';
import 'utils/main_providers.dart';
import 'utils/platform/crash_guard.dart';
import 'utils/platform/app_appearance.dart';
import 'utils/platform/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installCrashGuard();
  SharedEnv.init(
    apiUrl: Config.apiUrl,
    isPreview: isPreview,
    previewToday: previewToday,
    previewUserId: previewUserId,
  );

  // Essential: nothing renders until these are done.
  await Future.wait([
    GetItLocator.setUp(),
    EasyLocalization.ensureInitialized(),
    _highRefreshRate(),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ]);
  locator.registerSingleton<GoRouterProvider>(
    GoRouterProvider(locator<UserBloc>()),
  );
  // Light or dark: her choice, or the phone's setting (also sets the status-bar icons).
  AppAppearance.instance.init(locator<DataManager>());

  runApp(
    MultiProvider(
      providers: mainProviders,
      child: EasyLocalization(
        supportedLocales: const [appLocale],
        path: 'assets/locale',
        assetLoader: const UkEnglishLoader(),
        startLocale: appLocale,
        fallbackLocale: appLocale,
        child: const App(),
      ),
    ),
  );

  // Background: the session restore (SplashScreen waits for UserBloc.isInitialized), and notifications.
  // Older builds scheduled "period coming" / "ovulation" reminders from a cycle prediction; the app no longer
  // predicts anything, so initNotifications clears any still queued on the device.
  unawaited(locator<UserBloc>().init());
  unawaited(initNotifications());
}

/// 120 Hz: many Android phones run apps at 60 Hz unless they ask for more. iOS ProMotion is switched on in
/// Info.plist (CADisableMinimumFrameDurationOnPhone); the web follows the monitor's refresh rate.
Future<void> _highRefreshRate() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await FlutterDisplayMode.setHighRefreshRate();
  } catch (_) {}
}
