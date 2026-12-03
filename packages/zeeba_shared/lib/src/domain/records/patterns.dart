// Port of rn_legacy/lib/records/patterns.ts.
// Patterns: counts and ranges over the last 4 or 12 weeks, computed on the device from the same
// document model as For my doctor (buildDoctorSummary), so the numbers always match the summary
// for the same dates. Descriptive only: no trends, verdicts, comparisons or predictions.
import 'dates.dart';
import 'format.dart';
import 'summary.dart';

enum PatternsRange { w4, w12 }

class PatternsRangeInfo {
  final PatternsRange value;
  final String label;
  final int days;
  const PatternsRangeInfo(this.value, this.label, this.days);
}

const patternsRanges = <PatternsRangeInfo>[
  PatternsRangeInfo(PatternsRange.w4, '4 weeks', 28),
  PatternsRangeInfo(PatternsRange.w12, '12 weeks', 84),
];

/// Fewer notes than this and the screen waits ("Patterns appear after a week of notes").
const minNoteDays = 7;

/// "Strong" days in the tile: highest number given that day was this or more (out of 10).
const strongFrom = 7;

class WeekBucket {
  final String from;
  final String to;
  final String label;
  final int noteDays;

  /// Highest number given that week (null = none given).
  final num? peak;
  const WeekBucket({
    required this.from,
    required this.to,
    required this.label,
    required this.noteDays,
    required this.peak,
  });
}

class PatternsModel {
  final String from;
  final String to;
  final int totalDays;

  /// Notes in the range (same count as the doctor summary's "N entries").
  final int notes;

  /// Days with at least one note, over all of `totalDays`.
  final int noteDays;

  /// Notes-per-week buckets, oldest first.
  final List<WeekBucket> weeks;

  /// Per-day cells (for a strip); same definition as the doctor strip.
  final List<HeatDay> days;

  /// Where, from the body areas she picked.
  final List<FreqBar> zones;

  /// Days whose highest number given was 7 or more (out of 10).
  final int strongDays;
  final int bleedingDays;
  final int spottingDays;

  /// What it got in the way of.
  final List<CountItem> impacts;

  /// What she tried, with her own "did it help" answer (blank when not answered).
  final List<TriedItem> tried;
  final DocQuote? latest;

  /// Fewer than MIN_NOTE_DAYS days with a note in the last 28 days.
  final bool tooEarly;

  const PatternsModel({
    required this.from,
    required this.to,
    required this.totalDays,
    required this.notes,
    required this.noteDays,
    required this.weeks,
    required this.days,
    required this.zones,
    required this.strongDays,
    required this.bleedingDays,
    required this.spottingDays,
    required this.impacts,
    required this.tried,
    required this.latest,
    required this.tooEarly,
  });
}

String _plural(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

PatternsModel buildPatterns(
  SummaryInput input,
  String today,
  PatternsRange range,
) {
  final totalDays = patternsRanges.firstWhere((r) => r.value == range).days;
  final from = addDays(today, -(totalDays - 1));
  final doc = buildDoctorSummary(
    input,
    SummaryOptions(from: from, to: today, today: today),
  );
  final freq = doc.section<FrequencySection>();
  final words = doc.section<WordsSection>();
  CountSection? impacts;
  for (final s in doc.sections) {
    if (s is CountSection && s.id == SectionId.impacts) impacts = s;
  }
  final tried = doc.section<TriedSection>();
  final days = freq?.strip.days ?? const <HeatDay>[];
  final bars = freq?.bars ?? const <FreqBar>[];

  final weeks = <WeekBucket>[];
  final n = totalDays ~/ 7;
  for (var w = 0; w < n; w++) {
    final wFrom = addDays(from, w * 7);
    final wTo = addDays(wFrom, 6);
    bool inWeek(HeatDay d) =>
        d.date.compareTo(wFrom) >= 0 && d.date.compareTo(wTo) <= 0;
    num? peak;
    for (final d in days) {
      if (inWeek(d) && d.value != null && (peak == null || d.value! > peak)) {
        peak = d.value;
      }
    }
    weeks.add(
      WeekBucket(
        from: wFrom,
        to: wTo,
        label: '${w + 1}',
        noteDays: days.where((d) => d.logged && inWeek(d)).length,
        peak: peak,
      ),
    );
  }
  final noteDays = days.where((d) => d.logged).length;
  // The 28-day check is separate so the 12-week view isn't blocked by a quiet first month.
  final recent = days
      .where((d) => d.logged && d.date.compareTo(addDays(today, -27)) >= 0)
      .length;
  final bleed = _bleedingCounts(input, from, today);
  return PatternsModel(
    from: from,
    to: today,
    totalDays: totalDays,
    notes: noteCount(input.symptoms, from: from, to: today),
    noteDays: noteDays,
    weeks: weeks,
    days: days,
    strongDays: days
        .where((d) => d.value != null && d.value! >= strongFrom)
        .length,
    zones: bars.where((b) => b.label != 'Days with a note').toList(),
    // From the period records themselves, not the strip: the doctor strip can start at the first note.
    bleedingDays: bleed.bleedingDays,
    spottingDays: bleed.spottingDays,
    impacts: impacts?.items ?? const [],
    tried: tried?.items ?? const [],
    latest: words != null && words.quotes.isNotEmpty
        ? words.quotes.first
        : null,
    tooEarly: recent < minNoteDays,
  );
}

/// The sentence a screen reader reads before any chart, and the headline under it.
String noteDaysText(PatternsModel m) =>
    'Notes on ${m.noteDays} of ${_plural(m.totalDays, 'day')}';
String weeksText(PatternsModel m) =>
    'By week, days with a note: ${[for (var i = 0; i < m.weeks.length; i++) 'week ${i + 1}, ${m.weeks[i].noteDays}'].join('; ')}.';
String strongText(PatternsModel m) =>
    '${_plural(m.strongDays, 'day')} with a number of $strongFrom or more out of 10';
String bleedingText(PatternsModel m) =>
    'Bleeding logged on ${_plural(m.bleedingDays, 'day')}${m.spottingDays > 0 ? '; spotting on ${_plural(m.spottingDays, 'day')}' : ''}.';

/// Days with bleeding / spotting-only logged in the range (spotting on a bleeding day counts once, as bleeding).
({int bleedingDays, int spottingDays}) _bleedingCounts(
  SummaryInput input,
  String from,
  String to,
) {
  final mine = input.periodDays
      .map((r) => r.data)
      .where((d) => d.date.compareTo(from) >= 0 && d.date.compareTo(to) <= 0)
      .toList();
  final bleed = mine
      .where((d) => bleedingStatus(d) != 'spotting')
      .map((d) => d.date)
      .toSet();
  final spot = mine
      .where((d) => bleedingStatus(d) == 'spotting' && !bleed.contains(d.date))
      .map((d) => d.date)
      .toSet();
  return (bleedingDays: bleed.length, spottingDays: spot.length);
}
