// The GoRouter and its redirects (blueprint GoRouterProvider: one for the app's lifetime, in the locator).
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/user_bloc.dart';
import '../views/pages/shell/not_found_screen.dart';
import 'app_routes.dart';
import 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

class GoRouterProvider {
  GoRouterProvider(this._user);
  final UserBloc _user;

  late final GoRouter router = GoRouter(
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
