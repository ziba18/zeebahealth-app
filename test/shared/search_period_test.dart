// A search finds a period as a whole (packages/zeeba_shared … domain/timeline/feed.dart, `searchFeed` and
// `searchRunReason`). Its days are one row of Records ("Period · 18–23 Sep"), so a word that is on some of the
// days must not leave a piece of the period in the list. Kept here, not in the package's own test folder,
// because the checks on GitHub run the tests in this folder.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

Rec<PeriodDayData> _day(
  String id,
  String date, {
  String status = 'ongoing',
  String? flow,
  String note = '',
}) => Rec<PeriodDayData>(
  id: id,
  data: PeriodDayData(
    date: date,
    status: status,
    isStart: status == 'started',
    flow: flow,
    note: note,
  ),
  createdAt: '${date}T09:00:00.000Z',
);

Rec<SymptomData> _note(String id, String date, String words) =>
    Rec<SymptomData>(
      id: id,
      data: SymptomData(date: date, words: words),
      createdAt: '${date}T09:00:00.000Z',
    );

/// A period of six days (18–23 Sep), a day of spotting by itself (12 Sep), a day of bleeding by itself
/// (2 Sep), a two-day period that ends in spotting (10–11 Aug), and a note.
List<FeedItem> _feed() => buildFeed(
  Buckets(
    periodDay: [
      _day('r1', '2026-09-18', status: 'started', flow: 'Heavy'),
      _day('r2', '2026-09-19', flow: 'Heavy', note: 'Clots this morning'),
      _day('r3', '2026-09-20', flow: 'Medium'),
      _day('r4', '2026-09-21', flow: 'Medium'),
      _day('r5', '2026-09-22', flow: 'Medium'),
      _day('r6', '2026-09-23', status: 'ended', flow: 'Light'),
      _day('s1', '2026-09-12', status: 'spotting'),
      _day('l1', '2026-09-02', status: 'started', flow: 'Medium'),
      _day('a1', '2026-08-10', status: 'started', flow: 'Light'),
      _day('a2', '2026-08-11', status: 'spotting'),
    ],
    symptom: [_note('n1', '2026-09-24', 'Slept badly')],
  ),
);

Set<String> _ids(List<FeedItem> items) => {for (final i in items) i.rec.id};

BleedingRunItem _run(List<FeedItem> found, String firstDay) =>
    mergeBleedingRuns(found)
        .whereType<BleedingRunItem>()
        .firstWhere((r) => r.start == firstDay);

void main() {
  const september = {'r1', 'r2', 'r3', 'r4', 'r5', 'r6'};

  test('a word that is on some of its days keeps the whole period', () {
    final found = searchFeed(_feed(), 'medium');
    // The six days of the period (three of them were medium) and the day by itself; nothing else.
    expect(_ids(found), {...september, 'l1'});
    // So the list shows the period as it does with no search, and never a piece of it.
    final list = mergeBleedingRuns(found);
    expect(list.whereType<BleedingRunItem>().single.days, hasLength(6));
    expect(list.whereType<BleedingItem>().single.rec.id, 'l1');
  });

  test('a day inside it finds the period', () {
    final found = searchFeed(_feed(), '21 sep');
    expect(_ids(found), september);
    // What matched was a date: the row has nothing of hers to add.
    expect(
      searchRunReason(
        _run(found, '2026-09-18'),
        '21 sep',
        'Period · 18–23 Sep',
      ),
      isNull,
    );
  });

  test('the row can say which day held the word', () {
    final feed = _feed();
    const title = 'Period · 18–23 Sep';
    final run = _run(feed, '2026-09-18');
    // The first day that holds it, oldest first.
    expect(searchRunReason(run, 'medium', title), (
      what: 'medium',
      day: '2026-09-20',
      words: '',
    ));
    expect(searchRunReason(run, 'heavy', title), (
      what: 'heavy',
      day: '2026-09-18',
      words: '',
    ));
    // The start of a word is enough, as it is for the search itself.
    expect(searchRunReason(run, 'lig', title), (
      what: 'light',
      day: '2026-09-23',
      words: '',
    ));
    // Words she wrote with a day (an old record): quoted as they are.
    expect(searchRunReason(run, 'clots', title), (
      what: '',
      day: '2026-09-19',
      words: 'Clots this morning',
    ));
    // The title already holds the word: nothing to add.
    expect(searchRunReason(run, 'period', title), isNull);
    expect(searchRunReason(run, 'sep', title), isNull);
  });

  test('spotting is found by its name, alone and inside a period', () {
    final found = searchFeed(_feed(), 'spotting');
    expect(_ids(found), {'s1', 'a1', 'a2'});
    final spot = found.whereType<BleedingItem>().firstWhere(
      (i) => i.rec.id == 's1',
    );
    // Its own row is named "Spotting": nothing to add there.
    expect(searchSnippet(spot, 'spotting', 'Spotting · Sat 12 Sep'), '');
    expect(
      searchRunReason(
        _run(found, '2026-08-10'),
        'spotting',
        'Period · 10–11 Aug',
      ),
      (what: 'spotting', day: '2026-08-11', words: ''),
    );
    // A day of bleeding is not spotting.
    expect(
      matchesSearch(
        searchText(BleedingItem(_day('x', '2026-09-02', flow: 'Medium'))),
        'spotting',
      ),
      isFalse,
    );
  });

  test(
    'a period is still found by what it is, and other records as before',
    () {
      final feed = _feed();
      expect(_ids(searchFeed(feed, 'period')), {
        ...september,
        's1',
        'l1',
        'a1',
        'a2',
      });
      expect(_ids(searchFeed(feed, 'slept')), {'n1'});
      expect(searchFeed(feed, 'zebra'), isEmpty);
      // Nothing typed: the feed as it is.
      expect(searchFeed(feed, '  '), same(feed));
    },
  );
}
