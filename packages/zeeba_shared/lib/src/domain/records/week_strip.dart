// The last seven days as Today's strip shows them (26 Dec 2026): for each day, her highest pain number, whether she
// logged bleeding, and whether there is anything at all. Pure Dart, her own entries only.
import '../../models/records.dart';
import '../period/day_log.dart';
import 'dates.dart';
import 'format.dart';

class StripDay {
  const StripDay({
    required this.date,
    this.pain,
    this.bleed = DayBleed.none,
    this.note = false,
    this.answered = false,
  });
  final String date;

  /// The highest pain number she gave that day; null when she gave none.
  final num? pain;
  final DayBleed bleed;

  /// There is an entry, with or without a number.
  final bool note;

  /// She gave daily answers (or ticked a medicine).
  final bool answered;

  bool get empty => !note && !answered && bleed == DayBleed.none;
}

/// Seven days, oldest first, [today] last.
List<StripDay> buildWeekStrip({
  required Iterable<Rec<SymptomData>> symptoms,
  required Iterable<Rec<PeriodDayData>> periodDays,
  required bool Function(String date) answered,
  required String today,
}) {
  final from = addDays(today, -6);
  bool inWeek(String d) => d.compareTo(from) >= 0 && d.compareTo(today) <= 0;
  final pain = <String, num>{};
  final notes = <String>{};
  for (final r in symptoms) {
    final d = r.data.date;
    if (!inWeek(d)) continue;
    notes.add(d);
    final n = worstOf(r.data);
    if (n != null && n > (pain[d] ?? -1)) pain[d] = n;
  }
  final bleed = {
    for (final r in periodDays)
      if (inWeek(r.data.date)) r.data.date: dayBleedOf(r.data),
  };
  return [
    for (var i = 6; i >= 0; i--)
      if (addDays(today, -i) case final d)
        StripDay(
          date: d,
          pain: pain[d],
          bleed: bleed[d] ?? DayBleed.none,
          note: notes.contains(d),
          answered: answered(d),
        ),
  ];
}
