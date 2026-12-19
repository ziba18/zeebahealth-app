// Build-time settings. Pass with `--dart-define=NAME=value` or
// `--dart-define-from-file=dart_defines.json` (see dart_defines.json.example).
// Flutter equivalent of the old EXPO_PUBLIC_* variables.
import 'package:flutter/foundation.dart';

class Config {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8000',
  );

  // Google Sign-In OAuth client IDs from Google Cloud Console (same roles as
  // rn_legacy/constants/config.ts EXPO_PUBLIC_GOOGLE_*).
  // - webClientId is the Web OAuth client; the backend verifies ID tokens against this audience, so
  //   Google Sign-In must request it as the server client id even on iOS/Android.
  // - iosClientId / androidClientId are the native client IDs; required on each platform so Google
  //   issues the device a token.
  // On iOS also run scripts/sync_google_signin_ios.sh so Info.plist gets GIDClientID + the
  // reversed URL scheme (without that, the Google SDK aborts the app on tap).
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static const googleAndroidClientId = String.fromEnvironment(
    'GOOGLE_ANDROID_CLIENT_ID',
  );

  // RevenueCat *public* SDK keys (appl_… for the App Store app, goog_… for the Play app), from
  // RevenueCat → Project → API keys. Safe to ship in the app. Never put the secret key (sk_…) here:
  // that one lives only on the server (REVENUECAT_API_KEY).
  static const revenueCatIosKey = String.fromEnvironment(
    'REVENUECAT_IOS_API_KEY',
  );
  static const revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
  );

  // One key for every platform, used when the platform's own key above is empty. This is where RevenueCat's
  // Test Store key (test_…) goes while developing: it sells pretend products with no App Store or Play set-up.
  // A test_ key is ignored in release builds (utils/platform/purchases.dart), so it can never ship.
  static const revenueCatKey = String.fromEnvironment('REVENUECAT_API_KEY');
}

// Public legal pages, served by the backend (backend/app/routers/legal.py). The privacy URL
// is also the one to give App Store Connect.
class LegalUrls {
  // The design preview is built with no server address, so it opens the real, public pages: on 19 Dec 2026 a
  // test agent's "Privacy policy" opened http://localhost:8000/privacy, a page that is not there.
  static const _base = isPreview
      ? 'https://api.zeebahealth.com'
      : Config.apiUrl;
  static const privacy = '$_base/privacy';
  static const terms = '$_base/terms';
}

// Where "email us" goes. Set SUPPORT_EMAIL to the support mailbox before launch.
const supportEmail = String.fromEnvironment(
  'SUPPORT_EMAIL',
  defaultValue: 'zamaniziba18@gmail.com',
);

// The wording of the health-information consent screen (views/pages/auth/consent_screen.dart). Change this
// whenever that wording changes in substance: everyone is then asked again, and the server keeps
// which version each person agreed to.
// 2026-12 (18 Nov 2026): first point now names treatments, appointments and what was said, and work, plans and sleep.
const consentVersion = '2026-12';

// Design-preview mode (reviewers, no login, no network). Turned on with --dart-define=DESIGN_PREVIEW=1.
// Ignored in release builds, so a stray define cannot ship a login-free app.
// Switches accept `1` or `true` (`--dart-define=DESIGN_PREVIEW=1`, like the old EXPO_PUBLIC_* values). Note
// `bool.fromEnvironment` alone would read `1` as false.
const _previewDefine = String.fromEnvironment('DESIGN_PREVIEW');
const _chatDefine = String.fromEnvironment('CHAT_ENABLED');
const _subscriptionsDefine = String.fromEnvironment('SUBSCRIPTIONS_ENABLED');

const isPreview =
    (_previewDefine == '1' || _previewDefine == 'true') && kDebugMode;

/// "Today" for the seeded Sam persona, so seed dates read naturally ("This week", "Today").
const previewToday = '2026-09-24';
const previewUserId = 'preview-sam';

// Feature switches decided at build time.

/// The Today chat sends what the user types to /chat. Off until the processor agreement, zero
/// retention, consent line and privacy label are done (Safety S-046). Turn on with CHAT_ENABLED=1;
/// the design preview keeps it so reviewers can see it.
const chatEnabled = isPreview || _chatDefine == '1' || _chatDefine == 'true';

/// Friends (share your cycle phase with people you invite). Off for launch: see the RN notes in
/// rn_legacy/lib/features.ts. The server has the matching switch (FRIENDS_ENABLED); turn both on together.
const friendsEnabled = false;

/// The paid plan (Zeeba Health Plus): Profile → Zeeba Health Plus, bought through Apple / Google with
/// RevenueCat checking the receipt. Off unless SUBSCRIPTIONS_ENABLED=1; with it off the purchase SDK is never
/// started and nothing about the plan is shown. Never on in the design preview (no account, no network).
/// Before turning it on in a release build, work through policy.md §5 (store products, RevenueCat project and
/// processor agreement, server REVENUECAT_* keys, privacy page, App Privacy answers).
const subscriptionsEnabled =
    !isPreview &&
    (_subscriptionsDefine == '1' || _subscriptionsDefine == 'true');
