// Port of rn_legacy/components/auth/OnboardingScreen.tsx.
// One question per screen, asked by Wren.
//   top bar    "2 of 4" over the segmented progress bar
//   question   in plain words at the left with a line under it; Wren small at the side, her mood changing as
//              she answers
//   answers    whatever the screen passes as children (full-width rows, a field, the calendar)
//   bottom     Back (round) beside the main button, pinned, always in the same place; on the first question
//              it goes back to Wren's hello (owner, 14 Dec 2026: MyFitnessPal's name page has Back too)
// The layout follows MyFitnessPal's sign-up questions (owner's recording, 13 Dec 2026): one question, full-width
// answers, one main button at the bottom that reads "Skip" until she has answered an optional question.
// Before the first question Wren says hello and how many questions there are (once per sign-up).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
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

/// Where she is: "2 of 5" over the segmented progress bar. The top of every question, and of the short
/// encouragement page that follows one.
class QuestionProgress extends StatelessWidget {
  const QuestionProgress({super.key, required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        label: 'onboarding.question_of'.tr(
          namedArgs: {'step': '$step', 'total': '$total'},
        ),
        excludeSemantics: true,
        child: Txt(
          'onboarding.step_of'.tr(
            namedArgs: {'step': '$step', 'total': '$total'},
          ),
          textAlign: TextAlign.center,
          style: ZFont.semibold.copyWith(
            fontSize: 15,
            height: 20 / 15,
            color: ZColors.ink2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      const SizedBox(height: ZSpace.xs),
      ProgressSteps(total: total, current: step),
    ],
  );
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

  /// Show Back. On the first question it returns to whatever opened the page, or else to Wren's hello.
  final bool back;

  /// Back goes somewhere other than the previous screen (a question asked in two parts).
  final VoidCallback? onBack;
  final List<Widget> children;

  /// The pinned bottom bar: the main button LAST (Back is put beside it), with any error before it.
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
    final showBack = w.back;
    return FlowScreen(
      // The first question can't be swiped away (there is no page behind it; its Back button shows the hello).
      canPop: showBack && !first,
      // Top: where she is ("2 of 5") over the progress bar, and nothing else.
      top: QuestionProgress(step: step, total: total),
      // Bottom: Back (round) beside the main button, in the same place on every question. Anything before the
      // last footer item (an error) sits above that row.
      footer: [
        ...w.footer.take(w.footer.length - 1),
        Row(
          children: [
            if (showBack) ...[
              FlowBackCircle(
                onPressed: !first
                    ? w.onBack
                    : () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          setState(() => _greeted = false);
                        }
                      },
              ),
              const SizedBox(width: ZSpace.sm),
            ],
            Expanded(child: w.footer.last),
          ],
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The question in plain words at the left, a line under it, and Wren small at the side.
          Rise(
            child: Padding(
              padding: const EdgeInsets.only(top: ZSpace.sm, bottom: ZSpace.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Txt(w.ask, variant: TxtVariant.hero),
                        ),
                        if (w.hint != null) ...[
                          const SizedBox(height: ZSpace.xs),
                          Semantics(
                            liveRegion: true,
                            child: Txt(w.hint!, variant: TxtVariant.secondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: ZSpace.sm),
                  Wren(
                    mood: w.mood,
                    pointAt: w.pointAt,
                    size: short ? 52 : 64,
                    decorative: true,
                  ),
                ],
              ),
            ),
          ),
          ...w.children,
        ],
      ),
    );
  }
}
