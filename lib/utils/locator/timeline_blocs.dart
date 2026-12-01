// GetIt registrations for the timeline feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
import 'package:get_it/get_it.dart';

import '../../blocs/bleeding_day_bloc.dart';
import '../../blocs/entry_bloc.dart';
import '../../blocs/period_run_bloc.dart';
import '../../blocs/period_tool_bloc.dart';
import '../../blocs/period_tracker_bloc.dart';
import '../../blocs/records_bloc.dart';
import '../../blocs/timeline_bloc.dart';
import '../../blocs/user_bloc.dart';

void registerTimelineBlocs(GetIt locator) {
  locator
    // The Evidence tab's view choices for the session (RN zustand store). Plain state, not provided in the tree.
    ..registerLazySingleton<TimelineSession>(TimelineSession.new)
    ..registerFactory<TimelineBloc>(
      () => TimelineBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<UserBloc>(),
        locator<PeriodToolBloc>(),
        locator<TimelineSession>(),
      ),
    )
    ..registerFactoryParam<EntryBloc, String, void>(
      (id, _) => EntryBloc(locator(), locator<RecordsBloc>(), id),
    )
    ..registerFactoryParam<BleedingDayBloc, String, void>(
      (date, _) => BleedingDayBloc(locator(), locator<RecordsBloc>(), date),
    )
    ..registerFactoryParam<PeriodRunBloc, String, void>(
      (start, _) => PeriodRunBloc(locator(), locator<RecordsBloc>(), start),
    )
    ..registerFactory<PeriodTrackerBloc>(
      () => PeriodTrackerBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<PeriodToolBloc>(),
      ),
    );
}
