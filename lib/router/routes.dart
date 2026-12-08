// Path constants (was expo-router's file tree under rn_legacy/app). Route groups are gone from the URLs:
// '/(auth)/login' → Routes.login, '/(tabs)/today' → Routes.today, and so on.
//
// Navigate with `context.go(Routes.x)` for a replace / tab switch and `context.push(Routes.x)` for a page on
// top (expo-router `router.replace` / `router.push`). Values a page needs and that belong in the URL (ids,
// dates) are path parameters, so web links and back/forward work; anything else travels as a typed `extra`
// from lib/models/arguments/.

abstract final class Routes {
  static const splash = '/';
  // Auth + onboarding (was app/(auth)/…)
  static const welcome = '/welcome';
  static const intro = '/intro';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const consent = '/consent';
  static const onboardingName = '/onboarding/name';
  static const onboardingBasics = '/onboarding/basics';
  static const onboardingLastPeriod = '/onboarding/last-period';
  static const onboardingReminders = '/onboarding/reminders';
  static const onboardingReady = '/onboarding/ready';
  // Tabs (was app/(tabs)/…)
  static const today = '/today';
  static const chat = '/today/chat';
  static const timeline = '/timeline';
  // Its own tab since 8 Dec 2026 (flow D): Home · Records · + · Charts · Report.
  static const charts = '/charts';
  static const periodTracker = '/timeline/period-tracker';
  static String entry(String id) =>
      '/timeline/entry/${Uri.encodeComponent(id)}';
  static String bleedingDay(String date) => '/timeline/bleeding/$date';
  static String period(String start) => '/timeline/period/$start';
  static String timelineRecord(String kind, String id) =>
      '/timeline/record/$kind/${Uri.encodeComponent(id)}';
  static const doctor = '/doctor';
  static const doctorQuestions = '/doctor/questions';
  static const doctorShow = '/doctor/show';
  static String learn(String page) => '/doctor/learn/$page';
  static const profile = '/profile';
  static const editProfile = '/profile/edit-profile';
  static const friends = '/profile/friends';
  static const settings = '/profile/settings';
  static const plus = '/profile/plus';
  static const pictures = '/profile/pictures';
  static const reminders = '/profile/reminders';
  static String records(String kind) => '/profile/records/$kind';
  static String recordDetail(String kind, String id) =>
      '/profile/records/$kind/${Uri.encodeComponent(id)}';
}
