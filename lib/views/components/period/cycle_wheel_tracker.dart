// "Where you are in your cycle" as a wheel she can scrub: a ring of day segments, the chosen day in the middle,
// and a button that opens "Add bleeding" for that day. Shown on the period tracker in place of the still
// CycleRing while her day fits on it (day 1 to [wheelMaxDays]); past that the tracker falls back to CycleRing.
//
// What it shows, and what it deliberately leaves out (CLAUDE.md, 26 Nov 2026: fixed purpose + medical-device
// rules):
//   - Her facts (16 Dec 2026, after Clue's cycle view): one smooth ring with the days she logged bleeding joined
//     into a band, shaded by the flow she picked; spotting as a small dot in the ring; and inside it a dot a day,
//     coloured and stacked for everything else she recorded (pain, tiredness, daily life, notes, treatment or
//     appointment). The chips under the wheel are the key and show one thing at a time; the list says in words
//     what is on the chosen day.
//   - The textbook phases are a thin line OUTSIDE the ring (CyclePhaseColors), so they never read as her record.
//   - The textbook 28-day pattern from cycle_ring.dart, in the same words ("In a textbook 28-day cycle, day N
//     falls in…") and never scaled to her cycle. On a longer ring the days past 28 carry no phase.
//   - NOT here: a fertile window, a chance of pregnancy, her own ovulation day, a next-period date. Ask the
//     owner before adding any of them.
import 'dart:math' as math;
import 'dart:ui' as ui;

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
    this.logs = const {},
  }) : assert(today >= 1 && today <= wheelMaxDays);

  /// The first day of the last period she logged (a date key): day 1.
  final String start;

  /// Today, counted from [start] (1 = the day it started).
  final int today;

  /// The days of this cycle she logged bleeding on.
  final Set<int> logged;

  /// Everything she entered, by day of this cycle (nothing after today).
  final Map<int, DayLog> logs;

  /// Bleeding that day: a band on the ring. Spotting alone is not.
  bool bled(int day) {
    final log = logs[day];
    return log == null ? logged.contains(day) : log.bleeding;
  }

  /// What she recorded in this cycle beside bleeding, in stacking order.
  List<CycleParam> get params => [
    for (final p in CycleParam.values)
      if (logs.values.any((l) => l.has(p))) p,
  ];

  /// Whether the wheel has a place for her day.
  static bool fits(int today) => today >= 1 && today <= wheelMaxDays;

  /// The textbook 28 days, or as far as today when she is past them. Never a guess at her cycle length.
  int get totalDays => math.max(textbookDays, today);

  String keyOf(int day) => addDays(start, day - 1);
}

