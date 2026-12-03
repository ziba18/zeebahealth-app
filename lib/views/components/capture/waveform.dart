// Quiet accent level bars + elapsed timer shown while recording. Port of
// rn_legacy/components/zeeba/capture/Waveform.tsx. The bars only move while recording (still when idle) and stay
// still under Reduce Motion. No audio level is read — the motion just says "listening".
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const _bars = [0.45, 0.75, 1.0, 0.6, 0.85, 0.5, 0.7];
const _maxH = 32.0;

String formatElapsed(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

class Waveform extends StatelessWidget {
  const Waveform({super.key, required this.recording, required this.seconds});
  final bool recording;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final t = formatElapsed(seconds);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _maxH + ZSpace.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: RepaintBoundary(child: _Bars(recording: recording)),
          ),
          const SizedBox(width: ZSpace.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Semantics(
              label: 'capture.recording_label'.tr(namedArgs: {'t': t}),
              excludeSemantics: true,
              child: Txt(
                t,
                variant: TxtVariant.secondary,
                color: ZColors.ink,
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bars extends StatefulWidget {
  const _Bars({required this.recording});
  final bool recording;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  // One clock for all seven bars; each bar runs its own 360 + i·40 ms up-and-down loop, started i·70 ms late.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(days: 1),
  );
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(_Bars old) {
    super.didUpdateWidget(old);
    if (old.recording != widget.recording) _sync();
  }

  void _sync() {
    if (widget.recording && !_reduce) {
      if (!_clock.isAnimating) _clock.forward(from: 0);
    } else {
      _clock.stop();
      _clock.value = 0;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  double _scale(int i, double ms) {
    final start = i * 70.0;
    if (!_clock.isAnimating || ms < start) return 0.35;
    final half = 360.0 + i * 40;
    final t = (ms - start) % (half * 2);
    // First loop starts from 0.35 (the resting value); then it swings between 0.3 and the bar's height.
    final from = ms - start < half ? 0.35 : 0.3;
    if (t < half) {
      return from +
          (_bars[i] - from) * Curves.easeInOutQuad.transform(t / half);
    }
    return _bars[i] +
        (0.3 - _bars[i]) * Curves.easeInOutQuad.transform((t - half) / half);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (context, _) {
      final ms =
          (_clock.lastElapsedDuration ?? Duration.zero).inMicroseconds / 1000.0;
      return SizedBox(
        height: _maxH,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _bars.length; i++) ...[
              if (i > 0) const SizedBox(width: ZSpace.xxs),
              Transform.scale(
                scaleX: 1,
                scaleY: _scale(i, ms),
                child: Container(
                  width: 4,
                  height: _maxH,
                  decoration: BoxDecoration(
                    color: ZColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}
