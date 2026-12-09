// Today's appointment card + the small "Add appointment" sheet. Port of
// rn_legacy/components/zeeba/capture/AppointmentCard.tsx. With an appointment today or later: "Specialist clinic ·
// Thu 24 Sep · 9 notes ready" + "Open my report". Without: an invitation to add one, which opens a small sheet over
// Today (who/where + a date that may be in the future). Nothing pre-selected.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/add_appointment_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';

export '../../../blocs/add_appointment_bloc.dart' show nextAppointment;

/// Far-future limit for appointment dates (DayChooser blocks the future by default).
const _farFuture = '2099-12-31';

/// `inviteOnly`: Today's hero card already shows a booked appointment, so only the "add one" invitation is drawn.
class AppointmentCard extends StatefulWidget {
  const AppointmentCard({super.key, this.inviteOnly = false});
  final bool inviteOnly;

  @override
  State<AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<AppointmentCard> {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final next = context.select(
      (RecordsBloc b) => nextAppointment(b.records.appointment),
    );
    final count = context.select(
      (RecordsBloc b) => noteCount(b.records.symptom),
    );
    final today = todayKey();
    Widget card;
    if (next != null && widget.inviteOnly) {
      card = const SizedBox.shrink();
    } else if (next != null) {
      final who = next.data.who.trim().isNotEmpty
          ? next.data.who.trim()
          : 'capture.appt_fallback'.tr();
      final isToday = next.data.date == today;
      final isTomorrow = next.data.date == addDays(today, 1);
      // Title = who; meta = date + count on its own line, so long names don't bury the count.
      card = ZCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ZSpace.md,
          children: [
            // Same calendar badge as For my doctor's appointment card.
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZColors.accentTint,
                  shape: BoxShape.circle,
                ),
                child: ZIcon('calendar', size: 22, color: ZColors.ink),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ZSpace.xxs,
                children: [
                  // On the day it reads "Appointment today", as For my doctor's header does (N22).
                  Txt(
                    (isToday
                            ? 'capture.appt_today'
                            : isTomorrow
                            ? 'capture.appt_tomorrow'
                            : 'capture.appt_next')
                        .tr(),
                    variant: TxtVariant.caption,
                  ),
                  Txt(who, variant: TxtVariant.headline),
                  Txt(
                    '${isToday
                        ? 'capture.when_today'.tr()
                        : isTomorrow
                        ? 'capture.when_tomorrow'.tr()
                        : formatDay(next.data.date)} · ${count > 0 ? 'capture.notes_ready'.tr(namedArgs: {'notes': notesLabel(count)}) : 'capture.no_notes'.tr()}',
                    variant: TxtVariant.secondary,
                  ),
                  Button(
                    label: 'capture.open_report'.tr(),
                    variant: ButtonVariant.text,
                    alignStart: true,
                    onPressed: () => context.pushNamed(RouteNames.doctor),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      card = ZCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ZSpace.xxs,
          children: [
            Txt('capture.appt_invite'.tr(), variant: TxtVariant.body),
            Wrap(
              spacing: ZSpace.lg,
              children: [
                Button(
                  label: 'capture.add_appt'.tr(),
                  variant: ButtonVariant.text,
                  alignStart: true,
                  onPressed: () => setState(() => _adding = true),
                ),
                if (count > 0)
                  Button(
                    label: 'capture.open_report'.tr(),
                    variant: ButtonVariant.text,
                    alignStart: true,
                    onPressed: () => context.pushNamed(RouteNames.doctor),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        card,
        // Outside the branches so the sheet can animate closed after the card switches state.
        AddAppointmentSheet(
          visible: _adding,
          onClose: () => setState(() => _adding = false),
        ),
      ],
    );
  }
}

/// The small sheet: who or where + a date (may be in the future). Place it anywhere in the page tree.
class AddAppointmentSheet extends StatelessWidget {
  const AddAppointmentSheet({
    super.key,
    required this.visible,
    required this.onClose,
  });
  final bool visible;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<AddAppointmentBloc>(),
    child: _AddAppointment(visible: visible, onClose: onClose),
  );
}

class _AddAppointment extends StatefulWidget {
  const _AddAppointment({required this.visible, required this.onClose});
  final bool visible;
  final VoidCallback onClose;

  @override
  State<_AddAppointment> createState() => _AddAppointmentState();
}

class _AddAppointmentState extends State<_AddAppointment> {
  @override
  void didUpdateWidget(_AddAppointment old) {
    super.didUpdateWidget(old);
    // Fresh fields each time it opens. After the frame: resetting notifies the bloc's listeners.
    if (widget.visible && !old.visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<AddAppointmentBloc>().reset();
      });
    }
  }

  Future<void> _save() async {
    final ok = await context.read<AddAppointmentBloc>().save(
      failedMessage: 'capture.appt_failed'.tr(),
    );
    if (!ok || !mounted) return;
    Haptics.success();
    widget.onClose();
    showToast('capture.appt_saved'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AddAppointmentBloc>();
    final who = context.select((AddAppointmentBloc b) => b.who);
    final date = context.select((AddAppointmentBloc b) => b.date);
    final canSave = context.select((AddAppointmentBloc b) => b.canSave);
    final saving = context.select((AddAppointmentBloc b) => b.saving);
    final error = context.select((AddAppointmentBloc b) => b.error);
    return ZSheet(
      visible: widget.visible,
      onClose: widget.onClose,
      title: 'capture.appt_title'.tr(),
      footer: Button(
        label: 'capture.appt_save'.tr(),
        onPressed: _save,
        disabled: !canSave,
        loading: saving,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ZSpace.xl,
        children: [
          ZTextField(
            label: 'capture.appt_who'.tr(),
            value: who,
            onChanged: bloc.setWho,
            placeholder: 'capture.appt_who_placeholder'.tr(),
            textInputAction: TextInputAction.done,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldLabel(
                label: 'capture.appt_date'.tr(),
                hint: date.isNotEmpty
                    ? formatDay(date)
                    : 'capture.appt_choose_day'.tr(),
              ),
              DayChooser(
                value: date,
                onChanged: bloc.setDate,
                min: todayKey(),
                max: _farFuture,
                month: todayKey(),
              ),
            ],
          ),
          InlineError(message: error),
        ],
      ),
    );
  }
}
