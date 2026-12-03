// Port of rn_legacy/components/zeeba/capture/holistic.ts.
// Holistic record fields (PRD pm/prd/holistic-fields.md): bleeding amount as reported, and pain opening
// bowels / passing urine. Pre-fills only from words Sam actually used; triggers are topic-based (what was
// said), never condition-based. No labels: field values are counts and yes/no, never "heavy".
// Pure functions — no widgets.
import 'dart:math' as math;

import 'infer.dart' show ownWords;

/// '1-2' | '3-5' | '6+'
typedef ProductBand = String;

/// 'acne' | 'extraHair' | 'hairLoss' | 'darkPatches'
enum SkinKind { acne, extraHair, hairLoss, darkPatches }

/// 'yes' | 'a bit' | 'no'
typedef HelpVerdict = String;

class Holistic {
  /// She mentioned bleeding / her period flow at all (asks the amount chips if nothing else was said).
  final bool mentionsBleeding;

  /// Pads / tampons / cups / period pants changed today, banded as the chips are.
  final ProductBand? products;

  /// Soaked or leaked through clothes or bedding.
  final bool? flooding;
  final bool? clots;

  /// Bleeding or spotting between periods.
  final bool? between;
  final bool? afterSex;
  final bool? bowelPain;
  final bool? urinePain;

  /// Tummy / bottom mentioned with no bowel or bladder answer: show the combined "Also:" chip row.
  final bool askBowelBladder;

  /// Tiredness named (true) or denied (false); `tiredWords` keeps her clause. Never a score she did not give.
  final bool? tired;
  final String? tiredWords;

  /// Skin and hair changes she says she noticed (PRD: each "noticed" only), with her own words.
  final List<({SkinKind kind, String words})>? skin;

  /// "Did it help?" as she put it, one entry per clause that says so, with her own words.
  final List<({HelpVerdict verdict, String words})>? helped;

  const Holistic({
    required this.mentionsBleeding,
    this.products,
    this.flooding,
    this.clots,
    this.between,
    this.afterSex,
    this.bowelPain,
    this.urinePain,
    required this.askBowelBladder,
    this.tired,
    this.tiredWords,
    this.skin,
    this.helped,
  });

  /// Same keys as the RN object (absent = undefined), for parity tests.
  Map<String, Object?> toJson() => {
    'mentionsBleeding': mentionsBleeding,
    'products': products,
    'flooding': flooding,
    'clots': clots,
    'between': between,
    'afterSex': afterSex,
    'bowelPain': bowelPain,
    'urinePain': urinePain,
    'askBowelBladder': askBowelBladder,
    'tired': tired,
    'tiredWords': tiredWords,
    'skin': skin?.map((s) => {'kind': s.kind.name, 'words': s.words}).toList(),
    'helped': helped
        ?.map((h) => {'verdict': h.verdict, 'words': h.words})
        .toList(),
  }..removeWhere((_, v) => v == null);
}

const _count = <String, int>{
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
  'eleven': 11,
  'twelve': 12,
  'a': 1,
  'an': 1,
  'once': 1,
  'twice': 2,
};
const _n =
    r'(\d{1,2}|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve)';
const _product = r'(?:pads?|tampons?|cups?|liners?|period pants|towels?)';
final _neg = RegExp(
  r"\b(no|not|without|never|didn'?t|don'?t|isn'?t|wasn'?t|haven'?t|hasn'?t)\b[^,.;]*$",
);

final _bleedWords = RegExp(
  r'\b(bleed(?:ing|s)?|bled|blood|period|flow|spotting|spotted|clots?|flood(?:ed|ing)?|pads?|tampons?|soaked|leak(?:ed|ing)?)\b',
);
final _flood = RegExp(
  r'\b(flood(?:ed|ing)?|soak(?:ed|ing)? (?:through|right through)|soaked through|leak(?:ed|ing)? (?:onto|through|on)|bled through|through my (?:jeans|clothes|trousers|leggings|uniform)|onto the (?:sheets|bed)|ruined (?:the )?(?:sheets|bedding))\b',
);
final _clots = RegExp(r'\bclots?\b|\bclotting\b');
final _between = RegExp(
  r'\b(between (?:my )?periods|mid[- ]cycle bleed|spotting (?:again|before my period))\b|\bspotting between\b',
);
final _afterSex = RegExp(
  r'\b(?:bled|bleeding|bleed|spotting|blood)\b[^.;]*\bafter (?:sex|intercourse)\b',
);

