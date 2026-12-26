// Drawn charts for the Charts tab (7 Dec 2026), from her records turned into numbers
// (shared domain/records/charts.dart):
//   1. BleedingLineCard — her bleeding level day by day, with a dashed reference line;
//   2. PainBarsCard     — the strongest pain number she gave each week;
//   3. PainPieCard      — her days by pain number.
// Counts of what she recorded only: no trend, verdict or advice. The dashed line is the middle of the app's own
// scale ("Medium"), never called normal or standard in what she reads. Each chart has a text equivalent that a
// screen reader reads instead of the drawing. Drawn with CustomPaint (no chart package); colour is for data only
// (clay = bleeding, the pain ramp = pain).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

String _daysWord(int n) => 'timeline.${n == 1 ? 'chart_day' : 'chart_days'}'.tr(
  namedArgs: {'n': '$n'},
);

TextPainter _label(String text, {Color? color, double size = 11}) =>
    TextPainter(
      text: TextSpan(
        text: text,
        style: ZType.caption.copyWith(
          fontSize: size,
          color: color ?? ZColors.ink2,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    )..layout();

/// A chart card: small-caps title, one sentence, then the drawing (hidden from screen readers, which get
/// [a11y] instead).
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.sentence,
    required this.a11y,
    this.chart,
    this.legend,
    this.clayEdge = false,
  });
  final String title;
  final String sentence;
  final String a11y;
  final Widget? chart;
  final Widget? legend;
  final bool clayEdge;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$title. $a11y',
    child: ExcludeSemantics(
      child: ZCard(
        clayEdge: clayEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(title, variant: TxtVariant.groupLabel),
            const SizedBox(height: ZSpace.xxs),
            Txt(
              sentence,
              variant: chart == null ? TxtVariant.secondary : TxtVariant.body,
            ),
            if (chart != null) ...[
              const SizedBox(height: ZSpace.md),
              RepaintBoundary(child: chart),
            ],
            if (legend != null) ...[const SizedBox(height: ZSpace.sm), legend!],
          ],
        ),
      ),
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({required this.mark, required this.label});
  final Widget mark;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      mark,
      const SizedBox(width: 6),
      Flexible(child: Txt(label, variant: TxtVariant.caption)),
    ],
  );
}

/// Runs 0 → 1 once when the chart first appears (not at all under Reduce Motion, or with [animate] off).
class _DrawIn extends StatelessWidget {
  const _DrawIn({
    required this.animate,
    required this.builder,
    this.duration = const Duration(milliseconds: 1100),
    this.curve = Curves.easeOutCubic,
  });
  final bool animate;
  final Duration duration;
  final Curve curve;
  final Widget Function(double t) builder;

  @override
  Widget build(BuildContext context) {
    if (!animate || MediaQuery.disableAnimationsOf(context)) return builder(1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: curve,
      builder: (_, t, _) => builder(t),
    );
  }
}

// ---- 1. bleeding level, day by day ------------------------------------------------------------------

class BleedingLineCard extends StatelessWidget {
  const BleedingLineCard({super.key, required this.c, this.animate = true});
  final ChartsModel c;

  /// Draw itself in (the line runs left to right). Off = simply there.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final title = 'timeline.chart_bleed_title'.tr();
    if (c.bleedingDays == 0) {
      final none = 'timeline.chart_bleed_none'.tr();
      return _ChartCard(title: title, sentence: none, a11y: none);
    }
    final words = bleedingChartText(c);
    final sentence = '$words.';
    final ref = 'timeline.chart_bleed_ref'.tr();
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: '$sentence $ref.',
      clayEdge: true,
      chart: SizedBox(
        height: 168,
        child: _DrawIn(
          animate: animate,
          builder: (t) => CustomPaint(
            painter: _BleedLinePainter(
              c.bleeding,
              t: t,
              levelWords: [
                for (final w in BleedLevel.words)
                  'timeline.chart_level_$w'.tr(),
              ],
            ),
          ),
        ),
      ),
      legend: Wrap(
        spacing: ZSpace.md,
        runSpacing: 4,
        children: [
          _Key(
            mark: Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: ZColors.clay,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            label: 'timeline.chart_bleed_yours'.tr(),
          ),
          _Key(
            mark: const SizedBox(
              width: 16,
              height: 3,
              child: CustomPaint(painter: _DashPainter()),
            ),
            label: ref,
          ),
        ],
      ),
    );
  }
}

