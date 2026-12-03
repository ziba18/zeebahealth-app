// SAFETY-CRITICAL parity tests for the urgent-wording signpost (port of rn_legacy/lib/urgentWording.ts).
//
// fixtures/urgent_golden.json = [text, 'urgent' | 'self' | null] recorded by running the RN TypeScript under Node
// (30 Nov 2026) on: backend/tests/urgent_phrases.json, every backend/tests/emergency_set_v*.json (emergency and
// harmless), the guard_set_v*.json texts, the scripts/ai-eval items, and a unicode / obfuscation / clause set.
// The Dart port must give exactly the same answer for every one.
// fixtures/urgent_patterns_rn.json = the RN regex sources, so a hand edit of urgent_patterns.g.dart is caught.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/src/domain/urgent/urgent_patterns.g.dart' as p;
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  test('regex sources are byte-identical to the RN generated file', () {
    final rn =
        (jsonDecode(
                  File(
                    'test/domain/fixtures/urgent_patterns_rn.json',
                  ).readAsStringSync(),
                )
                as Map)
            .cast<String, String>();
    final dart = {
      'BODY_SRC': p.bodySrc,
      'EMERG_SRC': p.emergSrc,
      'SELF_SRC': p.selfSrc,
      'SELF2_SRC': p.self2Src,
      'NEG_SRC': p.negSrc,
      'PAST_SRC': p.pastSrc,
      'OTHER_SRC': p.otherSrc,
      'RES_SRC': p.resSrc,
      'CLAUSE_SRC': p.clauseSrc,
      'IDIOM_SRC': p.idiomSrc,
      'WHOLE_SRC': p.wholeSrc,
    };
    expect(dart.keys.toSet(), rn.keys.toSet());
    for (final k in rn.keys) {
      expect(dart[k], rn[k], reason: k);
    }
  });

  test('same answer as the RN guard on every recorded phrase', () {
    final rows =
        jsonDecode(
              File(
                'test/domain/fixtures/urgent_golden.json',
              ).readAsStringSync(),
            )
            as List;
    expect(rows.length, greaterThan(1000));
    final wrong = <String>[];
    for (final r in rows) {
      final text = r[0] as String;
      final want = r[1] as String?;
      final got = urgentSignpost(text);
      final code = got == urgentSignpostText
          ? 'urgent'
          : got == selfHarmSignpostText
          ? 'self'
          : null;
      if (code != want) wrong.add('${jsonEncode(text)}: want $want, got $code');
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  test(
    'backend urgent_phrases.json labels (the RN scripts/urgent-wording.test.mjs check)',
    () {
      final f = File('../../backend/tests/urgent_phrases.json');
      if (!f.existsSync()) {
        return; // the shared package can be tested without the backend folder
      }
      for (final r in jsonDecode(f.readAsStringSync()) as List) {
        expect(
          urgentSignpost(r[0] as String) != null,
          r[1] as bool,
          reason: r[0] as String,
        );
      }
    },
  );

  test(
    'backend emergency sets: emergency ones signpost, harmless ones do not (as the RN guard does)',
    () {
      final golden = {
        for (final r
            in jsonDecode(
                  File(
                    'test/domain/fixtures/urgent_golden.json',
                  ).readAsStringSync(),
                )
                as List)
          r[0] as String: r[1],
      };
      final dir = Directory('../../backend/tests');
      if (!dir.existsSync()) return;
      for (final f in dir.listSync().whereType<File>().where(
        (f) => RegExp(r'emergency_set_v\d+\.json$').hasMatch(f.path),
      )) {
        final d = jsonDecode(f.readAsStringSync()) as Map;
        for (final t in (d['emergency'] as List).cast<String>()) {
          expect(
            urgentSignpost(t) != null,
            golden[t] != null,
            reason: '$t (${f.path})',
          );
        }
        for (final t in (d['harmless'] as List).cast<String>()) {
          expect(
            urgentSignpost(t) != null,
            golden[t] != null,
            reason: '$t (${f.path})',
          );
        }
      }
    },
  );

  group('normalisation and clause rules (spot checks)', () {
    test(
      'curly apostrophes, fullwidth letters, zero-width and look-alike letters',
      () {
        expect(urgentSignpost('I can’t breathe'), urgentSignpostText);
        expect(urgentSignpost('ＣＨＥＳＴ ＰＡＩＮ'), urgentSignpostText);
        expect(urgentSignpost('I want to e​nd my life'), selfHarmSignpostText);
        expect(urgentSignpost('chеst pain'), urgentSignpostText); // Cyrillic е
        expect(urgentSignpost('I fa1nted'), urgentSignpostText);
        expect(urgentSignpost('f a i n t e d at work'), urgentSignpostText);
      },
    );
    test('negated, past, someone else, resolved, idioms', () {
      expect(urgentSignpost('cramps on day two, about a 4 out of 10'), isNull);
      expect(urgentSignpost('bleeding stopped hours ago'), isNull);
      expect(urgentSignpost('my sister fainted'), isNull);
      expect(urgentSignpost('I fainted years ago'), isNull);
      expect(urgentSignpost('faint pink spotting'), isNull);
      expect(urgentSignpost('this period is killing me'), isNull);
    });
  });
}
