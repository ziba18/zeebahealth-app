// The dashboard tiles the owner approved on 14 Dec 2026, drawn natively. Each one is the Flutter twin of a chart
// in design/dashboards/dashboards.py (the Python that drew the approved page) and keeps its form, labels and
// colours:
//   WeekLinesTile    = week_lines    highest pain each day, last 7 days against the 7 before ("Home")
//   PairColumnsTile  = pair_columns  one count, the 12 weeks before beside the last 12 weeks ("Highlights")
//   PainRingTile     = ring          days with pain by the pain number entered ("My record")
//   ZoneMixTile      = mix_bars      pain entries by body area ("Highlights")
//   PairedBarsTile   = paired_bars   what pain stopped, by entries ("Home")
// The numbers come from the shared `buildDashboards` (domain/records/dashboards.dart) or, on the welcome cards,
// from fixed sample numbers (sample_dashboards.dart).
//
// Rules these keep: only counts of what she entered and pain numbers as entered. A change is a plain count in
// ink, never green or red, never a percentage. A tile with nothing to show draws nothing at all (never a zero).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

/// The data colours of the dashboards (the constants at the top of dashboards.py). Burgundy and raspberry are the
/// palette's DATA colours (`ZColors.dataDeep`, `ZColors.data`), so the tiles stay as the owner approved them
/// whatever colour the buttons are; the rest are only used here.
///
/// The light set is the approved drawing. The dark set (15 Dec 2026) says the same things on a dark card: what is
/// now is bright and what was before is dim, and more pain is LIGHTER, because the burgundy end of the light
/// ramp disappears there. Marks keep 3:1 against the card, words on a fill 4.5:1 (dash_tiles_test.dart).
abstract final class DashColors {
  static Color _pick(int light, int dark) => Color(ZTheme.dark ? dark : light);

  static Color get burgundy => ZColors.dataDeep;

  /// Words on a [burgundy] column.
  static Color get onBurgundy => ZTheme.dark ? ZColors.onAccent : ZColors.white;
  static Color get raspberry =>
      ZTheme.dark ? const Color(0xFFF58AA5) : ZColors.data;

  /// "The same length of time before": columns, lines and bars.
  static Color get before => _pick(0xFFE3CFCB, 0xFF6B5059);
  static Color get beforeLine => _pick(0xFFC3ACA8, 0xFFA88C94);
  static Color get beforeBar => _pick(0xFFD5C0BC, 0xFF8C717A);
  static Color get grid => _pick(0xFFEADAD6, 0xFF4A383E);
  static Color get tag => _pick(0xFFF6E4E1, 0xFF4A222E);

  /// A small pill on a tile, with ink words.
  static Color get pill => ZTheme.dark ? ZColors.raised : ZColors.white;

  /// The glass of a tile on a photograph, and its edge.
  static Color get glass => ZTheme.dark
      ? ZColors.surface.withValues(alpha: 0.9)
      : ZColors.white.withValues(alpha: 0.82);
  static Color get glassEdge =>
      ZColors.white.withValues(alpha: ZTheme.dark ? 0.16 : 0.9);

  /// The filled "On record for" tile, top to bottom, under white words.
  static List<Color> get hero => ZTheme.dark
      ? const [Color(0xFF4A1226), Color(0xFFA93358)]
      : [zones[0], raspberry];

  /// Pain 1 to 3, 4 to 6, 7 to 10.
  static List<Color> get bands => ZTheme.dark
      ? const [Color(0xFFA9657A), Color(0xFFF38BA6), Color(0xFFFFD3DB)]
      : [const Color(0xFFE596AE), raspberry, burgundy];

  /// Body areas, most named first.
  static List<Color> get zones => ZTheme.dark
      ? const [
          Color(0xFFFFE3E8),
          Color(0xFFF8AFC0),
          Color(0xFFEE7B98),
          Color(0xFFC9557A),
          Color(0xFFA9657A),
          Color(0xFF634852),
        ]
      : const [
          Color(0xFF3A0F1E),
          Color(0xFF7A1F3A),
          Color(0xFFC4245A),
          Color(0xFFE596AE),
          Color(0xFFF3C6D1),
          Color(0xFFFBE9EC),
        ];
}

String dashDays(int n) =>
    (n == 1 ? 'dashboards.day' : 'dashboards.days').tr(namedArgs: {'n': '$n'});

