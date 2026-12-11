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
    void record(RecordKind kind) => context.pushNamed(
      RouteNames.recordDetail,
      pathParameters: {'kind': kindInfo[kind]!.slug, 'id': 'new'},
      queryParameters: {'from': 'Records'},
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

    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          _Section(
            icon: 'zap',
            title: 'timeline.diary_pain'.tr(),
            items: symptoms,
            onOpenItem: onOpenItem,
            onAdd: () => capture.openCapture(
              CaptureOptions(date: day, mode: CaptureMode.type),
            ),
          ),
          _Section(
            icon: 'droplet',
            clay: true,
            title: 'timeline.diary_bleeding'.tr(),
            items: bleeding,
            onOpenItem: onOpenItem,
            addLabel: bleeding.isEmpty
                ? null
                : 'timeline.diary_edit_bleeding'.tr(),
            onAdd: () => bloc.openBleeding(day),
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
    required this.onAdd,
    this.addLabel,
    this.clay = false,
  });
  final String icon;
  final String title;
  final List<FeedItem> items;
  final ValueChanged<FeedItem> onOpenItem;
  final VoidCallback onAdd;

  /// "Add" unless the section says otherwise (bleeding is one entry a day: "Change").
  final String? addLabel;
  final bool clay;

  @override
  Widget build(BuildContext context) {
    final tint = clay ? ZColors.clay : ZColors.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: ZCard(
        padding: const EdgeInsets.all(ZSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: clay ? ZColors.clayTint : ZColors.accentTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: ZIcon(icon, size: 18, color: tint),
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
                PressScale(
                  onPressed: onAdd,
                  haptic: PressHaptic.selection,
                  semanticsLabel:
                      addLabel ??
                      'timeline.diary_add_a11y'.tr(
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
                          color: ZColors.accentTint,
                          borderRadius: BorderRadius.circular(ZRadii.pill),
                        ),
                        child: Txt(
                          addLabel ?? 'timeline.diary_add'.tr(),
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
