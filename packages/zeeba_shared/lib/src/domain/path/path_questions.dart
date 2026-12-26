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
  periods,
  cycle,
  main,
  painWhen,

  /// When she notices the main problem (tiredness, mood, bloating).
  mainWhen,
  also,

  /// The same, about the first of the other problems that can follow the cycle.
  alsoWhen,
  days,
  drinks,
  lastPeriod,

  /// How many days that period lasted (26 Dec 2026).
  lastDays,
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
const pathMulti = {PathQ.also};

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

/// The problems that are about periods: never followed for someone who has said they have none.
const _aboutPeriods = {PathFocus.heavy, PathFocus.timing};

/// The problems she named when asked, the main one first.
List<PathFocus> _named(PathAnswers a) {
  final none = a[PathQ.periods] != null && !pathHasPeriods(a);
  final out = <PathFocus>[];
  for (final id in [
    ...?a[PathQ.main]?.picks,
    ...?a[PathQ.also]?.picks,
  ]) {
    final f = pathFocusOf(id);
    if (f == null || out.contains(f)) continue;
    if (none && _aboutPeriods.contains(f)) continue;
    out.add(f);
  }
  return out;
}

/// Problems she typed about in answer to another question ("I'm home all day, my knees ache"): followed too.
/// They never change which questions are asked.
List<PathFocus> pathMentioned(PathQ q, PathAnswers a) {
  if (q != PathQ.days && q != PathQ.drinks) return const [];
  final named = _named(a);
  final none = !pathHasPeriods(a);
  return [
    for (final f in focusesIn(a[q]?.words ?? ''))
      if (!named.contains(f) && !(none && _aboutPeriods.contains(f))) f,
  ];
}

/// Everything the path follows, the main one first.
List<PathFocus> pathFocuses(PathAnswers a) => {
  ..._named(a),
  ...pathMentioned(PathQ.days, a),
  ...pathMentioned(PathQ.drinks, a),
}.toList();

/// "No", "nothing really" to what bothers her most: an answer, but not something to track by that name.
bool pathNothingMain(PathAnswers a) {
  final main = a[PathQ.main];
  return main != null &&
      main.picks.isEmpty &&
      _no.hasMatch(_plain(main.words)) &&
      main.words.trim().split(RegExp(r'\s+')).length <= 4;
}

final _bleeding = RegExp(r'\b(bleed\w*|bled|spotting)\b');

/// She says she bleeds, and that she has no periods: that is not a heavy period, it is something to see a GP about
/// (nhs.uk, bleeding after the menopause). A test on 26 Dec 2026 had it answered with "I'll put heavy periods
/// first".
bool pathBleedsWithoutPeriods(PathAnswers a) {
  if (a[PathQ.periods] == null || pathHasPeriods(a)) return false;
  for (final q in [PathQ.main, PathQ.also, PathQ.days, PathQ.drinks]) {
    final t = _plain(a[q]?.words ?? '');
    final m = _bleeding.firstMatch(t);
    if (m != null && !_saysNo(t, m.start)) return true;
  }
  return false;
}

/// The answer to [PathQ.lastPeriod] when she gave a day: it also holds how many days that is, today included, so that
/// the next question fits ("still going" only for a recent one).
PathAnswer pathLastPeriodDay(int daysSoFar) =>
    PathAnswer(picks: ['choose_day', 'e$daysSoFar']);

int? _daysSoFar(PathAnswers a) {
  for (final p in a[PathQ.lastPeriod]?.picks ?? const <String>[]) {
    if (p.startsWith('e')) return int.tryParse(p.substring(1));
  }
  return null;
}

