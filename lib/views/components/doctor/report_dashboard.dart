// Port of rn_legacy/components/zeeba/doctor/ReportDashboard.tsx.
// The report as a live dashboard: the SAME DoctorDoc the PDF prints, drawn in the app's own cards so it can be
// read at full size and changed in place. Each section card carries its own "in the report" switch; quotes can be
// swapped out; nothing she recorded can be re-worded here: the facts are counts of her notes, the words are hers.
// (RN GlanceTiles is not ported: nothing used it after the 20 Nov 2026 simplification.)
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'document_view.dart' show withOutcomeLine;
import 'heat_strip.dart';

String _plural(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : (many ?? '${one}s')}';

const _sectionIcon = <SectionId, IconName>{
  SectionId.words: 'message-circle',
  SectionId.frequency: 'activity',
  SectionId.periods: 'droplet',
  SectionId.bowelBladder: 'list',
  SectionId.impacts: 'calendar-days',
  SectionId.tried: 'pill',
  SectionId.appointments: 'stethoscope',
  SectionId.history: 'clipboard-list',
  SectionId.sex: 'heart',
  SectionId.mood: 'brain',
  SectionId.eating: 'leaf',
  SectionId.daily: 'sparkles',
};

/// RN animateLayout (LayoutAnimation easeInEaseOut): the card grows / shrinks instead of jumping.
class _AnimateSize extends StatelessWidget {
  const _AnimateSize({required this.child});
  final Widget child;

  // With motion reduced the card changes size at once, with no AnimatedSize round it: one with no duration
  // marks itself for layout in the middle of its own layout when its size changes, and Flutter's own check
  // stops the page there in a debug build (see _Options in doctor_screen.dart).
  @override
  Widget build(BuildContext context) => reduceMotionOf(context)
      ? child
      : AnimatedSize(
          duration: ZMotion.base,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// The strip in app colours: the pain ramp and the period colour of the app.
StripPalette get _appPalette => StripPalette(
  ink: ZColors.ink,
  ink2: ZColors.ink2,
  borderStrong: ZColors.borderStrong,
  hairline: ZColors.hairline,
  white: ZColors.surface,
  clay: ZColors.clay,
  sev: severityColor,
);

// ---- small pieces ---------------------------------------------------------------------------

Widget _gapColumn(double gap, List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) SizedBox(height: gap),
      children[i],
    ],
  ],
);

/// A labelled count with a thin meter: "Lower back · 5 of 91 days".
class _Meter extends StatelessWidget {
  const _Meter({
    required this.label,
    required this.days,
    required this.total,
    this.sub,
  });
  final String label;
  final int days, total;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (days / total * 100).clamp(2, 100) / 100 : 0.0;
    return Semantics(
      container: true,
      label: joinFacts([
        '$label: $days of ${_plural(total, 'day')}',
        sub ?? '',
      ]),
      child: ExcludeSemantics(
        child: _gapColumn(6, [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Txt(label)),
              const SizedBox(width: ZSpace.xs),
              Txt.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$days'),
                    TextSpan(
                      text: ' / $total days',
                      style: txtStyle(TxtVariant.caption),
                    ),
                  ],
                ),
                style: ZFont.rounded.copyWith(
                  fontSize: 17,
                  height: 22 / 17,
                  color: ZColors.ink,
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              height: 6,
              // White on the grey card (the chart grey is too close to the card's own).
              color: ZColors.surface,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: pct.toDouble(),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ZColors.data,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
          if (sub != null && sub!.isNotEmpty)
            Txt(sub!, variant: TxtVariant.caption),
        ]),
      ),
    );
  }
}

