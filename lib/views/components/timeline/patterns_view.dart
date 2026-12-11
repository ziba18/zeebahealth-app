// Overview on the Evidence tab: what the last 4 or 12 weeks of notes add up to. Counts and dates only (same
// numbers as For my doctor for the same dates); no trends, verdicts or advice. Each chart has a text equivalent
// that a screen reader reads first, and each card opens the Notes list filtered to what it counts.
// Port of rn_legacy/components/zeeba/timeline/PatternsView.tsx (+ the Tile / TileRow it uses from dash/Dash.tsx).
import 'dart:async';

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
import 'overview_charts.dart';

// Motion on this view plays ONCE, the first time Overview is seen in a session: numbers count up, bars grow.
// After that (switching to Notes and back, changing tab) everything is simply there. Numbers still glide to their
// new value when she changes the range, because that is a real change.
bool _played = false;

/// Tests reset the once-a-session motion.
@visibleForTesting
void resetPatternsMotion() => _played = false;

const _barArea = 150.0;

/// Narrowest a week column may be before its digit is dropped (digits would run together; the text above and the
/// spoken label still give the counts).
const _minDigitCol = 18.0;

String _plural(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

class PatternsView extends StatefulWidget {
  const PatternsView({super.key});

  @override
  State<PatternsView> createState() => _PatternsViewState();
}

class _PatternsViewState extends State<PatternsView> {
  // What the numbers start from: 0 the first time (they count up), their own value afterwards (no replay).
  final bool _first = !_played;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _markPlayed() {
    if (_played || _timer != null) return;
    _timer = Timer(const Duration(milliseconds: 1600), () => _played = true);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.select((TimelineBloc b) => b.patterns);
    final range = context.select((TimelineBloc b) => b.range);
    final bloc = context.read<TimelineBloc>();

    // Chips, not a second segmented control: the row above (Overview · Notes · Calendar) changes the view, this
    // only changes how far back the view looks, the same job the chips do on Notes.
    final toggle = ChipGroup.single(
      semanticsLabel: 'timeline.how_far_back'.tr(),
      options: [
        for (final r in patternsRanges)
          ChipOption(
            r.value.name,
            label: 'timeline.last_range'.tr(namedArgs: {'range': r.label}),
          ),
      ],
      value: range.name,
      onChanged: (v) {
        if (v != null) bloc.setRange(PatternsRange.values.byName(v));
      },
    );

    if (m.tooEarly) return _TooEarly(m: m);
    _markPlayed();

    final symptoms = context.select((TimelineBloc b) => b.symptoms);
    final charts = context.select((TimelineBloc b) => b.charts);
    final inRange = symptoms
        .where(
          (r) =>
              r.data.date.compareTo(m.from) >= 0 &&
              r.data.date.compareTo(m.to) <= 0,
        )
        .map((r) => r.data);
    // "Not tagged yet — “tired” appears in 3 of 10 notes" (counts.dart), said in plain words here.
    final mentions = untaggedLine(
      inRange,
      WordCue.tired,
    ).replaceFirst(RegExp(r'^Not tagged yet — '), '');
    final sleepLine = mentions.isNotEmpty
        ? 'timeline.sleep_word'.tr(namedArgs: {'mentions': mentions})
        : 'timeline.sleep_none'.tr();
    final rangeText =
        '${formatShortDate(m.from, YearMode.always)} – ${formatShortDate(m.to, YearMode.always)}';
    final first = _first;

    Widget count(num v, {Color? color}) => CountUp(
      value: v,
      from: first ? 0 : v,
      duration: const Duration(milliseconds: 800),
      variant: TxtVariant.statement,
      color: color,
    );

    final children = <Widget>[
      toggle,
      // The statement: the one sentence a doctor needs, the key numbers in the accent.
      FadeIn(
        index: 0,
        child: Semantics(
          header: true,
          container: true,
          excludeSemantics: true,
          label:
              'timeline.statement_a11y'.tr(
                namedArgs: {'n': '${m.noteDays}', 'total': '${m.totalDays}'},
              ) +
              (m.strongDays > 0
                  ? ' ${'timeline.statement_strong_a11y'.tr(namedArgs: {'n': '${m.strongDays}', 'from': '$strongFrom'})}'
                  : ''),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'timeline.statement_a'.tr()),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: count(m.noteDays, color: ZColors.accent),
                    ),
                    TextSpan(
                      text: 'timeline.statement_b'.tr(
                        namedArgs: {'total': '${m.totalDays}'},
                      ),
                      style: TextStyle(color: ZColors.accent),
                    ),
                    if (m.strongDays > 0) ...[
                      const TextSpan(text: ' '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: count(m.strongDays),
                      ),
                      TextSpan(
                        text: 'timeline.statement_c'.tr(
                          namedArgs: {'from': '$strongFrom'},
                        ),
                      ),
                    ],
                  ],
                ),
                variant: TxtVariant.statement,
              ),
              const SizedBox(height: ZSpace.xxs),
              Txt(
                '$rangeText · ${_plural(m.notes, 'note')}',
                variant: TxtVariant.caption,
              ),
            ],
          ),
        ),
      ),
      FadeIn(
        index: 1,
        child: _WeeksCard(m: m, first: first),
      ),
      FadeIn(
        index: 2,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  label: 'timeline.tile_strong'.tr(
                    namedArgs: {'from': '$strongFrom'},
                  ),
                  value: m.strongDays,
                  from: first ? 0 : m.strongDays,
                  unit: m.strongDays == 1
                      ? 'timeline.unit_day'.tr()
                      : 'timeline.unit_days'.tr(),
                  onPressed: () => bloc.openFiltered(TimelineFilter.symptoms),
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: _Tile(
                  label: 'timeline.bleeding'.tr(),
                  value: m.bleedingDays,
                  from: first ? 0 : m.bleedingDays,
                  unit: m.bleedingDays == 1
                      ? 'timeline.unit_day'.tr()
                      : 'timeline.unit_days'.tr(),
                  note: m.spottingDays > 0
                      ? 'timeline.spotting_days'.tr(
                          namedArgs: {'days': _plural(m.spottingDays, 'day')},
                        )
                      : null,
                  onPressed: () => bloc.openFiltered(TimelineFilter.bleeding),
                ),
              ),
            ],
          ),
        ),
      ),
      if (m.zones.isNotEmpty)
        FadeIn(
          index: 3,
          child: PressableCard(
            onPressed: () => bloc.openFiltered(TimelineFilter.symptoms),
            semanticsLabel: 'timeline.where_a11y'.tr(
              namedArgs: {
                'list': m.zones
                    .map((z) => '${z.label}, ${_plural(z.days, 'day')}')
                    .join('; '),
              },
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'timeline.where_title'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
                const SizedBox(height: ZSpace.sm),
                _Bars(
                  rows: [
                    for (final z in m.zones.take(5))
                      (label: z.label, days: z.days),
                  ],
                  total: m.totalDays,
                ),
              ],
            ),
          ),
        )
      else
        _EmptyLine(
          title: 'timeline.where_title'.tr(),
          line: 'timeline.where_none'.tr(),
        ),
      if (m.bleedingDays > 0 || m.spottingDays > 0)
        FadeIn(index: 4, child: _BleedingCard(m: m))
      else
        _EmptyLine(
          title: 'timeline.bleeding'.tr(),
          line: 'timeline.bleeding_none'.tr(),
        ),
      if (m.impacts.isNotEmpty)
        FadeIn(
          index: 5,
          child: PressableCard(
            onPressed: () => bloc.openFiltered(TimelineFilter.symptoms),
            semanticsLabel: 'timeline.affected_a11y'.tr(
              namedArgs: {
                'list': m.impacts
                    .map((i) => '${i.label}, ${_plural(i.days, 'day')}')
                    .join('; '),
              },
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'timeline.affected_title'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
                const SizedBox(height: ZSpace.sm),
                _Bars(
                  rows: [
                    for (final i in m.impacts) (label: i.label, days: i.days),
                  ],
                  total: m.totalDays,
                ),
              ],
            ),
          ),
        )
      else
        _EmptyLine(
          title: 'timeline.affected_title'.tr(),
          line: 'timeline.affected_none'.tr(),
        ),
      if (m.tried.isNotEmpty)
        FadeIn(
          index: 6,
          child: PressableCard(
            onPressed: () => context.pushNamed(RouteNames.doctor),
            semanticsLabel: 'timeline.tried_a11y'.tr(
              namedArgs: {
                'list': m.tried
                    .take(3)
                    .map((t) => joinFacts([t.title, t.helped]))
                    .join('; '),
              },
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'timeline.tried_title'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
                for (final t in m.tried.take(3)) ...[
                  const SizedBox(height: ZSpace.sm),
                  Txt(t.title, variant: TxtVariant.body),
                  if (t.helped.isNotEmpty)
                    Txt(t.helped, variant: TxtVariant.secondary),
                ],
              ],
            ),
          ),
        ),
      // Her records as numbers, drawn: a line, bars and a pie (overview_charts.dart).
      FadeIn(
        index: 5,
        child: BleedingLineCard(c: charts, animate: first),
      ),
      FadeIn(
        index: 5,
        child: PainBarsCard(c: charts, animate: first),
      ),
      FadeIn(
        index: 6,
        child: PainPieCard(c: charts, animate: first),
      ),
      // Every chart on one page (more of them, and 12 weeks as well as 4).
      Button(
        label: 'timeline.charts_open'.tr(),
        icon: 'bar-chart',
        variant: ButtonVariant.secondary,
        semanticsHint: 'timeline.charts_open_detail'.tr(),
        onPressed: () => context.pushNamed(RouteNames.charts),
      ),
      _EmptyLine(title: 'timeline.sleep_title'.tr(), line: sleepLine),
      if (m.latest != null)
        FadeIn(
          index: 7,
          child: ZCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'timeline.latest'.tr(
                    namedArgs: {'date': m.latest!.dateLabel},
                  ),
                  variant: TxtVariant.caption,
                ),
                const SizedBox(height: ZSpace.xs),
                Quote(m.latest!.text, maxLines: 3),
              ],
            ),
          ),
        ),
      PressableCard(
        onPressed: () => context.pushNamed(RouteNames.doctor),
        semanticsLabel: 'timeline.report_a11y'.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt('timeline.report_title'.tr(), variant: TxtVariant.headline),
            const SizedBox(height: ZSpace.xxs),
            Txt('timeline.report_sub'.tr(), variant: TxtVariant.secondary),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: ZSpace.xs),
        child: Txt(
          'timeline.counts_note'.tr(),
          variant: TxtVariant.caption,
          textAlign: TextAlign.center,
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: ZSpace.md),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Fewer than 7 days of notes in the last 28: Wren says when charts appear, with one button.
class _TooEarly extends StatelessWidget {
  const _TooEarly({required this.m});
  final PatternsModel m;

