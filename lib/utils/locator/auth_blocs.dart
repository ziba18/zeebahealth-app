// GetIt registrations for the auth feature's blocs (page blocs: registerFactory / registerFactoryParam;
// app-wide ones: registerLazySingleton + add to main_providers.dart). Called from GetItLocator.setUp().
import 'package:get_it/get_it.dart';

import '../../blocs/consent_bloc.dart';
import '../../blocs/focus_bloc.dart';
import '../../blocs/forgot_password_bloc.dart';
import '../../blocs/intro_bloc.dart';
import '../../blocs/login_bloc.dart';
import '../../blocs/onboarding_basics_bloc.dart';
import '../../blocs/onboarding_last_period_bloc.dart';
import '../../blocs/onboarding_name_bloc.dart';
import '../../blocs/onboarding_ready_bloc.dart';
import '../../blocs/onboarding_reminders_bloc.dart';
import '../../blocs/period_tool_bloc.dart';
import '../../blocs/records_bloc.dart';
import '../../blocs/register_bloc.dart';
import '../../blocs/social_auth_bloc.dart';
import '../../blocs/user_bloc.dart';
import '../../blocs/verify_email_bloc.dart';

void registerAuthBlocs(GetIt locator) {
  locator
    ..registerFactory<IntroBloc>(() => IntroBloc(locator()))
    ..registerFactory<LoginBloc>(
      () => LoginBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<RegisterBloc>(
      () => RegisterBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<ForgotPasswordBloc>(
      () => ForgotPasswordBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<VerifyEmailBloc>(
      () => VerifyEmailBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<ConsentBloc>(
      () => ConsentBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<SocialAuthBloc>(
      () => SocialAuthBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<OnboardingNameBloc>(
      () => OnboardingNameBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<OnboardingBasicsBloc>(
      () => OnboardingBasicsBloc(locator(), locator<FocusBloc>()),
    )
    ..registerFactory<OnboardingLastPeriodBloc>(
      () => OnboardingLastPeriodBloc(
        locator(),
        locator<RecordsBloc>(),
        locator<PeriodToolBloc>(),
      ),
    )
    ..registerFactory<OnboardingRemindersBloc>(
      () => OnboardingRemindersBloc(locator(), locator<UserBloc>()),
    )
    ..registerFactory<OnboardingReadyBloc>(
      () => OnboardingReadyBloc(locator(), locator<UserBloc>()),
    );
}
