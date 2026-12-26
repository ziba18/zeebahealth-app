// Records tab: ONE list of everything she saved, newest first, and the calendar behind the button in the header.
//
// The list is a copy of ChatGPT's own list of chats (the owner, 18 Dec 2026: "in the records, it's too many
// scattered long list. I want to have a feel, like a chat history from ChatGPT", and later that evening, of a
// first version that had a label for each stretch of time and a time and a pain number at the end of each row:
// "copied exactly like ChatGPT's UI for showing the text … exactly copy paste"). So: a grey search box, ONE small
// label, then one plain line per entry, newest first. The measurements and what a row may hold are in
// components/timeline/history_row.dart. No cards, no row of filter chips, no day page with a section per kind,
// no label per week or month. A kind of entry is found by typing its name in the search box ("appointment",
// "bleeding"), a day by typing it ("24 Sep") or from the calendar. State in TimelineBloc.
//
// WHEN a row happened is not written on it (her instruction, above). The small bar that appears at the top of
// the page once the list has scrolled names the stretch of time of the row under it: "Today", "Previous 7
// days", "August", "March 2020" (the Photos app names the days on screen in its bar the same way). The
// stretches are the bloc's groups, which the list no longer draws labels for.
//
// The calendar is the month and its key. Its row of five "show" chips (All, Bleeding, Pain, Notes, Cycle; 9 Dec
// 2026) and its outlined "Period tracker" button are gone (19 Dec 2026: a test agent found the page busy, and
// none of the apps this one copies has a filter on its calendar). The tracker is a quiet row under the key.
// `TimelineBloc.calendarLayers` / `setCalendarShow` are still there, used by no page.
//
// RN's timeline/_layout.tsx "always comes back to the list" (pop to the list on a tab re-tap, on a tab switch,
// and drop details when the tab loses focus) is covered by the tab shell: every tab press resets that tab's
// stack to its root (MainShell `goBranch(initialLocation: true)`), and other tabs reach Evidence details with
// `context.go`/`push` on full paths, so a stale or deleted note can't reopen from the tab bar.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart'
    show RenderSliverMultiBoxAdaptor, SliverMultiBoxAdaptorParentData;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/timeline_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart' as web;
import '../../components/kit/kit.dart';
import '../../components/timeline/day_sheet.dart';
import '../../components/timeline/history_row.dart';
import '../../components/timeline/month_calendar.dart';
import '../../components/timeline/search_field.dart';
import '../../components/timeline/timeline_nav.dart';
import '../shell/tab_arrivals.dart';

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
void openTimelineItem(
  BuildContext context,
  ListItem item, {
  String from = 'Records',
}) {
  switch (item) {
    case SymptomItem(:final rec):
      openEntry(context, rec.id, from: from);
    case BleedingItem(:final rec):
      openLogDay(context, rec.data.date);
    case BleedingRunItem(:final start):
      openPeriod(context, start, from: from);
    case AppointmentItem(:final rec):
      openRecord(context, 'appointments', rec.id, from: from);
    case MedicineItem(:final rec):
      openRecord(context, 'medicines', rec.id, from: from);
    case HistoryItem(:final rec):
      openRecord(context, 'history', rec.id, from: from);
  }
}

class _TimelineView extends StatefulWidget {
  const _TimelineView();

  @override
  State<_TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<_TimelineView> {
  final _scroll = ScrollController();

  /// The list's own render object is found through this, to see which row is under the small bar.
  final _listKey = GlobalKey();

  /// What the small bar says: the stretch of time of the row under it, or null for the page's own title.
  final _barTitle = ValueNotifier<String?>(null);
  bool _naming = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    tabArrivals.addListener(_onArrived);
  }

  @override
  void dispose() {
    tabArrivals.removeListener(_onArrived);
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _barTitle.dispose();
    super.dispose();
  }

  /// She has come to Records from another tab: the list, from the top (shell/tab_arrivals.dart).
  void _onArrived() {
    if (tabArrivals.tab != recordsTab || !mounted) return;
    context.read<TimelineBloc>().startAfresh();
    if (_scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  /// Once the frame that follows a scroll is laid out, name the row under the bar.
  void _onScroll() {
    if (_naming) return;
    _naming = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _naming = false;
      if (mounted) _nameTopRow();
    });
  }

  void _nameTopRow() {
    String? label;
    final list = _listKey.currentContext?.findRenderObject();
    final page = context.findRenderObject();
    // Everything is measured inside this page. Under another page (a saved entry, the period tracker) this one
    // is not laid out, and asking where it sits on the screen fails: 19 tests showed that on 19 Dec 2026.
    if (list is RenderSliverMultiBoxAdaptor &&
        page is RenderBox &&
        page.hasSize) {
      // The bar's bottom edge, from the top of the page: the status bar, then the bar itself.
      final edge = MediaQuery.paddingOf(context).top + 44;
      for (var row = list.firstChild; row != null; row = list.childAfter(row)) {
        if (!row.hasSize) continue;
        final top = row.localToGlobal(Offset.zero, ancestor: page).dy;
        if (top + row.size.height <= edge) continue;
        // The first row that shows under the bar. Row 0 is the list's own label: the page's title stays.
        final at = (row.parentData! as SliverMultiBoxAdaptorParentData).index;
        if (at != null && at > 0) label = _stretchOf(at - 1);
        break;
      }
    }
    if (label != _barTitle.value) _barTitle.value = label;
  }

