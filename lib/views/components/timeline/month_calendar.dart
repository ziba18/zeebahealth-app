// Month grid for Evidence → Calendar and the period tracker. Logged states only (Apple-style grammar), never
// predictions:
//   bleeding  = 36 solid clay circle, white 600 numeral; consecutive days join into one clay
//               capsule (square inner edges, round at run ends, breaking at week rows) — a period
//               reads as one span, not six events
//   spotting  = 36 clay hatched outline (1.5), clay numeral on a clear disc (hatch never crosses it)
//   future    = ink3 numeral, no press state (unless something is logged there)
//   any note  = 5 dot under the day
//   today     = 1.5 ring
// Empty days are plain. No streaks, no "missed" states, no animation.
// Port of rn_legacy/components/zeeba/timeline/MonthCalendar.tsx. Each day's disc, band, ring, hatch and dot are
// one CustomPainter; the grid sits in a RepaintBoundary so scrolling the page never repaints it.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/timeline_bloc.dart'
    show DayBleeding, DayEstimate, DayMark;
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../period/cycle_ring.dart' show phaseOn;

const _ring = 1.5;

/// The spoken label for one day: "Fri 18 Sep 2026, bleeding logged, 1 note, at worst 7 out of 10".
String dayA11yLabel(String key, DayMark? mark, bool isToday) {
  final parts = [formatDay(key, YearMode.always)];
  if (isToday) parts.add('timeline.cal_today'.tr());
  if (mark?.bleeding == DayBleeding.bleeding) {
    parts.add('timeline.cal_bleeding'.tr());
  } else if (mark?.bleeding == DayBleeding.spotting) {
    parts.add('timeline.cal_spotting'.tr());
  } else if (mark?.bleeding == DayBleeding.noneFlow) {
    parts.add('timeline.cal_none_flow'.tr());
  }
  if ((mark?.notes ?? 0) > 0) parts.add(notesLabel(mark!.notes));
  if (mark?.worst != null) {
    parts.add('timeline.cal_worst'.tr(namedArgs: {'n': jsNum(mark!.worst!)}));
  }
  if (mark?.estimate == DayEstimate.period) {
    parts.add('timeline.cal_est_period'.tr());
  } else if (mark?.estimate == DayEstimate.ovulation) {
    parts.add('timeline.cal_est_ovulation'.tr());
  }
  // The Cycle layer: her day first (a count), then the textbook phase in the cycle ring's words.
  final cycleDay = mark?.cycleDay;
  if (cycleDay != null) {
    parts.add('timeline.cal_cycle_day'.tr(namedArgs: {'n': '$cycleDay'}));
    final phase = phaseOn(cycleDay);
    if (phase != null) {
      parts.add(
        'timeline.cal_cycle_phase'.tr(
          namedArgs: {'phase': phase.name.toLowerCase()},
        ),
      );
    }
  }
  return parts.join(', ');
}

