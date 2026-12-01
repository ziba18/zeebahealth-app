// Port of rn_legacy/components/auth/OnboardingScreen.tsx.
// One question per screen, asked by Wren.
//   top bar    Back (not on the first question) · segmented progress · "2 of 4"
//   Wren       at the side with a speech bubble that asks the question; the mood changes as she answers
//   answers    whatever the screen passes as children (big cards, a field, the calendar)
//   bottom     the main button, pinned, always in the same place
// Before the first question Wren says hello and how many questions there are (once per sign-up).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../kit/kit.dart' hide BigButton;
import '../onboarding/backdrop.dart';
import '../onboarding/scaffold.dart';

/// "one" … "five", else the number.
String _numberWord(int n) => n >= 1 && n <= 5 ? 'onboarding.n_$n'.tr() : '$n';

/// The short hello before the first question: Wren waves and says how many questions there are.
class _WrenHello extends StatelessWidget {
  const _WrenHello({required this.total, required this.onStart});
  final int total;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final short = usableHeight(context) < 700;
    return FlowScreen(
      glow: GlowStrength.full,
      scroll: false,
      canPop: false,
      footer: [
        FlowButton(label: 'onboarding.lets_start'.tr(), onPressed: onStart),
      ],
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZSpace.xl),
        child: Center(
          child: SingleChildScrollView(
            child: Pop(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: WrenSays(
                  side: WrenSaysSide.top,
                  mood: WrenMood.wave,
                  size: short ? 150 : 190,
                  text: 'onboarding.hello'.tr(),
                  textVariant: TxtVariant.title,
                  header: true,
                  bubblePadding: const EdgeInsets.symmetric(
                    vertical: ZSpace.md,
                    horizontal: ZSpace.lg,
                  ),
                  child: Txt(
                    'onboarding.just_n'.tr(
                      namedArgs: {'n': _numberWord(total)},
                    ),
                    color: ZColors.ink2,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.question,
    required this.ask,
    this.hint,
    this.mood = WrenMood.idle,
    this.pointAt,
    this.back = true,
    this.onBack,
    required this.children,
    required this.footer,
  });

  /// Which question this is; the step number and total come from it.
  final QuestionKey question;

  /// Wren's question: short, plain, one sentence. It is the screen's heading.
  final String ask;

  /// A quieter second line in the bubble (what to do, or a word back once she has answered).
  final String? hint;
  final WrenMood mood;
  final WrenPointAt? pointAt;

  /// Show Back. Ignored on the first question (there is nothing to go back to).
  final bool back;

  /// Back goes somewhere other than the previous screen (a question asked in two parts).
  final VoidCallback? onBack;
  final List<Widget> children;

  /// The pinned bottom bar: the main button, with any error above it.
  final List<Widget> footer;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final ({int step, int total, bool first}) _q = questionStep(
    widget.question,
  );
  late bool _greeted = !_q.first || hasGreeted();

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final (:step, :total, :first) = _q;
    return WebPageTitle(
      title: w.ask,
      child: !_greeted
          ? _WrenHello(
              total: total,
              onStart: () {
                markGreeted();
                setState(() => _greeted = true);
              },
            )
          : _question(context, step, total, first),
    );
  }

  Widget _question(BuildContext context, int step, int total, bool first) {
    final w = widget;
    final short = usableHeight(context) < 700;
    final showBack = w.back && !first;
    return FlowScreen(
      back: showBack,
      onBack: w.onBack,
      // The first question can't be swiped away (there is nothing behind it to return to).
      canPop: showBack,
      top: ProgressSteps(total: total, current: step),
      right: Semantics(
        label: 'onboarding.question_of'.tr(
          namedArgs: {'step': '$step', 'total': '$total'},
        ),
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Txt(
            'onboarding.step_of'.tr(
              namedArgs: {'step': '$step', 'total': '$total'},
            ),
            textAlign: TextAlign.right,
            style: ZFont.semibold.copyWith(
              fontSize: 15,
              height: 20 / 15,
              color: ZColors.ink2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
      footer: w.footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rise(
            child: Padding(
              padding: const EdgeInsets.only(
                top: ZSpace.xxs,
                bottom: ZSpace.md,
              ),
              child: Transform.translate(
                offset: const Offset(-ZSpace.xs, 0),
                child: WrenSays(
                  text: w.ask,
                  mood: w.mood,
                  pointAt: w.pointAt,
                  size: short ? 72 : 92,
                  textVariant: TxtVariant.hero,
                  header: true,
                  bubblePadding: const EdgeInsets.symmetric(
                    vertical: ZSpace.sm + 2,
                    horizontal: ZSpace.md,
                  ),
                  child: w.hint == null
                      ? null
                      : Semantics(
                          liveRegion: true,
                          child: Txt(w.hint!, variant: TxtVariant.secondary),
                        ),
                ),
              ),
            ),
          ),
          ...w.children,
        ],
      ),
    );
  }
}
