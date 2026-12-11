// Port of rn_legacy/app/index.tsx.
// The first thing anyone sees: Wren, awake and breathing, while the saved session is restored. Under her, one
// line that says what is happening and a thin bar that fills over the longest the wait can be (6 s with a copy
// of her record on the phone, 20 s without), so a slow server never looks like a frozen app.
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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _left = false;

  /// The bar: fills over the time the launch check may take (UserBloc.launchWait), slowing as it goes, so it
  /// is honest about how long the wait can be and never sits full while she is still waiting.
  late final AnimationController _progress = AnimationController(vsync: this)
    ..addListener(_onTick);
  Duration? _wait;

  /// 0 opening · 1 checking her record · 2 the connection is slow.
  int _stage = 0;

  static const _checkingAfter = Duration(milliseconds: 1500);

  void _onTick() {
    final wait = _wait;
    if (wait == null) return;
    final elapsed = wait * _progress.value;
    // The slow message comes once most of the wait has gone, and never before four seconds.
    final slowAfter = wait * 0.6 > const Duration(seconds: 4)
        ? wait * 0.6
        : const Duration(seconds: 4);
    final stage = elapsed >= slowAfter
        ? 2
        : elapsed >= _checkingAfter
        ? 1
        : 0;
    if (stage != _stage) setState(() => _stage = stage);
  }

  void _start(Duration wait) {
    if (_wait != null) return;
    _wait = wait;
    _progress.duration = wait;
    _progress.forward();
  }

  void _route() {
    if (_left || !mounted) return;
    final u = context.read<UserBloc>();
    if (!u.isInitialized) return;
    _left = true;
    context.pushNamed(
      u.session != null
          ? routeForSignIn(u.profile, u.user)
          : RouteNames.welcome,
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialized = context.select((UserBloc b) => b.isInitialized);
    final wait = context.select((UserBloc b) => b.launchWait);
    final hasCopy = context.select((UserBloc b) => b.launchHasCopy);
    if (wait != null && !initialized) _start(wait);
    // Navigating is not done during a build: after this frame.
    if (initialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _route());
    }
    final words = switch (_stage) {
      0 => 'auth.opening',
      1 => 'auth.opening_checking',
      _ => hasCopy ? 'auth.opening_slow_copy' : 'auth.opening_slow',
    }.tr();
    return Scaffold(
      backgroundColor: ZColors.canvas,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              wrenHero(
                size: 132,
                wren: const Wren(size: 132, decorative: true),
              ),
              const SizedBox(height: ZSpace.md),
              // The words say what the bar means, so a screen reader hears each change and skips the bar.
              Semantics(
                liveRegion: true,
                child: AnimatedSwitcher(
                  duration: ZMotion.fast,
                  child: Txt(
                    words,
                    key: ValueKey(words),
                    color: ZColors.ink2,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: ZSpace.md),
              ExcludeSemantics(
                child: SizedBox(
                  width: 160,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(ZRadii.pill),
                    child: ColoredBox(
                      color: ZColors.chartTrack,
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          // Quick at first, slower towards the end; full only when the app is ready.
                          widthFactor: initialized
                              ? 1
                              : 0.95 *
                                    Curves.easeOutCubic.transform(
                                      _progress.value,
                                    ),
                          child: ColoredBox(color: ZColors.ink),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
