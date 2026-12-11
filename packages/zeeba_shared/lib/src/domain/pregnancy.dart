// Pregnancy week count (11 Dec 2026). Pure date arithmetic, nothing medical:
//   - a pregnancy is counted as 40 weeks (280 days) from the first day of the last period, the convention the
//     NHS and midwives use;
//   - the due date is either the one she was given (entered) or that 280-day count from her last period
//     (estimated: always shown with "estimated" / "around", and her midwife's or scan date replaces it).
// The app shows where she is in the count. It gives no advice and says nothing about the baby or her health.
import 'records/dates.dart';

const pregnancyDays = 280;

/// How far past the due date the count still shows (after that the screen asks her to update or remove it).
const pregnancyOverdueDays = 21;

/// The estimated due date for a last period that started on [lastPeriodStart] (YYYY-MM-DD).
String dueFromLastPeriod(String lastPeriodStart) =>
    addDays(lastPeriodStart, pregnancyDays);

/// Where [today] falls in a pregnancy due on [due].
class Gestation {
  const Gestation({
    required this.weeks,
    required this.days,
    required this.trimester,
    required this.daysToGo,
  });

  /// Completed weeks and the extra days ("5 weeks, 1 day").
  final int weeks;
  final int days;

  /// 1, 2 or 3 (weeks 0–12, 13–27, 28 on).
  final int trimester;

  /// Days until the due date (negative once it has passed).
  final int daysToGo;

  /// Share of the 40 weeks done, 0–1.
  double get progress =>
      ((pregnancyDays - daysToGo) / pregnancyDays).clamp(0.0, 1.0).toDouble();
}

/// Null when [due] is not a date that makes sense today: more than 40 weeks away (the count would be before
/// day 0) or more than [pregnancyOverdueDays] past.
Gestation? gestationOn(String due, String today) {
  final int toGo;
  try {
    toGo = diffDays(today, due);
  } catch (_) {
    return null;
  }
  final done = pregnancyDays - toGo;
  if (done < 0 || toGo < -pregnancyOverdueDays) return null;
  final weeks = done ~/ 7;
  return Gestation(
    weeks: weeks,
    days: done % 7,
    trimester: weeks < 13 ? 1 : (weeks < 28 ? 2 : 3),
    daysToGo: toGo,
  );
}
