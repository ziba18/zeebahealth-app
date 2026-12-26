// The numbers behind the dashboards the owner approved on 14 Dec 2026 (design/dashboards/dashboards.py,
// `metrics()`): the last 12 weeks beside the 12 weeks before, and the last 7 days beside the 7 before.
// Pure Dart. Every number is a count of what she entered, or a pain number exactly as she entered it. Nothing
// is predicted, scored, averaged or turned into a percentage.
//
// A "pain entry" here is a note with a pain number of 1 or more (a 0 is her saying "no pain"). A day's pain
// number is the highest she gave that day.
import '../../models/records.dart';
import 'counts.dart';
import 'dates.dart';
import 'format.dart';

/// The three strengths the ring and the legends use: pain 1 to 3, 4 to 6, 7 to 10.
const dashBandRanges = [(1, 3), (4, 6), (7, 10)];

/// Which of [dashBandRanges] a pain number of 1 or more falls in.
int dashBand(num v) => v >= 7
    ? 2
    : v >= 4
    ? 1
    : 0;

/// Counts over one stretch of days ([from] to [to], both included).
class DashSpan {
  final String from;
  final String to;

  /// Days with a pain entry.
  final int painDays;

  /// Days whose highest pain number was 7 or more.
  final int highDays;

  /// Days with bleeding or spotting logged.
  final int bleedDays;

  /// Days with a pain entry that she said got in the way of something.
  final int stoppedDays;

  /// Pain days by strength (index = [dashBand]); adds up to [painDays].
  final List<int> bands;

  /// Pain entries naming each body area.
  final Map<String, int> zones;

  /// Pain entries naming each thing it got in the way of.
  final Map<String, int> impacts;

  /// The highest pain number entered (null = none).
  final num? highest;

  const DashSpan({
    required this.from,
    required this.to,
    this.painDays = 0,
    this.highDays = 0,
    this.bleedDays = 0,
    this.stoppedDays = 0,
    this.bands = const [0, 0, 0],
    this.zones = const {},
    this.impacts = const {},
    this.highest,
  });
}

/// The highest pain number of each day, for the last 7 days and the 7 before. A day with no number is null:
/// the line is broken there, never joined up or drawn as 0.
class DashWeek {
  /// The last 7 days, oldest first (date keys).
  final List<String> dates;
  final List<num?> now;
  final List<num?> before;
  const DashWeek({
    required this.dates,
    required this.now,
    required this.before,
  });

  static num? _top(List<num?> v) =>
      v.whereType<num>().fold<num?>(null, (a, b) => a == null || b > a ? b : a);

  /// The highest number in the last 7 days (null = none entered).
  num? get highest => _top(now);

  /// The highest number in the 7 days before (null = none entered).
  num? get highestBefore => _top(before);
  bool get hasNow => now.any((v) => v != null);
  bool get hasBefore => before.any((v) => v != null);
}

/// One row of a comparison: a name and its count in the last 12 weeks and in the 12 before.
class DashRow {
  final String label;
  final int now;
  final int before;
  const DashRow(this.label, this.now, this.before);
  @override
  String toString() => 'DashRow($label, $now, $before)';
}

class Dashboards {
  final DashSpan last12;
  final DashSpan prev12;
  final DashWeek week;

  /// Her record began on or before the first day of "the 12 weeks before", so that stretch is a real count.
  /// When it began later, that side is left out: weeks she was not yet recording are not shown as 0, and no
  /// change is worked out from them.
  final bool coversBefore;

  /// Body areas by pain entries, most named first (both stretches together), six at most.
  final List<DashRow> zoneRows;

  /// What pain got in the way of, by entries, most named in the last 12 weeks first, four at most.
  final List<DashRow> impactRows;

  const Dashboards({
    required this.last12,
    required this.prev12,
    required this.week,
    required this.coversBefore,
    this.zoneRows = const [],
    this.impactRows = const [],
  });

  /// Nothing to draw in the 12-week block: no pain entry in the last 12 weeks, and no bleeding to set beside the 12
  /// weeks before. Bleeding alone, with nothing before it, is one solid block that says less than "Your year" under it.
  bool get empty =>
      last12.painDays == 0 && (last12.bleedDays == 0 || !coversBefore);
}

DashSpan _span(
  String from,
  String to,
  Map<String, num> painByDay,
  Iterable<SymptomData> painNotes,
  Set<String> bleedDates,
) {
  final bands = [0, 0, 0];
  var high = 0;
  num? top;
  var painDays = 0;
  painByDay.forEach((date, v) {
    if (!inRange(date, from, to)) return;
    painDays++;
    bands[dashBand(v)]++;
    if (v >= 7) high++;
    if (top == null || v > top!) top = v;
  });
  final stopped = <String>{};
  final zones = <String, int>{};
  final impacts = <String, int>{};
  for (final s in painNotes) {
    if (!inRange(s.date, from, to)) continue;
    if (gotInTheWay(s)) stopped.add(s.date);
    for (final z in (s.zones ?? const <String>[]).toSet()) {
      zones[z] = (zones[z] ?? 0) + 1;
    }
    for (final i in realImpacts(s).toSet()) {
      if (notImpacts.contains(i)) continue;
      impacts[i] = (impacts[i] ?? 0) + 1;
    }
  }
  return DashSpan(
    from: from,
    to: to,
    painDays: painDays,
    highDays: high,
    bleedDays: bleedDates.where((d) => inRange(d, from, to)).length,
    stoppedDays: stopped.length,
    bands: bands,
    zones: zones,
    impacts: impacts,
    highest: top,
  );
}

