// Port of the pure part of rn_legacy/lib/tour.ts.
// The guided tour (11 Nov 2026): the first time she reaches Today, Wren points at four things, one at a time.
// This file is the tour's data and state rules; the picture is the app's guide/tour_overlay.dart, and the state
// lives in an app-side bloc.
//
//   - Seen once per phone (pref `zeeba.tour.v1`), replayable from Settings ("Show me around again").
//   - Screens mark the things Wren points at (RN `useTourTarget('checkin')`; in Flutter a GlobalKey per
//     TourTarget registered with the bloc) and the overlay asks where they are on screen (RN `measureTarget()`;
//     in Flutter the key's RenderBox). That measuring is widget code, so it is not here.
//   - Nothing here touches her records or the network.
//
// Storage (app side): on start-up read pref [tourPrefKey]: present → seen = true, absent → seen = false, read
// error → seen = true ("if the phone's memory can't be read, never nag"). In design preview do not read it:
// seen = true and requested = (previewParam('tour') == '1') — the tour does not start by itself there
// (reviewers' screenshots stay clean). Whenever a transition returns `remember: true`, write
// DateTime.now().toUtc().toIso8601String() to [tourPrefKey] (skip in preview).
import '../env.dart';
import '../cache/storage_keys.dart';

const tourPrefKey = PrefKeys.tour;

enum TourTarget {
  checkin('checkin'),
  tabEvidence('tab-evidence'),
  tabDoctor('tab-doctor'),
  avatar('avatar');

  const TourTarget(this.wire);
  final String wire;
}

/// Window rectangle of a target (logical pixels).
typedef TourRect = ({double x, double y, double w, double h});

class TourStep {
  final TourTarget target;
  final String text;
  final double pad;
  final double radius;
  const TourStep(this.target, this.text, this.pad, this.radius);
}

/// One step: what Wren points at and says. Eight words or fewer, no medical content.
const tourSteps = <TourStep>[
  TourStep(TourTarget.checkin, 'Start here. Slide or tap a number.', 10, 22),
  TourStep(
    TourTarget.tabEvidence,
    'Your entries turn into charts here.',
    2,
    28,
  ),
  TourStep(TourTarget.tabDoctor, 'Your report for the doctor is here.', 2, 28),
  TourStep(TourTarget.avatar, 'Your profile and settings are here.', 8, 30),
];

/// Design preview only (never true in a real build): a value from the page address, so a reviewer can open a
/// state directly: `/today?tour=1`, `/today?milestone=days7`, `/today?seed=empty`. Null outside preview, and on
/// phones (no page address).
String? previewParam(String name) {
  if (!SharedEnv.isPreview) return null;
  try {
    return Uri.base.queryParameters[name];
  } catch (_) {
    return null;
  }
}

class TourState {
  /// null until the phone's memory has been read.
  final bool? seen;

  /// Asked for from Settings: play it the next time Today is on screen and idle.
  final bool requested;

  /// The step on screen (0-based), or null when the tour is not running.
  final int? step;
  const TourState({this.seen, this.requested = false, this.step});

  TourState copyWith({
    bool? seen,
    bool? requested,
    int? step,
    bool clearStep = false,
  }) => TourState(
    seen: seen ?? this.seen,
    requested: requested ?? this.requested,
    step: clearStep ? null : (step ?? this.step),
  );
}

/// A new state plus whether the app must write the "seen" pref now.
typedef TourChange = ({TourState state, bool remember});

TourState _remembered(TourState s) => s.copyWith(seen: true, requested: false);

/// True when the tour should play as soon as Today is idle (first visit, or asked for again).
bool tourWanted(TourState s) =>
    s.step == null && (s.requested || s.seen == false);

TourChange startTour(TourState s) {
  if (s.step != null) return (state: s, remember: false);
  // Remembered as soon as it starts: if the app is closed half-way it must not ambush her next time.
  return (state: _remembered(s).copyWith(step: 0), remember: true);
}

TourState nextTourStep(TourState s) {
  final step = s.step;
  if (step == null) return s;
  return step + 1 >= tourSteps.length
      ? s.copyWith(clearStep: true)
      : s.copyWith(step: step + 1);
}

/// Skip or finish: the tour goes away at once.
TourChange endTour(TourState s) =>
    (state: _remembered(s).copyWith(clearStep: true), remember: true);

/// Settings → "Show me around again". The caller then goes to Today, where it starts.
TourState replayTour(TourState s) =>
    s.copyWith(requested: true, clearStep: true);
