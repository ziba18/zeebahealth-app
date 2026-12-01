// Port of rn_legacy/algorithms/cyclePrediction.ts.
import 'dart:math' as math;

import '../js.dart';
import 'cycle_phase_log.dart';
import 'date_helpers.dart';

/*
 * Cycle prediction
 * ----------------
 * Hybrid forecaster designed to handle both regular and irregular cycles
 * (incl. PCOS-style oligo-ovulation). Grounded in published findings:
 *
 *  • Luteal phase is more stable than the follicular phase within a person,
 *    but is NOT fixed at 14 days across the population (Hum. Reprod., 2024).
 *  • Only ~14% of women with 28-day cycles ovulate on cycle day 14; the
 *    modal ovulation day is closer to 16 (real-world wearable studies).
 *  • Calendar-only predictions miss the fertile window for irregular
 *    cyclers, so the fertile window must widen as variability grows.
 *  • Bayesian / state-space models outperform naive averaging — we use a
 *    lightweight equivalent: EWMA + prior-blending shrinkage toward the
 *    profile baseline when data is sparse, with a robust median fallback
 *    when variability is high.
 *
 * The output schema is intentionally identical to the previous version so
 * the persisted `cycle_predictions` row and all consumers keep working.
 */

class PredictionInput {
  /// Sorted ASC by period_start (oldest → newest).
  final List<CyclePhaseLog> cycleLogs;

  /// From profile (prior).
  final int defaultCycleLength;

  /// From profile (prior).
  final int defaultPeriodLength;
  final String userId;

  const PredictionInput({
    required this.cycleLogs,
    required this.defaultCycleLength,
    required this.defaultPeriodLength,
    required this.userId,
  });
}

class PredictionResult {
  final String nextPeriodStart;
  final String nextPeriodEnd;
  final String nextOvulation;
  final String fertileWindowStart;
  final String fertileWindowEnd;
  final int predictedCycleLength;
  final int confidenceScore;

  /// 'average' | 'moving_average_6' | 'kalman' | 'naive'
  final String methodUsed;

  const PredictionResult({
    required this.nextPeriodStart,
    required this.nextPeriodEnd,
    required this.nextOvulation,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.predictedCycleLength,
    required this.confidenceScore,
    required this.methodUsed,
  });
}

// ── Constants ───────────────────────────────────────────────────────────────
// Physiologically plausible bounds. Cycles outside [18, 90] days are almost
// certainly a missed log or a non-cycle bleed and are excluded from stats.
const _minCycle = 18;
const _maxCycle = 90;

// Cycles longer than this are kept as observations but treated as outliers
// for the mean (likely a skipped/anovulatory cycle in PCOS).
const _skipCycleThreshold = 45;

// EWMA smoothing factor — higher = more weight on recent cycles.
// 0.45 balances responsiveness with noise rejection for ~6-cycle windows.
const _ewmaAlpha = 0.45;

// Prior strength for Bayesian shrinkage toward the profile default.
// Equivalent to "the profile baseline is worth N observations".
const _priorStrength = 3;

// Default luteal phase length when we can't derive a personal value.
// Population mode is ~14; we use 14 as a neutral midpoint.
const _defaultLuteal = 14;
const _minLuteal = 10;
const _maxLuteal = 16;

// Fertile window widens as variability grows (Flo, Clue both do this).
// Base window is ovulation−5 to ovulation+1 (the canonical 6-day fertile
// window from Wilcox et al. 1995). We extend it by the cycle SD.
const _fertilePre = 5;
const _fertilePost = 1;
const _fertileMaxExtra = 4; // cap extension at ±4 days

// ── Stat helpers (local — keep this file self-contained) ────────────────────
double _mean(List<num> xs) => xs.fold<num>(0, (s, v) => s + v) / xs.length;

double _median(List<num> xs) {
  final s = [...xs]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m].toDouble() : (s[m - 1] + s[m]) / 2;
}

double _sampleStdDev(List<num> xs) {
  if (xs.length < 2) return 0;
  final m = _mean(xs);
  final v = xs.fold<num>(0, (s, x) => s + (x - m) * (x - m)) / (xs.length - 1);
  return math.sqrt(v);
}

/// Exponentially weighted moving average (most-recent value last).
double _ewma(List<num> xs, double alpha) {
  var acc = xs[0].toDouble();
  for (var i = 1; i < xs.length; i++) {
    acc = alpha * xs[i] + (1 - alpha) * acc;
  }
  return acc;
}

int _clamp(int v, int lo, int hi) => math.max(lo, math.min(hi, v));

// ── Regularity classification ───────────────────────────────────────────────
enum _Regularity { regular, variable, irregular, unknown }

_Regularity _classifyRegularity(List<int> lengths) {
  if (lengths.length < 3) return _Regularity.unknown;
  final sd = _sampleStdDev(lengths);
  // SD thresholds from the Apple Women's Health Study / Natural Cycles work:
  //  ≤ 3 days  → regular
  //  3–7 days  → variable
  //  > 7 days  → irregular (PCOS-like)
  if (sd <= 3) return _Regularity.regular;
  if (sd <= 7) return _Regularity.variable;
  return _Regularity.irregular;
}

