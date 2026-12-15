// "Where you are in your cycle": a ring of 28 days with a marker on her day (the cycle ring Flo and Clue use,
// without their predictions). Her day is a fact: days since the first day of the last period she logged. The four
// phases are the textbook 28-day pattern, NOT scaled to her cycle and not a reading of her body, and the words say
// so: "in a textbook cycle, day 12 falls in…", never "you are ovulating", never "fertile". Past day 28 the ring has
// no place for today, and says that. Port of rn_legacy/components/zeeba/period/CycleRing.tsx (drawn with a
// CustomPainter in a RepaintBoundary).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const textbookDays = 28;

class TextbookPhase {
  const TextbookPhase(this.id, this.from, this.to);

  /// 'period' | 'follicular' | 'ovulation' | 'luteal'.
  final String id;
  final int from;
  final int to;

  /// "Period", "Follicular", …
  String get name => 'period.phase_$id'.tr();
}

const phases = [
  TextbookPhase('period', 1, 5),
  TextbookPhase('follicular', 6, 12),
  TextbookPhase('ovulation', 13, 15),
  TextbookPhase('luteal', 16, 28),
];

TextbookPhase? phaseOn(int day) {
  for (final p in phases) {
    if (day >= p.from && day <= p.to) return p;
  }
  return null;
}

/// The sentence under the ring. Always the textbook wording; past day 28 it says the ring has no place for today.
String cycleRingLine(int day, {required bool bleedingToday}) {
  final onRing = day >= 1 && day <= textbookDays;
  if (!onRing) {
    return 'period.ring_off'.tr(namedArgs: {'days': '$textbookDays'});
  }
  final phase = phaseOn(day)!;
  final words = phase.id == 'period'
      ? 'period.ring_the_period'.tr()
      : 'period.ring_the_phase'.tr(
          namedArgs: {'phase': phase.name.toLowerCase()},
        );
  final line = 'period.ring_line'.tr(
    namedArgs: {'days': '$textbookDays', 'day': '$day', 'phase': words},
  );
  // She logged bleeding today: the words use her own record first.
  return bleedingToday && phase.id != 'period'
      ? '${'period.ring_logged_today'.tr()} $line'
      : line;
}

// Drawing box: the ring in the middle, phase names around it.
const _w = 320.0;
const _h = 250.0;
const _r = 84.0;
const _stroke = 18.0;
const _gap = 2.5; // degrees left open at each end of a phase arc
const _perDay = 360 / textbookDays;

class CycleRing extends StatelessWidget {
  const CycleRing({
    super.key,
    required this.day,
    required this.bleedingToday,
    this.bare = false,
  });

  /// Without its own card, for a ring that already sits in one.
  final bool bare;

  /// Days since the first day of her last logged period, counting that day as 1.
  final int day;

  /// She logged bleeding today: the words use her own record first.
  final bool bleedingToday;

  /// The marker is drawn only for days the ring has a place for (1–28).
  bool get hasMarker => day >= 1 && day <= textbookDays;

  @override
  Widget build(BuildContext context) {
    final line = cycleRingLine(day, bleedingToday: bleedingToday);
    final phase = hasMarker ? phaseOn(day) : null;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: 'period.ring_a11y'.tr(
            namedArgs: {'day': '$day', 'line': line},
          ),
          excludeSemantics: true,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 300,
                maxWidth: 300 * _w / _h,
              ),
              child: AspectRatio(
                aspectRatio: _w / _h,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _RingPainter(
                      day: day,
                      marker: hasMarker,
                      phaseId: phase?.id,
                      phaseNames: {for (final p in phases) p.id: p.name},
                      dayWord: 'period.ring_day'.tr(),
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.4),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ZSpace.xs),
        Txt(
          line,
          variant: TxtVariant.secondary,
          color: ZColors.ink,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: ZSpace.xs),
        Txt(
          'period.ring_caveat'.tr(),
          variant: TxtVariant.caption,
          color: ZColors.ink2,
          textAlign: TextAlign.center,
        ),
      ],
    );
    return bare
        ? body
        : ZCard(padding: const EdgeInsets.all(ZSpace.md), child: body);
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.day,
    required this.marker,
    required this.phaseId,
    required this.phaseNames,
    required this.dayWord,
    required this.textScaler,
  });

  final int day;
  final bool marker;
  final String? phaseId;
  final Map<String, String> phaseNames;
  final String dayWord;
  final TextScaler textScaler;

  static const _cx = _w / 2, _cy = _h / 2;

  /// A point on a circle of radius r; 0° is the top, angles run clockwise.
  Offset _at(double deg, [double r = _r]) {
    final rad = (deg - 90) * math.pi / 180;
    return Offset(_cx + r * math.cos(rad), _cy + r * math.sin(rad));
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at,
    TextStyle style, {
    TextAlign align = TextAlign.center,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: ui.TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    // `at` is the SVG text anchor point on the baseline.
    final dx = switch (align) {
      TextAlign.left || TextAlign.start => at.dx,
      TextAlign.right || TextAlign.end => at.dx - tp.width,
      _ => at.dx - tp.width / 2,
    };
    final baseline = tp.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    tp.paint(canvas, Offset(dx, at.dy - baseline));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _w, size.height / _h);
    final rect = Rect.fromCircle(center: const Offset(_cx, _cy), radius: _r);
    for (final p in phases) {
      final from = (p.from - 1) * _perDay + _gap;
      final to = p.to * _perDay - _gap;
      final here = phaseId == p.id;
      // Each phase has its own colour (CyclePhaseColors: clay stays the period's); today's phase is the full
      // one and the other three are quiet. The name beside each arc and the marker still say which is which.
      final color = here
          ? CyclePhaseColors.of(p.id)
          : CyclePhaseColors.quiet(p.id);
      canvas.drawArc(
        rect,
        (from - 90) * math.pi / 180,
        (to - from) * math.pi / 180,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..strokeCap = StrokeCap.round,
      );
      final mid = (from + to) / 2;
      final label = _at(mid, _r + _stroke / 2 + 12);
      final align = (label.dx - _cx).abs() < 40
          ? TextAlign.center
          : label.dx > _cx
          ? TextAlign.left
          : TextAlign.right;
      _text(
        canvas,
        phaseNames[p.id]!,
        Offset(label.dx, label.dy + 4),
        ZFont.regular.copyWith(
          fontSize: 12,
          fontWeight: here ? FontWeight.w700 : FontWeight.w500,
          color: here ? ZColors.ink : ZColors.ink2,
        ),
        align: align,
      );
    }
    if (marker) {
      final dot = _at((day - 0.5) * _perDay);
      canvas.drawCircle(dot, _stroke / 2 + 3, Paint()..color = ZColors.surface);
      canvas.drawCircle(
        dot,
        _stroke / 2 + 3,
        Paint()
          ..color = ZColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    _text(
      canvas,
      dayWord.toUpperCase(),
      const Offset(_cx, _cy - 16),
      ZFont.regular.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: ZColors.ink2,
      ),
    );
    _text(
      canvas,
      '$day',
      const Offset(_cx, _cy + 22),
      ZFont.roundedBold.copyWith(fontSize: 46, color: ZColors.ink),
    );
    if (phaseId != null) {
      _text(
        canvas,
        phaseNames[phaseId]!,
        const Offset(_cx, _cy + 42),
        ZFont.regular.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ZColors.ink2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.day != day ||
      o.marker != marker ||
      o.phaseId != phaseId ||
      o.dayWord != dayWord ||
      o.textScaler != textScaler;
}
