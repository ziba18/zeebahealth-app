// Her records as numbers, for the drawn charts on the Charts tab (7 Dec 2026):
//   1. a line of her bleeding level day by day, against a fixed reference line;
//   2. a bar per week for the strongest pain number she gave;
//   3. a pie of her days by pain number.
// Pure Dart: same dates as the Overview (`PatternsModel.from`..`to`). Only what she logged is turned into a
// number; nothing is estimated, averaged across people or judged. The reference line is the MIDDLE OF THE APP'S
// OWN SCALE ("Medium"), not a medical normal: the app never says what a normal amount of bleeding is.
import '../../models/records.dart';
import 'dates.dart';
import 'format.dart';
import 'patterns.dart';
import 'summary.dart' show HeatDay, severityStep;

/// The bleeding scale as numbers.
abstract final class BleedLevel {
  static const none = 0;
  static const spotting = 1;
  static const light = 2;
  static const medium = 3;
  static const heavy = 4;

  /// The reference line on the chart: the middle of the scale.
  static const reference = medium;
  static const max = heavy;

  /// Scale words, by number (index = level).
  static const words = ['None', 'Spotting', 'Light', 'Medium', 'Heavy'];
}

/// One logged bleeding day as a number: spotting 1, Light 2, Medium 3, Heavy 4. Null = she logged bleeding
/// that day but did not say how heavy (it is shown, but not placed on the scale).
int? bleedingLevel(PeriodDayData d) {
  if (bleedingStatus(d) == 'spotting') return BleedLevel.spotting;
  return switch (d.flow) {
    'Light' => BleedLevel.light,
    'Medium' => BleedLevel.medium,
    'Heavy' => BleedLevel.heavy,
    _ => null, // 'None' or not answered on a bleeding day
  };
}

/// One day on the bleeding line.
class BleedPoint {
  final String date;

  /// 0 when nothing was logged that day; null when bleeding was logged with no level.
  final int? level;

  /// Bleeding or spotting was logged that day.
  final bool logged;
  const BleedPoint({
    required this.date,
    required this.level,
    required this.logged,
  });
}

/// One bar: a week and the strongest pain number given in it (null = no number that week).
class WeekPain {
  final String label;
  final String from;
  final String to;
  final num? peak;
  const WeekPain({
    required this.label,
    required this.from,
    required this.to,
    required this.peak,
  });
}

/// One slice of the pie: days whose highest pain number fell in [lo]..[hi].
class PainBand {
  final int lo;
  final int hi;
  final int days;
  const PainBand({required this.lo, required this.hi, required this.days});
  String get label => '$lo–$hi';
}

class ChartsModel {
  /// Every day in the range, oldest first.
  final List<BleedPoint> bleeding;

  /// Days with bleeding or spotting logged.
  final int bleedingDays;

  /// Days at each level (index = level 1..4; index 0 = logged with no level given).
  final List<int> levelDays;
  final List<WeekPain> weeks;

  /// 0–3, 4–6, 7–10, in that order (always three, some may be 0 days).
  final List<PainBand> bands;

  /// Days with a pain number.
  final int numberDays;

  /// Every day in the range, oldest first, for the pain line. The Overview's own day list starts at her first
  /// entry; here the days before it are in, with no number, so the line is drawn over the weeks she chose and
  /// 4 weeks and 12 weeks never draw the same picture (9 Dec 2026).
  final List<HeatDay> painDays;

  /// Days in the range.
  int get totalDays => bleeding.length;
  const ChartsModel({
    required this.bleeding,
    required this.bleedingDays,
    required this.levelDays,
    required this.weeks,
    required this.bands,
    required this.numberDays,
    required this.painDays,
  });
}