String _num(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

TextStyle _style(
  double size, {
  TextStyle base = ZFont.regular,
  Color? color,
  double? height,
}) => base.copyWith(
  fontSize: size,
  height: height ?? 1.25,
  color: color ?? ZColors.ink,
);

TextPainter _paintText(
  String text, {
  double size = 11,
  Color? color,
  TextStyle base = ZFont.regular,
  double? maxWidth,
  int maxLines = 1,
}) => TextPainter(
  text: TextSpan(
    text: text,
    style: _style(size, base: base, color: color ?? ZColors.ink2),
  ),
  textDirection: ui.TextDirection.ltr,
  maxLines: maxLines,
  ellipsis: '…',
)..layout(maxWidth: maxWidth ?? double.infinity);

/// One dashboard tile: a white rounded box with a small title, then the drawing. [frosted] is the see-through
/// glass (white, or the dark card's colour in dark mode) of the rows on the "Treatments" dashboard, for a tile that sits on a photograph. Screen readers get
/// [a11y] in place of the drawing.
class DashTile extends StatelessWidget {
  const DashTile({
    super.key,
    required this.title,
    required this.a11y,
    required this.child,
    this.trailing,
    this.frosted = false,
    this.grey = false,
    this.titleLines,
    this.onTap,
  });

  final String title;
  final String a11y;

  /// Juno's grey card (no outline, corners of 20), on Today since 21 Dec 2026 (owner: "Cards like Juno, keep
  /// tab bar"). The welcome photos keep the frosted tile and Charts the white one: those are her dashboards.
  final bool grey;
  final Widget child;

  /// Small raspberry words at the end of the title line ("Last 12 weeks").
  final String? trailing;
  final bool frosted;

  /// Keeps the title this many lines tall, so tiles side by side line up.
  final int? titleLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(grey ? 20 : ZRadii.row);
    final titleStyle = _style(13.5, base: ZFont.medium, height: 17 / 13.5);
    Widget heading = Txt(
      title,
      maxScale: 1.2,
      maxLines: titleLines ?? 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
    if (titleLines != null) {
      heading = SizedBox(
        height: 17.0 * titleLines!,
        child: Align(alignment: Alignment.topLeft, child: heading),
      );
    }
    Widget box = DecoratedBox(
      decoration: BoxDecoration(
        color: frosted
            ? DashColors.glass
            : (grey ? ZColors.sunken : ZColors.surface),
        borderRadius: radius,
        border: grey
            ? null
            : Border.all(
                color: frosted ? DashColors.glassEdge : ZColors.hairline,
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: heading),
                if (trailing != null) ...[
                  const SizedBox(width: ZSpace.xs),
                  Txt(
                    trailing!,
                    maxScale: 1.2,
                    style: _style(
                      12,
                      color: DashColors.raspberry,
                      height: 17 / 12,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
    if (frosted) {
      box = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: box,
        ),
      );
    }
    final tile = Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: '$title. $a11y',
      child: ExcludeSemantics(child: box),
    );
    if (onTap == null) return tile;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: tile,
    );
  }
}

/// A small coloured mark and its words: the key under a chart.
class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label, this.round = true});
  final Color color;
  final String label;
  final bool round;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(round ? 4 : 2),
          border: Border.all(color: ZColors.ink.withValues(alpha: 0.12)),
        ),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Txt(
          label,
          maxScale: 1.2,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _style(11.5, color: ZColors.ink2),
        ),
      ),
    ],
  );
}

// ---- highest pain each day, last 7 days against the 7 before (week_lines) -----------------------------

/// "Pain over time": the highest pain number of the last 7 days as the headline, then a smooth line for the last
/// 7 days over a grey line for the 7 before. A day with no number breaks the line. Draws nothing when the last
/// 7 days hold no pain number.
class WeekLinesTile extends StatelessWidget {
  const WeekLinesTile({
    super.key,
    required this.week,
    this.frosted = false,
    this.grey = false,
    this.chartHeight = 150,
    this.onTap,
  });

  final DashWeek week;
  final bool frosted;

  /// Juno's grey card: see [DashTile.grey].
  final bool grey;
  final double chartHeight;
  final VoidCallback? onTap;

  static int _weekday(String key) {
    final p = parseKey(key);
    return DateTime.utc(p.y, p.m0 + 1, p.d).weekday - 1; // 0 = Monday
  }

