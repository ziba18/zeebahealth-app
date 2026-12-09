import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

/// Periods from their start dates (oldest first), each [days] long; returned newest first with gaps filled in,
/// as loggedPeriods does.
List<LoggedPeriod> _periods(List<String> starts, {int days = 5}) => [
  for (var i = starts.length - 1; i >= 0; i--)
    LoggedPeriod(
      start: starts[i],
      end: addDays(starts[i], days - 1),
      days: days,
      flows: '',
      gap: i > 0 ? diffDays(starts[i - 1], starts[i]) : null,
    ),
];

void main() {
  test(
    'nothing logged, or too few cycles: no estimate, and it says how many more',
    () {
      final none = estimateCycle(const []);
      expect(none.estimate, isNull);
      expect(none.periodsNeeded, 3);
      // One period has no cycle yet; two periods make one cycle. Neither is enough.
      final one = estimateCycle(_periods(['2026-08-01']));
      expect(one.estimate, isNull);
      expect(one.periodsNeeded, 2);
      final two = estimateCycle(_periods(['2026-08-01', '2026-08-29']));
      expect(two.estimate, isNull);
      expect(two.cyclesLogged, 1);
      expect(two.periodsNeeded, 1);
    },
  );

  test(
    'the next start is a range from her own shortest and longest recent cycle',
    () {
      // Cycles of 26, 30 and 28 days; last start 2026-09-23.
      final e = estimateCycle(
        _periods(['2026-07-01', '2026-07-27', '2026-08-26', '2026-09-23']),
      ).estimate!;
      expect(e.cyclesUsed, 3);
      expect((e.shortest, e.typical, e.longest), (26, 28, 30));
      expect(e.nextEarliest, '2026-10-19');
      expect(e.nextLikely, '2026-10-21');
      expect(e.nextLatest, '2026-10-23');
      expect(e.periodDays, 5);
      expect(e.periodKeys, [
        '2026-10-21',
        '2026-10-22',
        '2026-10-23',
        '2026-10-24',
        '2026-10-25',
      ]);
      // Ovulation usually falls 10 to 16 days before a period: 16 before the earliest to 10 before the latest.
      expect(e.ovulationFrom, '2026-10-03');
      expect(e.ovulationTo, '2026-10-13');
      expect(e.ovulationKeys.length, 11);
    },
  );

  test(
    'perfectly even cycles still give a (one-day) range, not a promise of more',
    () {
      final e = estimateCycle(
        _periods(['2026-07-01', '2026-07-29', '2026-08-26']),
      ).estimate!;
      expect(e.nextEarliest, e.nextLatest);
      expect(e.nextLikely, '2026-09-23');
    },
  );

  test(
    'a gap that is really a missed log (over 90 days, or under 18) is not counted as a cycle',
    () {
      // 28, then 150 (not logged for months), then 29.
      final r = estimateCycle(
        _periods(['2026-01-01', '2026-01-29', '2026-06-28', '2026-07-27']),
      );
      expect(r.cyclesLogged, 2);
      expect((r.estimate!.shortest, r.estimate!.longest), (28, 29));
      // Only one believable cycle: no estimate.
      expect(
        estimateCycle(
          _periods(['2026-01-01', '2026-06-28', '2026-07-27']),
        ).estimate,
        isNull,
      );
      expect(
        estimateCycle(
          _periods(['2026-07-01', '2026-07-10', '2026-07-20']),
        ).estimate,
        isNull,
      );
    },
  );

  test('only her six most recent cycles are used', () {
    final starts = ['2025-01-01'];
    // Seven old 40-day cycles, then six 28-day ones.
    for (var i = 0; i < 7; i++) {
      starts.add(addDays(starts.last, 40));
    }
    for (var i = 0; i < 6; i++) {
      starts.add(addDays(starts.last, 28));
    }
    final e = estimateCycle(_periods(starts)).estimate!;
    expect(e.cyclesUsed, 6);
    expect((e.shortest, e.longest), (28, 28));
  });

  test('passed: only once the whole range has gone by', () {
    final e = estimateCycle(
      _periods(['2026-07-01', '2026-07-27', '2026-08-26', '2026-09-23']),
    ).estimate!;
    expect(e.passed('2026-10-23'), isFalse);
    expect(e.passed('2026-10-24'), isTrue);
  });

  test('the seed record: three even 28-day cycles', () {
    final b = sampleBuckets();
    final r = estimateCycle(loggedPeriods(b.periodDay, b.symptom));
    expect(r.estimate, isNotNull);
    expect(r.estimate!.typical, 28);
    expect(r.estimate!.nextLikely, '2026-10-16');
  });
}
