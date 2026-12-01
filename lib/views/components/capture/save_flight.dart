// The chip that flies from a saved entry to the Doctor tab (see blocs/save_moment_bloc.dart). Port of
// rn_legacy/components/zeeba/capture/SaveFlight.tsx. Mounted once in MainShell's overlay Stack, above the screens
// and the tab bar; it fills the screen, never takes a touch and is hidden from screen readers. Under Reduce
// Motion there is no flight at all (and no bump).
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/save_moment_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const _chipW = 64.0;
const _chipH = 34.0;

class _Path {
  const _Path(this.x0, this.y0, this.dx, this.dy, this.value);
  final double x0, y0, dx, dy;
  final num? value;
}

class SaveFlight extends StatefulWidget {
  const SaveFlight({super.key});

  @override
  State<SaveFlight> createState() => _SaveFlightState();
}

class _SaveFlightState extends State<SaveFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final Animation<double> _eased = CurvedAnimation(
    parent: _t,
    curve: const Cubic(0.45, 0, 0.3, 1),
  );
  _Path? _path;
  int? _flying;

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _launch(Flight flight) {
    final bloc = context.read<SaveMomentBloc>();
    if (reduceMotionOf(context)) {
      bloc.flightDone(false);
      return;
    }
    final to = TourTargets.measure(TourTarget.tabDoctor);
    final box = context.findRenderObject();
    if (to == null || box is! RenderBox || !box.hasSize) {
      bloc.flightDone(false);
      return;
    }
    // This layer may not start at the window's corner (iPad, wide web): work in its own coordinates.
    final origin = box.localToGlobal(Offset.zero);
    final size = box.size;
    final from =
        flight.from ??
        (
          x: origin.dx + size.width / 2 - _chipW / 2,
          y: origin.dy + size.height * 0.56,
          w: _chipW,
          h: _chipH,
        );
    final x0 = from.x + from.w / 2 - origin.dx;
    final y0 = from.y + from.h / 2 - origin.dy;
    final x1 = to.center.dx - origin.dx;
    final y1 = to.center.dy - origin.dy - 6;
    setState(() => _path = _Path(x0, y0, x1 - x0, y1 - y0, flight.value));
    _t.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted) return;
      final finished = _t.status == AnimationStatus.completed;
      setState(() => _path = null);
      bloc.flightDone(finished);
    });
  }

  @override
  Widget build(BuildContext context) {
    final flight = context.select((SaveMomentBloc b) => b.flight);
    if (flight != null && flight.id != _flying) {
      _flying = flight.id;
      // After this frame: measuring needs layout, and the bloc must not notify mid-build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _launch(flight);
      });
    }
    final path = _path;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox.expand(
          child: path == null
              ? null
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: path.x0 - _chipW / 2,
                      top: path.y0 - _chipH / 2,
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _eased,
                          builder: (context, child) {
                            final t = _eased.value;
                            return Opacity(
                              opacity: _lerp(
                                t,
                                const [0, 0.08, 0.86, 1],
                                const [0, 1, 1, 0],
                              ).clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(
                                  path.dx * t,
                                  // Lifts a little first, then drops into the tab: reads as a throw, not a slide.
                                  _lerp(
                                    t,
                                    const [0, 0.3, 1],
                                    [0, -34, path.dy],
                                  ),
                                ),
                                child: Transform.scale(
                                  scale: _lerp(
                                    t,
                                    const [0, 0.18, 0.7, 1],
                                    const [0.9, 1.1, 0.9, 0.5],
                                  ),
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: _Chip(value: path.value),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// RN `interpolate` (linear between stops, clamped at the ends).
double _lerp(double t, List<double> stops, List<double> values) {
  if (t <= stops.first) return values.first;
  for (var i = 1; i < stops.length; i++) {
    if (t <= stops[i]) {
      final f = (t - stops[i - 1]) / (stops[i] - stops[i - 1]);
      return values[i - 1] + (values[i] - values[i - 1]) * f;
    }
  }
  return values.last;
}

class _Chip extends StatelessWidget {
  const _Chip({required this.value});
  final num? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final sev = v != null ? severityColor(v) : null;
    return Container(
      width: _chipW,
      height: _chipH,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: sev?.bg ?? ZColors.accent,
        borderRadius: BorderRadius.circular(ZRadii.pill),
        border: Border.all(color: ZColors.surface, width: 2),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 4,
            color: Color(0x26000000),
          ),
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 20,
            color: Color(0x33000000),
          ),
        ],
      ),
      child: v != null
          ? Txt(
              '${jsNum(v)}/10',
              style: ZFont.roundedBold.copyWith(
                fontSize: 16,
                height: 20 / 16,
                color: sev!.fg,
              ),
            )
          : const ZIcon('pencil', size: 18, color: ZColors.onAccent),
    );
  }
}
