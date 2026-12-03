// Plum mic button. Tap to start, tap to stop (never press-and-hold). Port of
// rn_legacy/components/zeeba/capture/MicButton.tsx.
//   size 72 — Today hero and the capture sheet's Speak step (round, accent).
//   size 52 — next to the "Type or say something else" field (rounded square, outline → accent when recording).
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class MicButton extends StatefulWidget {
  const MicButton({
    super.key,
    this.recording = false,
    required this.onPressed,
    required this.semanticsLabel,
    this.semanticsHint,
    this.size = 72,
    this.disabled = false,
    this.invite = false,
  });

  final bool recording;

  /// Idle: the ring breathes out three times on arrival to say "tap me", then rests (not at all under Reduce Motion).
  final bool invite;
  final VoidCallback onPressed;
  final String semanticsLabel;
  final String? semanticsHint;

  /// 72 or 52.
  final double size;
  final bool disabled;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this);
  bool _reduce = false;

  bool get _big => widget.size == 72;
  bool get _pulsing => _big && (widget.recording || widget.invite) && !_reduce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(MicButton old) {
    super.didUpdateWidget(old);
    if (old.recording != widget.recording || old.invite != widget.invite) {
      _sync();
    }
  }

  // A soft ring breathes out from the button while recording (static ring under Reduce Motion).
  void _sync() {
    _pulse.stop();
    _pulse.value = 0;
    if (!_pulsing) return;
    _pulse.duration = Duration(milliseconds: widget.recording ? 1400 : 1200);
    if (widget.recording) {
      _pulse.repeat();
    } else {
      // Three breaths, then rest.
      var n = 0;
      void once() {
        if (!mounted || n >= 3 || !_pulsing || widget.recording) return;
        n += 1;
        _pulse.forward(from: 0).whenCompleteOrCancel(() {
          if (mounted && n < 3 && _pulsing && !widget.recording) once();
        });
      }

      once();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final big = _big;
    final rec = widget.recording;
    final button = PressSpring(
      scale: false,
      onPressed: widget.onPressed,
      disabled: widget.disabled,
      semanticsLabel: widget.semanticsLabel,
      semanticsHint: widget.semanticsHint,
      selected: rec,
      builder: (context, pressed, child) {
        final solid = big || rec;
        return Opacity(
          opacity: widget.disabled ? 0.5 : 1,
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: solid
                  ? (pressed ? ZColors.accentPressed : ZColors.accent)
                  : (pressed ? ZColors.sunken : ZColors.surface),
              borderRadius: BorderRadius.circular(
                big ? ZRadii.pill : ZRadii.input,
              ),
              border: Border.all(
                color: solid ? ZColors.accent : ZColors.borderStrong,
              ),
            ),
            child: child,
          ),
        );
      },
      child: ZIcon(
        rec ? 'square' : 'mic',
        size: big ? 32 : 24,
        color: big || rec ? ZColors.onAccent : ZColors.accent,
      ),
    );
    if (!big) return button;
    final showRing = rec || (widget.invite && !_reduce);
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (showRing)
            IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: _reduce
                      ? Opacity(
                          opacity: 0.3,
                          child: Transform.scale(
                            scale: 1.15,
                            child: const _Ring(),
                          ),
                        )
                      : AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) {
                            final t = Curves.easeOutQuad.transform(
                              _pulse.value,
                            );
                            return Opacity(
                              opacity: 0.4 * (1 - t),
                              child: Transform.scale(
                                scale: 1 + 0.45 * t,
                                child: child,
                              ),
                            );
                          },
                          child: const _Ring(),
                        ),
                ),
              ),
            ),
          button,
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    height: 72,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(ZRadii.pill),
      border: Border.all(color: ZColors.accent, width: 2),
    ),
  );
}
