// Her cycles day by day (packages/zeeba_shared … domain/period/periods.dart): only logged days, nothing after today.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<PeriodDayData> _p(String date, {String? status, String flow = 'Medium'}) =>
    Rec(
      id: date,
      createdAt: 'now',
      data: PeriodDayData(date: date, flow: flow, status: status),
    );
Rec<SymptomData> _s(String date, num worst) => Rec(
  id: 's\$date\$worst',
  createdAt: 'now',
  data: SymptomData(date: date, worst: worst),
);

void main() {
  List<LoggedCycle> cycles(
    List<Rec<PeriodDayData>> days,
    List<Rec<SymptomData>> notes,
    String today,
  ) => loggedCycles(loggedPeriods(days, notes), days, notes, today);

  test(
    'a cycle runs to the day before the next start; the current one to today',
    () {
      final c = cycles(
        [
          _p('2026-11-01'),
          _p('2026-11-02'),
          _p('2026-11-15', status: 'spotting'),
          _p('2026-12-01'),
        ],
        [
          _s('2026-11-02', 4),
          _s('2026-11-02', 7),
          _s('2026-11-20', 0),
          _s('2026-12-03', 5),
        ],
        '2026-12-04',
      );
      expect(c.length, 2);
      expect(
        (c[0].start, c[0].end, c[0].length, c[0].current),
        ('2026-12-01', '2026-12-04', 4, true),
      );
      expect(
        (c[1].start, c[1].end, c[1].length, c[1].current),
        ('2026-11-01', '2026-11-30', 30, false),
      );
      expect(c[1].bleeding, {1: false, 2: false, 15: true});
      // The highest number of the day; a 0 is kept as her saying "no pain".
      expect(c[1].pain, {2: 7, 20: 0});
      expect(c[0].pain, {3: 5});
    },
  );

  test('a day with no bleeding is not a bleeding day, and nothing after today is drawn', () {
    final c = cycles(
      [_p('2026-12-01'), _p('2026-12-02', flow: 'None'), _p('2026-12-09')],
      [_s('2026-12-06', 8)],
      '2026-12-04',
    );
    for (final x in c) {
      expect(x.end.compareTo('2026-12-04') <= 0, isTrue);
    }
    expect(c.single.bleeding, {1: false});
    expect(c.single.pain, isEmpty);
  });

  test('no periods, no cycles', () {
    expect(cycles(const [], [_s('2026-12-01', 3)], '2026-12-04'), isEmpty);
  });
}
