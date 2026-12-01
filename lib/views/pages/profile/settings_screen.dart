// Port of rn_legacy/app/(tabs)/profile/settings.tsx (state in blocs/settings_bloc.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/settings_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/kit/kit.dart';
import '../../components/onboarding/choice_card.dart';
import '../../components/onboarding/notification_preview.dart';
import '../../components/onboarding/time_art.dart';
import '../../components/records/grouped_rows.dart';

// The same three pictures and words as the reminder question in onboarding, so she recognises them here.

/// "Morning · 9:00 AM" → ("Morning", "9:00 am").
(String, String) _split(String label) {
  final parts = label.split(' · ');
  return (parts[0], parts.length > 1 ? parts[1].toLowerCase() : '');
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<SettingsBloc>(),
    child: const _SettingsView(),
  );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SettingsBloc>();
    final notificationsOn = context.select(
      (SettingsBloc b) => b.notificationsOn,
    );
    final reminderOn = context.select((SettingsBloc b) => b.reminderOn);
    final reminderTime = context.select((SettingsBloc b) => b.reminderTime);
    final chosen = reminderTimes
        .where((t) => t.value == reminderTime)
        .firstOrNull;
    return ScreenLarge(
      grouped: true,
      title: 'profile.reminders_title'.tr(),
      back: ScreenBack('profile.title'.tr()),
      children: [
        Group(
          children: [
            GroupSwitchRow(
              icon: 'bell',
              label: 'profile.notifications'.tr(),
              detail: 'profile.notifications_detail'.tr(),
              value: notificationsOn,
              onChanged: bloc.setNotifications,
            ),
            GroupSwitchRow(
              icon: 'clock',
              label: 'profile.daily'.tr(),
              detail: 'profile.daily_detail'.tr(),
              value: reminderOn,
              onChanged: bloc.setReminder,
            ),
          ],
        ),
        if (reminderOn) ...[
          GroupHeading(title: 'profile.when_arrive'.tr(), top: ZSpace.xxl),
          Semantics(
            container: true,
            label: 'profile.reminder_time'.tr(),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < reminderTimes.length; i++) ...[
                    if (i > 0) const SizedBox(width: ZSpace.xs + 2),
                    Expanded(
                      child: ChoiceTile(
                        center: true,
                        role: ChoiceRole.radio,
                        label: _split(reminderTimes[i].label).$1,
                        detail: _split(reminderTimes[i].label).$2,
                        art: TimeArt(
                          time: partOfDay(reminderTimes[i].value),
                          size: 46,
                        ),
                        selected: reminderTime == reminderTimes[i].value,
                        onPressed: () =>
                            bloc.setReminderTime(reminderTimes[i].value),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          GroupHeading(title: 'profile.what_see'.tr(), top: ZSpace.xl),
          NotificationPreview(
            when: chosen != null ? _split(chosen.label).$2 : null,
          ),
          GroupFooter('profile.turn_off_any'.tr(), top: ZSpace.sm),
        ],
      ],
    );
  }
}