class _FactPill extends StatelessWidget {
  const _FactPill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm, vertical: 6),
    decoration: BoxDecoration(
      // Grey on a white card; white on a grey one.
      color: OnGrey.of(context) ? ZColors.surface : ZColors.sunken,
      borderRadius: BorderRadius.circular(ZRadii.pill),
    ),
    child: Txt(text, variant: TxtVariant.secondary, color: ZColors.ink),
  );
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({super.key, required this.q, this.onHide});
  final DocQuote q;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Opacity(
              opacity: 0.5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ZColors.data,
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                child: SizedBox(width: 3),
              ),
            ),
          ),
          const SizedBox(width: ZSpace.xs),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Quote(q.text),
                  const SizedBox(height: 2),
                  Txt(
                    joinFacts([q.dateLabel, q.facts]),
                    variant: TxtVariant.caption,
                  ),
                ],
              ),
            ),
          ),
          if (onHide != null) ...[
            const SizedBox(width: ZSpace.xs),
            Align(
              alignment: Alignment.topCenter,
              child: Semantics(
                hint: 'doctor.leave_out_hint'.tr(),
                child: PressSpring(
                  scale: false,
                  onPressed: onHide,
                  semanticsLabel: 'doctor.leave_out_a11y'.tr(
                    namedArgs: {'date': q.dateLabel},
                  ),
                  builder: (context, pressed, child) => DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pressed ? ZColors.hairline : null,
                    ),
                    child: child,
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: ZIcon('eye-off', size: 18, color: ZColors.ink2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DatedRow extends StatelessWidget {
  const _DatedRow({required this.item, required this.first});
  final DatedItem item;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: first ? 0 : ZSpace.sm),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: ZColors.hairline)),
            ),
      child: _gapColumn(4, [
        Txt(item.date, variant: TxtVariant.eyebrow),
        if (item.title.isNotEmpty)
          Txt(item.title, variant: TxtVariant.headline),
        for (final l in item.lines)
          Txt.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l.label}: ',
                  style: TextStyle(color: ZColors.ink2),
                ),
                TextSpan(text: l.text),
              ],
            ),
            variant: TxtVariant.secondary,
            color: ZColors.ink,
          ),
      ]),
    );
  }
}

/// The day-by-day strip as a calendar heatmap: one column per week (Monday at the top), so 13 weeks fit in one
/// glance. Same rules as the printed strip: the highest number she gave inside the cell, a dot for a note with no
/// number, a solid period-colour ring around bleeding days and a dashed one around spotting.
class _CalendarHeatPainter extends CustomPainter {
  _CalendarHeatPainter(this.strip, this.c);
  final HeatStripModel strip;
  final StripPalette c;

  static const labelW = 18.0;
  static const head = 18.0;

  static ({
    double pitch,
    double cell,
    double rowPitch,
    double height,
    int weeks,
    String start,
  })
  layout(HeatStripModel strip, double width) {
    final p = parseKey(strip.from);
    final dow =
        (DateTime.utc(p.y, p.m0 + 1, p.d).weekday + 6) % 7; // Monday = 0
    final start = addDays(strip.from, -dow);
    final weeks = ((dow + strip.days.length) / 7).ceil();
    final pitch = math.min(34.0, (width - labelW - 2) / math.max(1, weeks));
    final cell = math.max(12.0, pitch - 5);
    final rowPitch = cell + 5;
    return (
      pitch: pitch,
      cell: cell,
      rowPitch: rowPitch,
      height: head + 4 + 7 * rowPitch,
      weeks: weeks,
      start: start,
    );
  }