  @override
  Widget build(BuildContext context) {
    final top = week.highest;
    if (top == null) return const SizedBox.shrink();
    final before = week.highestBefore;
    final names = 'dashboards.weekdays'.tr().split(' ');
    final days = [
      for (final d in week.dates) names.length == 7 ? names[_weekday(d)] : '',
    ];
    String? change;
    if (before != null) {
      final d = top - before;
      change = d == 0
          ? 'dashboards.week_same'.tr()
          : (d > 0 ? 'dashboards.week_higher' : 'dashboards.week_lower').tr(
              namedArgs: {'n': _num(d.abs())},
            );
    }
    String spoken(List<num?> values) => [
      for (var i = 0; i < values.length; i++)
        '${days[i]} ${values[i] == null ? 'dashboards.no_number'.tr() : _num(values[i]!)}',
    ].join(', ');
    final a11y = [
      'dashboards.week_a11y'.tr(
        namedArgs: {'top': _num(top), 'now': spoken(week.now)},
      ),
      if (week.hasBefore)
        'dashboards.week_a11y_before'.tr(
          namedArgs: {'before': spoken(week.before)},
        ),
    ].join(' ');
    return DashTile(
      title: 'dashboards.week_title'.tr(),
      a11y: a11y,
      frosted: frosted,
      grey: grey,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt.rich(
            TextSpan(
              children: [
                TextSpan(text: _num(top)),
                TextSpan(
                  text: 'dashboards.week_highest'.tr(),
                  style: _style(15, base: ZFont.semibold, color: ZColors.ink2),
                ),
              ],
            ),
            maxScale: 1.2,
            style: _style(27, base: ZFont.bold, height: 1.1),
          ),
          if (change != null) ...[
            const SizedBox(height: 2),
            Txt(
              change,
              maxScale: 1.2,
              style: _style(11.5, color: ZColors.ink2),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: ZSpace.sm,
            runSpacing: 4,
            children: [
              _Dot(
                color: DashColors.raspberry,
                label: 'dashboards.last_7'.tr(),
              ),
              if (week.hasBefore)
                _Dot(
                  color: DashColors.beforeLine,
                  label: 'dashboards.before_7'.tr(),
                ),
            ],
          ),
          const SizedBox(height: 8),
          RepaintBoundary(
            child: SizedBox(
              height: chartHeight,
              width: double.infinity,
              child: CustomPaint(painter: _WeekLinesPainter(week, days)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A smooth line through [p] that never swings above or below the numbers it joins (the same monotone curve
/// the Python uses, so a 9 is never drawn as a 9.4).
Path _monotone(List<Offset> p) {
  final n = p.length;
  final d = [
    for (var i = 0; i < n - 1; i++)
      (p[i + 1].dy - p[i].dy) / (p[i + 1].dx - p[i].dx),
  ];
  final m = List<double>.filled(n, 0);
  m[0] = d[0];
  m[n - 1] = d[n - 2];
  for (var i = 1; i < n - 1; i++) {
    m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (d[i] == 0) {
      m[i] = 0;
      m[i + 1] = 0;
      continue;
    }
    final a = m[i] / d[i], b = m[i + 1] / d[i];
    final s = a * a + b * b;
    if (s > 9) {
      final t = 3 / math.sqrt(s);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  final path = Path()..moveTo(p[0].dx, p[0].dy);
  for (var i = 0; i < n - 1; i++) {
    final h = p[i + 1].dx - p[i].dx;
    path.cubicTo(
      p[i].dx + h / 3,
      p[i].dy + m[i] * h / 3,
      p[i + 1].dx - h / 3,
      p[i + 1].dy - m[i + 1] * h / 3,
      p[i + 1].dx,
      p[i + 1].dy,
    );
  }
  return path;
}

class _WeekLinesPainter extends CustomPainter {
  _WeekLinesPainter(this.week, this.days);
  final DashWeek week;
  final List<String> days;
  final bool _dark = ZTheme.dark;

  @override
  void paint(Canvas canvas, Size size) {
    const axis = 20.0, top = 6.0;
    final ticks = [_paintText('0'), _paintText('5'), _paintText('10')];
    final plot = Rect.fromLTRB(
      2,
      top,
      size.width - ticks.last.width - 8,
      size.height - axis,
    );
    double y(num v) => plot.bottom - plot.height * v / 10;
    double x(int i) => plot.left + plot.width * i / 6;

    final grid = Paint()
      ..color = DashColors.grid
      ..strokeWidth = 0.8;
    for (var k = 0; k <= 4; k++) {
      final v = k * 2.5;
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), grid);
      if (k.isEven) {
        final t = ticks[k ~/ 2];
        t.paint(canvas, Offset(size.width - t.width, y(v) - t.height / 2));
      }
    }
    for (var i = 0; i < 7 && i < days.length; i++) {
      final t = _paintText(days[i], size: 10.5);
      final dx = i == 0
          ? plot.left
          : i == 6
          ? plot.right - t.width
          : x(i) - t.width / 2;
      t.paint(canvas, Offset(dx, size.height - t.height));
    }

    void line(List<num?> values, Color color, double width) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      var i = 0;
      while (i < values.length) {
        if (values[i] == null) {
          i++;
          continue;
        }
        var j = i;
        while (j + 1 < values.length && values[j + 1] != null) {
          j++;
        }
        if (j == i) {
          // A day on its own: a dot, joined to nothing.
          canvas.drawCircle(
            Offset(x(i), y(values[i]!)),
            width * 1.2,
            Paint()..color = color,
          );
        } else {
          canvas.drawPath(
            _monotone([
              for (var k = i; k <= j; k++) Offset(x(k), y(values[k]!)),
            ]),
            paint,
          );
        }
        i = j + 1;
      }
    }

    line(week.before, DashColors.beforeLine, 1.8);
    line(week.now, DashColors.raspberry, 2.4);

    // A dotted line at the first day's number, with the number on it.
    final first = week.now.isEmpty ? null : week.now.first;
    if (first != null) {
      final dots = Paint()
        ..color = ZColors.ink2
        ..strokeWidth = 0.7;
      for (var dx = plot.left; dx < plot.right; dx += 5) {
        canvas.drawLine(
          Offset(dx, y(first)),
          Offset(math.min(dx + 2, plot.right), y(first)),
          dots,
        );
      }
      final t = _paintText('${_num(first)}/10', size: 10.5, color: ZColors.ink);
      final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          plot.left,
          y(first) - t.height / 2 - 3,
          t.width + 12,
          t.height + 6,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(box, Paint()..color = DashColors.tag);
      t.paint(canvas, Offset(plot.left + 6, y(first) - t.height / 2));
    }
  }

  @override
  bool shouldRepaint(_WeekLinesPainter old) =>
      old._dark != _dark ||
      !identical(old.week, week) ||
      old.days.join() != days.join();
}

// ---- one count, the 12 weeks before beside the last 12 weeks (pair_columns) ---------------------------

/// Two columns with the number inside: grey for the 12 weeks before, burgundy for the last 12 weeks, and a pill
/// above with the change as a plain count of days. With [showBefore] off (her record does not reach back that
/// far) only the last 12 weeks are drawn. Draws nothing when there is nothing to count.
class PairColumnsTile extends StatelessWidget {
  const PairColumnsTile({
    super.key,
    required this.title,
    required this.before,
    required this.now,
    this.showBefore = true,
    this.frosted = false,
    this.height = 150,
  });

  final String title;
  final int before;
  final int now;
  final bool showBefore;
  final bool frosted;

  /// Height of the drawing (the tallest column and the pill above it).
  final double height;

  @override
  Widget build(BuildContext context) {
    final pair = showBefore;
    if (now == 0 && (!pair || before == 0)) return const SizedBox.shrink();
    const least = 56.0;
    final most = math.max(math.max(pair ? before : 0, now), 1);
    final room = math.max(least, height - 30);
    double tall(int v) => math.max(least, room * v / most);

    Widget column(int v, String name, Color fill, Color fg) => Container(
      height: tall(v),
      padding: const EdgeInsets.fromLTRB(7, 6, 5, 4),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Txt(
              name,
              maxScale: 1,
              maxLines: 1,
              style: _style(10, color: fg, height: 1.2),
            ),
          ),
          Txt(
            '$v',
            maxScale: 1,
            maxLines: 1,
            style: _style(22, color: fg, height: 1.1),
          ),
        ],
      ),
    );

    final diff = now - before;
    final pill = diff == 0
        ? 'dashboards.no_change'.tr()
        : (diff > 0 ? 'dashboards.more' : 'dashboards.fewer').tr(
            namedArgs: {'days': dashDays(diff.abs())},
          );
    return DashTile(
      title: title,
      titleLines: 2,
      frosted: frosted,
      a11y: pair
          ? 'dashboards.pair_a11y'.tr(
              namedArgs: {'before': dashDays(before), 'now': dashDays(now)},
            )
          : 'dashboards.pair_a11y_now'.tr(namedArgs: {'now': dashDays(now)}),
      child: SizedBox(
        height: room + 30,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (pair) ...[
              Expanded(
                child: column(
                  before,
                  'dashboards.col_before'.tr(),
                  DashColors.before,
                  ZColors.ink,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (pair) ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DashColors.pill,
                          borderRadius: BorderRadius.circular(ZRadii.pill),
                          border: Border.all(color: ZColors.ink2, width: 0.8),
                        ),
                        child: Txt(
                          pill,
                          maxScale: 1,
                          maxLines: 1,
                          style: _style(11, height: 1.3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  column(
                    now,
                    'dashboards.col_now'.tr(),
                    DashColors.burgundy,
                    DashColors.onBurgundy,
                  ),
                ],
              ),
            ),
            if (!pair) const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ---- days with pain by the pain number entered (ring) -------------------------------------------------

/// An open ring in up to three parts (pain 1 to 3, 4 to 6, 7 to 10) with the total in the middle, and the
/// count of days for each part beside or under it. A part with no days is left out. Draws nothing with no days.
class PainRingTile extends StatelessWidget {
  const PainRingTile({
    super.key,
    required this.bands,
    this.when,
    this.frosted = false,
    this.diameter = 190,
    this.sideLegend = false,
  });

  /// Days at each strength (index = `dashBand`).
  final List<int> bands;

  /// Which dates, at the end of the title line ("Last 12 weeks").
  final String? when;
  final bool frosted;
  final double diameter;

  /// The key beside the ring (a short, wide tile) instead of under it.
  final bool sideLegend;

  static String bandName(int i) => 'dashboards.band'.tr(
    namedArgs: {
      'lo': '${dashBandRanges[i].$1}',
      'hi': '${dashBandRanges[i].$2}',
    },
  );

  @override
  Widget build(BuildContext context) {
    final total = bands.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();
    final colors = DashColors.bands;
    final shown = [
      for (var i = 0; i < bands.length && i < 3; i++)
        if (bands[i] > 0) i,
    ];
    final stroke = diameter * 0.046;
    // The ring is open at the bottom, so its box is shorter than a full circle.
    final ringHeight = diameter / 2 * (1 + math.sin(math.pi / 4)) + stroke;
    final ring = SizedBox(
      width: diameter,
      height: ringHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _RingPainter(
                  [for (final i in shown) bands[i]],
                  [for (final i in shown) colors[i]],
                  stroke,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: diameter,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Txt(
                  'dashboards.ring_total'.tr(),
                  maxScale: 1,
                  style: _style(diameter * 0.062),
                ),
                Txt(
                  '$total',
                  maxScale: 1,
                  style: _style(diameter * 0.19, base: ZFont.bold, height: 1.1),
                ),
                Txt(
                  (total == 1
                          ? 'dashboards.ring_unit_one'
                          : 'dashboards.ring_unit')
                      .tr(),
                  maxScale: 1,
                  style: _style(diameter * 0.058, color: ZColors.ink2),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    Widget entry(int i) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(color: colors[i], label: bandName(i), round: false),
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Txt(
            dashDays(bands[i]),
            maxScale: 1.2,
            style: _style(12.5, base: ZFont.semibold),
          ),
        ),
      ],
    );

    return DashTile(
      title: 'dashboards.ring_title'.tr(),
      trailing: when,
      frosted: frosted,
      a11y: 'dashboards.ring_a11y'.tr(
        namedArgs: {
          'total': dashDays(total),
          'parts': [
            for (final i in shown) '${bandName(i)}: ${dashDays(bands[i])}',
          ].join(', '),
        },
      ),
      child: sideLegend
          ? Row(
              children: [
                ring,
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final i in shown) ...[
                        if (i != shown.first) const SizedBox(height: 8),
                        entry(i),
                      ],
                    ],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ring,
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final i in shown) Expanded(child: entry(i))],
                ),
              ],
            ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.values, this.colors, this.stroke);
  final List<int> values;
  final List<Color> colors;
  final double stroke;
  final bool _dark = ZTheme.dark;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, stroke / 2 + r),
      radius: r,
    );
    const sweep = 270.0, gap = 9.0;
    final total = values.fold(0, (a, b) => a + b);
    final usable = sweep - gap * (values.length - 1);
    // Starts at the lower left and runs clockwise over the top to the lower right.
    var at = 135.0;
    for (var i = 0; i < values.length; i++) {
      final span = usable * values[i] / total;
      canvas.drawArc(
        rect,
        at * math.pi / 180,
        span * math.pi / 180,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      at += span + gap;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old._dark != _dark ||
      old.values.join(',') != values.join(',') ||
      old.stroke != stroke;
}

// ---- pain entries by body area (mix_bars) -------------------------------------------------------------

/// "Where the pain was": one flat bar for the last 12 weeks and one for the 12 before, each cut into blocks by
/// body area, with the number of entries at its end. A bar with nothing in it is not drawn.
class ZoneMixTile extends StatelessWidget {
  const ZoneMixTile({super.key, required this.rows, this.showBefore = true});

  /// Body areas, most named first (`Dashboards.zoneRows`).
  final List<DashRow> rows;
  final bool showBefore;

  @override
  Widget build(BuildContext context) {
    final zones = rows.take(DashColors.zones.length).toList();
    final now = zones.fold(0, (a, r) => a + r.now);
    final before = showBefore ? zones.fold(0, (a, r) => a + r.before) : 0;
    if (now == 0 && before == 0) return const SizedBox.shrink();
    final longest = math.max(now, before);
    final bars = [
      if (now > 0)
        (
          name: 'dashboards.last_12'.tr(),
          total: now,
          counts: [for (final r in zones) r.now],
        ),
      if (before > 0)
        (
          name: 'dashboards.before_12'.tr(),
          total: before,
          counts: [for (final r in zones) r.before],
        ),
    ];
    String entries(int n) =>
        (n == 1 ? 'dashboards.entry' : 'dashboards.entries').tr(
          namedArgs: {'n': '$n'},
        );
    final a11y = [
      for (final b in bars)
        '${b.name}: ${[for (var i = 0; i < zones.length; i++)
          if (b.counts[i] > 0) '${zones[i].label} ${entries(b.counts[i])}'].join(', ')}',
    ].join('. ');
    return DashTile(
      title: 'dashboards.zones_title'.tr(),
      a11y: '${'dashboards.zones_sentence'.tr()} $a11y.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt(
            'dashboards.zones_sentence'.tr(),
            maxScale: 1.2,
            style: _style(11.5, color: ZColors.ink2),
          ),
          const SizedBox(height: 10),
          for (final b in bars)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Txt(
                      b.name,
                      maxScale: 1,
                      maxLines: 2,
                      style: _style(11.5),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: b.total / longest,
                        child: SizedBox(
                          height: 24,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < zones.length; i++)
                                if (b.counts[i] > 0)
                                  Expanded(
                                    flex: b.counts[i],
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        right: 1.5,
                                      ),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: DashColors.zones[i],
                                          border: i == 5
                                              ? Border.all(
                                                  color: DashColors.before,
                                                  width: 0.6,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 38,
                    child: Txt(
                      '${b.total}',
                      maxScale: 1,
                      textAlign: TextAlign.right,
                      style: _style(18, height: 1.1),
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: ZSpace.md,
            runSpacing: 4,
            children: [
              for (var i = 0; i < zones.length; i++)
                if (zones[i].now > 0 || (showBefore && zones[i].before > 0))
                  _Dot(
                    color: DashColors.zones[i],
                    label: zones[i].label,
                    round: false,
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- counts for the last 12 weeks over the 12 before (paired_bars) ------------------------------------

/// Rows of two thin bars: raspberry for the last 12 weeks over grey for the 12 before, with the count and the
/// change (a plain count, in ink) at the end of the first. A row with nothing in it is left out.
class PairedBarsTile extends StatelessWidget {
  const PairedBarsTile({
    super.key,
    required this.title,
    required this.rows,
    this.showBefore = true,
  });

  final String title;
  final List<DashRow> rows;
  final bool showBefore;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final r in rows)
        if (r.now > 0 || (showBefore && r.before > 0)) r,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    // The words the painter writes when a row's two counts are the same.
    final same = 'dashboards.no_change'.tr();
    final a11y = [
      for (final r in shown)
        showBefore
            ? 'dashboards.bars_a11y'.tr(
                namedArgs: {
                  'label': r.label,
                  'now': '${r.now}',
                  'before': '${r.before}',
                },
              )
            : 'dashboards.bars_a11y_now'.tr(
                namedArgs: {'label': r.label, 'now': '${r.now}'},
              ),
    ].join('. ');
    return DashTile(
      title: title,
      a11y: '$a11y.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: SizedBox(
              height: shown.length * 46.0 + 22,
              width: double.infinity,
              child: CustomPaint(
                painter: _PairedBarsPainter(shown, same, showBefore),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: ZSpace.sm,
            runSpacing: 4,
            children: [
              _Dot(
                color: DashColors.raspberry,
                label: 'dashboards.last_12'.tr(),
              ),
              if (showBefore)
                _Dot(
                  color: DashColors.beforeBar,
                  label: 'dashboards.before_12'.tr(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PairedBarsPainter extends CustomPainter {
  _PairedBarsPainter(this.rows, this.same, this.showBefore);
  final List<DashRow> rows;

  /// The words for "no change".
  final String same;
  final bool showBefore;
  final bool _dark = ZTheme.dark;

  @override
  void paint(Canvas canvas, Size size) {
    final labelWidth = size.width * 0.32;
    final plot = Rect.fromLTRB(labelWidth, 0, size.width - 6, size.height - 20);
    var top = 1;
    for (final r in rows) {
      top = math.max(top, math.max(r.now, showBefore ? r.before : 0));
    }
    final step = top <= 10
        ? 2
        : top <= 25
        ? 5
        : top <= 50
        ? 10
        : top <= 100
        ? 20
        : 50;
    final most = (top * 1.5 / step).ceil() * step;
    double x(num v) => plot.left + plot.width * v / most;

    final grid = Paint()
      ..color = DashColors.grid
      ..strokeWidth = 0.8;
    for (var v = 0; v <= most; v += step) {
      canvas.drawLine(Offset(x(v), plot.top), Offset(x(v), plot.bottom), grid);
      final t = _paintText('$v', size: 10.5);
      t.paint(canvas, Offset(x(v) - t.width / 2, size.height - t.height));
    }

    final rowHeight = plot.height / rows.length;
    void bar(int v, double y, Color color) {
      if (v <= 0) return;
      final a = x(0) + 4;
      canvas.drawLine(
        Offset(a, y),
        Offset(math.max(x(v) - 4, a), y),
        Paint()
          ..color = color
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }

    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      final mid = plot.top + rowHeight * (i + 0.5);
      final name = _paintText(
        r.label,
        size: 11.5,
        color: ZColors.ink,
        maxWidth: labelWidth - 8,
        maxLines: 2,
      );
      name.paint(canvas, Offset(0, mid - name.height / 2));
      final upper = showBefore ? mid - 6 : mid;
      if (showBefore) bar(r.before, mid + 6, DashColors.beforeBar);
      bar(r.now, upper, DashColors.raspberry);
      if (r.now > 0) {
        final value = _paintText(
          '${r.now}',
          size: 12,
          color: ZColors.ink,
          base: ZFont.bold,
        );
        value.paint(canvas, Offset(x(r.now) + 6, upper - value.height / 2));
        if (showBefore) {
          // The change as a count, in ink: a small drawn triangle (up = more entries) and the number.
          final diff = r.now - r.before;
          final m = _paintText(diff == 0 ? same : '${diff.abs()}', size: 10);
          final arrow = diff == 0 ? 0.0 : 9.0;
          final dx = x(r.now) + 6 + value.width + 6;
          if (dx + arrow + m.width <= size.width) {
            if (diff != 0) {
              final up = diff > 0;
              final tip = upper + (up ? -3.2 : 3.2);
              final base = upper + (up ? 2.8 : -2.8);
              canvas.drawPath(
                Path()
                  ..moveTo(dx + 3, tip)
                  ..lineTo(dx + 6.2, base)
                  ..lineTo(dx - 0.2, base)
                  ..close(),
                Paint()..color = ZColors.ink2,
              );
            }
            m.paint(canvas, Offset(dx + arrow, upper - m.height / 2));
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PairedBarsPainter old) =>
      old._dark != _dark ||
      !identical(old.rows, rows) ||
      old.showBefore != showBefore;
}