List<DashRow> _rows(
  Map<String, int> now,
  Map<String, int> before,
  int max, {
  required bool byNow,
}) {
  final names = {...now.keys, ...before.keys}.toList();
  int n(String k) => now[k] ?? 0;
  int b(String k) => before[k] ?? 0;
  names.sort((x, y) {
    final first = byNow ? n(y) - n(x) : (n(y) + b(y)) - (n(x) + b(x));
    if (first != 0) return first;
    final second = (n(y) + b(y)) - (n(x) + b(x));
    return second != 0 ? second : x.compareTo(y);
  });
  return [for (final k in names.take(max)) DashRow(k, n(k), b(k))];
}

/// Everything the dashboards show, counted from her notes and bleeding days as at [today].
Dashboards buildDashboards(
  Iterable<SymptomData> notes,
  Iterable<PeriodDayData> periodDays,
  String today,
) {
  final painNotes = <SymptomData>[];
  final painByDay = <String, num>{};
  var first = '';
  void seen(String date) {
    if (date.isEmpty) return;
    if (first.isEmpty || date.compareTo(first) < 0) first = date;
  }

  for (final s in notes) {
    seen(s.date);
    final v = peakOf(s);
    if (v == null || v < 1 || s.date.isEmpty) continue;
    painNotes.add(s);
    final had = painByDay[s.date];
    if (had == null || v > had) painByDay[s.date] = v;
  }
  final bleedDates = <String>{};
  for (final d in periodDays) {
    seen(d.date);
    if (d.date.isNotEmpty) bleedDates.add(d.date);
  }

  final from12 = addDays(today, -83);
  final last12 = _span(from12, today, painByDay, painNotes, bleedDates);
  final fromBefore = addDays(from12, -84);
  final prev12 = _span(
    fromBefore,
    addDays(from12, -1),
    painByDay,
    painNotes,
    bleedDates,
  );
  final dates = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
  return Dashboards(
    last12: last12,
    prev12: prev12,
    week: DashWeek(
      dates: dates,
      now: [for (final d in dates) painByDay[d]],
      before: [for (final d in dates) painByDay[addDays(d, -7)]],
    ),
    coversBefore: first.isNotEmpty && first.compareTo(fromBefore) <= 0,
    zoneRows: _rows(last12.zones, prev12.zones, 6, byNow: false),
    impactRows: _rows(last12.impacts, prev12.impacts, 4, byNow: true),
  );
}

// ---- "My record" (the second dashboard): the last six months, month by month -----------------------------

/// Days with pain in one calendar month, by strength (index = [dashBand]).
class DashMonth {
  /// "2026-09".
  final String month;
  final List<int> bands;

  /// The month [today] falls in: it is not finished, so its column is drawn paler. Nothing is predicted.
  final bool inProgress;
  const DashMonth(this.month, this.bands, {this.inProgress = false});
  int get total => bands[0] + bands[1] + bands[2];
}

class DashRecord {
  /// The first day with anything on her record ('' = nothing yet).
  final String first;

  /// From [first] to today, both included (0 = nothing yet).
  final int daysOnRecord;

  /// The highest pain number she ever entered, and on how many days she entered it.
  final num? highest;
  final int highestDays;

  /// This month and the five before it, oldest first. A month with no pain day has no column.
  final List<DashMonth> months;

  /// Days with pain in those six months, and how many of them she said got in the way of something.
  final int painDays;
  final int stoppedDays;

  const DashRecord({
    this.first = '',
    this.daysOnRecord = 0,
    this.highest,
    this.highestDays = 0,
    this.months = const [],
    this.painDays = 0,
    this.stoppedDays = 0,
  });
}

/// The numbers of the "My record" dashboard, counted from her notes and bleeding days as at [today].
DashRecord buildDashRecord(
  Iterable<SymptomData> notes,
  Iterable<PeriodDayData> periodDays,
  String today,
) {
  var first = '';
  void seen(String date) {
    if (date.isEmpty || date.compareTo(today) > 0) return;
    if (first.isEmpty || date.compareTo(first) < 0) first = date;
  }

  final painByDay = <String, num>{};
  final stopped = <String>{};
  for (final s in notes) {
    seen(s.date);
    final v = peakOf(s);
    if (v == null || v < 1 || s.date.isEmpty) continue;
    final had = painByDay[s.date];
    if (had == null || v > had) painByDay[s.date] = v;
    if (gotInTheWay(s)) stopped.add(s.date);
  }
  for (final d in periodDays) {
    seen(d.date);
  }

  num? top;
  var topDays = 0;
  painByDay.forEach((_, v) {
    if (top == null || v > top!) {
      top = v;
      topDays = 1;
    } else if (v == top) {
      topDays++;
    }
  });

  final p = parseKey(today);
  final start = p.y * 12 + p.m0 - 5;
  final from =
      '${start ~/ 12}-${(start % 12 + 1).toString().padLeft(2, '0')}-01';
  final thisMonth = today.substring(0, 7);
  final byMonth = <String, List<int>>{};
  var painDays = 0, stoppedDays = 0;
  painByDay.forEach((date, v) {
    if (!inRange(date, from, today)) return;
    painDays++;
    if (stopped.contains(date)) stoppedDays++;
    byMonth.putIfAbsent(date.substring(0, 7), () => [0, 0, 0])[dashBand(v)]++;
  });
  final keys = byMonth.keys.toList()..sort();
  return DashRecord(
    first: first,
    daysOnRecord: first.isEmpty ? 0 : inclusiveDays(first, today),
    highest: top,
    highestDays: topDays,
    months: [
      for (final k in keys)
        DashMonth(k, byMonth[k]!, inProgress: k == thisMonth),
    ],
    painDays: painDays,
    stoppedDays: stoppedDays,
  );
}
