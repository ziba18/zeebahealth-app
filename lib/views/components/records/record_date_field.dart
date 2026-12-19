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

  /// Exact mode: the year row and day grid are showing. They close once she picks a day (the date is written
  /// above the chips); tapping "Exact day" again opens them to change it.
  bool _open = false;

  /// Year Sam jumped to in exact mode (the day grid then opens on it).
  ({int y, int m0})? _jump;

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
      if (next == _Mode.exact) setState(() => _open = !_open);
      return;
    }
    final w = widget;
    final v = w.value.isNotEmpty ? parseKey(w.value) : null;
    setState(() {
      _jump = null;
      _mode = next;
      _open = next == _Mode.exact;
    });
    if (next == _Mode.ongoing) {
      w.onChanged('', 'exact');
    } else if (next == _Mode.around) {
      // Keep the month/year Sam already gave as an exact day; otherwise nothing yet.
      if (w.value.isNotEmpty && w.precision == 'exact' && v != null) {
        w.onChanged(toKey(v.y, v.m0, 1), 'month');
      } else if (w.value.isEmpty) {
        w.onChanged('', 'month');
      }
    } else {
      // An approximate date has no day: start again.
      if (w.precision != 'exact' || w.value.isEmpty) w.onChanged('', 'exact');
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
    final jump = _jump;
    final exactYearSelected = jump != null
        ? jump.y
        : (_mode == _Mode.exact && v != null ? v.y : null);
    void jumpTo(int y) {
      final m0 = jump?.m0 ?? v?.m0 ?? todayParts.m0;
      final capped = y == maxYear ? math.min(m0, maxParts.m0) : m0;
      setState(() => _jump = (y: y, m0: capped));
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
    // An exact day that is chosen is a pill to tap: it opens the days again (before 19 Dec 2026 the date was
    // plain text, and the way back to the days was a second tap on "Exact day").
    final canReopen = _mode == _Mode.exact && w.value.isNotEmpty;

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
        // Always exactly one line (the chosen date, or what's still needed), so picking a chip never pushes the
        // controls below it down.
        if (canReopen)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PressSpring(
              key: const ValueKey('record-date-pill'),
              onPressed: () => setState(() => _open = !_open),
              scale: false,
              semanticsLabel: '${w.label}: $status',
              semanticsHint: 'records.change_day'.tr(),
              builder: (context, pressed, child) => DecoratedBox(
                decoration: BoxDecoration(
                  color: _open
                      ? ZColors.ink
                      : (pressed ? ZColors.hairline : ZColors.surface),
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                  border: onGrey || _open
                      ? null
                      : Border.all(color: ZColors.hairline),
                ),
                child: child,
              ),
              child: Padding(
                // 37 high with its one line of words: the day pill of the log pages.
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ZIcon(
                      'calendar',
                      size: 16,
                      color: _open ? ZColors.onAccent : ZColors.ink2,
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Flexible(
                      child: Txt(
                        status,
                        maxLines: 1,
                        maxScale: 1.3,
                        style: ZFont.medium.copyWith(
                          fontSize: 16,
                          height: 21 / 16,
                          color: _open ? ZColors.onAccent : ZColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          // The room the pill takes (37 high), so the chips under this line stay where they are when it
          // turns into the pill, or back ("Around" after an exact day: they jumped up by 11 points; a
          // tester, 19 Dec 2026).
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 37),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                liveRegion: true,
                child: Txt(
                  status,
                  color: shown.isNotEmpty || _mode == _Mode.ongoing
                      ? ZColors.ink
                      : ZColors.ink2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
        if (_mode == _Mode.around) ...[
          const SizedBox(height: ZSpace.xs * 2),
          Container(
            padding: const EdgeInsets.all(ZSpace.md),
            decoration: panel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt('records.year'.tr(), variant: TxtVariant.caption),
                const SizedBox(height: ZSpace.xs),
                _YearRow(
                  years: years,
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
        if (_mode == _Mode.exact && (_open || w.value.isEmpty)) ...[
          const SizedBox(height: ZSpace.xs * 2),
          Container(
            padding: const EdgeInsets.all(ZSpace.md),
            decoration: panel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt('records.jump_year'.tr(), variant: TxtVariant.caption),
                const SizedBox(height: ZSpace.xs),
                _YearRow(
                  years: years,
                  selected: exactYearSelected,
                  focus: thisYear,
                  onPick: jumpTo,
                  label: 'records.label_year'.tr(namedArgs: {'label': w.label}),
                ),
                const SizedBox(height: ZSpace.xs + ZSpace.xs),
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