/// The pill in the middle: her own record first, then the textbook pattern, then nothing.
String wheelBadge(int day, CycleWheelData data) {
  final log = data.logs[day];
  if (log != null && log.spotting) return 'period.wheel_spotting'.tr();
  if (data.bled(day)) {
    return switch (log?.flow) {
      'Light' => 'period.wheel_flow_light',
      'Medium' => 'period.wheel_flow_medium',
      'Heavy' => 'period.wheel_flow_heavy',
      _ => 'period.wheel_logged',
    }.tr();
  }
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

/// The chosen day in words, each with the colour it has on the wheel.
List<(Color, String)> wheelDayLines(DayLog? log) {
  if (log == null) return const [];
  Color of(CycleParam p) => CycleParamColors.of(p);
  String fill(String key, String name, String value) =>
      'period.$key'.tr(namedArgs: {name: value});
  return [
    if (log.spotting) (ZColors.clay, 'period.wheel_spotting'.tr()),
    if (log.bleeding)
      (
        FlowColors.of(log.flow),
        switch (log.flow) {
          'Light' => 'period.wheel_flow_light',
          'Medium' => 'period.wheel_flow_medium',
          'Heavy' => 'period.wheel_flow_heavy',
          _ => 'period.flow_unsaid',
        }.tr(),
      ),
    if (log.pain != null)
      (of(CycleParam.pain), fill('log_pain', 'n', jsNum(log.pain!))),
    if (log.tiredness != null)
      (
        of(CycleParam.tiredness),
        fill('log_tiredness', 'n', jsNum(log.tiredness!)),
      ),
    if (log.gotInTheWay)
      (
        of(CycleParam.life),
        log.stopped.isEmpty
            ? 'period.log_life'.tr()
            // One of them can be her own sentence, full stop and all: "…without help., Missed work".
            : fill(
                'log_life_what',
                'what',
                [
                  for (final s in log.stopped)
                    s.trim().replaceFirst(RegExp(r'[.\s]+$'), ''),
                ].where((s) => s.isNotEmpty).join(', '),
              ),
      ),
    // Her words as she wrote them, with no marks round them: as in Records and on a saved entry.
    for (final w in log.words) (of(CycleParam.notes), w),
    if (log.notes > log.words.length)
      (of(CycleParam.notes), 'period.log_note'.tr()),
    for (final n in log.started)
      (of(CycleParam.care), fill('log_started', 'name', n)),
    for (final n in log.ended)
      (of(CycleParam.care), fill('log_ended', 'name', n)),
    for (final w in log.appointments)
      (
        of(CycleParam.care),
        w.isEmpty
            ? 'period.log_appointment'.tr()
            : fill('log_appointment_who', 'who', w),
      ),
  ];
}

// ---- Widget ----------------------------------------------------------------------------------------------------

class CycleWheelTracker extends StatefulWidget {
  const CycleWheelTracker({
    super.key,
    required this.data,
    this.onLog,
    this.onDayChanged,
    this.dialKey,
    this.logKey,
  });

  final CycleWheelData data;

  /// The button in the middle. Gets the date key of the day she has chosen (never a day after today).
  final ValueChanged<String>? onLog;
  final ValueChanged<int>? onDayChanged;

  /// Put on the wheel alone, without the words under it (the page's guide points at it).
  final Key? dialKey;

  /// Put on the button under the wheel (the guide's "log a day" step points at it).
  final Key? logKey;

  /// The widest the wheel is drawn; it shrinks to the room it has.
  static const maxSize = 320.0;

  @override
  State<CycleWheelTracker> createState() => _CycleWheelTrackerState();
}

class _CycleWheelTrackerState extends State<CycleWheelTracker>
    with TickerProviderStateMixin {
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

  /// The one thing she is looking at, or null for all of them.
  CycleParam? _only;

  CycleWheelData get _data => widget.data;

  /// Everything is drawn for the full size and shrinks with it on a narrow phone.
  double get _k => _size / CycleWheelTracker.maxSize;
  double get _stroke => 18 * _k;
  double get _radius => _size / 2 - _stroke / 2 - 14 * _k;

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
    if (_only != null && !_data.params.contains(_only)) _only = null;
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
        _FlowKey(data: _data),
        _dayList(),
        const SizedBox(height: ZSpace.sm),
        _chips(),
        const SizedBox(height: ZSpace.md),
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

  /// The key to the dots, and a way to look at one thing at a time. Only what this cycle holds.
  Widget _chips() {
    final params = _data.params;
    if (params.isEmpty) {
      return Txt(
        'period.params_hint'.tr(),
        variant: TxtVariant.caption,
        color: ZColors.ink2,
        textAlign: TextAlign.center,
      );
    }
    return Semantics(
      label: 'period.params_a11y'.tr(),
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: ZSpace.xs,
        runSpacing: ZSpace.xxs,
        children: [
          if (params.length > 1)
            ZChip(
              label: 'period.param_all'.tr(),
              role: ChipRole.radio,
              selected: _only == null,
              onPressed: () => setState(() => _only = null),
            ),
          for (final p in params)
            ZChip(
              label: 'period.param_${p.name}'.tr(),
              dot: CycleParamColors.of(p),
              role: params.length > 1 ? ChipRole.radio : ChipRole.button,
              selected: _only == p,
              onPressed: () => setState(() => _only = _only == p ? null : p),
            ),
        ],
      ),
    );
  }

  /// What is on her record for the chosen day.
  Widget _dayList() {
    final lines = wheelDayLines(_data.logs[_day]);
    return Container(
      padding: const EdgeInsets.all(ZSpace.sm),
      decoration: BoxDecoration(
        color: ZColors.sunken,
        borderRadius: BorderRadius.circular(ZRadii.input),
      ),
      child: lines.isEmpty
          ? Txt(
              (_day > _data.today ? 'period.log_future' : 'period.log_none')
                  .tr(),
              variant: TxtVariant.secondary,
              textAlign: TextAlign.center,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (color, words)) in lines.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.only(top: 6, right: 8),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Txt(
                            words,
                            variant: TxtVariant.secondary,
                            color: ZColors.ink,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _wheel(String line) {
    // Inside the dots: five deep they reach 46 in from the middle of the ring.
    final hub = math.max(0.0, (_radius - 48 * _k) * 2);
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
                  'logged': [
                    for (final (_, words) in wheelDayLines(_data.logs[_day]))
                      '$words.',
                  ].join(' '),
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
                      only: _only,
                      dark: ZTheme.dark,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // The middle sits on top, so its button never scrubs the wheel. Its box fits inside the circle the dots
          // leave free, so neither its words nor its corners reach them.
          SizedBox.square(
            dimension: hub * 0.78,
            child: FittedBox(fit: BoxFit.scaleDown, child: _hub(key)),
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
        Txt(
          today
              ? 'period.wheel_today'.tr(namedArgs: {'day': formatDay(key)})
              : formatDay(key),
          variant: TxtVariant.secondary,
        ),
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
        const SizedBox(height: ZSpace.xxs),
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
        const SizedBox(height: ZSpace.xs),
        // One name whatever the day holds: it opens the log page for that day, where bleeding is added,
        // changed or taken off (the same words as the button on a day in Records). Greyed out for a day that
        // has not come yet: it cannot be on her record.
        Button(
          key: widget.logKey,
          label: 'period.wheel_log'.tr(),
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

// ---- Flow key --------------------------------------------------------------------------------------------------

/// The shades of the band, only those this cycle holds. Nothing when she has not said how heavy it was.
class _FlowKey extends StatelessWidget {
  const _FlowKey({required this.data});
  final CycleWheelData data;

  @override
  Widget build(BuildContext context) {
    final flows = [
      for (final f in const ['Light', 'Medium', 'Heavy'])
        if (data.logs.values.any((l) => l.bleeding && l.flow == f)) f,
    ];
    final spotting = data.logs.values.any((l) => l.spotting);
    if (flows.isEmpty && !spotting) return const SizedBox.shrink();
    Widget item(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Txt(label, variant: TxtVariant.caption),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: ZSpace.md,
        runSpacing: ZSpace.xxs,
        children: [
          for (final f in flows)
            item(
              Container(
                width: 22,
                height: 9,
                decoration: BoxDecoration(
                  color: FlowColors.of(f),
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                ),
              ),
              'period.flow_${f.toLowerCase()}'.tr(),
            ),
          if (spotting)
            item(
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: ZColors.clay,
                  shape: BoxShape.circle,
                ),
              ),
              'period.strip_spotting'.tr(),
            ),
        ],
      ),
    );
  }
}

// ---- Painter ---------------------------------------------------------------------------------------------------

Color get _track => ZTheme.dark ? const Color(0xFF45303A) : ZColors.chartTrack;

class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.data,
    required this.radius,
    required this.stroke,
    required this.sweep,
    required this.pos,
    required this.pulse,
    required this.only,
    required this.dark,
  }) : super(repaint: Listenable.merge([sweep, pos, pulse]));

  final CycleWheelData data;
  final double radius;
  final double stroke;
  final Animation<double> sweep;
  final Animation<double> pos;
  final Animation<double> pulse;
  final CycleParam? only;

  /// Only so that a change of theme repaints.
  final bool dark;

  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final k = stroke / 18;
    final centre = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    final total = data.totalDays;
    final per = 2 * math.pi / total;
    // Room for a round end plus a small gap, so day 1 and the last day stay apart.
    final inset = (stroke / 2 + 1.5) / radius;
    final shown = sweep.value * total;
    final p = pos.value % total;
    final chosen = p.floor().clamp(0, total - 1) + 1;

    Offset at(double days, double r) {
      final a = _top + days * per;
      return centre + Offset(math.cos(a), math.sin(a)) * r;
    }

    Paint line(Color color, double width, [StrokeCap cap = StrokeCap.round]) =>
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = cap
          ..strokeWidth = width
          ..color = color;

    // The ring itself: plain, whole, open at 12 o'clock.
    final reach = math.max(0.001, shown * per - 2 * inset);
    canvas.drawArc(rect, _top + inset, reach, false, line(_track, stroke));

    // Her bleeding days: neighbours join into one band with round ends, each day in its own shade.
    for (var day = 1; day <= total && day <= shown; day++) {
      if (data.logs[day]?.spotting ?? false) {
        canvas.drawCircle(
          at(day - 0.5, radius),
          3.5 * k,
          Paint()..color = ZColors.clay,
        );
      }
      if (!data.bled(day)) continue;
      final color = FlowColors.of(data.logs[day]?.flow);
      final opens = day == 1 || !data.bled(day - 1);
      final closes = day == total || !data.bled(day + 1);
      final from = (day - 1) * per + (opens ? inset : 0);
      final to = math.max(from + 0.001, day * per - (closes ? inset : 0));
      canvas.drawArc(
        rect,
        _top + from,
        // A hair over the join, so no seam shows between two days.
        to - from + (closes ? 0 : 0.004),
        false,
        line(color, stroke, StrokeCap.butt),
      );
      for (final (end, a) in [(opens, from), (closes, to)]) {
        if (!end) continue;
        canvas.drawCircle(
          at(a / per, radius),
          stroke / 2,
          Paint()..color = color,
        );
      }
    }

    // The textbook phases: a thin line outside, the chosen day's phase in full colour.
    final outside = radius + stroke / 2 + 6 * k;
    final chosenPhase = phaseOn(chosen);
    for (final phase in phases) {
      final from = phase.from - 1 + 0.12;
      final to = math.min(shown, phase.to - 0.12);
      if (to <= from) continue;
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: outside),
        _top + from * per,
        (to - from) * per,
        false,
        line(
          phase == chosenPhase
              ? CyclePhaseColors.of(phase.id)
              : CyclePhaseColors.quiet(phase.id),
          2.5 * k,
        ),
      );
    }

    // Inside: a dot a day, or one for each thing she recorded, stacked towards the middle.
    final first = radius - stroke / 2 - 12 * k;
    for (var day = 1; day <= total && day <= shown; day++) {
      final log = data.logs[day];
      final has = log == null
          ? const <CycleParam>[]
          : only == null
          ? log.params
          : [if (log.has(only!)) only!];
      if (has.isEmpty) {
        canvas.drawCircle(
          at(day - 0.5, first),
          1.6 * k,
          Paint()
            ..color = ZColors.borderStrong.withValues(
              alpha: day <= data.today ? 0.75 : 0.3,
            ),
        );
        continue;
      }
      for (final (i, param) in has.indexed) {
        final color = CycleParamColors.of(param);
        final value = switch (param) {
          CycleParam.pain => log!.pain,
          CycleParam.tiredness => log!.tiredness,
          _ => null,
        };
        // On its own there is room to show how strong: the disc grows with her number.
        final r = only == null
            ? 2.5 * k
            : (value == null ? 4.5 : 2.5 + 4 * value.clamp(0, 10) / 10) * k;
        final c = at(day - 0.5, first - (only == null ? i * 6.2 * k : 5 * k));
        // A 0 is her saying "none": a hollow dot.
        canvas.drawCircle(
          c,
          r,
          value == 0 ? line(color, 1.3 * k) : (Paint()..color = color),
        );
      }
    }

    // Today: a dot on the outer line, breathing slowly. A fact (her logged day), not a forecast.
    // Not while the bubble is over it.
    if (shown >= data.today && (p - (data.today - 0.5)).abs() > 0.6) {
      final c = at(data.today - 0.5, outside);
      canvas.drawCircle(c, 6 * k, Paint()..color = ZColors.surface);
      canvas.drawCircle(
        c,
        (4 + 3 * pulse.value) * k,
        Paint()..color = ZColors.ink.withValues(alpha: 0.2 * (1 - pulse.value)),
      );
      canvas.drawCircle(c, 3.5 * k, Paint()..color = ZColors.ink);
    }

    // The bubble she slides, with the day on it.
    final t = at(p, radius);
    final bubble = 17 * k;
    canvas.drawCircle(
      t + Offset(0, 2 * k),
      bubble,
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(t, bubble, Paint()..color = ZColors.white);
    const ink = Color(0xFF0D0D0D); // on white in both themes
    void write(String words, double fontSize, double dy) {
      final text = TextPainter(
        text: TextSpan(
          text: words,
          style: ZFont.roundedBold.copyWith(
            fontSize: fontSize * k,
            height: 1,
            color: ink,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      text.paint(canvas, t + Offset(-text.width / 2, dy * k - text.height / 2));
      text.dispose();
    }

    write('period.ring_day'.tr(), 8, -7);
    write('$chosen', 15, 4);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.data != data ||
      old.radius != radius ||
      old.stroke != stroke ||
      old.only != only ||
      old.dark != dark;
}