final _bowel = RegExp(
  r'\b(poo(?:ing|ed)?|pooping|bowels?|bowel movements?|number two|opening my bowels|on the loo|passing (?:a )?stools?|constipat\w*|passing glass)\b|\b(?:bum|bottom)\b[^.;]*\bwhen i go\b',
);
final _urine = RegExp(
  r'\b(wee(?:ing)?|pee(?:ing)?|urine|urinat\w*|number one|pass(?:ing)? water|bladder)\b',
);
final _painDenied = RegExp(
  r"\b(?:(?:doesn'?t|does not|didn'?t|did not|don'?t|isn'?t|wasn'?t) (?:hurt|sting|burn|ache)|no pain|not painful|painless)\b",
);
final _pain = RegExp(
  r'\b(hurts?|hurting|pain(?:ful)?|cramps?|cramping|sore|sharp|sting(?:s|ing)?|burn(?:s|ing)?|agony|ache|aching|stabbing|like passing glass)\b',
);
final _fine = RegExp(
  r'\b(fine|normal|ok|okay|no pain|without pain|painless)\b',
);
final _tummy = RegExp(
  r'\b(tummy|stomach|belly|abdomen|bloat\w*|bottom|pelvi\w+)\b',
);

// "Tired of this pain" is weariness with the pain, not tiredness.
final _tired = RegExp(
  r'\b(tired(?! of\b)|exhausted|exhaustion|knackered|shattered|fatigued?|drained|worn out|wiped out|no energy|zero energy)\b',
);
final _skin = <(SkinKind, RegExp)>[
  (
    SkinKind.acne,
    RegExp(
      r'\b(acne|spots|spotty|breakouts?|broke out|pimples?|zits?|oily skin)\b',
    ),
  ),
  (
    SkinKind.extraHair,
    RegExp(
      r'\b(?:hair (?:on|growing on|on my) (?:my )?(?:chin|face|lip|upper lip|tummy|belly|chest|nipples?|back|neck|jaw)|hair growing|facial hair|(?:chin|lip|face) hairs?|more hair)\b',
    ),
  ),
  (
    SkinKind.hairLoss,
    RegExp(
      r'\b(?:hair (?:is )?(?:falling out|coming out|thinning)|hair loss|thinning hair|losing (?:my )?hair|bald (?:patch|spot)|parting (?:looks )?wider)\b',
    ),
  ),
  (
    SkinKind.darkPatches,
    RegExp(r'\bdark (?:patch(?:es)?|skin|marks?|velvety)\b'),
  ),
];
final _helpVerb = RegExp(
  r'\b(help(?:ed|s)?|eased?|worked|relieved|took the edge off|made (?:a|no|any) difference|did (?:nothing|sod all|zilch|f all)|better after|useless)\b',
);
final _helpOther = RegExp(
  r"\b(?:need|needs|needed|get|getting|ask(?:ed|ing)? for|can'?t|couldn'?t) (?:\w+ )?help\b",
);
final _helpNo = RegExp(
  r"\b(?:(?:didn'?t|did not|doesn'?t|does not|hasn'?t|won'?t|never|nothing) (?:\w+ )?(?:help(?:ed|s)?|work(?:ed|s)?|ease[ds]?)|made no difference|didn'?t make (?:a|any) difference|did (?:nothing|sod all|zilch|f all)|useless)\b",
);
final _helpBit = RegExp(
  r'\b(?:a (?:little|bit|tiny bit)|slightly|somewhat|took the edge off)\b',
);

final _clauseSplit = RegExp(r'[.!?;,]|\bbut\b|\band then\b');

List<String> _clauses(String lower) => lower
    .split(_clauseSplit)
    .map((c) => c.trim())
    .where((c) => c.isNotEmpty)
    .toList();

bool _negated(String clause, RegExpMatch m) =>
    _neg.hasMatch(clause.substring(0, m.start));

final _perHourA = RegExp(
  '\\b(?:a|one) $_product (?:an|every|per|each) hour\\b',
);
final _everyHour = RegExp(r'\bevery (?:half an |half-)?hour\b');
final _everyCtx = RegExp(
  '\\b(?:chang\\w*|soak\\w*|through)\\b[^.;]*\\b$_product|$_product[^.;]*\\bevery\\b',
);
final _countRe = RegExp(
  '\\b$_n(?:\\s*(?:or|-|to)\\s*$_n)?\\s+(?:(?:night|super|big|regular|maxi)\\s+)?$_product',
);
final _timesRe = RegExp(
  '\\b$_product\\b[^.;]*?\\b$_n\\s+times\\b|\\b$_product\\b[^.;]*?\\b(once|twice)\\b',
);

int? _jsNumber(String s) => int.tryParse(s);

int? _countFrom(String lower) {
  if (_perHourA.hasMatch(lower)) return 8;
  final per = _everyHour.firstMatch(lower);
  if (per != null && _everyCtx.hasMatch(lower)) return 8;
  int? best;
  for (final m in _countRe.allMatches(lower)) {
    final t = m[2] ?? m[1]!;
    final v = _jsNumber(t) ?? _count[t];
    if (v != null) best = math.max(best ?? 0, v);
  }
  if (best == null) {
    final t = _timesRe.firstMatch(lower);
    if (t != null) best = _count[t[1] ?? t[2]] ?? _jsNumber(t[1] ?? '');
  }
  return best;
}

