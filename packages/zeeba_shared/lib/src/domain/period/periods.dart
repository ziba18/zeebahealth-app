// Port of rn_legacy/components/zeeba/period/periods.ts.
// The period tracker's arithmetic. Everything here is counting on days she logged herself:
// no averages, no predictions, nothing about what is "normal".
import '../../models/records.dart';
import '../records/dates.dart';
import '../records/format.dart';
import '../timeline/feed.dart' show bleedingRuns;

class LoggedPeriod {
  final String start;
  final String end;

  /// Logged days in the run.
  final int days;

  /// Flow words as she entered them, in the order they first appear.
  final String flows;

  /// Days from the start of the period before to the start of this one (null for the oldest).
  final int? gap;

  /// Highest pain number she gave on any of these days.
  final num? worstPain;
  const LoggedPeriod({
    required this.start,
    required this.end,
    required this.days,
    required this.flows,
    this.gap,
    this.worstPain,
  });
}

/// Her periods, newest first: each run of consecutive logged days that has at least one day of
/// bleeding. A run of spotting alone is not counted as a period (the same rule as the Evidence list).
List<LoggedPeriod> loggedPeriods(
  List<Rec<PeriodDayData>> days,
  List<Rec<SymptomData>> symptoms,
) {
  final runs = bleedingRuns(days)
      .where((run) => run.any((d) => bleedingStatus(d.data) != 'spotting'))
      .toList();
  final out = <LoggedPeriod>[];
  for (var i = 0; i < runs.length; i++) {
    final run = runs[i];
    final start = run.first.data.date;
    final end = run.last.data.date;
    final flows = <String>[];
    for (final d in run) {
      final f = d.data.flow;
      if (f != null && f.isNotEmpty && f != 'None' && !flows.contains(f)) {
        flows.add(f);
      }
    }
    final pains = symptoms
        .where(
          (s) =>
              s.data.date.compareTo(start) >= 0 &&
              s.data.date.compareTo(end) <= 0,
        )
        .map((s) => worstOf(s.data))
        .whereType<num>()
        .toList();
    out.add(
      LoggedPeriod(
        start: start,
        end: end,
        days: run.length,
        flows: flows.join(', '),
        gap: i > 0 ? diffDays(runs[i - 1].first.data.date, start) : null,
        worstPain: pains.isEmpty ? null : pains.reduce((a, b) => a > b ? a : b),
      ),
    );
  }
  return out.reversed.toList();
}

/// "5 days" or "4 to 7 days": the shortest and longest of her own numbers. '' when there are none.
String spanText(List<int> values) {
  if (values.isEmpty) return '';
  final lo = values.reduce((a, b) => a < b ? a : b);
  final hi = values.reduce((a, b) => a > b ? a : b);
  return lo == hi ? '$lo ${lo == 1 ? 'day' : 'days'}' : '$lo to $hi days';
}

class PeriodEdit {
  /// Days to create or update.
  final List<PeriodDayData> save;

  /// Dates whose record is removed.
  final List<String> remove;
  const PeriodEdit({required this.save, required this.remove});
}

/// Turns "these dates should be marked" into the records to write. A day she adds by tapping gets
/// "started" when it opens a run and "still going" otherwise; nothing is ever marked "ended" for
/// her. Days already on her record keep their flow and note. Their status is only corrected where
/// her change made it untrue (a "started" that is no longer the first day of its run).
PeriodEdit planPeriodEdit(
  List<Rec<PeriodDayData>> existing,
  Set<String> wanted,
) {
  final byDate = <String, PeriodDayData>{
    for (final r in existing) r.data.date: r.data,
  };
  final added = wanted.where((d) => !byDate.containsKey(d)).toList();
  final remove = byDate.keys.where((d) => !wanted.contains(d)).toList();
  if (added.isEmpty && remove.isEmpty) {
    return const PeriodEdit(save: [], remove: []);
  }

  final dates = wanted.toList()..sort();
  final runs = <List<String>>[];
  for (final d in dates) {
    if (runs.isNotEmpty && addDays(runs.last.last, 1) == d) {
      runs.last.add(d);
    } else {
      runs.add([d]);
    }
  }
  bool touched(List<String> run) =>
      run.any(added.contains) ||
      remove.contains(addDays(run.first, -1)) ||
      remove.contains(addDays(run.last, 1));

  final save = <PeriodDayData>[];
  for (final run in runs) {
    if (!touched(run)) continue;
    BleedingStatus? statusOf(String d) {
      final e = byDate[d];
      return e != null ? bleedingStatus(e) : null;
    }

    final first = run.indexWhere((d) => statusOf(d) != 'spotting');
    for (var i = 0; i < run.length; i++) {
      final d = run[i];
      final old = byDate[d];
      final was = statusOf(d);
      if (was == 'spotting') continue;
      var status = was ?? 'ongoing';
      if (i == first) {
        if (status != 'ended') status = 'started';
      } else if (status == 'started') {
        status = 'ongoing';
      }
      if (status == 'ended' && i < run.length - 1) {
        status = i == first ? 'started' : 'ongoing';
      }
      if (old != null && status == was) continue;
      final base = old?.copy() ?? PeriodDayData(date: d, note: '');
      save.add(
        base
          ..date = d
          ..status = status
          ..isStart = status == 'started'
          ..isEnd = status == 'ended',
      );
    }
  }
  return PeriodEdit(save: save, remove: remove);
}

