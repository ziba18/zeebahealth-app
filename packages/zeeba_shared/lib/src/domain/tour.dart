// The guided tour. First built on 11 Nov 2026 as four steps on Today (port of rn_legacy/lib/tour.ts); since
// 7 Dec 2026 it walks through the whole app: Today, Evidence, Charts (added 9 Dec 2026), For my doctor and
// Profile, changing screen by itself as it goes. This file is the tour's data and state rules; the picture is the app's
// guide/tour_overlay.dart (drawn with the flow_showcase package), and the state lives in an app-side bloc.
//
//   - Seen once per phone (pref `zeeba.tour.v1`), replayable from Settings ("Show me around again").
//   - Screens mark the things the tour points at with a GlobalKey per TourTarget (kit/tour_target.dart).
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
  noteMore('note-more'),
  tabEvidence('tab-evidence'),
  evidenceViews('evidence-views'),
  tabCharts('tab-charts'),
  chartsRange('charts-range'),
  chartsFirst('charts-first'),
  tabDoctor('tab-doctor'),
  doctorReport('doctor-report'),
  doctorShare('doctor-share'),
  avatar('avatar'),
  profileSettings('profile-settings'),
  profileTools('profile-tools');

  const TourTarget(this.wire);
  final String wire;
}

/// The screen a step's target is on. The app opens it before the step shows.
enum TourScreen { today, evidence, charts, doctor, profile }

/// Window rectangle of a target (logical pixels).
typedef TourRect = ({double x, double y, double w, double h});

class TourStep {
  final TourTarget target;
  final TourScreen screen;

  /// A few words: what this is.
  final String title;

  /// One or two short sentences: what she can do with it. No medical content.
  final String text;
  const TourStep(this.target, this.screen, this.title, this.text);
}

/// The walk, in order. Plain, warm words; "pain" is said plainly; nothing here predicts or advises.
const tourSteps = <TourStep>[
  TourStep(
    TourTarget.checkin,
    TourScreen.today,
    'Start here',
    'One button logs your day: pain, bleeding and a note. Tick what to log; one Save at the end.',
  ),
  TourStep(
    TourTarget.noteMore,
    TourScreen.today,
    'The + is always here',
    'On any tab, it opens the same log. Add only what matters to you.',
  ),
  TourStep(
    TourTarget.tabEvidence,
    TourScreen.today,
    'Next stop: your records',
    'Everything you save gathers here. Come and see.',
  ),
  TourStep(
    TourTarget.evidenceViews,
    TourScreen.evidence,
    'One list, newest first',
    'Everything you save lines up here. This button shows it on a calendar.',
  ),
  TourStep(
    TourTarget.tabCharts,
    TourScreen.evidence,
    'Next stop: your charts',
    'What you save is drawn for you, on a page of its own.',
  ),
  TourStep(
    TourTarget.chartsRange,
    TourScreen.charts,
    'Four weeks or twelve',
    'Choose how far back the charts look.',
  ),
  // Points at the first chart, or at the empty page's message on a new account: the words fit both.
  TourStep(
    TourTarget.chartsFirst,
    TourScreen.charts,
    'Your record, drawn',
    'Pain, bleeding, where it hurt and what it cost you. Only your own entries, counted.',
  ),
  TourStep(
    TourTarget.tabDoctor,
    TourScreen.charts,
    'Next stop: your report',
    'Your record becomes one clear page for your appointment.',
  ),
  TourStep(
    TourTarget.doctorReport,
    TourScreen.doctor,
    'Your report',
    'Your words and your dates, on one page. Read it before you share it.',
  ),
  TourStep(
    TourTarget.doctorShare,
    TourScreen.doctor,
    'Share it your way',
    'Send a PDF, print it, or show it on your phone in the room.',
  ),
  TourStep(
    TourTarget.profileSettings,
    TourScreen.profile,
    'Make it yours',
    'Set a gentle daily reminder, and lock the app if you like.',
  ),
  TourStep(
    TourTarget.profileTools,
    TourScreen.profile,
    'Extras, when you want them',
    'The period tracker and pictures to share live here. That is the tour.',
  ),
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
