// The short encouragement page after the goals question ("Now for your goals").
// It says back what she chose in one line, then goes on to the next question (the "First on Today" list of
// topics was taken off at the owner's request, 14 Dec 2026). It asks nothing and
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
    // The line follows the first goal she chose; with none chosen ("I'm not sure yet") it is the kind word.
    final known = areas.where((a) => focusAreas.any((f) => f.value == a));
    final line = 'onboarding.encourage_${known.isEmpty ? 'none' : known.first}'
        .tr();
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
          ],
        ),
      ),
    );
  }
}
