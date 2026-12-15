// "Where you are in your cycle" as a wheel she can scrub: a ring of day segments, the chosen day in the middle,
// and a button that opens "Add bleeding" for that day. Shown on the period tracker in place of the still
// CycleRing while her day fits on it (day 1 to [wheelMaxDays]); past that the tracker falls back to CycleRing.
//
// What it shows, and what it deliberately leaves out (CLAUDE.md, 26 Nov 2026: fixed purpose + medical-device
// rules):
//   - Her facts: the day of her cycle (counted from the start she logged), its date, and the days she logged
//     bleeding (solid clay, the app's bleeding colour, and nothing else is solid clay).
//   - Since 9 Dec 2026 each textbook phase has its own colour (CyclePhaseColors in tokens.dart).
//   - The textbook 28-day pattern from cycle_ring.dart, in the same words ("In a textbook 28-day cycle, day N
//     falls in…") and never scaled to her cycle. On a longer ring the days past 28 carry no phase.
//   - NOT here: a fertile window, a chance of pregnancy, her own ovulation day, a next-period date. Ask the
//     owner before adding any of them.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'cycle_ring.dart';

// ---- Model -----------------------------------------------------------------------------------------------------

/// The most segments the ring can hold before their round ends touch.
const wheelMaxDays = 40;

/// What the wheel is drawn from. All of it is what she logged, apart from the textbook phases.
class CycleWheelData {
  const CycleWheelData({
    required this.start,
    required this.today,
    required this.logged,
  }) : assert(today >= 1 && today <= wheelMaxDays);

  /// The first day of the last period she logged (a date key): day 1.
  final String start;

  /// Today, counted from [start] (1 = the day it started).
  final int today;

  /// The days of this cycle she logged bleeding on.
  final Set<int> logged;

  /// Whether the wheel has a place for her day.
  static bool fits(int today) => today >= 1 && today <= wheelMaxDays;

  /// The textbook 28 days, or as far as today when she is past them. Never a guess at her cycle length.
  int get totalDays => math.max(textbookDays, today);

  String keyOf(int day) => addDays(start, day - 1);
}

/// The pill in the middle: her own record first, then the textbook pattern, then nothing.
String wheelBadge(int day, CycleWheelData data) {
  if (data.logged.contains(day)) return 'period.wheel_logged'.tr();
  final phase = phaseOn(day);
  if (phase == null) {
    return 'period.wheel_beyond'.tr(namedArgs: {'days': '$textbookDays'});
  }
  return 'period.wheel_textbook'.tr(
    namedArgs: {'phase': phase.name.toLowerCase()},
  );
}

/// The sentence under the wheel, for the chosen day. Always the textbook wording of the cycle ring.
String wheelLine(int day, CycleWheelData data) {
  if (day > textbookDays && day != data.today) {
    return 'period.wheel_beyond_line'.tr(namedArgs: {'days': '$textbookDays'});
  }
  return cycleRingLine(
    day,
    bleedingToday: day == data.today && data.logged.contains(day),
  );
}

// ---- Widget ----------------------------------------------------------------------------------------------------

class CycleWheelTracker extends StatefulWidget {
  const CycleWheelTracker({
    super.key,
    required this.data,
    this.onLog,
    this.onDayChanged,
    this.dialKey,
  });

  final CycleWheelData data;

  /// The button in the middle. Gets the date key of the day she has chosen (never a day after today).
  final ValueChanged<String>? onLog;
  final ValueChanged<int>? onDayChanged;

  /// Put on the wheel alone, without the words under it (the page's guide points at it).
  final Key? dialKey;

  /// The widest the wheel is drawn; it shrinks to the room it has.
  static const maxSize = 320.0;

  @override
  State<CycleWheelTracker> createState() => _CycleWheelTrackerState();
}

