// "A little about you" (11 Dec 2026, owner): which life stage she is in, her gender and her age group, on one
// screen so onboarding grows by one step, not three. Every answer is optional and "Skip" is always in view.
// The answers stay on this phone (blocs/about_bloc.dart): nothing here goes to the server or into the report.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/about_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/analytics.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/scaffold.dart';

/// The three questions as chip rows. Used here and in Profile → Settings → About you.
class AboutFields extends StatelessWidget {
  const AboutFields({
    super.key,
    required this.lifeStage,
    required this.gender,
    required this.ageGroup,
    required this.onLifeStage,
    required this.onGender,
    required this.onAgeGroup,
  });
  final String? lifeStage, gender, ageGroup;
  final ValueChanged<String?> onLifeStage, onGender, onAgeGroup;

  Widget _group(
    String label,
    List<String> values,
    String? value,
    ValueChanged<String?> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FieldLabel(label: label, optional: true),
      ChipGroup.single(
        semanticsLabel: label,
        options: [
          for (final v in values)
            ChipOption(v, label: 'about.${aboutKey(v)}'.tr()),
        ],
        ghosts: const [],
        value: value,
        allowDeselect: true,
        onChanged: onChanged,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ZSpace.lg,
    children: [
      _group('about.life_stage'.tr(), lifeStages, lifeStage, onLifeStage),
      _group('about.gender'.tr(), genders, gender, onGender),
      _group('about.age_group'.tr(), ageGroups, ageGroup, onAgeGroup),
    ],
  );
}

class OnboardingAboutScreen extends StatefulWidget {
  const OnboardingAboutScreen({super.key});

  @override
  State<OnboardingAboutScreen> createState() => _OnboardingAboutScreenState();
}

class _OnboardingAboutScreenState extends State<OnboardingAboutScreen> {
  late final AboutBloc _about = context.read<AboutBloc>();
  late String? _lifeStage = _about.lifeStage;
  late String? _gender = _about.gender;
  late String? _ageGroup = _about.ageGroup;

  bool get _answered =>
      _lifeStage != null || _gender != null || _ageGroup != null;

  void _next({required bool skip}) {
    if (skip) {
      _about.set();
    } else {
      _about.set(lifeStage: _lifeStage, gender: _gender, ageGroup: _ageGroup);
    }
    // How many she answered, never what she answered.
    track(AnalyticsEvent.onboardingStepCompleted, {
      'step': 'about',
      'count': skip
          ? 0
          : [_lifeStage, _gender, _ageGroup].where((v) => v != null).length,
    });
    context.pushNamed(RouteNames.onboardingLastPeriod);
  }

  @override
  Widget build(BuildContext context) => OnboardingScreen(
    question: QuestionKey.about,
    ask: 'about.ask'.tr(),
    hint: 'about.hint'.tr(),
    mood: _answered ? WrenMood.happy : WrenMood.thinking,
    footer: [
      FlowButton(
        label: 'onboarding.continue'.tr(),
        onPressed: () => _next(skip: false),
      ),
      FlowButton(
        label: 'about.skip'.tr(),
        variant: ButtonVariant.text,
        onPressed: () => _next(skip: true),
      ),
    ],
    children: [
      AboutFields(
        lifeStage: _lifeStage,
        gender: _gender,
        ageGroup: _ageGroup,
        onLifeStage: (v) => setState(() => _lifeStage = v),
        onGender: (v) => setState(() => _gender = v),
        onAgeGroup: (v) => setState(() => _ageGroup = v),
      ),
    ],
  );
}