/// How many days of her last period go on her record, from its first day. Only the first when she is not sure: a
/// guess is not a record. (Until 26 Dec 2026 it was always the first alone, and the tracker then said her periods
/// last "1 day".)
int pathLastPeriodDays(PathAnswers a) {
  final soFar = _daysSoFar(a) ?? 1;
  final a2 = a[PathQ.lastDays];
  if (a2 == null) return 1;
  if (a2.has('still')) return soFar;
  final n = a2.picks.map(int.tryParse).nonNulls.firstOrNull ?? 1;
  return n.clamp(1, soFar < 1 ? 1 : soFar);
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
  final all = _named(a);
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
///
/// Every question here CHANGES something in the app (what she tracks, what to look out for, the estimate, the
/// reminder). On 23 Dec 2026 the owner had those that changed nothing taken out: age, what she wants from the app,
/// the hardest part of heavy periods, what is hard about the timing, when flushes come, and, for someone without
/// periods, when the problem comes. Do not ask for health information the app does not use.
List<PathQ> pathRoute(
  PathAnswers a, {
  bool askName = false,
  bool askSetUp = false,
}) {
  final periods = pathHasPeriods(a);
  final all = _named(a);
  final main = a[PathQ.main] == null || all.isEmpty ? null : all.first;
  return [
    if (askName) PathQ.name,
    PathQ.periods,
    if (periods) PathQ.cycle,
    PathQ.main,
    if (periods && main == PathFocus.pain) PathQ.painWhen,
    if (periods && pathWhenAbout(PathQ.mainWhen, a) != null) PathQ.mainWhen,
    PathQ.also,
    // Not asked twice: once she has said when the main one comes, the others are followed the same way.
    if (periods &&
        pathWhenAbout(PathQ.mainWhen, a) == null &&
        pathWhenAbout(PathQ.alsoWhen, a) != null)
      PathQ.alsoWhen,
    PathQ.days,
    PathQ.drinks,
    if (askSetUp && periods) PathQ.lastPeriod,
    // Flo and Clue ask it too. Not of one that began today.
    if (askSetUp && periods && (_daysSoFar(a) ?? 1) > 1) PathQ.lastDays,
    if (askSetUp) PathQ.reminder,
  ];
}

/// Four or five choices for each question (none for the name: she types it).
List<String> pathOptions(PathQ q, PathAnswers a) {
  final periods = pathHasPeriods(a);
  switch (q) {
    case PathQ.name:
      return const [];
    case PathQ.periods:
      return const ['yes', 'on_off', 'not_now', 'stopped'];
    case PathQ.cycle:
      return const ['3_4', '4_5', 'over_5', 'changes', 'not_sure'];
    case PathQ.main:
      return periods
          ? const ['pain', 'timing', 'heavy', 'tired', 'mood']
          : const ['pain', 'tired', 'flushes', 'mood', 'bloating'];
    case PathQ.painWhen:
      return const ['before', 'during', 'both', 'any'];
    case PathQ.mainWhen:
    case PathQ.alsoWhen:
      return const ['before', 'during', 'all_time', 'bad_night', 'no_pattern'];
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
    case PathQ.lastPeriod:
      return const ['choose_day', 'not_sure'];
    case PathQ.lastDays:
      final soFar = _daysSoFar(a) ?? 28;
      if (soFar > 10) return const ['4', '5', '6', '7', 'not_sure'];
      final longest = soFar > 6 ? 6 : soFar - 1;
      return [
        'still',
        for (var n = longest < 3 ? 1 : longest - 2; n <= longest; n++) '$n',
        'not_sure',
      ];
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
    if (_saysNo(t, m.start)) continue;
    at[e.key] = m.start;
  }
  return at.keys.toList()..sort((x, y) => at[x]!.compareTo(at[y]!));
}

/// "No pain", "not tired" names a problem she does not have.
bool _saysNo(String t, int before) => RegExp(
  r"\b(no|not|never|without|don'?t (?:have|get|feel)|isn'?t|aren'?t)( \w+)?\s*$",
).hasMatch(t.substring(0, before));

/// A question to the app rather than an answer ("what is the weather like?"): it cannot answer those, so it says so
/// and asks again. Anything that names a problem is an answer, whatever its form ("why am I always tired?").
bool isQuestionBack(PathQ q, String text, PathAnswers a) {
  if (q == PathQ.name || q == PathQ.lastPeriod) return false;
  final t = _plain(text);
  if (readTyped(q, text, a).picks.isNotEmpty || focusesIn(t).isNotEmpty) {
    return false;
  }
  if (_bleeding.hasMatch(t)) return false;
  return t.endsWith('?') ||
      RegExp(
        r"^(what|who|why|how|when|where|which|can you|could you|do you|are you|will you|tell me)\b",
      ).hasMatch(t);
}

/// A time of day she typed ("9pm pls", "half past 7", "at 21:30"), as "21:00"; null when there is none. With no
/// "am" or "morning", an hour up to 11 is the evening: that is when most people look back on a day.
String? readTypedTime(String text) {
  final t = _plain(text);
  final m = RegExp(
    r'\b(half past )?(\d{1,2})(?:[:.](\d{2}))?\s*(a\.?m|p\.?m)?\b',
  ).firstMatch(t);
  if (m == null) return null;
  var hour = int.parse(m[2]!);
  final minute = m[1] != null ? 30 : int.parse(m[3] ?? '0');
  if (hour > 23 || minute > 59) return null;
  final half = m[4]?.replaceAll('.', '');
  if (half != null && (hour > 12 || hour == 0)) return null;
  final morning = half == 'am' || (half == null && t.contains('morning'));
  // "07:30", written as a clock shows it, is what it says.
  final clock = half == null && m[2]!.startsWith('0');
  if (morning) {
    if (hour == 12) hour = 0;
  } else if (!clock && hour < 12) {
    hour += 12;
  }
  return '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';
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
    // A "yes" said first counts, whatever follows ("yes, no two are the same"), unless they come and go or stopped.
    (
      'yes',
      RegExp(
        r'^(?:yes|yeah|yep|yup|i do)\b(?!.*\b(?:stopp?ed|ended|men[aeou]+pau?s\w*|sometimes|come and go|comes and goes|now and then|irregular\w*|skip\w*|on and off|not (?:always|every))\b)',
      ),
    ),
    (
      'stopped',
      // With the ways people misspell them: "my periods stoped, im in the menapause".
      RegExp(
        r'\b(stopp?ed|finished|ended|(?:post)?men[aeou]+pau?s\w*|hyst[aeo]rectomy|no longer|not any ?more)\b',
      ),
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
    // What people say in place of "yes". On 26 Dec 2026 "bad period pain" was read as no periods at all: no tracker
    // and no next period.
    (
      'yes',
      RegExp(
        r'\b(yes|yeah|yep|yup|i do|every month|monthly|most|regular\w*|heavy|light|painful|normal|unfortunately|of course|sure|still (?:have|get)|every (?:\d+|few|two|three|four|five|six) (?:days?|weeks?|months?)|on (?:it|my period|one) (?:now|today)|my last (?:one|period)|(?:bad|awful|horrible|terrible|long|short|late|early) (?:periods?|ones?)|periods? (?:pains?|cramps?|is|are|was|came|started|hurts?)|cramps?)\b',
      ),
    ),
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
    ('20:00', RegExp(r'\b(evening|night|tonight|yes|ok|okay|sure|please)\b')),
    ('13:00', RegExp(r'\b(lunch\w*|midday|noon|afternoon)\b')),
    ('09:00', RegExp(r'\b(morning|breakfast)\b')),
  ],
  PathQ.lastDays: [
    (
      'still',
      RegExp(r"\b(still|on ?going|not (?:finished|over)|hasn'?t (?:finished|stopped|ended)|on it)\b"),
    ),
    ('not_sure', RegExp(r"\b(not sure|unsure|don'?t (?:know|remember)|no idea|can'?t remember)\b")),
  ],
  PathQ.lastPeriod: [
    (
      'not_sure',
      RegExp(r"\b(not sure|unsure|don'?t (?:know|remember)|no idea|ages ago)\b"),
    ),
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
    case PathQ.main:
      // All of them count: the first she names is the main one, the rest are followed too.
      picks = [
        for (final f in focusesIn(t))
          if (pathHasPeriods(a) || !_aboutPeriods.contains(f)) f.name,
      ];
    case PathQ.also:
      picks = [
        for (final f in focusesIn(t))
          if (!(a[PathQ.main]?.has(f.name) ?? false) &&
              (pathHasPeriods(a) || !_aboutPeriods.contains(f)))
            f.name,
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
      picks = _matched(q, t, options);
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
      final time = readTypedTime(t);
      picks = _no.hasMatch(t)
          ? only('no')
          : time != null
          ? [time]
          : _matched(q, t, options);
    case PathQ.lastDays:
      picks = _matched(q, t, options);
      final n = _daysLong(t);
      if (picks.isEmpty && n != null) picks = ['$n'];
    case PathQ.periods:
    case PathQ.painWhen:
    case PathQ.mainWhen:
    case PathQ.alsoWhen:
    case PathQ.days:
    case PathQ.lastPeriod:
      picks = _matched(q, t, options);
  }
  return PathAnswer(picks: picks, words: words);
}

/// "5", "about five days", "a week": how long a period was. Of "4 or 5" the smaller, so that no day is added that she
/// is not sure of. Null when there is no number, or one no period has (over three weeks).
int? _daysLong(String t) {
  final m = RegExp(
    '\\b(\\d+|an?(?! couple)|${_numberWords.keys.join('|')})\\b',
  ).firstMatch(t);
  if (m == null) return null;
  final one = m[1] == 'a' || m[1] == 'an';
  final week = RegExp(r'\bweeks?\b').hasMatch(t);
  if (one && !week && !t.contains('day')) return null;
  final n = one ? 1 : int.tryParse(m[1]!) ?? _numberWords[m[1]]!;
  final days = week ? n * 7 : n;
  return days < 1 || days > 21 ? null : days;
}

/// The first choice whose words are in [t].
List<String> _matched(PathQ q, String t, List<String> options) {
  for (final (o, re) in _words[q] ?? const <(String, RegExp)>[]) {
    if (options.contains(o) && re.hasMatch(t)) return [o];
  }
  return const [];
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