void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
  const dash = 5.0, gap = 4.0;
  for (var x = a.dx; x < b.dx; x += dash + gap) {
    canvas.drawLine(
      Offset(x, a.dy),
      Offset(math.min(x + dash, b.dx), b.dy),
      paint,
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) => _dashed(
    canvas,
    Offset(0, size.height / 2),
    Offset(size.width, size.height / 2),
    Paint()
      ..color = ZColors.ink2
      ..strokeWidth = 1.5,
  );

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

class _BleedLinePainter extends CustomPainter {
  _BleedLinePainter(this.points, {required this.levelWords, this.t = 1});
  final List<BleedPoint> points;

  /// 0..1: how much of the line is drawn, from the left.
  final double t;
  final List<String> levelWords;

  @override
  void paint(Canvas canvas, Size size) {
    final labels = [for (final w in levelWords) _label(w)];
    final gutter = labels.map((l) => l.width).reduce(math.max) + 8;
    const top = 8.0, axis = 20.0;
    final plot = Rect.fromLTRB(gutter, top, size.width - 4, size.height - axis);
    double y(num level) => plot.bottom - plot.height * level / BleedLevel.max;
    double x(int i) => points.length <= 1
        ? plot.center.dx
        : plot.left + plot.width * i / (points.length - 1);

    // Scale lines and their words.
    final grid = Paint()
      ..color = ZColors.hairline
      ..strokeWidth = 1;
    for (var level = 0; level <= BleedLevel.max; level++) {
      canvas.drawLine(
        Offset(plot.left, y(level)),
        Offset(plot.right, y(level)),
        grid,
      );
      labels[level].paint(
        canvas,
        Offset(0, y(level) - labels[level].height / 2),
      );
    }
    // The reference: the middle of the scale.
    _dashed(
      canvas,
      Offset(plot.left, y(BleedLevel.reference)),
      Offset(plot.right, y(BleedLevel.reference)),
      Paint()
        ..color = ZColors.ink2
        ..strokeWidth = 1.5,
    );

    // Her line is revealed from the left as [t] grows; the scale and the reference are there from the start.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        0,
        0,
        plot.left + (plot.width + 8) * t,
        size.height - axis + 6,
      ),
    );

    // Her line. A day with bleeding but no level breaks the line (nothing is guessed) and gets a hollow mark.
    final line = Paint()
      ..color = ZColors.clay
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = ZColors.clay.withValues(alpha: 0.14);
    var i = 0;
    while (i < points.length) {
      if (points[i].level == null) {
        i++;
        continue;
      }
      var j = i;
      final path = Path()..moveTo(x(i), y(points[i].level!));
      while (j + 1 < points.length && points[j + 1].level != null) {
        j++;
        path.lineTo(x(j), y(points[j].level!));
      }
      final area = Path.from(path)
        ..lineTo(x(j), y(0))
        ..lineTo(x(i), y(0))
        ..close();
      canvas.drawPath(area, fill);
      canvas.drawPath(path, line);
      i = j + 1;
    }
    final dot = Paint()..color = ZColors.clay;
    final ring = Paint()
      ..color = ZColors.clay
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var k = 0; k < points.length; k++) {
      final p = points[k];
      if (!p.logged) continue;
      if (p.level == null) {
        canvas.drawCircle(
          Offset(x(k), y(0)),
          3.5,
          Paint()..color = ZColors.raised,
        );
        canvas.drawCircle(Offset(x(k), y(0)), 3.5, ring);
      } else {
        canvas.drawCircle(Offset(x(k), y(p.level!)), 3, dot);
      }
    }

    canvas.restore();

    // First and last date under the plot.
    if (points.isNotEmpty) {
      final a = _label(formatShortDate(points.first.date, YearMode.never));
      final b = _label(formatShortDate(points.last.date, YearMode.never));
      a.paint(canvas, Offset(plot.left, size.height - a.height));
      b.paint(canvas, Offset(plot.right - b.width, size.height - b.height));
    }
  }

  @override
  bool shouldRepaint(_BleedLinePainter old) =>
      !identical(old.points, points) || old.t != t;
}

