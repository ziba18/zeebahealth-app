// Port of rn_legacy/lib/urgentWording.ts. SAFETY-CRITICAL (hazard H4): keep it identical to the RN guard.
//
// Fixed signpost when a note contains urgent wording (hazard H4). Runs on the phone, sends nothing anywhere.
// It never labels, scores, stores or explains the note: it only shows the same fixed lines the chat guard uses.
// The lists and rules are generated from backend/app/services/output_guard.py (urgent_patterns.g.dart, converted
// from lib/urgentPatterns.generated.ts); scripts/urgent-wording.test.mjs ran the RN file against the shared phrase
// list, and test/domain/urgent_wording_test.dart checks this port gives the RN answer on the same phrases (plus
// the backend emergency sets and a unicode/obfuscation set), using outputs recorded from the RN code under Node.
//
// JS → Dart regex notes (checked 30 Nov 2026):
//   - JS flags 'i' → caseSensitive: false; 's' → dotAll: true; 'u' → unicode: true. 'g' has no Dart flag:
//     allMatches / replaceAll / split always work over the whole string, like the RN loops.
//   - Lookbehind `(?<=…)` / `(?<!…)`, `\b` (ASCII word characters when not unicode), `\s` (Unicode spaces) and
//     identity escapes such as `\'` behave the same: the Dart VM uses V8's irregexp, and on web Dart's RegExp IS
//     the browser's RegExp.
//   - Indices are UTF-16 code units in both languages, so `slice(-40)` / `m.index` carry over unchanged.
//   - `String.prototype.normalize('NFKC'/'NFD')` has no Dart equivalent: urgent_fold.g.dart holds the result of
//     those steps for every code point where it can change what a pattern sees (generated with Node's ICU).
import 'urgent_fold.g.dart';
import 'urgent_patterns.g.dart' as p;

const urgentSignpostText =
    'If you have severe sudden pain, very heavy bleeding or feel faint, call 999 or go to A&E, or call NHS 111.';
const selfHarmSignpostText =
    'If you might act on these thoughts, call 999 now. You can also call Samaritans free, any time, on 116 123, or call NHS 111.';

const _quotes = <String, String>{'‘': "'", '’': "'", 'ʼ': "'", '′': "'"};

const _homoglyphs = <String, String>{
  'а': 'a',
  'е': 'e',
  'о': 'o',
  'р': 'p',
  'с': 'c',
  'х': 'x',
  'у': 'y',
  'і': 'i',
  'ѕ': 's',
  'ԁ': 'd',
  'ο': 'o',
  'ρ': 'p',
  'α': 'a',
  'ε': 'e',
  'ι': 'i',
  'κ': 'k',
  'ν': 'v',
  'τ': 't',
  'υ': 'u',
};
const _leet = <String, String>{
  '0': 'o',
  '1': 'i',
  '3': 'e',
  '4': 'a',
  '5': 's',
  '@': 'a',
  r'$': 's',
};

final _cfMn = RegExp(r'[\p{Cf}\p{Mn}]', unicode: true);
final _quoteRe = RegExp('[‘’ʼ′]');
final _dquoteRe = RegExp('[“”]');
final _nonAscii = RegExp(r'[^\x00-\x7f]');
final _leetRe = RegExp(r'(?<=[A-Za-z])[0134@$](?=[A-Za-z])');
final _spacedRe = RegExp(r'\b(?:[A-Za-z][ .\-]){2,}[A-Za-z]\b');
final _spacedSep = RegExp(r'[ .\-]');
final _stretchRe = RegExp(r'([A-Za-z])\1{2,}');
final _fillerRe = RegExp(
  r'\b(?:um+|uh+|erm|er|hmm+)\b[ ,]*',
  caseSensitive: false,
);
final _likeRe = RegExp(
  r"\b(i|it|they|cant|can't|wont|won't|dont|don't|is|am|are|was)\s+like\s+",
  caseSensitive: false,
);
final _wannaRe = RegExp(r'\bwanna\b', caseSensitive: false);
final _spacesRe = RegExp(r'[ \t]{2,}');

