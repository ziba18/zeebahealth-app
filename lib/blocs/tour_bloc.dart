// App-wide (singleton in the locator). Port of the store in rn_legacy/lib/tour.ts (pure rules in the shared
// domain/tour.dart). The picture is views/components/guide/tour_overlay.dart; targets are marked and measured
// with views/components/kit/tour_target.dart.
//
// The guided tour (11 Nov 2026): the first time she reaches Today, Wren points at four things, one at a time.
//   - Seen once per phone (pref `zeeba.tour.v1`), replayable from Settings ("Show me around again").
//   - Today starts it (`start()`) once it is on screen and idle, when `wanted` is true.
//   - Nothing here touches her records or the network.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeeba_shared/zeeba_shared.dart'
    as tour
    show startTour, nextTourStep, endTour, replayTour;

class TourBloc extends BaseBloc {
  TourBloc(super.dataManager) {
    if (SharedEnv.isPreview) {
      // In the design preview the tour does not start by itself (reviewers' screenshots stay clean); `?tour=1`
      // shows it.
      state = TourState(seen: true, requested: previewParam('tour') == '1');
    } else {
      try {
        state = TourState(seen: dataManager.pref(tourPrefKey) != null);
      } catch (_) {
        state = const TourState(
          seen: true,
        ); // if the phone's memory can't be read, never nag
      }
    }
  }

  TourState state = const TourState();

  /// null until the phone's memory has been read.
  bool? get seen => state.seen;

  /// Asked for from Settings: play it the next time Today is on screen and idle.
  bool get requested => state.requested;

  /// The step on screen (0-based), or null when the tour is not running.
  int? get step => state.step;

  /// The tour is on screen.
  bool get touring => state.step != null;

  /// True when the tour should play as soon as Today is idle (first visit, or asked for again).
  bool get wanted => tourWanted(state);

  void _set(TourState s) {
    state = s;
    notify();
  }

  void _remember() {
    if (!SharedEnv.isPreview) {
      unawaited(
        dataManager.setPref(
          tourPrefKey,
          DateTime.now().toUtc().toIso8601String(),
        ),
      );
    }
  }

  void _change(TourChange c) {
    if (c.remember) _remember();
    _set(c.state);
  }

  /// Today: start it (remembered as soon as it starts, so a half-finished tour never ambushes her next time).
  void start() {
    if (state.step != null) return;
    _change(tour.startTour(state));
  }

  void next() {
    if (state.step == null) return;
    _set(tour.nextTourStep(state));
  }

  /// Skip or finish: the tour goes away at once.
  void end() => _change(tour.endTour(state));

  /// Profile → "Show me around again". The caller then goes to Today, where it starts.
  void replay() => _set(tour.replayTour(state));
}
