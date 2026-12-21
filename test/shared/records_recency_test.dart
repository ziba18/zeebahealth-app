// How the Records list is grouped (packages/zeeba_shared … domain/timeline/feed.dart, `groupFeedByRecency`): by
// how long ago, the way a chat history is (owner, 18 Dec 2026). Kept here, not in the package's own test folder,
// because the checks on GitHub run the tests in this folder.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<SymptomData> _note(String id, String date) => Rec<SymptomData>(
  id: id,
  data: SymptomData(date: date, words: 'A note'),
  createdAt: '${date}T09:00:00.000Z',
);

Rec<AppointmentData> _appointment(
  String id,
  String date, [
  String precision = 'exact',
]) => Rec<AppointmentData>(
  id: id,
  data: AppointmentData(date: date, datePrecision: precision, who: 'Clinic'),
  createdAt: '2026-09-01T09:00:00.000Z',
);

Rec<PeriodDayData> _bleeding(String id, String date) => Rec<PeriodDayData>(
  id: id,
  data: PeriodDayData(date: date, status: 'ongoing', flow: 'Medium'),
  createdAt: '${date}T09:00:00.000Z',
);

String _id(ListItem i) => switch (i) {
  FeedItem(:final rec) => rec.id,
  BleedingRunItem(:final days) => 'run:${days.first.id}-${days.last.id}',
};

void main() {
  const today = '2026-09-24';

  test('labels by how long ago, in the order of the list', () {
    final feed = buildFeed(
      Buckets(
        symptom: [
          _note('today', '2026-09-24'),
          _note('yesterday', '2026-09-23'),
          _note('two-days', '2026-09-22'),
          _note('seven-days', '2026-09-17'),
          _note('eight-days', '2026-09-16'),
          _note('thirty-days', '2026-08-25'),
          _note('thirty-one-days', '2026-08-24'),
          _note('last-year', '2025-12-31'),
        ],
        appointment: [
          _appointment('next-month', '2026-10-06'),
          _appointment('around-august', '2026-08-01', 'month'),
          _appointment('around-2019', '2019-01-01', 'year'),
        ],
      ),
    );
    final groups = groupFeedByRecency(feed, today);
    expect(
      {
        for (final g in groups) g.label: [for (final i in g.items) _id(i)],
      },
      {
        // An appointment that has not happened yet is first, under its own label.
        'Coming up': ['next-month'],
        'Today': ['today'],
        'Yesterday': ['yesterday'],
        'Previous 7 days': ['two-days', 'seven-days'],
        'Previous 30 days': ['eight-days', 'thirty-days'],
        // Older than 30 days: a month at a time. "Around August" has no day, and sits with its month.
        'August': ['thirty-one-days', 'around-august'],
        // Another year: the month says which year.
        'December 2025': ['last-year'],
        // Only a year is known: the year alone.
        '2019': ['around-2019'],
      },
    );
    expect(groups.map((g) => g.label).toList(), [
      'Coming up',
      'Today',
      'Yesterday',
      'Previous 7 days',
      'Previous 30 days',
      'August',
      'December 2025',
      '2019',
    ]);
    // The rows under these two labels do not repeat the day.
    expect(
      groups.where((g) => recencyDayGroups.contains(g.key)).map((g) => g.label),
      ['Today', 'Yesterday'],
    );
  });

  test('an approximate date this month keeps its month: it is never put on a made-up day', () {
    final groups = groupFeedByRecency(
      buildFeed(
        Buckets(
          symptom: [_note('exact', '2026-09-10')],
          appointment: [
            _appointment('around-september', '2026-09-01', 'month'),
          ],
        ),
      ),
      today,
    );
    expect(
      {
        for (final g in groups) g.label: [for (final i in g.items) _id(i)],
      },
      {
        'Previous 30 days': ['exact'],
        'September': ['around-september'],
      },
    );
  });

  // Owner, 21 Dec 2026: a period's row moves to the top by its newest day, as a chat does in ChatGPT.
  test('a run of bleeding days is one line, where its newest day is', () {
    final feed = buildFeed(
      Buckets(
        symptom: [_note('n', '2026-09-23')],
        periodDay: [
          for (final d in ['18', '19', '20', '21', '22', '23'])
            _bleeding('b$d', '2026-09-$d'),
        ],
      ),
    );
    final groups = groupFeedByRecency(mergeBleedingRuns(feed), today);
    expect(
      {
        for (final g in groups) g.label: [for (final i in g.items) _id(i)],
      },
      {
        'Yesterday': ['n', 'run:b18-b23'],
      },
    );
  });

  test(
    'a period still being logged today sits under Today, not where it began',
    () {
      final feed = buildFeed(
        Buckets(
          symptom: [_note('older', '2026-09-20')],
          periodDay: [
            for (final d in [
              '16',
              '17',
              '18',
              '19',
              '20',
              '21',
              '22',
              '23',
              '24',
            ])
              _bleeding('b$d', '2026-09-$d'),
          ],
        ),
      );
      final groups = groupFeedByRecency(mergeBleedingRuns(feed), today);
      expect(
        {
          for (final g in groups) g.label: [for (final i in g.items) _id(i)],
        },
        {
          'Today': ['run:b16-b24'],
          'Previous 7 days': ['older'],
        },
      );
    },
  );

  test('nothing recorded: no groups', () {
    expect(groupFeedByRecency(const [], today), isEmpty);
  });
}
