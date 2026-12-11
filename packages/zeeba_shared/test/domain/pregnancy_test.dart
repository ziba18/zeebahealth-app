import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  test('the due date is 40 weeks after the first day of the last period', () {
    expect(dueFromLastPeriod('2026-11-10'), '2027-08-17');
  });

  test(
    'weeks and days count from that first day; trimesters at 13 and 28 weeks',
    () {
      const due = '2027-08-17'; // last period 10 Nov 2026
      final first = gestationOn(due, '2026-11-10')!;
      expect((first.weeks, first.days, first.trimester), (0, 0, 1));
      final now = gestationOn(due, '2026-12-11')!; // 31 days in
      expect((now.weeks, now.days, now.daysToGo), (4, 3, 249));
      expect(gestationOn(due, '2027-02-09')!.trimester, 2); // 13 weeks
      expect(gestationOn(due, '2027-05-25')!.trimester, 3); // 28 weeks
      final end = gestationOn(due, '2027-08-17')!;
      expect(
        (end.weeks, end.days, end.daysToGo, end.progress),
        (40, 0, 0, 1.0),
      );
    },
  );

  test('a date that cannot be right today gives no count', () {
    expect(
      gestationOn('2027-12-01', '2026-12-11'),
      isNull,
    ); // more than 40 weeks away
    expect(gestationOn('2026-11-01', '2026-12-11'), isNull); // long past
    expect(
      gestationOn('2026-12-01', '2026-12-11')!.daysToGo,
      -10,
    ); // a little overdue still counts
    expect(gestationOn('not a date', '2026-12-11'), isNull);
  });
}
