// The part of rn_legacy/app/(auth)/_layout.tsx that is behaviour, not routing: wake the backend when the auth
// screens open and whenever the app returns from the background while one is showing, so the sign-in tap doesn't
// pay for a cold start. RN did it once in the (auth) stack's layout; go_router has no layout for that group, so
// every first-run screen wraps itself in this (FlowScreen does) and only the first one mounted warms on open,
// like the layout did.
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/user_bloc.dart';

class AuthWarmer extends StatefulWidget {
  const AuthWarmer({super.key, required this.child});
  final Widget child;

  /// How the backend is woken (tests replace it to count calls without a network).
  static void Function(BuildContext context) warm = (context) =>
      context.read<UserBloc>().dataManager.warmBackend();

  static int _mounted = 0;

  /// Several auth screens can be on the stack at once; one resume wakes the server once.
  static DateTime? _lastResume;

  @override
  State<AuthWarmer> createState() => _AuthWarmerState();
}

class _AuthWarmerState extends State<AuthWarmer> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    final first = AuthWarmer._mounted == 0;
    AuthWarmer._mounted++;
    WidgetsBinding.instance.addObserver(this);
    if (first) AuthWarmer.warm(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final now = DateTime.now();
    final last = AuthWarmer._lastResume;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      return;
    }
    AuthWarmer._lastResume = now;
    AuthWarmer.warm(context);
  }

  @override
  void dispose() {
    AuthWarmer._mounted--;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
