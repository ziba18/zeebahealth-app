// The first conversation (owner, 22 Dec 2026): "it's a text box, it's like a chat bot … people can choose between
// 4 to 5 answers, and then based on the answer that they first give, the rest of the questions are formed. And
// it's free type plus the options." This file is that conversation without any words or widgets: which question
// comes next ([pathRoute]) and how something she types is read ([readTyped]).
//
// It runs on the phone. Nothing she says here is sent anywhere (see app blocs/path_bloc.dart), and no model reads
// it: a typed answer is matched to the choices by plain words, and what does not match is kept as her own words.
// The words of the questions and choices are in the locale file (`path.q_…`, `path.o_…`).

enum PathQ {
  name,
  age,
  periods,
  cycle,
  main,
  painWhen,
  heavyLike,
  timingHard,
  flushWhen,

  /// When she notices the main problem (tiredness, mood, bloating).
  mainWhen,
  also,

  /// The same, about the first of the other problems that can follow the cycle.
  alsoWhen,
  days,
  drinks,
  goals,
  lastPeriod,
  reminder,
}

/// What she can ask the app to follow. The names are ids: they are stored, so do not rename them.
enum PathFocus {
  timing,
  pain,
  heavy,
  tired,
  mood,
  bloating,
  flushes,
  sleep,
  headache,
  skin,
}

/// One answer: the choices she picked, and what she typed (word for word), if she typed.
class PathAnswer {
  const PathAnswer({this.picks = const [], this.words = ''});
  final List<String> picks;
  final String words;

  bool has(String option) => picks.contains(option);

  Map<String, Object?> toJson() => {
    'picks': picks,
    if (words.isNotEmpty) 'words': words,
  };

  static PathAnswer? fromJson(Object? j) => j is! Map
      ? null
      : PathAnswer(
          picks: [
            for (final p in (j['picks'] as List? ?? const []))
              if (p is String) p,
          ],
          words: j['words'] is String ? j['words'] as String : '',
        );
}

typedef PathAnswers = Map<PathQ, PathAnswer>;

/// The choice that means "none of these" in a question with several answers.
const pathNone = 'none';

/// Questions where she can pick more than one.
const pathMulti = {PathQ.also, PathQ.goals};

/// True unless she said her periods have stopped or that she has none now.
bool pathHasPeriods(PathAnswers a) {
  final p = a[PathQ.periods];
  return p != null && (p.has('yes') || p.has('on_off'));
}

PathFocus? pathFocusOf(String id) {
  for (final f in PathFocus.values) {
    if (f.name == id) return f;
  }
  return null;
}

/// The problems she named, the main one first.
List<PathFocus> pathFocuses(PathAnswers a) {
  final out = <PathFocus>[];
  for (final id in [
    ...?a[PathQ.main]?.picks,
    ...?a[PathQ.also]?.picks,
  ]) {
    final f = pathFocusOf(id);
    if (f != null && !out.contains(f)) out.add(f);
  }
  return out;
}

const _canFollowCycle = {
  PathFocus.tired,
  PathFocus.mood,
  PathFocus.bloating,
  PathFocus.sleep,
  PathFocus.headache,
  PathFocus.skin,
};

/// The problem [PathQ.mainWhen] / [PathQ.alsoWhen] asks about.
PathFocus? pathWhenAbout(PathQ q, PathAnswers a) {
  final all = pathFocuses(a);
  if (all.isEmpty) return null;
  if (q == PathQ.mainWhen) {
    return _canFollowCycle.contains(all.first) ? all.first : null;
  }
  for (final f in all.skip(1)) {
    if (_canFollowCycle.contains(f)) return f;
  }
  return null;
}

/// Every question of this conversation, in order, given what she has said so far. Later ones appear, change or
/// go as she answers: the next question is the first one here without an answer.
List<PathQ> pathRoute(
  PathAnswers a, {
  bool askName = false,
  bool askSetUp = false,
}) {
  final periods = pathHasPeriods(a);
  final all = pathFocuses(a);
  final main = a[PathQ.main] == null || all.isEmpty ? null : all.first;
  return [
    if (askName) PathQ.name,
    PathQ.age,
    PathQ.periods,
    if (periods) PathQ.cycle,
    PathQ.main,
    if (main == PathFocus.pain) PathQ.painWhen,
    if (main == PathFocus.heavy) PathQ.heavyLike,
    if (main == PathFocus.timing) PathQ.timingHard,
    if (main == PathFocus.flushes) PathQ.flushWhen,
    if (pathWhenAbout(PathQ.mainWhen, a) != null) PathQ.mainWhen,
    PathQ.also,
    // Not asked twice: once she has said when the main one comes, the others are followed the same way.
    if (pathWhenAbout(PathQ.mainWhen, a) == null &&
        pathWhenAbout(PathQ.alsoWhen, a) != null)
      PathQ.alsoWhen,
    PathQ.days,
    PathQ.drinks,
    PathQ.goals,
    if (askSetUp && periods) PathQ.lastPeriod,
    if (askSetUp) PathQ.reminder,
  ];
}

