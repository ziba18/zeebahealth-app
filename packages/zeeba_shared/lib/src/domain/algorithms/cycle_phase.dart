// Port of rn_legacy/algorithms/cyclePhase.ts.
import 'dart:math' as math;

import 'cycle_phase_log.dart';
import 'cycle_prediction.dart';
import 'date_helpers.dart';

export 'cycle_phase_log.dart';

/*
 * Derives cycle day, phase, and ring geometry from raw logged events.
 * Nothing here is persisted — phase/day/predictions are always recomputed
 * from period_start dates + the rolling cycle-length prediction, so editing
 * a past log automatically ripples through everything that reads this.
 */

enum RingPhase { menstrual, follicular, ovulatory, luteal }

class PhaseRange {
  final int start;
  final int end;
  const PhaseRange(this.start, this.end);
}

class PhaseBoundaries {
  final PhaseRange menstrual;
  final PhaseRange follicular;
  final PhaseRange ovulatory;
  final PhaseRange luteal;
  const PhaseBoundaries({
    required this.menstrual,
    required this.follicular,
    required this.ovulatory,
    required this.luteal,
  });
}

class CycleMath {
  final bool hasData;
  final int cycleDay;
  final int cycleLength;
  final int periodLength;
  final int ovulationDay;
  final int fertileWindowStart;
  final int fertileWindowEnd;
  final PhaseBoundaries phaseBoundaries;
  final RingPhase phase;
  final int daysUntilNextPeriod;

  /// True when recent cycle lengths vary enough that a single date isn't trustworthy.
  final bool isIrregular;
  final int confidenceScore;
  final String accessibilityLabel;

  const CycleMath({
    required this.hasData,
    required this.cycleDay,
    required this.cycleLength,
    required this.periodLength,
    required this.ovulationDay,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.phaseBoundaries,
    required this.phase,
    required this.daysUntilNextPeriod,
    required this.isIrregular,
    required this.confidenceScore,
    required this.accessibilityLabel,
  });
}

const phaseLabel = <RingPhase, String>{
  RingPhase.menstrual: 'Menstrual',
  RingPhase.follicular: 'Follicular',
  RingPhase.ovulatory: 'Ovulatory',
  RingPhase.luteal: 'Luteal',
};

const moonPhaseLabel = <RingPhase, String>{
  RingPhase.menstrual: '🌑 New Moon',
  RingPhase.follicular: '🌒 Waxing Gibbous',
  RingPhase.ovulatory: '🌕 Full Moon',
  RingPhase.luteal: '🌖 Waning Gibbous',
};

int _clampDay(int day, int cycleLength) =>
    math.max(1, math.min(cycleLength, day));

RingPhase _classify(int day, PhaseBoundaries b) {
  if (day >= b.menstrual.start && day <= b.menstrual.end) {
    return RingPhase.menstrual;
  }
  if (day >= b.ovulatory.start && day <= b.ovulatory.end) {
    return RingPhase.ovulatory;
  }
  if (day >= b.follicular.start && day <= b.follicular.end) {
    return RingPhase.follicular;
  }
  return RingPhase.luteal;
}

