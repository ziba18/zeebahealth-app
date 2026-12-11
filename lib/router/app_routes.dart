// Route builders: every page and the tab shell. Nested helpers keep each tab's stack in one place.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../styles/tokens.dart';
import '../utils/config.dart';
import '../views/pages/auth/consent_screen.dart';
import '../views/pages/auth/forgot_password_screen.dart';
import '../views/pages/auth/intro_screen.dart';
import '../views/pages/auth/login_screen.dart';
import '../views/pages/auth/register_screen.dart';
import '../views/pages/auth/splash_screen.dart';
import '../views/pages/auth/verify_email_screen.dart';
import '../views/pages/auth/welcome_screen.dart';
import '../views/pages/doctor/doctor_screen.dart';
import '../views/pages/doctor/learn_screen.dart';
import '../views/pages/doctor/questions_screen.dart';
import '../views/pages/doctor/show_screen.dart';
import '../views/pages/onboarding/about_screen.dart';
import '../views/pages/onboarding/basics_screen.dart';
import '../views/pages/onboarding/last_period_screen.dart';
import '../views/pages/onboarding/name_screen.dart';
import '../views/pages/onboarding/ready_screen.dart';
import '../views/pages/onboarding/reminders_screen.dart';
import '../views/pages/profile/edit_profile_screen.dart';
import '../views/pages/profile/friends_screen.dart';
import '../views/pages/profile/pictures_screen.dart';
import '../views/pages/profile/plus_screen.dart';
import '../views/pages/profile/pregnancy_screen.dart';
import '../views/pages/profile/profile_screen.dart';
import '../views/pages/profile/record_detail_screen.dart';
import '../views/pages/profile/records_list_screen.dart';
import '../views/pages/profile/reminders_screen.dart';
import '../views/pages/profile/settings_screen.dart';
import '../views/pages/shell/main_shell.dart';
import '../views/pages/timeline/bleeding_day_screen.dart';
import '../views/pages/timeline/charts_screen.dart';
import '../views/pages/timeline/entry_screen.dart';
import '../views/pages/timeline/period_screen.dart';
import '../views/pages/timeline/period_tracker_screen.dart';
import '../views/pages/timeline/timeline_record_screen.dart';
import '../views/pages/timeline/timeline_screen.dart';
import '../views/pages/today/chat_screen.dart';
import '../views/pages/today/today_screen.dart';
import 'routes.dart';

String _p(GoRouterState s, String name) => s.pathParameters[name] ?? '';

GoRoute _r(
  String path,
  String name,
  Widget Function(GoRouterState s) build, {
  List<RouteBase> routes = const [],
  bool fade = false,
}) => GoRoute(
  path: path,
  name: name,
  routes: routes,
  pageBuilder: (context, state) => fade
      ? CustomTransitionPage(
          key: state.pageKey,
          child: build(state),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        )
      // Platform page: slide from the right with the iOS back-swipe on iOS.
      : MaterialPage(key: state.pageKey, child: build(state)),
);

