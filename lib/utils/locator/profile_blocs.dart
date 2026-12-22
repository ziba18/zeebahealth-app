// GetIt registrations for the profile feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
import 'package:get_it/get_it.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../blocs/edit_profile_bloc.dart';
import '../../blocs/friends_bloc.dart';
import '../../blocs/path_bloc.dart';
import '../../blocs/period_tool_bloc.dart';
import '../../blocs/profile_bloc.dart';
import '../../blocs/profile_platform.dart';
import '../../blocs/record_detail_bloc.dart';
import '../../blocs/records_bloc.dart';
import '../../blocs/records_list_bloc.dart';
import '../../blocs/settings_bloc.dart';
import '../../blocs/tour_bloc.dart';
import '../../blocs/user_bloc.dart';

void registerProfileBlocs(GetIt locator) {
  locator
    // Phone services the Profile pages use (tests register a fake in its place).
    ..registerLazySingleton<ProfilePlatform>(() => const ProfilePlatform())
    ..registerFactory<ProfileBloc>(
      () => ProfileBloc(
        locator(),
        locator<UserBloc>(),
        locator<RecordsBloc>(),
        locator<PeriodToolBloc>(),
        locator<TourBloc>(),
        locator<ProfilePlatform>(),
        locator<PathBloc>(),
      ),
    )
    ..registerFactory<SettingsBloc>(
      () => SettingsBloc(
        locator(),
        locator<UserBloc>(),
        locator<ProfilePlatform>(),
      ),
    )
    ..registerFactory<EditProfileBloc>(
      () => EditProfileBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<FriendsBloc>(
      () => FriendsBloc(locator(), locator<UserBloc>(), locator<RecordsBloc>()),
    )
    ..registerFactoryParam<RecordsListBloc, RecordKind, void>(
      (kind, _) => RecordsListBloc(locator(), locator<RecordsBloc>(), kind),
    )
    ..registerFactoryParam<RecordDetailBloc, RecordRef, String?>(
      (ref, day) =>
          RecordDetailBloc(locator(), locator<RecordsBloc>(), ref, day: day),
    );
}
