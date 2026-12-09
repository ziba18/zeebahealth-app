// Port of rn_legacy/components/zeeba/capture/infer.ts.
// Gap-based follow-ups for the capture sheet. Pre-fills only from words Sam actually used
// (never turns a vague "right side" into a named zone), and asks only about what is still empty.
// Pure functions — no widgets. Every regex is the RN source unchanged (Dart RegExp has the same semantics).
import 'dart:math' as math;

import '../js.dart';

enum Question { strength, where, when, impact }

const allQuestions = [
  Question.strength,
  Question.where,
  Question.when,
  Question.impact,
];

class Prefill {
  final List<String>? zones;

  /// Period timing ("When"). Only from an unambiguous phrase; otherwise the chip question asks.
  final String? when;

  /// "How long" — "Since Tuesday", "For 3 days". Never put into `when` (UX #4).
  final String? duration;
  final List<String>? impacts;
  final int? worst;

  /// What she has tried, her words verbatim from the verb on: "Tried a hot water bottle" (N14).
  final String? tried;
  const Prefill({
    this.zones,
    this.when,
    this.duration,
    this.impacts,
    this.worst,
    this.tried,
  });

  Map<String, Object?> toJson() => {
    'zones': zones,
    'when': when,
    'duration': duration,
    'impacts': impacts,
    'worst': worst,
    'tried': tried,
  }..removeWhere((_, v) => v == null);
}

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// Body zones named in Sam's words. Left/right only count when she also said where (tummy, belly…).
List<String> _zonesFrom(String lower) {
  final zones = <String>{};
  final tummy = RegExp(
    r'\b(tummy|belly|stomach|abdomen|pelvis|pelvic|low down|lower down)\b',
  ).hasMatch(lower);
  // Each clause on its own, so "the right was fine but the left hurt" only keeps the left.
  for (final c in _clausesOf(lower)) {
    if (_clear.hasMatch(c) && !_lost.hasMatch(c)) continue;
    if (tummy && RegExp(r'\bleft\b').hasMatch(c)) zones.add('Lower tummy left');
    if (tummy && RegExp(r'\b(centre|center|middle)\b').hasMatch(c)) {
      zones.add('Lower tummy centre');
    }
    if (tummy && RegExp(r'\bright\b').hasMatch(c)) {
      zones.add('Lower tummy right');
    }
    if (tummy && RegExp(r'\bboth sides\b').hasMatch(c)) {
      zones.addAll(['Lower tummy left', 'Lower tummy right']);
    }
    if (RegExp(
      r'\b(lower back|my back|me back|back pain|back ache|backache|in my back|(?:sore|aching|achy|painful|tender|stiff) back)\b',
    ).hasMatch(c)) {
      zones.add('Lower back');
    }
    if (RegExp(r'\bdeep inside\b|\bdeep\b[^.,;]{0,20}\binside\b').hasMatch(c)) {
      zones.add('Deep inside');
    }
    if (RegExp(r'\blegs?\b').hasMatch(c)) zones.add('Legs');
    if (RegExp(r'\b(my bottom|in my bottom|bum)\b').hasMatch(c)) {
      zones.add('Bottom');
    }
  }
  return zones.toList();
}

final _sinceRe = RegExp(
  '\\bsince (${[..._weekdays, 'yesterday', 'this morning', 'last night', 'last week', 'last month', 'the weekend'].join('|')})\\b',
);
final _weekdayRe = RegExp('\\b(${_weekdays.join('|')})\\b');
final _forNRe = RegExp(
  r"\b(?:for (?:about |around |the last |the past )?|(?:it'?s |it has |has )?been (?:about |around )?)(\d+|a|an|one|two|three|four|five|six|seven|a few|a couple of) (days?|weeks?|months?|years?)\b",
);

