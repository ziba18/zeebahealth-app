// "Cycle by cycle" on the period tracker (15 Dec 2026): each cycle she logged as one strip of days, newest first,
// all starting at day 1 on the left so one cycle can be read against the next. Under it what she logged as
// bleeding; standing on it, her pain number for each day (taller = stronger). Logged days only: a day with no
// entry is an empty cell, the strip of the cycle she is in stops at today, and nothing is drawn for a day that
// has not come (owner, 12 Dec 2026: no predictions). No average, no "regular / irregular".
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/timeline_nav.dart';

/// Strips shown before "Show all".
const _few = 4;

/// The most days one strip is drawn for. A longer gap is cut here with a fading end; its length is still written
/// beside it.
const stripMaxDays = 42;

const _painHeight = 34.0;
const _cellHeight = 14.0;

String _days(int n) =>
    (n == 1 ? 'period.n_day' : 'period.n_days').tr(namedArgs: {'n': '$n'});

/// Pain is one colour here and its height carries the number: the five-step ramp's deep end is near-black on
/// the dark card, and its pale end vanishes on the white one.
Color get _pain => ZTheme.dark ? ZColors.accent : ZColors.accent2;
Color get _empty => ZTheme.dark ? const Color(0xFF45303A) : ZColors.chartTrack;

class CycleStrips extends StatefulWidget {
  const CycleStrips({
    super.key,
    required this.cycles,
    required this.from,
    this.firstKey,
  });

  /// Newest first.
  final List<LoggedCycle> cycles;

  /// The title the period page goes back to.
  final String from;

  /// Put on the newest cycle's row (the page's guide points at it).
  final Key? firstKey;

  @override
  State<CycleStrips> createState() => _CycleStripsState();
}

class _CycleStripsState extends State<CycleStrips> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final cycles = widget.cycles;
    if (cycles.isEmpty) return const SizedBox.shrink();
    // One scale for every strip, so it does not jump when the rest are shown.
    final columns = cycles
        .fold(28, (a, c) => math.max(a, c.length))
        .clamp(28, stripMaxDays);
    final shown = _all ? cycles : cycles.take(_few).toList();
    final spotting = cycles.any((c) => c.bleeding.containsValue(true));
    final pain = cycles.any((c) => c.pain.isNotEmpty);
    return ZCard(
      padding: const EdgeInsets.symmetric(vertical: ZSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
            child: Wrap(
              spacing: ZSpace.md,
              runSpacing: ZSpace.xxs,
              children: [
                _Key(
                  'period.strip_bleeding'.tr(),
                  (c, r) => _cell(c, r, ZColors.clay),
                ),
                if (spotting) _Key('period.strip_spotting'.tr(), _spotCell),
                if (pain)
                  _Key('period.strip_pain'.tr(), (c, r) {
                    for (final (i, h) in const [0.4, 0.7, 1.0].indexed) {
                      final w = r.width / 3 - 1;
                      c.drawRRect(
                        RRect.fromRectAndRadius(
                          Rect.fromLTWH(
                            r.left + i * (w + 1.5),
                            r.bottom - r.height * h,
                            w,
                            r.height * h,
                          ),
                          const Radius.circular(1),
                        ),
                        Paint()..color = _pain,
                      );
                    }
                  }),
              ],
            ),
          ),
          for (final (i, c) in shown.indexed) ...[
            if (i > 0)
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: ZSpace.md),
                color: ZColors.hairline,
              ),
            KeyedSubtree(
              key: i == 0 ? widget.firstKey : null,
              child: _CycleRow(
                key: ValueKey('cycle-${c.start}'),
                cycle: c,
                columns: columns,
                onPressed: () =>
                    openPeriod(context, c.start, from: widget.from),
              ),
            ),
          ],
          if (cycles.length > _few)
            Button(
              label: _all
                  ? 'period.strip_fewer'.tr()
                  : 'period.strip_all'.tr(namedArgs: {'n': '${cycles.length}'}),
              variant: ButtonVariant.text,
              small: true,
              onPressed: () => setState(() => _all = !_all),
            ),
        ],
      ),
    );
  }
}

