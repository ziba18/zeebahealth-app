// The GoRouter and its redirects (blueprint GoRouterProvider: one for the app's lifetime, in the locator).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/user_bloc.dart';
import '../views/pages/shell/not_found_screen.dart';
import 'app_routes.dart';
import 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// The app's router. Every screen navigates with `context.pushNamed(RouteNames.x)` and nothing else
/// (9 Dec 2026); what a name does to the stack is decided here, in one place:
///
/// - **Roots replace the stack** ([_roots]): the five tab roots, Welcome, and where a sign-in lands. Pushing
///   one on top would stack a second tab shell (two tours, two capture sheets) or leave a signed-out screen
///   underneath to go back to.
/// - **From the splash, everything replaces it** (the launch landing and a reminder tap on a cold start).
/// - **Sign in ⇄ Sign up, and a record form → its list, swap the top page** ([_swaps]) so "back" never walks
///   through the same two pages again.
/// - Everything else is put on top, with a way back.
///
/// The tab bar itself still switches with `goBranch` (MainShell): that keeps each tab's own stack.
class AppRouter extends GoRouter {
  AppRouter({
    required List<RouteBase> routes,
    super.initialLocation,
    GoRouterRedirect? redirect,
    super.refreshListenable,
    super.navigatorKey,
    super.errorBuilder,
  }) : super.routingConfig(
         routingConfig: _Fixed(
           redirect == null
               ? RoutingConfig(routes: routes)
               : RoutingConfig(routes: routes, redirect: redirect),
         ),
       );

  static const _roots = {
    RouteNames.splash,
    RouteNames.welcome,
    RouteNames.verifyEmail,
    RouteNames.consent,
    RouteNames.onboardingName,
    RouteNames.onboardingReady,
    RouteNames.today,
    RouteNames.timeline,
    RouteNames.charts,
    RouteNames.doctor,
    RouteNames.profile,
  };

  /// Top page → the page that takes its place.
  static const _swaps = {
    RouteNames.login: RouteNames.register,
    RouteNames.register: RouteNames.login,
    RouteNames.recordDetail: RouteNames.records,
  };

  /// The name of the page on top, or null before the first page is up.
  String? get _top {
    final shown = routerDelegate.currentConfiguration;
    return shown.isEmpty ? null : shown.last.route.name;
  }

  bool _replacesStack(String name, String? top, Map<String, dynamic> query) {
    if (_roots.contains(name)) return true;
    if (top == null || top == RouteNames.splash) return true;
    // The second onboarding step is also where a half-finished sign-up lands: only the step before it
    // puts it on top.
    if (name == RouteNames.onboardingBasics) {
      return top != RouteNames.onboardingName;
    }
    // The tracker lives in the Records tab: from Profile it is a tab switch, and its back button names Profile.
    if (name == RouteNames.periodTracker) return query['from'] == 'Profile';
    return false;
  }

  @override
  Future<T?> pushNamed<T extends Object?>(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    final top = _top;
    if (_replacesStack(name, top, queryParameters)) {
      go(
        namedLocation(
          name,
          pathParameters: pathParameters,
          queryParameters: queryParameters,
        ),
        extra: extra,
      );
      return Future<T?>.value();
    }
    if (top != null && _swaps[top] == name) {
      return pushReplacementNamed<T>(
        name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: extra,
      );
    }
    return super.pushNamed<T>(
      name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }
}

/// A routing config that never changes.
class _Fixed implements ValueListenable<RoutingConfig> {
  const _Fixed(this.value);
  @override
  final RoutingConfig value;
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class GoRouterProvider {
  GoRouterProvider(this._user);
  final UserBloc _user;

  late final AppRouter router = AppRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    errorBuilder: (_, _) => const NotFoundScreen(),
    // Unauthorized redirect: signed out while on a tab (session expired, signed out elsewhere) → welcome.
    // Where a signed-in user lands is decided by SplashScreen and the sign-in flows (routeAfterSignIn).
    refreshListenable: _user,
    redirect: (context, state) {
      if (!_user.isInitialized) return null;
      final loc = state.matchedLocation;
      const tabs = [
        Routes.today,
        Routes.timeline,
        Routes.charts,
        Routes.doctor,
        Routes.profile,
      ];
      if (_user.session == null && tabs.any(loc.startsWith)) {
        return Routes.welcome;
      }
      return null;
    },
    routes: appRoutes,
  );
}