  @override
  Widget build(BuildContext context) {
    final recent = m.days.where((d) => d.logged).length;
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WrenSays(
            side: WrenSaysSide.top,
            mood: WrenMood.thinking,
            size: 120,
            textVariant: TxtVariant.headline,
            text: 'timeline.too_early'.tr(namedArgs: {'n': '$minNoteDays'}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  recent == 0
                      ? 'timeline.too_early_none'.tr()
                      : 'timeline.too_early_so_far'.tr(
                          namedArgs: {'days': _plural(recent, 'day')},
                        ),
                  variant: TxtVariant.secondary,
                ),
                const SizedBox(height: ZSpace.xxs),
                ProgressSteps(total: minNoteDays, current: recent),
              ],
            ),
          ),
          const SizedBox(height: ZSpace.lg),
          SizedBox(
            height: 56,
            child: Button(
              label: 'timeline.add_note'.tr(),
              icon: 'pencil',
              onPressed: () => context.read<CaptureBloc>().openCapture(),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Days with symptoms, by week": one bar per week, the count written on it; a tap opens that week in Notes.
class _WeeksCard extends StatelessWidget {
  const _WeeksCard({required this.m, required this.first});
  final PatternsModel m;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    final maxWeek = m.weeks.fold<int>(
      1,
      (a, w) => w.noteDays > a ? w.noteDays : a,
    );
    return PressableCard(
      chevron: false,
      onPressed: () => bloc.openFiltered(TimelineFilter.symptoms),
      semanticsLabel:
          '${noteDaysText(m)}. ${weeksText(m)} ${'timeline.opens_notes'.tr()}',
      actions: [
        for (final w in m.weeks.where((w) => w.noteDays > 0))
          CardAction(
            'timeline.open_week'.tr(
              namedArgs: {'date': formatShortDate(w.from, YearMode.always)},
            ),
            () => bloc.openWeek((from: w.from, to: w.to)),
          ),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final colW = box.maxWidth / m.weeks.length;
          final digits = colW >= _minDigitCol;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('timeline.weeks_title'.tr(), variant: TxtVariant.eyebrow),
              const SizedBox(height: ZSpace.md),
              RepaintBoundary(
                child: SizedBox(
                  height: _barArea,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var wi = 0; wi < m.weeks.length; wi++) ...[
                        if (wi > 0) const SizedBox(width: 6),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTap: m.weeks[wi].noteDays == 0
                                ? null
                                : () => bloc.openWeek((
                                    from: m.weeks[wi].from,
                                    to: m.weeks[wi].to,
                                  )),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (digits)
                                  ExcludeSemantics(
                                    child: Txt(
                                      '${m.weeks[wi].noteDays}',
                                      variant: TxtVariant.caption,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                const SizedBox(height: 2),
                                _WeekBar(
                                  height:
                                      (m.weeks[wi].noteDays /
                                              maxWeek *
                                              (_barArea - 22))
                                          .clamp(4, _barArea),
                                  color: m.weeks[wi].noteDays == 0
                                      ? ZColors.chartTrack
                                      : ZColors.accent,
                                  strength:
                                      m.weeks[wi].noteDays == 0 ||
                                          m.weeks[wi].peak == null
                                      ? 1
                                      : 0.35 + (m.weeks[wi].peak! / 10) * 0.65,
                                  index: wi,
                                  animate: first,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ExcludeSemantics(
                child: m.weeks.length <= 5
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            for (var i = 0; i < m.weeks.length; i++) ...[
                              if (i > 0) const SizedBox(width: 4),
                              Expanded(
                                child: Txt(
                                  formatShortDate(m.weeks[i].from),
                                  variant: TxtVariant.caption,
                                  maxScale: 1.4,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: ZSpace.xxs,
                          right: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Txt(
                              formatShortDate(m.from),
                              variant: TxtVariant.caption,
                              maxScale: 1.4,
                            ),
                            Txt(
                              formatShortDate(m.to),
                              variant: TxtVariant.caption,
                              maxScale: 1.4,
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: ZSpace.sm),
              ExcludeSemantics(
                child: Wrap(
                  spacing: ZSpace.md,
                  children: [
                    _Legend(opacity: 1, label: 'timeline.legend_higher'.tr()),
                    _Legend(opacity: 0.4, label: 'timeline.legend_lower'.tr()),
                  ],
                ),
              ),
              if (!digits) ...[
                const SizedBox(height: ZSpace.xs),
                Txt(
                  'timeline.most_in_week'.tr(
                    namedArgs: {'days': _plural(maxWeek, 'day')},
                  ),
                  variant: TxtVariant.caption,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.opacity, required this.label});
  final double opacity;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Opacity(
        opacity: opacity,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: ZColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(width: 6),
      Flexible(child: Txt(label, variant: TxtVariant.caption)),
    ],
  );
}

/// A week bar that grows up from its baseline once, each a beat after the one before; still under Reduce Motion.
class _WeekBar extends StatefulWidget {
  const _WeekBar({
    required this.height,
    required this.color,
    required this.strength,
    required this.index,
    required this.animate,
  });
  final double height;
  final Color color;
  final double strength;
  final int index;
  final bool animate;

  @override
  State<_WeekBar> createState() => _WeekBarState();
}

class _WeekBarState extends State<_WeekBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _t,
    curve: const _BackOut(1.4),
  );
  Timer? _delay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t.isAnimating || _delay != null || _t.value == 1) return;
    if (!widget.animate || reduceMotionOf(context)) {
      _t.value = 1;
    } else {
      _delay = Timer(
        Duration(milliseconds: 370 + (widget.index.clamp(0, 12)) * 60),
        () {
          if (mounted) _t.forward();
        },
      );
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    alignment: Alignment.bottomCenter,
    child: Opacity(
      opacity: widget.strength.clamp(0, 1),
      child: Container(
        height: widget.height,
        constraints: const BoxConstraints(maxWidth: 30),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(7),
            bottom: Radius.circular(3),
          ),
        ),
      ),
    ),
  );
}

/// RN Easing.out(Easing.back(s)): overshoots a little, then settles.
class _BackOut extends Curve {
  const _BackOut(this.s);
  final double s;

  @override
  double transformInternal(double t) {
    final u = 1 - t;
    return 1 - u * u * ((s + 1) * u - s);
  }
}

/// One horizontal bar per label: fill = days / total, count always written.
class _Bars extends StatelessWidget {
  const _Bars({required this.rows, required this.total});
  final List<({String label, int days})> rows;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) const SizedBox(height: ZSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Txt(rows[i].label, variant: TxtVariant.body)),
            const SizedBox(width: ZSpace.sm),
            Txt(
              _plural(rows[i].days, 'day'),
              variant: TxtVariant.secondary,
              maxLines: 1,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _GrowFill(
          pct: (rows[i].days / total * 100).clamp(2, 100).toDouble(),
          index: i,
        ),
      ],
    ],
  );
}

/// A fill that grows from the left edge once (staggered by `index`); already full after the first view or under
/// Reduce Motion.
class _GrowFill extends StatefulWidget {
  const _GrowFill({required this.pct, required this.index});
  final double pct;
  final int index;

  @override
  State<_GrowFill> createState() => _GrowFillState();
}

class _GrowFillState extends State<_GrowFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _t,
    curve: Curves.easeOutCubic,
  );
  final bool _still = _played;
  Timer? _delay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t.isAnimating || _delay != null || _t.value == 1) return;
    if (_still || reduceMotionOf(context)) {
      _t.value = 1;
    } else {
      _delay = Timer(Duration(milliseconds: 260 + widget.index * 70), () {
        if (mounted) _t.forward();
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 8,
    decoration: BoxDecoration(
      color: ZColors.sunken,
      borderRadius: BorderRadius.circular(4),
    ),
    clipBehavior: Clip.antiAlias,
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: widget.pct / 100,
      child: ScaleTransition(
        scale: _scale,
        alignment: Alignment.centerLeft,
        child: Container(
          height: 8,
          decoration: BoxDecoration(
            color: ZColors.accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    ),
  );
}

/// Bleeding card: the sentence, then a small bar per week (spotting-only weeks as an outlined clay bar).
class _BleedingCard extends StatelessWidget {
  const _BleedingCard({required this.m});
  final PatternsModel m;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimelineBloc>();
    return PressableCard(
      clayEdge: true,
      onPressed: () => bloc.openFiltered(TimelineFilter.bleeding),
      semanticsLabel:
          '${bleedingText(m)} ${'timeline.opens_bleeding_days'.tr()}',
      child: LayoutBuilder(
        builder: (context, box) {
          final digits = box.maxWidth / m.weeks.length >= _minDigitCol;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('timeline.bleeding'.tr(), variant: TxtVariant.groupLabel),
              const SizedBox(height: ZSpace.xxs),
              Txt(bleedingText(m), variant: TxtVariant.body),
              const SizedBox(height: ZSpace.sm),
              ExcludeSemantics(
                child: RepaintBoundary(
                  // At least 44 tall; a long week's bar and digit may make it taller (RN lets them spill out).
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < m.weeks.length; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(child: _bleedCol(m.weeks[i], digits)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bleedCol(WeekBucket w, bool digits) {
    bool inWeek(HeatDay d) =>
        d.date.compareTo(w.from) >= 0 && d.date.compareTo(w.to) <= 0;
    final n = m.days.where((d) => d.bleeding && inWeek(d)).length;
    final sp = n > 0 ? 0 : m.days.where((d) => d.spotting && inWeek(d)).length;
    final v = n > 0 ? n : sp;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (v > 0 && digits)
          Txt(
            '$v',
            variant: TxtVariant.caption,
            style: const TextStyle(fontSize: 11),
          ),
        const SizedBox(height: 2),
        Container(
          height: v > 0 ? 4.0 + v * 4 : 3,
          constraints: const BoxConstraints(maxWidth: 30),
          decoration: BoxDecoration(
            color: n > 0 ? ZColors.clay : ZColors.clayTint,
            border: n == 0 && sp > 0
                ? Border.all(color: ZColors.clay, width: 1.5)
                : null,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(7),
              bottom: Radius.circular(3),
            ),
          ),
        ),
      ],
    );
  }
}

/// A card that has nothing to count yet: it says so in one line instead of disappearing.
class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.title, required this.line});
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => ZCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(title, variant: TxtVariant.groupLabel),
        const SizedBox(height: ZSpace.xxs),
        Txt(line, variant: TxtVariant.secondary),
      ],
    ),
  );
}

/// A dashboard tile (port of dash/Dash.tsx Tile): small caps label + chevron, the number counting up, its unit,
/// and an optional accent note.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.from,
    required this.unit,
    this.note,
    required this.onPressed,
  });
  final String label;
  final int value;
  final int from;
  final String unit;
  final String? note;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final a11y =
        '$label: $value ${unit.trim()}${note != null ? '. $note' : ''}';
    return PressScale(
      onPressed: onPressed,
      haptic: PressHaptic.selection,
      semanticsLabel: a11y,
      child: Container(
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: BoxDecoration(
          color: ZColors.raised,
          borderRadius: BorderRadius.circular(ZRadii.tile),
          border: Border.all(color: ZColors.cardBorder),
          boxShadow: const [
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Txt(label, variant: TxtVariant.eyebrow)),
                ZIcon('chevron-right', size: 14, color: ZColors.ink3),
              ],
            ),
            const SizedBox(height: ZSpace.xxs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                CountUp(
                  value: value,
                  from: from,
                  duration: const Duration(milliseconds: 800),
                  variant: TxtVariant.metric,
                ),
                Flexible(
                  child: Txt(
                    unit,
                    variant: TxtVariant.secondary,
                    style: ZFont.semibold.copyWith(color: ZColors.ink2),
                  ),
                ),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: ZSpace.xxs),
              Txt(
                note!,
                variant: TxtVariant.caption,
                color: ZColors.accent,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