  /// The name of the stretch of time the [n]th entry of the list is in.
  String? _stretchOf(int n) {
    var left = n;
    for (final g in context.read<TimelineBloc>().groups) {
      if (left < g.items.length) return g.label;
      left -= g.items.length;
    }
    return null;
  }

  /// After closing the day sheet, wait for it to fade before navigating / opening another sheet.
  void _later(VoidCallback fn) => Future<void>.delayed(afterSheet, () {
    if (mounted) fn();
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final mode = context.select((TimelineBloc b) => b.mode);
    // What is listed may have changed (a search, the calendar, a new entry): name the row under the bar again.
    _onScroll();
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
      slivers.addAll([
        const SliverToBoxAdapter(child: _NoMatch()),
        _RowsSliver(listKey: _listKey),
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
      barTitle: _barTitle,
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
        // Straight to the log: until 26 Dec 2026 it went to Today, where she had to look for the same button.
        BigPill(
          label: 'timeline.go_today'.tr(),
          onPressed: () => context.read<CaptureBloc>().openCapture(
            const CaptureOptions(mode: CaptureMode.type),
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

/// The list: one label, then one row per entry, newest first (rows are built as they scroll into view). No
/// label for each stretch of time: ChatGPT's list of chats has one label ("Recents") over all of it.
class _RowsSliver extends StatelessWidget {
  const _RowsSliver({required this.listKey});

  /// On the list itself, so the page can see which row is under its small bar.
  final GlobalKey listKey;

  @override
  Widget build(BuildContext context) {
    // The bloc's groups are in order, newest first (anything dated after today leads): the rows are those
    // groups end to end.
    final groups = context.select((TimelineBloc b) => b.groups);
    final query = context.select((TimelineBloc b) => b.query);
    final items = [for (final g in groups) ...g.items];
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverList.builder(
      key: listKey,
      itemCount: items.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return HistoryLabel('timeline.newest_first'.tr());
        final item = items[i - 1];
        return HistoryRow(
          key: ValueKey(item.key),
          item: item,
          search: query,
          onPressed: () => openTimelineItem(context, item),
        );
      },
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
      padding: const EdgeInsets.only(top: ZSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Adding is the + in the bar, or a tap on a day (18 Dec 2026).
          MonthCalendar(
            year: y,
            month0: m0,
            marks: marks,
            onPrev: () => bloc.shiftMonth(-1),
            onNext: () => bloc.shiftMonth(1),
            onDayPressed: bloc.openDay,
            // Six rows whatever the month, and the line under them always there (two lines' room): the
            // key and the row under it stay put from month to month. (19 Dec 2026, a tester: they jumped
            // when a month had nothing to sum up.)
            sixWeeks: true,
          ),
          const SizedBox(height: ZSpace.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Txt(
                summary.isEmpty ? 'timeline.month_nothing'.tr() : summary,
                variant: TxtVariant.secondary,
                color: ZColors.ink2,
              ),
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          // The key is drawn with the calendar's own colours: one line of swatches, each with its word.
          Semantics(
            label: 'timeline.key_a11y'.tr(),
            excludeSemantics: true,
            container: true,
            child: Wrap(
              spacing: ZSpace.md,
              runSpacing: ZSpace.xs,
              children: [
                _KeyItem(
                  swatch: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 3,
                    children: [
                      for (final v in const [2, 5, 7, 10])
                        _Swatch(color: painColor(v), width: 12),
                    ],
                  ),
                  label: 'timeline.key_pain'.tr(),
                ),
                _KeyItem(
                  swatch: _Swatch(color: ZColors.clay, width: 24),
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
                    // The colour the calendar itself draws a note in.
                    decoration: BoxDecoration(
                      color: ZColors.data,
                      shape: BoxShape.circle,
                    ),
                  ),
                  label: 'timeline.key_note'.tr(),
                ),
              ],
            ),
          ),
          // The period tracker, for those who use it: a quiet row, as a list of settings has.
          if (toolOn) ...[
            const SizedBox(height: ZSpace.md),
            Container(height: 1, color: ZColors.hairline),
            PlainRow(
              key: const ValueKey('records-period-tracker'),
              title: 'timeline.period_tracker'.tr(),
              last: true,
              onPressed: () => openPeriodTracker(context),
            ),
          ],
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
      onAnswers: (d) {
        bloc.closeDay();
        later(
          () => context.read<CaptureBloc>().openCapture(
            CaptureOptions(
              date: d,
              mode: CaptureMode.type,
              start: LogStart.path,
            ),
          ),
        );
      },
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
