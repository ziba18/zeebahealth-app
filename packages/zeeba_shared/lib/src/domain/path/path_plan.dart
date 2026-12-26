// Her path: what the app puts first for her, worked out from the first conversation ([buildPathPlan]). One pure
// function on purpose. It is rules, not a model: if a server model ever chooses the path, it replaces this function
// and nothing else changes (and consent, the privacy page and the DPIA change first: her answers are health
// information).
//
// A path is about the problems SHE named. It never names a condition, never gives a likelihood and never says what
// causes anything (owner, 22 Dec 2026, on naming one: "it will be diagnosis, what we don't want to do").
import 'path_questions.dart';

/// Things she can answer each day beside pain, bleeding and a note. Kept on this phone only (see PathBloc).
/// The path picks the first few; after that the list is hers: she can add any of these, take any off, and add
/// anything else under her own name for it (owner, 22 Dec 2026: "it's like a CRM … they should be able to manage
/// and track everything and anything they want regarding their health").
///
/// What is stored is a tracker ID: the name of one of these, or [ownTracker] of her own words. Do not rename them.
enum DayTrack {
  tired,
  mood,
  sleep,
  bloating,
  flushes,
  headache,
  skin,
  stress,
  nausea,
  drinks,
  hours,
  exercise,
  water,
}

/// Pain has its own number (0 to 10) on her record; in patterns it goes by this id.
const painSubject = 'pain';

const _ownPrefix = 'own:';

/// The id of something she named herself.
String ownTracker(String name) =>
    '$_ownPrefix${name.trim().replaceAll(RegExp(r'\s+'), ' ')}';

/// Her name for it, or null for one of the app's own.
String? ownTrackerName(String id) =>
    id.startsWith(_ownPrefix) ? id.substring(_ownPrefix.length) : null;

/// True for an id this app can show.
bool isTracker(String id) =>
    (ownTrackerName(id)?.isNotEmpty ?? false) ||
    DayTrack.values.any((t) => t.name == id);

/// Every one is answered with one of four words (0 to 3); from this one on, the day counts as "a day with it".
int highFrom(String id) => id == DayTrack.hours.name ? 3 : 2;

/// What to look out for: one sign, from one NHS page (read on 22 Dec 2026). The words are in the locale file
/// (`path.look_…`), in our own wording; [url] is where they come from.
enum LookOut {
  gaps('irregular-periods'),
  long('heavy-periods'),
  heavy('heavy-periods'),
  between('vaginal-bleeding-between-periods-or-after-sex'),
  painLife('period-pain'),
  painUrgent('period-pain', urgent: true),
  pelvic('pelvic-pain'),
  tired('tiredness-and-fatigue'),
  mood(
    'mental-health/feelings-symptoms-behaviours/feelings-and-symptoms/low-mood-sadness-depression',
    condition: false,
  ),
  diary('pre-menstrual-syndrome'),
  sleep('insomnia'),
  bloating('bloating'),
  afterStop('menopause/symptoms', urgent: false);

  const LookOut(this._page, {this.urgent = false, this.condition = true});
  final String _page;

  /// Get help the same day (shown first, and said so).
  final bool urgent;
  final bool condition;

  String get url =>
      'https://www.nhs.uk/${condition ? 'conditions/' : ''}$_page/';
}

class PathPlan {
  const PathPlan({
    required this.focuses,
    required this.ownWords,
    required this.hasPeriods,
    required this.tracks,
    required this.lookOuts,
    required this.beforePeriod,
  });

  /// The problems she named, the main one first. Empty when she named only something in her own words.
  final List<PathFocus> focuses;

  /// Her own words for what bothers her, when they matched none of the choices.
  final String ownWords;
  final bool hasPeriods;

  /// Tracker ids to start with: what the log asks each day, beside pain, bleeding and a note.
  final List<String> tracks;
  final List<LookOut> lookOuts;

  /// What she said comes in the run-up to a period.
  final List<PathFocus> beforePeriod;

  PathFocus? get main => focuses.isEmpty ? null : focuses.first;
}

