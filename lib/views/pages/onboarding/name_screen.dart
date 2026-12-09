// Port of rn_legacy/app/(auth)/onboarding/name.tsx.
// Question: her name. Asked only when we do not already have a real one (Apple can hide it, and the
// email form no longer asks). Wren waves as soon as she starts typing.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/onboarding_name_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/field.dart';
import '../../components/onboarding/scaffold.dart';

class OnboardingNameScreen extends StatelessWidget {
  const OnboardingNameScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<OnboardingNameBloc>(),
    child: const _NameView(),
  );
}

class _NameView extends StatelessWidget {
  const _NameView();

  Future<void> _save(BuildContext context) async {
    if (await context.read<OnboardingNameBloc>().save() && context.mounted) {
      // push, not replace: Back on the next question returns here.
      context.pushNamed(RouteNames.onboardingBasics);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingNameBloc>();
    final name = context.select((OnboardingNameBloc b) => b.name);
    final typed = context.select((OnboardingNameBloc b) => b.typed);
    final loading = context.select((OnboardingNameBloc b) => b.loading);
    final error = context.select((OnboardingNameBloc b) => b.error);
    return OnboardingScreen(
      question: QuestionKey.name,
      ask: 'onboarding.name_ask'.tr(),
      hint: 'onboarding.name_hint'.tr(),
      mood: typed ? WrenMood.wave : WrenMood.idle,
      footer: [
        if (error.isNotEmpty) InlineError(message: error.tr()),
        FlowButton(
          label: (loading ? 'onboarding.saving' : 'onboarding.continue').tr(),
          loading: loading,
          disabled: !typed,
          onPressed: () => _save(context),
        ),
      ],
      children: [
        Rise(
          index: 1,
          child: Field(
            label: 'onboarding.name_label'.tr(),
            hideLabel: true,
            value: name,
            onChanged: bloc.setName,
            placeholder: 'onboarding.name_label'.tr(),
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            autofillHints: const [AutofillHints.givenName],
            autofocus: true,
            maxLength: 40,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(context),
            inputStyle: ZFont.semibold.copyWith(fontSize: 22),
            minHeight: 60,
          ),
        ),
      ],
    );
  }
}