/// What she says about ONE day on the log page: nothing, spotting, or bleeding.
enum DayBleed { none, spotting, bleeding }

/// What her record holds for a day now.
DayBleed dayBleedOf(PeriodDayData? d) => d == null
    ? DayBleed.none
    : bleedingStatus(d) == 'spotting'
    ? DayBleed.spotting
    : DayBleed.bleeding;

/// How heavy she said a day was, or null when she did not say ('None' and '' are "not said"; spotting has no
/// flow).
String? dayFlowOf(PeriodDayData? d) {
  if (d == null || bleedingStatus(d) == 'spotting') return null;
  final f = d.flow;
  return f == null || f.isEmpty || f == 'None' ? null : f;
}

/// The days from [since] up to the day before [date] with no bleeding on her record yet.
List<String> bleedingDaysToFill(
  Iterable<Rec<PeriodDayData>> existing,
  String since,
  String date,
) {
  final logged = {
    for (final r in existing)
      if (dayBleedOf(r.data) != DayBleed.none) r.data.date,
  };
  return [
    for (var d = since; d.compareTo(date) < 0; d = addDays(d, 1))
      if (!logged.contains(d)) d,
  ];
}

/// [planBleedingDay] for [date], and for every day since [since] that is not on her record: those are bleeding with
/// how heavy not said, because she was not asked. Days she logged before keep what she said about them.
PeriodEdit planBleedingSince(
  List<Rec<PeriodDayData>> existing,
  String since,
  String date,
  DayBleed want, {
  String? flow,
}) {
  final now = {for (final r in existing.reversed) r.data.date: r};
  final save = <String, PeriodDayData>{};
  void step(String day, DayBleed what, String? heavy) {
    final plan = planBleedingDay(now.values.toList(), day, what, flow: heavy);
    for (final d in plan.save) {
      save[d.date] = d;
      final old = now[d.date];
      now[d.date] = Rec(
        id: old?.id ?? 'new-${d.date}',
        data: d,
        createdAt: old?.createdAt ?? '',
      );
    }
  }

  for (final d in bleedingDaysToFill(existing, since, date)) {
    step(d, DayBleed.bleeding, null);
  }
  step(date, want, flow);
  final days = save.keys.toList()..sort();
  return PeriodEdit(save: [for (final d in days) save[d]!], remove: const []);
}

