// Timeline feed grouping/filtering and the period tracker arithmetic, against the RN outputs
// (fixtures/timeline_golden.json).
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  setUp(pinPreviewToday);
  final g = fixture('timeline_golden.json') as Map;

  Buckets richBuckets() {
    final r = richInput();
    final b = sampleBuckets();
    return Buckets(
      symptom: r.symptoms,
      periodDay: r.periodDays,
      appointment: b.appointment,
      medicine: b.medicine,
    );
  }

  test('feed groups (weeks, months, years) and bleeding runs', () {
    final feed = buildFeed(richBuckets());
    final groups = groupFeed(mergeBleedingRuns(feed));
    expect([
      for (final gr in groups)
        {
          'key': gr.key,
          'label': gr.label,
          'items': gr.items.map((i) => i.key).toList(),
        },
    ], g['groups']);
  });

  test('filters', () {
    final feed = buildFeed(richBuckets());
    for (final f in (g['filters'] as List).cast<Map>()) {
      final filter = TimelineFilter.values.firstWhere((x) => x.label == f['f']);
      expect(
        filterFeed(feed, filter).map((i) => i.key).toList(),
        f['keys'],
        reason: '${f['f']}',
      );
    }
  });

  test('loggedPeriods', () {
    final r = richInput();
    final got = loggedPeriods(r.periodDays, r.symptoms);
    expect([
      for (final p in got)
        {
          'start': p.start,
          'end': p.end,
          'days': p.days,
          'flows': p.flows,
          'gap': p.gap,
          'worstPain': p.worstPain,
        },
    ], g['periods']);
  });

  test('planPeriodEdit', () {
    final b = sampleBuckets();
    final wanted = {
      '2026-09-17',
      ...b.periodDay
          .map((r) => r.data.date)
          .where((d) => d != '2026-08-23' && d != '2026-06-26'),
      '2026-10-01',
    };
    final plan = planPeriodEdit(b.periodDay, wanted);
    final want = g['plan'] as Map;
    expect(plan.remove, want['remove']);
    expect(plan.save.map((d) => d.toJson()).toList(), want['save']);
  });

  test('spanText', () {
    expect(spanText([]), '');
    expect(spanText([5]), '5 days');
    expect(spanText([1]), '1 day');
    expect(spanText([4, 7, 5]), '4 to 7 days');
  });
}
