// Pumps auth / onboarding screens under a real GoRouter (they navigate with context.go / push), with the
// app's providers, theme and strings, on the scripted test DataManager. Destinations outside this feature are
// stubs that print their path, so a test can see where a flow went without building other features' pages.
import 'dart:convert';
import 'dart:io';

// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/styles/app_theme.dart';
import 'package:zeebahealth/utils/locale_loader.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/components/auth/auth_warmer.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';
import 'package:zeebahealth/views/pages/auth/consent_screen.dart';
import 'package:zeebahealth/views/pages/auth/forgot_password_screen.dart';
import 'package:zeebahealth/views/pages/auth/intro_screen.dart';
import 'package:zeebahealth/views/pages/auth/login_screen.dart';
import 'package:zeebahealth/views/pages/auth/register_screen.dart';
import 'package:zeebahealth/views/pages/auth/splash_screen.dart';
import 'package:zeebahealth/views/pages/auth/verify_email_screen.dart';
import 'package:zeebahealth/views/pages/auth/welcome_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/about_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/basics_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/encourage_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/last_period_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/name_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/ready_screen.dart';
import 'package:zeebahealth/views/pages/onboarding/reminders_screen.dart';

final Map<String, dynamic> _strings = jsonDecode(
  File('assets/locale/en-uk.json').readAsStringSync(),
) as Map<String, dynamic>;

/// Every backend wake-up the auth screens asked for (AuthWarmer is pointed here instead of the network).
int warmCalls = 0;

/// Call after setUpTestApp: no real reminder scheduling, no network wake-ups.
Future<void> quietAuthSideEffects() async {
  // Not a fresh install: keep the saved session (TokenStore clears tokens left by an uninstalled app).
  await locator<DataManager>().hive.prefs.put('zeeba_install_marker', '1');
  locator<UserBloc>().onReady = null;
  warmCalls = 0;
  AuthWarmer.warm = (_) => warmCalls++;
}

class _Stub extends StatelessWidget {
  const _Stub(this.path);
  final String path;
  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text('PAGE:$path')));
}

GoRoute _page(String path, Widget child) => GoRoute(
  path: path,
  name: RouteNames.forPath(path),
  builder: (_, _) => child,
);

/// Phone sizes the pages must fit without overflow.
const phone = Size(375, 667);
const narrow = Size(320, 568);

/// Pumps the app's router starting at [initial]. Animations are off (Reduce Motion), so pumpAndSettle settles.
Future<GoRouter> pumpRouted(
  WidgetTester tester,
  String initial, {
  Size size = phone,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Localization.load(appLocale, translations: Translations(_strings));
  final router = AppRouter(
    initialLocation: initial,
    routes: [
      _page(Routes.splash, const SplashScreen()),
      _page(Routes.welcome, const WelcomeScreen()),
      _page(Routes.intro, const IntroScreen()),
      _page(Routes.login, const LoginScreen()),
      _page(Routes.register, const RegisterScreen()),
      _page(Routes.forgotPassword, const ForgotPasswordScreen()),
      _page(Routes.verifyEmail, const VerifyEmailScreen()),
      _page(Routes.consent, const ConsentScreen()),
      _page(Routes.onboardingName, const OnboardingNameScreen()),
      _page(Routes.onboardingBasics, const OnboardingBasicsScreen()),
      _page(Routes.onboardingEncourage, const OnboardingEncourageScreen()),
      _page(Routes.onboardingAbout, const OnboardingAboutScreen()),
      _page(Routes.onboardingLastPeriod, const OnboardingLastPeriodScreen()),
      _page(Routes.onboardingReminders, const OnboardingRemindersScreen()),
      _page(Routes.onboardingReady, const OnboardingReadyScreen()),
      _page(Routes.today, const _Stub(Routes.today)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: mainProviders,
      child: MaterialApp.router(
        theme: buildAppTheme(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Stack(children: [child!, const ToastHost()]),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Taps [finder] and lets the scripted server answer (real async), then settles.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 150));
  });
  await tester.pumpAndSettle();
}

/// The path GoRouter is showing.
String location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.last.matchedLocation;
