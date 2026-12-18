import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/period_tracker_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/timeline_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  setUp(() async {
    SharedEnv.init(apiUrl: 'http://test', isPreview: true);
    dm = await testDataManager();
  });
  tearDown(disposeTestStorage);

  RecordsBloc seeded() => RecordsBloc(dm)
    ..records = sampleBuckets()
    ..loadedFor = 'u1';

  test('feed and groups are cached until the records or the filter change', () {
    final records = seeded();
    final session = TimelineSession();
    final b = TimelineBloc(
      dm,
      records,
      UserBloc(dm),
      PeriodToolBloc(dm, records),
      session,
    );
    final feed = b.feed;
    expect(identical(feed, b.feed), isTrue);
    expect(b.groups.first.label, 'This week');
    final groups = b.groups;
    b.setFilter(TimelineFilter.appointments);
    expect(identical(groups, b.groups), isFalse);
    expect(
      b.groups.expand((g) => g.items).every((i) => i is AppointmentItem),
      isTrue,
    );
    // The choice is kept for the session (a new bloc reads it).
    expect(
      TimelineBloc(
        dm,
        records,
        UserBloc(dm),
        PeriodToolBloc(dm, records),
        session,
      ).filter,
      TimelineFilter.appointments,
    );
    records.records = records.records.withKind(
      RecordKind.appointment,
      const [],
    );
    records.notify();
    expect(b.groups, isEmpty);
  });

  test('calendar marks: bleeding, none-flow, notes and worst', () {
    final records = seeded();
    records.records = records.records.withKind(RecordKind.periodDay, [
      ...records.records.periodDay,
      Rec<PeriodDayData>(
        id: 'x',
        data: PeriodDayData(date: '2026-09-05', status: 'spotting'),
        createdAt: 't',
      ),
    ]);
    final b = TimelineBloc(
      dm,
      records,
      UserBloc(dm),
      PeriodToolBloc(dm, records),
      TimelineSession(),
    );
    expect(b.marks['2026-09-18']!.bleeding, DayBleeding.bleeding);
    expect(b.marks['2026-09-05']!.bleeding, DayBleeding.spotting);
    expect(b.marks['2026-09-24']!.notes, 1);
    expect(b.marks['2026-09-24']!.worst, 9);
    expect(b.monthCounts.bleedingDays, 6);
    expect(b.monthCounts.spottingDays, 1);
  });

  test('period tracker: a calendar tap asks for the log page; a day that has '
      'not come yet does nothing', () {
    final records = seeded();
    final t = PeriodTrackerBloc(dm, records, PeriodToolBloc(dm, records));
    expect(t.periods.first.start, '2026-09-18');
    expect(t.openDay('2026-09-30'), isFalse); // future (today = 24 Sep)
    expect(t.sheetFor, isNull);
    expect(t.openDay('2026-09-10'), isTrue);
    expect(t.sheetFor, '2026-09-10');
    t.closeSheet();
    // The calendar draws what is on her record: asking for a day marks nothing.
    expect(t.marks['2026-09-10']?.bleeding, isNull);
    expect(t.marks['2026-09-20']?.bleeding, isNotNull);
  });
}
