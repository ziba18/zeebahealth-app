// When her next period might come (owner, 22 Dec 2026: "I want to be able to predict when my period might be
// coming"). This replaces the "no predictions" rule of 12 Dec 2026 for THIS ONE THING only.
//
// Rules that hold wherever it is shown:
//   - always a range, always called an estimate, drawn pale or outlined (solid = a day she logged);
//   - made from the gaps between periods she logged (at least two gaps, the last six). With fewer, it uses the
//     usual gap she gave in the first conversation, and says so; with neither, it gives no dates at all and says
//     how many more periods to log;
//   - never a fertile window, never ovulation, never "regular" or "irregular", and the line "don't use it to plan
//     or avoid pregnancy" is on the page that explains it.
import 'dart:math' as math;

import '../../models/records.dart';
import '../period/periods.dart';
import '../records/dates.dart';

enum NextPeriodFrom {
  /// From the gaps between periods she logged.
  logged,

  /// From the usual gap she told the app, and the last period she logged.
  told,
}

class NextPeriod {
  const NextPeriod({
    required this.lastStart,
    required this.today,
    this.from,
    this.earliest,
    this.latest,
    this.periods = 0,
    this.gaps = const [],
    this.bleeding = const [],
  });

  /// First day of her last logged period; null when she has logged none.
  final String? lastStart;
  final String today;

  /// Null: no estimate yet.
  final NextPeriodFrom? from;
  final String? earliest;
  final String? latest;

  /// Periods logged.
  final int periods;

  /// The gaps used, newest first (days from one start to the next).
  final List<int> gaps;

  /// The days of her last period she logged, for the strip.
  final List<String> bleeding;

  bool get hasEstimate => earliest != null && latest != null;

  /// Day 1 = the first day of her last period.
  int? get cycleDay =>
      lastStart == null ? null : diffDays(lastStart!, today) + 1;

  /// How many more periods to log before her own gaps are used.
  int get morePeriods => math.max(0, minGaps + 1 - periods);

  /// Days until the range opens (0 or less: it could be now).
  int get daysToEarliest => hasEstimate ? diffDays(today, earliest!) : 0;

  /// Today is past the whole range.
  bool get later => hasEstimate && today.compareTo(latest!) > 0;

  /// The week before the range opens: the days to look out for what she said comes before a period.
  String? get weekBeforeFrom => hasEstimate ? addDays(earliest!, -7) : null;
  String? get weekBeforeTo => hasEstimate ? addDays(earliest!, -1) : null;

  static const minGaps = 2;
  static const maxGaps = 6;

  /// A longer gap than this is far more likely months she did not log than one cycle: it is left out.
  static const longestGap = 120;
}

/// Her periods as the ESTIMATE reads them, newest first. The record itself is never changed, and every page that
/// shows her logged periods still shows exactly what she logged. Two slips would otherwise move the estimate by
/// weeks (a test on 26 Dec 2026: one forgotten day turned "14 to 18 Oct" into "any day now"):
///   - a day or two left out in the middle of a period does not start a new one;
///   - one single day of bleeding within [_tooSoon] days of a longer period is not a period of its own, unless it
///     is today or yesterday: that may be a period just beginning.
List<({String start, String end})> _periodsForEstimate(
  List<LoggedPeriod> periods,
  String today,
) {
  final joined = <({String start, String end})>[];
  for (final p in periods.reversed) {
    if (joined.isNotEmpty && diffDays(joined.last.end, p.start) <= 3) {
      joined.last = (start: joined.last.start, end: p.end);
    } else {
      joined.add((start: p.start, end: p.end));
    }
  }
  bool single(({String start, String end}) p) => p.start == p.end;
  bool near(int i, int j) =>
      j >= 0 &&
      j < joined.length &&
      !single(joined[j]) &&
      diffDays(joined[i].start, joined[j].start).abs() < _tooSoon;
  return [
    for (var i = joined.length - 1; i >= 0; i--)
      if (!single(joined[i]) ||
          diffDays(joined[i].start, today) <= 1 ||
          !(near(i, i - 1) || near(i, i + 1)))
        joined[i],
  ];
}

const _tooSoon = 21;

/// [usual] is her answer to "how long from one period to the next" (a [PathQ.cycle] choice), or null.
NextPeriod nextPeriodFrom(
  Iterable<Rec<PeriodDayData>> periodDays, {
  required String today,
  String? usual,
}) {
  final periods = _periodsForEstimate(
    loggedPeriods(periodDays.toList(), const []),
    today,
  );
  if (periods.isEmpty) return NextPeriod(lastStart: null, today: today);
  final last = periods.first;
  final gaps = [
    for (var i = 0; i + 1 < periods.length; i++)
      if (diffDays(periods[i + 1].start, periods[i].start) case final gap
          when gap <= NextPeriod.longestGap)
        gap,
  ].take(NextPeriod.maxGaps).toList();
  final days = {for (final r in periodDays) r.data.date};
  final bleeding = [
    for (var i = 0; i <= diffDays(last.start, last.end); i++)
      if (days.contains(addDays(last.start, i))) addDays(last.start, i),
  ];

  int? low, high;
  NextPeriodFrom? from;
  if (gaps.length >= NextPeriod.minGaps) {
    from = NextPeriodFrom.logged;
    low = gaps.reduce(math.min);
    high = gaps.reduce(math.max);
    // Even gaps still give a range: at least two days either side of the middle.
    while (high! - low! < 4) {
      low = low - 1;
      if (high - low < 4) high = high + 1;
    }
  } else if (usual == '3_4' || usual == '4_5') {
    from = NextPeriodFrom.told;
    low = usual == '3_4' ? 21 : 28;
    high = usual == '3_4' ? 28 : 35;
  }
  return NextPeriod(
    lastStart: last.start,
    today: today,
    from: from,
    earliest: low == null ? null : addDays(last.start, low),
    latest: high == null ? null : addDays(last.start, high),
    periods: periods.length,
    gaps: gaps,
    bleeding: bleeding,
  );
}
