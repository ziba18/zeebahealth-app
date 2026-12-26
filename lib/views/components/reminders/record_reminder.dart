// A reminder for a medicine or an appointment she has already written down (26 Dec 2026). Until then a reminder lived
// on a page of its own and asked for the name, the place and the day a second time.
//
// Copied from: Medisafe and Juno, where the time to take a medicine belongs to the medicine. Not copied: neither
// fills in a time here from anything but her own tap, and nothing is ever called missed.
// The reminder stays what it was: on this phone only, never in her report (blocs/reminders_bloc.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/reminders_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../records/grouped_rows.dart';
import 'reminder_sheet.dart';
import 'reminder_words.dart';

/// Who or where an appointment is, as its reminder is called.
String visitName(AppointmentData a) =>
    a.who.trim().isNotEmpty ? a.who.trim() : (a.seenBy ?? '');

/// What the row says under "Remind me": the time that is set, or that nothing is.
String recordReminderLine(Reminder? r, DateTime now) => r == null
    ? 'reminders.for_none'.tr()
    : r.on
    ? reminderDetail(r, now)
    : 'reminders.for_off'.tr();

void openMedicineReminder(BuildContext context, String name) =>
    showReminderSheet(
      context,
      label: name.trim(),
      existing: medicineReminder(
        context.read<RemindersBloc>().state.items,
        name,
      ),
    );

void openVisitReminder(BuildContext context, AppointmentData a) =>
    showReminderSheet(
      context,
      kind: ReminderKind.appointment,
      label: visitName(a),
      date: a.date,
      existing: visitReminder(context.read<RemindersBloc>().state.items, a),
    );

/// The row on a saved medicine's or appointment's own page. Nothing when there is nothing to be reminded of.
class RecordReminder extends StatelessWidget {
  const RecordReminder({super.key, required this.data});
  final RecordData data;

  @override
  Widget build(BuildContext context) {
    final b = context.watch<RemindersBloc>();
    final d = data;
    final items = b.state.items;
    final Reminder? r;
    final VoidCallback open;
    switch (d) {
      case MedicineData():
        r = medicineReminder(items, d.name);
        // A medicine she has stopped is not offered one, but one still ringing has to be seen here.
        if (r == null && (d.stopped.isNotEmpty || !isTakenMedicine(d))) {
          return const SizedBox.shrink();
        }
        open = () => openMedicineReminder(context, d.name);
      case AppointmentData():
        r = visitReminder(items, d);
        if (d.datePrecision != 'exact' || d.date.compareTo(todayKey()) < 0) {
          return const SizedBox.shrink();
        }
        open = () => openVisitReminder(context, d);
      default:
        return const SizedBox.shrink();
    }
    if (r == null && b.isFull) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.sm),
      child: Group(
        children: [
          GroupRow(
            key: const ValueKey('record-reminder'),
            icon: 'bell',
            label: 'reminders.for_row'.tr(),
            detail: recordReminderLine(r, b.now),
            onPressed: open,
          ),
        ],
      ),
    );
  }
}
