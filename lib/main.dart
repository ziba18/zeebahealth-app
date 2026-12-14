// Bootstrap (blueprint): defines → shared env → essential setup in parallel (storage + DI, localization,
// display mode) → providers + localization + App. Background work (session restore, notifications) starts
// after, without holding the first frame.
import 'dart:async';
import 'dart:ui' as ui;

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
import 'utils/platform/app_appearance.dart';
import 'utils/platform/crash_guard.dart';
import 'utils/platform/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installCrashGuard();
  // A release made without dart_defines.json points at the developer's own computer: nothing can sign in or
  // save, and all she is told is "Check your connection". Say what is really wrong instead (it has reached
  // testers twice). scripts/build_ipa.sh and scripts/build_android.sh always pass the file.
  if (kReleaseMode && !isPreview && !Config.apiUrl.startsWith('https://')) {
    runApp(const _MisbuiltApp());
    return;
  }
  SharedEnv.init(
    apiUrl: Config.apiUrl,
    isPreview: isPreview,
    previewToday: previewToday,
    previewUserId: previewUserId,
    // The owner's preview: Sam also has recent made-up entries, so the dashboards are filled in.
    previewRecent: isPreview,
  );
  WidgetsFlutterBinding.ensureInitialized();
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
  // Enable edge-to-edge so your app draws behind the system bars
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          Brightness.dark, // Use Brightness.light for dark backgrounds
      systemNavigationBarContrastEnforced:
          false, // Prevents Android from adding a translucent scrim
    ),
  );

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

class _MisbuiltApp extends StatelessWidget {
  const _MisbuiltApp();

  @override
  Widget build(BuildContext context) => const Directionality(
    textDirection: ui.TextDirection.ltr,
    child: ColoredBox(
      color: Color(0xFF171013),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'This build was made without its settings, so it cannot reach Zeeba Health.\n\n'
              'Developer: build with scripts/build_android.sh or scripts/build_ipa.sh '
              '(--dart-define-from-file=dart_defines.json).',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFBF0F3),
                fontSize: 17,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
