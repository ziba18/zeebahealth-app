// Estimates for the period tracker (9 Dec 2026; the owner approved cycle estimates that day, relayed by the
// developer: before it the tracker showed logged facts only).
//
// How it estimates, and why not algorithms/cycle_prediction.dart (the RN-era forecaster, kept for its parity
// tests): that one fills gaps from a profile default of 28 days, so with one period logged it still returns a
// date. Here an estimate is made ONLY from cycles she logged herself:
//   - a cycle = the days from one logged period start to the next, kept when it is 18 to 90 days (outside that
//     a start was almost certainly not logged);
//   - at least [minCyclesForEstimate] of them are needed; fewer and there is no estimate, and the screen says how
//     many more periods to log;
//   - only the most recent [_window] are used;
//   - the next start is given as a RANGE (her shortest to her longest recent cycle after her last start), with
//     the middle one as "most likely". Never a single promised date.
//   - the ovulation window is the textbook rule laid over that range: ovulation is usually 10 to 16 days before
//     a period starts. It is dates only: nothing here can confirm that ovulation happened or will happen, and it
//     must never be worded as a fertile window or used for contraception or conception (medical-device rules).
import '../records/dates.dart';
import 'periods.dart';

const minCyclesForEstimate = 2;
const _window = 6;
const _minCycle = 18;
const _maxCycle = 90;

/// Ovulation usually falls this many days before the next period starts (textbook luteal phase).
const _lutealShortest = 10;
const _lutealLongest = 16;

class CycleEstimate {
  /// How many of her logged cycles it is made from (2 to 6).
  final int cyclesUsed;

  /// Her shortest, middle and longest of those cycles, in days.
  final int shortest;
  final int typical;
  final int longest;

  /// The next period start: earliest, most likely and latest (date keys).
  final String nextEarliest;
  final String nextLikely;
  final String nextLatest;

  /// The middle number of days she logged in those periods.
  final int periodDays;

  /// The estimated ovulation window before that next period (date keys).
  final String ovulationFrom;
  final String ovulationTo;

  const CycleEstimate({
    required this.cyclesUsed,
    required this.shortest,
    required this.typical,
    required this.longest,
    required this.nextEarliest,
    required this.nextLikely,
    required this.nextLatest,
    required this.periodDays,
    required this.ovulationFrom,
    required this.ovulationTo,
  });

  /// The days the next period is estimated to cover, from the most likely start.
  Iterable<String> get periodKeys sync* {
    for (var i = 0; i < periodDays; i++) {
      yield addDays(nextLikely, i);
    }
  }

  Iterable<String> get ovulationKeys sync* {
    final n = diffDays(ovulationFrom, ovulationTo);
    for (var i = 0; i <= n; i++) {
      yield addDays(ovulationFrom, i);
    }
  }

  /// The whole range has gone by without a period being logged ([today] is after the latest start).
  bool passed(String today) => today.compareTo(nextLatest) > 0;
}

/// Either an estimate, or how far she is from one.
class CycleEstimateResult {
  final CycleEstimate? estimate;

  /// Usable cycles she has logged so far (start-to-start gaps of 18 to 90 days).
  final int cyclesLogged;

  /// False when she has not logged a period at all (the first one starts the first cycle).
  final bool anyPeriod;
  const CycleEstimateResult({
    this.estimate,
    required this.cyclesLogged,
    this.anyPeriod = true,
  });

  /// How many more periods to log before there is an estimate (0 when there is one).
  int get periodsNeeded => estimate != null
      ? 0
      : minCyclesForEstimate - cyclesLogged + (anyPeriod ? 0 : 1);
}

int _middle(List<int> values) {
  final s = [...values]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : ((s[m - 1] + s[m]) / 2).round();
}

/// [periods] newest first, as `loggedPeriods` returns them.
CycleEstimateResult estimateCycle(List<LoggedPeriod> periods) {
  if (periods.isEmpty) {
    return const CycleEstimateResult(cyclesLogged: 0, anyPeriod: false);
  }
  // Newest first; each period's gap is the days since the start before it.
  final usable = [
    for (final p in periods)
      if (p.gap != null && p.gap! >= _minCycle && p.gap! <= _maxCycle) p,
  ];
  if (usable.length < minCyclesForEstimate) {
    return CycleEstimateResult(cyclesLogged: usable.length);
  }
  final recent = usable.take(_window).toList();
  final gaps = [for (final p in recent) p.gap!];
  final shortest = gaps.reduce((a, b) => a < b ? a : b);
  final longest = gaps.reduce((a, b) => a > b ? a : b);
  final typical = _middle(gaps);
  final last = periods.first.start;
  final earliest = addDays(last, shortest);
  final latest = addDays(last, longest);
  return CycleEstimateResult(
    cyclesLogged: usable.length,
    estimate: CycleEstimate(
      cyclesUsed: gaps.length,
      shortest: shortest,
      typical: typical,
      longest: longest,
      nextEarliest: earliest,
      nextLikely: addDays(last, typical),
      nextLatest: latest,
      periodDays: _middle([for (final p in recent) p.days]).clamp(1, 10),
      ovulationFrom: addDays(earliest, -_lutealLongest),
      ovulationTo: addDays(latest, -_lutealShortest),
    ),
  );
}