class _CycleWheelTrackerState extends State<CycleWheelTracker>
    with TickerProviderStateMixin {
  static const _stroke = 18.0;
  static const _hitSlop = 35.0;

  /// The ring sweeping in clockwise from 12 o'clock.
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Where the thumb is, in days from 12 o'clock (day N's centre is N - 0.5). Unbounded so it can be dragged
  /// freely and then eased onto a day.
  late final AnimationController _pos = AnimationController.unbounded(
    vsync: this,
    value: 0.5,
  );

  /// A slow breath on today's marker.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  late int _day = widget.data.today;
  bool _started = false;
  double _size = CycleWheelTracker.maxSize;

  CycleWheelData get _data => widget.data;
  double get _radius => _size / 2 - _stroke / 2 - 14;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      if (still) {
        _sweep.value = 1;
        _pos.value = _day - 0.5;
      } else {
        _sweep.animateTo(1, curve: Curves.easeOutCubic);
        _pos.animateTo(
          _day - 0.5,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
        );
      }
    }
    if (still) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(CycleWheelTracker old) {
    super.didUpdateWidget(old);
    // Another day or another period start: keep the chosen day if the ring still has it.
    if (old.data.totalDays != _data.totalDays ||
        old.data.today != _data.today) {
      _day = _day.clamp(1, _data.totalDays);
      _snapTo(_day);
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _pos.dispose();
    _pulse.dispose();
    super.dispose();
  }

  // ---- Gestures ----

  /// The touch as (distance from the centre, position round the ring in days). 12 o'clock is 0, clockwise.
  (double, double) _polar(Offset local) {
    final dx = local.dx - _size / 2, dy = local.dy - _size / 2;
    final r = math.sqrt(dx * dx + dy * dy);
    var a = math.atan2(dy, dx) + math.pi / 2;
    a %= 2 * math.pi;
    if (a < 0) a += 2 * math.pi;
    return (r, a / (2 * math.pi) * _data.totalDays);
  }

  bool _onRing(Offset local) {
    final r = _polar(local).$1;
    return r >= _radius - _hitSlop && r <= _radius + _hitSlop;
  }

  void _select(int day) {
    if (day == _day) return;
    Haptics.selection();
    setState(() => _day = day);
    widget.onDayChanged?.call(day);
  }

  void _track(Offset local) {
    final p = _polar(local).$2;
    _pos.stop();
    _pos.value = p;
    _select(p.floor().clamp(0, _data.totalDays - 1) + 1);
  }

  void _snapTo(int day) {
    // The short way round, so day 28 to day 1 does not spin through the whole ring.
    final total = _data.totalDays.toDouble();
    var from = _pos.value % total;
    final to = day - 0.5;
    if (from - to > total / 2) from -= total;
    if (to - from > total / 2) from += total;
    _pos.value = from;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos.value = to;
      return;
    }
    _pos.animateTo(
      to,
      duration: const Duration(milliseconds: 370),
      curve: Curves.easeOut,
    );
  }

  void _step(int by) {
    _select((_day + by).clamp(1, _data.totalDays));
    _snapTo(_day);
  }

  // ---- Build ----

  @override
  Widget build(BuildContext context) {
    final line = wheelLine(_day, _data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            _size = math.min(box.maxWidth, CycleWheelTracker.maxSize);
            return Center(
              child: KeyedSubtree(key: widget.dialKey, child: _wheel(line)),
            );
          },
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
  }

  Widget _wheel(String line) {
    final hub = math.max(0.0, (_radius - _hitSlop) * 2 - 8);
    final key = _data.keyOf(_day);
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The ring takes a touch the moment it lands, so scrubbing up or down it never scrolls the page.
          // A touch that starts off the ring is not the wheel's: the page scrolls as usual.
          Positioned.fill(
            child: Semantics(
              slider: true,
              label: 'period.wheel_a11y'.tr(
                namedArgs: {
                  'day': '$_day',
                  'total': '${_data.totalDays}',
                  'date': formatDay(key),
                  'line': line,
                },
              ),
              value: '$_day',
              increasedValue: '${math.min(_day + 1, _data.totalDays)}',
              decreasedValue: '${math.max(_day - 1, 1)}',
              onIncrease: () => _step(1),
              onDecrease: () => _step(-1),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  _RingScrubRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        _RingScrubRecognizer
                      >(
                        _RingScrubRecognizer.new,
                        (r) => r
                          ..onRing = _onRing
                          ..onStart = ((d) => _track(d.localPosition))
                          ..onUpdate = ((d) => _track(d.localPosition))
                          ..onEnd = ((_) => _snapTo(_day))
                          ..onCancel = (() => _snapTo(_day)),
                      ),
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _WheelPainter(
                      data: _data,
                      radius: _radius,
                      stroke: _stroke,
                      sweep: _sweep,
                      pos: _pos,
                      pulse: _pulse,
                    ),
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Container(
              width: hub,
              height: hub,
              decoration: BoxDecoration(
                color: ZColors.raised,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
          // The middle sits on top and is round, so its button never scrubs the wheel and its corners never
          // cover the ring.
          SizedBox.square(
            dimension: hub,
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(ZSpace.sm),
                child: FittedBox(fit: BoxFit.scaleDown, child: _hub(key)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hub(String key) {
    final logged = _data.logged.contains(_day);
    final today = _day == _data.today;
    final future = _day > _data.today;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: ZMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: logged ? ZColors.clayTint : ZColors.accentTint,
            borderRadius: BorderRadius.circular(ZRadii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (logged) ...[
                ZIcon('droplet', size: 14, color: ZColors.clay),
                const SizedBox(width: ZSpace.xxs),
              ],
              Txt(
                wheelBadge(_day, _data),
                variant: TxtVariant.caption,
                color: logged || ZTheme.dark ? ZColors.ink : ZColors.ink2,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: ZSpace.xxs),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 370),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.35),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Txt(
            'period.wheel_day'.tr(namedArgs: {'n': '$_day'}),
            key: ValueKey(_day),
            style: ZFont.roundedBold.copyWith(
              fontSize: 38,
              height: 1.1,
              letterSpacing: -0.8,
              color: ZColors.ink,
            ),
          ),
        ),
        Txt(
          today
              ? 'period.wheel_today'.tr(namedArgs: {'day': formatDay(key)})
              : formatDay(key),
          variant: TxtVariant.secondary,
        ),
        const SizedBox(height: ZSpace.xs),
        // A day that has not come yet cannot be on her record.
        Button(
          label: (logged ? 'period.wheel_edit' : 'period.wheel_add').tr(),
          variant: ButtonVariant.secondary,
          disabled: future,
          onPressed: () {
            Haptics.light();
            widget.onLog?.call(key);
          },
        ),
      ],
    );
  }
}

/// A drag that only begins on the ring, and wins the touch at once (a slower claim would lose every up-and-down
/// scrub to the page's scrolling).
class _RingScrubRecognizer extends PanGestureRecognizer {
  bool Function(Offset local) onRing = (_) => false;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      onRing(event.localPosition) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

// ---- Painter ---------------------------------------------------------------------------------------------------

// Light: the chosen phase is ink on a pale track (the approved ring). Dark: ink is near-white, which glared
// beside a track that all but vanished, and the thumb's core disappeared into its white ring. So in dark the
// chosen phase is the accent, the track is lifted off the card, and the thumb's core is the deep ink.
Color get _strong => ZTheme.dark ? ZColors.accent : ZColors.ink;
Color get _track => ZTheme.dark ? const Color(0xFF5A3542) : ZColors.chartTrack;
Color get _thumbCore => ZTheme.dark ? ZColors.onAccent : ZColors.ink;

class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.data,
    required this.radius,
    required this.stroke,
    required this.sweep,
    required this.pos,
    required this.pulse,
  }) : super(repaint: Listenable.merge([sweep, pos, pulse]));

  final CycleWheelData data;
  final double radius;
  final double stroke;
  final Animation<double> sweep;
  final Animation<double> pos;
  final Animation<double> pulse;

  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    final total = data.totalDays;
    final per = 2 * math.pi / total;
    // Room for the round caps plus a small gap between segments.
    final inset = (stroke / 2 + 1.5) / radius;
    final shown = sweep.value * total;
    final p = pos.value % total;
    final chosen = p.floor().clamp(0, total - 1) + 1;
    // The chosen day's textbook phase is the dark one, as on the cycle ring.
    final chosenPhase = phaseOn(chosen);

    Offset at(double days, [double r = 0]) {
      final a = _top + days * per;
      return centre + Offset(math.cos(a), math.sin(a)) * (radius + r);
    }

    Color colorOf(int day) {
      // Solid clay is a day she logged bleeding, and nothing else is solid clay. The rest carry their textbook
      // phase's colour (CyclePhaseColors): full for the chosen day's phase, quiet for the others; days past the
      // textbook 28 have no phase and stay the plain track.
      if (data.logged.contains(day)) return ZColors.clay;
      final phase = phaseOn(day);
      if (phase == null) return _track;
      if (phase != chosenPhase) return CyclePhaseColors.quiet(phase.id);
      // The textbook period phase on a day she did not log: never the solid clay of a logged day.
      return phase.id == 'period'
          ? ZColors.clay.withValues(alpha: 0.6)
          : CyclePhaseColors.of(phase.id);
    }

    for (var i = 0; i < total; i++) {
      // The entrance: segments appear in order; the one being reached grows in.
      final grown = (shown - i).clamp(0.0, 1.0);
      if (grown <= 0) break;
      final day = i + 1;
      // 1 on the chosen segment, easing to 0 one day away (also across the 12 o'clock join).
      var away = (p - (i + 0.5)).abs();
      away = math.min(away, total - away);
      final lift = Curves.easeOut.transform((1 - away).clamp(0.0, 1.0));
      final start = _top + i * per + inset;
      final length = math.max(0.001, (per - 2 * inset) * grown);
      final color = colorOf(day);
      final width = stroke + 6 * lift;

      if (lift > 0.01) {
        canvas.drawArc(
          rect,
          start,
          length,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width
            ..color =
                (data.logged.contains(day)
                        ? ZColors.clay
                        : phaseOn(day) == null
                        ? _strong
                        : CyclePhaseColors.of(phaseOn(day)!.id))
                    .withValues(alpha: 0.28 * lift)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawArc(
        rect,
        start,
        length,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = color,
      );
    }

    // Today: a small dot outside the ring, breathing slowly. A fact (her logged day), not a forecast.
    if (shown >= data.today) {
      final c = at(data.today - 0.5, stroke / 2 + 9);
      canvas.drawCircle(
        c,
        4 + 3 * pulse.value,
        Paint()..color = _strong.withValues(alpha: 0.12 * (1 - pulse.value)),
      );
      canvas.drawCircle(c, 3, Paint()..color = _strong);
    }

    // The thumb: shadow, white ring, core in the chosen day's colour.
    final t = at(p);
    canvas.drawCircle(
      t + const Offset(0, 3),
      15,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(t, 15, Paint()..color = ZColors.white);
    canvas.drawCircle(
      t,
      9.5,
      Paint()..color = data.logged.contains(chosen) ? ZColors.clay : _thumbCore,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.data != data || old.radius != radius || old.stroke != stroke;
}
