// GP summary parity: buildDoctorSummary / summaryToText / summaryToHtml / coverageLine / buildPatterns give exactly
// what the RN code gave (fixtures/summary_golden.json, recorded under Node with preview today 2026-09-24) for the
// preview seed and a "rich" set with legacy, quick, escape, holistic and spotting records.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  setUp(pinPreviewToday);

  test('the preview seed is the RN seed', () {
    final rn = fixture('seed_rn.json') as Map;
    final b = sampleBuckets();
    final rb = rn['buckets'] as Map;
    List<Object?> js(List<Rec<RecordData>> l) =>
        jsonDecode(jsonEncode(l.map((r) => r.toJson()).toList())) as List;
    // RN records carry `stopped` only when given; SymptomData.toJson always writes it, so compare without nulls.
    Object? strip(Object? x) => x is Map
        ? {
            for (final e in x.entries)
              if (e.value != null) e.key: strip(e.value),
          }
        : x is List
        ? x.map(strip).toList()
        : x;
    expect(strip(js(b.symptom)), strip(rb['symptom']));
    expect(strip(js(b.periodDay)), strip(rb['period_day']));
    expect(strip(js(b.appointment)), strip(rb['appointment']));
    expect(strip(js(b.medicine)), strip(rb['medicine']));
    expect(strip(js(b.history)), strip(rb['history']));
    expect(previewProfile.json, rn['profile']);
    expect(previewEmail, rn['email']);
  });

  final golden = fixture('summary_golden.json') as Map;
  for (final c in (golden['summary'] as List).cast<Map>()) {
    test('summary case ${c['id']}', () {
      final input = c['rich'] == true
          ? richInput()
          : (c['empty'] == true ? emptyInput : seedInput());
      final doc = buildDoctorSummary(
        input,
        optionsFromJson((c['options'] as Map).cast()),
      );
      final want = (c['doc'] as Map).cast<String, dynamic>();
      final got = docJson(doc);
      for (final k in want.keys) {
        expect(
          jsonDecode(jsonEncode(got[k])),
          want[k],
          reason: '${c['id']} · $k',
        );
      }
      expect(got.keys.toSet(), want.keys.toSet());
      expect(summaryToText(doc), c['text']);
      expect(coverageLine(doc), c['coverage']);
      expect(summaryToHtml(doc), c['html']);
    });
  }

  for (final p in (golden['patterns'] as List).cast<Map>()) {
    test('patterns ${p['id']} ${p['range']}', () {
      final input = p['id'] == 'rich' ? richInput() : seedInput();
      final m = buildPatterns(
        input,
        '2026-09-24',
        p['range'] == '4w' ? PatternsRange.w4 : PatternsRange.w12,
      );
      expect(jsonDecode(jsonEncode(patternsJson(m))), p['model']);
    });
  }

  test('rules that must never break', () {
    final doc = buildDoctorSummary(
      richInput(),
      const SummaryOptions(
        from: '2026-06-24',
        to: '2026-09-24',
        today: '2026-09-24',
      ),
    );
    // Sensitive sections are off unless switched on; their areas say "Not included".
    expect(doc.sections.any((s) => s.id == SectionId.sex), isFalse);
    expect(
      doc.domains.firstWhere((d) => d.id == DomainId.sexPain).text,
      notIncluded,
    );
    // Escape answers / Nothing today are never counted as impacts.
    final impacts = doc.section<CountSection>();
    expect(impacts?.items.map((i) => i.label), isNot(contains('Not sure')));
    expect(
      impacts?.items.map((i) => i.label),
      isNot(contains('Nothing today')),
    );
    // 13 areas, one line each.
    expect(doc.domains.length, 13);
    expect(
      doc.footer,
      startsWith('Patient-reported via Zeeba Health · not clinically verified'),
    );
  });
}
