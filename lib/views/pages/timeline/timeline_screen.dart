// Evidence tab: Overview (dashboard + charts) · Notes (filterable feed grouped by week) · Calendar (month +
// DaySheet). Port of rn_legacy/app/(tabs)/timeline/index.tsx; state in TimelineBloc.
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
import '../../components/timeline/diary_day.dart';
import '../../components/timeline/entry_card.dart';
import '../../components/timeline/month_calendar.dart';
import '../../components/timeline/patterns_view.dart';
import '../../components/timeline/recent_strip.dart';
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
      openBleedingDay(context, rec.data.date);
    case BleedingRunItem(:final start):
      openPeriod(context, start);
    case AppointmentItem(:final rec):
      openRecord(context, 'appointments', rec.id);
    case MedicineItem(:final rec):
      openRecord(context, 'medicines', rec.id);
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
    // A quiet glyph, not a filled disc (V16). Hidden while the empty List shows its own "Go to Today" button, so
    // there is only one primary for one action.
    final query = context.select((TimelineBloc b) => b.query);
    final searching = query.trim().isNotEmpty && !feedEmpty;
    final emptyList =
        (mode == TimelineMode.list || mode == TimelineMode.patterns) &&
        feedEmpty &&
        !waiting &&
        !failed;

    final children = <Widget>[
      if (loadError.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.md),
          child: InlineError(
            message: loadError,
            onRetry: canRetry ? bloc.retry : null,
          ),
        ),
      // Search sits at the top of Records in every view (15 Dec 2026: under "All" only, nobody found it, because
      // Records opens on Day). A date or any words from a record; while there are words in it the results
      // replace the view below, and clearing it brings the view back.
      if (!waiting && !failed && !feedEmpty)
        Padding(
          key: const ValueKey('records-search'),
          padding: const EdgeInsets.only(bottom: ZSpace.sm),
          child: SearchField(
            value: query,
            onChanged: bloc.setQuery,
            label: 'timeline.search_label'.tr(),
            placeholder: 'timeline.search_placeholder'.tr(),
          ),
        ),
      if (!searching)
        TourTargetBox(
          target: TourTarget.evidenceViews,
          child: SegmentedControl<TimelineMode>(
            semanticsLabel: 'timeline.view_label'.tr(),
            options: [
              // One family of names, smallest span first (9 Dec 2026): Day · Month · All · Summary.
              SegmentOption(TimelineMode.day, 'timeline.mode_day'.tr()),
              SegmentOption(TimelineMode.month, 'timeline.mode_calendar'.tr()),
              SegmentOption(TimelineMode.list, 'timeline.mode_notes'.tr()),
              SegmentOption(
                TimelineMode.patterns,
                'timeline.mode_overview'.tr(),
              ),
            ],
            value: mode,
            onChanged: bloc.setMode,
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
    } else if (searching) {
      slivers.addAll(_listSlivers(context));
    } else if (mode == TimelineMode.day) {
      children.add(
        DiaryDay(onOpenItem: (item) => openTimelineItem(context, item)),
      );
    } else if (mode == TimelineMode.list) {
      slivers.addAll(_listSlivers(context));
    } else if (mode == TimelineMode.patterns) {
      children.add(const PatternsView());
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
        const _BleedingHost(),
      ]);
    }

    return ScreenLarge(
      title: 'timeline.title'.tr(),
      left: const HeaderAvatar(),
      right: emptyList
          ? null
          : AddButton(
              label: 'timeline.add_note'.tr(),
              onPressed: () => context.read<CaptureBloc>().openCapture(),
            ),
      scrollController: _scroll,
      slivers: slivers,
      children: children,
    );
  }

  List<Widget> _listSlivers(BuildContext context) => [
    const SliverToBoxAdapter(child: _Filters()),
    _GroupsSliver(scroll: _scroll),
  ];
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

