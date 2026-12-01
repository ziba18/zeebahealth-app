// Port of rn_legacy/algorithms/cyclePhaseLog.ts.
//
// Only period_start/period_end/period_length ever feed the phase/prediction
// algorithms — kept as its own type (rather than requiring a full CycleLog)
// so callers sharing phase timing across accounts (e.g. friend cycle
// matching) never need to pass along flow_intensity, notes, or any other
// private field.
class CyclePhaseLog {
  /// 'yyyy-MM-dd'
  final String periodStart;
  final String? periodEnd;
  final int? periodLength;

  const CyclePhaseLog({
    required this.periodStart,
    this.periodEnd,
    this.periodLength,
  });

  /// From the server's snake_case JSON (period_start, period_end, period_length).
  factory CyclePhaseLog.fromJson(Map<String, dynamic> j) => CyclePhaseLog(
    periodStart: j['period_start'] as String? ?? '',
    periodEnd: j['period_end'] as String?,
    periodLength: (j['period_length'] as num?)?.toInt(),
  );
}
