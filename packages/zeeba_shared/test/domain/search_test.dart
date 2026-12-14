import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  final feed = buildFeed(
    Buckets(
      symptom: [
        Rec(
          id: 's1',
          createdAt: '2026-09-24T09:00:00Z',
          data: SymptomData(
            date: '2026-09-24',
            words: 'Sharp cramps after lunch',
            where: '',
            worst: 8,
            zones: ['Lower tummy'],
            tag: 'Pain today',
          ),
        ),
        Rec(
          id: 's2',
          createdAt: '2024-03-02T09:00:00Z',
          data: SymptomData(
            date: '2024-03-02',
            words: 'Tired all day',
            where: '',
          ),
        ),
      ],
      periodDay: [
        Rec(
          id: 'p1',
          createdAt: '',
          data: PeriodDayData(date: '2026-09-20', flow: 'Heavy'),
        ),
      ],
      appointment: [
        Rec(
          id: 'a1',
          createdAt: '',
          data: AppointmentData(
            date: '2019-04-01',
            datePrecision: 'month',
            who: 'Dr Patel',
          ),
        ),
      ],
      medicine: [
        Rec(
          id: 'm1',
          createdAt: '',
          data: MedicineData(name: 'Naproxen', started: '2026-08-03'),
        ),
      ],
    ),
  );
  List<String> ids(String q) => [for (final i in searchFeed(feed, q)) i.rec.id];

  test('an empty search returns the feed untouched', () {
    expect(identical(searchFeed(feed, '  '), feed), isTrue);
  });

  test('finds by her words, a body area, a name and a kind of record', () {
    expect(ids('cramps'), ['s1']);
    expect(ids('CRAMP lunch'), ['s1']);
    expect(ids('lower tummy'), ['s1']);
    expect(ids('patel'), ['a1']);
    expect(ids('naproxen'), ['m1']);
    expect(ids('heavy'), ['p1']);
    expect(ids('bleeding'), ['p1']);
    expect(ids('zzz'), isEmpty);
  });

  test('finds by date however she types it', () {
    expect(ids('24 sep'), ['s1']);
    expect(ids('24 September 2026'), ['s1']);
    expect(ids('24/09'), ['s1']);
    expect(ids('24/9/2026'), ['s1']);
    expect(ids('2026-09-24'), ['s1']);
    expect(ids('thursday'), ['s1']);
    expect(ids('september'), ['s1', 'p1']);
    expect(ids('august'), ['m1']);
    // "24" is the 24th, not the year 2024.
    expect(ids('24'), ['s1']);
    expect(ids('2024'), ['s2']);
  });

  test(
    'an approximate date matches its month and year, never a made-up day',
    () {
      expect(ids('april 2019'), ['a1']);
      expect(ids('1 april'), isEmpty);
    },
  );

  test('internal tags are not searched', () {
    expect(ids('today'), isEmpty);
  });

  test(
    'pain mix: days by month and scale step, newest first, no empty months',
    () {
      HeatDay d(String date, num? v) => HeatDay(
        date: date,
        value: v,
        logged: v != null,
        bleeding: false,
        spotting: false,
      );
      final rows = buildPainMix([
        d('2026-08-30', 2),
        d('2026-08-31', 9),
        d('2026-09-01', null),
        d('2026-09-02', 5),
        d('2026-09-03', 6),
        d('2026-09-04', 7),
      ]);
      expect(rows.map((r) => r.label), ['September', 'August']);
      expect(rows[0].counts, [0, 0, 2, 1, 0]);
      expect(rows[0].total, 3);
      expect(rows[1].counts, [1, 0, 0, 0, 1]);
    },
  );
}
