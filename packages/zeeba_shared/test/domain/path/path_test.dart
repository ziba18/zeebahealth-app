import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

PathAnswer pick(String a, [String? b]) => PathAnswer(picks: [a, ?b]);

/// One bleeding day on each of these dates.
List<Rec<PeriodDayData>> daysAt(List<String> dates) => [
  for (final d in dates)
    Rec<PeriodDayData>(
      id: d,
      data: PeriodDayData(date: d, status: 'ongoing', isStart: false),
      createdAt: '${d}T10:00:00.000Z',
    ),
];

List<Rec<PeriodDayData>> periodsAt(List<String> starts) => [
  for (final (i, s) in starts.indexed)
    for (var d = 0; d < 4; d++)
      Rec<PeriodDayData>(
        id: '$i-$d',
        data: PeriodDayData(
          date: addDays(s, d),
          status: d == 0 ? 'started' : 'ongoing',
          isStart: d == 0,
        ),
        createdAt: '${addDays(s, d)}T10:00:00.000Z',
      ),
];

void main() {
  group('the conversation', () {
    test('what she says decides what is asked next', () {
      PathAnswers a = {PathQ.periods: pick('stopped')};
      expect(pathRoute(a), isNot(contains(PathQ.cycle)));
      expect(pathOptions(PathQ.main, a), contains('flushes'));
      // Without periods nothing depends on when it comes, so it is not asked.
      a[PathQ.main] = pick('tired');
      a[PathQ.also] = pick('pain');
      expect(pathRoute(a), isNot(contains(PathQ.mainWhen)));
      expect(pathRoute(a), isNot(contains(PathQ.alsoWhen)));

      a = {PathQ.periods: pick('yes')};
      expect(pathRoute(a), contains(PathQ.cycle));
      a[PathQ.main] = pick('pain');
      expect(pathRoute(a), contains(PathQ.painWhen));
      a[PathQ.main] = pick('timing');
      expect(pathRoute(a), isNot(contains(PathQ.painWhen)));
      expect(pathRoute(a), isNot(contains(PathQ.alsoWhen)));
      a[PathQ.also] = pick('tired');
      expect(pathRoute(a), contains(PathQ.alsoWhen));
      expect(pathWhenAbout(PathQ.alsoWhen, a), PathFocus.tired);
    });

    test('four or five choices for every question she can tap', () {
      for (final p in ['yes', 'on_off', 'not_now', 'stopped']) {
        for (final m in PathFocus.values) {
          final a = {PathQ.periods: pick(p), PathQ.main: pick(m.name)};
          for (final q in pathRoute(a, askSetUp: true)) {
            if (q == PathQ.lastPeriod) continue;
            expect(pathOptions(q, a).length, inInclusiveRange(4, 5), reason: '$q');
          }
        }
      }
    });

    test('the name and the set-up questions only when asked for', () {
      expect(pathRoute({}, askName: true).first, PathQ.name);
      final a = {PathQ.periods: pick('yes')};
      expect(pathRoute(a), isNot(contains(PathQ.reminder)));
      expect(pathRoute(a, askSetUp: true).last, PathQ.reminder);
      expect(pathRoute(a, askSetUp: true), contains(PathQ.lastPeriod));
      expect(
        pathRoute({PathQ.periods: pick('stopped')}, askSetUp: true),
        isNot(contains(PathQ.lastPeriod)),
      );
    });

    test('answers survive storage', () {
      const a = PathAnswer(picks: ['tired'], words: 'so tired');
      final b = PathAnswer.fromJson(a.toJson())!;
      expect(b.picks, ['tired']);
      expect(b.words, 'so tired');
      expect(PathAnswer.fromJson('x'), isNull);
    });
  });

  test('her week: from the first answer, beside the week before', () {
    const today = '2026-09-24';
    final w = buildWeekAnswers(
      ['tired', 'mood', 'own:Knees'],
      {
        today: {'tired': 3},
        '2026-09-18': {'tired': 0},
        '2026-09-17': {'tired': 2, 'mood': 3},
      },
      today,
    );
    // Mood was not answered in these seven days, her own not at all.
    expect(w.map((r) => r.id), ['tired']);
    expect(w.single.levels, [0, null, null, null, null, null, 3]);
    expect((w.single.high, w.single.days), (1, 2));
    expect((w.single.highBefore, w.single.daysBefore), (1, 1));
    expect(buildWeekAnswers(['tired'], const {}, today), isEmpty);
  });

  group('typing', () {
    final yes = {PathQ.periods: pick('yes')};
    List<String> read(PathQ q, String t, [PathAnswers? a]) =>
        readTyped(q, t, a ?? yes).picks;

    test('cups and gaps are read as numbers', () {
      expect(read(PathQ.drinks, 'about four coffees'), ['3_4']);
      expect(read(PathQ.drinks, 'none'), ['none']);
      expect(read(PathQ.drinks, 'way too much'), ['5_plus']);
      expect(read(PathQ.cycle, 'every 6 weeks'), ['over_5']);
      expect(read(PathQ.cycle, '30 days'), ['4_5']);
      expect(read(PathQ.cycle, 'it’s different every time'), ['changes']);
    });

    test('several problems in one sentence, the first is the main one', () {
      expect(
        read(PathQ.main, 'My periods are irregular and I’m exhausted before'),
        ['timing', 'tired'],
      );
      expect(read(PathQ.main, 'no pain, just really heavy'), ['heavy']);
    });

    test('words that match nothing are kept, and are still an answer', () {
      final a = readTyped(PathQ.main, '  My knees click  ', yes);
      expect(a.picks, isEmpty);
      expect(a.words, 'My knees click');
      final plan = buildPathPlan({...yes, PathQ.main: a});
      expect(plan.ownWords, 'My knees click');
      expect(plan.lookOuts, isNotEmpty);
    });

    test('when it comes', () {
      expect(read(PathQ.alsoWhen, 'the week before my period every time'), [
        'before',
      ]);
      expect(read(PathQ.painWhen, 'before and during'), ['both']);
      expect(read(PathQ.periods, 'I don’t have them'), ['not_now']);
      expect(read(PathQ.periods, 'yes'), ['yes']);
      expect(read(PathQ.reminder, 'no thanks'), ['no']);
    });

    test('a day she typed', () {
      const today = '2026-09-24';
      expect(readTypedDay('yesterday', today), '2026-09-23');
      expect(readTypedDay('10 days ago', today), '2026-09-14');
      expect(readTypedDay('two weeks ago', today), '2026-09-10');
      expect(readTypedDay('12 September', today), '2026-09-12');
      expect(readTypedDay('Sept 3rd', today), '2026-09-03');
      expect(readTypedDay('12 December', today), '2025-12-12');
      expect(readTypedDay('12/9', today), '2026-09-12');
      expect(readTypedDay('31 February', today), isNull);
      expect(readTypedDay('a while back', today), isNull);
    });
  });

  group('the path', () {
    test('the owner’s own example', () {
      final p = buildPathPlan(previewPathAnswers);
      expect(p.main, PathFocus.timing);
      expect(p.focuses, [PathFocus.timing, PathFocus.tired, PathFocus.pain]);
      expect(p.beforePeriod, [PathFocus.tired]);
      expect(p.tracks, ['tired', 'drinks', 'hours', 'sleep']);
      expect(p.lookOuts.first, LookOut.painUrgent);
      expect(
        p.lookOuts,
        containsAll([LookOut.gaps, LookOut.tired, LookOut.diary]),
      );
    });

    test('never more than five daily questions, and links go to the NHS', () {
      final p = buildPathPlan({
        PathQ.periods: pick('yes'),
        PathQ.main: pick('tired'),
        PathQ.also: const PathAnswer(
          picks: ['mood', 'bloating', 'headache', 'skin', 'sleep'],
        ),
        PathQ.drinks: pick('5_plus'),
      });
      expect(p.tracks.length, maxTracks);
      for (final l in LookOut.values) {
        expect(l.url, startsWith('https://www.nhs.uk/'));
      }
    });
  });

  group('the next period', () {
    const today = '2026-09-24';
    test('from her own gaps: a range, never one day', () {
      final n = nextPeriodFrom(
        periodsAt(['2026-09-10', '2026-08-13', '2026-07-16']),
        today: today,
      );
      expect(n.from, NextPeriodFrom.logged);
      expect(n.gaps, [28, 28]);
      expect(n.earliest, '2026-10-06');
      expect(n.latest, '2026-10-10');
      expect(n.cycleDay, 15);
      expect(n.weekBeforeFrom, '2026-09-29');
      expect(n.later, isFalse);
    });

    test('uneven gaps give a wider range', () {
      final n = nextPeriodFrom(
        periodsAt(['2026-09-10', '2026-08-05', '2026-07-13']),
        today: today,
      );
      expect(n.gaps, [36, 23]);
      expect(n.earliest, '2026-10-03');
      expect(n.latest, '2026-10-16');
    });

    test('one period: only from the usual gap she gave, or no dates', () {
      final one = periodsAt(['2026-09-10']);
      final told = nextPeriodFrom(one, today: today, usual: '4_5');
      expect(told.from, NextPeriodFrom.told);
      expect(told.earliest, '2026-10-08');
      expect(told.latest, '2026-10-15');
      final none = nextPeriodFrom(one, today: today, usual: 'changes');
      expect(none.hasEstimate, isFalse);
      expect(none.morePeriods, 2);
      expect(nextPeriodFrom(const [], today: today).lastStart, isNull);
    });

    test('months she did not log are not a cycle; past the range is said', () {
      final n = nextPeriodFrom(
        periodsAt(['2026-08-01', '2026-07-04', '2026-06-06', '2026-01-01']),
        today: today,
      );
      expect(n.gaps, [28, 28]);
      expect(n.later, isTrue);
    });
  });

  group('slips in the record do not move the estimate by weeks', () {
    const today = '2026-09-24';
    List<String> period(String start, int days) => [
      for (var i = 0; i < days; i++) addDays(start, i),
    ];
    final logged = [
      ...period('2026-07-24', 5),
      ...period('2026-08-21', 5),
      ...period('2026-09-18', 6),
    ];
    final clean = nextPeriodFrom(daysAt(logged), today: today);

    void same(List<String> days) {
      final n = nextPeriodFrom(daysAt(days), today: today);
      expect(n.lastStart, '2026-09-18');
      expect(n.earliest, clean.earliest);
      expect(n.latest, clean.latest);
      expect(n.periods, 3);
    }

    test('a forgotten day in the middle of a period', () {
      same(logged.where((d) => d != '2026-09-20').toList());
    });

    test('one stray day between two periods', () {
      same([...logged, '2026-09-08']);
    });

    test('a first day logged today still counts as a period beginning', () {
      final n = nextPeriodFrom(
        daysAt([
          ...period('2026-07-10', 5),
          ...period('2026-08-07', 5),
          ...period('2026-09-04', 5),
          today,
        ]),
        today: today,
      );
      expect(n.lastStart, today);
    });

    test('someone who only ever logs the first day', () {
      final n = nextPeriodFrom(
        daysAt(['2026-09-10', '2026-08-13', '2026-07-16']),
        today: today,
      );
      expect(n.gaps, [28, 28]);
    });
  });

  test('patterns: the week before a period beside her other days', () {
    final periods = periodsAt(['2026-09-10', '2026-08-13']);
    final checks = <String, Map<String, int>>{
      for (var i = 1; i <= 4; i++)
        addDays('2026-09-10', -i): {'tired': 3, 'drinks': 2},
      for (var i = 10; i <= 14; i++)
        addDays('2026-09-10', -i): {'tired': 0, 'drinks': 0},
      // Two weeks into the cycle she is in: it may already be the week before.
      '2026-09-26': {'tired': 3, 'drinks': 0},
    };
    final p = buildPathPatterns(
      hasPeriods: true,
      tracks: ['tired', 'drinks', ownTracker('Knees')],
      withPain: false,
      checks: checks,
      symptoms: const [],
      periodDays: periods,
    );
    final before = p.firstWhere((x) => x.kind == PatternKind.beforePeriod);
    expect((before.inHigh, before.inDays), (4, 4));
    expect((before.otherHigh, before.otherDays), (0, 5));
    expect(before.ready, isTrue);
    final drinks = p.firstWhere((x) => x.kind == PatternKind.withDrinks);
    expect((drinks.inHigh, drinks.inDays), (4, 4));
    expect((drinks.otherHigh, drinks.otherDays), (1, 6));
  });

  test('anything she names can be tracked', () {
    final id = ownTracker('  My   knees ');
    expect(ownTrackerName(id), 'My knees');
    expect(isTracker(id), isTrue);
    expect(isTracker('tired'), isTrue);
    expect(isTracker('own:'), isFalse);
    expect(isTracker('gone'), isFalse);
  });

  test('the preview’s made-up answers show a pattern to look at', () {
    final days = sampleBuckets().periodDay;
    final plan = buildPathPlan(previewPathAnswers);
    final p = buildPathPatterns(
      hasPeriods: true,
      tracks: plan.tracks,
      withPain: true,
      checks: previewDayChecks(days, '2026-09-24'),
      symptoms: sampleBuckets().symptom,
      periodDays: days,
    );
    final tired = p.firstWhere(
      (x) => x.kind == PatternKind.beforePeriod && x.subject == 'tired',
    );
    expect(tired.ready, isTrue);
    expect(tired.inShare, greaterThan(tired.otherShare));
  });
}
