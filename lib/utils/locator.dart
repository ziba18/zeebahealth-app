// GetIt registrations (blueprint): GetIt creates, Provider owns the lifecycle in the tree.
//   singletons  app-lifetime blocs (UserBloc, RecordsBloc, PeriodToolBloc, ChatBloc, CaptureBloc) and the DataManager
//   factories   page blocs: a new instance per route, provided with
//               `ChangeNotifierProvider(create: (_) => locator<TodayBloc>(), child: const TodayPage())`
// Page blocs that need route values use registerFactoryParam: `locator<EntryBloc>(param1: id)`.
import 'package:get_it/get_it.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../blocs/capture_bloc.dart';
import '../blocs/save_moment_bloc.dart';
import '../blocs/tour_bloc.dart';
import '../blocs/about_bloc.dart';
import '../blocs/focus_bloc.dart';
import '../blocs/milestones_bloc.dart';
import '../blocs/chat_bloc.dart';
import '../blocs/log_bleeding_bloc.dart';
import '../blocs/main_shell_bloc.dart';
import '../blocs/period_tool_bloc.dart';
import '../blocs/pregnancy_bloc.dart';
import '../blocs/records_bloc.dart';
import '../blocs/reminders_bloc.dart';
import 'platform/home_widget.dart';
import '../blocs/subscription_bloc.dart';
import '../blocs/user_bloc.dart';
import 'locator/auth_blocs.dart';
import 'locator/today_blocs.dart';
import 'locator/guide_blocs.dart';
import 'locator/timeline_blocs.dart';
import 'locator/doctor_blocs.dart';
import 'locator/profile_blocs.dart';
import 'platform/milestone_card.dart';
import 'platform/notifications.dart';
import 'platform/purchases.dart';
import 'platform/shared_pdf.dart';

final locator = GetIt.instance;

class GetItLocator {
  GetItLocator._();

  /// Essential bootstrap: storage must be open before the first frame (session restore reads it).
  static Future<void> setUp() async => setUpWith(await DataManager.create());

  /// Registers everything on [dataManager] (tests pass one on temporary storage).
  static Future<void> setUpWith(DataManager dataManager) async {
    locator
      ..registerSingleton<DataManager>(dataManager)
      ..registerLazySingleton<RecordsBloc>(() => RecordsBloc(dataManager))
      ..registerLazySingleton<PeriodToolBloc>(
        () => PeriodToolBloc(dataManager, locator<RecordsBloc>()),
      )
      ..registerLazySingleton<RemindersBloc>(
        () => RemindersBloc(
          dataManager,
          schedule: syncReminders,
          widget: pushHomeWidget,
          askPermission: requestNotificationPermission,
        ),
      )
      ..registerLazySingleton<SaveMomentBloc>(() => SaveMomentBloc(dataManager))
      ..registerLazySingleton<TourBloc>(() => TourBloc(dataManager))
      ..registerLazySingleton<FocusBloc>(() => FocusBloc(dataManager))
      ..registerLazySingleton<AboutBloc>(
        () => AboutBloc(dataManager, locator<UserBloc>()),
      )
      ..registerLazySingleton<PregnancyBloc>(
        () => PregnancyBloc(dataManager, locator<UserBloc>()),
      )
      ..registerLazySingleton<MilestonesBloc>(
        () => MilestonesBloc(
          dataManager,
          locator<RecordsBloc>(),
          locator<UserBloc>(),
        ),
      )
      ..registerLazySingleton<ChatBloc>(() => ChatBloc(dataManager))
      ..registerLazySingleton<CaptureBloc>(() => CaptureBloc(dataManager))
      // The share sheet for a milestone picture (tests register a fake in its place).
      ..registerLazySingleton<MilestoneSharer>(() => const MilestoneSharer())
      // The store behind the paid plan (tests register a fake in its place).
      ..registerLazySingleton<PurchasesPlatform>(() => PurchasesPlatform())
      ..registerLazySingleton<SubscriptionBloc>(
        () => SubscriptionBloc(
          dataManager,
          locator<UserBloc>(),
          locator<PurchasesPlatform>(),
        ),
      )
      ..registerLazySingleton<UserBloc>(
        () => UserBloc(dataManager)
          ..signOutHooks.addAll([
            (_) => locator<PeriodToolBloc>().clear(),
            (_) => locator<RemindersBloc>().clear(),
            (id) async =>
                id == null ? null : locator<ChatBloc>().clearLocalChats(id),
            (_) => deleteLastSharedPdf(),
          ])
          ..onReady = (p) {
            // Signed in: put her reminders back on the schedule and the widget (a restart can drop both).
            locator<RemindersBloc>().refresh();
            return syncDailyLogReminder(
              p.dailyLogReminderEnabled,
              p.dailyLogReminderTime,
            );
          },
      );

    _registerPageBlocs();
  }

  /// One line per page bloc as the pages are ported, e.g.
  /// `locator.registerFactory<TodayBloc>(() => TodayBloc(locator(), locator<RecordsBloc>(), locator<UserBloc>()));`
  static void _registerPageBlocs() {
    registerAuthBlocs(locator);
    registerTodayBlocs(locator);
    registerGuideBlocs(locator);
    registerTimelineBlocs(locator);
    registerDoctorBlocs(locator);
    registerProfileBlocs(locator);
    locator.registerFactory<LogBleedingBloc>(
      () => LogBleedingBloc(locator(), locator<RecordsBloc>()),
    );
    locator.registerFactory<MainShellBloc>(
      () =>
          MainShellBloc(locator(), locator<RecordsBloc>(), locator<UserBloc>()),
    );
  }
}