// ---- 2. strongest pain each week ----------------------------------------------------------------------

class PainBarsCard extends StatelessWidget {
  const PainBarsCard({super.key, required this.c, this.animate = true});
  final ChartsModel c;

  /// The bars grow from the baseline, one after another.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final title = 'timeline.chart_week_title'.tr();
    final withNumber = c.weeks.where((w) => w.peak != null).toList();
    if (withNumber.isEmpty) {
      final none = 'timeline.chart_pain_none'.tr();
      return _ChartCard(title: title, sentence: none, a11y: none);
    }
    final top = withNumber.map((w) => w.peak!).reduce(math.max);
    final sentence = 'timeline.chart_week_sentence'.tr(
      namedArgs: {
        'n': _num(top),
        'weeks': '${withNumber.length}',
        'total': '${c.weeks.length}',
      },
    );
    final spoken = [
      for (final w in c.weeks)
        w.peak == null
            ? 'timeline.chart_week_a11y_none'.tr(
                namedArgs: {'from': formatShortDate(w.from, YearMode.never)},
              )
            : 'timeline.chart_week_a11y'.tr(
                namedArgs: {
                  'from': formatShortDate(w.from, YearMode.never),
                  'n': _num(w.peak!),
                },
              ),
    ].join(', ');
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: '$sentence $spoken.',
      chart: SizedBox(
        height: 168,
        child: _DrawIn(
          animate: animate,
          // Longer and linear: the painter splits it into the bars rising and fading in (first 60%) and one
          // sheen crossing them (the rest).
          duration: const Duration(milliseconds: 1900),
          curve: Curves.linear,
          builder: (t) => CustomPaint(painter: _PainBarsPainter(c.weeks, t)),
        ),
      ),
    );
  }
}