/// One mark of the key, drawn the way the strip draws it.
class _Key extends StatelessWidget {
  const _Key(this.label, this.draw);
  final String label;
  final void Function(Canvas, Rect) draw;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size(12, 12),
        painter: _KeyPainter(draw, ZTheme.dark),
      ),
      const SizedBox(width: 6),
      Flexible(child: Txt(label, variant: TxtVariant.caption)),
    ],
  );
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.draw, this.dark);
  final void Function(Canvas, Rect) draw;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, Offset.zero & size);
  @override
  bool shouldRepaint(_KeyPainter o) => o.dark != dark;
}

class _CycleRow extends StatelessWidget {
  const _CycleRow({
    super.key,
    required this.cycle,
    required this.columns,
    required this.onPressed,
  });
  final LoggedCycle cycle;
  final int columns;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = cycle, p = cycle.period;
    final title = c.current
        ? 'period.strip_since'.tr(namedArgs: {'date': formatShortDate(c.start)})
        : formatRange(c.start, c.end);
    final length = c.current
        ? 'period.strip_so_far'.tr(namedArgs: {'n': '${c.length}'})
        : _days(c.length);
    final detail = [
      'period.strip_period'.tr(namedArgs: {'days': _days(p.days)}),
      if (p.flows.isNotEmpty) p.flows,
      // Over the whole strip, not the period days only, so the words match the bars above them.
      if (c.pain.isNotEmpty)
        'period.pain_up_to'.tr(
          namedArgs: {'n': jsNum(c.pain.values.reduce(math.max))},
        ),
    ].join(' · ');
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: '$title. $length. $detail',
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : const Color(0x00000000),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ZSpace.md,
          ZSpace.sm,
          ZSpace.md,
          ZSpace.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Txt(
                    title,
                    variant: TxtVariant.body,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
                Txt(
                  length,
                  variant: TxtVariant.secondary,
                  color: c.current ? ZColors.accent : ZColors.ink2,
                ),
                const SizedBox(width: ZSpace.xxs),
                ZIcon('chevron-right', size: 18, color: ZColors.ink2),
              ],
            ),
            const SizedBox(height: ZSpace.xs),
            RepaintBoundary(
              child: CustomPaint(
                size: Size(
                  double.infinity,
                  (c.pain.isEmpty ? 0 : _painHeight + 4) + _cellHeight + 18,
                ),
                painter: _StripPainter(
                  cycle: c,
                  columns: columns,
                  dark: ZTheme.dark,
                ),
              ),
            ),
            const SizedBox(height: ZSpace.xxs),
            Txt(detail, variant: TxtVariant.caption),
          ],
        ),
      ),
    );
  }
}

void _cell(Canvas c, Rect r, Color color) => c.drawRRect(
  RRect.fromRectAndRadius(r, const Radius.circular(3.5)),
  Paint()..color = color,
);