  void _text(
    Canvas canvas,
    String t,
    TextStyle style,
    double x,
    double baseline, {
    bool center = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final b = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(center ? x - tp.width / 2 : x, baseline - b));
    tp.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final l = layout(strip, size.width);
    final byDate = {for (final d in strip.days) d.date: d};
    final digit = math.max(9.0, math.min(13.0, l.cell * 0.46));
    final small = TextStyle(
      fontSize: 11,
      color: ZColors.ink2,
      fontWeight: FontWeight.w400,
    );
    var lastMonth = -1;
    for (var w = 0; w < l.weeks; w++) {
      final x = labelW + 2 + w * l.pitch;
      for (var r = 0; r < 7; r++) {
        final key = addDays(l.start, w * 7 + r);
        final day = byDate[key];
        if (day != null &&
            parseKey(key).m0 != lastMonth &&
            (r == 0 || key == strip.from)) {
          lastMonth = parseKey(key).m0;
          _text(canvas, monthNames[lastMonth].substring(0, 3), small, x, 11);
        }
        if (day == null) continue;
        final ty = head + 2 + r * l.rowPitch;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, ty, l.cell, l.cell),
          const Radius.circular(4),
        );
        if (day.logged && day.value != null) {
          final sv = c.sev(day.value!);
          canvas.drawRRect(rect, Paint()..color = sv.bg);
          _text(
            canvas,
            jsNum(day.value!),
            TextStyle(
              fontSize: digit,
              fontWeight: FontWeight.w600,
              color: sv.fg,
            ),
            x + l.cell / 2,
            ty + l.cell / 2 + digit * 0.36,
            center: true,
          );
        } else if (day.logged) {
          final inner = RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 0.5, ty + 0.5, l.cell - 1, l.cell - 1),
            const Radius.circular(4),
          );
          canvas.drawRRect(inner, Paint()..color = ZColors.surface);
          canvas.drawRRect(
            inner,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = ZColors.borderStrong,
          );
          canvas.drawCircle(
            Offset(x + l.cell / 2, ty + l.cell / 2),
            2,
            Paint()..color = ZColors.ink,
          );
        } else {
          canvas.drawRRect(rect, Paint()..color = ZColors.chartTrack);
        }
        // Bleeding: a solid ring in the period colour; spotting: a dashed one (shape, not tint, tells them apart).
        if (day.bleeding || day.spotting) {
          final ring = RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 1.5, ty - 1.5, l.cell + 3, l.cell + 3),
            const Radius.circular(5.5),
          );
          final paint = Paint()
            ..style = PaintingStyle.stroke
            ..color = c.clay
            ..strokeWidth = day.bleeding ? 2 : 1.5;
          if (day.bleeding) {
            canvas.drawRRect(ring, paint);
          } else {
            _dashedRRect(canvas, ring, paint, const [3, 2.5]);
          }
        }
      }
    }
    const rows = ['M', 'W', 'F'];
    for (var i = 0; i < rows.length; i++) {
      _text(
        canvas,
        rows[i],
        TextStyle(fontSize: 10, color: ZColors.ink2),
        0,
        head + i * 2 * l.rowPitch + l.cell / 2 + 4,
      );
    }
  }

  void _dashedRRect(Canvas canvas, RRect rr, Paint paint, List<double> dash) {
    final path = Path()..addRRect(rr);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      var i = 0;
      while (d < m.length) {
        final len = dash[i % 2];
        if (i.isEven) {
          canvas.drawPath(m.extractPath(d, math.min(d + len, m.length)), paint);
        }
        d += len;
        i++;
      }
    }
  }

  @override
  bool shouldRepaint(_CalendarHeatPainter old) =>
      !identical(old.strip, strip) || old.c != c;
}

class _CalendarHeat extends StatelessWidget {
  const _CalendarHeat({required this.strip});
  final HeatStripModel strip;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: stripA11yLabel(strip, key: 'doctor.calendar_a11y'),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth.floorToDouble();
            final l = _CalendarHeatPainter.layout(strip, width);
            return RepaintBoundary(
              child: CustomPaint(
                size: Size(width, l.height),
                painter: _CalendarHeatPainter(strip, _appPalette),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---- section bodies -------------------------------------------------------------------------

class _KeySwatch extends StatelessWidget {
  const _KeySwatch(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    final sv = severityColor(n);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: sv.bg,
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: Alignment.center,
      child: Text(
        '$n',
        style: ZFont.semibold.copyWith(
          fontSize: 11,
          height: 13 / 11,
          color: sv.fg,
        ),
      ),
    );
  }
}

class _DashedBoxPainter extends CustomPainter {
  const _DashedBoxPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(5),
    ).deflate(0.75);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ZColors.clay;
    final path = Path()..addRRect(rr);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      var on = true;
      while (d < m.length) {
        final len = on ? 3.0 : 2.5;
        if (on) {
          canvas.drawPath(m.extractPath(d, math.min(d + len, m.length)), paint);
        }
        d += len;
        on = !on;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBoxPainter old) => false;
}

class _FrequencyBody extends StatelessWidget {
  const _FrequencyBody(this.s);
  final FrequencySection s;

