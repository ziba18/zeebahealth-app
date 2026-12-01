// Port of rn_legacy/app/index.tsx.
// The first thing anyone sees: Wren, awake and breathing, while the saved session is restored.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../router/sign_in_route.dart';
import '../../../styles/tokens.dart';
import '../../components/kit/kit.dart' hide BigButton;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _left = false;

  void _route() {
    if (_left || !mounted) return;
    final u = context.read<UserBloc>();
    if (!u.isInitialized) return;
    _left = true;
    context.go(
      u.session != null ? routeForSignIn(u.profile, u.user) : Routes.welcome,
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialized = context.select((UserBloc b) => b.isInitialized);
    // Navigating is not done during a build: after this frame.
    if (initialized)
      WidgetsBinding.instance.addPostFrameCallback((_) => _route());
    return Scaffold(
      backgroundColor: ZColors.canvas,
      body: Semantics(
        liveRegion: true,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Wren(size: 132, decorative: true),
              const SizedBox(height: ZSpace.md),
              Txt('auth.opening'.tr(), color: ZColors.ink2),
            ],
          ),
        ),
      ),
    );
  }
}