/// Spotting: the outline of a bleeding cell with a small solid middle, so it never reads as a full day.
void _spotCell(Canvas c, Rect r) {
  c.drawRRect(
    RRect.fromRectAndRadius(r.deflate(0.75), const Radius.circular(3)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ZColors.clay,
  );
  c.drawCircle(r.center, 1.75, Paint()..color = ZColors.clay);
}

class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.cycle,
    required this.columns,
    required this.dark,
  });
  final LoggedCycle cycle;
  final int columns;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final per = size.width / columns;
    final gap = math.min(2.0, per * 0.18);
    final top = cycle.pain.isEmpty ? 0.0 : _painHeight + 4;
    final days = math.min(cycle.length, columns);
    for (var d = 1; d <= days; d++) {
      final x = (d - 1) * per;
      final r = Rect.fromLTWH(x + gap / 2, top, per - gap, _cellHeight);
      final spot = cycle.bleeding[d];
      if (spot == null) {
        // The last days of a strip cut at its longest fade out: there is more than is drawn.
        final cut = cycle.length > columns && d > days - 3;
        _cell(
          canvas,
          r,
          cut ? _empty.withValues(alpha: 0.25 * (days - d + 1)) : _empty,
        );
      } else if (spot) {
        _spotCell(canvas, r);
      } else {
        _cell(canvas, r, ZColors.clay);
      }
      final pain = cycle.pain[d];
      if (pain != null) {
        // A 0 is her saying "no pain": a flat mark, not a bar.
        final h = pain <= 0 ? 2.0 : math.max(4.0, _painHeight * pain / 10);
        final w = math.min(per - gap, 8.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + (per - w) / 2, _painHeight - h, w, h),
            Radius.circular(math.min(w / 2, h / 2)),
          ),
          Paint()..color = pain <= 0 ? ZColors.borderStrong : _pain,
        );
      }
    }
    // Day numbers: 1, 7, 14 … as far as this strip goes.
    for (final d in [1, for (var w = 7; w <= days; w += 7) w]) {
      final tp = TextPainter(
        text: TextSpan(
          text: '$d',
          style: ZFont.regular.copyWith(
            fontSize: 11,
            height: 14 / 11,
            color: ZColors.ink2,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          ((d - 0.5) * per - tp.width / 2).clamp(0.0, size.width - tp.width),
          top + _cellHeight + 3,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_StripPainter o) =>
      o.cycle != cycle || o.columns != columns || o.dark != dark;
}

// ---- What her record shows ------------------------------------------------------------------------------------

/// Three facts from her own periods, side by side: how many, how long they lasted, and the days from one start
/// to the next. Her shortest and longest, never an average.
class CycleFacts extends StatelessWidget {
  const CycleFacts({super.key, required this.periods});
  final List<LoggedPeriod> periods;

  @override
  Widget build(BuildContext context) {
    final lengths = [for (final p in periods) p.days];
    final gaps = periods.map((p) => p.gap).whereType<int>().toList();
    final longest = lengths.fold(0, math.max);
    final widest = gaps.fold(28, math.max);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FactTile(
            label: 'period.periods_logged'.tr(),
            value: '${periods.length}',
            share: 0,
            color: ZColors.clay,
          ),
          const SizedBox(width: ZSpace.xs),
          _FactTile(
            label: 'period.how_long'.tr(),
            value: spanText(lengths),
            share: longest / widest,
            color: ZColors.clay,
          ),
          if (gaps.isNotEmpty) ...[
            const SizedBox(width: ZSpace.xs),
            _FactTile(
              label: 'period.start_to_start'.tr(),
              value: spanText(gaps),
              share: 1,
              color: ZColors.accent,
            ),
          ],
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({
    required this.label,
    required this.value,
    required this.share,
    required this.color,
  });
  final String label, value;

  /// How much of the small ring is filled: the period's part of a cycle, or the whole of it. 0 = a drop.
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // "6 to 7 days": the numbers large, the unit small beside them.
    final cut = value.lastIndexOf(' ');
    final number = cut < 0 ? value : value.substring(0, cut);
    final unit = cut < 0 ? '' : value.substring(cut);
    return Expanded(
      child: Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: ZCard(
          padding: const EdgeInsets.all(ZSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: 30,
                child: share <= 0
                    ? Center(child: ZIcon('droplet', size: 26, color: color))
                    : CustomPaint(
                        painter: _ArcPainter(
                          share.clamp(0.0, 1.0),
                          color,
                          _empty,
                        ),
                      ),
              ),
              const SizedBox(height: ZSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Txt.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: number),
                      TextSpan(
                        text: unit,
                        style: ZFont.regular.copyWith(
                          fontSize: 13,
                          color: ZColors.ink2,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 22,
                    height: 28 / 22,
                    color: ZColors.ink,
                  ),
                ),
              ),
              Txt(label, variant: TxtVariant.caption),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.share, this.color, this.track);
  final double share;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, line..color = track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * share,
      false,
      line..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter o) =>
      o.share != share || o.color != color || o.track != track;
}