// ── Main predictor ──────────────────────────────────────────────────────────
PredictionResult computeCyclePrediction(PredictionInput input) {
  final cycleLogs = input.cycleLogs;
  final defaultCycleLength = input.defaultCycleLength;
  final defaultPeriodLength = input.defaultPeriodLength;

  // 1. Reconstruct cycle lengths from consecutive period_start pairs.
  final allLengths = <int>[];
  for (var i = 1; i < cycleLogs.length; i++) {
    final len = daysBetween(
      cycleLogs[i - 1].periodStart,
      cycleLogs[i].periodStart,
    );
    if (len >= _minCycle && len <= _maxCycle) allLengths.add(len);
  }

  final lastPeriodStart = cycleLogs.isEmpty ? null : cycleLogs.last.periodStart;

  // 2. No data → fall back to profile prior. Confidence is intentionally low.
  if (lastPeriodStart == null || lastPeriodStart.isEmpty) {
    final now = DateTime.now().toUtc();
    final todayIso = toDateStr(now);
    return _buildDates(
      todayIso,
      defaultCycleLength,
      defaultPeriodLength,
      _defaultLuteal,
      0,
      confidenceScore: 25,
      methodUsed: 'naive',
    );
  }

  // 3. Pick the predictor based on data quantity + regularity.
  final regularity = _classifyRegularity(allLengths);
  int predictedLength;
  int confidence;
  String method;
  double sd = 0;

  if (allLengths.isEmpty) {
    // Only one period logged — we can't estimate cycle length yet.
    predictedLength = defaultCycleLength;
    confidence = 35;
    method = 'naive';
  } else if (allLengths.length < 3) {
    // 1–2 observed cycles: blend with profile prior (Bayesian shrinkage)
    // so a single weird cycle doesn't dominate the prediction.
    final obs = _mean(allLengths);
    final n = allLengths.length;
    predictedLength = jsRound(
      (n * obs + _priorStrength * defaultCycleLength) / (n + _priorStrength),
    );
    sd = _sampleStdDev(allLengths);
    confidence = 50 + n * 5; // 55 / 60
    method = 'average';
  } else {
    // 3+ cycles: split by regularity.
    // - regular/variable: EWMA on last 6 cycles (recency-weighted, more
    //   responsive than the previous fixed weights).
    // - irregular: median of last 6 (robust against skip cycles).
    final window = allLengths.sublist(math.max(0, allLengths.length - 6));
    final inlierWindow = window.where((l) => l < _skipCycleThreshold).toList();

    if (regularity == _Regularity.irregular) {
      // For PCOS-style cycles the median is far more stable than the mean.
      // Use the unfiltered window so skip cycles still influence the median.
      predictedLength = jsRound(_median(window));
      sd = _sampleStdDev(window);
      confidence = 55;
      method = 'moving_average_6';
    } else {
      // Drop obvious skip cycles from the EWMA so a single 60-day cycle
      // doesn't pull the next prediction up by ~5 days.
      final series = inlierWindow.length >= 3 ? inlierWindow : window;
      predictedLength = jsRound(_ewma(series, _ewmaAlpha));
      sd = _sampleStdDev(series);
      confidence = regularity == _Regularity.regular ? 88 : 72;
      method = 'kalman'; // labelled "kalman" in the schema for the EWMA path
    }
  }

  predictedLength = _clamp(predictedLength, _minCycle, _maxCycle);

  // 4. Period length: EWMA over recorded period_length values, fall back
  //    to profile default. Same recency bias as cycle length.
  final periodLengths = cycleLogs
      .map((l) => l.periodLength)
      .whereType<int>()
      .where((p) => p >= 2 && p <= 10)
      .toList();
  final estimatedPeriodLength = periodLengths.isEmpty
      ? defaultPeriodLength
      : _clamp(
          jsRound(
            _ewma(
              periodLengths.sublist(math.max(0, periodLengths.length - 6)),
              _ewmaAlpha,
            ),
          ),
          2,
          10,
        );

  // 5. Personal luteal length. Without ovulation tracking we can't measure
  //    luteal phase directly; population data shows it's typically 11–16d
  //    and is the more stable phase. We anchor at 14 and let very long
  //    cycles keep the luteal fixed (the follicular phase is what stretches).
  //    If the user's cycle is very short (<24d) we shrink the luteal a
  //    little so ovulation doesn't fall during the period.
  var luteal = _defaultLuteal;
  if (predictedLength < 24) {
    luteal = _minLuteal;
  } else if (predictedLength > 35) {
    luteal = math.min(_maxLuteal, _defaultLuteal + 1);
  }

  return _buildDates(
    lastPeriodStart,
    predictedLength,
    estimatedPeriodLength,
    luteal,
    sd,
    confidenceScore: confidence,
    methodUsed: method,
  );
}

// ── Date assembly ───────────────────────────────────────────────────────────
PredictionResult _buildDates(
  String anchor,
  int cycleLength,
  int periodLength,
  int luteal,
  double sd, {
  required int confidenceScore,
  required String methodUsed,
}) {
  final nextPeriodStart = addDaysToStr(anchor, cycleLength);
  // period_end is inclusive of the last bleeding day → length − 1 days after start
  final nextPeriodEnd = addDaysToStr(
    nextPeriodStart,
    math.max(0, periodLength - 1),
  );
  final nextOvulation = addDaysToStr(nextPeriodStart, -luteal);

  // Fertile window widens with variability (Flo/Clue both do this).
  // Round SD up so a 4.6-day SD adds 5 → capped at FERTILE_MAX_EXTRA.
  final extra = math.min(_fertileMaxExtra, sd.ceil());
  final fertileWindowStart = addDaysToStr(
    nextOvulation,
    -(_fertilePre + extra),
  );
  final fertileWindowEnd = addDaysToStr(nextOvulation, _fertilePost + extra);

  return PredictionResult(
    nextPeriodStart: nextPeriodStart,
    nextPeriodEnd: nextPeriodEnd,
    nextOvulation: nextOvulation,
    fertileWindowStart: fertileWindowStart,
    fertileWindowEnd: fertileWindowEnd,
    predictedCycleLength: cycleLength,
    confidenceScore: confidenceScore,
    methodUsed: methodUsed,
  );
}
