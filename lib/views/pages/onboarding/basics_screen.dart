// Port of rn_legacy/app/(auth)/onboarding/basics.tsx.
// Question: "What would you like to keep a record of?" — the areas she wants on her record.
// Replaces the old cycle/period-length questions (Zeeba Health is not a cycle predictor). Her answer
// visibly changes the app: these topics come first on Today. The server's required profile fields
// still get their usual defaults in the same PATCH, so nothing downstream changes.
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

final _rows = [
  for (var i = 0; i < focusAreas.length; i += 2)
    focusAreas.sublist(
      i,
      i + 2 > focusAreas.length ? focusAreas.length : i + 2,
    ),
];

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
      context.pushNamed(RouteNames.onboardingLastPeriod);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBasicsBloc>();
    final areas = context.select((OnboardingBasicsBloc b) => b.areas);
    final loading = context.select((OnboardingBasicsBloc b) => b.loading);
    final error = context.select((OnboardingBasicsBloc b) => b.error);
    final answered = areas.isNotEmpty;
    // Eight tiles and both buttons fit on one screen of a standard iPhone only with the tighter tile.
    final compact = usableHeight(context) < 800;
    final gap = compact ? ZSpace.xs : ZSpace.xs + 2;
    return OnboardingScreen(
      question: QuestionKey.focus,
      ask: 'onboarding.focus_ask'.tr(),
      hint:
          (answered ? 'onboarding.focus_hint_chosen' : 'onboarding.focus_hint')
              .tr(),
      mood: answered ? WrenMood.happy : WrenMood.thinking,
      footer: [
        if (error.isNotEmpty) InlineError(message: error.tr()),
        FlowButton(
          label: (loading ? 'onboarding.saving' : 'onboarding.continue').tr(),
          loading: loading,
          disabled: !answered || loading,
          onPressed: () => _next(context, skip: false),
        ),
        // "I'm not sure yet" is an answer too, and always in view: it saves no areas and moves on.
        FlowButton(
          label: 'onboarding.not_sure_yet'.tr(),
          variant: ButtonVariant.text,
          disabled: loading,
          onPressed: () => _next(context, skip: true),
        ),
      ],
      children: [
        Semantics(
          label: 'onboarding.focus_group'.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var r = 0; r < _rows.length; r++) ...[
                if (r > 0) SizedBox(height: gap),
                Rise(
                  index: r + 1,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < _rows[r].length; i++) ...[
                          if (i > 0) const SizedBox(width: ZSpace.xs + 2),
                          Expanded(
                            child: ChoiceTile(
                              label: _rows[r][i].label,
                              icon: _rows[r][i].icon,
                              selected: areas.contains(_rows[r][i].value),
                              onPressed: () => bloc.toggle(_rows[r][i].value),
                              compact: compact,
                            ),
                          ),
                        ],
                      ],
                    ),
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