List<RouteBase> get appRoutes => [
  _r(Routes.splash, RouteNames.splash, (_) => const SplashScreen(), fade: true),
  _r(Routes.welcome, RouteNames.welcome, (_) => const WelcomeScreen()),
  _r(Routes.intro, RouteNames.intro, (_) => const IntroScreen()),
  _r(Routes.login, RouteNames.login, (_) => const LoginScreen()),
  _r(Routes.register, RouteNames.register, (_) => const RegisterScreen()),
  _r(
    Routes.forgotPassword,
    RouteNames.forgotPassword,
    (_) => const ForgotPasswordScreen(),
  ),
  // The steps that must not be swiped away switch the back gesture off inside the screen (PopScope).
  _r(
    Routes.verifyEmail,
    RouteNames.verifyEmail,
    (_) => const VerifyEmailScreen(),
  ),
  _r(Routes.consent, RouteNames.consent, (_) => const ConsentScreen()),
  _r(
    Routes.onboardingName,
    RouteNames.onboardingName,
    (_) => const OnboardingNameScreen(),
  ),
  _r(
    Routes.onboardingBasics,
    RouteNames.onboardingBasics,
    (_) => const OnboardingBasicsScreen(),
  ),
  _r(
    Routes.onboardingAbout,
    RouteNames.onboardingAbout,
    (_) => const OnboardingAboutScreen(),
  ),
  _r(
    Routes.onboardingLastPeriod,
    RouteNames.onboardingLastPeriod,
    (_) => const OnboardingLastPeriodScreen(),
  ),
  _r(
    Routes.onboardingReminders,
    RouteNames.onboardingReminders,
    (_) => const OnboardingRemindersScreen(),
  ),
  _r(
    Routes.onboardingReady,
    RouteNames.onboardingReady,
    (_) => const OnboardingReadyScreen(),
    fade: true,
  ),
  StatefulShellRoute.indexedStack(
    // The tabs always REPLACE what was there (the opening screen, sign-in, "You're all set"), so they fade in
    // where they stand. Sliding in from the side moved Wren's landing place while she was flying to it.
    pageBuilder: (context, state, shell) => CustomTransitionPage(
      key: state.pageKey,
      // Wren's flight lasts as long as this fade.
      transitionDuration: ZMotion.flight,
      reverseTransitionDuration: ZMotion.base,
      child: MainShell(shell: shell),
      // The page is fully there after the first 45% (about 380 ms): only Wren uses the whole 1500 ms. Fading
      // the page for all of it felt slow and, on top of the sections' own fades, dropped frames.
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(
          parent: a,
          curve: const Interval(0, 0.45, curve: Curves.easeOut),
        ),
        child: child,
      ),
    ),
    branches: [
      StatefulShellBranch(
        routes: [
          _r(
            Routes.today,
            RouteNames.today,
            (_) => const TodayScreen(),
            routes: [_r('chat', RouteNames.chat, (_) => const ChatScreen())],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          _r(
            Routes.timeline,
            RouteNames.timeline,
            (_) => const TimelineScreen(),
            routes: [
              _r(
                'period-tracker',
                RouteNames.periodTracker,
                (_) => const PeriodTrackerScreen(),
              ),
              _r(
                'entry/:id',
                RouteNames.entry,
                (s) => EntryScreen(id: _p(s, 'id')),
              ),
              _r(
                'bleeding/:date',
                RouteNames.bleedingDay,
                (s) => BleedingDayScreen(date: _p(s, 'date')),
              ),
              _r(
                'period/:start',
                RouteNames.period,
                (s) => PeriodScreen(start: _p(s, 'start')),
              ),
              _r(
                'record/:kind/:id',
                RouteNames.timelineRecord,
                (s) =>
                    TimelineRecordScreen(kind: _p(s, 'kind'), id: _p(s, 'id')),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          _r(Routes.charts, RouteNames.charts, (_) => const ChartsScreen()),
        ],
      ),
      StatefulShellBranch(
        routes: [
          _r(
            Routes.doctor,
            RouteNames.doctor,
            (_) => const DoctorScreen(),
            routes: [
              _r(
                'questions',
                RouteNames.doctorQuestions,
                (_) => const QuestionsScreen(),
              ),
              _r('show', RouteNames.doctorShow, (_) => const ShowScreen()),
              _r(
                'learn/:page',
                RouteNames.learn,
                (s) => LearnScreen(page: _p(s, 'page')),
              ),
            ],
          ),
        ],
      ),
      // Reached from the avatar top-left on every tab; the tab bar draws only the first four.
      StatefulShellBranch(
        routes: [
          _r(
            Routes.profile,
            RouteNames.profile,
            (_) => const ProfileScreen(),
            routes: [
              _r(
                'edit-profile',
                RouteNames.editProfile,
                (_) => const EditProfileScreen(),
              ),
              _r('friends', RouteNames.friends, (_) => const FriendsScreen()),
              _r(
                'settings',
                RouteNames.settings,
                (_) => const SettingsScreen(),
              ),
              _r(
                'pictures',
                RouteNames.pictures,
                (_) => const PicturesScreen(),
              ),
              _r(
                'reminders',
                RouteNames.reminders,
                (_) => const RemindersScreen(),
              ),
              _r(
                'pregnancy',
                RouteNames.pregnancy,
                (_) => const PregnancyScreen(),
              ),
              // The paid plan: no such page in a build that does not sell it.
              if (subscriptionsEnabled)
                _r('plus', RouteNames.plus, (_) => const PlusScreen()),
              _r(
                'records/:kind',
                RouteNames.records,
                (s) => RecordsListScreen(kind: _p(s, 'kind')),
                routes: [
                  _r(
                    ':id',
                    RouteNames.recordDetail,
                    (s) => RecordDetailScreen(
                      kind: _p(s, 'kind'),
                      id: _p(s, 'id'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