/// How long, lifted from her words: "Since Tuesday", "For 3 days".
String? _durationFrom(String lowerIn) {
  // How long she has been taking a remedy is not how long it has hurt ("taking magnesium for a week").
  final lower = lowerIn.replaceAll(
    RegExp(r'\b(?:been )?(?:taking|using|trying)\b[^.,;!?]*'),
    ' ',
  );
  final since = _sinceRe.firstMatch(lower);
  if (since != null) {
    return capFirst(
      since[0]!,
    ).replaceFirstMapped(_weekdayRe, (w) => capFirst(w[0]!));
  }
  final forN = _forNRe.firstMatch(lower);
  if (forN != null) return capFirst(forN[0]!);
  return null;
}

/// Period timing only when she was unambiguous ("only on my period", "all the time"). A bare
/// "during my period" doesn't say whether it also happens at other times, so the chip question asks.
String? _whenFrom(String lower) {
  // "tired all the time" is about tiredness, not when the pain comes.
  final timed = lower.replaceAll(
    RegExp(
      r'\b(?:tired|exhausted|knackered|shattered|fatigued|drained|sleepy|worn out|bloated|hungry|thirsty|spotty)\s+(?:\w+\s+){0,1}(?:all the time|constantly|every day|non-?stop)\b',
    ),
    ' ',
  );
  if (RegExp(
    r'\b(all the time|constant(ly)?|every day|non-?stop)\b',
  ).hasMatch(timed)) {
    return 'All the time';
  }
  // "it hurts between periods" counts; "between cycles it's fine" does not (needs a symptom word and no all-clear in that clause).
  for (final c in _clausesOf(lower)) {
    if (RegExp(
          r'\b(?:outside|between) (?:of )?(?:my )?(?:periods?|cycles?)\b',
        ).hasMatch(c) &&
        RegExp(
          r'\b(?:hurt\w*|pain\w*|ache\w*|aching|cramp\w*|sore|twinges?)\b',
        ).hasMatch(c) &&
        !_clear.hasMatch(c)) {
      return 'At other times too';
    }
  }
  // Explicitly also at other times (chip "At other times too"); a negation next to it ("no pain outside my period") is left to the chip question.
  if (!RegExp(
        r"\b(?:no|not|never|nothing|n['’]t|without)\b[^.,;]{0,25}\b(?:outside|between|other times)\b",
      ).hasMatch(lower) &&
      (RegExp(
        r'\bother times (?:too|as well)\b|\b(?:not just|not only|more than just)\b[^.,;]{0,25}\bperiods?\b',
      ).hasMatch(lower))) {
    return 'At other times too';
  }
  if (RegExp(r"\b(?:never|not|n['’]t|no) (?:\w+ )?only\b").hasMatch(lower)) {
    return null; // "never only on my period", "not only around my period"
  }
  if (RegExp(
    r'\bonly (?:\w+ )?(?:(?:hurts?|happens?|get|gets) )?(?:during|on|around|before|with) my period\b',
  ).hasMatch(lower)) {
    return 'Only around my period';
  }
  if (RegExp(
    r'\b(?:during|on|around|with) my periods? only\b',
  ).hasMatch(lower)) {
    return 'Only around my period';
  }
  return null;
}

final _clauseSplit = RegExp(r'[.,;!?]|\bbut\b|\bthough\b|\bwhich\b');

/// Clauses split on punctuation and "but", so a negation only reaches its own clause.
List<String> _clausesOf(String lower) => lower
    .split(_clauseSplit)
    .map((c) => c.trim())
    .where((c) => c.isNotEmpty)
    .toList();
