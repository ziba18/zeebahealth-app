// Port of rn_legacy/components/zeeba/records/RecordDateField.tsx.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

enum _Mode { exact, around, ongoing }

/// Record date (medicine started/stopped, appointment date, health-history "when").
///
/// NOTHING is pre-selected: Sam first chooses "Exact day" or "Around" (optionally a third "ongoing" chip such as
/// "Still using"), and no date exists until she picks one.
///  - Exact day → a year row (jump) + the kit DayChooser. `allowFuture` lifts the "no future days" limit
///    (appointments).
///  - Around → a year row, then optional month chips. Year only = precision 'year' ("Around 2019"); with a
///    month = 'month' ("Around April 2019").
/// No native picker anywhere — chips and the kit month grid only.
///
/// The line over the chips is ONE pill to tap in every state (the date, or what is still needed): the day
/// pill of the log pages. It is black while what it opens is showing.
class RecordDateField extends StatefulWidget {
  const RecordDateField({
    super.key,
    required this.label,
    required this.value,
    required this.precision,
    required this.onChanged,
    this.optional = false,
    this.allowFuture = false,
    this.ongoingLabel,
    this.initiallyOngoing = false,
    this.min,
  });

  final String label;

  /// 'YYYY-MM-DD' or '' (not set).
  final String value;
  final DatePrecision precision;
  final void Function(String value, DatePrecision precision) onChanged;
  final bool optional;
  final bool allowFuture;

  /// Adds a third chip (e.g. "Still using") meaning "no date": value ''.
  final String? ongoingLabel;

  /// Existing record whose empty value means ongoing → that chip starts selected.
  final bool initiallyOngoing;

  /// Earliest allowed exact day (e.g. stopped ≥ started).
  final String? min;

  @override
  State<RecordDateField> createState() => _RecordDateFieldState();
}

class _RecordDateFieldState extends State<RecordDateField> {
  _Mode? _mode;

  /// What the chosen chip asks about is showing: the year row and day grid ("Exact day"), or the year and
  /// month ("Around"). The days close once she picks a day (the date is written in the pill over the chips);
  /// a tap on the pill, or on the chosen chip again, opens and closes them.
  bool _open = false;

  /// The exact day she had when she left "Exact day", and the approximate date she had when she left
  /// "Around": going back to either brings its date back. Before 19 Dec 2026 it was thrown away ("Around",
  /// then "Exact day", and the day was gone), and the form then asked "Leave without saving?" about a date
  /// she had only looked at (a tester).
  String? _keptExact;
  ({String value, DatePrecision precision})? _keptAround;

  /// The exact day that was showing when [_keptAround] was kept. While that day is still the one set, going
  /// to "Around" brings back what she had there; a different day means she chose a new one, and "Around"
  /// then starts from its month.
  String? _aroundFor;

  /// Year Sam jumped to in exact mode (the day grid then opens on it).
  ({int y, int m0})? _jump;

  /// What a chip opens: the days, or the year and the months. A key each, so that neither takes over the
  /// other's row of years (and where it had scrolled to) when she goes from one chip to the other.
  final _daysKey = GlobalKey();
  final _aroundKey = GlobalKey();

