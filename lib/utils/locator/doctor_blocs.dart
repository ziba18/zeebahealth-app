// GetIt registrations for the doctor feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
//
// DoctorBloc holds the builder choices for the session (the RN zustand store lived until the app closed), so it is
// a lazy singleton; the doctor pages provide it with ChangeNotifierProvider.value (it is not in mainProviders).
import 'package:get_it/get_it.dart';

import '../../blocs/doctor_bloc.dart';
import '../../blocs/doctor_tab_bloc.dart';
import '../../blocs/milestones_bloc.dart';
import '../../blocs/path_bloc.dart';
import '../../blocs/questions_bloc.dart';
import '../../blocs/records_bloc.dart';
import '../../blocs/show_bloc.dart';
import '../../blocs/user_bloc.dart';
import '../platform/doctor_pdf.dart';

void registerDoctorBlocs(GetIt locator) {
  locator
    ..registerLazySingleton<DoctorPdf>(() => const DoctorPdf())
    ..registerLazySingleton<DoctorBloc>(
      () => DoctorBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<UserBloc>(),
        locator<PathBloc>(),
      ),
    )
    ..registerFactory<DoctorTabBloc>(
      () => DoctorTabBloc(
        locator(),
        locator<DoctorBloc>(),
        locator<RecordsBloc>(),
        locator<MilestonesBloc>(),
        locator<DoctorPdf>(),
      ),
    )
    ..registerFactory<QuestionsBloc>(
      () => QuestionsBloc(
        locator(),
        locator<DoctorBloc>(),
        locator<RecordsBloc>(),
      ),
    )
    ..registerFactory<ShowBloc>(
      () => ShowBloc(locator(), locator<DoctorBloc>()),
    );
}