// Negation or an all-clear: the thing was NOT affected ("no pain at work", "work was fine").
final _lost = RegExp(
  r"\b(skipped|(?:didn'?t|did not) (?:go|make it|manage)|couldn'?t|could not|can'?t|cannot|unable|not able|wasn'?t able|missed|bail(?:ed)?|had to (?:leave|stop|cancel|miss)|(?:went|go|gone|came|come|sent) home|left early|was a no)\b",
);
final _clear = RegExp(
  r"\b(no|not|nothing|never|without|fine|ok|okay|good|alright|normal|great|brilliant|lovely|enjoyed|well|still|went|even|didn'?t|did not|doesn'?t|does not|don'?t|wasn'?t|wouldn'?t)\b|hardly|barely|n['’]t\b",
);
// Sleep is the reverse: "didn't sleep", "wasn't able to sleep" ARE the impact; "slept fine" is not.
final _sleepLost = RegExp(
  r"\b(didn'?t|did not|couldn'?t|can'?t|cannot|wasn'?t able to|unable to|barely|hardly|not much|no)\b.*\b(sleep|slept)\b(?! (?:problems?|issues?|trouble))|\b(woke|awake|up all night|kept me up)\b",
);
final _sleepOk = RegExp(
  r'\b(slept|sleeping|sleep)\b.*\b(fine|well|ok|okay|good|great|brilliant)\b|\bslept (?:like a (?:log|baby)|through|soundly)\b|\bno (?:sleep )?(?:problems?|issues?|trouble)\b',
);

final _leftEarly = RegExp(
  r'\b(left early|leave early|(?:went|go|gone|came|come|sent) home|had to leave|left (?:work|uni|school|college|the office|my shift|halfway))\b',
);
final _missed = RegExp(
  r"\b(off (?:work|school|uni|college)|(?:take|took|taking|had) (?:some |a bit of )?time off|stopped me (?:from )?\w+ing|(?:not able|unable|couldn'?t|could not|can'?t|cannot) (?:to )?do my (?:job|work|shift)|called in sick|rang in sick|phoned in sick|off sick|sick day|skipped|missed|bail(?:ed)?|(?:didn'?t|did not) (?:go|make it|get (?:in|to))|(?:couldn'?t|could not|can'?t|cannot|wasn'?t able to|unable to) (?:go|get (?:in|to|out)|make it|face|do)|stayed (?:home|off|in bed)|took (?:the day|a day|today) off|day off)\b",
);

final _remedyClause = RegExp(
  r"^(?:i(?:'ve| have)? )?(?:tried|took|used|been taking|been using|trying)\b",
);
final _workRe = RegExp(
  r'\b(work|study|studying|school(?! run)|uni|college|job|office|shift|lectures?|lessons?|seminars?|exam|at my desk|called in sick|rang in sick|off sick|sick day)\b',
);
final _sleepRe = RegExp(
  r'\b(sleep|slept|sleeping|woke|awake|kept me up|kip|up half the night)\b',
);
final _exerciseRe = RegExp(
  r'\b(exercise|exercising|gym|workout|swim|swimming|yoga|pilates|netball|football|hockey|rugby|jogging|spin class|spinning|zumba|dance class|(?:go|went|going) (?:for a )?run(?:ning)?)\b',
);
final _plansRe = RegExp(
  r"\b(plans|friends|cancel|cancelled|canceled|didn'?t see (?:anyone|anybody|my \w+)|saw (?:no one|nobody)|stayed in|(?:couldn'?t|could not|didn'?t) leave the house|missed (?:my |a )?(?:\w+['’]s )?(?:birthday|party|wedding|night out))\b",
);
final _didntSee = RegExp(r"didn'?t see|saw (?:no one|nobody)");

List<String> _impactsFrom(String lowerRaw) {
  final out = <String>{};
  // Speech recognisers often hear "six" as "sex": "it's a sex out of ten" is a score, not the Sex impact.
  final lower = lowerRaw
      .replaceAll(RegExp(r'\bsex\s*(?:out of|\/)\s*(?:10|ten)\b'), ' ')
      // "I think I overdid it at the gym" names a suspected cause, not something the pain stopped.
      .replaceAll(
        RegExp(r'\boverd(?:id|o|one|oing) it(?: (?:at|in|down) (?:the )?\w+)?'),
        ' ',
      );
  for (final c in _clausesOf(lower)) {
    if (_remedyClause.hasMatch(c) && !_lost.hasMatch(c)) {
      continue; // a remedy, not an impact ("tried yoga")
    }
    final cleared = _clear.hasMatch(c) && !_lost.hasMatch(c);
    // Work or study (18 Nov 2026): only a day she missed or left early is filled in. "Struggled at work" is
    // neither, so nothing is guessed and the follow-up question asks her.
    if (_workRe.hasMatch(c) && !cleared) {
      if (_leftEarly.hasMatch(c)) {
        out.add('Left work or study early');
      } else if (_missed.hasMatch(c)) {
        out.add('Missed work or study');
      }
    }
    if (_sleepRe.hasMatch(c) &&
        (_sleepLost.hasMatch(c) || (!cleared && !_sleepOk.hasMatch(c)))) {
      out.add('Broken sleep');
    }
    if (_exerciseRe.hasMatch(c) && !cleared) out.add('Exercise');
    if (_plansRe.hasMatch(c) && (!cleared || _didntSee.hasMatch(c))) {
      out.add('Cancelled plans');
    }
    if (RegExp(r'\bsex\b').hasMatch(c) && !cleared) out.add('Sex');
  }
  return out.toList();
}

