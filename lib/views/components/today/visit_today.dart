// Before and after an appointment, on Today (26 Dec 2026).
//
// Copied from: Juno's "Come ready for your appointment" (what to bring, as a short list that opens each thing) and
// Guava's visit summary (the questions and the report in one place). Not copied: Juno's scripts of what to say, and
// anything written by an AI. The rows are the plain lined rows of this page (kit/marble.dart).
//   Within a week of it:  the visit, her questions, her report.
//   In the fortnight after, until something is written about it:  "How did it go?", which opens that appointment.
//     What a doctor said is easiest to write down the same day, and it is the part of the record she is asked for.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/doctor_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../kit/kit.dart';
import '../reminders/record_reminder.dart';
import '../timeline/timeline_nav.dart' show openRecord;

class VisitToday extends StatelessWidget {
  const VisitToday({super.key});

  static String _who(AppointmentData a) => a.who.trim().isNotEmpty
      ? a.who.trim()
      : (a.seenBy ?? 'today.appt_fallback'.tr());

  @override
  Widget build(BuildContext context) {
    final all = context.select((RecordsBloc b) => b.records.appointment);
    final today = todayKey();
    final next = visitToPrepare(all, today);
    final past = visitToWriteUp(all, today);
    if (next == null && past == null) return const SizedBox.shrink();
    void open(Rec<AppointmentData> r) =>
        openRecord(context, 'appointments', r.id, from: 'Today');
    return Padding(
      key: const ValueKey('visit-today'),
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.xs),
            child: Txt(
              (next == null ? 'visit.after' : 'visit.before').tr(),
              variant: TxtVariant.title,
              header: true,
            ),
          ),
          if (past != null)
            LineRow(
              key: const ValueKey('visit-write-up'),
              label: 'visit.how'.tr(),
              caption: '${_who(past.data)} · ${formatDay(past.data.date)}',
              onPressed: () => open(past),
            ),
          if (next != null) ...[
            LineRow(
              key: const ValueKey('visit-next'),
              label: _who(next.data),
              caption: switch (diffDays(today, next.data.date)) {
                0 => 'today.when_today'.tr(),
                1 => 'today.when_tomorrow'.tr(),
                final n => 'visit.in_days'.tr(
                  namedArgs: {'n': '$n', 'day': formatDay(next.data.date)},
                ),
              },
              onPressed: () => open(next),
            ),
            _Remind(next.data),
            const _Ready(),
          ],
        ],
      ),
    );
  }
}

/// The alert for it: set from here with the name and the day already filled in.
class _Remind extends StatelessWidget {
  const _Remind(this.visit);
  final AppointmentData visit;

  @override
  Widget build(BuildContext context) {
    final b = context.watch<RemindersBloc>();
    final r = visitReminder(b.state.items, visit);
    if (r == null && b.isFull) return const SizedBox.shrink();
    return LineRow(
      key: const ValueKey('visit-remind'),
      label: 'reminders.for_row'.tr(),
      caption: recordReminderLine(r, b.now),
      onPressed: () => openVisitReminder(context, visit),
    );
  }
}

/// Her questions and her report.
class _Ready extends StatelessWidget {
  const _Ready();

  @override
  Widget build(BuildContext context) {
    final doctor = locator<DoctorBloc>();
    return ListenableBuilder(
      listenable: doctor,
      builder: (context, _) {
        final questions =
            agendaBlockOf(doctor.agenda, '')?.questions.length ?? 0;
        final notes = doctor.doc.entries;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LineRow(
              key: const ValueKey('visit-questions'),
              label: 'visit.questions'.tr(),
              caption: questions == 0
                  ? 'visit.questions_none'.tr()
                  : questions == 1
                  ? 'visit.questions_one'.tr()
                  : 'visit.questions_n'.tr(namedArgs: {'n': '$questions'}),
              onPressed: () => context.pushNamed(RouteNames.doctorQuestions),
            ),
            LineRow(
              key: const ValueKey('visit-report'),
              label: 'visit.show_report'.tr(),
              caption: notes == 0
                  ? 'today.row_report_empty'.tr()
                  : 'visit.report'.tr(namedArgs: {'notes': notesLabel(notes)}),
              onPressed: () => context.pushNamed(RouteNames.doctor),
            ),
          ],
        );
      },
    );
  }
}