String _num(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

class _PainBarsPainter extends CustomPainter {
  _PainBarsPainter(this.weeks, [this.t = 1]);
  final List<WeekPain> weeks;

  /// 0..1: the bars rise and fade in one after another (0 to 0.6), then one sheen of light crosses them
  /// (0.55 to 1). At 1 everything is at rest, which is also what Reduce Motion shows.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const axis = 20.0, top = 18.0;
    final ticks = [_label('0'), _label('5'), _label('10')];
    final gutter = ticks.last.width + 8;
    final plot = Rect.fromLTRB(gutter, top, size.width, size.height - axis);
    double y(num v) => plot.bottom - plot.height * v / 10;
    final grid = Paint()
      ..color = ZColors.hairline
      ..strokeWidth = 1;
    for (var t = 0; t < 3; t++) {
      final v = t * 5;
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), grid);
      ticks[t].paint(canvas, Offset(0, y(v) - ticks[t].height / 2));
    }
    final n = weeks.length;
    final slot = plot.width / n;
    final barW = math.min(34.0, slot * 0.62);
    final digits = slot >= 18;
    for (var i = 0; i < n; i++) {
      final w = weeks[i];
      final cx = plot.left + slot * (i + 0.5);
      if (w.peak == null) {
        // A week with no number: a short empty stub, so the week is still there.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - barW / 2, plot.bottom - 3, barW, 3),
            const Radius.circular(2),
          ),
          Paint()..color = ZColors.chartTrack,
        );
        continue;
      }
      final colors = severityColor(w.peak!);
      // Each bar starts a little after the one before it, eases up and fades in.
      final grow = (t / 0.6).clamp(0.0, 1.0);
      final raw = ((grow * (n + 2) - i) / 3).clamp(0.0, 1.0);
      final own = Curves.easeOutBack.transform(raw);
      final h = math.max(4.0, (plot.bottom - y(w.peak!)) * own);
      final bar = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, plot.bottom - h, barW, h),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      );
      canvas.drawRRect(
        bar,
        Paint()
          ..color = colors.bg.withValues(alpha: Curves.easeOut.transform(raw)),
      );
      // The sheen: a soft slanted band of light that crosses the plot once, seen only where it is over a bar.
      final sheen = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
      if (sheen > 0 && sheen < 1) {
        const band = 46.0;
        final x =
            plot.left -
            band +
            (plot.width + 2 * band) * Curves.easeInOut.transform(sheen);
        canvas
          ..save()
          ..clipRRect(bar)
          ..drawRect(
            Rect.fromLTWH(x - band, plot.top, band * 2, plot.height),
            Paint()
              ..shader = ui.Gradient.linear(
                Offset(x - band, plot.bottom),
                Offset(x + band, plot.top),
                const [Color(0x00FFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
                const [0.25, 0.5, 0.75],
              ),
          )
          ..restore();
      }
      if (digits && own > 0.95) {
        final d = _label(_num(w.peak!), color: ZColors.ink, size: 12);
        d.paint(
          canvas,
          Offset(cx - d.width / 2, plot.bottom - h - d.height - 2),
        );
      }
    }
    if (weeks.isNotEmpty) {
      final a = _label(formatShortDate(weeks.first.from, YearMode.never));
      final b = _label(formatShortDate(weeks.last.to, YearMode.never));
      a.paint(canvas, Offset(plot.left, size.height - a.height));
      b.paint(canvas, Offset(plot.right - b.width, size.height - b.height));
    }
  }

  @override
  bool shouldRepaint(_PainBarsPainter old) =>
      !identical(old.weeks, weeks) || old.t != t;
}

// ---- 3. days by pain number ---------------------------------------------------------------------------

// ---- pain mix: one stacked bar a month ---------------------------------------------------------------

/// "Pain level, month by month" (14 Dec 2026, from the owner's Miro board: the stacked "mix" bar chart).
/// One bar for each month in the chosen dates, newest first. The bar's length is the number of days she gave a
/// pain number that month (written large at its end), and it is split by how strong the day's highest number
/// was, in the five colours of the pain scale. Counts of her own days: no average, no comparison in words.
class PainMixCard extends StatelessWidget {
  const PainMixCard({super.key, required this.rows, this.animate = true});
  final List<PainMixRow> rows;
  final bool animate;

  static String _range(int step) =>
      '${painMixRanges[step].$1}–${painMixRanges[step].$2}';

  @override
  Widget build(BuildContext context) {
    final title = 'timeline.chart_mix_title'.tr();
    if (rows.isEmpty) {
      final none = 'timeline.chart_pain_none'.tr();
      return _ChartCard(title: title, sentence: none, a11y: none);
    }
    final sentence = 'timeline.chart_mix_sentence'.tr();
    final most = rows.map((r) => r.total).reduce(math.max);
    final spoken = [
      for (final r in rows)
        '${r.label}: ${_daysWord(r.total)}. ${[
          for (var s = 4; s >= 0; s--)
            if (r.counts[s] > 0) 'timeline.chart_pie_a11y'.tr(namedArgs: {'range': '${painMixRanges[s].$1} to ${painMixRanges[s].$2}', 'days': _daysWord(r.counts[s])}),
        ].join(', ')}',
    ].join('. ');
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: '$sentence $spoken.',
      chart: _DrawIn(
        animate: animate,
        duration: const Duration(milliseconds: 1300),
        curve: Curves.linear,
        builder: (t) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: ZSpace.md),
              _MixRow(
                row: rows[i],
                share: rows[i].total / most,
                // Each bar starts a little after the one above it.
                grown: Curves.easeOutCubic.transform(
                  ((t * (rows.length + 3) - i) / 3).clamp(0.0, 1.0),
                ),
              ),
            ],
          ],
        ),
      ),
      legend: Wrap(
        spacing: ZSpace.md,
        runSpacing: 6,
        children: [
          for (var s = 0; s < 5; s++)
            _Key(
              mark: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: severityRamp[s],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              label: 'timeline.chart_pie_band'.tr(
                namedArgs: {'range': _range(s)},
              ),
            ),
        ],
      ),
    );
  }
}