const _numWords = {
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
};
const _num =
    '(?:10|ten|[0-9]|zero|one|two|three|four|five|six|seven|eight|nine)';
int _toNum(String t) => _numWords[t] ?? int.parse(t);

const _notUnit =
    r"(?!\s*(?:days?|weeks?|hours?|mins?|minutes?|times|months?|years?|am|pm|o['’]clock|%))";
final _s1 = RegExp('\\b($_num)\\s*(?:/|out of)\\s*(?:10|ten)\\b');
final _s2 = RegExp(
  '\\b(?:rated(?: it)?|scor(?:ed|ing)(?: it)?|give it|gave it|pain (?:scale|level) (?:says|is|was|of)|was|is|then)\\s+(?:an?\\s+)?($_num)(?:ish)?\\b(?!\\s+(?:of|sided|thing|more|time|other|off|day|way|side|that|who|which|to|too|for)\\b)$_notUnit',
);
final _s3 = RegExp(
  '\\b(?:(?:spikes?|goes up|goes|rises?|peaks?|climbs?|gets?|up)\\s+to|(?:peaked|topped out)\\s+(?:at|to))\\s+(?:an?\\s+)?($_num)(?:ish)?\\b$_notUnit',
);
final _s4 = RegExp(
  '\\b(?:hit|hits|reached|reaches|touched)\\s+(?:an?\\s+)?($_num)(?:ish)?\\b$_notUnit',
);
final _s5 = RegExp(
  '(?:^|[,;]\\s*|\\band\\s+)($_num)\\s+on\\s+(?:mon|tues|wednes|thurs|fri|satur|sun)day\\b',
);
final _s6 = RegExp(
  '(?:^|[,;:]\\s*|\\b(?:was|is|about|around|prob(?:ably)?|like)\\s+)($_num)\\s*(?:or|maybe|to|-|–)\\s*($_num)(?=\\s*(?:\$|[.,;!?]|it was|out of|\\/))',
);
final _approx = RegExp(r'\b(?:about|around|maybe|like)\s+(?:a\s+)?\d');
final _s7 = RegExp(
  "\\b(?:it['’]?s|its|about|around|maybe|like)\\s+(?:a\\s+)?($_num)(?:ish)?\\b$_notUnit",
);
final _clockBefore = RegExp(
  r'\b(?:up|woke|wake|waking|awake|bed|asleep|till|until|since)(?:\s+at)?\s+$',
);
final _clockAfter = RegExp(
  r"^\s*(?:in the (?:morning|evening|afternoon)|at night|o['’]?clock)\b",
);