  @override
  Widget build(BuildContext context) {
    final bleed = s.strip.days.any((d) => d.bleeding);
    final spot = s.strip.days.any((d) => d.spotting);
    return _gapColumn(ZSpace.md, [
      Txt(s.windowLabel, variant: TxtVariant.caption),
      for (final b in s.bars)
        _Meter(label: b.label, days: b.days, total: b.total, sub: b.strength),
      _gapColumn(ZSpace.xs, [
        Txt('doctor.day_by_day'.tr(), variant: TxtVariant.groupLabel),
        ExcludeSemantics(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ZSpace.sm,
            runSpacing: 4,
            children: [
              for (final n in const [1, 4, 6, 8, 10]) _KeySwatch(n),
              Txt('doctor.highest_that_day'.tr(), variant: TxtVariant.caption),
              if (bleed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: ZColors.clay, width: 2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Txt(stripBleedKey, variant: TxtVariant.caption),
                  ],
                ),
              if (spot)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: Size(16, 16),
                      painter: _DashedBoxPainter(),
                    ),
                    SizedBox(width: 4),
                    Txt(stripSpotKey, variant: TxtVariant.caption),
                  ],
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.xxs),
          child: _CalendarHeat(strip: s.strip),
        ),
        Txt(
          joinFacts([s.caption, s.strip.windowNote]),
          variant: TxtVariant.caption,
        ),
      ]),
    ]);
  }
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({
    required this.s,
    required this.total,
    required this.onHideQuote,
  });
  final DocSection s;
  final int total;
  final ValueChanged<String> onHideQuote;

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    switch (s) {
      case FrequencySection():
        return _FrequencyBody(s);
      case WordsSection():
        final canHide = s.quotes.length > 1 || s.more.isNotEmpty;
        return _gapColumn(ZSpace.md, [
          for (final q in s.quotes)
            _QuoteRow(
              key: ValueKey(q.date + q.text),
              q: q,
              onHide: canHide
                  ? () {
                      Haptics.light();
                      onHideQuote(quoteKey(q.date, q.text));
                    }
                  : null,
            ),
          if (s.more.isNotEmpty) Txt(s.more, variant: TxtVariant.caption),
        ]);
      case PeriodsSection():
        return _gapColumn(ZSpace.sm, [
          for (var i = 0; i < s.runs.length; i++)
            Container(
              padding: EdgeInsets.only(top: i > 0 ? ZSpace.sm : 0),
              decoration: i > 0
                  ? BoxDecoration(
                      border: Border(top: BorderSide(color: ZColors.hairline)),
                    )
                  : null,
              child: _gapColumn(4, [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: ZColors.clay,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(dimension: 8),
                      ),
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Expanded(
                      child: Txt(s.runs[i].range, variant: TxtVariant.headline),
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Txt(
                      _plural(s.runs[i].days, 'day'),
                      variant: TxtVariant.secondary,
                    ),
                  ],
                ),
                if (s.runs[i].flows.isNotEmpty)
                  Txt(s.runs[i].flows, variant: TxtVariant.caption),
                for (final q in s.runs[i].notes) _QuoteRow(q: q),
              ]),
            ),
          if (s.spotting.isNotEmpty)
            Txt(s.spotting, variant: TxtVariant.secondary),
          if (s.details.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xxs),
              child: _gapColumn(ZSpace.xs, [
                Txt(
                  'doctor.from_my_notes'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
                Wrap(
                  spacing: ZSpace.xs,
                  runSpacing: ZSpace.xs,
                  children: [for (final d in s.details) _FactPill(d)],
                ),
              ]),
            ),
        ]);
      case DailySection():
        return _gapColumn(ZSpace.sm, [
          for (final (i, r) in s.rows.indexed)
            Container(
              padding: EdgeInsets.only(top: i > 0 ? ZSpace.sm : 0),
              decoration: i > 0
                  ? BoxDecoration(
                      border: Border(top: BorderSide(color: ZColors.hairline)),
                    )
                  : null,
              child: _gapColumn(4, [
                Txt(r.name, variant: TxtVariant.headline),
                Txt(r.counts, variant: TxtVariant.secondary),
                if (r.beforePeriod.isNotEmpty)
                  Txt(r.beforePeriod, variant: TxtVariant.caption),
              ]),
            ),
        ]);
      case CountSection():
        return _gapColumn(ZSpace.md, [
          for (final c in s.items)
            _Meter(label: c.label, days: c.days, total: total),
          for (final q in s.quotes) _QuoteRow(q: q),
        ]);
      case TriedSection():
        return _gapColumn(ZSpace.sm, [
          for (var i = 0; i < s.items.length; i++)
            Container(
              padding: EdgeInsets.only(top: i > 0 ? ZSpace.sm : 0),
              decoration: i > 0
                  ? BoxDecoration(
                      border: Border(top: BorderSide(color: ZColors.hairline)),
                    )
                  : null,
              child: _gapColumn(4, [
                Txt(
                  s.items[i].kind.isNotEmpty
                      ? '${s.items[i].title} · ${s.items[i].kind}'
                      : s.items[i].title,
                  variant: TxtVariant.headline,
                ),
                if (s.items[i].dates.isNotEmpty)
                  Txt(s.items[i].dates, variant: TxtVariant.caption),
                if (s.items[i].noticed.isNotEmpty) Quote(s.items[i].noticed),
                if (s.items[i].helped.isNotEmpty ||
                    s.items[i].sideEffects.isNotEmpty)
                  Txt(
                    joinFacts([
                      s.items[i].helped,
                      s.items[i].sideEffects.isNotEmpty
                          ? 'doctor.side_effects_line'.tr(
                              namedArgs: {'text': s.items[i].sideEffects},
                            )
                          : '',
                    ]),
                    variant: TxtVariant.secondary,
                  ),
              ]),
            ),
          for (final q in s.quotes) _QuoteRow(q: q),
        ]);
      case AppointmentsSection():
        return _gapColumn(ZSpace.sm, [
          if (s.upcoming.isNotEmpty)
            const Txt(apptAhead, variant: TxtVariant.groupLabel),
          for (var i = 0; i < s.upcoming.length; i++)
            _DatedRow(item: s.upcoming[i], first: i == 0),
          if (s.upcoming.isNotEmpty && s.items.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: ZSpace.xs),
              child: Txt(apptPast, variant: TxtVariant.groupLabel),
            ),
          for (var i = 0; i < s.items.length; i++)
            _DatedRow(item: withOutcomeLine(s.items[i]), first: i == 0),
          if (s.outcomes.isNotEmpty)
            Txt(s.outcomes, variant: TxtVariant.caption),
          if (s.more.isNotEmpty) Txt(s.more, variant: TxtVariant.caption),
        ]);
      case HistorySection():
        return _gapColumn(ZSpace.sm, [
          for (var i = 0; i < s.items.length; i++)
            _DatedRow(item: s.items[i], first: i == 0),
          if (s.more.isNotEmpty) Txt(s.more, variant: TxtVariant.caption),
          if (s.family.isNotEmpty)
            _gapColumn(2, [
              const Txt(familyHistoryLabel, variant: TxtVariant.caption),
              Quote(s.family),
            ]),
        ]);
    }
  }
}

