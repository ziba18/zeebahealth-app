// The Diary's day page (flow D, 8 Dec 2026): one day at a time, a section per kind of entry, each with its own
// "Add". An empty section says what can go there, so the page explains itself without a tour. It shows what she
// recorded for that day and nothing else: no goals, no totals to reach, no streaks.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/timeline_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'entry_card.dart';

class DiaryDay extends StatelessWidget {
  const DiaryDay({super.key, required this.onOpenItem});

  /// Opens an entry's own screen.
  final ValueChanged<FeedItem> onOpenItem;

  String _title(String day) {
    final today = todayKey();
    if (day == today) return 'timeline.diary_today'.tr();
    if (day == addDays(today, -1)) return 'timeline.diary_yesterday'.tr();
    return formatDay(day);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final day = context.select((TimelineBloc b) => b.diaryDay);
    final isToday = context.select((TimelineBloc b) => b.diaryIsToday);
    final items = context.select((TimelineBloc b) => b.itemsOn(b.diaryDay));
    final capture = context.read<CaptureBloc>();
    // The form opens on the day shown, so what she adds here lands here.
    void record(RecordKind kind) => context.pushNamed(
      RouteNames.recordDetail,
      pathParameters: {'kind': kindInfo[kind]!.slug, 'id': 'new'},
      queryParameters: {'from': 'Records', 'date': day},
    );
    final symptoms = [
      for (final i in items)
        if (i is SymptomItem) i,
    ];
    final bleeding = [
      for (final i in items)
        if (i is BleedingItem) i,
    ];
    final medicines = [
      for (final i in items)
        if (i is MedicineItem) i,
    ];
    final appointments = [
      for (final i in items)
        if (i is AppointmentItem) i,
    ];
    final history = [
      for (final i in items)
        if (i is HistoryItem) i,
    ];

    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The days in a row that slides sideways (15 Dec 2026): tap a day to open it. The arrows under it
          // still step a day at a time.
          DayStrip(
            day: day,
            marks: context.select((TimelineBloc b) => b.marks),
            onPick: bloc.setDiaryDay,
          ),
          const SizedBox(height: ZSpace.sm),
          Row(
            children: [
              _Arrow(
                icon: 'chevron-left',
                label: 'timeline.diary_prev'.tr(),
                onPressed: () => bloc.shiftDiaryDay(-1),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Column(
                    children: [
                      Txt(
                        _title(day),
                        variant: TxtVariant.headline,
                        textAlign: TextAlign.center,
                      ),
                      if (_title(day) != formatDay(day))
                        Txt(
                          formatDay(day),
                          variant: TxtVariant.caption,
                          color: ZColors.ink2,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
              _Arrow(
                icon: 'chevron-right',
                label: 'timeline.diary_next'.tr(),
                onPressed: isToday ? null : () => bloc.shiftDiaryDay(1),
              ),
            ],
          ),
          if (!isToday)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs),
              child: Center(
                child: Button(
                  variant: ButtonVariant.text,
                  label: 'timeline.diary_back_today'.tr(),
                  onPressed: () => bloc.setDiaryDay(todayKey()),
                ),
              ),
            ),
          const SizedBox(height: ZSpace.md),
          // One way to add to a day (18 Dec 2026): the log page, for this day. Pain, bleeding and a note are
          // sections of that page, so the two sections below show what is on record and have no Add of their
          // own. A medicine, an appointment and health history (a test, a scan, what a doctor said) are forms
          // of their own: their sections keep Add. Every kind of record has its section here.
          Button(
            variant: ButtonVariant.secondary,
            icon: 'plus',
            label: 'timeline.day_log'.tr(),
            onPressed: () => capture.openCapture(
              CaptureOptions(date: day, mode: CaptureMode.type),
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          _Section(
            icon: 'zap',
            iconColor: ZColors.data,
            title: 'timeline.diary_pain'.tr(),
            items: symptoms,
            onOpenItem: onOpenItem,
          ),
          _Section(
            icon: 'droplet',
            clay: true,
            title: 'timeline.diary_bleeding'.tr(),
            items: bleeding,
            onOpenItem: onOpenItem,
          ),
          _Section(
            icon: 'pill',
            title: 'timeline.diary_medicines'.tr(),
            items: medicines,
            onOpenItem: onOpenItem,
            onAdd: () => record(RecordKind.medicine),
          ),
          _Section(
            icon: 'stethoscope',
            title: 'timeline.diary_appointments'.tr(),
            items: appointments,
            onOpenItem: onOpenItem,
            onAdd: () => record(RecordKind.appointment),
          ),
          _Section(
            icon: 'file-text',
            title: 'timeline.diary_history'.tr(),
            items: history,
            onOpenItem: onOpenItem,
            onAdd: () => record(RecordKind.history),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs),
              child: Txt(
                'timeline.diary_hint'.tr(),
                variant: TxtVariant.caption,
                color: ZColors.ink2,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, this.onPressed});
  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final off = onPressed == null;
    final glyph = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: ZColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: ZColors.cardBorder),
      ),
      alignment: Alignment.center,
      child: ZIcon(icon, size: 20, color: off ? ZColors.ink3 : ZColors.ink),
    );
    if (off) {
      return Semantics(
        button: true,
        enabled: false,
        label: label,
        child: Opacity(opacity: 0.4, child: glyph),
      );
    }
    return PressScale(
      onPressed: onPressed!,
      haptic: PressHaptic.selection,
      semanticsLabel: label,
      child: glyph,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.items,
    required this.onOpenItem,
    this.onAdd,
    this.clay = false,
    this.iconColor,
  });
  final String icon;

