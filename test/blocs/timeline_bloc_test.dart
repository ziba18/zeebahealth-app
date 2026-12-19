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

  test('feed and groups are cached until the records or the search change', () {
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
    // Today is Thu 24 Sep 2026: the list is grouped by how long ago, newest first.
    expect(b.groups.first.label, 'Today');
    expect(b.groups.map((g) => g.label).take(4), [
      'Today',
      'Yesterday',
      'Previous 7 days',
      'Previous 30 days',
    ]);
    final groups = b.groups;
    expect(identical(groups, b.groups), isTrue);

    // A kind of entry is found by its name.
    b.setQuery('appointment');
    expect(identical(groups, b.groups), isFalse);
    final found = b.groups.expand((g) => g.items).toList();
    expect(found, isNotEmpty);
    expect(found.every((i) => i is AppointmentItem), isTrue);
    // The search is kept for the session (a new bloc reads it).
    expect(
      TimelineBloc(
        dm,
        records,
        UserBloc(dm),
        PeriodToolBloc(dm, records),
        session,
      ).query,
      'appointment',
    );
    records.records = records.records.withKind(
      RecordKind.appointment,
      const [],
    );
    records.notify();
    expect(b.groups, isEmpty);
  });

  test('the header button goes to the calendar and back to the list', () {
    final records = seeded();
    final session = TimelineSession();
    final b = TimelineBloc(
      dm,
      records,
      UserBloc(dm),
      PeriodToolBloc(dm, records),
      session,
    );
    expect(b.mode, TimelineMode.list);
    b.toggleCalendar();
    expect(b.mode, TimelineMode.month);
    expect(session.mode, TimelineMode.month);
    b.toggleCalendar();
    expect(b.mode, TimelineMode.list);
  });

  test('coming to Records from another tab starts it afresh: the list, no search, this month', () {
    final records = seeded();
    final session = TimelineSession();
    final b = TimelineBloc(
      dm,
      records,
      UserBloc(dm),
      PeriodToolBloc(dm, records),
      session,
    );
    var heard = 0;
    b.addListener(() => heard++);
    // As it opens there is nothing to put back, and nothing is rebuilt.
    b.startAfresh();
    expect(heard, 0);

    // She searched, went to the calendar, back two months and opened a day; then left for another tab.
    b
      ..setQuery('appointment')
      ..toggleCalendar()
      ..shiftMonth(-2)
      ..openDay('2026-07-14');
    expect(b.month0, 6);
    final all = heard;
    b.startAfresh();
    expect(heard, all + 1);
    expect(b.mode, TimelineMode.list);
    expect(session.mode, TimelineMode.list);
    expect(b.query, '');
    expect(b.day, isNull);
    // Today is Thu 24 Sep 2026.
    expect((b.monthYear, b.month0), (2026, 8));
    // Everything is in the list again, newest first.
    expect(b.groups.first.label, 'Today');
    expect(b.groups.expand((g) => g.items).length, greaterThan(5));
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
