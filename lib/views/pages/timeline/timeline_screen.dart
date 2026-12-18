// Records tab: ONE list of everything she saved, newest first, and the calendar behind the button in the header.
//
// The list is a copy of the Records screen ChatGPT designed for Zeeba Health on 18 Dec 2026 (the owner: "in the
// records, it's too many scattered long list. I want to have a feel, like a chat history from ChatGPT. Use the
// chatgpt and the lovable for designing everything"): a grey search box, quiet labels by how long ago (Today,
// Yesterday, Previous 7 days, Previous 30 days, then a month at a time) and one line per entry. No cards, no
// row of filter chips, no day page with a section per kind: those were the scattered lists. A kind of entry is
// found by typing its name in the search box ("appointment", "bleeding"); a day is opened from the calendar.
// The picture is on the Miro board, section 9. State in TimelineBloc.
//
// RN's timeline/_layout.tsx "always comes back to the list" (pop to the list on a tab re-tap, on a tab switch,
// and drop details when the tab loses focus) is covered by the tab shell: every tab press resets that tab's
// stack to its root (MainShell `goBranch(initialLocation: true)`), and other tabs reach Evidence details with
// `context.go`/`push` on full paths, so a stale or deleted note can't reopen from the tab bar.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/timeline_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart' as web;
import '../../components/kit/kit.dart';
import '../../components/timeline/day_sheet.dart';
import '../../components/timeline/history_row.dart';
import '../../components/timeline/month_calendar.dart';
import '../../components/timeline/search_field.dart';
import '../../components/timeline/timeline_nav.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<TimelineBloc>(),
    child: web.WebPageTitle(
      title: 'timeline.title'.tr(),
      child: const _TimelineView(),
    ),
  );
}

/// Opens a feed item's own detail screen.
void openTimelineItem(BuildContext context, ListItem item) {
  switch (item) {
    case SymptomItem(:final rec):
      openEntry(context, rec.id);
    case BleedingItem(:final rec):
      openLogDay(context, rec.data.date);
    case BleedingRunItem(:final start):
      openPeriod(context, start);
    case AppointmentItem(:final rec):
      openRecord(context, 'appointments', rec.id);
    case MedicineItem(:final rec):
      openRecord(context, 'medicines', rec.id);
    case HistoryItem(:final rec):
      openRecord(context, 'history', rec.id);
  }
}

class _TimelineView extends StatefulWidget {
  const _TimelineView();

  @override
  State<_TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<_TimelineView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// After closing the day sheet, wait for it to fade before navigating / opening another sheet.
  void _later(VoidCallback fn) => Future<void>.delayed(afterSheet, () {
    if (mounted) fn();
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final mode = context.select((TimelineBloc b) => b.mode);
    final waiting = context.select((TimelineBloc b) => b.waiting);
    final failed = context.select((TimelineBloc b) => b.failed);
    final loadError = context.select((TimelineBloc b) => b.loadError);
    final canRetry = context.select((TimelineBloc b) => b.canRetry);
    final feedEmpty = context.select((TimelineBloc b) => b.feed.isEmpty);
    final query = context.select((TimelineBloc b) => b.query);
    final searching = query.trim().isNotEmpty && !feedEmpty;
    final calendar = mode == TimelineMode.month;
    final emptyList = !calendar && feedEmpty && !waiting && !failed;

    final children = <Widget>[
      if (loadError.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.md),
          child: InlineError(
            message: loadError,
            onRetry: canRetry ? bloc.retry : null,
          ),
        ),
      // Search is the first thing on the page, as in a chat history. A date or any words from a record; while
      // there are words in it the results replace what is below (the calendar too), and clearing it brings
      // that back.
      if (!waiting && !failed && !feedEmpty)
        Padding(
          key: const ValueKey('records-search'),
          padding: const EdgeInsets.only(bottom: ZSpace.xs),
          child: SearchField(
            value: query,
            onChanged: bloc.setQuery,
            label: 'timeline.search_label'.tr(),
            placeholder: 'timeline.search_placeholder'.tr(),
          ),
        ),
    ];
    final slivers = <Widget>[];
    if (waiting) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.lg),
          child: SkeletonCards(count: 3, label: 'timeline.loading'.tr()),
        ),
      );
    } else if (failed) {
      // Nothing more: the error above says what happened.
    } else if (emptyList) {
      slivers.add(
        const SliverFillRemaining(hasScrollBody: false, child: NothingYet()),
      );
    } else if (searching || !calendar) {
      slivers.addAll(const [
        SliverToBoxAdapter(child: _NoMatch()),
        _GroupsSliver(),
      ]);
    } else {
      children.add(const _MonthView());
    }
    // The sheets draw into the root overlay. While a detail is pushed on top this page is not current and its
    // sheets are closed: they are unmounted then, because a portal owned by a covered route trips the semantics
    // tree (Flutter asserts '!childSemantics.renderObject._needsLayout').
    if (ModalRoute.isCurrentOf(context) ?? true) {
      children.addAll([
        _DaySheetHost(
          onOpen: (item) => _later(() => openTimelineItem(context, item)),
          later: _later,
        ),
      ]);
    }

    return ScreenLarge(
      title: 'timeline.title'.tr(),
      left: const HeaderAvatar(),
      // One button, two faces: the calendar from the list, the list from the calendar. The first-run tour
      // points at it (it is there before she has saved anything; the search box is not).
      right: waiting || failed
          ? null
          : TourTargetBox(
              target: TourTarget.evidenceViews,
              child: ZIconButton(
                key: const ValueKey('records-calendar'),
                icon: calendar ? 'list' : 'calendar',
                label: calendar
                    ? 'timeline.show_list'.tr()
                    : 'timeline.show_calendar'.tr(),
                onPressed: bloc.toggleCalendar,
              ),
            ),
      scrollController: _scroll,
      slivers: slivers,
      children: children,
    );
  }
}

