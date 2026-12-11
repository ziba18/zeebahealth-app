// Entrance: fade + 14 pt rise, staggered by `index` (60 ms apart, capped at 8 so long lists don't lag): the same
// values as motion.dart's Rise, so every card in the app arrives the same way. Plays once on mount; instant
// under Reduce Motion. Port of rn_legacy/components/zeeba/kit-parts/FadeIn.tsx.
import 'dart:async';

import 'package:flutter/widgets.dart';

class FadeIn extends StatefulWidget {
  const FadeIn({super.key, this.index = 0, required this.child});
  final int index;
  final Widget child;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _t,
    curve: Curves.easeOutCubic,
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _t.value = 1;
      return;
    }
    _delay = Timer(Duration(milliseconds: widget.index.clamp(0, 8) * 60), () {
      if (mounted) _t.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, 14 * (1 - _curve.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
