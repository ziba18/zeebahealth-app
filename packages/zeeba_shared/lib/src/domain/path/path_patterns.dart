// The patterns she asked to see: counts of her own days, one group beside another. "Tired on 11 of 14 days in the
// week before a period, and on 5 of 38 other days." Never a cause, never a score, never a percentage: she can check
// every number against her own list.
import '../../models/records.dart';
import '../period/periods.dart';
import '../records/dates.dart';
import '../records/format.dart';
import 'path_plan.dart';

/// Her daily answers: date → tracker id → 0 to 3.
typedef DayChecks = Map<String, Map<String, int>>;

enum PatternKind {
  /// The seven days before a period she logged, beside her other days.
  beforePeriod,

  /// Days with three or more coffees, teas or energy drinks, beside her other days.
  withDrinks,

  /// Long working days, beside her other days.
  withHours,
}

class PathPattern {
  const PathPattern({
    required this.kind,
    required this.subject,
    required this.inHigh,
    required this.inDays,
    required this.otherHigh,
    required this.otherDays,
  });
  final PatternKind kind;

  /// What is counted: a tracker id, or [painSubject].
  final String subject;

  /// Days with it / days answered, inside the group (the week before; days with many coffees).
  final int inHigh;
  final int inDays;

  /// The same on the other days.
  final int otherHigh;
  final int otherDays;

  /// Too few days to compare: the page says how many more, and draws no bars.
  static const enough = 3;
  bool get ready => inDays >= enough && otherDays >= enough;

  double get inShare => inDays == 0 ? 0 : inHigh / inDays;
  double get otherShare => otherDays == 0 ? 0 : otherHigh / otherDays;
}

/// From this pain number on, a day counts as "a day with pain" in these patterns.
const painDayFrom = 5;

/// [tracks] is what she tracks now (it starts as [PathPlan.tracks] and is then hers to change).
List<PathPattern> buildPathPatterns({
  required bool hasPeriods,
  required List<String> tracks,
  required bool withPain,
  required DayChecks checks,
  required Iterable<Rec<SymptomData>> symptoms,
  required Iterable<Rec<PeriodDayData>> periodDays,
}) {
  final starts = [
    for (final p in loggedPeriods(periodDays.toList(), const [])) p.start,
  ];

  // Highest pain number of each day she gave one.
  final pain = <String, num>{};
  for (final r in symptoms) {
    final n = worstOf(r.data) ?? typicalOf(r.data);
    if (n == null) continue;
    final was = pain[r.data.date];
    if (was == null || n > was) pain[r.data.date] = n;
  }

  /// date → it was a day with it; only days she answered.
  Map<String, bool> daysOf(String id) => id == painSubject
      ? {for (final e in pain.entries) e.key: e.value >= painDayFrom}
      : {
          for (final e in checks.entries)
            if (e.value[id] != null) e.key: e.value[id]! >= highFrom(id),
        };

  PathPattern count(
    PatternKind kind,
    String subject,
    Map<String, bool> days,
    bool? Function(String date) inside,
  ) {
    var a = 0, b = 0, c = 0, d = 0;
    days.forEach((date, high) {
      final i = inside(date);
      if (i == null) return;
      if (i) {
        b++;
        if (high) a++;
      } else {
        d++;
        if (high) c++;
      }
    });
    return PathPattern(
      kind: kind,
      subject: subject,
      inHigh: a,
      inDays: b,
      otherHigh: c,
      otherDays: d,
    );
  }

  /// Null = cannot be told yet: two weeks or more into the cycle she is in now, the week before the next
  /// period may already have begun.
  bool? weekBefore(String date) {
    for (final s in starts) {
      final n = diffDays(date, s);
      if (n >= 1 && n <= 7) return true;
    }
    if (starts.isNotEmpty && diffDays(starts.first, date) >= 14) return null;
    return false;
  }

  bool? Function(String) highOn(DayTrack t) => (date) {
    final v = checks[date]?[t.name];
    return v == null ? null : v >= highFrom(t.name);
  };

  final drinks = tracks.contains(DayTrack.drinks.name);
  final hours = tracks.contains(DayTrack.hours.name);
  // How she feels, not what her day was like: those two are what the feelings are set beside.
  final felt = [
    for (final id in tracks)
      if (id != DayTrack.drinks.name && id != DayTrack.hours.name) id,
    if (withPain) painSubject,
  ];
  if (felt.isEmpty) return const [];
  final first = felt.contains(DayTrack.tired.name)
      ? DayTrack.tired.name
      : felt.first;
  return [
    if (hasPeriods)
      for (final id in felt)
        count(PatternKind.beforePeriod, id, daysOf(id), weekBefore),
    if (drinks)
      count(
        PatternKind.withDrinks,
        first,
        daysOf(first),
        highOn(DayTrack.drinks),
      ),
    if (hours)
      count(
        PatternKind.withHours,
        first,
        daysOf(first),
        highOn(DayTrack.hours),
      ),
  ];
}
