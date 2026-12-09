// Capture pre-fill parity: prefillFrom / holisticFrom / ownWords / questionsFor give the RN answers on every
// scripts/ai-eval item, the seed notes and edge phrases (fixtures/capture_golden.json, recorded under Node).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  setUp(pinPreviewToday);
  final g = fixture('capture_golden.json') as Map;

  test('prefillFrom, holisticFrom and ownWords match the RN code', () {
    final wrong = <String>[];
    for (final c in (g['capture'] as List).cast<Map>()) {
      final t = c['t'] as String;
      final p = jsonDecode(jsonEncode(prefillFrom(t).toJson()));
      if (jsonEncode(p) != jsonEncode(c['prefill']) &&
          !_sameMap(p, c['prefill'])) {
        wrong.add('prefill ${jsonEncode(t)}: got $p want ${c['prefill']}');
      }
      final h = jsonDecode(jsonEncode(holisticFrom(t).toJson()));
      if (!_sameMap(h, c['holistic'])) {
        wrong.add('holistic ${jsonEncode(t)}: got $h want ${c['holistic']}');
      }
      if (ownWords(t) != c['own']) wrong.add('ownWords ${jsonEncode(t)}');
    }
    expect(wrong, isEmpty, reason: wrong.take(20).join('\n'));
  });

  test('questionsFor', () {
    for (final c in (g['qs'] as List).cast<Map>()) {
      final a = (c['a'] as Map).cast<String, bool>();
      final out = questionsFor(
        Answered(
          strength: a['strength']!,
          where: a['where']!,
          when: a['when']!,
          impact: a['impact']!,
        ),
        c['t'] as String?,
      );
      expect(out.map((q) => q.name).toList(), c['out']);
    }
  });

  test('questionsFor: a topic asks only what fits it', () {
    const none = Answered(
      strength: false,
      where: false,
      when: false,
      impact: false,
    );
    for (final t in ['Tired', 'Mood', 'Skin or hair']) {
      expect(questionsFor(none, t), [Question.when, Question.impact]);
    }
    expect(questionsFor(none, 'Tummy, bowel or bladder'), [
      Question.when,
      Question.where,
      Question.strength,
    ]);
  });

  test(
    'toSymptom keeps unanswered as null and derives stopped from impacts',
    () {
      final d = emptyDraft('2026-09-20').copyWith(
        words: ' hurts ',
        zones: ['Lower back'],
        impacts: ['Nothing today'],
        worst: 6,
      );
      final s = toSymptom(d, 'typed', 'Pain today');
      expect(s.words, 'hurts');
      expect(s.score, 6);
      expect(s.stopped, isFalse);
      expect(s.createdAt, isNull); // back-dated: no time of its own
      expect(s.where, 'Lower back');
      expect(
        toSymptom(
          emptyDraft('2026-09-24').copyWith(impacts: ['Exercise']),
          'voice',
        ).stopped,
        isTrue,
      );
      expect(toSymptom(emptyDraft('2026-09-24'), 'voice').createdAt, isNotNull);
      expect(
        toSymptom(
          emptyDraft('2026-09-24').copyWith(impacts: ['Not sure']),
          'voice',
        ).stopped,
        isNull,
      );
      expect(hasContent(emptyDraft('2026-09-24')), isFalse);
      expect(impactLabel('Nothing today', true), 'Nothing that day');
    },
  );
}

bool _sameMap(Object? a, Object? b) =>
    jsonEncode(_sorted(a)) == jsonEncode(_sorted(b));
Object? _sorted(Object? x) => x is Map
    ? {for (final k in (x.keys.toList()..sort())) k: _sorted(x[k])}
    : x is List
    ? x.map(_sorted).toList()
    : x;