  /// Brings what just opened into view, only as far as needed. On a form the days opened under the pinned
  /// button, where nothing seemed to have happened (a tester, 19 Dec 2026). The field's own first line
  /// never leaves the page: on a short phone the date pill and its chips stay in sight and the last rows of
  /// days are a short scroll away.
  void _showPanel() {
    final still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = _daysKey.currentContext ?? _aroundKey.currentContext;
      final box = at?.findRenderObject();
      if (!mounted || at == null || box is! RenderBox || !box.attached) return;
      final position = Scrollable.maybeOf(at)?.position;
      if (position == null) return;
      final media = MediaQuery.of(context);
      final field = context.findRenderObject();
      if (field is! RenderBox || !field.attached) return;
      final top = field.localToGlobal(Offset.zero).dy;
      final bottom = box.localToGlobal(Offset.zero).dy + box.size.height;
      // Room for the pinned button under it, and for the page's bar over it.
      final lowest =
          media.size.height -
          media.viewInsets.bottom -
          media.padding.bottom -
          96;
      final highest = media.padding.top + 88;
      final by = math.min(bottom - lowest, top - highest);
      if (by <= 0) return;
      final to = (position.pixels + by)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if (still) {
        position.jumpTo(to);
      } else {
        position.animateTo(to, duration: ZMotion.base, curve: Curves.easeOut);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final w = widget;
    if (w.value.isNotEmpty) {
      _mode = w.precision == 'exact' ? _Mode.exact : _Mode.around;
    } else {
      _mode = w.ongoingLabel != null && w.initiallyOngoing
          ? _Mode.ongoing
          : null;
    }
  }

  void _choose(_Mode next) {
    if (next == _mode) {
      if (next != _Mode.ongoing) {
        setState(() => _open = !_open);
        if (_open) _showPanel();
      }
      return;
    }
    final w = widget;
    final v = w.value.isNotEmpty ? parseKey(w.value) : null;
    // An approximate date she is leaving for "Exact day": the days open on its month, not on today's
    // ("Around March 2020" opened September 2026: a tester, 19 Dec 2026).
    final fromAround =
        _mode == _Mode.around && w.precision != 'exact' && v != null ? v : null;
    // What she is leaving is kept, so that coming back to it brings it back.
    if (w.value.isNotEmpty) {
      if (_mode == _Mode.exact && w.precision == 'exact') {
        _keptExact = w.value;
      } else if (_mode == _Mode.around && w.precision != 'exact') {
        _keptAround = (value: w.value, precision: w.precision);
        _aroundFor = _keptExact;
      }
    }
    final backExact = next == _Mode.exact ? _keptExact : null;
    setState(() {
      _jump = next == _Mode.exact && backExact == null && fromAround != null
          ? (y: fromAround.y, m0: fromAround.m0)
          : null;
      _mode = next;
      // A day that comes back is shown in the pill, closed. Otherwise the chip opens what it asks about.
      _open =
          next == _Mode.around || (next == _Mode.exact && backExact == null);
    });
    if (_open) _showPanel();
    if (next == _Mode.ongoing) {
      w.onChanged('', 'exact');
    } else if (next == _Mode.around) {
      final kept = _keptAround;
      if (kept != null && (w.value.isEmpty || w.value == _aroundFor)) {
        // What she had under "Around" before, while nothing new was chosen since.
        w.onChanged(kept.value, kept.precision);
      } else if (w.value.isNotEmpty && w.precision == 'exact' && v != null) {
        // Keep the month/year Sam already gave as an exact day.
        w.onChanged(toKey(v.y, v.m0, 1), 'month');
      } else if (w.value.isEmpty) {
        w.onChanged('', 'month');
      }
    } else {
      if (backExact != null) {
        w.onChanged(backExact, 'exact');
      } else if (w.precision != 'exact' || w.value.isEmpty) {
        // An approximate date has no day: start again.
        w.onChanged('', 'exact');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final today = todayKey();
    final todayParts = parseKey(today);
    final thisYear = todayParts.y;
    final maxKey = w.allowFuture ? addDays(today, 365 * 3) : today;
    final maxParts = parseKey(maxKey);
    final maxYear = maxParts.y;
    final years = [for (var y = maxYear; y >= thisYear - 70; y--) y];
    final v = w.value.isNotEmpty ? parseKey(w.value) : null;

    final shown = w.value.isNotEmpty
        ? formatRecordDate(w.value, w.precision)
        : '';
    final status = shown.isNotEmpty
        ? shown
        : _mode == _Mode.ongoing && w.ongoingLabel != null
        ? w.ongoingLabel!
        : _mode == _Mode.around
        ? 'records.choose_year'.tr()
        : _mode == _Mode.exact
        ? 'records.choose_day'.tr()
        : 'records.not_set'.tr();

    // ---- Around: year + optional month ----
    final aroundYear = _mode == _Mode.around && v != null ? v.y : null;
    final aroundMonth =
        _mode == _Mode.around && v != null && w.precision == 'month'
        ? v.m0
        : null;
    bool monthDisabled(int? y, int m0) =>
        y == null ||
        (!w.allowFuture &&
            (y > thisYear || (y == thisYear && m0 > todayParts.m0)));

    void pickAroundYear(int y) {
      if (aroundYear == y) return;
      final m0 = aroundMonth;
      if (m0 != null && !monthDisabled(y, m0)) {
        w.onChanged(toKey(y, m0, 1), 'month');
      } else {
        w.onChanged(toKey(y, 0, 1), 'year');
      }
    }

    void pickAroundMonth(int m0) {
      if (aroundYear == null) return;
      if (aroundMonth == m0) {
        w.onChanged(toKey(aroundYear, 0, 1), 'year'); // re-tap clears the month
      } else {
        w.onChanged(toKey(aroundYear, m0, 1), 'month');
      }
    }

    // ---- Exact: year jump + day grid ----
    // Some forms have an earliest day (a treatment cannot stop before it started). The years before it are
    // left out: every day in them was greyed out, without a word why (a tester, 19 Dec 2026).
    final minParts = (w.min ?? '').isNotEmpty ? parseKey(w.min!) : null;
    // The month the days open on is never one before the earliest day or after the last one.
    ({int y, int m0})? within(({int y, int m0})? to) {
      if (to == null) return null;
      if (minParts != null &&
          (to.y < minParts.y || (to.y == minParts.y && to.m0 < minParts.m0))) {
        return (y: minParts.y, m0: minParts.m0);
      }
      if (to.y > maxYear || (to.y == maxYear && to.m0 > maxParts.m0)) {
        return (y: maxYear, m0: maxParts.m0);
      }
      return to;
    }

    final jump = within(_jump);
    final exactYearSelected = jump != null
        ? jump.y
        : (_mode == _Mode.exact && v != null ? v.y : null);
    final fromMin = minParts == null
        ? years
        : [
            for (final y in years)
              if (y >= minParts.y) y,
          ];
    final exactYears = fromMin.isEmpty ? years : fromMin;
    void jumpTo(int y) {
      final m0 = jump?.m0 ?? v?.m0 ?? todayParts.m0;
      final capped = y == maxYear ? math.min(m0, maxParts.m0) : m0;
      final month = minParts != null && y == minParts.y
          ? math.max(capped, minParts.m0)
          : capped;
      setState(() => _jump = (y: y, m0: month));
    }

    // While Sam has jumped away from her chosen day's month, open the grid on the jumped month.
    final jumpedAway =
        jump != null && !(v != null && v.y == jump.y && v.m0 == jump.m0);

    // Inside a grey card the panel is plain white, as the white blocks of the log pages are.
    final onGrey = OnGrey.of(context);
    final panel = BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(onGrey ? 14 : ZRadii.card),
      border: onGrey ? null : Border.all(color: ZColors.hairline),
    );
    // The line over the chips is one pill to tap in every state: the date, or what is still needed. Until
    // 19 Dec 2026 it was a pill for an exact day, plain words for an approximate one and grey words for
    // none: three looks of one thing under her finger (a tester). A tap opens what the chosen chip asks
    // about (the days, or the year and month) or closes it; before a chip is chosen it opens the days. On
    // "Still using" it is not a button: a tap on it chose "Exact day" for her, which changed her answer
    // without a word (a tester, 19 Dec 2026).
    final hasWords = shown.isNotEmpty || _mode == _Mode.ongoing;
    final picking = _open && (_mode == _Mode.exact || _mode == _Mode.around);
    final ongoing = _mode == _Mode.ongoing;
    void tapPill() {
      if (_mode == _Mode.exact || _mode == _Mode.around) {
        setState(() => _open = !_open);
        if (_open) _showPanel();
      } else {
        _choose(_Mode.exact);
      }
    }

    final pillHint = _mode == _Mode.around
        ? 'records.change_around'
        : (shown.isNotEmpty ? 'records.change_day' : 'records.open_days');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(
          label: w.label,
          optional: w.optional,
          margin: EdgeInsets.zero,
        ),
        const SizedBox(height: ZSpace.xs),
        // Always exactly one line, 37 high, so picking a chip never pushes the controls below it down.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PressSpring(
            key: const ValueKey('record-date-pill'),
            onPressed: ongoing ? null : tapPill,
            button: !ongoing,
            scale: false,
            liveRegion: true,
            semanticsLabel: '${w.label}: $status',
            semanticsHint: ongoing ? null : pillHint.tr(),
            builder: (context, pressed, child) => DecoratedBox(
              decoration: BoxDecoration(
                color: picking
                    ? ZColors.ink
                    : (pressed ? ZColors.hairline : ZColors.surface),
                borderRadius: BorderRadius.circular(ZRadii.pill),
                border: onGrey || picking
                    ? null
                    : Border.all(color: ZColors.hairline),
              ),
              child: child,
            ),
            child: Padding(
              // 37 high with its one line of words: the day pill of the log pages.
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZIcon(
                    'calendar',
                    size: 16,
                    color: picking ? ZColors.onAccent : ZColors.ink2,
                  ),
                  const SizedBox(width: ZSpace.xs),
                  Flexible(
                    child: Txt(
                      status,
                      maxLines: 1,
                      maxScale: 1.3,
                      overflow: TextOverflow.ellipsis,
                      style: ZFont.medium.copyWith(
                        fontSize: 16,
                        height: 21 / 16,
                        // Grey words while there is no date yet, as an empty box's hint is.
                        color: picking
                            ? ZColors.onAccent
                            : (hasWords ? ZColors.ink : ZColors.ink2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ZSpace.xs + ZSpace.xxs),
        Semantics(
          container: true,
          label: 'records.how_exact'.tr(namedArgs: {'label': w.label}),
          child: Wrap(
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [
              if (w.ongoingLabel != null)
                ZChip(
                  label: w.ongoingLabel!,
                  selected: _mode == _Mode.ongoing,
                  role: ChipRole.radio,
                  onPressed: () => _choose(_Mode.ongoing),
                ),
              ZChip(
                label: 'records.exact_day'.tr(),
                selected: _mode == _Mode.exact,
                role: ChipRole.radio,
                onPressed: () => _choose(_Mode.exact),
              ),
              ZChip(
                label: 'records.around'.tr(),
                selected: _mode == _Mode.around,
                role: ChipRole.radio,
                onPressed: () => _choose(_Mode.around),
              ),
            ],
          ),
        ),
        if (_mode == _Mode.around && _open) ...[
          const SizedBox(height: ZSpace.xs * 2),
          Container(
            key: _aroundKey,
            padding: const EdgeInsets.all(ZSpace.md),
            decoration: panel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt('records.year'.tr(), variant: TxtVariant.caption),
                const SizedBox(height: ZSpace.xs),
                _YearRow(
                  years: exactYears,
                  selected: aroundYear,
                  focus: thisYear,
                  onPick: pickAroundYear,
                  label: 'records.label_year'.tr(namedArgs: {'label': w.label}),
                ),
                const SizedBox(height: ZSpace.sm + ZSpace.xs),
                Txt('records.month_if'.tr(), variant: TxtVariant.caption),
                const SizedBox(height: ZSpace.xs),
                Wrap(
                  spacing: ZSpace.xs,
                  runSpacing: ZSpace.xs,
                  children: [
                    for (var m0 = 0; m0 < 12; m0++)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 64),
                        child: ZChip(
                          label: monthNames[m0].substring(0, 3),
                          selected: aroundMonth == m0,
                          disabled: monthDisabled(aroundYear, m0),
                          role: ChipRole.radio,
                          onPressed: () => pickAroundMonth(m0),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (_mode == _Mode.exact && _open) ...[
          const SizedBox(height: ZSpace.xs * 2),
          Container(
            key: _daysKey,
            padding: const EdgeInsets.all(ZSpace.md),
            decoration: panel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // With one year to choose from (a treatment started this year) there is nowhere to jump to.
                if (exactYears.length > 1) ...[
                  Txt('records.jump_year'.tr(), variant: TxtVariant.caption),
                  const SizedBox(height: ZSpace.xs),
                  _YearRow(
                    years: exactYears,
                    selected: exactYearSelected,
                    focus: thisYear,
                    onPick: jumpTo,
                    label: 'records.label_year'.tr(
                      namedArgs: {'label': w.label},
                    ),
                  ),
                  const SizedBox(height: ZSpace.xs + ZSpace.xs),
                ],
                DayChooser(
                  key: ValueKey(
                    jump != null ? '${jump.y}-${jump.m0}' : 'start',
                  ),
                  value: jumpedAway ? '' : w.value,
                  month: jump != null ? toKey(jump.y, jump.m0, 1) : today,
                  max: maxKey,
                  min: w.min,
                  onChanged: (k) {
                    setState(() {
                      _jump = null;
                      _open = false;
                    });
                    w.onChanged(k, 'exact');
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Horizontal year chips. The selected year (or `focus` — this year — when none is chosen) is scrolled to the
/// centre on open and whenever the selection changes, so "2019" isn't hidden behind 2026–2022.
class _YearRow extends StatefulWidget {
  const _YearRow({
    required this.years,
    required this.selected,
    required this.focus,
    required this.onPick,
    required this.label,
  });
  final List<int> years;
  final int? selected;
  final int focus;
  final ValueChanged<int> onPick;
  final String label;

  @override
  State<_YearRow> createState() => _YearRowState();
}

class _YearRowState extends State<_YearRow> {
  final _scroll = ScrollController();
  final _content = GlobalKey();
  final Map<int, GlobalKey> _keys = {};

  int get _target => widget.selected ?? widget.focus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centre(false));
  }

  @override
  void didUpdateWidget(_YearRow old) {
    super.didUpdateWidget(old);
    if ((old.selected ?? old.focus) != _target) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _centre(true));
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Measured by hand (not Scrollable.ensureVisible), so only this row scrolls, never the page around it.
  void _centre(bool animated) {
    if (!mounted || !_scroll.hasClients) return;
    final chip =
        _keys[_target]?.currentContext?.findRenderObject() as RenderBox?;
    final content = _content.currentContext?.findRenderObject() as RenderBox?;
    if (chip == null || content == null || !chip.attached) return;
    final x0 = chip.localToGlobal(Offset.zero, ancestor: content).dx;
    final viewW = _scroll.position.viewportDimension;
    final x = (x0 - (viewW - chip.size.width) / 2).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (animated && !MediaQuery.disableAnimationsOf(context)) {
      _scroll.animateTo(x, duration: ZMotion.base, curve: Curves.easeOut);
    } else {
      _scroll.jumpTo(x);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: widget.label,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Padding(
          key: _content,
          padding: const EdgeInsets.only(right: ZSpace.md),
          child: Row(
            children: [
              for (var i = 0; i < widget.years.length; i++) ...[
                if (i > 0) const SizedBox(width: ZSpace.xs),
                KeyedSubtree(
                  key: _keys.putIfAbsent(widget.years[i], GlobalKey.new),
                  child: ZChip(
                    label: '${widget.years[i]}',
                    selected: widget.selected == widget.years[i],
                    role: ChipRole.radio,
                    onPressed: () => widget.onPick(widget.years[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
