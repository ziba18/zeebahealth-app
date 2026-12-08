import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<PeriodDayData> _p(String date, {String? status, String? flow}) => Rec(
  id: 'p$date$status$flow',
  data: PeriodDayData(date: date, status: status, flow: flow),
  createdAt: '${date}T09:00:00Z',
);

Rec<SymptomData> _s(String date, num? worst) => Rec(
  id: 's$date$worst',
  data: SymptomData.fromJson({
    'date': date,
    'words': 'pain',
    'worst': ?worst,
    'score': ?worst,
  }),
  createdAt: '${date}T10:00:00Z',
);

void main() {
  const today = '2026-12-07';

  test('bleeding words become numbers; spotting is its own level', () {
    expect(bleedingLevel(PeriodDayData(date: today, flow: 'Light')), 2);
    expect(bleedingLevel(PeriodDayData(date: today, flow: 'Medium')), 3);
    expect(bleedingLevel(PeriodDayData(date: today, flow: 'Heavy')), 4);
    expect(bleedingLevel(PeriodDayData(date: today, status: 'spotting')), 1);
    // Spotting is never read from the flow word, and a flow word never turns spotting into bleeding.
    expect(
      bleedingLevel(
        PeriodDayData(date: today, status: 'spotting', flow: 'Heavy'),
      ),
      1,
    );
    // Bleeding logged with no level: not placed on the scale.
    expect(bleedingLevel(PeriodDayData(date: today)), isNull);
    expect(bleedingLevel(PeriodDayData(date: today, flow: 'None')), isNull);
    expect(BleedLevel.reference, 3);
    expect(BleedLevel.words[BleedLevel.reference], 'Medium');
  });

  test('builds one point per day, weekly peaks and pain bands', () {
    final input = SummaryInput(
      symptoms: [
        _s('2026-12-07', 8),
        _s('2026-12-06', 5),
        _s('2026-12-05', 2),
        _s('2026-12-04', 0),
        _s('2026-12-03', null),
        _s('2026-11-20', 7),
        _s('2026-11-19', 4),
        _s('2026-11-18', 6),
        _s('2026-10-01', 10), // before the range
      ],
      periodDays: [
        _p('2026-12-01', status: 'started', flow: 'Heavy'),
        _p('2026-12-02', status: 'ongoing', flow: 'Medium'),
        _p(
          '2026-12-02',
          status: 'ongoing',
          flow: 'Light',
        ), // same day: higher wins
        _p('2026-12-03', status: 'ongoing'),
        _p('2026-12-04', status: 'ended', flow: 'Light'),
        _p('2026-12-06', status: 'spotting'),
        _p('2026-10-02', status: 'started', flow: 'Heavy'), // before the range
      ],
      medicines: const [],
      history: const [],
      appointments: const [],
    );
    final m = buildPatterns(input, today, PatternsRange.w4);
    final c = buildCharts(m, input.periodDays.map((r) => r.data));

    expect(c.bleeding, hasLength(m.totalDays));
    expect(c.bleeding.first.date, m.from);
    expect(c.bleeding.last.date, today);
    int? at(String d) => c.bleeding.firstWhere((p) => p.date == d).level;
    expect(at('2026-12-01'), 4);
    expect(at('2026-12-02'), 3);
    expect(at('2026-12-03'), isNull);
    expect(c.bleeding.firstWhere((p) => p.date == '2026-12-03').logged, isTrue);
    expect(at('2026-12-04'), 2);
    expect(at('2026-12-05'), 0);
    expect(
      c.bleeding.firstWhere((p) => p.date == '2026-12-05').logged,
      isFalse,
    );
    expect(at('2026-12-06'), 1);
    expect(c.bleedingDays, 5);
    expect(c.levelDays, [1, 1, 1, 1, 1]);
    expect(
      bleedingChartText(c),
      'Heavy on 1 day, Medium on 1 day, Light on 1 day, Spotting on 1 day, no level given on 1 day',
    );

    expect(c.weeks, hasLength(m.weeks.length));
    expect(c.weeks.last.peak, 8);
    expect(
      c.weeks
          .map((w) => w.peak)
          .whereType<num>()
          .reduce((a, b) => a > b ? a : b),
      8,
    );

    expect(c.bands.map((b) => b.label), ['0–3', '4–6', '7–10']);
    expect(c.bands.map((b) => b.days), [2, 3, 2]);
    expect(c.numberDays, 7);
  });

  test('nothing logged: an empty model, no words', () {
    const input = SummaryInput(
      symptoms: [],
      periodDays: [],
      medicines: [],
      history: [],
      appointments: [],
    );
    final m = buildPatterns(input, today, PatternsRange.w4);
    final c = buildCharts(m, const []);
    expect(c.bleedingDays, 0);
    expect(c.bleeding.every((p) => p.level == 0 && !p.logged), isTrue);
    expect(c.numberDays, 0);
    expect(bleedingChartText(c), '');
  });
}
