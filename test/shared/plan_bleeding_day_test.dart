// The log page's bleeding choice for one day (packages/zeeba_shared … domain/period/periods.dart,
// planBleedingDay): she says "bleeding" or "spotting" and how heavy; "started" and "still going" are worked out
// from the days beside it. Kept here, not in the package's own test folder, because the checks on GitHub run
// the tests in this folder.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<PeriodDayData> _day(
  String date,
  String status, {
  String? flow,
  String note = '',
}) => Rec(
  id: 'id-$date',
  data: PeriodDayData(
    date: date,
    status: status,
    isStart: status == 'started',
    isEnd: status == 'ended',
    flow: flow,
    note: note,
  ),
  createdAt: 't',
);

/// (date, status, flow) of each day the plan writes, in date order.
List<(String, String?, String?)> _saved(PeriodEdit plan) => [
  for (final d in plan.save) (d.date, d.status, d.flow),
];

void main() {
  const d1 = '2026-09-10';
  const d2 = '2026-09-11';
  const d3 = '2026-09-12';

  test('a first bleeding day is "started", with the flow she gave', () {
    final plan = planBleedingDay(
      const [],
      d1,
      DayBleed.bleeding,
      flow: 'Heavy',
    );
    expect(_saved(plan), [(d1, 'started', 'Heavy')]);
    expect(plan.save.single.isStart, isTrue);
    expect(plan.save.single.isEnd, isFalse);
    expect(plan.remove, isEmpty);
  });

  test(
    'the day after a start is "still going"; the start is not written again',
    () {
      final plan = planBleedingDay(
        [_day(d1, 'started')],
        d2,
        DayBleed.bleeding,
      );
      expect(_saved(plan), [(d2, 'ongoing', null)]);
      expect(plan.remove, isEmpty);
    },
  );

  test('a day added before the start becomes the start, and the old start "still going"', () {
    final plan = planBleedingDay(
      [_day(d2, 'started', flow: 'Light'), _day(d3, 'ongoing')],
      d1,
      DayBleed.bleeding,
      flow: 'Medium',
    );
    expect(_saved(plan), [(d1, 'started', 'Medium'), (d2, 'ongoing', 'Light')]);
  });

  test('taking the first day away makes the next day the start', () {
    final plan = planBleedingDay(
      [_day(d1, 'started'), _day(d2, 'ongoing'), _day(d3, 'ongoing')],
      d1,
      DayBleed.none,
    );
    expect(plan.remove, [d1]);
    expect(_saved(plan), [(d2, 'started', null)]);
  });

  test('spotting never carries a flow, and is not the start of a period', () {
    final plan = planBleedingDay(
      const [],
      d1,
      DayBleed.spotting,
      flow: 'Heavy',
    );
    expect(_saved(plan), [(d1, 'spotting', null)]);
    expect(plan.save.single.isStart, isFalse);
  });

  test(
    'a first day changed to spotting hands "started" to the day after it',
    () {
      final plan = planBleedingDay(
        [_day(d1, 'started', flow: 'Light', note: 'kept'), _day(d2, 'ongoing')],
        d1,
        DayBleed.spotting,
      );
      expect(_saved(plan), [(d1, 'spotting', null), (d2, 'started', null)]);
      expect(plan.save.first.note, 'kept');
      expect(plan.remove, isEmpty);
    },
  );

  test('the same choice again writes nothing', () {
    final days = [_day(d1, 'started', flow: 'Heavy'), _day(d2, 'spotting')];
    expect(
      planBleedingDay(days, d1, DayBleed.bleeding, flow: 'Heavy').save,
      isEmpty,
    );
    expect(planBleedingDay(days, d2, DayBleed.spotting).save, isEmpty);
    expect(planBleedingDay(days, d3, DayBleed.none).remove, isEmpty);
  });

  test('changing only how heavy keeps the status and her note', () {
    final plan = planBleedingDay(
      [_day(d1, 'started'), _day(d2, 'ongoing', flow: 'Light', note: 'clots')],
      d2,
      DayBleed.bleeding,
      flow: 'Heavy',
    );
    expect(_saved(plan), [(d2, 'ongoing', 'Heavy')]);
    expect(plan.save.single.note, 'clots');
  });

  test('an older "None" flow reads as not said, so leaving it alone writes nothing', () {
    final days = [_day(d1, 'started', flow: 'None')];
    expect(dayFlowOf(days.single.data), isNull);
    expect(planBleedingDay(days, d1, DayBleed.bleeding).save, isEmpty);
  });

  test('a day she once marked "ended" is "still going" when she logs the day after it', () {
    final plan = planBleedingDay(
      [_day(d1, 'started'), _day(d2, 'ended')],
      d3,
      DayBleed.bleeding,
    );
    expect(_saved(plan), [(d2, 'ongoing', null), (d3, 'ongoing', null)]);
    expect(plan.save.first.isEnd, isFalse);
  });

  test('what her record holds for a day', () {
    expect(dayBleedOf(null), DayBleed.none);
    expect(dayBleedOf(_day(d1, 'spotting').data), DayBleed.spotting);
    expect(dayBleedOf(_day(d1, 'ended').data), DayBleed.bleeding);
    expect(dayFlowOf(_day(d1, 'ongoing', flow: 'Medium').data), 'Medium');
    expect(dayFlowOf(_day(d1, 'spotting', flow: 'Medium').data), isNull);
  });
}