class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.year,
    required this.month0,
    required this.marks,
    required this.onPrev,
    required this.onNext,
    required this.onDayPressed,
    this.dayHint,
  });

  final int year;
  final int month0;
  final Map<String, DayMark> marks;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<String> onDayPressed;

  /// What a tap does, for screen readers. Defaults to opening the day.
  final String? dayHint;

  @override
  Widget build(BuildContext context) {
    final today = todayKey();
    final width = MediaQuery.sizeOf(context).width;
    // Narrow phones (320): "September 2026" at title size wraps to two lines between the arrows.
    final narrow = width < 360;
    // Seven columns must stay clear of each other: at the 200% browser zoom widths (under ~280 px) the discs shrink.
    final disc = width < 280 ? 28.0 : 36.0;
    final offset = firstWeekdayOffset(year, month0);
    final days = daysInMonth(year, month0);
    final cells = <int?>[
      ...List.filled(offset, null),
      for (var i = 1; i <= days; i++) i,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    bool solidOn(int? d) =>
        d != null &&
        marks[toKey(year, month0, d)]?.bleeding == DayBleeding.bleeding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.xs),
          child: Row(
            children: [
              ZIconButton(
                icon: 'chevron-left',
                color: ZColors.accent,
                label: 'timeline.prev_month'.tr(),
                onPressed: onPrev,
              ),
              Expanded(
                child: Txt(
                  '${monthNames[month0]} $year',
                  variant: TxtVariant.title,
                  header: true,
                  textAlign: TextAlign.center,
                  style: narrow
                      ? const TextStyle(fontSize: 20, height: 26 / 20)
                      : null,
                ),
              ),
              ZIconButton(
                icon: 'chevron-right',
                color: ZColors.accent,
                label: 'timeline.next_month'.tr(),
                onPressed: onNext,
              ),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in weekdayLetters)
                Expanded(
                  child: SizedBox(
                    height: 28,
                    child: Center(child: Txt(w, variant: TxtVariant.caption)),
                  ),
                ),
            ],
          ),
        ),
        RepaintBoundary(
          child: Column(
            children: [
              for (var r = 0; r < cells.length ~/ 7; r++)
                Row(
                  children: [
                    for (var c = 0; c < 7; c++)
                      Expanded(
                        child: () {
                          final d = cells[r * 7 + c];
                          if (d == null) return const SizedBox(height: 56);
                          final key = toKey(year, month0, d);
                          final mark = marks[key];
                          final solid = solidOn(d);
                          final future = key.compareTo(today) > 0;
                          return _DayCell(
                            key: ValueKey('day-$key'),
                            day: d,
                            dayKey: key,
                            mark: mark,
                            disc: disc,
                            isToday: key == today,
                            future: future,
                            joinLeft:
                                solid && c > 0 && solidOn(cells[r * 7 + c - 1]),
                            joinRight:
                                solid && c < 6 && solidOn(cells[r * 7 + c + 1]),
                            disabled: future && !(mark?.hasEntries ?? false),
                            onPressed: () => onDayPressed(key),
                            hint: dayHint ?? 'timeline.cal_hint'.tr(),
                          );
                        }(),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.dayKey,
    required this.mark,
    required this.disc,
    required this.isToday,
    required this.future,
    required this.joinLeft,
    required this.joinRight,
    required this.disabled,
    required this.onPressed,
    required this.hint,
  });

  final int day;
  final String dayKey;
  final DayMark? mark;
  final double disc;
  final bool isToday, future;

  /// Bleeding on the neighbouring day in the same week row → the clay capsule continues that way.
  final bool joinLeft, joinRight;
  final bool disabled;
  final VoidCallback onPressed;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final solid = mark?.bleeding == DayBleeding.bleeding;
    final spotting = mark?.bleeding == DayBleeding.spotting;
    final tint = !solid && !spotting && mark?.worst != null
        ? severityColor(mark!.worst!)
        : null;
    final numColor = solid
        ? ZColors.onClay
        : tint != null
        ? tint.fg
        : spotting
        ? ZColors.clay
        : future
        ? ZColors.ink3
        : ZColors.ink;
    return PressSpring(
      scale: false,
      disabled: disabled,
      onPressed: onPressed,
      semanticsLabel: dayA11yLabel(dayKey, mark, isToday),
      semanticsHint: disabled ? null : hint,
      builder: (context, pressed, _) => SizedBox(
        height: 56,
        child: CustomPaint(
          painter: _DayPainter(
            disc: disc,
            solid: solid,
            spotting: spotting,
            tint: tint?.bg,
            pressed: pressed && !solid && !disabled,
            isToday: isToday,
            joinLeft: joinLeft,
            joinRight: joinRight,
            dot: (mark?.notes ?? 0) > 0,
            // Days past the textbook 28 have no phase, so no bar (the ring has no place for them either).
            phase: mark?.cycleDay == null
                ? null
                : CyclePhaseColors.of(phaseOn(mark!.cycleDay!)?.id),
            phased: mark?.cycleDay != null && phaseOn(mark!.cycleDay!) != null,
            estimate: mark?.estimate,
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: disc,
                height: disc,
                child: Center(
                  child: Txt(
                    '$day',
                    maxScale: 1.4,
                    style: (solid ? ZFont.semibold : ZFont.regular).copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      color: numColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  _DayPainter({
    required this.disc,
    required this.solid,
    required this.spotting,
    required this.tint,
    required this.pressed,
    required this.isToday,
    required this.joinLeft,
    required this.joinRight,
    required this.dot,
    this.phase,
    this.phased = false,
    this.estimate,
  });

  /// An estimated day: a DASHED clay ring (period) or a HOLLOW bar in the ovulation colour. Never solid, so an
  /// estimate cannot be mistaken for something she logged.
  final DayEstimate? estimate;

  final double disc;
  final bool solid, spotting, pressed, isToday, joinLeft, joinRight, dot;
  final Color? tint;

  /// Cycle layer: the textbook phase's colour, drawn as a short bar under the day when [phased].
  final Color? phase;
  final bool phased;

  @override
  void paint(Canvas canvas, Size size) {
    final r = disc / 2;
    final c = Offset(size.width / 2, 4 + r);
    // Clay band joining consecutive bleeding days (behind the discs, same height). -1 overlaps the neighbour:
    // no hairline seam.
    if (joinLeft || joinRight) {
      final left = joinLeft ? -1.0 : c.dx;
      final right = joinRight ? size.width + 1 : c.dx;
      canvas.drawRect(
        Rect.fromLTRB(left, 4, right, 4 + disc),
        Paint()..color = ZColors.clay,
      );
    }
    final fill = solid
        ? ZColors.clay
        : pressed
        ? ZColors.sunken
        : tint;
    if (spotting) _hatch(canvas, c, r);
    if (fill != null) canvas.drawCircle(c, r, Paint()..color = fill);
    // Today ring sits outside a filled/hatched disc so both read.
    if (isToday) {
      final outer = solid || spotting || tint != null;
      canvas.drawCircle(
        c,
        outer ? r + 3 - _ring / 2 : r - _ring / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..color = ZColors.accent,
      );
    }
    if (estimate == DayEstimate.period) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ring
        ..strokeCap = StrokeCap.round
        ..color = ZColors.clay;
      final rect = Rect.fromCircle(center: c, radius: r - _ring / 2);
      const dashes = 14;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          rect,
          i * 2 * math.pi / dashes,
          math.pi / dashes,
          false,
          paint,
        );
      }
    } else if (estimate == DayEstimate.ovulation) {
      final y = 4 + disc + ZSpace.xxs + 2.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, y),
            width: disc * 0.62,
            height: 5,
          ),
          const Radius.circular(2.5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..color = CyclePhaseColors.of('ovulation'),
      );
    }
    if (phased && phase != null) {
      final y = 4 + disc + ZSpace.xxs + 2.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, y),
            width: disc * 0.62,
            height: 5,
          ),
          const Radius.circular(2.5),
        ),
        Paint()..color = phase!,
      );
    }
    if (dot) {
      canvas.drawCircle(
        Offset(c.dx, 4 + disc + ZSpace.xxs + 2.5),
        2.5,
        Paint()..color = ZColors.accent,
      );
    }
  }

  /// Clay outline (1.5) with diagonal hatching in a band inside it; the centre stays clear for the numeral.
  void _hatch(Canvas canvas, Offset c, double r) {
    final outer = r - _ring / 2;
    final inner = r - 6;
    final band = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: c, radius: outer))
      ..addOval(Rect.fromCircle(center: c, radius: inner));
    final line = Paint()
      ..color = ZColors.clay
      ..strokeWidth = 1.25;
    canvas.save();
    canvas.clipPath(band);
    final x0 = c.dx - r, y0 = c.dy - r;
    for (var k = -disc; k <= disc; k += 5) {
      canvas.drawLine(
        Offset(x0 + k, y0 + disc),
        Offset(x0 + k + disc, y0),
        line,
      );
    }
    canvas.restore();
    canvas.drawCircle(
      c,
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ring
        ..color = ZColors.clay,
    );
    // Clear centre for the spotting numeral, so the hatch never runs through the digits.
    canvas.drawCircle(c, math.max(0, inner), Paint()..color = ZColors.canvas);
  }

  @override
  bool shouldRepaint(_DayPainter o) =>
      o.disc != disc ||
      o.solid != solid ||
      o.spotting != spotting ||
      o.tint != tint ||
      o.pressed != pressed ||
      o.isToday != isToday ||
      o.joinLeft != joinLeft ||
      o.joinRight != joinRight ||
      o.dot != dot ||
      o.phase != phase ||
      o.phased != phased ||
      o.estimate != estimate;
}