class _MixRow extends StatelessWidget {
  const _MixRow({required this.row, required this.share, required this.grown});
  final PainMixRow row;

  /// This month's days against the fullest month (0–1), and how far the bar has grown in (0–1).
  final double share, grown;

  @override
  Widget build(BuildContext context) {
    final total = Txt(
      _daysWord(row.total),
      maxLines: 1,
      style: ZFont.roundedBold.copyWith(
        fontSize: 20,
        height: 24 / 20,
        color: ZColors.ink,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(
          row.from == null
              ? row.label
              : 'timeline.chart_mix_from'.tr(
                  namedArgs: {'month': row.label, 'day': formatDay(row.from!)},
                ),
          variant: TxtVariant.secondary,
          color: ZColors.ink,
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, c) {
            // The bar leaves room for its total at the end, so the longest bar and its number fit one line.
            const room = 92.0;
            final full = math.max(0.0, c.maxWidth - room);
            // A counted month always shows a sliver.
            final width = math.max(10.0, full * share) * grown;
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: width,
                    height: 34,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var s = 0; s < 5; s++)
                          if (row.counts[s] > 0)
                            Expanded(
                              flex: row.counts[s],
                              child: ColoredBox(color: severityRamp[s]),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Flexible(
                  child: Opacity(opacity: grown.clamp(0.0, 1.0), child: total),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The colour of a band: the pain ramp at the middle of the band.
Color _bandColor(PainBand b) => severityColor((b.lo + b.hi) / 2).bg;

class PainPieCard extends StatelessWidget {
  const PainPieCard({super.key, required this.c, this.animate = true});
  final ChartsModel c;

  /// The pie sweeps round from the top.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final title = 'timeline.chart_pie_title'.tr();
    if (c.numberDays == 0) {
      final none = 'timeline.chart_pain_none'.tr();
      return _ChartCard(title: title, sentence: none, a11y: none);
    }
    final sentence = 'timeline.chart_pie_sentence'.tr(
      namedArgs: {'n': '${c.numberDays}', 'total': '${c.totalDays}'},
    );
    final spoken = [
      for (final b in c.bands)
        'timeline.chart_pie_a11y'.tr(
          namedArgs: {'range': '${b.lo} to ${b.hi}', 'days': _daysWord(b.days)},
        ),
    ].join(', ');
    // The rest of the chosen days: no pain number (no entry, or an entry without one). It has its own neutral
    // slice, so the pie is of all the days she chose and 4 weeks never looks like 12 weeks (9 Dec 2026).
    final none = c.totalDays - c.numberDays;
    final noneSpoken = none > 0
        ? ', ${'timeline.chart_pie_none_a11y'.tr(namedArgs: {'days': _daysWord(none)})}'
        : '';
    final slices = <_Slice>[
      for (final b in c.bands) (color: _bandColor(b), days: b.days),
      (color: ZColors.chartTrack, days: none),
    ];
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: '$sentence $spoken$noneSpoken.',
      chart: Row(
        children: [
          SizedBox(
            width: 124,
            height: 124,
            child: _DrawIn(
              animate: animate,
              builder: (t) => CustomPaint(
                painter: _PiePainter(slices, total: c.totalDays, t: t),
              ),
            ),
          ),
          const SizedBox(width: ZSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final b in c.bands.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _bandColor(b),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Txt(
                            'timeline.chart_pie_band'.tr(
                              namedArgs: {'range': b.label},
                            ),
                            variant: TxtVariant.body,
                          ),
                        ),
                        _PieCount(b.days),
                      ],
                    ),
                  ),
                if (none > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: ZColors.chartTrack,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: ZColors.borderStrong),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Txt(
                            'timeline.chart_pie_none'.tr(),
                            variant: TxtVariant.body,
                          ),
                        ),
                        _PieCount(none),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A legend row's count ("20 days"). Held to 72 wide and scaled down past that, so a two-digit count with
/// large text cannot push the row off a narrow phone.
class _PieCount extends StatelessWidget {
  const _PieCount(this.days);
  final int days;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 72),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Txt(_daysWord(days), variant: TxtVariant.secondary),
    ),
  );
}

/// One slice of the pie: its colour and how many days it stands for.
typedef _Slice = ({Color color, int days});

class _PiePainter extends CustomPainter {
  _PiePainter(this.bands, {required this.total, this.t = 1});
  final List<_Slice> bands;
  final int total;

  /// 0..1: how far round the pie has swept.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gap = Paint()
      ..color = ZColors.raised
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    var start = -math.pi / 2;
    final shown = bands.where((b) => b.days > 0).length;
    for (final b in bands) {
      if (b.days == 0) continue;
      final sweep = 2 * math.pi * b.days / total * t;
      final paint = Paint()..color = b.color;
      canvas.drawArc(rect, start, sweep, true, paint);
      // A white hairline between slices (not on a pie that is all one slice).
      if (shown > 1) canvas.drawArc(rect, start, sweep, true, gap);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) {
    if (old.total != total || old.t != t || old.bands.length != bands.length) {
      return true;
    }
    for (var i = 0; i < bands.length; i++) {
      if (old.bands[i] != bands[i]) return true;
    }
    return false;
  }
}

// ---- 4. pain number, day by day ---------------------------------------------------------------------

/// Her strongest pain number on each day she gave one, as a line across the dates. A day with no number breaks
/// the line: nothing is guessed, nothing is joined up across a gap.
class PainLineCard extends StatelessWidget {
  const PainLineCard({super.key, required this.days, this.animate = true});
  final List<HeatDay> days;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final title = 'timeline.chart_line_title'.tr();
    final values = [
      for (final d in days)
        if (d.value != null) d.value!,
    ];
    if (values.isEmpty) {
      final none = 'timeline.chart_pain_none'.tr();
      return _ChartCard(title: title, sentence: none, a11y: none);
    }
    final sentence = 'timeline.chart_line_sentence'.tr(
      namedArgs: {
        'n': '${values.length}',
        'total': '${days.length}',
        'top': _num(values.reduce(math.max)),
        'low': _num(values.reduce(math.min)),
      },
    );
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: sentence,
      chart: SizedBox(
        height: 168,
        child: _DrawIn(
          animate: animate,
          builder: (t) => CustomPaint(painter: _PainLinePainter(days, t)),
        ),
      ),
    );
  }
}

