// Today's log card: what is on her record for today, and ONE button that opens the log page (18 Dec 2026).
// It replaces the check-in card (a slider with its own Save, then a row of eight round buttons): there is one
// way to add to a day now, the log page (log_sheet.dart), and this card is its front door on Today.
//
//   Nothing today   "Nothing logged yet today." and the main button, "Log today".
//   Something       the tick and "Done for today", today's bleeding and entries as pills (an entry opens when
//                   tapped), and a quieter "Add to today". It never nags for more.
//
// Reads TodayBloc; opens the log page through CaptureBloc.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/timeline_nav.dart' show openEntry;

class TodayLogCard extends StatelessWidget {
  const TodayLogCard({super.key});

  @override
  Widget build(BuildContext context) {
    final todays = context.select((TodayBloc b) => b.todays);
    final bleed = context.select((TodayBloc b) => b.bleedToday);
    final flow = context.select((TodayBloc b) => b.flowToday);
    final logged = todays.isNotEmpty || bleed != DayBleed.none;
    final shown = todays.length > 6
        ? todays.sublist(todays.length - 6)
        : todays;
    void open() => context.read<CaptureBloc>().openCapture(
      const CaptureOptions(mode: CaptureMode.type),
    );
    // A grey card with the main button inside it, as Juno's "How's your energy?" card on its Pacing tab (the
    // owner's recording of Juno, Miro section 6): the same card as the log page it opens.
    return ZCard(
      tone: CardTone.sunken,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!logged)
            Txt('log.today_empty'.tr(), variant: TxtVariant.secondary)
          else ...[
            Row(
              children: [
                const _DoneTick(),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Txt(
                        'today.done_title'.tr(),
                        variant: TxtVariant.headline,
                      ),
                      Txt('today.done_sub'.tr(), variant: TxtVariant.secondary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZSpace.md),
            Wrap(
              spacing: ZSpace.xs,
              runSpacing: ZSpace.xs,
              children: [
                if (bleed != DayBleed.none)
                  _BleedPill(bleed: bleed, flow: flow),
                for (final r in shown) _EntryPill(r, key: ValueKey(r.id)),
              ],
            ),
          ],
          const SizedBox(height: ZSpace.md),
          // The tour's first step points here: the one thing to do on Today.
          TourTargetBox(
            target: TourTarget.checkin,
            child: Button(
              label: (logged ? 'log.today_add' : 'log.today_log').tr(),
              variant: logged ? ButtonVariant.secondary : ButtonVariant.primary,
              onPressed: open,
            ),
          ),
        ],
      ),
    );
  }
}

/// The tick that pops in when today is on the record.
class _DoneTick extends StatelessWidget {
  const _DoneTick();

  @override
  Widget build(BuildContext context) => Pop(
    from: 0.6,
    child: Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ZColors.savedTint,
        shape: BoxShape.circle,
      ),
      child: ZIcon('check', size: 22, color: ZColors.saved, strokeWidth: 2.6),
    ),
  );
}

/// Today's bleeding, in the bleeding colour. Tapping it opens the log page, where it can be changed.
class _BleedPill extends StatelessWidget {
  const _BleedPill({required this.bleed, required this.flow});
  final DayBleed bleed;
  final String? flow;

  @override
  Widget build(BuildContext context) {
    final f = flow;
    final label = bleed == DayBleed.spotting
        ? 'log.today_spotting'.tr()
        : f != null
        ? 'log.today_bleeding_flow'.tr(namedArgs: {'flow': f})
        : 'log.today_bleeding'.tr();
    return PressScale(
      onPressed: () => context.read<CaptureBloc>().openCapture(
        const CaptureOptions(mode: CaptureMode.type),
      ),
      haptic: PressHaptic.selection,
      semanticsLabel: label,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
        decoration: BoxDecoration(
          color: ZColors.clayTint,
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            ZIcon('droplet', size: 16, color: ZColors.clay),
            Txt(
              label,
              variant: TxtVariant.secondary,
              color: ZColors.ink,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of today's entries: its pain number (or "Note") and the time. Opens the entry.
class _EntryPill extends StatelessWidget {
  const _EntryPill(this.r, {super.key});
  final Rec<SymptomData> r;

  @override
  Widget build(BuildContext context) {
    final n = worstOf(r.data) ?? typicalOf(r.data);
    final time = formatTimeOfDay(noteWrittenAt(r));
    final quick = r.data.source == 'quick';
    final label = joinFacts([
      n != null
          ? '${jsNum(n)}/10'
          : quick
          ? 'today.entry_rough'.tr()
          : 'today.entry_note'.tr(),
      time,
    ]);
    return PressScale(
      onPressed: () => openEntry(context, r.id, from: 'Today'),
      haptic: PressHaptic.selection,
      semanticsLabel: 'today.entry_label'.tr(
        namedArgs: {
          'kind': (quick ? 'today.entry_kind_pain' : 'today.entry_kind_note')
              .tr(),
          'label': label,
        },
      ),
      child: Container(
        height: 48,
        padding: const EdgeInsets.only(left: 8, right: ZSpace.xs),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (n != null)
              SeverityTag(value: n.round(), suffix: '/10')
            else
              ZIcon(quick ? 'zap' : 'pencil', size: 16, color: ZColors.accent),
            Txt(
              n != null
                  ? (time.isNotEmpty ? time : 'today.entry_today'.tr())
                  : label,
              variant: TxtVariant.secondary,
              color: ZColors.ink,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            ZIcon('chevron-right', size: 14, color: ZColors.ink3),
          ],
        ),
      ),
    );
  }
}
