// Port of rn_legacy/app/(auth)/onboarding/reminders.tsx.
// Last question: a daily reminder. She picks a time, sees what the reminder will look like, then chooses
// "Turn on reminder" (the phone asks its own permission question next) or "Not now".
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/onboarding_reminders_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/onboarding_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/choice_card.dart';
import '../../components/onboarding/notification_preview.dart';
import '../../components/onboarding/scaffold.dart';
import '../../components/onboarding/time_art.dart';

/// "Morning · 9:00 AM" → ("Morning", "9:00 am").
(String, String) _split(String label) {
  final parts = label.split(' · ');
  return (parts.first, parts.length > 1 ? parts[1].toLowerCase() : '');
}

class OnboardingRemindersScreen extends StatelessWidget {
  const OnboardingRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<OnboardingRemindersBloc>(),
    child: const _RemindersView(),
  );
}

class _RemindersView extends StatelessWidget {
  const _RemindersView();

  Future<void> _finish(BuildContext context, bool enabled) async {
    if (await context.read<OnboardingRemindersBloc>().finish(enabled) &&
        context.mounted) {
      context.pushNamed(RouteNames.onboardingReady);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingRemindersBloc>();
    final time = context.select((OnboardingRemindersBloc b) => b.time);
    final finishing = context.select(
      (OnboardingRemindersBloc b) => b.finishing,
    );
    final error = context.select((OnboardingRemindersBloc b) => b.error);
    final first = context.select((OnboardingRemindersBloc b) => b.firstName);
    final chosen = reminderTimes.where((t) => t.value == time).firstOrNull;
    return OnboardingScreen(
      question: QuestionKey.reminder,
      ask: first.isNotEmpty
          ? 'onboarding.remind_ask_name'.tr(namedArgs: {'name': first})
          : 'onboarding.remind_ask'.tr(),
      hint:
          (chosen != null
                  ? 'onboarding.remind_hint_chosen'
                  : 'onboarding.remind_hint')
              .tr(),
      mood: chosen != null ? WrenMood.happy : WrenMood.thinking,
      footer: [
        if (error.isNotEmpty) InlineError(message: error.tr()),
        // One main button: "Not now" until she picks a time, then "Turn on reminder". Tapping the chosen time
        // again clears it.
        if (time == null)
          FlowButton(
            label:
                (finishing == 'off'
                        ? 'onboarding.finishing'
                        : 'onboarding.not_now')
                    .tr(),
            loading: finishing == 'off',
            disabled: finishing != null,
            onPressed: () => _finish(context, false),
          )
        else
          FlowButton(
            label:
                (finishing == 'on'
                        ? 'onboarding.finishing'
                        : 'onboarding.turn_on')
                    .tr(),
            icon: 'bell',
            loading: finishing == 'on',
            disabled: finishing != null,
            semanticsHint: 'onboarding.turn_on_hint'.tr(),
            onPressed: () => _finish(context, true),
          ),
      ],
      children: [
        Rise(
          index: 1,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.xxs),
            child: Semantics(
              label: 'onboarding.reminder_time'.tr(),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < reminderTimes.length; i++) ...[
                      if (i > 0) const SizedBox(width: ZSpace.xs + 2),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final t = reminderTimes[i];
                            final (name, clock) = _split(t.label);
                            return ChoiceTile(
                              center: true,
                              role: ChoiceRole.radio,
                              label: name,
                              detail: clock,
                              art: TimeArt(time: partOfDay(t.value), size: 46),
                              selected: time == t.value,
                              onPressed: () => bloc.toggleTime(t.value),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Rise(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NotificationPreview(
                  when: chosen != null ? _split(chosen.label).$2 : null,
                ),
                const SizedBox(height: ZSpace.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
                  child: Txt(
                    'onboarding.remind_note'.tr(),
                    variant: TxtVariant.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
