// Today's log: what is on her record for today, and the way into the log pages.
//
// THIS PART IS A COPY OF JUNO'S "TODAY" LISTS, NOT A DESIGN (owner, 18 Dec 2026, of the card it replaces, a
// grey box with a green tick and a row of pills: "It doesn't look like any of the real apps that I told you
// to copy … make it exactly like the apps I told you"). Seen in Juno 3.16.1 on her Mac that night (its
// Symptoms tab and its Home) and in Juno's own App Store pictures (the "Today" lists of its Medication and
// Pacing tabs). Sizes are the Mac measurements divided by 0.77:
//   - the heading with a small grey pill "+ Add" at its end (32 high): Juno's "Today  + Add" and
//     "Today's tasks  + Add";
//   - nothing today: a small picture in the middle (about 72 across), one grey line under it, then a grey pill
//     40 high, "+ Log today": Juno's "No symptoms logged" and "+ Log a symptom";
//   - something today: ONE CARD FOR EACH THING, the same card row as the log pages' first page (kit/tile_row.dart):
//     a white tile with a picture, the name, a quiet line with the time, and what Juno puts at the end of a
//     row. Juno's Medication row reads "name / 1 tablet · Taken 6:10 PM".
// Not copied: Juno's flower (its artwork; ours is one of our own pictures) and its wording. Juno's rows end in
// a circle to tick because they are things to do; ours are already saved, so a row ends in her pain number
// and an arrow, and opens what was saved.
//
// Reads TodayBloc; opens the log pages through CaptureBloc. Still ONE way to add to a day.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/history_row.dart' show historyLine, titleFromWords;
import '../timeline/timeline_nav.dart' show openEntry, openRecord;

class TodayLogCard extends StatelessWidget {
  const TodayLogCard({super.key});

  @override
  Widget build(BuildContext context) {
    final todays = context.select((TodayBloc b) => b.todays);
    final bleed = context.select((TodayBloc b) => b.bleedToday);
    final flow = context.select((TodayBloc b) => b.flowToday);
    final others = context.select((TodayBloc b) => b.othersToday);
    final logged =
        todays.isNotEmpty || bleed != DayBleed.none || others.isNotEmpty;
    final shown = todays.length > 6
        ? todays.sublist(todays.length - 6)
        : todays;
    void open() => context.read<CaptureBloc>().openCapture(
      const CaptureOptions(mode: CaptureMode.type),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: ZSpace.xxs, bottom: ZSpace.xxs),
          child: Row(
            children: [
              Expanded(
                child: Txt(
                  'today.checkin_heading'.tr(),
                  variant: TxtVariant.headline,
                  header: true,
                ),
              ),
              // The tour's first step points at the one thing to do on Today: this pill once today has
              // something, the wider pill under the picture before that.
              TourTargetBox(
                target: logged ? TourTarget.checkin : null,
                child: _GreyPill(
                  key: const ValueKey('today-add'),
                  label: 'log.add'.tr(),
                  spoken: 'log.today_add'.tr(),
                  onPressed: open,
                ),
              ),
            ],
          ),
        ),
        if (!logged)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs, bottom: ZSpace.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(
                  child: ClayIcon(ClayIconName.sun, size: 72),
                ),
                const SizedBox(height: ZSpace.sm),
                Txt(
                  'log.today_empty'.tr(),
                  textAlign: TextAlign.center,
                  style: ZFont.regular.copyWith(
                    fontSize: 17,
                    height: 22 / 17,
                    color: ZColors.ink2,
                  ),
                ),
                const SizedBox(height: 14),
                TourTargetBox(
                  target: TourTarget.checkin,
                  child: _GreyPill(
                    key: const ValueKey('today-log'),
                    label: 'log.today_log'.tr(),
                    onPressed: open,
                    large: true,
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (bleed != DayBleed.none)
            _BleedRow(bleed: bleed, flow: flow, onPressed: open),
          for (final r in shown) _EntryRow(r, key: ValueKey(r.id)),
          for (final i in others) _RecordRow(i, key: ValueKey(i.key)),
        ],
      ],
    );
  }
}