/// "7 out of 10", "seven out of ten", "7/10", "it's a seven", "7ish". Several scores -> the highest (worst).
int? _scoreFrom(String lower) {
  final found = <int>[];
  for (final m in _s1.allMatches(lower)) {
    found.add(_toNum(m[1]!));
  }
  for (final m in _s2.allMatches(lower)) {
    found.add(_toNum(m[1]!));
  }
  // "it's a four but it spikes to an eight": a peak is the worst, whatever else was said.
  for (final m in _s3.allMatches(lower)) {
    found.add(_toNum(m[1]!));
  }
  // "it hit a nine for twenty minutes": reaching a score is a peak too.
  for (final m in _s4.allMatches(lower)) {
    found.add(_toNum(m[1]!));
  }
  // "about a 4 most days, 7 on Tuesday": a score tied to a day is a score too (the highest wins below).
  for (final m in _s5.allMatches(lower)) {
    found.add(_toNum(m[1]!));
  }
  // "5 or 6", "9 maybe 10" standing alone as the score (end of clause): the higher one is the worst. Not "2 or 3 days".
  for (final m in _s6.allMatches(lower)) {
    found.add(math.max(_toNum(m[1]!), _toNum(m[2]!)));
  }
  if (found.isEmpty || _approx.hasMatch(lower)) {
    for (final m in _s7.allMatches(lower)) {
      // "keep waking me up around 4": a clock time after waking/bed, not a score.
      if (_clockBefore.hasMatch(lower.substring(0, m.start))) continue;
      if (_clockAfter.hasMatch(lower.substring(m.end))) continue;
      found.add(_toNum(m[1]!));
    }
  }
  return found.isEmpty ? null : found.reduce(math.max);
}

final _triedRe = RegExp(
  r"(?:^|[.!?;]\s*|\b(?:I|I've|I’ve|I have|I had)\s+)((?:tried|took|used|been taking|been using)\b\s+[^.!?;\n]+)",
  caseSensitive: false,
);
final _triedComma = RegExp(r',\s*(tried\s+[^.!?;\n]+)', caseSensitive: false);
final _thenSplit = RegExp(r',?\s+then\b', caseSensitive: false);
final _trailing = RegExp(r'[,\s]+$');
final _triedNothing = RegExp(
  r'^(?:tried|took|used|been taking|been using)\s+(?:nothing|nowt|none|no\b|not)',
  caseSensitive: false,
);
final _notRemedy = RegExp(
  r'^(?:took|used|been taking|been using)\s+(?:the |a )?(?:bus|train|tube|tram|taxi|cab|car|ages|hours|forever|a while|time|before|to\b|up\b|it\b|that\b|this\b|already|again|today)',
  caseSensitive: false,
);
final _ws = RegExp(r'\s+');

/// "…Tried a hot water bottle" → "Tried a hot water bottle". Only when she is the subject (sentence
/// start or "I / I've / I have …"), so "it took ages" never counts. Her own words up to the end
/// of that clause; first letter capitalised for display.
String? _triedFrom(String words) {
  final m = _triedRe.firstMatch(words);
  // ", tried paracetamol" — after a comma only "tried" counts ("it hurt, took ages" doesn't).
  final hit = m?[1] ?? _triedComma.firstMatch(words)?[1];
  if (hit == null) return null;
  // Cut at "then" ("tried a hot bath, then slept") and drop "tried nothing yet" (not having tried is not a try).
  final clause = hit.trim().split(_thenSplit)[0].replaceFirst(_trailing, '');
  if (_triedNothing.hasMatch(clause)) return null;
  // "took the bus home", "took ages", "used before": not a remedy.
  if (_notRemedy.hasMatch(clause)) return null;
  return clause.split(_ws).length >= 2 ? capFirst(clause) : null;
}

const _otherNoun =
    '(?:sister|mum|mom|mother|dad|father|brother|friend|cousin|partner|boyfriend|girlfriend|husband|wife|colleague|daughter|son|aunt|auntie|nan|nana|gran|granny|grandma|neighbour|neighbor|boss|teacher)';
// "My mum's pain", "Mum's had it worse": a possessive or bare relative at the start is someone else too.
final _otherSubject = RegExp(
  "^(?:(?:my )?$_otherNoun(?:['’]s)?\\b|she\\b|he\\b|her\\b|his\\b|they\\b|their\\b)",
  caseSensitive: false,
);
final _otherMention = RegExp('\\bmy $_otherNoun\\b', caseSensitive: false);
final _thirdPerson = RegExp(
  r'\b(?:she|he|her|his|hers|they|their)\b',
  caseSensitive: false,
);
final _firstPerson = RegExp(
  r"\b(?:i|i['’]m|i['’]ve|i['’]d|me|mine|myself)\b",
  caseSensitive: false,
);
final _sentenceRe = RegExp(r'[^.!?;]+[.!?;]*\s*');

