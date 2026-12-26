// Her daily answers as the report prints them (owner, 22 Dec 2026: they go in the doctor's report): for each thing
// she tracks, how many days she gave each answer, and the days beside her periods. Counts of her own answers only,
// like the rest of the report: no average, no cause, no percentage. The report is made on the phone, so nothing here
// is sent to the server.
import '../../models/records.dart';
import '../records/counts.dart';
import 'medicines_taken.dart';
import 'path_patterns.dart';
import 'path_plan.dart';

/// One thing she tracks, with the words of its four answers (0 to 3) and her answers by date.
class DailyTrack {
  const DailyTrack({
    required this.id,
    required this.name,
    required this.answers,
    required this.days,
  });
  final String id;
  final String name;
  final List<String> answers;
  final Map<String, int> days;

  /// Mood is private in the report: it has the Mood section's own switch, off unless she turns it on.
  bool get isMood => id == DayTrack.mood.name;

  /// Her answers inside a time span.
  Map<String, int> within(String from, String to) => {
    for (final e in days.entries)
      if (inRange(e.key, from, to)) e.key: e.value,
  };
}

class DailyRow {
  const DailyRow({
    required this.name,
    required this.days,
    required this.counts,
    required this.beforePeriod,
  });
  final String name;

  /// Days she answered.
  final int days;

  /// "Worn out: 11 days · Tired: 13 days", the strongest answer first, never a zero.
  final String counts;

  /// "“Tired” or “Worn out” on 14 of 14 days in the week before a period, and on 10 of 43 other days." '' when
  /// there are too few days to set side by side.
  final String beforePeriod;
}

String _days(int n) => n == 1 ? '1 day' : '$n days';

/// How many days she gave each answer, the strongest first, without zeros.
List<({String answer, int days})> dailyCounts(
  DailyTrack t,
  String from,
  String to,
) {
  final given = t.within(from, to).values.toList();
  return [
    for (var level = t.answers.length - 1; level >= 0; level--)
      if (given.contains(level))
        (
          answer: t.answers[level],
          days: given.where((v) => v == level).length,
        ),
  ];
}

/// One row for each thing with an answer in the time span, in her own order. Mood is left out (see [DailyTrack]).
List<DailyRow> dailyRows(
  List<DailyTrack> tracks,
  String from,
  String to,
  Iterable<Rec<PeriodDayData>> periodDays,
) {
  final rows = <DailyRow>[];
  for (final t in tracks) {
    if (t.isMood) continue;
    final given = t.within(from, to);
    if (given.isEmpty) continue;
    // A medicine is ticked or not: there is no "strong" answer to set beside her periods.
    final pattern = isMedicineTrack(t.id)
        ? null
        : buildPathPatterns(
      hasPeriods: periodDays.isNotEmpty,
      tracks: [t.id],
      withPain: false,
      checks: {
        for (final e in given.entries) e.key: {t.id: e.value},
      },
      symptoms: const [],
      periodDays: periodDays,
    ).where((p) => p.kind == PatternKind.beforePeriod && p.ready).firstOrNull;
    final strong = t.answers
        .skip(highFrom(t.id))
        .map((a) => '“$a”')
        .join(' or ');
    rows.add(
      DailyRow(
        name: t.name,
        days: given.length,
        counts: [
          for (final c in dailyCounts(t, from, to))
            '${c.answer}: ${_days(c.days)}',
        ].join(' · '),
        beforePeriod: pattern == null
            ? ''
            : '$strong on ${pattern.inHigh} of ${_days(pattern.inDays)} in the week before a period, and on ${pattern.otherHigh} of ${pattern.otherDays} other ${pattern.otherDays == 1 ? 'day' : 'days'}.',
      ),
    );
  }
  return rows;
}
