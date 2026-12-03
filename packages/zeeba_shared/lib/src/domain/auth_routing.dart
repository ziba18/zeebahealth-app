// Port of rn_legacy/lib/authRouting.ts. The shared package cannot import the app's routes, so this returns a
// step and the app maps it: verifyEmail → Routes.verifyEmail, consent → Routes.consent, today → Routes.today,
// onboardingName → Routes.onboardingName, onboardingBasics → Routes.onboardingBasics.
import '../models/profile.dart';
import 'human_name.dart';

enum SignInStep {
  verifyEmail,
  consent,
  today,
  onboardingName,
  onboardingBasics,
}

/// Where a signed-in user should land. In order: confirm her email (password accounts), agree to
/// us storing health information, then the first onboarding step she still needs (the name step
/// only when we don't have a real name, e.g. Apple sign-in that hid it), then the app.
/// (RN defaulted `user` to the auth store's current user; pass UserBloc's user.)
SignInStep routeAfterSignIn(
  Profile? profile,
  AuthUser? user, {
  required String consentVersion,
}) {
  if (user != null && user.verificationRequired) return SignInStep.verifyEmail;
  if (user != null && user.healthConsentVersion != consentVersion) {
    return SignInStep.consent;
  }
  if (profile != null && profile.onboardingComplete) return SignInStep.today;
  if (!isHumanName(profile?.displayName)) return SignInStep.onboardingName;
  return SignInStep.onboardingBasics;
}