/// Four or five choices for each question (none for the name: she types it).
List<String> pathOptions(PathQ q, PathAnswers a) {
  final periods = pathHasPeriods(a);
  switch (q) {
    case PathQ.name:
      return const [];
    case PathQ.age:
      return const ['16_17', '18_25', '26_35', '36_45', '46_plus'];
    case PathQ.periods:
      return const ['yes', 'on_off', 'not_now', 'stopped'];
    case PathQ.cycle:
      return const ['3_4', '4_5', 'over_5', 'changes', 'not_sure'];
    case PathQ.main:
      return periods
          ? const ['pain', 'timing', 'heavy', 'tired', 'mood']
          : const ['pain', 'tired', 'flushes', 'mood', 'bloating'];
    case PathQ.painWhen:
      return periods
          ? const ['before', 'during', 'both', 'any']
          : const ['most_days', 'comes_goes', 'moving', 'eating'];
    case PathQ.heavyLike:
      return const ['often', 'long', 'clots', 'leaks', 'stops_me'];
    case PathQ.timingHard:
      return const ['never_know', 'skips', 'too_often', 'between'];
    case PathQ.flushWhen:
      return const ['day', 'night', 'both', 'comes_goes'];
    case PathQ.mainWhen:
    case PathQ.alsoWhen:
      return periods
          ? const ['before', 'during', 'all_time', 'bad_night', 'no_pattern']
          : const ['morning', 'evening', 'all_time', 'bad_night', 'no_pattern'];
    case PathQ.also:
      final main = pathFocuses({PathQ.main: ?a[PathQ.main]});
      final list = periods
          ? const ['tired', 'mood', 'pain', 'bloating', 'timing', 'heavy']
          : const ['sleep', 'tired', 'mood', 'pain', 'headache'];
      return [
        ...list.where((o) => !main.contains(pathFocusOf(o))).take(4),
        pathNone,
      ];
    case PathQ.days:
      return const ['long_hours', 'on_feet', 'shifts', 'home', 'varies'];
    case PathQ.drinks:
      return const ['none', '1_2', '3_4', '5_plus'];
    case PathQ.goals:
      return periods
          ? const ['predict', 'lookout', 'patterns', 'doctor', 'work']
          : const ['lookout', 'patterns', 'doctor', 'work'];
    case PathQ.lastPeriod:
      return const ['choose_day', 'not_sure'];
    case PathQ.reminder:
      return const ['20:00', '13:00', '09:00', 'no'];
  }
}

// ---- reading what she types ----------------------------------------------------------------------

final _focusWords = <PathFocus, RegExp>{
  PathFocus.timing: RegExp(
    r"\b(irregular\w*|all over the place|unpredictab\w*|predict\w*|when (?:it|they|my period)(?:'s| is| are|'re)? (?:coming|due|next)|miss(?:ed|ing) (?:a |my )?periods?|skip\w*|late|never know)\b",
  ),
  PathFocus.heavy: RegExp(
    r'\b(heavy|heavily|flood\w*|clots?|soak\w*|leak\w*|bleed(?:ing)? (?:a lot|so much|too much|for (?:weeks|ages)))\b',
  ),
  PathFocus.pain: RegExp(
    r'\b(pains?|painful|hurts?|hurting|cramp\w*|ache|aches|aching|agony|sore|stabbing|endo(?:metriosis)?)\b',
  ),
  PathFocus.tired: RegExp(
    r'\b(tired\w*|exhaust\w*|fatigue\w*|knackered|shattered|drained|worn out|wiped out|no energy|low energy|sleepy)\b',
  ),
  PathFocus.mood: RegExp(
    r'\b(moods?|moody|low|sad|down|anxi\w*|irritab\w*|angry|anger|rage|cry\w*|tearful|depress\w*|stress\w*|snapp\w*)\b',
  ),
  PathFocus.bloating: RegExp(r'\b(bloat\w*|swollen (?:tummy|belly|stomach))\b'),
  PathFocus.flushes: RegExp(
    r'\b((?:hot )?flush\w*|(?:hot )?flash\w*|night sweats?|sweat\w*)\b',
  ),
  PathFocus.sleep: RegExp(
    r"\b(insomnia|sleep(?:ing)?|can'?t sleep|awake at night|waking up)\b",
  ),
  PathFocus.headache: RegExp(r'\b(head ?aches?|migraines?)\b'),
  PathFocus.skin: RegExp(r'\b(skin|acne|spots|breakouts?|facial hair)\b'),
};

