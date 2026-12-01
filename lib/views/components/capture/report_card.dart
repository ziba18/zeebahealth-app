// REACH on Today: the way into her report, with the next appointment if she has one. Port of
// rn_legacy/components/zeeba/capture/ReportCard.tsx. The report itself (and everything on the Doctor tab) stays
// serious: a small sheet of paper here, never the mascot.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'appointment_card.dart';

class ReportCard extends StatefulWidget {
  const ReportCard({super.key, required this.next, required this.count});

  /// Her next appointment (TodayBloc.nextAppt), or null.
  final Rec<AppointmentData>? next;

  /// Notes ready for the doctor.
  final int count;

  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard> {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    final count = widget.count;
    final today = todayKey();
    final when = next == null
        ? ''
        : next.data.date == today
        ? 'today.when_today'.tr()
        : next.data.date == addDays(today, 1)
        ? 'today.when_tomorrow'.tr()
        : formatDay(next.data.date);
    final heading = next != null && next.data.date == today
        ? 'today.appt_today'.tr()
        : 'today.appt_next'.tr();
    final who = next == null
        ? ''
        : (next.data.who.trim().isNotEmpty
              ? next.data.who.trim()
              : 'today.appt_fallback'.tr());

    return Container(
      padding: const EdgeInsets.all(ZSpace.md),
      decoration: const BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(ZRadii.card)),
        border: Border.fromBorderSide(BorderSide(color: ZColors.cardBorder)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            color: Color(0x0A101228),
          ),
          BoxShadow(
            offset: Offset(0, 6),
            blurRadius: 18,
            color: Color(0x0F101228),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: ZSpace.xs,
            children: [
              const ClayIcon(ClayIconName.reach, size: 30),
              Txt(
                'today.reach'.tr(),
                variant: TxtVariant.eyebrow,
                color: ZColors.accent,
              ),
            ],
          ),
          const SizedBox(height: ZSpace.sm),
          Txt(
            'today.report_title'.tr(),
            variant: TxtVariant.headline,
            header: true,
          ),
          const SizedBox(height: 2),
          Txt(
            count > 0
                ? 'today.report_ready'.tr(
                    namedArgs: {'notes': notesLabel(count)},
                  )
                : 'today.report_empty'.tr(),
            variant: TxtVariant.secondary,
          ),
          if (next != null) ...[
            const SizedBox(height: ZSpace.md),
            Semantics(
              container: true,
              label: 'today.appt_label'.tr(
                namedArgs: {'heading': heading, 'who': who, 'when': when},
              ),
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.all(ZSpace.sm),
                decoration: BoxDecoration(
                  color: ZColors.sunken,
                  borderRadius: BorderRadius.circular(ZRadii.row + 4),
                ),
                child: Row(
                  spacing: ZSpace.sm,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: ZColors.accentTint,
                        shape: BoxShape.circle,
                      ),
                      child: const ZIcon(
                        'calendar',
                        size: 20,
                        color: ZColors.accent,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Txt(heading, variant: TxtVariant.caption),
                          Txt(
                            '$who · $when',
                            variant: TxtVariant.body,
                            maxLines: 2,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: ZSpace.md),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Button(
              label: 'today.open_report'.tr(),
              icon: 'file-text',
              variant: ButtonVariant.secondary,
              onPressed: () => context.go(Routes.doctor),
            ),
          ),
          if (next == null) ...[
            const SizedBox(height: ZSpace.xxs),
            Button(
              label: 'today.add_appointment'.tr(),
              icon: 'calendar',
              variant: ButtonVariant.text,
              onPressed: () => setState(() => _adding = true),
            ),
          ],
          AddAppointmentSheet(
            visible: _adding,
            onClose: () => setState(() => _adding = false),
          ),
        ],
      ),
    );
  }
}
