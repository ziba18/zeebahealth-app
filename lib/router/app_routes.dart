// Route builders: every page and the tab shell. Nested helpers keep each tab's stack in one place.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
import '../views/pages/onboarding/basics_screen.dart';
import '../views/pages/onboarding/last_period_screen.dart';
import '../views/pages/onboarding/name_screen.dart';
import '../views/pages/onboarding/ready_screen.dart';
import '../views/pages/onboarding/reminders_screen.dart';
import '../views/pages/profile/edit_profile_screen.dart';
import '../views/pages/profile/friends_screen.dart';
import '../views/pages/profile/pictures_screen.dart';
import '../views/pages/profile/reminders_screen.dart';
import '../views/pages/profile/plus_screen.dart';
import '../views/pages/profile/profile_screen.dart';
import '../views/pages/profile/record_detail_screen.dart';
import '../views/pages/profile/records_list_screen.dart';
import '../views/pages/profile/settings_screen.dart';
import '../views/pages/timeline/bleeding_day_screen.dart';
import '../views/pages/timeline/entry_screen.dart';
import '../views/pages/timeline/charts_screen.dart';
import '../views/pages/timeline/period_screen.dart';
import '../views/pages/timeline/period_tracker_screen.dart';
import '../views/pages/timeline/timeline_record_screen.dart';
import '../views/pages/timeline/timeline_screen.dart';
import '../views/pages/today/chat_screen.dart';
import '../views/pages/today/today_screen.dart';
import '../views/pages/shell/main_shell.dart';

import '../utils/config.dart';
import 'routes.dart';

String _p(GoRouterState s, String name) => s.pathParameters[name] ?? '';

GoRoute _r(
  String path,
  Widget Function(GoRouterState s) build, {
  List<RouteBase> routes = const [],
  bool fade = false,
}) => GoRoute(
  path: path,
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
  _r(Routes.splash, (_) => const SplashScreen(), fade: true),
  _r(Routes.welcome, (_) => const WelcomeScreen()),
  _r(Routes.intro, (_) => const IntroScreen()),
  _r(Routes.login, (_) => const LoginScreen()),
  _r(Routes.register, (_) => const RegisterScreen()),
  _r(Routes.forgotPassword, (_) => const ForgotPasswordScreen()),
  // The steps that must not be swiped away switch the back gesture off inside the screen (PopScope).
  _r(Routes.verifyEmail, (_) => const VerifyEmailScreen()),
  _r(Routes.consent, (_) => const ConsentScreen()),
  _r(Routes.onboardingName, (_) => const OnboardingNameScreen()),
  _r(Routes.onboardingBasics, (_) => const OnboardingBasicsScreen()),
  _r(Routes.onboardingLastPeriod, (_) => const OnboardingLastPeriodScreen()),
  _r(Routes.onboardingReminders, (_) => const OnboardingRemindersScreen()),
  _r(Routes.onboardingReady, (_) => const OnboardingReadyScreen(), fade: true),
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => MainShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          _r(
            Routes.today,
            (_) => const TodayScreen(),
            routes: [_r('chat', (_) => const ChatScreen())],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          _r(
            Routes.timeline,
            (_) => const TimelineScreen(),
            routes: [
              _r('period-tracker', (_) => const PeriodTrackerScreen()),
              _r('entry/:id', (s) => EntryScreen(id: _p(s, 'id'))),
              _r(
                'bleeding/:date',
                (s) => BleedingDayScreen(date: _p(s, 'date')),
              ),
              _r('period/:start', (s) => PeriodScreen(start: _p(s, 'start'))),
              _r(
                'record/:kind/:id',
                (s) =>
                    TimelineRecordScreen(kind: _p(s, 'kind'), id: _p(s, 'id')),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [_r(Routes.charts, (_) => const ChartsScreen())],
      ),
      StatefulShellBranch(
        routes: [
          _r(
            Routes.doctor,
            (_) => const DoctorScreen(),
            routes: [
              _r('questions', (_) => const QuestionsScreen()),
              _r('show', (_) => const ShowScreen()),
              _r('learn/:page', (s) => LearnScreen(page: _p(s, 'page'))),
            ],
          ),
        ],
      ),
      // Reached from the avatar top-left on every tab; the tab bar draws only the first four.
      StatefulShellBranch(
        routes: [
          _r(
            Routes.profile,
            (_) => const ProfileScreen(),
            routes: [
              _r('edit-profile', (_) => const EditProfileScreen()),
              _r('friends', (_) => const FriendsScreen()),
              _r('settings', (_) => const SettingsScreen()),
              _r('pictures', (_) => const PicturesScreen()),
              _r('reminders', (_) => const RemindersScreen()),
              // The paid plan: no such page in a build that does not sell it.
              if (subscriptionsEnabled) _r('plus', (_) => const PlusScreen()),
              _r(
                'records/:kind',
                (s) => RecordsListScreen(kind: _p(s, 'kind')),
                routes: [
                  _r(
                    ':id',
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