const _trackOf = {
  PathFocus.tired: DayTrack.tired,
  PathFocus.mood: DayTrack.mood,
  PathFocus.sleep: DayTrack.sleep,
  PathFocus.bloating: DayTrack.bloating,
  PathFocus.flushes: DayTrack.flushes,
  PathFocus.headache: DayTrack.headache,
  PathFocus.skin: DayTrack.skin,
};

/// The path starts with at most this many. She can add as many as she likes.
const maxTracks = 5;

PathPlan buildPathPlan(PathAnswers a) {
  final periods = pathHasPeriods(a);
  final focuses = pathFocuses(a);
  final has = focuses.toSet();

  final tracks = <DayTrack>[
    for (final f in focuses) ?_trackOf[f],
  ];
  void add(DayTrack t) {
    if (!tracks.contains(t)) tracks.add(t);
  }

  final drinks = a[PathQ.drinks];
  if (drinks != null && (drinks.has('3_4') || drinks.has('5_plus'))) {
    add(DayTrack.drinks);
  }
  final days = a[PathQ.days];
  if (days != null && (days.has('long_hours') || days.has('shifts'))) {
    add(DayTrack.hours);
  }
  if (has.contains(PathFocus.tired) ||
      has.contains(PathFocus.mood) ||
      has.contains(PathFocus.flushes)) {
    add(DayTrack.sleep);
  }

  final before = <PathFocus>[
    if (periods) ...[
      if (a[PathQ.painWhen]?.has('before') == true ||
          a[PathQ.painWhen]?.has('both') == true)
        PathFocus.pain,
      for (final q in [PathQ.mainWhen, PathQ.alsoWhen])
        if (a[q]?.has('before') == true) ?pathWhenAbout(q, a),
    ],
  ];

  final look = <LookOut>[];
  void see(LookOut l) {
    if (!look.contains(l)) look.add(l);
  }

  for (final f in focuses) {
    switch (f) {
      case PathFocus.pain:
        see(LookOut.painUrgent);
        see(periods ? LookOut.painLife : LookOut.pelvic);
      case PathFocus.timing:
        see(LookOut.gaps);
        see(LookOut.between);
      case PathFocus.heavy:
        see(LookOut.heavy);
        see(LookOut.long);
        see(LookOut.between);
      case PathFocus.tired:
        see(LookOut.tired);
      case PathFocus.mood:
        see(LookOut.mood);
      case PathFocus.bloating:
        see(LookOut.bloating);
      case PathFocus.sleep:
        see(LookOut.sleep);
      case PathFocus.flushes:
        see(LookOut.sleep);
      case PathFocus.headache:
      case PathFocus.skin:
        break; // No NHS sign read for these: the page shows her pattern only.
    }
  }
  if (before.any((f) => f != PathFocus.pain)) see(LookOut.diary);
  final bleeds = pathBleedsWithoutPeriods(a);
  if (bleeds || a[PathQ.periods]?.has('stopped') == true) {
    see(LookOut.afterStop);
  }
  // Someone who named something else entirely still gets the two that hold for anyone with periods.
  if (look.isEmpty && periods) {
    see(LookOut.gaps);
    see(LookOut.painLife);
  }
  // Help the same day first; then, for someone who bleeds and has no periods, that; then the rest as they came.
  int place(LookOut l) => l.urgent
      ? 0
      : bleeds && l == LookOut.afterStop
      ? 1
      : 2;
  final sorted = [
    for (var i = 0; i < 3; i++)
      for (final l in look)
        if (place(l) == i) l,
  ];

  final mainAnswer = a[PathQ.main];
  final own =
      mainAnswer != null && mainAnswer.picks.isEmpty && !pathNothingMain(a)
      ? mainAnswer.words.trim()
      : '';
  return PathPlan(
    focuses: focuses,
    ownWords: own,
    hasPeriods: periods,
    tracks: [
      // Something the app has no word for is tracked under hers, when it is short enough to be a name.
      // (Not bleeding: that has its own place on the log.)
      if (own.isNotEmpty && own.length <= 40 && !bleeds) ownTracker(own),
      for (final t in tracks.take(maxTracks)) t.name,
    ],
    lookOuts: sorted,
    beforePeriod: before,
  );
}
