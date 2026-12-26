// The counting behind Today's week strip and medicine ticks, and Charts' "Your year" and "Before and after"
// (26 Dec 2026). Counts of her own entries only.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<SymptomData> _pain(String date, num? n) => Rec(
  id: 's$date$n',
  data: SymptomData(date: date, worst: n, score: n),
  createdAt: '${date}T10:00:00.000Z',
);

Rec<PeriodDayData> _bleed(String date, {bool spotting = false}) => Rec(
  id: 'p$date',
  data: planBleedingDay(
    const [],
    date,
    spotting ? DayBleed.spotting : DayBleed.bleeding,
  ).save.single,
  createdAt: '${date}T10:00:00.000Z',
);

Rec<MedicineData> _med(
  String name,
  String started, {
  String stopped = '',
  String precision = 'exact',
  String? category,
}) => Rec(
  id: 'm$name$started',
  data: MedicineData(
    name: name,
    category: category,
    started: started,
    startedPrecision: precision,
    stopped: stopped,
    stoppedPrecision: 'exact',
  ),
  createdAt: '${started}T10:00:00.000Z',
);

void main() {
  const today = '2026-09-24';

  test(
    'the week strip: seven days, the highest number, and what else there is',
    () {
      final days = buildWeekStrip(
        symptoms: [
          _pain('2026-09-22', 3),
          _pain('2026-09-22', 8),
          _pain('2026-09-23', null),
          _pain('2026-09-10', 9),
        ],
        periodDays: [
          _bleed('2026-09-20'),
          _bleed('2026-09-19', spotting: true),
        ],
        answered: (d) => d == '2026-09-21',
        today: today,
      );
      expect(days.map((d) => d.date).first, '2026-09-18');
      expect(days.map((d) => d.date).last, today);
      expect(days, hasLength(7));
      expect(days[4].pain, 8);
      expect(days[5].note, isTrue);
      expect(days[5].pain, isNull);
      expect(days[2].bleed, DayBleed.bleeding);
      expect(days[1].bleed, DayBleed.spotting);
      expect(days[3].empty, isFalse);
      expect(days[0].empty, isTrue);
    },
  );

  test('your year: twelve months, the last holds today, a 0 is not a day with pain', () {
    final y = buildYearDots(
      [
        _pain('2026-09-22', 3).data,
        _pain('2026-09-22', 8).data,
        _pain('2026-09-21', 0).data,
        _pain('2025-10-01', 5).data,
        _pain('2025-09-30', 5).data,
      ],
      [_bleed('2026-02-28').data, _bleed('2026-03-01', spotting: true).data],
      today,
    );
    expect(y.months, hasLength(12));
    expect((y.months.first.year, y.months.first.month0), (2025, 9));
    expect((y.months.last.year, y.months.last.month0), (2026, 8));
    expect(y.months.last.pain, {22: 8, 21: 0});
    expect(y.painDays, 2);
    expect(y.bleedingDays, 2);
    expect(y.months[4].days, 28);
    expect(y.months[4].bleeding, {28: true});
    expect(y.months[5].bleeding, {1: false});
    expect(buildYearDots(const [], const [], today).empty, isTrue);
  });

  test(
    'before and after: the same number of days on each side, her entries only',
    () {
      final symptoms = [
        for (final d in [
          '2026-08-20',
          '2026-08-25',
          '2026-08-30',
          '2026-09-01',
        ])
          _pain(d, 8).data,
        for (final d in ['2026-09-10', '2026-09-15']) _pain(d, 4).data,
        _pain('2026-09-20', 0).data,
      ];
      List<BeforeAfter> of(Rec<MedicineData> m) =>
          buildBeforeAfter([m], symptoms, today);
      final r = of(_med('Naproxen', '2026-09-04')).single;
      expect(r.days, 21);
      expect((r.before.from, r.before.to), ('2026-08-14', '2026-09-03'));
      expect((r.after.from, r.after.to), ('2026-09-04', today));
      expect((r.before.painDays, r.before.strongDays), (4, 4));
      expect(
        (r.after.painDays, r.after.strongDays, r.after.recorded),
        (2, 0, 3),
      );
      // A start known only by its month, too few days since, or an empty side: nothing to set side by side.
      expect(of(_med('A', '2026-09-01', precision: 'month')), isEmpty);
      expect(of(_med('B', '2026-09-15')), isEmpty);
      expect(of(_med('C', '2026-01-01')), isEmpty);
      // It ends with the treatment.
      expect(of(_med('D', '2026-09-04', stopped: '2026-09-10')), isEmpty);
    },
  );

  test('medicines to tick: taken ones only, once each, not stopped, not still to start', () {
    final list = medicinesToTick([
      _med('Naproxen', '2026-01-01', category: 'Painkiller'),
      _med('naproxen ', '2026-03-01', category: 'Painkiller'),
      _med('Coil', '2026-01-01', category: 'Coil, implant or injection'),
      _med('Physio', '2026-01-01', category: 'Physio'),
      _med('Old', '2025-01-01', stopped: '2026-01-01'),
      _med('Next month', '2026-10-01'),
    ], today);
    expect(list.map((r) => r.data.name), ['naproxen ']);
    for (final c in treatmentCategories) {
      final taken = {
        'Painkiller',
        'The pill',
        'Other hormonal',
        'Something else',
      }.contains(c);
      expect(
        medicinesToTick([_med('X', '2026-01-01', category: c)], today),
        hasLength(taken ? 1 : 0),
        reason: c,
      );
    }
  });

  test('ticks are read back by name, the most ticked first', () {
    final checks = <String, Map<String, int>>{
      '2026-09-23': {medicineTrackId('Naproxen'): 1, 'sleep': 2},
      '2026-09-24': {medicineTrackId('naproxen'): 1, medicineTrackId('Old'): 1},
    };
    final t = tickedMedicines(checks, [_med('Naproxen', '2026-01-01')]);
    expect(t.map((m) => m.name), ['Naproxen', 'Old']);
    final rows = dailyRows(
      [
        DailyTrack(
          id: t.first.id,
          name: t.first.name,
          answers: const ['Not taken', 'Taken'],
          days: const {'2026-09-23': 1, '2026-09-24': 1},
        ),
      ],
      '2026-09-01',
      today,
      [_bleed('2026-09-20')],
    );
    expect(rows.single.counts, 'Taken: 2 days');
    expect(rows.single.beforePeriod, '');
  });

  test(
    'visits: the next one within a week, and one just had with nothing written',
    () {
      Rec<AppointmentData> visit(
        String date, {
        String told = '',
        String why = '',
        String precision = 'exact',
      }) => Rec(
        id: date,
        data: AppointmentData(
          date: date,
          datePrecision: precision,
          why: why,
          told: told,
        ),
        createdAt: '',
      );
      String? next(List<Rec<AppointmentData>> l) =>
          visitToPrepare(l, today)?.data.date;
      String? past(List<Rec<AppointmentData>> l) =>
          visitToWriteUp(l, today)?.data.date;
      expect(
        next([visit('2026-10-01'), visit('2026-09-26'), visit('2026-09-20')]),
        '2026-09-26',
      );
      expect(next([visit(today)]), today);
      expect(next([visit('2026-10-02')]), isNull);
      expect(next([visit('2026-09-25', precision: 'month')]), isNull);
      // What she wrote before the visit is not how it went.
      expect(past([visit('2026-09-20', why: 'Pain')]), '2026-09-20');
      expect(past([visit('2026-09-20', told: 'A scan')]), isNull);
      expect(past([visit(today)]), isNull);
      expect(past([visit('2026-09-09')]), isNull);
    },
  );

  test('your year also holds her answers for what she tracks', () {
    final y = buildYearDots(
      const [],
      const [],
      today,
      tracks: ['tired', 'sleep'],
      checks: {
        '2026-09-02': {'tired': 0, 'mood': 3},
        '2026-08-31': {'tired': 3},
        '2025-09-30': {'tired': 3},
      },
    );
    expect(y.empty, isFalse);
    expect(y.months.last.answers, {
      'tired': {2: 0},
    });
    expect(y.answersFor('tired').toList(), [3, 0]);
    expect(y.answersFor('sleep'), isEmpty);
    expect(y.shown.length, 3); // nothing before August
    expect(
      buildYearDots(
        [_pain('2026-09-20', 4).data],
        const [],
        today,
      ).shown.length,
      3,
    );
  });

  test('a reminder belongs to the medicine or the appointment it names', () {
    const pill = Reminder(
      id: 1,
      kind: ReminderKind.medicine,
      time: '08:00',
      label: 'Mini pill',
    );
    const visit = Reminder(
      id: 2,
      kind: ReminderKind.appointment,
      time: '10:00',
      date: '2026-09-30',
    );
    expect(medicineReminder([visit, pill], ' mini PILL'), pill);
    expect(medicineReminder([visit, pill], 'Naproxen'), isNull);
    expect(
      visitReminder([
        pill,
        visit,
      ], AppointmentData(date: '2026-09-30', who: 'A')),
      visit,
    );
    expect(
      visitReminder([
        pill,
        visit,
      ], AppointmentData(date: '2026-10-01', who: 'A')),
      isNull,
    );
  });
}
