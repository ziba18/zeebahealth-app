// Day-by-day strip for the doctor document (on screen; the PDF draws the same thing in the shared summary.dart
// _stripSvg). Port of rn_legacy/components/zeeba/doctor/HeatStrip.tsx, drawn with a CustomPainter per row.
// Each day with a note is one severity-ramp cell with Sam's highest number inside (a dot when she gave no number).
// Blank = nothing logged. Bleeding is a continuous solid clay underline per run of days; spotting a thin dashed
// clay underline — told apart by shape, never a tint (a tint prints the same grey as a low-strength cell in B/W).
//   page  — 31 days per row, mirrors the A4 page.
//   weeks — the readable sizes (full-size preview, Show on screen): one row per week across the full width, and
//           runs of weeks with nothing logged collapse into one line ("No entries 3–16 Aug"). A bleeding/spotting
//           day with no note gets a faint empty cell outline, so its underline clearly belongs to that row.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

/// '#RRGGBB' (DocColors / docSeverity) → Color.
Color docColor(String hex) =>
    Color(int.parse('FF${hex.substring(1)}', radix: 16));

/// Colours the strip draws with. Default = paper (DocColors). The dashboard passes the app's own palette.
class StripPalette {
  const StripPalette({
    required this.ink,
    required this.ink2,
    required this.borderStrong,
    required this.hairline,
    required this.white,
    required this.clay,
    required this.sev,
  });
  final Color ink, ink2, borderStrong, hairline, white, clay;
  final ({Color bg, Color fg}) Function(num n) sev;
}

({Color bg, Color fg}) _paperSev(num n) {
  final s = docSeverity(n);
  return (bg: docColor(s.bg), fg: docColor(s.fg));
}

/// Paper: always ink on white, whatever the app's appearance.
final paperPalette = StripPalette(
  ink: docColor(DocColors.ink),
  ink2: docColor(DocColors.ink2),
  borderStrong: docColor(DocColors.borderStrong),
  hairline: docColor(DocColors.hairline),
  white: docColor(DocColors.white),
  clay: docColor(DocColors.clay),
  sev: _paperSev,
);

enum StripMode { page, weeks }

class _Geometry {
  const _Geometry({
    required this.labelW,
    required this.col,
    required this.cell,
    required this.band,
    required this.digit,
    required this.label,
    required this.radius,
    required this.dot,
    required this.stroke,
    required this.ghost,
  });
  final double labelW;

  /// Column pitch (cell + space between cells).
  final double col;
  final double cell, band, digit, label, radius, dot;

  /// Scale for the spotting stroke / dash (1 on the page).
  final double stroke;

  /// Draw a faint empty cell on bleeding/spotting days with no note.
  final bool ghost;

  @override
  bool operator ==(Object o) =>
      o is _Geometry &&
      o.labelW == labelW &&
      o.col == col &&
      o.cell == cell &&
      o.band == band &&
      o.digit == digit &&
      o.label == label &&
      o.radius == radius &&
      o.dot == dot &&
      o.stroke == stroke &&
      o.ghost == ghost;

  @override
  int get hashCode => Object.hash(
    labelW,
    col,
    cell,
    band,
    digit,
    label,
    radius,
    dot,
    stroke,
    ghost,
  );
}

/// Draws a dashed horizontal line from [x1] to [x2] at [y].
void paintDashedLine(
  Canvas canvas,
  double x1,
  double x2,
  double y,
  Paint paint,
  List<double> dash,
) {
  var x = x1;
  var on = true;
  var i = 0;
  while (x < x2) {
    final len = dash[i % dash.length];
    final end = math.min(x + len, x2);
    if (on) canvas.drawLine(Offset(x, y), Offset(end, y), paint);
    x = end;
    on = !on;
    i++;
  }
}

void _paintText(
  Canvas canvas,
  String text,
  TextStyle style,
  Offset baselineAt, {
  bool center = false,
}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final dx = center ? baselineAt.dx - tp.width / 2 : baselineAt.dx;
  final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  tp.paint(canvas, Offset(dx, baselineAt.dy - base));
  tp.dispose();
}

class _RowPainter extends CustomPainter {
  _RowPainter(this.row, this.g, this.c);
  final List<HeatDay> row;
  final _Geometry g;
  final StripPalette c;

  double _cx(int i) => g.labelW + i * g.col + (g.col - g.cell) / 2;
  double _runW(int a, int b) => _cx(b) + g.cell - _cx(a);

