// The one app toast. Port of rn_legacy/components/zeeba/kit-parts/toast.tsx (zustand store → a ValueNotifier).
import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'icon.dart';
import 'press_spring.dart';
import 'txt.dart';
import 'wren.dart';

class _ToastState {
  const _ToastState(this.message, this.seq, this.mood, this.notice);
  final String message;

  /// A plain notice (offline, could not check): grey with an "i", never the green tick of a save.
  final bool notice;

  /// Bumps on every show so the same text shown twice still restarts the timer/animation.
  final int seq;

  /// Show a small Wren (proud / comfort) instead of the check (a saved moment).
  final WrenMood? mood;
}

final ValueNotifier<_ToastState?> _toast = ValueNotifier(null);
int _seq = 0;
Timer? _timer;

/// Sets the toast, or schedules it for after this frame when called mid-build (a sheet opening dismisses the
/// toast from didChangeDependencies; changing the host's notifier then would dirty it during the build).
void _setToast(_ToastState? v) {
  if (SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    SchedulerBinding.instance.addPostFrameCallback((_) => _toast.value = v);
  } else {
    _toast.value = v;
  }
}

/// Show the one app toast ("Saved. 13 notes ready for your doctor."). A new toast replaces the previous one.
/// Auto-dismisses after 3 s (longer for long messages). System status only — never health content.
///
/// [notice] is for news that is not a success ("No connection. Showing what is saved on this phone."): neutral
/// colours, an information mark, and at least 6 s on screen so it is not missed.
void showToast(
  String message, {
  bool proud = false,
  WrenMood? mood,
  bool notice = false,
}) {
  _timer?.cancel();
  _seq++;
  _setToast(
    _ToastState(
      message,
      _seq,
      notice ? null : mood ?? (proud ? WrenMood.proud : null),
      notice,
    ),
  );
  final view =
      PlatformDispatcher.instance.implicitView ??
      PlatformDispatcher.instance.views.firstOrNull;
  if (view != null) {
    unawaited(
      SemanticsService.sendAnnouncement(view, message, TextDirection.ltr),
    );
  } // 3 s for the short "Saved." lines; longer messages stay ~70 ms per character so they can be read.
  final least = notice ? 6000 : ZMotion.toast.inMilliseconds;
  final ms = message.length * 70;
  _timer = Timer(Duration(milliseconds: ms > least ? ms : least), dismissToast);
}

/// Hide the toast now. Sheets call this when they open so it never sits over them.
void dismissToast() {
  _timer?.cancel();
  _timer = null;
  if (_toast.value != null) _setToast(null);
}

/// Mounted once in material_app_child.dart, in a Stack ABOVE the navigator. Only the toast itself takes
/// touches; the rest of the full-screen layer lets every tap through (the RN "box-none" rule, review 2, N1).
class ToastHost extends StatelessWidget {
  const ToastHost({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_ToastState?>(
      valueListenable: _toast,
      builder: (context, t, _) {
        if (t == null) return const SizedBox.shrink();
        // Clear of the floating tab bar: its dock is 66 pt plus the bottom inset (see MainTabBar).
        final inset = MediaQuery.paddingOf(context).bottom;
        final bottom =
            66 + (inset - 6 > ZSpace.sm ? inset - 6 : ZSpace.sm) + ZSpace.xs;
        return SizedBox.expand(
          child: Stack(
            children: [
              // Full-width row that centres the toast under the content column on wide windows / iPad.
              Positioned(
                left: 0,
                right: 0,
                bottom: bottom,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZLayout.gutter,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ZLayout.maxContentWidth - ZLayout.gutter * 2,
                      ),
                      child: _Toast(key: ValueKey(t.seq), state: t),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({super.key, required this.state});
  final _ToastState state;

  @override
  State<_Toast> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_Toast> with TickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 370),
  );
  late final AnimationController _rise = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _opacity.forward();
    // Rises into place and settles with a small spring; a plain fade under Reduce Motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _rise.value = 1;
    } else {
      springTo(_rise, 1, ZSprings.toast);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state;
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: AnimatedBuilder(
          animation: _rise,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, 18 * (1 - _rise.value)),
            child: Transform.scale(
              scale: 0.96 + 0.04 * _rise.value,
              child: child,
            ),
          ),
          child: Semantics(
            liveRegion: true,
            child: PressSpring(
              scale: false,
              onPressed: dismissToast,
              semanticsLabel: 'kit.toast_dismiss'.tr(
                namedArgs: {'message': t.message},
              ),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpace.md,
                  vertical: ZSpace.sm,
                ),
                // Floats clear of the canvas (V28): its own shadow + a faint edge.
                decoration: BoxDecoration(
                  color: t.notice ? ZColors.sunken : ZColors.savedTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ZColors.cardBorder),
                  boxShadow: ZShadows.toast,
                ),
                child: Row(
                  children: [
                    if (t.mood != null)
                      Wren(mood: t.mood!, size: 46, decorative: true)
                    else
                      ZIcon(
                        t.notice ? 'info' : 'check-circle',
                        size: 22,
                        color: t.notice ? ZColors.ink : ZColors.saved,
                      ),
                    const SizedBox(width: ZSpace.sm),
                    Expanded(
                      child: Txt(
                        t.message,
                        style: ZFont.medium.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: t.notice ? ZColors.ink : ZColors.saved,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
