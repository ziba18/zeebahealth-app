// "Before and after" (26 Dec 2026): her days with pain in the weeks before she started a treatment, beside the same
// number of days from the start. Two counts of her own entries, side by side. It never says a treatment works or
// does not: other things change at the same time, and the page says so.
import 'dart:math' as math;

import '../../models/records.dart';
import 'dates.dart';
import 'format.dart';

/// Twelve weeks at the most on each side, and never fewer than two weeks.
const beforeAfterMax = 84;
const beforeAfterMin = 14;

class SideCount {
  const SideCount({
    required this.from,
    required this.to,
    required this.painDays,
    required this.strongDays,
    required this.recorded,
  });
  final String from;
  final String to;

  /// Days with a pain number of 1 or more, and of 7 or more.
  final int painDays;
  final int strongDays;

  /// Days with any entry.
  final int recorded;
}

class BeforeAfter {
  const BeforeAfter({
    required this.medicine,
    required this.days,
    required this.before,
    required this.after,
  });
  final Rec<MedicineData> medicine;

  /// The length of each side, in days.
  final int days;
  final SideCount before;
  final SideCount after;
}

/// One for each treatment that can be set side by side, the newest start first. Left out: a start she gave only as
/// a month or a year, fewer than 14 days since it, and a side with fewer than three days on her record (nothing
/// logged is not the same as no pain).
List<BeforeAfter> buildBeforeAfter(
  Iterable<Rec<MedicineData>> medicines,
  Iterable<SymptomData> symptoms,
  String today,
) {
  final highest = <String, num>{};
  final recorded = <String>{};
  for (final s in symptoms) {
    recorded.add(s.date);
    final n = worstOf(s);
    if (n != null && n > (highest[s.date] ?? -1)) highest[s.date] = n;
  }
  SideCount side(String from, String to) {
    bool inside(String d) => d.compareTo(from) >= 0 && d.compareTo(to) <= 0;
    final numbers = [
      for (final e in highest.entries)
        if (inside(e.key)) e.value,
    ];
    return SideCount(
      from: from,
      to: to,
      painDays: numbers.where((n) => n > 0).length,
      strongDays: numbers.where((n) => n >= 7).length,
      recorded: recorded.where(inside).length,
    );
  }

  final out = <BeforeAfter>[];
  for (final r in medicines) {
    final m = r.data;
    if (m.name.trim().isEmpty ||
        m.started.length < 10 ||
        m.startedPrecision != 'exact') {
      continue;
    }
    // It ends with the treatment, when she gave the day it stopped; a rough stop date is not guessed at.
    var last = today;
    if (m.stopped.isNotEmpty) {
      if (m.stoppedPrecision != 'exact') continue;
      if (m.stopped.compareTo(today) < 0) last = m.stopped;
    }
    final days = math.min(beforeAfterMax, diffDays(m.started, last) + 1);
    if (days < beforeAfterMin) continue;
    final before = side(addDays(m.started, -days), addDays(m.started, -1));
    final after = side(m.started, addDays(m.started, days - 1));
    if (before.recorded < 3 || after.recorded < 3) continue;
    out.add(
      BeforeAfter(medicine: r, days: days, before: before, after: after),
    );
  }
  return out..sort(
    (a, b) => b.medicine.data.started.compareTo(a.medicine.data.started),
  );
}