class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final options = context.select((TimelineBloc b) => b.filterOptions);
    final filter = context.select((TimelineBloc b) => b.filter);
    final groupsEmpty = context.select((TimelineBloc b) => b.groups.isEmpty);
    final symptoms = context.select((TimelineBloc b) => b.symptoms);
    final query = context.select((TimelineBloc b) => b.query);
    final searching = query.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filters lead so the chips never move when the strip comes and goes.
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.md),
          // One row that scrolls sideways: wrapped, the seven filters took three rows before any record showed.
          child: ChipGroup.single(
            scroll: true,
            bleed: true,
            semanticsLabel: 'timeline.show'.tr(),
            options: [
              for (final f in options) ChipOption(f.name, label: f.label),
            ],
            value: filter.name,
            onChanged: (v) {
              if (v != null) bloc.setFilter(TimelineFilter.values.byName(v));
            },
          ),
        ),
        // The strip counts symptom notes, so it only shows where those are on the list.
        if (!searching &&
            (filter == TimelineFilter.all || filter == TimelineFilter.symptoms))
          RecentStrip(symptoms: symptoms),
        if (groupsEmpty && searching)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xxxl),
            child: Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Txt(
                    'timeline.search_none'.tr(
                      namedArgs: {'query': query.trim()},
                    ),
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
          )
        else if (groupsEmpty && filter != TimelineFilter.all)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xxxl),
            child: Txt(
              emptyFilterText[filter] ?? '',
              variant: TxtVariant.secondary,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

/// One sliver item per week group (lazily built). A tapped Overview week bar scrolls to its group.
class _GroupsSliver extends StatefulWidget {
  const _GroupsSliver({required this.scroll});
  final ScrollController scroll;

  @override
  State<_GroupsSliver> createState() => _GroupsSliverState();
}

class _GroupsSliverState extends State<_GroupsSliver> {
  final Map<String, GlobalKey> _keys = {};
  late final TimelineBloc _bloc = context.read<TimelineBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_maybeFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFocus());
  }

  @override
  void dispose() {
    _bloc.removeListener(_maybeFocus);
    super.dispose();
  }

  /// The tapped bar is a rolling 7 days; the list groups by calendar week (Monday). Aim at the oldest week group
  /// that starts inside the range, else the group the range's first day falls in. No match: drop the request.
  String? _target(FocusWeek w, List<FeedGroup> groups) {
    final lo = 'w:${w.from}', hi = 'w:${w.to}';
    for (final g in groups.reversed) {
      if (g.key.compareTo(lo) >= 0 && g.key.compareTo(hi) <= 0) return g.key;
    }
    final monday = 'w:${mondayOf(w.from)}';
    return groups.any((g) => g.key == monday) ? monday : null;
  }

  bool _busy = false;

  void _maybeFocus() {
    final w = _bloc.focusWeek;
    if (w == null || _busy || _bloc.mode != TimelineMode.list) return;
    final target = _target(w, _bloc.groups);
    if (target == null) {
      _bloc.setFocusWeek(null);
      return;
    }
    _busy = true;
    _seek(target, 0);
  }

  // The group may not be built yet (the list is lazy): step down a screen at a time until it is, then align it.
  void _seek(String key, int tries) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _keys[key]?.currentContext;
      final c = widget.scroll;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx);
        if (c.hasClients) {
          c.jumpTo((c.offset - ZSpace.md).clamp(0, c.position.maxScrollExtent));
        }
        _done();
      } else if (c.hasClients &&
          tries < 40 &&
          c.offset < c.position.maxScrollExtent) {
        c.jumpTo(
          (c.offset + c.position.viewportDimension).clamp(
            0,
            c.position.maxScrollExtent,
          ),
        );
        _seek(key, tries + 1);
      } else {
        _done();
      }
    });
  }

  void _done() {
    _busy = false;
    _bloc.setFocusWeek(null);
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.select((TimelineBloc b) => b.groups);
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (context, i) {
        final g = groups[i];
        return _GroupBlock(
          key: _keys.putIfAbsent(g.key, GlobalKey.new),
          group: g,
          first: i == 0,
        );
      },
    );
  }
}

class _GroupBlock extends StatelessWidget {
  const _GroupBlock({super.key, required this.group, required this.first});
  final FeedGroup group;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final g = group;
    final notes = g.key.startsWith('w:')
        ? g.items.whereType<SymptomItem>().length
        : 0;
    // Week header: quieter than the card titles it groups. 32 above (24 under the filters for the first), 8 below,
    // 12 between cards.
    return Padding(
      padding: EdgeInsets.only(top: first ? ZSpace.xl : ZSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.sm),
            child: Row(
              children: [
                Flexible(
                  flex: 3,
                  child: Txt(
                    g.label,
                    variant: TxtVariant.section,
                    header: true,
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                // Hairline rule runs out from the label so each week reads as its own block.
                Expanded(
                  child: SizedBox(
                    height: 1,
                    child: ColoredBox(color: ZColors.hairline),
                  ),
                ),
                if (notes > 0) ...[
                  const SizedBox(width: ZSpace.sm),
                  Txt(
                    notesLabel(notes),
                    variant: TxtVariant.caption,
                    maxScale: 1.4,
                  ),
                ],
              ],
            ),
          ),
          for (var j = 0; j < g.items.length; j++) ...[
            if (j > 0) const SizedBox(height: ZSpace.sm),
            FadeIn(
              key: ValueKey(g.items[j].key),
              index: first ? j : 0,
              child: EntryCard(
                item: g.items[j],
                onPressed: () => openTimelineItem(context, g.items[j]),
              ),
            ),
          ],
        ],
      ),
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
          Row(
            children: [
              Expanded(
                child: Button(
                  variant: ButtonVariant.secondary,
                  icon: 'droplet',
                  label: 'timeline.add_bleeding'.tr(),
                  onPressed: () => bloc.openBleeding(),
                ),
              ),
              if (toolOn) ...[
                const SizedBox(width: ZSpace.xs),
                Expanded(
                  child: Button(
                    variant: ButtonVariant.secondary,
                    icon: 'calendar',
                    label: 'timeline.period_tracker'.tr(),
                    onPressed: () => openPeriodTracker(context),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: ZSpace.lg),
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
                        decoration: BoxDecoration(
                          color: ZColors.accent,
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
      onAddNote: (d) {
        bloc.closeDay();
        later(
          () =>
              context.read<CaptureBloc>().openCapture(CaptureOptions(date: d)),
        );
      },
      onLogBleeding: (d) {
        bloc.closeDay();
        later(() => bloc.openBleeding(d));
      },
    );
  }
}

/// Bleeding is logged on the log page (components/log/log_sheet.dart, 18 Dec 2026), like everything else about a
/// day. When Records asks to add bleeding for a day, that page opens for the day; this screen has no bleeding
/// sheet of its own any more.
class _BleedingHost extends StatelessWidget {
  const _BleedingHost();

  @override
  Widget build(BuildContext context) {
    final forDate = context.select((TimelineBloc b) => b.bleedingFor);
    if (forDate != null) {
      final bloc = context.read<TimelineBloc>();
      final capture = context.read<CaptureBloc>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (bloc.bleedingFor == null) return;
        bloc.closeBleeding();
        capture.openCapture(
          CaptureOptions(
            date: forDate.isEmpty ? null : forDate,
            mode: CaptureMode.type,
          ),
        );
      });
    }
    return const SizedBox.shrink();
  }
}
