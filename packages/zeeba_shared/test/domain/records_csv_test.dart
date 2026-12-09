import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<SymptomData> _note(String id, SymptomData d) =>
    Rec<SymptomData>(id: id, data: d, createdAt: '${d.date}T09:00:00.000Z');

Rec<PeriodDayData> _bleed(String id, PeriodDayData d) =>
    Rec<PeriodDayData>(id: id, data: d, createdAt: '${d.date}T09:00:00.000Z');

void main() {
  group('csvCell', () {
    test('plain text is left alone; null is an empty cell', () {
      expect(csvCell('Lower tummy'), 'Lower tummy');
      expect(csvCell(null), '');
      expect(csvCell(7), '7');
    });

    test('commas, quotes and line breaks are quoted', () {
      expect(csvCell('sharp, then dull'), '"sharp, then dull"');
      expect(csvCell('she said "rest"'), '"she said ""rest"""');
      expect(csvCell('line one\nline two'), '"line one\nline two"');
    });

    test('her words can never run as a spreadsheet formula', () {
      expect(csvCell('=HYPERLINK("http://x","y")'), startsWith('"\'='));
      expect(csvCell('+44 7700'), "'+44 7700");
      expect(csvCell('-not sure'), "'-not sure");
      expect(csvCell('@home'), "'@home");
    });
  });

  group('recordsToCsv', () {
    test('an empty record is the header row only', () {
      final csv = recordsToCsv(
        sampleBuckets()
            .withKind(RecordKind.symptom, const [])
            .withKind(RecordKind.periodDay, const []),
      );
      expect(csv, '${recordsCsvColumns.join(',')}\r\n');
    });

    test(
      'one row per note and bleeding day, oldest first, bleeding before notes',
      () {
        final empty = sampleBuckets();
        final csv = recordsToCsv(
          empty
              .withKind(RecordKind.symptom, [
                _note(
                  'n2',
                  SymptomData(
                    date: '2026-09-02',
                    words: 'Sharp, across my lower belly',
                    typical: 4,
                    worst: 8,
                    zones: ['Lower tummy', 'Left hip'],
                    impacts: ['Work', 'Sleep'],
                    duration: 'Since Tuesday',
                    fatigue: 6,
                  ),
                ),
                _note(
                  'n1',
                  SymptomData(date: '2026-09-01', words: 'Rough day'),
                ),
              ])
              .withKind(RecordKind.periodDay, [
                _bleed(
                  'p1',
                  PeriodDayData(
                    date: '2026-09-02',
                    status: 'started',
                    flow: 'Heavy',
                  ),
                ),
              ]),
        );
        final lines = csv.trimRight().split('\r\n');
        expect(lines, hasLength(4));
        expect(lines[0], recordsCsvColumns.join(','));
        expect(lines[1], '2026-09-01,note,,,,,,,,,,Rough day');
        expect(lines[2], '2026-09-02,bleeding,,,,,,,,Period started,Heavy,');
        expect(
          lines[3],
          '2026-09-02,note,4,8,,Lower tummy; Left hip,Work; Sleep,Since Tuesday,6,,,'
          '"Sharp, across my lower belly"',
        );
      },
    );

    test('no pain number is an empty cell, never 0; a real 0 is written', () {
      final b = sampleBuckets().withKind(RecordKind.periodDay, const []);
      final none = recordsToCsv(
        b.withKind(RecordKind.symptom, [
          _note(
            'a',
            SymptomData(date: '2026-09-01', strengthText: 'It varies'),
          ),
        ]),
      ).trimRight().split('\r\n')[1];
      expect(none, '2026-09-01,note,,,It varies,,,,,,,');
      final zero = recordsToCsv(
        b.withKind(RecordKind.symptom, [
          _note('a', SymptomData(date: '2026-09-01', worst: 0)),
        ]),
      ).trimRight().split('\r\n')[1];
      expect(zero, '2026-09-01,note,,0,,,,,,,,');
    });

    test('older notes: the legacy score and where are used', () {
      final line = recordsToCsv(
        sampleBuckets().withKind(RecordKind.periodDay, const []).withKind(
          RecordKind.symptom,
          [
            _note(
              'a',
              SymptomData(date: '2025-01-05', score: 7, where: 'Pelvis'),
            ),
          ],
        ),
      ).trimRight().split('\r\n')[1];
      expect(line, '2025-01-05,note,,7,,Pelvis,,,,,,');
    });

    test('every row has as many cells as the header (the seed record)', () {
      final b = sampleBuckets();
      final csv = recordsToCsv(b);
      // Quoted cells may hold commas and line breaks, so count with a small reader rather than split(',').
      var cells = 1, rows = 0, quoted = false;
      for (var i = 0; i < csv.length; i++) {
        final c = csv[i];
        if (c == '"') {
          quoted = !quoted;
        } else if (!quoted && c == ',') {
          cells++;
        } else if (!quoted && c == '\n') {
          expect(cells, recordsCsvColumns.length, reason: 'row $rows');
          cells = 1;
          rows++;
        }
      }
      expect(quoted, isFalse);
      expect(rows, 1 + b.symptom.length + b.periodDay.length);
    });
  });

  group('periodsToCsv', () {
    test(
      'one row per logged period, oldest first, with her own counts only',
      () {
        final csv = periodsToCsv(
          sampleBuckets()
              .withKind(RecordKind.symptom, [
                _note('n', SymptomData(date: '2026-08-02', worst: 9)),
              ])
              .withKind(RecordKind.periodDay, [
                for (final (i, d) in [
                  '2026-08-01',
                  '2026-08-02',
                  '2026-08-03',
                ].indexed)
                  _bleed(
                    'a$i',
                    PeriodDayData(
                      date: d,
                      status: i == 0 ? 'started' : 'ongoing',
                      flow: i == 0 ? 'Heavy' : 'Light',
                    ),
                  ),
                _bleed(
                  'b',
                  PeriodDayData(date: '2026-08-30', status: 'started'),
                ),
                // Spotting alone is not a period.
                _bleed(
                  'c',
                  PeriodDayData(date: '2026-08-15', status: 'spotting'),
                ),
              ]),
        );
        expect(csv.trimRight().split('\r\n'), [
          periodsCsvColumns.join(','),
          '2026-08-01,2026-08-03,3,"Heavy, Light",,9',
          '2026-08-30,2026-08-30,1,,29,',
        ]);
      },
    );

    test('nothing logged is the header row only', () {
      expect(
        periodsToCsv(sampleBuckets().withKind(RecordKind.periodDay, const [])),
        '${periodsCsvColumns.join(',')}\r\n',
      );
    });
  });

  group('careToCsv', () {
    test(
      'treatments, appointments and history, each oldest first; approximate dates say so',
      () {
        Rec<T> rec<T extends RecordData>(String id, T d) =>
            Rec<T>(id: id, data: d, createdAt: '2026-01-01T00:00:00.000Z');
        final csv = careToCsv(
          sampleBuckets()
              .withKind(RecordKind.medicine, [
                rec<MedicineData>(
                  'm',
                  MedicineData(
                    name: 'Naproxen',
                    dose: '500 mg',
                    started: '2025-03-01',
                    startedPrecision: 'month',
                    helped: 'A little',
                  ),
                ),
              ])
              .withKind(RecordKind.appointment, [
                rec<AppointmentData>(
                  'a2',
                  AppointmentData(
                    date: '2026-05-04',
                    who: 'Dr Patel',
                    outcomes: ['Referred', 'Told to come back'],
                    told: 'Likely "normal", wait',
                  ),
                ),
                rec<AppointmentData>(
                  'a1',
                  AppointmentData(date: '2026-01-10', who: 'GP'),
                ),
              ])
              .withKind(RecordKind.history, [
                rec<HistoryData>(
                  'h',
                  HistoryData(
                    type: 'Test or scan',
                    date: '2019-01-01',
                    datePrecision: 'year',
                    done: 'Ultrasound',
                  ),
                ),
              ]),
        );
        final lines = csv.trimRight().split('\r\n');
        expect(lines[0], careCsvColumns.join(','));
        expect(
          lines[1],
          'treatment,2025-03-01,month only,,,Naproxen,,500 mg,A little,,,,,,,,,',
        );
        expect(lines[2], 'appointment,2026-01-10,exact day,,,GP,,,,,,,,,,,,');
        expect(
          lines[3],
          'appointment,2026-05-04,exact day,,,Dr Patel,,,,,,,"Likely ""normal"", wait",,,'
          'Referred; Told to come back,,',
        );
        expect(
          lines[4],
          'health history,2019-01-01,year only,,,,Test or scan,,,,,,,Ultrasound,,,,',
        );
        expect(lines, hasLength(5));
      },
    );
  });
}
