// Things the first-run tour points at (port of the target half of rn_legacy/lib/tour.ts: useTourTarget +
// measureTarget). The kit marks the avatar and the tab bar marks two tabs; Today marks the check-in. The tour
// overlay (components/guide, another port) asks where a target is with `TourTargets.measure(...)`.
// Nothing here touches her records or the network.
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart' show TourTarget;

// One TourTarget for the app: the shared domain's (tour steps name their targets with it).
export 'package:zeeba_shared/zeeba_shared.dart' show TourTarget;

abstract final class TourTargets {
  static final Map<TourTarget, GlobalKey> _keys = {};

  /// The key to put on the one widget the tour should point at. Only ONE widget may carry it at a time.
  static GlobalKey keyFor(TourTarget t) =>
      _keys[t] ??= GlobalKey(debugLabel: 'tour:${t.name}');

  /// Where a target is on screen right now (global coordinates), or null if it is not laid out.
  static Rect? measure(TourTarget t) {
    final box = _keys[t]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

/// Marks [child] as a tour target (RN `ref={useTourTarget(id)}`). With a null [target] it is a no-op.
class TourTargetBox extends StatelessWidget {
  const TourTargetBox({super.key, required this.target, required this.child});
  final TourTarget? target;
  final Widget child;

  @override
  Widget build(BuildContext context) => target == null
      ? child
      : KeyedSubtree(key: TourTargets.keyFor(target!), child: child);
}