ChartsModel buildCharts(PatternsModel m, Iterable<PeriodDayData> periodDays) {
  // The heaviest thing she logged for each day (two logs on one day: the higher level wins).
  final byDay = <String, int?>{};
  for (final d in periodDays) {
    if (d.date.compareTo(m.from) < 0 || d.date.compareTo(m.to) > 0) continue;
    final level = bleedingLevel(d);
    if (!byDay.containsKey(d.date)) {
      byDay[d.date] = level;
    } else if (level != null && (byDay[d.date] ?? -1) < level) {
      byDay[d.date] = level;
    }
  }
  final levelDays = List<int>.filled(BleedLevel.max + 1, 0);
  final bleeding = <BleedPoint>[
    // Every date in the range (the Overview's own day list is empty when there are no notes at all).
    for (var d = m.from; d.compareTo(m.to) <= 0; d = addDays(d, 1))
      BleedPoint(
        date: d,
        level: byDay.containsKey(d) ? byDay[d] : BleedLevel.none,
        logged: byDay.containsKey(d),
      ),
  ];
  for (final level in byDay.values) {
    levelDays[level ?? 0]++;
  }

  final known = {for (final d in m.days) d.date: d};
  final painDays = <HeatDay>[
    for (var d = m.from; d.compareTo(m.to) <= 0; d = addDays(d, 1))
      known[d] ??
          HeatDay(
            date: d,
            value: null,
            logged: false,
            bleeding: false,
            spotting: false,
          ),
  ];

  const ranges = [(0, 3), (4, 6), (7, 10)];
  final counts = [0, 0, 0];
  for (final day in m.days) {
    final v = day.value;
    if (v == null) continue;
    counts[v >= 7
        ? 2
        : v >= 4
        ? 1
        : 0]++;
  }
  return ChartsModel(
    bleeding: bleeding,
    bleedingDays: byDay.length,
    levelDays: levelDays,
    weeks: [
      for (final w in m.weeks)
        WeekPain(label: w.label, from: w.from, to: w.to, peak: w.peak),
    ],
    bands: [
      for (var i = 0; i < ranges.length; i++)
        PainBand(lo: ranges[i].$1, hi: ranges[i].$2, days: counts[i]),
    ],
    numberDays: counts[0] + counts[1] + counts[2],
    painDays: painDays,
  );
}

/// The five steps of the pain scale, as the colour ramp splits them (`severityStep`).
const painMixRanges = [(0, 2), (3, 4), (5, 6), (7, 8), (9, 10)];

/// One bar of the pain mix: a calendar month and how many of its days fell in each step of the pain scale.
class PainMixRow {
  /// First day of the month, as a date key.
  final String month;

  /// "September", or "September 2025" when the rows span two years.
  final String label;

  /// Days at each step (index = `severityStep`, always five).
  final List<int> counts;

  /// The chart begins part of the way into this month: the day it begins on; null for a whole month.
  final String? from;
  const PainMixRow({
    required this.month,
    required this.label,
    required this.counts,
    this.from,
  });

  /// Days with a pain number that month.
  int get total => counts.fold(0, (a, b) => a + b);
}

/// Her days with a pain number, month by month, split by how strong the highest number of the day was
/// (14 Dec 2026). Newest month first. A month with no pain number has no row: the chart never draws a zero.
/// Counts of what she entered only.
List<PainMixRow> buildPainMix(List<HeatDay> days) {
  final byMonth = <String, List<int>>{};
  String? first;
  for (final d in days) {
    if (first == null || d.date.compareTo(first) < 0) first = d.date;
    final v = d.value;
    if (v == null) continue;
    final p = parseKey(d.date);
    byMonth.putIfAbsent(
      toKey(p.y, p.m0, 1),
      () => List.filled(5, 0),
    )[severityStep(v)]++;
  }
  final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
  final years = {for (final k in months) parseKey(k).y};
  return [
    for (final k in months)
      PainMixRow(
        month: k,
        label:
            '${monthNames[parseKey(k).m0]}${years.length > 1 ? ' ${parseKey(k).y}' : ''}',
        counts: byMonth[k]!,
        from: first != null && first.compareTo(k) > 0 ? first : null,
      ),
  ];
}

/// What the bleeding chart shows, in words (the chart's text equivalent).
String bleedingChartText(ChartsModel c) {
  if (c.bleedingDays == 0) return '';
  final parts = <String>[
    for (var level = BleedLevel.max; level >= 1; level--)
      if (c.levelDays[level] > 0)
        '${BleedLevel.words[level]} on ${_days(c.levelDays[level])}',
    if (c.levelDays[0] > 0) 'no level given on ${_days(c.levelDays[0])}',
  ];
  return parts.join(', ');
}

String _days(int n) => '$n day${n == 1 ? '' : 's'}';
