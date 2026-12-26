// The counting behind the dashboards (packages/zeeba_shared … domain/records/dashboards.dart), checked against
// small records whose numbers can be counted by hand. Kept here, not in the package's own test folder, because
// the checks on GitHub run the tests in this folder.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

SymptomData _s(
  String date,
  num? worst, {
  List<String>? zones,
  List<String>? impacts,
  bool? stopped,
}) => SymptomData(
  date: date,
  worst: worst,
  score: worst,
  zones: zones,
  impacts: impacts,
  stopped: stopped,
);

PeriodDayData _p(String date) => PeriodDayData(date: date, flow: 'Medium');

void main() {
  const today = '2026-12-13';

  final notes = [
    _s(today, 8, zones: ['Tummy', 'Back'], impacts: ['Cancelled plans']),
    _s(today, 3, zones: ['Tummy']), // same day, lower number
    _s('2026-12-10', 5, zones: ['Tummy'], stopped: true),
    _s('2026-12-07', 2),
    _s('2026-12-06', 7, zones: ['Back']),
    _s('2026-09-21', 0), // a 0 is "no pain": not a pain entry
    _s('2026-12-01', null, zones: ['Legs'], impacts: ['Broken sleep']),
    _s(
      '2026-09-20',
      9,
      zones: ['Tummy'],
      impacts: ['Cancelled plans', 'Broken sleep'],
    ),
    _s('2026-06-29', 4),
    _s('2026-06-28', 10), // before both stretches
  ];
  final bleeding = [
    _p('2026-12-12'),
    _p('2026-12-12'), // logged twice: one day
    _p('2026-12-11'),
    _p('2026-09-01'),
    _p('2026-06-01'),
  ];

  test('the last 12 weeks and the 12 before, counted day by day', () {
    final d = buildDashboards(notes, bleeding, today);
    expect(d.last12.from, '2026-09-21');
    expect(d.last12.to, today);
    expect(d.prev12.from, '2026-06-29');
    expect(d.prev12.to, '2026-09-20');

    expect(d.last12.painDays, 4);
    expect(d.last12.highDays, 2);
    expect(d.last12.bleedDays, 2);
    expect(d.last12.stoppedDays, 2);
    expect(d.last12.bands, [1, 1, 2]);
    expect(d.last12.highest, 8);
    expect(d.last12.zones, {'Tummy': 3, 'Back': 2});
    expect(d.last12.impacts, {'Cancelled plans': 1});

    expect(d.prev12.painDays, 2);
    expect(d.prev12.highDays, 1);
    expect(d.prev12.bleedDays, 1);
    expect(d.prev12.stoppedDays, 1);
    expect(d.prev12.bands, [0, 1, 1]);
    expect(d.prev12.highest, 9);
    expect(d.prev12.impacts, {'Cancelled plans': 1, 'Broken sleep': 1});

    expect(d.coversBefore, isTrue);
    expect(d.empty, isFalse);
    expect(d.zoneRows.map((r) => '$r').toList(), [
      'DashRow(Tummy, 3, 1)',
      'DashRow(Back, 2, 0)',
    ]);
    expect(d.impactRows.map((r) => '$r').toList(), [
      'DashRow(Cancelled plans, 1, 1)',
      'DashRow(Broken sleep, 0, 1)',
    ]);
  });

  test(
    'the two 7-day lines: the highest number of each day, gaps left empty',
    () {
      final w = buildDashboards(notes, bleeding, today).week;
      expect(w.dates.first, '2026-12-07');
      expect(w.dates.last, today);
      expect(w.now, [2, null, null, 5, null, null, 8]);
      expect(w.before, [null, null, null, null, null, null, 7]);
      expect(w.highest, 8);
      expect(w.highestBefore, 7);
      expect(w.hasNow, isTrue);
      expect(w.hasBefore, isTrue);
    },
  );

  test('no records: nothing to draw, and no zeros dressed up as counts', () {
    final d = buildDashboards(const [], const [], today);
    expect(d.empty, isTrue);
    expect(d.coversBefore, isFalse);
    expect(d.week.hasNow, isFalse);
    expect(d.week.highest, isNull);
    expect(d.zoneRows, isEmpty);
    expect(d.impactRows, isEmpty);
    expect(d.last12.highest, isNull);
  });

  test(
    'a record that began inside the last 12 weeks has no "before" to show',
    () {
      final d = buildDashboards([_s('2026-12-01', 6)], const [], today);
      expect(d.coversBefore, isFalse);
      expect(d.last12.painDays, 1);
      expect(d.prev12.painDays, 0);
    },
  );

  test('a record that began part-way through the 12 weeks before has no "before" either', () {
    final d = buildDashboards(
      [_s('2026-08-01', 6), _s('2026-12-01', 4)],
      const [],
      today,
    );
    expect(d.prev12.painDays, 1);
    expect(d.coversBefore, isFalse);
    // From the first day of that stretch on, it is a full count.
    expect(
      buildDashboards([_s('2026-06-29', 6)], const [], today).coversBefore,
      isTrue,
    );
  });

  test('pain numbers fall in three strengths', () {
    expect([1, 3, 4, 6, 7, 10].map(dashBand).toList(), [0, 0, 1, 1, 2, 2]);
  });

  group('the extra entries of the design preview', () {
    tearDown(() => SharedEnv.init(apiUrl: 'http://test'));

    test(
      'fill the last 14 days and the 12 weeks before, the same every time',
      () {
        SharedEnv.init(apiUrl: 'http://test', isPreview: true);
        final seed = sampleBuckets();
        final a = sampleBucketsWithRecent();
        final b = sampleBucketsWithRecent();
        final preview = SharedEnv.previewToday;
        // Sam's own records are all still there, first and unchanged.
        expect(
          a.symptom.take(seed.symptom.length).map((r) => r.id).toList(),
          seed.symptom.map((r) => r.id).toList(),
        );
        // One more: the tablets with an exact start, for "Before and after" and the ticks on Today.
        expect(a.medicine.length, seed.medicine.length + 1);
        expect(a.appointment.length, seed.appointment.length);
        // The same rows on every call.
        expect(
          a.symptom
              .map((r) => '${r.id} ${r.data.date} ${r.data.worst}')
              .toList(),
          b.symptom
              .map((r) => '${r.id} ${r.data.date} ${r.data.worst}')
              .toList(),
        );
        // The made-up rows say so in their ids, and no id is used twice.
        final ids = [
          ...a.symptom.map((r) => r.id),
          ...a.periodDay.map((r) => r.id),
        ];
        expect(ids.toSet().length, ids.length);
        expect(
          a.symptom
              .skip(seed.symptom.length)
              .every((r) => r.id.startsWith('preview-')),
          isTrue,
        );
        // One pain number a day at most among the made-up rows, never on a day Sam already wrote about.
        final days = a.symptom.map((r) => r.data.date).toList();
        expect(days.toSet().length, days.length);

        final d = buildDashboards(
          a.symptom.map((r) => r.data),
          a.periodDay.map((r) => r.data),
          preview,
        );
        expect(d.week.now.every((v) => v != null), isTrue);
        expect(d.week.before.every((v) => v != null), isTrue);
        expect(d.coversBefore, isTrue);
        // Counted by hand from the fixed rows (design preview, today 24 Sep 2026).
        expect(d.week.now, [8, 7, 6, 8, 6, 8, 9]);
        expect(d.week.before, [6, 3, 8, 6, 6, 8, 9]);
        expect(d.last12.painDays, 24);
        expect(d.prev12.painDays, 33);
        expect(d.last12.highDays, 12);
        expect(d.prev12.highDays, 12);
        expect(d.last12.bleedDays, 18);
        expect(d.prev12.bleedDays, 19);
      },
    );

    test('are not part of the plain seed the tests and goldens use', () {
      SharedEnv.init(apiUrl: 'http://test', isPreview: true);
      expect(SharedEnv.previewRecent, isFalse);
      expect(
        sampleBuckets().symptom.any((r) => r.id.startsWith('preview-')),
        isFalse,
      );
    });
  });

  test('My record: six months by month and strength, stopped or not, length and highest', () {
    final r = buildDashRecord(notes, [_p('2026-06-26')], today);
    // First entry 26 Jun (bleeding); 26 Jun to 13 Dec is 171 days.
    expect(r.first, '2026-06-26');
    expect(r.daysOnRecord, 171);
    // Pain days since 1 Jul: 13, 10, 7, 6 Dec and 20 Sep (a 0 and a note with no number are not pain days).
    expect(r.painDays, 5);
    // The highest ever entered, also outside the six months: the 10 of 28 Jun.
    expect(r.highest, 10);
    expect(r.highestDays, 1);
    expect([for (final m in r.months) m.month], ['2026-09', '2026-12']);
    expect(r.months.last.inProgress, isTrue);
    expect(r.months.first.inProgress, isFalse);
    // December: 2 (pain 1 to 3), 5 (4 to 6), 7 and 8 (7 to 10).
    expect(r.months.last.bands, [1, 1, 2]);
    expect(r.months.first.bands, [0, 0, 1]);
    // Stopped her: 13 Dec (cancelled plans), 10 Dec (ticked), 20 Sep.
    expect(r.stoppedDays, 3);
  });

  test('My record: nothing entered, nothing counted', () {
    final r = buildDashRecord(const [], const [], today);
    expect(r.months, isEmpty);
    expect(r.daysOnRecord, 0);
    expect(r.highest, isNull);
  });
}