ProductBand? _band(int? n) {
  if (n == null || n <= 0) return null;
  return n <= 2 ? '1-2' : (n <= 5 ? '3-5' : '6+');
}

/// Yes / no / not said for one topic: true if a clause names it with pain, false if named as fine or negated.
bool? _painTopic(String lower, RegExp topic) {
  bool? out;
  for (final sentence in lower.split(RegExp('[.!?;]'))) {
    final cs = _clauses(sentence);
    final hit = cs.indexWhere(topic.hasMatch);
    if (hit < 0) continue;
    final c = cs[hit];
    final m = topic.firstMatch(c)!;
    final p = _pain.firstMatch(c);
    if (p != null && !_negated(c, p) && !_painDenied.hasMatch(c)) return true;
    // "Need to wee all the time but it doesn't hurt": the denial sits in the next clause of the same sentence
    final next = hit + 1 < cs.length ? cs[hit + 1] : '';
    if (_fine.hasMatch(c) ||
        _negated(c, m) ||
        _painDenied.hasMatch(c) ||
        (_painDenied.hasMatch(next) && !topic.hasMatch(next))) {
      out = false;
    }
  }
  return out;
}

bool? _flag(String lower, RegExp re) {
  for (final c in _clauses(lower)) {
    final m = re.firstMatch(c);
    if (m != null) return !_negated(c, m);
  }
  return null;
}

final _both = RegExp(
  r'\bnumber one and (?:number )?two\b|\bboth (?:number )?one and two\b|\bboth number one and two\b',
);
final _afterSexNo = RegExp(
  r'\bafter (?:sex|intercourse)\s*\?\s*(?:no|not|nope)\b',
);

Holistic holisticFrom(String allWords) {
  final lower = ownWords(allWords).toLowerCase().replaceAll('’', "'");
  // "number one and two" names both topics in one phrase
  final both = _both.hasMatch(lower);
  var bowelPain = _painTopic(lower, _bowel);
  var urinePain = _painTopic(lower, _urine);
  if (both && _pain.hasMatch(lower)) {
    bowelPain = true;
    urinePain = true;
  }
  final bleedClauses = _clauses(lower).where((c) {
    final m = _bleedWords.firstMatch(c);
    return m != null && !_negated(c, m);
  });
  // "Bleeding after sex? No, not this time" answers its own question
  final afterSex = _afterSex.hasMatch(lower)
      ? !_afterSexNo.hasMatch(lower)
      : null;
  final tired = _tiredFrom(lower);
  final skin = _skinFrom(lower);
  final helped = _helpedFrom(lower);
  return Holistic(
    mentionsBleeding: bleedClauses.isNotEmpty,
    products: _band(_countFrom(lower)),
    flooding: _flag(lower, _flood),
    clots: _flag(lower, _clots),
    between: _between.hasMatch(lower) ? true : null,
    afterSex: afterSex,
    bowelPain: bowelPain,
    urinePain: urinePain,
    askBowelBladder:
        _tummy.hasMatch(lower) && bowelPain == null && urinePain == null,
    tired: tired?.$1,
    tiredWords: tired?.$2,
    skin: skin.isEmpty ? null : skin,
    helped: helped.isEmpty ? null : helped,
  );
}

final _andSplit = RegExp(r'\band\b');

// "My jeans don't fit and I'm tired": a negation does not reach past "and" (holistic v2, Marketing note).
List<String> _parts(String lower) => _clauses(lower)
    .expand((c) => c.split(_andSplit))
    .map((c) => c.trim())
    .where((c) => c.isNotEmpty)
    .toList();

(bool, String)? _tiredFrom(String lower) {
  for (final c in _parts(lower)) {
    final m = _tired.firstMatch(c);
    if (m != null) return (!_negated(c, m), c);
  }
  return null;
}

List<({SkinKind kind, String words})> _skinFrom(String lower) {
  final out = <({SkinKind kind, String words})>[];
  for (final c in _parts(lower)) {
    for (final (kind, re) in _skin) {
      final m = re.firstMatch(c);
      if (m != null && !_negated(c, m) && !out.any((o) => o.kind == kind)) {
        out.add((kind: kind, words: c));
      }
    }
  }
  return out;
}

List<({HelpVerdict verdict, String words})> _helpedFrom(String lower) {
  final out = <({HelpVerdict verdict, String words})>[];
  for (final c in _clauses(lower)) {
    if (!_helpVerb.hasMatch(c) || _helpOther.hasMatch(c)) continue;
    out.add((
      verdict: _helpNo.hasMatch(c)
          ? 'no'
          : (_helpBit.hasMatch(c) ? 'a bit' : 'yes'),
      words: c,
    ));
  }
  return out;
}