// ---- the dashboard --------------------------------------------------------------------------

/// One card per section that has data, each with its own "in the report" switch.
class SectionCards extends StatelessWidget {
  const SectionCards({
    super.key,
    required this.doc,
    required this.include,
    required this.onToggle,
    required this.onHideQuote,
    required this.onShowAllQuotes,
  });

  final DoctorDoc doc;
  final Map<SectionId, bool> include;
  final void Function(SectionId id, bool on) onToggle;
  final ValueChanged<String> onHideQuote;
  final VoidCallback onShowAllQuotes;

  @override
  Widget build(BuildContext context) {
    final total = doc.spanDays;
    return _gapColumn(ZSpace.sm, [
      for (final meta in doc.available)
        _SectionCard(
          key: ValueKey(meta.id),
          meta: meta,
          on: sectionIncluded(meta.id, include),
          section: doc.sections.where((x) => x.id == meta.id).firstOrNull,
          total: total,
          wordsHidden: doc.wordsHidden,
          onToggle: onToggle,
          onHideQuote: onHideQuote,
          onShowAllQuotes: onShowAllQuotes,
        ),
    ]);
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    super.key,
    required this.meta,
    required this.on,
    required this.section,
    required this.total,
    required this.wordsHidden,
    required this.onToggle,
    required this.onHideQuote,
    required this.onShowAllQuotes,
  });

  final SectionMeta meta;
  final bool on;
  final DocSection? section;
  final int total, wordsHidden;
  final void Function(SectionId id, bool on) onToggle;
  final ValueChanged<String> onHideQuote;
  final VoidCallback onShowAllQuotes;

  @override
  Widget build(BuildContext context) {
    final sec = section;
    return Opacity(
      opacity: on ? 1 : 0.92,
      // The flat grey card, with a white tile for its picture, as a card of the log pages is.
      child: ZCard(
        tone: CardTone.sunken,
        child: _AnimateSize(
          child: _gapColumn(ZSpace.md, [
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: ZColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: ZIcon(
                      meta.sensitive && !on ? 'lock' : _sectionIcon[meta.id]!,
                      size: 17,
                      color: on ? ZColors.accent : ZColors.ink2,
                    ),
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt(
                        meta.title,
                        variant: TxtVariant.headline,
                        header: true,
                        color: on ? ZColors.ink : ZColors.ink2,
                      ),
                      if (!on)
                        Txt(
                          meta.sensitive
                              ? 'doctor.section_private'.tr()
                              : 'doctor.section_left_out'.tr(),
                          variant: TxtVariant.caption,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Toggle(
                  value: on,
                  label: 'doctor.include_section'.tr(
                    namedArgs: {'title': meta.title},
                  ),
                  onChanged: (v) {
                    Haptics.selection();
                    onToggle(meta.id, v);
                  },
                ),
              ],
            ),
            if (on && sec != null)
              _SectionBody(s: sec, total: total, onHideQuote: onHideQuote),
            if (on && meta.id == SectionId.words && wordsHidden > 0)
              Row(
                children: [
                  Expanded(
                    child: Txt(
                      'doctor.notes_left_out'.tr(
                        namedArgs: {'notes': _plural(wordsHidden, 'note')},
                      ),
                      variant: TxtVariant.caption,
                    ),
                  ),
                  const SizedBox(width: ZSpace.xs),
                  Button(
                    label: 'doctor.put_back'.tr(),
                    variant: ButtonVariant.text,
                    small: true,
                    onPressed: onShowAllQuotes,
                  ),
                ],
              ),
          ]),
        ),
      ),
    );
  }
}