/// Turns "this day is: nothing, spotting, or bleeding (this heavy)" into the records to write. She is never
/// asked whether her period started or is still going: as in [planPeriodEdit], the first bleeding day of a run
/// of logged days is "started" and the ones after it "still going", and nothing is ever marked "ended" for her.
/// A day already on her record keeps its note. The days beside it are only corrected where her change made
/// their status untrue (the day after a new first day is no longer "started").
PeriodEdit planBleedingDay(
  List<Rec<PeriodDayData>> existing,
  String date,
  DayBleed want, {
  String? flow,
}) {
  final after = <String, PeriodDayData>{};
  for (final r in existing) {
    // A day logged twice keeps its first record, as everywhere else.
    after.putIfAbsent(r.data.date, () => r.data.copy());
  }
  final old = after[date];
  final was = dayBleedOf(old);
  final wantFlow = want == DayBleed.bleeding && flow != null && flow.isNotEmpty
      ? flow
      : null;
  if (want == was &&
      (want != DayBleed.bleeding || dayFlowOf(old) == wantFlow)) {
    return const PeriodEdit(save: [], remove: []);
  }

  final changed = <String>{};
  if (want == DayBleed.none) {
    after.remove(date);
  } else {
    final day = old ?? PeriodDayData(date: date, note: '');
    if (want == DayBleed.spotting) {
      day
        ..status = 'spotting'
        ..isStart = false
        ..isEnd = false
        ..flow = null;
    } else {
      // A day that was already a bleeding day keeps its status. A new one is "still going" until the pass
      // below finds that it opens its run.
      if (was != DayBleed.bleeding) {
        day
          ..status = 'ongoing'
          ..isStart = false
          ..isEnd = false;
      }
      day.flow = wantFlow;
    }
    after[date] = day;
    changed.add(date);
  }

  // Re-read "started" / "still going" in the run (or the two runs) beside the day she changed.
  final dates = after.keys.toList()..sort();
  final near = {addDays(date, -1), date, addDays(date, 1)};
  var run = <String>[];
  void settle() {
    if (run.isEmpty || !run.any(near.contains)) return;
    final first = run.indexWhere(
      (d) => bleedingStatus(after[d]!) != 'spotting',
    );
    for (var i = 0; i < run.length; i++) {
      final day = after[run[i]]!;
      final now = bleedingStatus(day);
      if (now == 'spotting') continue;
      var status = now;
      if (i == first) {
        if (status != 'ended') status = 'started';
      } else if (status == 'started') {
        status = 'ongoing';
      }
      if (status == 'ended' && i < run.length - 1) {
        status = i == first ? 'started' : 'ongoing';
      }
      if (status == now) continue;
      day
        ..status = status
        ..isStart = status == 'started'
        ..isEnd = status == 'ended';
      changed.add(run[i]);
    }
  }

  for (final d in dates) {
    if (run.isNotEmpty && addDays(run.last, 1) != d) {
      settle();
      run = <String>[];
    }
    run.add(d);
  }
  settle();

  return PeriodEdit(
    save: [
      for (final d in dates)
        if (changed.contains(d)) after[d]!,
    ],
    remove: want == DayBleed.none ? [date] : const <String>[],
  );
}

/// One cycle as she logged it: from the first day of a period to the day before the next one started, or to
/// today for the one she is in. Day 1 is the day the period started. Only days that have happened, and only
/// what she entered on them: nothing is filled in, averaged or expected.
class LoggedCycle {
  final LoggedPeriod period;

  /// Days in this cycle so far (the last one ends today; it is not a finished length).
  final int length;

  /// The cycle she is in now: no later period has been logged.
  final bool current;

  /// Day of the cycle → spotting only (true) or bleeding (false). Days without an entry are absent.
  final Map<int, bool> bleeding;

  /// Day of the cycle → the highest pain number she gave that day (0 is her saying "no pain").
  final Map<int, num> pain;

  const LoggedCycle({
    required this.period,
    required this.length,
    required this.current,
    required this.bleeding,
    required this.pain,
  });

  String get start => period.start;

  /// The last day of the cycle (today for the current one).
  String get end => addDays(period.start, length - 1);
}

/// Her cycles, newest first, one for each of [periods] (newest first, from [loggedPeriods]) that began by
/// [today].
List<LoggedCycle> loggedCycles(
  List<LoggedPeriod> periods,
  List<Rec<PeriodDayData>> days,
  List<Rec<SymptomData>> symptoms,
  String today,
) {
  final past = periods.where((p) => p.start.compareTo(today) <= 0).toList();
  final painOn = <String, num>{};
  for (final s in symptoms) {
    final v = peakOf(s.data);
    if (v == null || s.data.date.isEmpty) continue;
    final had = painOn[s.data.date];
    if (had == null || v > had) painOn[s.data.date] = v;
  }
  return [
    for (var i = 0; i < past.length; i++)
      () {
        final start = past[i].start;
        final length = i == 0
            ? diffDays(start, today) + 1
            : diffDays(start, past[i - 1].start);
        int? dayOf(String date) {
          final d = diffDays(start, date) + 1;
          return d >= 1 && d <= length ? d : null;
        }

        final bleeding = <int, bool>{};
        for (final r in days) {
          if (r.data.date.isEmpty) continue;
          final spotting = bleedingStatus(r.data) == 'spotting';
          if (!spotting && r.data.flow == 'None') {
            continue; // "no bleeding today"
          }
          final d = dayOf(r.data.date);
          if (d != null) bleeding[d] = spotting;
        }
        final pain = <int, num>{};
        painOn.forEach((date, v) {
          final d = dayOf(date);
          if (d != null) pain[d] = v;
        });
        return LoggedCycle(
          period: past[i],
          length: length,
          current: i == 0,
          bleeding: bleeding,
          pain: pain,
        );
      }(),
  ];
}
