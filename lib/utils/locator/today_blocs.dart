// GetIt registrations for the today feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
// SaveMomentBloc (app-wide) is registered in locator.dart and provided in main_providers.dart.
import 'package:get_it/get_it.dart';

import '../../blocs/add_appointment_bloc.dart';
import '../../blocs/capture_bloc.dart';
import '../../blocs/capture_sheet_bloc.dart';
import '../../blocs/log_bloc.dart';
import '../../blocs/records_bloc.dart';
import '../../blocs/save_moment_bloc.dart';
import '../../blocs/today_bloc.dart';
import '../../blocs/user_bloc.dart';

void registerTodayBlocs(GetIt locator) {
  locator
    ..registerFactory<TodayBloc>(
      () => TodayBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<UserBloc>(),
        locator<SaveMomentBloc>(),
      ),
    )
    // One per capture session, with the options the sheet was opened with.
    ..registerFactoryParam<CaptureSheetBloc, CaptureOptions, void>(
      (options, _) => CaptureSheetBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<CaptureBloc>(),
        locator<SaveMomentBloc>(),
        options,
      ),
    )
    // One per opening of the log page, with the options it was opened with.
    ..registerFactoryParam<LogBloc, CaptureOptions, void>(
      (options, _) => LogBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<CaptureBloc>(),
        locator<SaveMomentBloc>(),
        options,
      ),
    )
    ..registerFactory<AddAppointmentBloc>(
      () => AddAppointmentBloc(locator(), locator<RecordsBloc>()),
    );
}
