// Port of rn_legacy/app/(auth)/onboarding/ready.tsx.
// The end of the questions, in two beats on one screen:
//   1. "Making your record": Wren thinks while three lines tick off (about two seconds).
//   2. "You're all set": Wren is proud, one burst of confetti, one success tap, and ONE next action:
//      her first note, which goes straight onto her report.
// Under Reduce Motion the first beat is skipped and everything is simply shown. Can't be swiped away.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/onboarding_ready_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/choice_card.dart';
import '../../components/onboarding/scaffold.dart';

const _lines = [
  (icon: ClayIconName.record, label: 'onboarding.ready_record'),
  (icon: ClayIconName.prove, label: 'onboarding.ready_charts'),
  (icon: ClayIconName.reach, label: 'onboarding.ready_report'),
];

class OnboardingReadyScreen extends StatelessWidget {
  const OnboardingReadyScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<OnboardingReadyBloc>(),
    child: const _ReadyView(),
  );
}

class _ReadyView extends StatefulWidget {
  const _ReadyView();

  @override
  State<_ReadyView> createState() => _ReadyViewState();
}

class _ReadyViewState extends State<_ReadyView> {
  @override
  void initState() {
    super.initState();
    // Starting notifies: never during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OnboardingReadyBloc>().start(
        reduceMotion: MediaQuery.disableAnimationsOf(context),
      );
    });
  }

  void _go(bool note) {
    final capture = context.read<CaptureBloc>();
    context.pushNamed(RouteNames.today);
    if (note) {
      unawaited(
        Future<void>.delayed(
          const Duration(milliseconds: 350),
          () =>
              capture.openCapture(const CaptureOptions(mode: CaptureMode.type)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = context.select((OnboardingReadyBloc b) => b.done);
    final ticked = context.select((OnboardingReadyBloc b) => b.ticked);
    final fire = context.select((OnboardingReadyBloc b) => b.fire);
    final first = context.select((OnboardingReadyBloc b) => b.firstName);
    final short = usableHeight(context) < 700;
    return WebPageTitle(
      title: 'onboarding.ready_page_title'.tr(),
      child: Stack(
        children: [
          FlowScreen(
            glow: GlowStrength.full,
            scroll: false,
            canPop: false,
            footerMinHeight: 56 + 48 + ZSpace.xs + ZSpace.md,
            footer: [
              if (done)
                Rise(
                  delay: const Duration(milliseconds: 260),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FlowButton(
                        label: 'onboarding.first_note'.tr(),
                        icon: 'pencil',
                        onPressed: () => _go(true),
                      ),
                      const SizedBox(height: ZSpace.xxs),
                      FlowButton(
                        label: 'onboarding.look_around'.tr(),
                        variant: ButtonVariant.text,
                        onPressed: () => _go(false),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox.shrink(),
            ],
            child: Padding(
              padding: const EdgeInsets.only(bottom: ZSpace.md),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: wrenHero(
                          size: short ? 132 : 176,
                          wren: Wren(
                            mood: done ? WrenMood.proud : WrenMood.thinking,
                            size: short ? 132 : 176,
                            decorative: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: ZSpace.lg),
                      Semantics(
                        liveRegion: true,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 100),
                          child: Center(
                            child: done
                                ? Pop(
                                    key: const ValueKey('done'),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Txt(
                                          first.isNotEmpty
                                              ? 'onboarding.all_set_name'.tr(
                                                  namedArgs: {'name': first},
                                                )
                                              : 'onboarding.all_set'.tr(),
                                          variant: TxtVariant.largeTitle,
                                          header: true,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: ZSpace.xs),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 300,
                                          ),
                                          child: Txt(
                                            'onboarding.first_note_lede'.tr(),
                                            textAlign: TextAlign.center,
                                            style: ZFont.regular.copyWith(
                                              fontSize: 19,
                                              height: 25 / 19,
                                              letterSpacing: -0.3,
                                              color: ZColors.ink2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Txt(
                                    'onboarding.making'.tr(),
                                    variant: TxtVariant.title,
                                    header: true,
                                    textAlign: TextAlign.center,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: ZSpace.lg),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpace.md,
                        ),
                        decoration: BoxDecoration(
                          color: ZColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: ZColors.hairline,
                            width: 0.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              color: Color(0x0A000000),
                            ),
                            BoxShadow(
                              offset: Offset(0, 10),
                              blurRadius: 28,
                              color: Color(0x12000000),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < _lines.length; i++)
                              Container(
                                constraints: const BoxConstraints(
                                  minHeight: 56,
                                ),
                                decoration: i > 0
                                    ? BoxDecoration(
                                        border: Border(
                                          top: BorderSide(
                                            color: ZColors.hairline,
                                            width: 0.5,
                                          ),
                                        ),
                                      )
                                    : null,
                                child: Row(
                                  children: [
                                    ClayIcon(_lines[i].icon, size: 36),
                                    const SizedBox(width: ZSpace.sm),
                                    Expanded(
                                      child: Txt(
                                        _lines[i].label.tr(),
                                        style: ZFont.semibold.copyWith(
                                          fontSize: 17,
                                          height: 22 / 17,
                                          color: ticked > i
                                              ? ZColors.ink
                                              : ZColors.ink2,
                                        ),
                                      ),
                                    ),
                                    Tick(on: ticked > i, size: 24),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(child: Confetti(fire: fire, originY: 0.3)),
          ),
        ],
      ),
    );
  }
}
