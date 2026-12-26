// "Your year" (26 Dec 2026): twelve months, a dot a day. Pure Dart; each dot is one of her own entries, a day with
// nothing logged stays empty, and nothing is averaged.
import '../../models/records.dart';
import '../period/day_log.dart';
import 'dates.dart';
import 'format.dart';

class YearMonth {
  const YearMonth({
    required this.year,
    required this.month0,
    required this.days,
    required this.pain,
    required this.bleeding,
  });
  final int year;

  /// 0 = January.
  final int month0;

  /// Days in the month.
  final int days;

  /// Day of the month → the highest pain number given.
  final Map<int, num> pain;

  /// Days of the month with bleeding (true) or spotting (false).
  final Map<int, bool> bleeding;

  /// Days with a pain number of 1 or more (a 0 is her saying "no pain").
  int get painDays => pain.values.where((n) => n > 0).length;
}

class YearDots {
  const YearDots(this.months);

  /// Twelve, oldest first; the last holds today.
  final List<YearMonth> months;

  int get painDays => months.fold(0, (n, m) => n + m.painDays);
  int get bleedingDays => months.fold(0, (n, m) => n + m.bleeding.length);
  bool get empty => months.every((m) => m.pain.isEmpty && m.bleeding.isEmpty);
}

YearDots buildYearDots(
  Iterable<SymptomData> symptoms,
  Iterable<PeriodDayData> periodDays,
  String today,
) {
  final now = parseKey(today);
  final pain = <String, num>{};
  for (final s in symptoms) {
    final n = worstOf(s);
    if (n != null && s.date.compareTo(today) <= 0 && n > (pain[s.date] ?? -1)) {
      pain[s.date] = n;
    }
  }
  final bleed = {
    for (final d in periodDays)
      if (d.date.compareTo(today) <= 0 && dayBleedOf(d) != DayBleed.none)
        d.date: dayBleedOf(d) == DayBleed.bleeding,
  };
  Map<int, V> within<V>(Map<String, V> all, String prefix) => {
    for (final e in all.entries)
      if (e.key.startsWith(prefix)) parseKey(e.key).d: e.value,
  };
  final months = <YearMonth>[];
  for (var back = 11; back >= 0; back--) {
    final i = now.y * 12 + now.m0 - back;
    final y = i ~/ 12, m0 = i % 12;
    final prefix = toKey(y, m0, 1).substring(0, 8);
    months.add(
      YearMonth(
        year: y,
        month0: m0,
        days: DateTime.utc(y, m0 + 2, 0).day,
        pain: within(pain, prefix),
        bleeding: within(bleed, prefix),
      ),
    );
  }
  return YearDots(months);
}
