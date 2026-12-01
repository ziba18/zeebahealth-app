// Port of rn_legacy/algorithms/dateHelpers.ts (date-fns helpers used by the cycle algorithms).
// Internal to algorithms/: not exported from the barrel, because `formatShortDate` / `today` would clash with
// records/format.dart and records/dates.dart. Dates are 'yyyy-MM-dd'; arithmetic is in UTC (date-fns
// differenceInDays on local midnights gives the same whole-day counts).
import 'dart:math' as math;

import '../records/dates.dart' show monthNames;

DateTime toDate(String dateStr) {
  final d = DateTime.parse(dateStr);
  return DateTime.utc(d.year, d.month, d.day);
}

String toDateStr(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// The phone's real date (the RN algorithms used `new Date()`, not the preview-pinned todayKey()).
String today() => toDateStr(DateTime.now());

int daysBetween(String a, String b) => toDate(b).difference(toDate(a)).inDays;

String addDaysToStr(String dateStr, int days) =>
    toDateStr(toDate(dateStr).add(Duration(days: days)));

bool isDateAfter(String dateStr, String referenceStr) =>
    toDate(dateStr).isAfter(toDate(referenceStr));

bool isDateBefore(String dateStr, String referenceStr) =>
    toDate(dateStr).isBefore(toDate(referenceStr));

bool isDateInRange(String dateStr, String startStr, String endStr) {
  final d = toDate(dateStr);
  return !d.isBefore(toDate(startStr)) && !d.isAfter(toDate(endStr));
}

/// "September 24, 2026" (date-fns 'MMMM d, yyyy').
String formatDisplayDate(String dateStr) {
  final d = toDate(dateStr);
  return '${monthNames[d.month - 1]} ${d.day}, ${d.year}';
}

/// "Sep 24" (date-fns 'MMM d').
String formatShortDate(String dateStr) {
  final d = toDate(dateStr);
  return '${monthNames[d.month - 1].substring(0, 3)} ${d.day}';
}

double standardDeviation(List<num> values) {
  if (values.length < 2) return 0;
  final avg = values.fold<num>(0, (s, v) => s + v) / values.length;
  final sq = values.map((v) => math.pow(v - avg, 2));
  return math.sqrt(sq.fold<num>(0, (s, v) => s + v) / (values.length - 1));
}

double weightedAverage(List<num> values, List<num> weights) {
  var weightedSum = 0.0;
  for (var i = 0; i < values.length; i++) {
    weightedSum += values[i] * (i < weights.length ? weights[i] : 1);
  }
  final totalWeight = weights.fold<num>(0, (s, w) => s + w);
  return weightedSum / totalWeight;
}
