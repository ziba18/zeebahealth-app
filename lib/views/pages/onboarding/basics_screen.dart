// Port of rn_legacy/app/(auth)/onboarding/basics.tsx.
// Question: "Now for your goals." — what she wants to achieve with the app, up to three.
// The page is MyFitnessPal's Goals page (owner, 14 Dec 2026): plain rows with a tick, no pictures, "Select up
// to 3 that are important to you". With three chosen the other rows are dimmed until she takes one off.
// The goals are in shared domain/focus.dart. The server's required profile fields still get their usual
// defaults in the same PATCH, so nothing downstream changes.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/onboarding_basics_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/choice_card.dart';
import '../../components/onboarding/scaffold.dart';

class OnboardingBasicsScreen extends StatelessWidget {
  const OnboardingBasicsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<OnboardingBasicsBloc>(),
    child: const _BasicsView(),
  );
}

class _BasicsView extends StatelessWidget {
  const _BasicsView();

  Future<void> _next(BuildContext context, {required bool skip}) async {
    if (await context.read<OnboardingBasicsBloc>().next(skip: skip) &&
        context.mounted) {
      context.pushNamed(RouteNames.onboardingEncourage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBasicsBloc>();
    final areas = context.select((OnboardingBasicsBloc b) => b.areas);
    final loading = context.select((OnboardingBasicsBloc b) => b.loading);
    final error = context.select((OnboardingBasicsBloc b) => b.error);
    final answered = areas.isNotEmpty;
    final full = areas.length >= maxGoals;
    return OnboardingScreen(
      question: QuestionKey.focus,
      ask: 'onboarding.focus_ask'.tr(),
      hint:
          (answered ? 'onboarding.focus_hint_chosen' : 'onboarding.focus_hint')
              .tr(),
      mood: answered ? WrenMood.happy : WrenMood.thinking,
      footer: [
        if (error.isNotEmpty) InlineError(message: error.tr()),
        // One main button. Until she picks something it reads "I'm not sure yet" (an answer too: it saves no
        // areas and moves on); once she has, it reads "Continue".
        FlowButton(
          label:
              (loading
                      ? 'onboarding.saving'
                      : answered
                      ? 'onboarding.continue'
                      : 'onboarding.not_sure_yet')
                  .tr(),
          loading: loading,
          disabled: loading,
          onPressed: () => _next(context, skip: !answered),
        ),
      ],
      children: [
        Semantics(
          label: 'onboarding.focus_group'.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < focusAreas.length; i++) ...[
                if (i > 0) const SizedBox(height: ZSpace.xs),
                Rise(
                  index: i + 1,
                  child: ChoiceCard(
                    dense: true,
                    role: ChoiceRole.checkbox,
                    label: focusAreas[i].label,
                    selected: areas.contains(focusAreas[i].value),
                    disabled: full && !areas.contains(focusAreas[i].value),
                    onPressed: () => bloc.toggle(focusAreas[i].value),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