/// The problems named in [text], in the order she named them.
List<PathFocus> focusesIn(String text) {
  final t = _plain(text);
  final at = <PathFocus, int>{};
  for (final e in _focusWords.entries) {
    final m = e.value.firstMatch(t);
    if (m == null) continue;
    // "No pain", "not tired" names a problem she does not have.
    if (RegExp(
      r"\b(no|not|never|without|don'?t (?:have|get|feel)|isn'?t|aren'?t)( \w+)?\s*$",
    ).hasMatch(t.substring(0, m.start))) {
      continue;
    }
    at[e.key] = m.start;
  }
  return at.keys.toList()..sort((x, y) => at[x]!.compareTo(at[y]!));
}

String _plain(String s) =>
    s.toLowerCase().replaceAll('’', "'").replaceAll('–', '-').trim();

const _numberWords = {
  'one': 1,
  'a couple': 2,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'ten': 10,
};

/// The largest number in [t] ("3 or 4 coffees" is 4), digits or words.
int? _number(String t) {
  int? best;
  for (final m in RegExp(r'\d+').allMatches(t)) {
    final n = int.tryParse(m[0]!);
    if (n != null && (best == null || n > best)) best = n;
  }
  for (final e in _numberWords.entries) {
    if (RegExp('\\b${e.key}\\b').hasMatch(t) &&
        (best == null || e.value > best)) {
      best = e.value;
    }
  }
  return best;
}

final _no = RegExp(r"^(no|nope|nah|none|nothing|never|not really|no thanks)\b");

