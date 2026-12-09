// Port of rn_legacy/app/(auth)/welcome.tsx.
// Welcome: one character, one line, two buttons (the pattern Duolingo, Finch and Noom share).
// Wren waves in the middle of a calm, slowly drifting glow; the wordmark and the promise sit under it;
// "Get started" and "I already have an account" are stacked at the bottom. Nothing else competes.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/analytics.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/scaffold.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    track(AnalyticsEvent.welcomeViewed);
  }

  @override
  Widget build(BuildContext context) {
    final height = usableHeight(context);
    final wren = height < 700
        ? 176.0
        : height < 800
        ? 208.0
        : 236.0;
    return FlowScreen(
      glow: GlowStrength.full,
      scroll: false,
      footer: [
        Rise(
          delay: const Duration(milliseconds: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FlowButton(
                label: 'auth.get_started'.tr(),
                onPressed: () => context.pushNamed(RouteNames.intro),
              ),
              const SizedBox(height: ZSpace.xxs),
              FlowButton(
                label: 'auth.have_account'.tr(),
                variant: ButtonVariant.text,
                onPressed: () => context.pushNamed(RouteNames.login),
              ),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZSpace.md),
        child: FillOrScroll(
          // Very short windows: the picture gives way first, so the words and buttons always fit.
          builder: (context, height) {
            final fit = (height - 200) / wrenAspect;
            final size = fit < wren ? (fit < 80 ? 80.0 : fit) : wren;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Pop(
                  child: SizedBox(
                    height: size * wrenAspect,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Halo(size: size * 1.75),
                        Wren(
                          mood: WrenMood.wave,
                          size: size,
                          interactive: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: ZSpace.xl),
                Rise(
                  delay: const Duration(milliseconds: 180),
                  child: Column(
                    children: [
                      Txt(
                        'auth.welcome_wordmark'.tr(),
                        header: true,
                        style: ZFont.bold.copyWith(
                          fontSize: 17,
                          height: 22 / 17,
                          letterSpacing: 0.3,
                          color: ZColors.accent,
                        ),
                      ),
                      const SizedBox(height: ZSpace.xs),
                      Txt(
                        'auth.welcome_headline'.tr(),
                        textAlign: TextAlign.center,
                        style: ZFont.bold.copyWith(
                          fontSize: 38,
                          height: 44 / 38,
                          letterSpacing: -0.8,
                          color: ZColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