// ---- Empty ----------------------------------------------------------------------------------------

/// Nothing recorded at all: Wren points the way to Today, with one button. Nothing here says she is behind.
class NothingYet extends StatelessWidget {
  const NothingYet({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.xxxl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WrenSays(
          side: WrenSaysSide.top,
          mood: WrenMood.point,
          pointAt: WrenPointAt.left,
          size: 132,
          textVariant: TxtVariant.title,
          header: true,
          text: 'timeline.empty_title'.tr(),
          child: Txt(
            'timeline.empty_body'.tr(),
            variant: TxtVariant.secondary,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: ZSpace.lg),
        SizedBox(
          height: 56,
          child: Button(
            label: 'timeline.go_today'.tr(),
            icon: 'sun',
            onPressed: () => context.pushNamed(RouteNames.today),
          ),
        ),
      ],
    ),
  );
}

// ---- List -----------------------------------------------------------------------------------------

/// A search that finds nothing says so, with one line on what can be typed.
class _NoMatch extends StatelessWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context) {
    final groupsEmpty = context.select((TimelineBloc b) => b.groups.isEmpty);
    final query = context.select((TimelineBloc b) => b.query);
    if (!groupsEmpty || query.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.xxxl),
      child: Semantics(
        liveRegion: true,
        child: Column(
          children: [
            Txt(
              'timeline.search_none'.tr(namedArgs: {'query': query.trim()}),
              variant: TxtVariant.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ZSpace.xxs),
            Txt(
              'timeline.search_none_hint'.tr(),
              variant: TxtVariant.secondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// One sliver item per group (lazily built).
class _GroupsSliver extends StatelessWidget {
  const _GroupsSliver();

  @override
  Widget build(BuildContext context) {
    final groups = context.select((TimelineBloc b) => b.groups);
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (context, i) {
        final g = groups[i];
        return _GroupBlock(key: ValueKey(g.key), group: g, first: i == 0);
      },
    );
  }
}

/// "Previous 7 days", then its rows. Under Today and Yesterday the label is the day, so the rows give the time.
class _GroupBlock extends StatelessWidget {
  const _GroupBlock({super.key, required this.group, required this.first});
  final FeedGroup group;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final g = group;
    final dated = !recencyDayGroups.contains(g.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(g.label, first: first),
        for (var j = 0; j < g.items.length; j++)
          HistoryRow(
            key: ValueKey(g.items[j].key),
            item: g.items[j],
            dated: dated,
            last: j == g.items.length - 1,
            onPressed: () => openTimelineItem(context, g.items[j]),
          ),
      ],
    );
  }
}

// ---- Month ----------------------------------------------------------------------------------------

class _MonthView extends StatelessWidget {
  const _MonthView();

  String _dayWord(int n) => n == 1
      ? 'timeline.n_day'.tr(namedArgs: {'n': '$n'})
      : 'timeline.n_days'.tr(namedArgs: {'n': '$n'});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final toolOn = context.select((TimelineBloc b) => b.periodToolOn);
    final y = context.select((TimelineBloc b) => b.monthYear);
    final m0 = context.select((TimelineBloc b) => b.month0);
    final marks = context.select((TimelineBloc b) => b.shownMarks);
    final show = context.select((TimelineBloc b) => b.calendarShow);
    final counts = context.select((TimelineBloc b) => b.monthCounts);
    final summary = [
      if (counts.noteDays > 0)
        'timeline.month_notes'.tr(
          namedArgs: {'days': _dayWord(counts.noteDays)},
        ),
      if (counts.bleedingDays > 0)
        'timeline.month_bleeding'.tr(
          namedArgs: {'days': _dayWord(counts.bleedingDays)},
        ),
      if (counts.spottingDays > 0)
        'timeline.month_spotting'.tr(
          namedArgs: {'days': _dayWord(counts.spottingDays)},
        ),
    ].join(' ');

    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Adding is the + in the bar, or a tap on a day (18 Dec 2026): the "Add bleeding" button that sat
          // here opened the same page as both.
          if (toolOn) ...[
            Button(
              variant: ButtonVariant.secondary,
              icon: 'calendar',
              label: 'timeline.period_tracker'.tr(),
              onPressed: () => openPeriodTracker(context),
            ),
            const SizedBox(height: ZSpace.lg),
          ],
          ChipGroup.single(
            semanticsLabel: 'timeline.cal_show'.tr(),
            scroll: true,
            bleed: true,
            options: [
              for (final s in bloc.calendarLayers)
                ChipOption(s.name, label: 'timeline.cal_show_${s.name}'.tr()),
            ],
            value: show.name,
            onChanged: (v) {
              if (v != null) {
                bloc.setCalendarShow(CalendarShow.values.byName(v));
              }
            },
          ),
          const SizedBox(height: ZSpace.md),
          MonthCalendar(
            year: y,
            month0: m0,
            marks: marks,
            onPrev: () => bloc.shiftMonth(-1),
            onNext: () => bloc.shiftMonth(1),
            onDayPressed: bloc.openDay,
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: ZSpace.lg),
            Txt(summary, variant: TxtVariant.secondary, color: ZColors.ink2),
          ],
          if (show == CalendarShow.cycle) ...[
            const SizedBox(height: ZSpace.lg),
            const _CycleKey(),
          ],
          const SizedBox(height: ZSpace.lg),
          // The key is drawn with the calendar's own colours.
          Semantics(
            label: 'timeline.key_a11y'.tr(),
            excludeSemantics: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (final v in const [2, 5, 7, 10]) ...[
                      _Swatch(color: painColor(v)),
                      const SizedBox(width: 3),
                    ],
                    const SizedBox(width: ZSpace.xs - 3),
                    Expanded(
                      child: Txt(
                        'timeline.key_pain'.tr(),
                        variant: TxtVariant.caption,
                        color: ZColors.ink2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpace.xs),
                Wrap(
                  spacing: ZSpace.lg,
                  runSpacing: ZSpace.xs,
                  children: [
                    _KeyItem(
                      swatch: _Swatch(color: ZColors.clay, width: 30),
                      label: 'timeline.key_bleeding'.tr(),
                    ),
                    _KeyItem(
                      swatch: const _Swatch(outline: true),
                      label: 'timeline.key_spotting'.tr(),
                    ),
                    _KeyItem(
                      swatch: Container(
                        width: 6,
                        height: 6,
                        // The colour the calendar itself draws a note in (it was the button colour, so the
                        // key showed a black dot for a raspberry one).
                        decoration: BoxDecoration(
                          color: ZColors.data,
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: 'timeline.key_note'.tr(),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpace.xs),
                Txt(
                  'timeline.key_tap'.tr(),
                  variant: TxtVariant.caption,
                  color: ZColors.ink2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The Cycle layer's key: the four textbook phases in their colours, then what the bars are and are not, in the
/// cycle ring's own words. Read as one sentence by a screen reader.
class _CycleKey extends StatelessWidget {
  const _CycleKey();

  @override
  Widget build(BuildContext context) {
    final names = {
      for (final id in CyclePhaseColors.ids) id: 'period.phase_$id'.tr(),
    };
    final caveat = [
      'timeline.cycle_key'.tr(),
      'period.ring_caveat'.tr(),
    ].join(' ');
    return Semantics(
      label: '${names.values.join(', ')}. $caveat',
      excludeSemantics: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: ZSpace.lg,
            runSpacing: ZSpace.xs,
            children: [
              for (final id in CyclePhaseColors.ids)
                _KeyItem(
                  swatch: _Swatch(color: CyclePhaseColors.of(id), width: 22),
                  label: names[id]!,
                ),
            ],
          ),
          const SizedBox(height: ZSpace.xs),
          Txt(caveat, variant: TxtVariant.caption, color: ZColors.ink2),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({this.color, this.width = 16, this.outline = false});
  final Color? color;
  final double width;
  final bool outline;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 16,
    decoration: BoxDecoration(
      color: outline ? null : color,
      borderRadius: BorderRadius.circular(8),
      border: outline ? Border.all(color: ZColors.clay, width: 1.5) : null,
    ),
  );
}

class _KeyItem extends StatelessWidget {
  const _KeyItem({required this.swatch, required this.label});
  final Widget swatch;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      swatch,
      const SizedBox(width: ZSpace.xs),
      // Flexible: a long label wraps on a narrow phone instead of running past the edge.
      Flexible(
        child: Txt(label, variant: TxtVariant.caption, color: ZColors.ink2),
      ),
    ],
  );
}

// ---- Sheets ---------------------------------------------------------------------------------------

class _DaySheetHost extends StatelessWidget {
  const _DaySheetHost({required this.onOpen, required this.later});
  final ValueChanged<ListItem> onOpen;
  final void Function(VoidCallback fn) later;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final day = context.select((TimelineBloc b) => b.day);
    final items = context.select(
      (TimelineBloc b) =>
          b.day == null ? const <FeedItem>[] : b.itemsOn(b.day!),
    );
    return DaySheet(
      day: day,
      items: items,
      onClose: bloc.closeDay,
      onOpenItem: (item) {
        bloc.closeDay();
        onOpen(item);
      },
      // The log page for that day: pain, bleeding and a note in one place.
      onLog: (d) {
        bloc.closeDay();
        later(
          () => context.read<CaptureBloc>().openCapture(
            CaptureOptions(date: d, mode: CaptureMode.type),
          ),
        );
      },
    );
  }
}
