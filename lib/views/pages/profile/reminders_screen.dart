// Profile → Tools → Medicine & appointments. Her own reminders: a medicine time (every day) or an appointment
// (once, with a nudge beforehand). Kept on this phone only; never sent, never in her report. The app does not
// suggest a medicine, a dose or a time, and never says a dose was missed: it is an alarm with her label on it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/reminders_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/home_widget.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';
import '../../components/reminders/reminder_sheet.dart';
import '../../components/reminders/reminder_words.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<RemindersBloc>();
    final now = bloc.now;
    final all = bloc.sorted;
    final medicines = [
      for (final r in all)
        if (r.kind == ReminderKind.medicine) r,
    ];
    final appointments = [
      for (final r in all)
        if (r.kind == ReminderKind.appointment) r,
    ];
    final next = bloc.next;
    return ScreenLarge(
      grouped: true,
      title: 'reminders.title'.tr(),
      back: ScreenBack('profile.title'.tr()),
      children: [
        _NextCard(next: next, now: now),
        const SizedBox(height: ZSpace.md),
        Row(
          children: [
            Expanded(
              child: Button(
                label: 'reminders.medicine'.tr(),
                icon: 'plus',
                variant: ButtonVariant.secondary,
                disabled: bloc.isFull,
                semanticsLabel: 'reminders.add_medicine'.tr(),
                onPressed: () => showReminderSheet(context),
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Button(
                label: 'reminders.appointment'.tr(),
                icon: 'plus',
                variant: ButtonVariant.secondary,
                disabled: bloc.isFull,
                semanticsLabel: 'reminders.add_appointment'.tr(),
                onPressed: () =>
                    showReminderSheet(context, kind: ReminderKind.appointment),
              ),
            ),
          ],
        ),
        if (!bloc.notificationsAllowed)
          GroupFooter('reminders.notifications_off'.tr(), top: ZSpace.sm),
        if (medicines.isNotEmpty) ...[
          GroupHeading(title: 'reminders.medicines'.tr(), top: ZSpace.xl),
          Group(
            children: [
              for (final r in medicines) _ReminderRow(r, now: now, bloc: bloc),
            ],
          ),
        ],
        if (appointments.isNotEmpty) ...[
          GroupHeading(title: 'reminders.appointments'.tr(), top: ZSpace.xl),
          Group(
            children: [
              for (final r in appointments)
                _ReminderRow(r, now: now, bloc: bloc),
            ],
          ),
        ],
        GroupHeading(title: 'reminders.privacy'.tr(), top: ZSpace.xl),
        Group(
          children: [
            GroupSwitchRow(
              icon: 'eye',
              label: 'reminders.show_names'.tr(),
              detail: 'reminders.show_names_detail'.tr(),
              value: bloc.state.showNames,
              onChanged: bloc.setShowNames,
            ),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
              GroupRow(
                icon: 'house',
                label: 'reminders.widget_add'.tr(),
                detail: 'reminders.widget_add_detail'.tr(),
                onPressed: HomeWidget.requestPin,
              ),
          ],
        ),
        GroupFooter('reminders.footer'.tr(), top: ZSpace.sm),
      ],
    );
  }
}

/// What is coming up next, or a calm empty state with Wren.
class _NextCard extends StatelessWidget {
  const _NextCard({required this.next, required this.now});
  final Reminder? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = next;
    return ZCard(
      child: Row(
        children: [
          if (r == null)
            const Wren(size: 56, decorative: true, animated: false)
          else
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: ZGradients.accent,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: ZIcon(
                r.kind == ReminderKind.medicine ? 'pill' : 'stethoscope',
                size: 26,
                color: ZColors.onAccent,
              ),
            ),
          const SizedBox(width: ZSpace.md),
          Expanded(
            child: r == null
                ? Txt('reminders.empty'.tr(), color: ZColors.ink2)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt('reminders.next'.tr(), variant: TxtVariant.eyebrow),
                      const SizedBox(height: 2),
                      Txt(reminderNextLabel(r, now), variant: TxtVariant.title),
                      Txt(reminderTitle(r), color: ZColors.ink2),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// One reminder: tap the words to change it, the switch to pause it. An appointment that is over has no switch.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow(this.r, {required this.now, required this.bloc});
  final Reminder r;
  final DateTime now;
  final RemindersBloc bloc;

  @override
  Widget build(BuildContext context) {
    final over = nextEvent(r, now) == null;
    final title = reminderTitle(r);
    var detail = reminderDetail(r, now);
    if (r.kind == ReminderKind.appointment && !over) {
      detail = '$detail · ${reminderLeadLabel(r.lead)}';
    }
    return Row(
      children: [
        Expanded(
          child: Opacity(
            opacity: over || !r.on ? 0.55 : 1,
            child: GroupRow(
              icon: r.kind == ReminderKind.medicine ? 'pill' : 'stethoscope',
              label: title,
              detail: detail,
              chevron: over,
              semanticsLabel: 'reminders.row_a11y'.tr(
                namedArgs: {'title': title, 'detail': detail},
              ),
              onPressed: () => showReminderSheet(context, existing: r),
            ),
          ),
        ),
        if (!over)
          Padding(
            padding: const EdgeInsets.only(right: ZSpace.sm),
            child: Semantics(
              label: 'reminders.switch_a11y'.tr(namedArgs: {'title': title}),
              child: Switch.adaptive(
                value: r.on,
                onChanged: (v) => bloc.toggle(r.id, v),
                activeTrackColor: ZColors.accent,
                inactiveTrackColor: ZColors.borderStrong,
                thumbColor: WidgetStatePropertyAll(ZColors.white),
                trackOutlineColor: const WidgetStatePropertyAll(
                  Color(0x00000000),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