/// For the questions that are not about naming a problem: option → words that mean it, tried in order.
final _words = <PathQ, List<(String, RegExp)>>{
  PathQ.periods: [
    (
      'stopped',
      RegExp(r'\b(stopped|menopaus\w*|hysterectomy|no longer|not any ?more)\b'),
    ),
    (
      'not_now',
      RegExp(
        r"\b(not at the moment|not (?:right )?now|pregnan\w*|breastfeeding|coil|implant|injection|don'?t (?:have|get)|no)\b",
      ),
    ),
    (
      'on_off',
      RegExp(
        r'\b(sometimes|come and go|comes and goes|now and then|irregular\w*|skip\w*|on and off|not (?:always|every))\b',
      ),
    ),
    ('yes', RegExp(r'\b(yes|yeah|yep|yup|i do|every month|monthly|most)\b')),
  ],
  PathQ.cycle: [
    (
      'changes',
      RegExp(
        r"\b(irregular\w*|chang\w*|var(?:y|ies)|different|random\w*|all over|never the same|unpredictab\w*|depends)\b",
      ),
    ),
    ('not_sure', RegExp(r"\b(not sure|unsure|don'?t know|no idea|dunno)\b")),
  ],
  PathQ.painWhen: [
    ('both', RegExp(r'\b(both|before and during|before and after)\b')),
    ('before', RegExp(r'\b(before|leading up|week (?:before|prior))\b')),
    ('during', RegExp(r'\b(during|on my period|first (?:day|days)|while)\b')),
    (
      'any',
      RegExp(
        r'\b(any ?time|all the time|always|random\w*|every ?day|constant\w*|whenever)\b',
      ),
    ),
    ('most_days', RegExp(r'\b(most days|every ?day|always|all the time)\b')),
    ('comes_goes', RegExp(r'\b(comes and goes|on and off|sometimes)\b')),
    ('moving', RegExp(r'\b(mov\w*|walk\w*|exercis\w*|stand\w*|sit\w*)\b')),
    ('eating', RegExp(r'\b(eat\w*|food|meals?)\b')),
  ],
  PathQ.heavyLike: [
    ('clots', RegExp(r'\bclots?\b')),
    ('leaks', RegExp(r'\b(leak\w*|flood\w*|through my|sheets|clothes)\b')),
    ('long', RegExp(r'\b(long|weeks?|days|goes on)\b')),
    ('often', RegExp(r'\b(chang\w*|every (?:hour|two)|pads?|tampons?)\b')),
    ('stops_me', RegExp(r"\b(stops?|work|school|can'?t|cancel\w*)\b")),
  ],
  PathQ.timingHard: [
    ('between', RegExp(r'\b(between|spotting|in the middle)\b')),
    ('skips', RegExp(r'\b(skip\w*|miss\w*|months without|disappear\w*)\b')),
    ('too_often', RegExp(r'\b(too often|twice a month|every two weeks)\b')),
    ('never_know', RegExp(r'\b(never know|surpris\w*|predict\w*|random\w*)\b')),
  ],
  PathQ.flushWhen: [
    ('both', RegExp(r'\b(both|day and night|all the time)\b')),
    ('night', RegExp(r'\b(nights?|bed|sleep\w*)\b')),
    ('day', RegExp(r'\b(days?|work|morning|afternoon)\b')),
    ('comes_goes', RegExp(r'\b(comes and goes|on and off|sometimes|weeks)\b')),
  ],
  PathQ.mainWhen: _whenWords,
  PathQ.alsoWhen: _whenWords,
  PathQ.days: [
    ('shifts', RegExp(r'\b(shifts?|nights?)\b')),
    (
      'long_hours',
      RegExp(
        r'\b(long (?:hours|days)|overtime|full[- ]?time|busy|1[0-9] hours|desk|office)\b',
      ),
    ),
    ('on_feet', RegExp(r'\b(feet|standing|walking|active|physical)\b')),
    ('home', RegExp(r'\b(home|not working|kids|children|retired)\b')),
    ('varies', RegExp(r'\b(var(?:y|ies)|depends|different|changes|mix)\b')),
  ],
  PathQ.reminder: [
    ('20:00', RegExp(r'\b(evening|night|8 ?pm|20|yes|ok|sure)\b')),
    ('13:00', RegExp(r'\b(lunch\w*|midday|afternoon|1 ?pm)\b')),
    ('09:00', RegExp(r'\b(morning|9 ?am|breakfast)\b')),
  ],
  PathQ.lastPeriod: [
    (
      'not_sure',
      RegExp(r"\b(not sure|unsure|don'?t (?:know|remember)|no idea|ages ago)\b"),
    ),
  ],
  PathQ.goals: [
    ('predict', RegExp(r'\b(predict\w*|when (?:it|my|the)\b|coming|next)\b')),
    ('lookout', RegExp(r'\b(look out|watch|warning|signs?|worr\w*)\b')),
    ('patterns', RegExp(r'\b(patterns?|why|triggers?|understand)\b')),
    ('doctor', RegExp(r'\b(doctor|gp|appointment|evidence|proof|serious\w*)\b')),
    ('work', RegExp(r'\b(work|school|uni\w*|job|boss|life)\b')),
  ],
};

final _whenWords = <(String, RegExp)>[
  (
    'before',
    RegExp(
      r'\b(before|leading up|run[- ]up|pms|week (?:before|prior)|prior to)\b',
    ),
  ),
  ('during', RegExp(r'\b(during|on my period|while)\b')),
  ('bad_night', RegExp(r'\b(sleep\w*|slept|bad night|awake)\b')),
  (
    'all_time',
    RegExp(r'\b(all the time|always|every ?day|constant\w*|the whole time)\b'),
  ),
  ('morning', RegExp(r'\b(mornings?|wake|waking)\b')),
  ('evening', RegExp(r'\b(evenings?|afternoons?|nights?)\b')),
  (
    'no_pattern',
    RegExp(r"\b(random\w*|no pattern|don'?t know|not sure|varies)\b"),
  ),
];

