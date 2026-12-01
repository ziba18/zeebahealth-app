// Cycle prediction parity (fixtures/cycle_golden.json; the RN date-fns calls were replaced by an equivalent
// local-midnight shim when recording) and computeCycleMath against hand-checked values.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/src/domain/algorithms/date_helpers.dart' as dh;
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  test('computeCyclePrediction matches the RN code', () {
    for (final c
        in ((fixture('cycle_golden.json') as Map)['predCases'] as List)
            .cast<Map>()) {
      final logs = (c['logs'] as List)
          .map((l) => CyclePhaseLog.fromJson((l as Map).cast()))
          .toList();
      final r = computeCyclePrediction(
        PredictionInput(
          cycleLogs: logs,
          defaultCycleLength: 28,
          defaultPeriodLength: 5,
          userId: 'u',
        ),
      );
      final want = c['out'] as Map;
      expect(
        {
          'nextPeriodStart': r.nextPeriodStart,
          'nextPeriodEnd': r.nextPeriodEnd,
          'nextOvulation': r.nextOvulation,
          'fertileWindowStart': r.fertileWindowStart,
          'fertileWindowEnd': r.fertileWindowEnd,
          'predictedCycleLength': r.predictedCycleLength,
          'confidenceScore': r.confidenceScore,
          'methodUsed': r.methodUsed,
        },
        want,
        reason: '${c['logs']}',
      );
    }
  });

  group('computeCycleMath', () {
    test('no logs', () {
      final m = computeCycleMath(cycleLogs: const [], userId: 'u');
      expect(m.hasData, isFalse);
      expect(m.phase, RingPhase.menstrual);
      expect(m.ovulationDay, 14);
      expect(
        m.accessibilityLabel,
        'No cycle data yet. Log your first period to start tracking.',
      );
    });

    test('one period that started 9 days ago (today is day 10)', () {
      final start = dh.addDaysToStr(dh.today(), -9);
      final m = computeCycleMath(
        cycleLogs: [CyclePhaseLog(periodStart: start, periodLength: 5)],
        userId: 'u',
      );
      expect(m.hasData, isTrue);
      expect(m.cycleDay, 10);
      expect(m.cycleLength, 28);
      expect(m.periodLength, 5);
      // next start = day 29 → ovulation 14 days before = day 15, fertile window days 10–16 (sd 0)
      expect(m.ovulationDay, 15);
      expect(m.fertileWindowStart, 10);
      expect(m.fertileWindowEnd, 16);
      expect(m.phase, RingPhase.ovulatory);
      expect(m.daysUntilNextPeriod, 19);
      expect(m.isIrregular, isTrue); // confidence 35 with one log
      expect(
        m.accessibilityLabel,
        'Day 10 of 28. Ovulatory phase. In fertile window. Estimated 19 days until next predicted period.',
      );
      expect(phaseLabel[m.phase], 'Ovulatory');
    });

    test(
      'regular cycles, menstrual day 2, period_end wins over period_length',
      () {
        final t = dh.today();
        final logs = [
          CyclePhaseLog(periodStart: dh.addDaysToStr(t, -85), periodLength: 5),
          CyclePhaseLog(periodStart: dh.addDaysToStr(t, -57), periodLength: 5),
          CyclePhaseLog(periodStart: dh.addDaysToStr(t, -29), periodLength: 5),
          CyclePhaseLog(
            periodStart: dh.addDaysToStr(t, -1),
            periodEnd: dh.addDaysToStr(t, 2),
          ),
        ];
        final m = computeCycleMath(cycleLogs: logs, userId: 'u');
        expect(m.cycleDay, 2);
        expect(m.periodLength, 4);
        expect(m.phase, RingPhase.menstrual);
        expect(m.isIrregular, isFalse);
        expect(
          m.accessibilityLabel,
          'Day 2 of 28. Menstrual phase. 27 days until next predicted period.',
        );
      },
    );
  });
}
