// App-wide providers (blueprint `mainProviders`). The blocs are GetIt singletons, so the tree gets them with
// `.value` and never disposes them.
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../blocs/capture_bloc.dart';
import '../blocs/chat_bloc.dart';
import '../blocs/period_tool_bloc.dart';
import '../blocs/records_bloc.dart';
import '../blocs/reminders_bloc.dart';
import '../blocs/save_moment_bloc.dart';
import '../blocs/subscription_bloc.dart';
import '../blocs/milestones_bloc.dart';
import '../blocs/tour_bloc.dart';
import '../blocs/about_bloc.dart';
import '../blocs/focus_bloc.dart';
import '../blocs/pregnancy_bloc.dart';
import '../blocs/user_bloc.dart';
import 'locator.dart';

List<SingleChildWidget> get mainProviders => [
  ChangeNotifierProvider<UserBloc>.value(value: locator<UserBloc>()),
  ChangeNotifierProvider<RecordsBloc>.value(value: locator<RecordsBloc>()),
  ChangeNotifierProvider<PeriodToolBloc>.value(
    value: locator<PeriodToolBloc>(),
  ),
  ChangeNotifierProvider<RemindersBloc>.value(value: locator<RemindersBloc>()),
  ChangeNotifierProvider<ChatBloc>.value(value: locator<ChatBloc>()),
  ChangeNotifierProvider<CaptureBloc>.value(value: locator<CaptureBloc>()),
  ChangeNotifierProvider<SaveMomentBloc>.value(
    value: locator<SaveMomentBloc>(),
  ),
  ChangeNotifierProvider<MilestonesBloc>.value(
    value: locator<MilestonesBloc>(),
  ),
  ChangeNotifierProvider<TourBloc>.value(value: locator<TourBloc>()),
  ChangeNotifierProvider<FocusBloc>.value(value: locator<FocusBloc>()),
  ChangeNotifierProvider<AboutBloc>.value(value: locator<AboutBloc>()),
  ChangeNotifierProvider<PregnancyBloc>.value(value: locator<PregnancyBloc>()),
  ChangeNotifierProvider<SubscriptionBloc>.value(
    value: locator<SubscriptionBloc>(),
  ),
];
