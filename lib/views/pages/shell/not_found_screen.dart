// A link or route that does not exist (a stale deep link, a typed web address). Never a dead end: it says so
// and offers the way home. The router's redirect sends a signed-out visitor to Welcome from Today.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import '../../components/kit/kit.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => ScreenLarge(
    title: 'shell.not_found_title'.tr(),
    scroll: false,
    children: [
      EmptyState(
        icon: 'search',
        message: 'shell.not_found_message'.tr(),
        action: EmptyAction(
          'shell.not_found_home'.tr(),
          () => context.pushNamed(RouteNames.splash),
        ),
      ),
    ],
  );
}