String _dayCount(int n) =>
    (n == 1 ? 'timeline.chart_day' : 'timeline.chart_days').tr(
      namedArgs: {'n': '$n'},
    );

class _PainLinePainter extends CustomPainter {
  _PainLinePainter(this.days, [this.t = 1]);
  final List<HeatDay> days;

  /// 0..1: how much of the line is drawn, from the left.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const axis = 20.0, top = 10.0;
    final ticks = [_label('0'), _label('5'), _label('10')];
    final gutter = ticks.last.width + 8;
    final plot = Rect.fromLTRB(gutter, top, size.width - 4, size.height - axis);
    double y(num v) => plot.bottom - plot.height * v / 10;
    double x(int i) => days.length <= 1
        ? plot.center.dx
        : plot.left + plot.width * i / (days.length - 1);
    final grid = Paint()
      ..color = ZColors.hairline
      ..strokeWidth = 1;
    for (var k = 0; k < 3; k++) {
      final v = k * 5;
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), grid);
      ticks[k].paint(canvas, Offset(0, y(v) - ticks[k].height / 2));
    }

    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          0,
          0,
          plot.left + (plot.width + 8) * t,
          size.height - axis + 6,
        ),
      );
    final line = Paint()
      ..color = ZColors.data
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    var i = 0;
    while (i < days.length) {
      if (days[i].value == null) {
        i++;
        continue;
      }
      var j = i;
      final path = Path()..moveTo(x(i), y(days[i].value!));
      while (j + 1 < days.length && days[j + 1].value != null) {
        j++;
        path.lineTo(x(j), y(days[j].value!));
      }
      if (j > i) {
        final area = Path.from(path)
          ..lineTo(x(j), y(0))
          ..lineTo(x(i), y(0))
          ..close();
        canvas.drawPath(
          area,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, plot.top),
              Offset(0, plot.bottom),
              [
                ZColors.data.withValues(alpha: 0.26),
                ZColors.data.withValues(alpha: 0),
              ],
            ),
        );
        canvas.drawPath(path, line);
      }
      i = j + 1;
    }
    // Every day with a number gets its dot, in the pain scale's own colour for that number.
    for (var k = 0; k < days.length; k++) {
      final v = days[k].value;
      if (v == null) continue;
      final c = Offset(x(k), y(v));
      canvas.drawCircle(c, 4.5, Paint()..color = ZColors.surface);
      canvas.drawCircle(c, 3.2, Paint()..color = severityColor(v).bg);
    }
    canvas.restore();

    if (days.isNotEmpty) {
      final a = _label(formatShortDate(days.first.date, YearMode.never));
      final b = _label(formatShortDate(days.last.date, YearMode.never));
      a.paint(canvas, Offset(plot.left, size.height - a.height));
      b.paint(canvas, Offset(plot.right - b.width, size.height - b.height));
    }
  }

  @override
  bool shouldRepaint(_PainLinePainter old) =>
      !identical(old.days, days) || old.t != t;
}