  @override
  void paint(Canvas canvas, Size size) {
    if (row.isEmpty) return;
    final lineY = g.cell + 2;
    // SVG text y is the baseline.
    _paintText(
      canvas,
      formatShortDate(row[0].date, YearMode.never),
      TextStyle(fontSize: g.label, color: c.ink2, fontWeight: FontWeight.w400),
      Offset(0, g.cell / 2 + g.label * 0.35),
    );
    canvas.drawRect(
      Rect.fromLTWH(_cx(0), g.cell + 0.75, _runW(0, row.length - 1), 0.5),
      Paint()..color = c.borderStrong,
    );
    final r = Radius.circular(g.radius);
    for (var i = 0; i < row.length; i++) {
      final d = row[i];
      final x = _cx(i);
      if (!d.logged) {
        if (g.ghost && (d.bleeding || d.spotting)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 0.5, 0.5, g.cell - 1, g.cell - 1),
              r,
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = c.hairline,
          );
        }
        continue;
      }
      if (d.value != null) {
        final s = c.sev(d.value!);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, g.cell, g.cell),
          r,
        );
        canvas.drawRRect(rect, Paint()..color = s.bg);
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.4
            ..color = c.borderStrong,
        );
        _paintText(
          canvas,
          jsNum(d.value!),
          TextStyle(
            fontSize: g.digit,
            color: s.fg,
            fontWeight: FontWeight.w500,
          ),
          Offset(x + g.cell / 2, g.cell / 2 + g.digit * 0.36),
          center: true,
        );
      } else {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 0.5, 0.5, g.cell - 1, g.cell - 1),
          r,
        );
        canvas.drawRRect(rect, Paint()..color = c.white);
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = c.borderStrong,
        );
        canvas.drawCircle(
          Offset(x + g.cell / 2, g.cell / 2),
          g.dot,
          Paint()..color = c.ink,
        );
      }
    }
    for (final (a, b) in bleedRuns(row)) {
      canvas.drawRect(
        Rect.fromLTWH(_cx(a), lineY, _runW(a, b), g.band),
        Paint()..color = c.clay,
      );
    }
    final spot = Paint()
      ..color = c.clay
      ..strokeWidth = spotStroke * g.stroke;
    for (final (a, b) in bleedRuns(row, spotting: true)) {
      paintDashedLine(
        canvas,
        _cx(a),
        _cx(a) + _runW(a, b),
        lineY + g.band / 2,
        spot,
        [for (final n in spotDash) n * g.stroke],
      );
    }
  }

  @override
  bool shouldRepaint(_RowPainter old) =>
      !identical(old.row, row) || old.g != g || old.c != c;
}

class _Row extends StatelessWidget {
  const _Row({
    required this.row,
    required this.g,
    required this.width,
    required this.c,
  });
  final List<HeatDay> row;
  final _Geometry g;
  final double width;
  final StripPalette c;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, g.cell + g.band + 4),
    painter: _RowPainter(row, g, c),
  );
}

sealed class _WeekBlock {}

class _WeekRow extends _WeekBlock {
  _WeekRow(this.row);
  final List<HeatDay> row;
}

class _WeekGap extends _WeekBlock {
  _WeekGap(this.from, this.to);
  final String from;
  String to;
}

/// Weeks → rows, with runs of empty weeks collapsed to one line.
List<_WeekBlock> _weekBlocks(List<HeatDay> days) {
  final out = <_WeekBlock>[];
  for (final row in stripRows(days, 7)) {
    final empty = !row.any((d) => d.logged || d.bleeding || d.spotting);
    final last = out.isEmpty ? null : out.last;
    if (empty && last is _WeekGap) {
      last.to = row.last.date;
    } else if (empty) {
      out.add(_WeekGap(row.first.date, row.last.date));
    } else {
      out.add(_WeekRow(row));
    }
  }
  return out;
}

/// Screen-reader summary of a strip: "Day-by-day strip, …. 12 days with a note, 5 days with bleeding logged."
String stripA11yLabel(
  HeatStripModel strip, {
  String key = 'doctor.strip_a11y',
}) {
  int count(bool Function(HeatDay d) f) => strip.days.where(f).length;
  final spot = count((d) => d.spotting);
  final base = key.tr(
    namedArgs: {
      'label': strip.label,
      'notes': '${count((d) => d.logged)}',
      'bleeding': '${count((d) => d.bleeding)}',
    },
  );
  return spot > 0
      ? 'doctor.strip_a11y_spot'.tr(namedArgs: {'base': base, 'n': '$spot'})
      : '$base.';
}

class HeatStrip extends StatelessWidget {
  const HeatStrip({
    super.key,
    required this.strip,
    required this.width,
    this.mode = StripMode.page,
    this.textSize = 15,
    this.palette,
  });

  final HeatStripModel strip;
  final double width;
  final StripMode mode;

  /// Meta text size in weeks mode.
  final double textSize;
  final StripPalette? palette;

  @override
  Widget build(BuildContext context) {
    final c = palette ?? paperPalette;
    final label = stripA11yLabel(strip);

    if (mode == StripMode.page) {
      const labelW = 36.0;
      final col = (width - labelW) / 31;
      final g = _Geometry(
        labelW: labelW,
        col: col,
        cell: col - 2,
        band: 3,
        digit: PageType.stripDigit.toDouble(),
        label: PageType.stripLabel,
        radius: 2,
        dot: 1.6,
        stroke: 1,
        ghost: false,
      );
      final rows = stripRows(strip.days, 31);
      return Semantics(
        label: label,
        container: true,
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _Row(row: rows[i], g: g, width: width, c: c),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Columns stretch across the full width; cells stay square (capped) and centred in their column.
    final labelW = (textSize * 4.2).roundToDouble();
    final col = (width - labelW) / 7;
    final cell = math.min(textSize * 2.6, col - 4);
    final g = _Geometry(
      labelW: labelW,
      col: col,
      cell: cell,
      band: math.max(3, (textSize / 4).roundToDouble()),
      digit: (cell * 0.45).roundToDouble(),
      label: textSize,
      radius: 4,
      dot: 3,
      stroke: math.max(1, textSize / 10),
      ghost: true,
    );
    final gap = (textSize * 0.8).roundToDouble();
    final blocks = _weekBlocks(strip.days);
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < blocks.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                switch (blocks[i]) {
                  _WeekRow(:final row) => _Row(
                    row: row,
                    g: g,
                    width: width,
                    c: c,
                  ),
                  _WeekGap(:final from, :final to) => Text(
                    'doctor.no_entries'.tr(
                      namedArgs: {'range': formatRange(from, to)},
                    ),
                    style: TextStyle(
                      fontSize: textSize,
                      height: 1.35,
                      color: c.ink2,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                },
              ],
            ],
          ),
        ),
      ),
    );
  }
}
