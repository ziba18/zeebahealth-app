// Design preview only, never a real user: the conversation from the owner's own example (22 Dec 2026: 18 to 25,
// periods that come and go, coffee, long hours, tired the week before every period) and twelve weeks of made-up
// daily answers to go with Sam's sample record, so the path has patterns to show.
import '../domain/path/path_patterns.dart';
import '../domain/path/path_plan.dart';
import '../domain/path/path_questions.dart';
import '../domain/period/periods.dart';
import '../domain/records/dates.dart';
import '../models/records.dart';

const PathAnswers previewPathAnswers = {
  PathQ.age: PathAnswer(picks: ['18_25']),
  PathQ.periods: PathAnswer(picks: ['yes']),
  PathQ.cycle: PathAnswer(picks: ['changes']),
  PathQ.main: PathAnswer(picks: ['timing']),
  PathQ.timingHard: PathAnswer(picks: ['never_know']),
  PathQ.also: PathAnswer(picks: ['tired', 'pain']),
  PathQ.alsoWhen: PathAnswer(picks: ['before']),
  PathQ.days: PathAnswer(picks: ['long_hours']),
  PathQ.drinks: PathAnswer(picks: ['3_4']),
  PathQ.goals: PathAnswer(picks: ['predict', 'lookout', 'patterns']),
};

/// The same rows every time (fixed arithmetic): about two answers in three days, tired more often in the week
/// before each period in [periodDays]. Nothing for today: she can still log it.
DayChecks previewDayChecks(
  Iterable<Rec<PeriodDayData>> periodDays,
  String today,
) {
  var state = 7;
  double next() {
    state = (state * 48271) % 2147483647;
    return state / 2147483647;
  }

  final starts = [
    for (final p in loggedPeriods(periodDays.toList(), const [])) p.start,
  ];
  final out = <String, Map<String, int>>{};
  for (var back = 84; back >= 1; back--) {
    final d = addDays(today, -back);
    if (next() < 0.3) continue;
    final before = starts.any((s) {
      final n = diffDays(d, s);
      return n >= 1 && n <= 7;
    });
    final long = next() < 0.4;
    final drinks = long
        ? (next() < 0.7 ? 2 : 3)
        : (next() < 0.7 ? 1 : 2);
    final tiredOdds = (before ? 0.78 : 0.18) + (long ? 0.12 : 0);
    final tired = next() < tiredOdds
        ? (next() < 0.5 ? 2 : 3)
        : (next() < 0.5 ? 0 : 1);
    out[d] = {
      DayTrack.tired.name: tired,
      DayTrack.sleep.name: next() < 0.6 ? 1 : 2,
      DayTrack.drinks.name: drinks,
      DayTrack.hours.name: long ? 3 : 2,
    };
  }
  return out;
}
