// Page bloc for the end of the questions (rn_legacy/app/(auth)/onboarding/ready.tsx), in two beats:
//   1. "Making your record": three lines tick off (about two seconds).
//   2. "You're all set": one celebration, once.
// Under Reduce Motion the first beat is skipped and everything is simply shown.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/haptics.dart';
import 'user_bloc.dart';

const readyLines = 3;
const _stepMs = 620;
const _holdMs = 420;

class OnboardingReadyBloc extends BaseBloc {
  OnboardingReadyBloc(super.dataManager, this._user);
  final UserBloc _user;

  /// 0..3 = how many lines are ticked; [done] flips after the last one.
  int ticked = 0;
  bool done = false;

  /// Confetti trigger: 1 once the celebration has fired.
  int fire = 0;

  final _timers = <Timer>[];
  bool _started = false;

  /// Her first name, when we have a real one.
  String get firstName {
    final n = _user.profile?.displayName;
    return isHumanName(n) ? n!.trim().split(RegExp(r'\s+')).first : '';
  }

  /// Starts the first beat (call once, after the first frame).
  void start({required bool reduceMotion}) {
    if (_started) return;
    _started = true;
    if (reduceMotion) {
      ticked = readyLines;
      _finish();
      return;
    }
    for (var i = 0; i < readyLines; i++) {
      _timers.add(
        Timer(Duration(milliseconds: _stepMs * (i + 1)), () {
          ticked = i + 1;
          notify();
        }),
      );
    }
    _timers.add(
      Timer(
        const Duration(milliseconds: _stepMs * readyLines + _holdMs),
        _finish,
      ),
    );
  }

  // One celebration, once.
  void _finish() {
    if (done) return;
    done = true;
    Haptics.success();
    fire = 1;
    notify();
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}
