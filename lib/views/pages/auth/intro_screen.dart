// Port of rn_legacy/app/(auth)/intro.tsx.
// Three light pages before sign-up: Record · Prove · Reach. One picture, one line, one big "Next" each.
// Tapping is all it needs (no swiping); "Skip" is always visible; Back steps back a page.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/intro_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/scaffold.dart';

const _pages = [
  (
    icon: ClayIconName.record,
    word: 'auth.intro_record_word',
    line: 'auth.intro_record_line',
  ),
  (
    icon: ClayIconName.prove,
    word: 'auth.intro_prove_word',
    line: 'auth.intro_prove_line',
  ),
  (
    icon: ClayIconName.reach,
    word: 'auth.intro_reach_word',
    line: 'auth.intro_reach_line',
  ),
];

const _reachPhoto = 'assets/photos/report-waiting-room.jpg';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<IntroBloc>(),
    child: const _IntroView(),
  );
}

class _IntroView extends StatelessWidget {
  const _IntroView();

  void _signUp(BuildContext context) => context.pushNamed(RouteNames.register);

  @override
  Widget build(BuildContext context) {
    final page = context.select((IntroBloc b) => b.page);
    final p = _pages[page];
    final last = page == _pages.length - 1;
    final art = usableHeight(context) < 700 ? 132.0 : 168.0;
    return WebPageTitle(
      title: p.word.tr(),
      child: FlowScreen(
        glow: GlowStrength.full,
        scroll: false,
        back: true,
        onBack: () {
          if (!context.read<IntroBloc>().back()) context.pop();
        },
        right: PressScale(
          haptic: PressHaptic.none,
          semanticsLabel: 'auth.skip_a11y'.tr(),
          onPressed: () => _signUp(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
            child: Txt(
              'auth.skip'.tr(),
              style: ZFont.semibold.copyWith(
                fontSize: 17,
                height: 22 / 17,
                color: ZColors.accent,
              ),
            ),
          ),
        ),
        footer: [
          Semantics(
            label: 'auth.page_of'.tr(
              namedArgs: {'page': '${page + 1}', 'total': '${_pages.length}'},
            ),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: ZSpace.xs),
              child: SizedBox(
                height: 28,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++) ...[
                      if (i > 0) const SizedBox(width: 7),
                      AnimatedContainer(
                        duration: ZMotion.fast,
                        width: i == page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == page
                              ? ZColors.accent
                              : ZColors.borderStrong.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          FlowButton(
            label: (last ? 'auth.continue' : 'auth.next').tr(),
            onPressed: () =>
                last ? _signUp(context) : context.read<IntroBloc>().next(),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.lg),
          child: FillOrScroll(
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: art * 1.25,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Halo(size: art * 2.1),
                      Transform.translate(
                        offset: const Offset(-ZSpace.md / 2, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Wren stays put and points; only the picture changes with the page.
                            Transform.translate(
                              offset: const Offset(ZSpace.sm, ZSpace.xxs),
                              child: Wren(
                                mood: WrenMood.point,
                                pointAt: WrenPointAt.right,
                                size: art * 0.74,
                                decorative: true,
                              ),
                            ),
                            Pop(
                              key: ValueKey(page),
                              // The last page shows the photograph (owner, 23 Nov 2026) in place of the drawn icon.
                              child: p.icon == ClayIconName.reach
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        ZRadii.card,
                                      ),
                                      child: Image.asset(
                                        _reachPhoto,
                                        width: art * 1.1,
                                        height: art * 1.25,
                                        fit: BoxFit.cover,
                                        cacheWidth:
                                            (art *
                                                    1.1 *
                                                    MediaQuery.devicePixelRatioOf(
                                                      context,
                                                    ))
                                                .round(),
                                        excludeFromSemantics: true,
                                      ),
                                    )
                                  : ClayIcon(p.icon, size: art),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ZSpace.xl),
                Rise(
                  key: ValueKey('words$page'),
                  delay: const Duration(milliseconds: 90),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
                    child: Column(
                      children: [
                        Txt(
                          p.word.tr().toUpperCase(),
                          style: ZFont.display.copyWith(
                            fontSize: 15,
                            height: 20 / 15,
                            letterSpacing: 1.6,
                            color: ZColors.accent,
                          ),
                        ),
                        const SizedBox(height: ZSpace.xs),
                        Txt(
                          p.line.tr(),
                          header: true,
                          textAlign: TextAlign.center,
                          style: ZFont.display.copyWith(
                            fontSize: 30,
                            height: 36 / 30,
                            letterSpacing: -0.6,
                            color: ZColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
