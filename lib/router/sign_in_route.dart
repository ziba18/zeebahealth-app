// Maps the shared `routeAfterSignIn` step (packages/zeeba_shared/lib/src/domain/auth_routing.dart) to a route.
// Port of the app half of rn_legacy/lib/authRouting.ts: every place RN called `routeAfterSignIn(profile, user)`
// calls [routeForSignIn] with UserBloc's profile and user.
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/config.dart';
import 'routes.dart';

/// The NAME of the route (RouteNames) where a signed-in user should land: verify email → consent → the first conversation → Today.
String routeForSignIn(Profile? profile, AuthUser? user) =>
    switch (routeAfterSignIn(profile, user, consentVersion: consentVersion)) {
      SignInStep.verifyEmail => RouteNames.verifyEmail,
      SignInStep.consent => RouteNames.consent,
      SignInStep.today => RouteNames.today,
      // One conversation: it asks her name first when there is none.
      SignInStep.onboardingName ||
      SignInStep.onboardingBasics => RouteNames.onboardingChat,
    };