/// Juno's small grey pill with a plus: "+ Add" beside a heading (32 high), and the wider "+ Log a symptom"
/// under the picture of an empty list (40 high, [large]).
class _GreyPill extends StatelessWidget {
  const _GreyPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.spoken,
    this.large = false,
  });
  final String label;
  final VoidCallback onPressed;

  /// What a screen reader says, when the short label alone would not tell her ("Add to today").
  final String? spoken;
  final bool large;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: onPressed,
    to: 0.96,
    semanticsLabel: spoken ?? label,
    builder: (context, pressed, child) => ConstrainedBox(
      // A finger needs 44 even where the pill is 32.
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        widthFactor: 1,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 40 : 32),
          padding: EdgeInsets.symmetric(horizontal: large ? 18 : 12),
          decoration: BoxDecoration(
            color: pressed ? ZColors.hairline : ZColors.sunken,
            borderRadius: BorderRadius.circular(ZRadii.pill),
          ),
          child: child,
        ),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZIcon(
          'plus',
          size: large ? 16 : 14,
          color: ZColors.ink,
          strokeWidth: 2,
        ),
        SizedBox(width: large ? 8 : 5),
        Txt(
          label,
          maxLines: 1,
          maxScale: 1.3,
          style: ZFont.semibold.copyWith(
            fontSize: large ? 16 : 14,
            height: large ? 21 / 16 : 19 / 14,
            color: ZColors.ink,
          ),
        ),
      ],
    ),
  );
}

/// Today's bleeding. Tapping it opens the log pages, where it can be changed.
class _BleedRow extends StatelessWidget {
  const _BleedRow({
    required this.bleed,
    required this.flow,
    required this.onPressed,
  });
  final DayBleed bleed;
  final String? flow;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TileRow(
    key: const ValueKey('today-bleeding'),
    picture: ClayIconName.drop,
    name:
        (bleed == DayBleed.spotting
                ? 'log.today_spotting'
                : 'log.today_bleeding')
            .tr(),
    caption: bleed == DayBleed.spotting ? null : flow,
    onPressed: onPressed,
    semanticsHint: 'timeline.opens_bleeding_day'.tr(),
  );
}

/// One of today's entries: "Pain" with her number at the end, or "Note"; the time and her first words under
/// it. Opens the entry.
class _EntryRow extends StatelessWidget {
  const _EntryRow(this.r, {super.key});
  final Rec<SymptomData> r;

  @override
  Widget build(BuildContext context) {
    final s = r.data;
    final n = worstOf(s) ?? typicalOf(s);
    final words = firstLine(s);
    final zones = (s.zones ?? const <String>[]).join(', ');
    final line = joinFacts([
      formatTimeOfDay(noteWrittenAt(r)),
      words.isNotEmpty ? titleFromWords(curly(words)) : zones,
    ]);
    return TileRow(
      picture: n != null ? ClayIconName.bolt : ClayIconName.pencil,
      name: (n != null ? 'log.pain' : 'log.note').tr(),
      caption: line.isEmpty ? null : line,
      captionLines: 1,
      value: n != null ? '${jsNum(n)}/10' : null,
      valueColor: ZColors.data,
      onPressed: () => openEntry(context, r.id, from: 'Today'),
      semanticsHint: 'timeline.opens_note'.tr(),
    );
  }
}

/// A medicine started today, or a test or result dated today: what kind it is, with her name for it under
/// it. Opens its own page.
class _RecordRow extends StatelessWidget {
  const _RecordRow(this.item, {super.key});
  final FeedItem item;

  @override
  Widget build(BuildContext context) {
    final l = historyLine(item);
    final medicine = item is MedicineItem;
    return TileRow(
      // The same pictures as the "Something else" cards of the log pages.
      picture: medicine ? ClayIconName.pill : ClayIconName.doctor,
      name: l.kind,
      caption: l.name.isEmpty ? null : l.name,
      captionLines: 1,
      onPressed: () => openRecord(
        context,
        medicine ? 'medicines' : 'history',
        item.rec.id,
        from: 'Today',
      ),
      semanticsHint: l.hint,
    );
  }
}