/// What she typed, as an answer. The choices it matches become picks; her words are always kept. A typed answer
/// is always an answer: with nothing matched the conversation goes on, and her words stand on their own.
PathAnswer readTyped(PathQ q, String text, PathAnswers a) {
  final words = text.trim();
  final t = _plain(text);
  final options = pathOptions(q, a);
  List<String> only(String o) => options.contains(o) ? [o] : const [];

  List<String> picks = const [];
  switch (q) {
    case PathQ.name:
      break;
    case PathQ.age:
      final n = _number(t);
      if (n != null && n < 120) {
        picks = only(
          n < 18
              ? '16_17'
              : n <= 25
              ? '18_25'
              : n <= 35
              ? '26_35'
              : n <= 45
              ? '36_45'
              : '46_plus',
        );
      }
    case PathQ.main:
      // All of them count: the first she names is the main one, the rest are followed too.
      picks = [for (final f in focusesIn(t)) f.name];
    case PathQ.also:
      picks = [
        for (final f in focusesIn(t))
          if (!(a[PathQ.main]?.has(f.name) ?? false)) f.name,
      ];
      if (picks.isEmpty && _no.hasMatch(t)) picks = const [pathNone];
    case PathQ.drinks:
      final n = _number(t);
      if (n != null) {
        picks = only(
          n == 0
              ? 'none'
              : n <= 2
              ? '1_2'
              : n <= 4
              ? '3_4'
              : '5_plus',
        );
      } else if (_no.hasMatch(t) || t.contains("don't")) {
        picks = only('none');
      } else if (RegExp(r'\b(a lot|loads|lots|so much|too much)\b').hasMatch(t)) {
        picks = only('5_plus');
      }
    case PathQ.cycle:
      picks = _matched(q, t, options, many: false);
      final n = _number(t);
      if (picks.isEmpty && n != null) {
        final days = n <= 8 ? n * 7 : n;
        picks = only(
          days <= 28
              ? '3_4'
              : days <= 35
              ? '4_5'
              : 'over_5',
        );
      } else if (picks.isEmpty && RegExp(r'\bmonth').hasMatch(t)) {
        picks = only('4_5');
      }
    case PathQ.reminder:
      picks = _no.hasMatch(t) ? only('no') : _matched(q, t, options, many: false);
    case PathQ.goals:
      picks = _matched(q, t, options, many: true);
    case PathQ.periods:
    case PathQ.painWhen:
    case PathQ.heavyLike:
    case PathQ.timingHard:
    case PathQ.flushWhen:
    case PathQ.mainWhen:
    case PathQ.alsoWhen:
    case PathQ.days:
    case PathQ.lastPeriod:
      picks = _matched(q, t, options, many: false);
  }
  return PathAnswer(picks: picks, words: words);
}

List<String> _matched(
  PathQ q,
  String t,
  List<String> options, {
  required bool many,
}) {
  final out = <String>[];
  for (final (o, re) in _words[q] ?? const <(String, RegExp)>[]) {
    if (!options.contains(o) || !re.hasMatch(t)) continue;
    out.add(o);
    if (!many) break;
  }
  return out;
}

const _months = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

/// A day she typed ("yesterday", "10 days ago", "12 September", "12/9"), as a date key; null when there is none
/// to read. Never a day after [today]: "12 December" said in September is last December.
String? readTypedDay(String text, String today) {
  final t = _plain(text);
  String back(int n) {
    final p = today.split('-').map(int.parse).toList();
    final d = DateTime.utc(p[0], p[1], p[2]).subtract(Duration(days: n));
    return _key(d);
  }

  if (RegExp(r'\btoday\b').hasMatch(t)) return today;
  if (RegExp(r'\byesterday\b').hasMatch(t)) return back(1);
  final ago = RegExp(r'\b(\w+(?: couple)?) (day|week)s? ago\b').firstMatch(t);
  if (ago != null) {
    final n = ago[1] == 'a' ? 1 : _number(ago[1]!);
    if (n != null) return back(ago[2] == 'week' ? n * 7 : n);
  }
  if (RegExp(r'\blast week\b').hasMatch(t)) return back(7);
  int? day, month;
  final named = RegExp(
    r'\b(\d{1,2})(?:st|nd|rd|th)?(?: of)? ([a-z]{3})[a-z]*\b',
  ).firstMatch(t);
  final american = RegExp(
    r'\b([a-z]{3})[a-z]* (\d{1,2})(?:st|nd|rd|th)?\b',
  ).firstMatch(t);
  final digits = RegExp(r'\b(\d{1,2})[/.](\d{1,2})\b').firstMatch(t);
  if (named != null && _months.contains(named[2])) {
    day = int.parse(named[1]!);
    month = _months.indexOf(named[2]!) + 1;
  } else if (american != null && _months.contains(american[1])) {
    day = int.parse(american[2]!);
    month = _months.indexOf(american[1]!) + 1;
  } else if (digits != null) {
    day = int.parse(digits[1]!);
    month = int.parse(digits[2]!);
  }
  if (day == null || month == null || month < 1 || month > 12) return null;
  final year = int.parse(today.substring(0, 4));
  for (final y in [year, year - 1]) {
    final d = DateTime.utc(y, month, day);
    if (d.day != day || d.month != month) return null;
    final key = _key(d);
    if (key.compareTo(today) <= 0) return key;
  }
  return null;
}

String _key(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