/// Sentences about someone else ("My mum had to leave work", "She says her legs ache") say nothing about her.
String ownWords(String words) {
  // (No lookbehind, so it runs on any JS engine: sentences are the runs up to and including . ! ? ;)
  final ms = _sentenceRe.allMatches(words).map((m) => m[0]!).toList();
  final sentences = ms.isEmpty ? [words] : ms;
  return sentences
      .where((s) {
        final t = s.trim();
        if (_otherSubject.hasMatch(t)) return false;
        return !(_otherMention.hasMatch(t) &&
            _thirdPerson.hasMatch(t) &&
            !_firstPerson.hasMatch(t));
      })
      .join(' ');
}

Prefill prefillFrom(String allWords) {
  final words = ownWords(allWords);
  // Another scale ("3 on a scale of 5", "4 out of 5", "3/5", "50%") is not a 0-10 score; drop it before reading numbers.
  // iPhone keyboards type curly apostrophes (can’t); the patterns below use the straight one.
  final lower = words
      .toLowerCase()
      .replaceAll(RegExp('[\u2018\u2019\u02bc]'), "'")
      .replaceAll(RegExp(r'\b\d+\s+on a scale of \d+\b'), ' ')
      .replaceAll(RegExp(r'\bscale of (?:1 ?(?:to|-) ?)?\d+\b'), ' ')
      .replaceAll(
        RegExp(r'\b\d+\s*(?:out of|\/)\s*(?:5|five|3|three|7|seven|20|100)\b'),
        ' ',
      )
      .replaceAll(RegExp(r'\b\d+\s?%'), ' ');
  // Negated phrases are dropped first, so "No back pain today, only my tummy" doesn't fill Lower back.
  final zones = _zonesFrom(lower);
  final impacts = _impactsFrom(lower);
  return Prefill(
    zones: zones.isNotEmpty ? zones : null,
    when: _whenFrom(lower),
    duration: _durationFrom(lower),
    impacts: impacts.isNotEmpty ? impacts : null,
    worst: _scoreFrom(lower),
    tried: _triedFrom(words),
  );
}

class Answered {
  final bool strength;
  final bool where;
  final bool when;
  final bool impact;
  const Answered({
    required this.strength,
    required this.where,
    required this.when,
    required this.impact,
  });

  bool of(Question q) => switch (q) {
    Question.strength => strength,
    Question.where => where,
    Question.when => when,
    Question.impact => impact,
  };
}

/// Topic tags (Today's "Note something else" chips) whose notes are not about a pain to place and rate.
const topicsWithoutPainQuestions = {'Tired', 'Mood', 'Skin or hair'};

const maxFollowUps =
    3; // owner decision 2026-10-26: capture first, at most 3 guided questions

/// The follow-ups still worth asking, in order (impact last, so it is the one dropped when all four
/// are open: site, timing and severity are the core of a standard pain history, SOCRATES). The starter tag decides the first one:
/// "Pain today" → strength, "Something new" → when. "Just a quick note" asks nothing. A topic tag asks only
/// what fits that topic.
List<Question> questionsFor(Answered answered, [String? tag]) {
  if (tag == 'Just a quick note') return [];
  var order = [...allQuestions];
  if (tag == 'Something new') {
    order = [Question.when, Question.where, Question.strength, Question.impact];
  } else if (topicsWithoutPainQuestions.contains(tag)) {
    // Tired, mood, skin or hair (9 Dec 2026): "how strong is the pain" and "where do you feel it" do not fit,
    // and a pain number given here would land in her pain charts. When it happens and what it stopped still do.
    order = [Question.when, Question.impact];
  } else if (tag == 'Tummy, bowel or bladder') {
    order = [Question.when, Question.where, Question.strength, Question.impact];
  }
  return order.where((q) => !answered.of(q)).take(maxFollowUps).toList();
}
