// Everything that sits around the navigator for the whole app (was the RN root layout's wrappers): the
// tablet / wide-web width cap, the toast host, the privacy cover, the fatal-error screen, and taps on the
// daily reminder.
// flow_showcase is built on Flutter's own Material library, so its theme has to come from there.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as fm show Theme, ThemeData;
import 'package:material_ui/material_ui.dart';

import 'blocs/reminders_bloc.dart';
import 'blocs/user_bloc.dart';
import 'router/go_router.dart';
import 'router/routes.dart';
import 'styles/showcase_theme.dart';
import 'styles/tokens.dart';
import 'utils/locator.dart';
import 'utils/platform/app_appearance.dart';
import 'utils/platform/crash_guard.dart';
import 'utils/platform/notifications.dart';
import 'views/components/guide/tour_overlay.dart' show TourLayer;
import 'views/components/kit/kit.dart';
import 'views/components/shell/privacy_cover.dart';

class MaterialAppChild extends StatefulWidget {
  const MaterialAppChild({super.key, required this.child});
  final Widget child;

  @override
  State<MaterialAppChild> createState() => _MaterialAppChildState();
}

class _MaterialAppChildState extends State<MaterialAppChild> {
  // For the guided tour's card only (see styles/showcase_theme.dart).
  // Built per build: it carries the palette's colours.
  fm.ThemeData _showcaseTheme(BuildContext context) => buildShowcaseTheme(
    // The narrowest phones (320 wide, or a larger phone with the display zoomed): a smaller Next button,
    // so the tour's twelve dots fit beside it (see tourStyle in guide/tour_overlay.dart).
    tight: MediaQuery.sizeOf(context).width < 360,
  );

  @override
  void initState() {
    super.initState();
    dailyLogReminderTaps.addListener(_onReminderTap);
    reminderTaps.addListener(_onOwnReminderTap);
    // Back in the app: the widget's list moves on with the clock. A new look: the widget follows it.
    _life = AppLifecycleListener(onResume: _refreshReminders);
    AppAppearance.instance.mode.addListener(_refreshReminders);
    if (reminderTaps.value > 0) _onOwnReminderTap();
    if (dailyLogReminderTaps.value > 0) {
      _onReminderTap(); // launched cold from the notification
    }
  }

  @override
  void dispose() {
    dailyLogReminderTaps.removeListener(_onReminderTap);
    reminderTaps.removeListener(_onOwnReminderTap);
    AppAppearance.instance.mode.removeListener(_refreshReminders);
    _life.dispose();
    super.dispose();
  }

  // Route taps on the daily log reminder straight to Today (where capture starts), whether the app was already
  // open or launched cold from the notification. Waits for the session restore so the redirect doesn't eat it.
  late final AppLifecycleListener _life;
  void _refreshReminders() {
    if (locator<UserBloc>().user != null) locator<RemindersBloc>().refresh();
  }

  void _onReminderTap() => _goWhenReady(RouteNames.today);

  // A tap on a medicine or appointment reminder opens her list of reminders.
  void _onOwnReminderTap() => _goWhenReady(RouteNames.reminders);

  /// [route] is a route NAME (RouteNames).
  void _goWhenReady(String route) {
    final user = locator<UserBloc>();
    void go() => locator<GoRouterProvider>().router.pushNamed(route);
    if (user.isInitialized) {
      go();
      return;
    }
    void once() {
      if (!user.isInitialized) return;
      user.removeListener(once);
      go();
    }

    user.addListener(once);
  }

  @override
  Widget build(BuildContext context) {
    // Tablets and wide web windows: the app keeps a phone-width column in the middle.
    final wide = MediaQuery.sizeOf(context).width >= ZLayout.maxContentWidth;
    final content = wide
        ? ColoredBox(
            color: ZColors.canvas,
            child: Center(
              child: SizedBox(
                width: ZLayout.maxContentWidth,
                child: widget.child,
              ),
            ),
          )
        : widget.child;

    return ValueListenableBuilder<Object?>(
      valueListenable: fatalError,
      // The toast sits above every screen (just over the tab bar); the privacy cover above everything.
      builder: (context, error, _) => error != null
          ? ErrorScreen(error: error, onRetry: clearFatalError)
          // A transparent Material above the navigator: pages, root-overlay sheets and the toast all get Material's
          // default text style (text with no Material ancestor shows Flutter's yellow double underline).
          : PrivacyCover(
              child: fm.Theme(
                data: _showcaseTheme(context),
                child: Material(
                  type: MaterialType.transparency,
                  // The guides' layer is last: it fills the window, over the column and its margins.
                  child: Stack(
                    children: [content, const ToastHost(), const TourLayer()],
                  ),
                ),
              ),
            ),
    );
  }
}
