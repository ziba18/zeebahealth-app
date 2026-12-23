// Her daily answers, this week beside the week before: counts of the days she answered, nothing worked out from them.
import '../records/dates.dart';
import 'path_patterns.dart';
import 'path_plan.dart';

class WeekAnswers {
  const WeekAnswers({
    required this.id,
    required this.levels,
    required this.high,
    required this.days,
    required this.highBefore,
    required this.daysBefore,
  });

  /// The tracker (a [DayTrack] name or her own).
  final String id;

  /// Her answer (0 to 3) on each of the seven days ending today, oldest first; null = not answered.
  final List<int?> levels;

  /// Days with it ([highFrom] or more), out of the days she answered.
  final int high, days;

  /// The same for the seven days before those.
  final int highBefore, daysBefore;
}

/// One entry for each of [tracks] she answered in the last seven days: it shows from her first answer.
List<WeekAnswers> buildWeekAnswers(
  List<String> tracks,
  DayChecks checks,
  String today,
) {
  final out = <WeekAnswers>[];
  for (final id in tracks) {
    List<int?> week(int back) => [
      for (var i = 6; i >= 0; i--) checks[addDays(today, -i - back)]?[id],
    ];
    int answered(List<int?> w) => w.whereType<int>().length;
    int high(List<int?> w) =>
        w.whereType<int>().where((l) => l >= highFrom(id)).length;
    final now = week(0), before = week(7);
    if (answered(now) == 0) continue;
    out.add(
      WeekAnswers(
        id: id,
        levels: now,
        high: high(now),
        days: answered(now),
        highBefore: high(before),
        daysBefore: answered(before),
      ),
    );
  }
  return out;
}