/// What the report covers: "9 of 13 areas recorded" and the areas with nothing yet, so gaps are visible.
class CoverageCard extends StatelessWidget {
  const CoverageCard({super.key, required this.doc, required this.onAddNote});
  final DoctorDoc doc;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final missing = [
      for (final d in doc.domains)
        if (d.state == DomainState.notRecorded) d.heading,
    ];
    final recorded = doc.domains
        .where((d) => d.state == DomainState.recorded)
        .length;
    final pct =
        (recorded / math.max(1, doc.domains.length) * 100).round() / 100;
    return ZCard(
      tone: CardTone.sunken,
      child: _gapColumn(ZSpace.sm, [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Txt(
                'doctor.coverage_title'.tr(),
                variant: TxtVariant.headline,
              ),
            ),
            const SizedBox(width: ZSpace.xs),
            Txt.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$recorded'),
                  TextSpan(
                    text: 'doctor.coverage_of'.tr(
                      namedArgs: {'n': '${doc.domains.length}'},
                    ),
                    style: txtStyle(TxtVariant.caption),
                  ),
                ],
              ),
              style: ZFont.rounded.copyWith(
                fontSize: 17,
                height: 22 / 17,
                color: ZColors.ink,
              ),
            ),
          ],
        ),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              height: 6,
              // White on the grey card (the chart grey is too close to the card's own).
              color: ZColors.surface,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: pct,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ZColors.saved,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (missing.isNotEmpty) ...[
          Txt('doctor.coverage_missing'.tr(), variant: TxtVariant.secondary),
          Wrap(
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [for (final m in missing) _FactPill(m)],
          ),
          Txt('doctor.coverage_note'.tr(), variant: TxtVariant.caption),
          Button(
            label: 'doctor.add_note'.tr(),
            variant: ButtonVariant.text,
            icon: 'plus',
            alignStart: true,
            onPressed: onAddNote,
          ),
        ] else
          Txt('doctor.coverage_all'.tr(), variant: TxtVariant.secondary),
      ]),
    );
  }
}
