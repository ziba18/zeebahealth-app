// Port of rn_legacy/app/(auth)/onboarding/last-period.tsx.
// Question: "Do you have periods?" Many women don't (menopause, a hysterectomy, never had them, other
// reasons), so it is asked first and never assumed; the app does not ask why. Her answer switches the
// period tracker tool on or off (kept on this phone, see PeriodToolBloc) and can be changed later in
// Profile. Only after "Yes" or "Sometimes" does it ask when the last one started, and that stays optional.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/onboarding_last_period_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/choice_card.dart';
import '../../components/onboarding/scaffold.dart';

const _answers = [
  (value: PeriodAnswer.yes, label: 'onboarding.period_yes', detail: null),
  (
    value: PeriodAnswer.sometimes,
    label: 'onboarding.period_sometimes',
    detail: 'onboarding.period_sometimes_detail',
  ),
  (
    value: PeriodAnswer.no,
    label: 'onboarding.period_no',
    detail: 'onboarding.period_no_detail',
  ),
];

class OnboardingLastPeriodScreen extends StatelessWidget {
  const OnboardingLastPeriodScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<OnboardingLastPeriodBloc>(),
    child: const _LastPeriodView(),
  );
}

class _LastPeriodView extends StatelessWidget {
  const _LastPeriodView();

  @override
  Widget build(BuildContext context) =>
      context.select((OnboardingLastPeriodBloc b) => b.askDate)
      ? const _AskDate()
      : const _AskPeriods();
}

void _goOn(BuildContext context) =>
    context.pushNamed(RouteNames.onboardingReminders);

class _AskPeriods extends StatelessWidget {
  const _AskPeriods();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingLastPeriodBloc>();
    final answer = context.select((OnboardingLastPeriodBloc b) => b.answer);
    return OnboardingScreen(
      question: QuestionKey.period,
      ask: 'onboarding.period_ask'.tr(),
      hint:
          (answer == PeriodAnswer.no
                  ? 'onboarding.period_hint_no'
                  : 'onboarding.period_hint')
              .tr(),
      mood: answer != null ? WrenMood.happy : WrenMood.thinking,
      footer: [
        FlowButton(
          label: 'onboarding.continue'.tr(),
          disabled: answer == null,
          onPressed: () {
            if (bloc.answered()) _goOn(context);
          },
        ),
      ],
      children: [
        Semantics(
          label: 'onboarding.period_ask'.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _answers.length; i++) ...[
                if (i > 0) const SizedBox(height: ZSpace.xs + 2),
                Rise(
                  index: i + 1,
                  child: ChoiceCard(
                    label: _answers[i].label.tr(),
                    detail: _answers[i].detail?.tr(),
                    selected: answer == _answers[i].value,
                    onPressed: () => bloc.setAnswer(_answers[i].value),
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

class _AskDate extends StatelessWidget {
  const _AskDate();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingLastPeriodBloc>();
    final selected = context.select((OnboardingLastPeriodBloc b) => b.selected);
    final loading = context.select((OnboardingLastPeriodBloc b) => b.loading);
    final error = context.select((OnboardingLastPeriodBloc b) => b.error);
    return OnboardingScreen(
      question: QuestionKey.period,
      ask: 'onboarding.last_ask'.tr(),
      hint: selected != null
          ? 'onboarding.last_hint_chosen'.tr(
              namedArgs: {'day': formatDay(selected, YearMode.always)},
            )
          : 'onboarding.last_hint'.tr(),
      mood: selected != null ? WrenMood.happy : WrenMood.thinking,
      onBack: bloc.backToQuestion,
      footer: [
        if (error.isNotEmpty) InlineError(message: error.tr()),
        // One main button. With no day chosen it reads "I'm not sure" (nothing is saved, the step is simply
        // left); with a day chosen it reads "Continue". Tapping the chosen day again clears it.
        FlowButton(
          label:
              (loading
                      ? 'onboarding.saving'
                      : selected != null
                      ? 'onboarding.continue'
                      : 'onboarding.not_sure')
                  .tr(),
          loading: loading,
          disabled: loading,
          onPressed: () async {
            if (selected == null) {
              bloc.skipDate();
              _goOn(context);
            } else if (await bloc.saveDate() && context.mounted) {
              _goOn(context);
            }
          },
        ),
      ],
      children: [
        Rise(
          index: 1,
          child: Container(
            padding: const EdgeInsets.only(
              left: ZSpace.sm,
              right: ZSpace.sm,
              top: ZSpace.xs,
              bottom: ZSpace.sm,
            ),
            decoration: BoxDecoration(
              color: ZColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected != null ? ZColors.accent : ZColors.cardBorder,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  offset: Offset(0, 1),
                  blurRadius: 2,
                  color: Color(0x0A000000),
                ),
                BoxShadow(
                  offset: Offset(0, 6),
                  blurRadius: 18,
                  color: Color(0x0D000000),
                ),
              ],
            ),
            child: DayChooser(value: selected ?? '', onChanged: bloc.choose),
          ),
        ),
      ],
    );
  }
}
