// Port of rn_legacy/lib/records/counts.ts.
// Shared counts for the For my doctor summary and the Timeline Patterns view. Both screens call
// these helpers, so the same range always gives the same numbers (parity test:
// scripts/ai-eval/summary-v2.test.mjs). Counts only: distinct days a thing was logged, "n of N
// days", per-week day counts and the raw strength values given. Never an average, a score, a
// percentage or a trend.
import '../../models/records.dart';
import '../js.dart';
import 'dates.dart';
import 'format.dart';

/// Never counted as an impact: a "no impact" answer, not something it got in the way of.
const notImpacts = {'Nothing today'};

class DayCount {
  final String label;
  final int days;
  const DayCount(this.label, this.days);
  @override
  String toString() => 'DayCount($label, $days)';
}

class WeekCount {
  final String week;
  final int days;
  const WeekCount(this.week, this.days);
}

bool inRange(String date, String from, String to) =>
    date.compareTo(from) >= 0 && date.compareTo(to) <= 0;

bool _all(SymptomData _) => true;

/// Distinct dates in [from, to] with at least one note for which `has` is true.
int daysWith(
  Iterable<SymptomData> notes,
  String from,
  String to, [
  bool Function(SymptomData s) has = _all,
]) => notes
    .where((s) => inRange(s.date, from, to) && has(s))
    .map((s) => s.date)
    .toSet()
    .length;

/// "n of N days": days with the thing, out of the days in the range.
({int days, int total}) nOfN(
  Iterable<SymptomData> notes,
  String from,
  String to, [
  bool Function(SymptomData s) has = _all,
]) => (days: daysWith(notes, from, to, has), total: inclusiveDays(from, to));

/// Days with the thing per Monday-starting week, oldest first; weeks are clipped to [from, to].
List<WeekCount> weeklyDays(
  Iterable<SymptomData> notes,
  String from,
  String to, [
  bool Function(SymptomData s) has = _all,
]) {
  final weeks = <WeekCount>[];
  for (var wk = mondayOf(from); wk.compareTo(to) <= 0; wk = addDays(wk, 7)) {
    final a = wk.compareTo(from) < 0 ? from : wk;
    final end = addDays(wk, 6);
    weeks.add(
      WeekCount(wk, daysWith(notes, a, end.compareTo(to) > 0 ? to : end, has)),
    );
  }
  return weeks;
}

bool _keepAll(String _) => true;

/// Distinct days per impact chip (first-seen order, then most days first).
List<DayCount> impactDays(
  Iterable<SymptomData> notes, [
  bool Function(String item) keep = _keepAll,
]) {
  final days = <String, Set<String>>{};
  for (final s in notes) {
    for (final item in realImpacts(s)) {
      if (notImpacts.contains(item) || !keep(item)) continue;
      days.putIfAbsent(item, () => <String>{}).add(s.date);
    }
  }
  return stableSorted([
    for (final e in days.entries) DayCount(e.key, e.value.length),
  ], (a, b) => b.days - a.days);
}

/// Body-zone rows shown in the summary and in Patterns (same cap in both, so the numbers match).
const maxZoneRows = 3;

/// Distinct days per body zone the patient picked, most days first.
List<DayCount> zoneDays(Iterable<SymptomData> notes) {
  final days = <String, Set<String>>{};
  for (final s in notes) {
    for (final z in s.zones ?? const <String>[]) {
      days.putIfAbsent(z, () => <String>{}).add(s.date);
    }
  }
  // ties by name, so every screen lists them the same way
  return stableSorted(
    [for (final e in days.entries) DayCount(e.key, e.value.length)],
    (a, b) =>
        b.days != a.days ? b.days - a.days : localeCompare(a.label, b.label),
  );
}

/// Lowest and highest number given in the notes (null when no number was given). Not an average.
({num low, num high})? strengthRange(Iterable<SymptomData> notes) {
  final values = notes.map(peakOf).whereType<num>().toList();
  if (values.isEmpty) return null;
  return (
    low: values.reduce((a, b) => a < b ? a : b),
    high: values.reduce((a, b) => a > b ? a : b),
  );
}

/// Her own words that name an area she hasn't tagged (PM 2026-10-27: "tired" typed, Sleep and mood empty).
enum WordCue { tired, dizzy }

const wordCues = <WordCue, List<String>>{
  WordCue.tired: ['tired', 'worn out', 'exhausted', 'no energy', 'drained'],
  WordCue.dizzy: ['dizzy', 'lightheaded', 'light-headed', 'faint'],
};

final _negated = RegExp(
  r"\b(?:not|no|never|wasn['’]?t|isn['’]?t|didn['’]?t|don['’]?t|without)\s+(?:\w+\s+){0,2}$",
  caseSensitive: false,
);

final _cueRes = <WordCue, List<RegExp>>{
  for (final e in wordCues.entries)
    e.key: [
      for (final p in e.value)
        RegExp('\\b${p.replaceAll('-', '[- ]?')}\\b', caseSensitive: false),
    ],
};

/// Notes whose words contain one of the cue's phrases, not negated ("not tired" doesn't count). A count of her words,
/// never a tag: nothing is written to the record, and the screen shows it only as "appears in n notes".
({int notes, int total}) wordMentions(
  Iterable<SymptomData> notes,
  WordCue cue,
) {
  final worded = notes
      .where((s) => s.source != 'quick' && s.words.trim().isNotEmpty)
      .toList();
  bool hit(String text) => _cueRes[cue]!.any((re) {
    for (final m in re.allMatches(text)) {
      if (!_negated.hasMatch(text.substring(0, m.start))) return true;
    }
    return false;
  });
  return (
    notes: worded.where((s) => hit(s.words)).length,
    total: worded.length,
  );
}

/// Empty-area copy when her words mention it: 'Not tagged yet — “tired” appears in 5 of 16 notes'. '' when no mention.
String untaggedLine(Iterable<SymptomData> notes, WordCue cue) {
  final r = wordMentions(notes, cue);
  return r.notes > 0
      ? 'Not tagged yet — “${cue.name}” appears in ${r.notes} of ${r.total} ${r.total == 1 ? 'note' : 'notes'}'
      : '';
}