  /// The icon's colour when it is not the bleeding colour or ink (the pain colour on the pain section).
  final Color? iconColor;
  final String title;
  final List<FeedItem> items;
  final ValueChanged<FeedItem> onOpenItem;

  /// Null = no Add of its own (pain and bleeding are added on the log page, from the button above them).
  final VoidCallback? onAdd;

  final bool clay;

  @override
  Widget build(BuildContext context) {
    final tint = iconColor ?? (clay ? ZColors.clay : ZColors.accent);
    // A grey card with a white tile, the day's entries as white rows inside it: the same card as on the log
    // page (Juno's cards; see the note at the top of log_sheet.dart).
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: ZCard(
        tone: CardTone.sunken,
        padding: const EdgeInsets.all(ZSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ZColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: ZIcon(icon, size: 20, color: tint),
                ),
                const SizedBox(width: ZSpace.sm),
                // An empty section is one short row: its name, "Nothing yet" under it, and Add at the end
                // (12 Dec 2026; "Nothing yet" used to take a line of its own under the heading).
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Txt(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (items.isEmpty)
                        Txt(
                          'timeline.diary_nothing'.tr(),
                          variant: TxtVariant.secondary,
                          color: ZColors.ink2,
                        ),
                    ],
                  ),
                ),
                if (onAdd != null)
                  PressScale(
                    onPressed: onAdd!,
                    haptic: PressHaptic.selection,
                    semanticsLabel: 'timeline.diary_add_a11y'.tr(
                      namedArgs: {'section': title},
                    ),
                    // 44 high to tap; the pill drawn inside is 36, like the rows on Today.
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        widthFactor: 1,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 36,
                            minWidth: 64,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: ZSpace.md,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ZColors.surface,
                            borderRadius: BorderRadius.circular(ZRadii.pill),
                          ),
                          child: Txt(
                            'timeline.diary_add'.tr(),
                            variant: TxtVariant.secondary,
                            color: ZColors.accent,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (items.isNotEmpty)
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(top: ZSpace.xs),
                  child: EntryCard(
                    item: item,
                    hideDate: true,
                    onPressed: () => onOpenItem(item),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// The days as a row that slides sideways, newest at the right-hand end (today), going back sixty days or as
/// far as the day on show. The chosen day is filled; a day with anything on her record has a dot under it.
/// Nothing after today, and no mark for a day without entries: it shows what is there, not what is missing.
class DayStrip extends StatefulWidget {
  const DayStrip({
    super.key,
    required this.day,
    required this.marks,
    required this.onPick,
  });
  final String day;
  final Map<String, DayMark> marks;
  final ValueChanged<String> onPick;

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  static const _w = 52.0;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(jump: true));
  }

  @override
  void didUpdateWidget(DayStrip old) {
    super.didUpdateWidget(old);
    if (old.day != widget.day) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Bring the chosen day into the middle of the row (the list is reversed: offset 0 is today).
  void _show({bool jump = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final i = diffDays(widget.day, todayKey());
    final p = _scroll.position;
    // Not laid out yet (Records is under another screen, so it is kept but not drawn): nothing to scroll.
    if (!p.hasViewportDimension || !p.hasContentDimensions) return;
    final to = (i * _w - (p.viewportDimension - _w) / 2).clamp(
      0.0,
      p.maxScrollExtent,
    );
    if (jump || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(to, duration: ZMotion.base, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = todayKey();
    final back = diffDays(widget.day, today);
    final count = back + 8 > 60 ? back + 8 : 60;
    return Semantics(
      container: true,
      label: 'timeline.day_strip'.tr(),
      child: SizedBox(
        height: 76,
        child: ListView.builder(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          reverse: true,
          itemExtent: _w,
          itemCount: count,
          itemBuilder: (context, i) {
            final key = addDays(today, -i);
            final selected = key == widget.day;
            final has = widget.marks[key]?.hasEntries ?? false;
            final label = formatDay(key);
            return PressScale(
              onPressed: () => widget.onPick(key),
              haptic: PressHaptic.selection,
              semanticsLabel:
                  '${key == today ? '${'timeline.diary_today'.tr()}, ' : ''}$label'
                  '${has ? ', ${'timeline.day_strip_has'.tr()}' : ''}',
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Txt(
                    label.split(' ').first,
                    variant: TxtVariant.caption,
                    color: selected ? ZColors.accent : ZColors.ink2,
                    maxScale: 1.2,
                  ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : ZMotion.fast,
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? ZColors.accent : ZColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? ZColors.accent
                            : key == today
                            ? ZColors.borderStrong
                            : ZColors.hairline,
                      ),
                    ),
                    child: Txt(
                      '${parseKey(key).d}',
                      maxScale: 1.2,
                      style: ZFont.rounded.copyWith(
                        fontSize: 16,
                        color: selected ? ZColors.onAccent : ZColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: has ? ZColors.accent : null,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
