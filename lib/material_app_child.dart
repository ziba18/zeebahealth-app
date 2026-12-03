// Everything that sits around the navigator for the whole app (was the RN root layout's wrappers): the
// tablet / wide-web width cap, the toast host, the privacy cover, the fatal-error screen, and taps on the
// daily reminder.
import 'package:material_ui/material_ui.dart';

import 'blocs/user_bloc.dart';
import 'router/go_router.dart';
import 'router/routes.dart';
import 'styles/tokens.dart';
import 'utils/locator.dart';
import 'utils/platform/crash_guard.dart';
import 'utils/platform/notifications.dart';
import 'views/components/kit/kit.dart';
import 'views/components/shell/privacy_cover.dart';

class MaterialAppChild extends StatefulWidget {
  const MaterialAppChild({super.key, required this.child});
  final Widget child;

  @override
  State<MaterialAppChild> createState() => _MaterialAppChildState();
}

class _MaterialAppChildState extends State<MaterialAppChild> {
  @override
  void initState() {
    super.initState();
    dailyLogReminderTaps.addListener(_onReminderTap);
    if (dailyLogReminderTaps.value > 0) {
      _onReminderTap(); // launched cold from the notification
    }
  }

  @override
  void dispose() {
    dailyLogReminderTaps.removeListener(_onReminderTap);
    super.dispose();
  }

  // Route taps on the daily log reminder straight to Today (where capture starts), whether the app was already
  // open or launched cold from the notification. Waits for the session restore so the redirect doesn't eat it.
  void _onReminderTap() {
    final user = locator<UserBloc>();
    void go() => locator<GoRouterProvider>().router.go(Routes.today);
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
              child: Material(
                type: MaterialType.transparency,
                child: Stack(children: [content, const ToastHost()]),
              ),
            ),
    );
  }
}