// ---- 5–7. counts as rows of bars ----------------------------------------------------------------------

/// One row of a [CountBarsCard]: her own label, and how many of [of] it counts.
typedef CountRow = ({String label, int count, int of});

/// Rows of horizontal bars: a label, a bar that grows and fades in, and the count in words. Used for where
/// the pain is, what it got in the way of, and days recorded each week. Counts of her own entries only.
class CountBarsCard extends StatelessWidget {
  const CountBarsCard({
    super.key,
    required this.title,
    required this.sentence,
    required this.rows,
    this.color,
    this.animate = true,
  });
  final String title;
  final String sentence;
  final List<CountRow> rows;

  /// The bars' colour (default: the accent).
  final Color? color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return _ChartCard(title: title, sentence: sentence, a11y: sentence);
    }
    final fill = color ?? ZColors.data;
    String words(CountRow r) => '${r.label}: ${_dayCount(r.count)}';
    return _ChartCard(
      title: title,
      sentence: sentence,
      a11y: '$sentence ${rows.map(words).join(', ')}.',
      chart: _DrawIn(
        animate: animate,
        duration: const Duration(milliseconds: 1300),
        curve: Curves.linear,
        builder: (t) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: ZSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: Txt(
                      rows[i].label,
                      variant: TxtVariant.secondary,
                      color: ZColors.ink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: ZSpace.sm),
                  Txt(_dayCount(rows[i].count), variant: TxtVariant.caption),
                ],
              ),
              const SizedBox(height: 5),
              _CountBar(
                // Each row starts a little after the one above it.
                grown: Curves.easeOutCubic.transform(
                  ((t * (rows.length + 3) - i) / 3).clamp(0.0, 1.0),
                ),
                share: rows[i].of <= 0 ? 0 : rows[i].count / rows[i].of,
                color: fill,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountBar extends StatelessWidget {
  const _CountBar({
    required this.grown,
    required this.share,
    required this.color,
  });
  final double grown, share;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      height: 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: ZColors.chartTrack),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            // A counted row always shows a sliver, so one day is never an empty bar.
            widthFactor: share <= 0 ? 0 : (share.clamp(0.03, 1.0) * grown),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: grown.clamp(0.0, 1.0)),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