/// `cycleLogs` in any order — sorted internally.
CycleMath computeCycleMath({
  required List<CyclePhaseLog> cycleLogs,
  int? defaultCycleLength,
  int? defaultPeriodLength,
  required String userId,
}) {
  final defCycle = defaultCycleLength ?? 28;
  final defPeriod = defaultPeriodLength ?? 5;
  final sorted = [...cycleLogs]
    ..sort((a, b) => a.periodStart.compareTo(b.periodStart));
  final lastLog = sorted.isEmpty ? null : sorted.last;

  if (lastLog == null) {
    return CycleMath(
      hasData: false,
      cycleDay: 1,
      cycleLength: defCycle,
      periodLength: defPeriod,
      ovulationDay: math.max(defPeriod + 1, defCycle - 14),
      fertileWindowStart: 1,
      fertileWindowEnd: 1,
      phaseBoundaries: _emptyBoundaries(defCycle, defPeriod),
      phase: RingPhase.menstrual,
      daysUntilNextPeriod: defCycle,
      isIrregular: false,
      confidenceScore: 0,
      accessibilityLabel:
          'No cycle data yet. Log your first period to start tracking.',
    );
  }

  final prediction = computeCyclePrediction(
    PredictionInput(
      cycleLogs: sorted,
      defaultCycleLength: defCycle,
      defaultPeriodLength: defPeriod,
      userId: userId,
    ),
  );

  final cycleLength = prediction.predictedCycleLength;
  final cycleDay = _clampDay(
    daysBetween(lastLog.periodStart, today()) + 1,
    cycleLength,
  );
  final periodLength =
      lastLog.periodEnd != null && lastLog.periodEnd!.isNotEmpty
      ? math.max(1, daysBetween(lastLog.periodStart, lastLog.periodEnd!) + 1)
      : (lastLog.periodLength ?? defPeriod);

  // Predicted dates are anchored off lastLog.period_start — convert back to day-of-cycle offsets.
  final ovulationDay = _clampDay(
    daysBetween(lastLog.periodStart, prediction.nextOvulation) + 1,
    cycleLength,
  );
  final fertileWindowStart = _clampDay(
    daysBetween(lastLog.periodStart, prediction.fertileWindowStart) + 1,
    cycleLength,
  );
  final fertileWindowEnd = _clampDay(
    daysBetween(lastLog.periodStart, prediction.fertileWindowEnd) + 1,
    cycleLength,
  );

  final phaseBoundaries = _buildBoundaries(
    cycleLength,
    periodLength,
    fertileWindowStart,
    fertileWindowEnd,
  );
  final phase = _classify(cycleDay, phaseBoundaries);
  final daysUntilNextPeriod = math.max(
    0,
    daysBetween(today(), prediction.nextPeriodStart),
  );
  final isIrregular = prediction.confidenceScore < 65;

  return CycleMath(
    hasData: true,
    cycleDay: cycleDay,
    cycleLength: cycleLength,
    periodLength: periodLength,
    ovulationDay: ovulationDay,
    fertileWindowStart: fertileWindowStart,
    fertileWindowEnd: fertileWindowEnd,
    phaseBoundaries: phaseBoundaries,
    phase: phase,
    daysUntilNextPeriod: daysUntilNextPeriod,
    isIrregular: isIrregular,
    confidenceScore: prediction.confidenceScore,
    accessibilityLabel: _buildAccessibilityLabel(
      cycleDay,
      cycleLength,
      phase,
      daysUntilNextPeriod,
      isIrregular,
    ),
  );
}

PhaseBoundaries _buildBoundaries(
  int cycleLength,
  int periodLength,
  int fertileStart,
  int fertileEnd,
) {
  final menstrualEnd = math.min(periodLength, cycleLength);
  final follicularStart = math.min(menstrualEnd + 1, fertileStart);
  final follicularEnd = math.max(follicularStart - 1, fertileStart - 1);
  final lutealStart = math.min(fertileEnd + 1, cycleLength);
  return PhaseBoundaries(
    menstrual: PhaseRange(1, menstrualEnd),
    follicular: PhaseRange(
      follicularStart,
      math.max(follicularStart, follicularEnd),
    ),
    ovulatory: PhaseRange(fertileStart, fertileEnd),
    luteal: PhaseRange(lutealStart, cycleLength),
  );
}

PhaseBoundaries _emptyBoundaries(int cycleLength, int periodLength) {
  final ov = math.max(periodLength + 1, cycleLength - 14);
  return _buildBoundaries(
    cycleLength,
    periodLength,
    math.max(periodLength + 1, ov - 5),
    ov,
  );
}

String _buildAccessibilityLabel(
  int cycleDay,
  int cycleLength,
  RingPhase phase,
  int daysUntilNextPeriod,
  bool isIrregular,
) {
  final phaseSentence = '${phaseLabel[phase]} phase.';
  final fertileNote = phase == RingPhase.ovulatory ? ' In fertile window.' : '';
  final periodNote = daysUntilNextPeriod == 0
      ? ' Period expected today.'
      : ' ${isIrregular ? 'Estimated' : ''} $daysUntilNextPeriod day${daysUntilNextPeriod == 1 ? '' : 's'} until next predicted period.'
            .replaceAll(RegExp(r'\s+'), ' ');
  return 'Day $cycleDay of $cycleLength. $phaseSentence$fertileNote$periodNote'
      .trim();
}