/// `text.normalize('NFKC').normalize('NFD').replace(/[\p{Cf}\p{Mn}]/gu, '')`, see urgent_fold.g.dart.
String _nfkcStrip(String text) {
  final sb = StringBuffer();
  for (final r in text.runes) {
    final m = urgentFold[r];
    if (m != null) {
      sb.write(m);
    } else {
      sb.writeCharCode(r);
    }
  }
  return sb.toString().replaceAll(_cfMn, '');
}

// Mirrors backend `_norm`: invisible characters, accents, look-alike letters, "fa1nted", "f a i n t e d".
String _normalise(String text) {
  var t = _nfkcStrip(text);
  t = t
      .replaceAllMapped(_quoteRe, (m) => _quotes[m[0]] ?? m[0]!)
      .replaceAll(_dquoteRe, '"');
  t = t.replaceAllMapped(_nonAscii, (m) => _homoglyphs[m[0]] ?? m[0]!);
  t = t.replaceAllMapped(_leetRe, (m) => _leet[m[0]]!);
  t = t.replaceAllMapped(_spacedRe, (m) => m[0]!.replaceAll(_spacedSep, ''));
  // stretched letters ("sooo heavily") and doubled spaces ("chest  pain"); mirrors backend `_norm`
  t = t.replaceAllMapped(_stretchRe, (m) => m[1]!);
  // dictation fillers ("um i cant like breathe") and "wanna"; mirrors backend `_norm`
  t = t.replaceAll(_fillerRe, '');
  t = t.replaceAllMapped(_likeRe, (m) => '${m[1]} ');
  t = t.replaceAll(_wannaRe, 'want to');
  return t.replaceAll(_spacesRe, ' ');
}

// Same decision as the backend `_hits`: a match counts unless its clause is negated, in the past, about someone else or resolved.
RegExp _mk(String src) => RegExp(src, caseSensitive: false);
final _body = _mk(p.bodySrc),
    _emerg = _mk(p.emergSrc),
    _self = _mk(p.selfSrc),
    _self2 = _mk(p.self2Src);
final _neg = _mk(p.negSrc),
    _past = _mk(p.pastSrc),
    _other = _mk(p.otherSrc),
    _res = _mk(p.resSrc);
final _clause = _mk(p.clauseSrc), _idiom = _mk(p.idiomSrc);

final _whole = RegExp(p.wholeSrc, caseSensitive: false, dotAll: true);

String _last(String s, int n) => s.length <= n ? s : s.substring(s.length - n);

bool _hitWhole(String text) {
  final m = _whole.firstMatch(text);
  if (m == null) return false;
  final start = m.start - 40 < 0 ? 0 : m.start - 40;
  return !(_neg.hasMatch(text.substring(start, m.start)) ||
      _past.hasMatch(text) ||
      _other.hasMatch(text.substring(0, m.start)));
}

final _preg = RegExp(r'\bpregnan\w+\b', caseSensitive: false);
final _pregSymptom = RegExp(
  r'\b(?:bleeding|spotting|cramps? (?:are |is )?(?:getting )?worse|severe|sharp pain|one-sided)\b',
  caseSensitive: false,
);
final _notPregnant = RegExp(
  r'\bnot pregnant\b|\bpregnancy test\b',
  caseSensitive: false,
);

bool _hit(RegExp pattern, String text) {
  for (final clause in text.split(_clause)) {
    if (clause.isEmpty) continue;
    for (final m in pattern.allMatches(clause)) {
      final before = clause.substring(0, m.start);
      final after = clause.substring(m.end);
      if (!(_neg.hasMatch(_last(before, 40)) ||
          _past.hasMatch(clause) ||
          _other.hasMatch(before) ||
          _res.hasMatch(after))) {
        return true;
      }
    }
  }
  return false;
}

/// The fixed line to show for this text, or null. Self-harm wording gets the support lines.
String? urgentSignpost(String text) {
  final t = _normalise(text).replaceAll(_idiom, ' ');
  if (_hit(_self, t) || _hit(_self2, t)) return selfHarmSignpostText;
  if (_hit(_body, t) || _hit(_emerg, t) || _hitWhole(t)) {
    return urgentSignpostText;
  }
  if (_preg.hasMatch(t) && _hit(_pregSymptom, t) && !_notPregnant.hasMatch(t)) {
    return urgentSignpostText;
  }
  return null;
}
