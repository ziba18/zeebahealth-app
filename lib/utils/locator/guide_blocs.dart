// GetIt registrations for the guide feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
// MilestonesBloc and TourBloc are app-wide singletons registered in locator.dart; this file holds the guide /
// chat page blocs.
import 'package:get_it/get_it.dart';

import '../../blocs/capture_bloc.dart';
import '../../blocs/chat_bloc.dart';
import '../../blocs/chat_screen_bloc.dart';
import '../../blocs/user_bloc.dart';

void registerGuideBlocs(GetIt locator) {
  locator.registerFactory<ChatScreenBloc>(
    () => ChatScreenBloc(
      locator(),
      locator<ChatBloc>(),
      locator<UserBloc>(),
      locator<CaptureBloc>(),
    ),
  );
}
