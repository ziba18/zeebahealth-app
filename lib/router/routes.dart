// Path constants (was expo-router's file tree under rn_legacy/app). Route groups are gone from the URLs:
// '/(auth)/login' → Routes.login, '/(tabs)/today' → Routes.today, and so on.
//
// Every route and subroute also has a NAME ([RouteNames], 9 Dec 2026), and every screen navigates with
// `context.pushNamed(RouteNames.x)` and nothing else: no `go`, `goNamed`, `push` or `pushReplacement`.
// What a name does to the stack (put on top, replace the stack, swap the top page) is decided in one place,
// AppRouter in go_router.dart. Path values go in `pathParameters` (their keys are the `:name` parts of the
// path) and `?from=` in `queryParameters`, so web links and back/forward work; anything else travels as a
// typed `extra` from lib/models/arguments/. The path constants below define the route tree and its redirects.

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
  static const onboardingChat = '/onboarding/chat';
  static const onboardingPath = '/onboarding/path';
  // Tabs (was app/(tabs)/…)
  static const today = '/today';
  static const chat = '/today/chat';
  static const path = '/today/path';
  static const tracking = '/today/tracking';
  static const pathChange = '/path/change';
  static const timeline = '/timeline';
  // Its own tab since 8 Dec 2026 (flow D): Home · Records · + · Charts · Report.
  static const charts = '/charts';
  static const periodTracker = '/timeline/period-tracker';
  static String entry(String id) =>
      '/timeline/entry/${Uri.encodeComponent(id)}';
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

/// One name per route and subroute (set in app_routes.dart). The name stays the same if a path ever changes.
/// Parameters, where a route has them: [entry] `id` · [period] `start` ·
/// [timelineRecord] `kind`, `id` · [learn] `page` · [records] `kind` · [recordDetail] `kind`, `id`.
abstract final class RouteNames {
  static const splash = 'splash';
  static const welcome = 'welcome';
  static const intro = 'intro';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgotPassword';
  static const verifyEmail = 'verifyEmail';
  static const consent = 'consent';
  static const onboardingChat = 'onboardingChat';
  static const onboardingPath = 'onboardingPath';
  static const today = 'today';
  static const chat = 'chat';

  /// (`path_`: the parameter of [forPath] is called path.)
  static const path_ = 'path';
  static const tracking = 'tracking';
  static const pathChange = 'pathChange';
  static const timeline = 'timeline';
  static const charts = 'charts';
  static const periodTracker = 'periodTracker';
  static const entry = 'entry';
  static const period = 'period';
  static const timelineRecord = 'timelineRecord';
  static const doctor = 'doctor';
  static const doctorQuestions = 'doctorQuestions';
  static const doctorShow = 'doctorShow';
  static const learn = 'learn';
  static const profile = 'profile';
  static const editProfile = 'editProfile';
  static const friends = 'friends';
  static const settings = 'settings';
  static const plus = 'plus';
  static const pictures = 'pictures';
  static const reminders = 'reminders';
  static const records = 'records';
  static const recordDetail = 'recordDetail';

  /// The name of a route that has no parameters, from its path (reminder taps and the tour hold paths).
  static String? forPath(String path) => const {
    Routes.splash: splash,
    Routes.welcome: welcome,
    Routes.intro: intro,
    Routes.login: login,
    Routes.register: register,
    Routes.forgotPassword: forgotPassword,
    Routes.verifyEmail: verifyEmail,
    Routes.consent: consent,
    Routes.onboardingChat: onboardingChat,
    Routes.onboardingPath: onboardingPath,
    Routes.path: path_,
    Routes.pathChange: pathChange,
    Routes.tracking: tracking,
    Routes.today: today,
    Routes.chat: chat,
    Routes.timeline: timeline,
    Routes.charts: charts,
    Routes.periodTracker: periodTracker,
    Routes.doctor: doctor,
    Routes.doctorQuestions: doctorQuestions,
    Routes.doctorShow: doctorShow,
    Routes.profile: profile,
    Routes.editProfile: editProfile,
    Routes.friends: friends,
    Routes.settings: settings,
    Routes.plus: plus,
    Routes.pictures: pictures,
    Routes.reminders: reminders,
  }[path];
}
