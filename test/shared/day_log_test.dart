// What she entered on one date (packages/zeeba_shared … domain/period/day_log.dart): her own entries only.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<T> _r<T extends RecordData>(T data) =>
    Rec<T>(id: '${data.hashCode}', data: data, createdAt: 'now');

void main() {
  test('each kind of record lands on its day, once', () {
    final logs = dayLogs(
      Buckets(
        periodDay: [
          _r(PeriodDayData(date: '2026-12-01', flow: 'Heavy', note: 'Clots')),
          _r(PeriodDayData(date: '2026-12-02', status: 'spotting')),
          _r(PeriodDayData(date: '2026-12-03', flow: 'None')),
        ],
        symptom: [
          _r(SymptomData(date: '2026-12-01', worst: 4, fatigue: 6)),
          _r(
            SymptomData(
              date: '2026-12-01',
              words: 'Sharp',
              worst: 8,
              impacts: ['Broken sleep', 'Not sure'],
            ),
          ),
          _r(
            SymptomData(
              date: '2026-12-04',
              worst: 0,
              impacts: ['Nothing today'],
            ),
          ),
        ],
        medicine: [
          _r(MedicineData(name: 'Naproxen', started: '2026-12-02')),
          _r(
            MedicineData(
              name: 'The pill',
              started: '2026-12-01',
              startedPrecision: 'month',
            ),
          ),
        ],
        appointment: [
          _r(AppointmentData(date: '2026-12-05', seenBy: 'GP')),
          _r(AppointmentData(date: '2026-01-01', datePrecision: 'year')),
        ],
      ),
    );
    final d1 = logs['2026-12-01']!;
    expect(
      (d1.bleeding, d1.flow, d1.pain, d1.tiredness),
      (true, 'Heavy', 8, 6),
    );
    expect(d1.stopped, ['Broken sleep']); // "Not sure" is not an impact
    expect(d1.words, ['Clots', 'Sharp']);
    // A treatment started "around December" is on no day.
    expect(d1.params, [
      CycleParam.pain,
      CycleParam.tiredness,
      CycleParam.life,
      CycleParam.notes,
    ]);
    final d2 = logs['2026-12-02']!;
    expect((d2.bleeding, d2.spotting), (false, true));
    expect(d2.params, [CycleParam.care]);
    expect(logs['2026-12-03']!.bleeding, isFalse); // "no bleeding today"
    // "No pain" is an answer; "nothing today" did not get in the way.
    expect(logs['2026-12-04']!.pain, 0);
    expect(logs['2026-12-04']!.params, [CycleParam.pain]);
    expect(logs['2026-12-05']!.appointments, ['GP']);
    expect(logs.containsKey('2026-01-01'), isFalse);
  });
}
