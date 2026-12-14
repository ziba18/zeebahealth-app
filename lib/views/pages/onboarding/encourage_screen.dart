// The short encouragement page after the first question ("What would you like to keep a record of?").
// It says back what she chose and what that changes, then goes on to the next question. It asks nothing and
// saves nothing. The pattern is MyFitnessPal's page after its goals question ("Great! You've just taken a big
// step on your journey", one line about the goal she picked, "We're here to help", Next): owner's recording,
// 13 Dec 2026. The words are ours: no numbers and no claims, only what her record does.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/focus_bloc.dart';
import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/scaffold.dart';

class OnboardingEncourageScreen extends StatelessWidget {
  const OnboardingEncourageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final areas = context.select((FocusBloc b) => b.areas);
    final raw = context.select((UserBloc b) => b.profile?.displayName);
    final first = isHumanName(raw)
        ? raw!.trim().split(RegExp(r'\s+')).first
        : '';
    // The line follows the first area she chose; with none chosen ("I'm not sure yet") it is the kind word.
    final known = areas.where((a) => focusAreas.any((f) => f.value == a));
    final line = 'onboarding.encourage_${known.isEmpty ? 'none' : known.first}'
        .tr();
    final topics = topicsFor(areas, const []);
    final (:step, :total, first: _) = questionStep(QuestionKey.focus);
    final short = usableHeight(context) < 700;
    final title = first.isNotEmpty
        ? 'onboarding.encourage_title_name'.tr(namedArgs: {'name': first})
        : 'onboarding.encourage_title'.tr();
    return WebPageTitle(
      title: title,
      child: FlowScreen(
        top: QuestionProgress(step: step, total: total),
        footer: [
          Row(
            children: [
              const FlowBackCircle(),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: FlowButton(
                  label: 'onboarding.continue'.tr(),
                  onPressed: () =>
                      context.pushNamed(RouteNames.onboardingAbout),
                ),
              ),
            ],
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: short ? ZSpace.md : ZSpace.xl),
            Pop(
              child: Wren(
                mood: WrenMood.proud,
                size: short ? 96 : 128,
                decorative: true,
              ),
            ),
            const SizedBox(height: ZSpace.lg),
            Rise(
              index: 1,
              child: Semantics(
                header: true,
                child: Txt(title, variant: TxtVariant.hero),
              ),
            ),
            const SizedBox(height: ZSpace.sm),
            Rise(
              index: 2,
              child: Txt(
                line,
                style: ZFont.regular.copyWith(
                  fontSize: 19,
                  height: 26 / 19,
                  letterSpacing: -0.3,
                  color: ZColors.ink2,
                ),
              ),
            ),
            if (topics.isNotEmpty) ...[
              const SizedBox(height: ZSpace.xl),
              Rise(
                index: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Txt(
                      'onboarding.encourage_first'.tr(),
                      variant: TxtVariant.secondary,
                    ),
                    const SizedBox(height: ZSpace.xs),
                    Wrap(
                      spacing: ZSpace.xs,
                      runSpacing: ZSpace.xs,
                      children: [for (final t in topics) _Pill(t)],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One of her topics, as it is named on Today.
class _Pill extends StatelessWidget {
  const _Pill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: ZSpace.md,
      vertical: ZSpace.xs,
    ),
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: ZColors.hairline, width: 0.5),
    ),
    child: Txt(
      label,
      style: ZFont.semibold.copyWith(
        fontSize: 16,
        height: 21 / 16,
        color: ZColors.ink,
      ),
    ),
  );
}
