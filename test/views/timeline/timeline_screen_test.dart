import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/timeline_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/timeline/entry_card.dart';

import '../../support/fakes.dart';
import 'timeline_harness.dart';

Future<void> _mode(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  group('Notes list', () {
    testWidgets(
      'renders the seed grouped by week, newest first, with the 14-day strip',
      (tester) async {
        await setUpTimeline(tester);
        locator<TimelineSession>().mode = TimelineMode.list;
        await pumpTimeline(tester, Routes.timeline);

        expect(find.text('Records'), findsWidgets);
        // Today is Thu 24 Sep 2026: the newest group is this week, then the week before.
        expect(find.text('This week'), findsOneWidget);
        expect(find.text('Last 14 days'), findsOneWidget);
        // Her words, verbatim, in the serif quote.
        expect(
          find.text(
            '“Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired.”',
          ),
          findsOneWidget,
        );
        // Six consecutive bleeding days show as one run card, in the week the period began.
        await _scrollTo(tester, find.textContaining('18–23 Sep · 6 days'));
        expect(find.text('Last week'), findsOneWidget);
        expect(find.textContaining('18–23 Sep · 6 days'), findsOneWidget);
      },
    );

    testWidgets(
      'each filter shows the right items, and an empty filter says so',
      (tester) async {
        await setUpTimeline(tester);
        locator<TimelineSession>().mode = TimelineMode.list;
        await pumpTimeline(tester, Routes.timeline);

        await tester.ensureVisible(find.text('Appointments'));

        await tester.pumpAndSettle();

        await tester.tap(find.text('Appointments'));
        await tester.pumpAndSettle();
        expect(find.text('Specialist clinic'), findsOneWidget);
        expect(
          find.byType(EntryCard).evaluate().every((e) {
            final item = (e.widget as EntryCard).item;
            return item is AppointmentItem;
          }),
          isTrue,
        );
        // The 14-day strip only shows with symptom notes on the list.
        expect(find.text('Last 14 days'), findsNothing);

        await tester.ensureVisible(find.text('Bleeding').first);

        await tester.pumpAndSettle();

        await tester.tap(find.text('Bleeding').first);
        await tester.pumpAndSettle();
        final kinds = find
            .byType(EntryCard)
            .evaluate()
            .map((e) => (e.widget as EntryCard).item.runtimeType)
            .toSet();
        expect(
          kinds.every((k) => k == BleedingRunItem || k == BleedingItem),
          isTrue,
        );
        expect(kinds, isNotEmpty);

        await tester.ensureVisible(find.text('Bowel or bladder'));

        await tester.pumpAndSettle();

        await tester.tap(find.text('Bowel or bladder'));
        await tester.pumpAndSettle();
        expect(find.textContaining('opened my bowels'), findsOneWidget);
      },
    );

    testWidgets('empty filter text', (tester) async {
      await setUpTimeline(
        tester,
        records: Buckets(
          symptom: [note('n1', '2026-09-20', 'A dull ache.', worst: 4)],
        ),
      );
      locator<TimelineSession>().mode = TimelineMode.list;
      await pumpTimeline(tester, Routes.timeline);

      // Area chips only appear once a note belongs to them.
      expect(find.text('Tiredness'), findsNothing);
      for (final (chip, text) in [
        ('Appointments', 'No appointments yet.'),
        ('Treatments', 'No treatments yet.'),
        ('Health history', 'No health history yet.'),
        ('Bleeding', 'No bleeding logged yet.'),
      ]) {
        // The filters are one row that scrolls sideways.
        await tester.ensureVisible(find.text(chip));
        await tester.pumpAndSettle();
        await tester.tap(find.text(chip));
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget, reason: chip);
      }
    });

    testWidgets('a note waiting in the outbox shows as pending', (
      tester,
    ) async {
      await setUpTimeline(
        tester,
        records: Buckets(
          symptom: [
            note('pending-1', '2026-09-24', 'Written offline.', pending: true),
          ],
        ),
      );
      locator<TimelineSession>().mode = TimelineMode.list;
      await pumpTimeline(tester, Routes.timeline);
      expect(
        find.text('Saved on this phone · will send when you’re online'),
        findsOneWidget,
      );
    });

    testWidgets(
      'no records: Wren points to Today, and the header has no second Add button',
      (tester) async {
        await setUpTimeline(tester, records: const Buckets());
        locator<TimelineSession>().mode = TimelineMode.list;
        final router = await pumpTimeline(tester, Routes.timeline);
        expect(find.text('Your evidence starts on Today.'), findsOneWidget);
        expect(find.text('Add a note'), findsNothing);
        await tester.tap(find.text('Go to Today'));
        await tester.pumpAndSettle();
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          Routes.today,
        );
      },
    );

    testWidgets('a card opens its detail', (tester) async {
      await setUpTimeline(tester);
      locator<TimelineSession>().mode = TimelineMode.list;
      await pumpTimeline(tester, Routes.timeline);
      await _scrollTo(tester, find.text('Specialist clinic'));
      await tester.tap(find.text('Specialist clinic'));
      await tester.pumpAndSettle();
      expect(
        find.text('RECORD appointments seed-appointment-4'),
        findsOneWidget,
      );
    });

    testWidgets('renders at 320 wide without overflow', (tester) async {
      await setUpTimeline(tester);
      locator<TimelineSession>().mode = TimelineMode.list;
      await pumpTimeline(tester, Routes.timeline, width: 320);
      expect(tester.takeException(), isNull);
      // Narrow: the strip drops to the last 7 days.
      expect(find.text('Last 7 days'), findsOneWidget);
      await _mode(tester, 'Summary');
      expect(tester.takeException(), isNull);
      await _mode(tester, 'Month');
      expect(tester.takeException(), isNull);
    });
  });

  group('Diary day', () {
    testWidgets(
      'health history (a test, a scan, what a doctor said) is on its day and on the list',
      (tester) async {
        await setUpTimeline(
          tester,
          records: Buckets(
            symptom: [
              note('n1', '2026-09-24', 'Sharp pain on the left.', worst: 7),
            ],
            history: [
              Rec<HistoryData>(
                id: 'h1',
                data: HistoryData(
                  type: 'Test or scan',
                  date: '2026-09-24',
                  done: 'Ultrasound',
                  result: 'Nothing was found.',
                ),
                createdAt: '2026-09-24T10:00:00.000Z',
              ),
              Rec<HistoryData>(
                id: 'h2',
                data: HistoryData(
                  type: 'Procedure or surgery',
                  date: '2020-06-01',
                  datePrecision: 'month',
                  done: 'A procedure for the fibroids',
                ),
                createdAt: '2026-09-01T10:00:00.000Z',
              ),
            ],
          ),
        );
        await pumpTimeline(tester, Routes.timeline);

        // The day page: in its own section, with what she wrote.
        expect(find.text('Test or scan'), findsOneWidget);
        expect(
          find.text('Ultrasound · Nothing was found.'),
          findsOneWidget,
        );
        // An approximate date ("around June 2020") is not a day: that one is on the list only.
        expect(find.text('Procedure or surgery'), findsNothing);

        await _mode(tester, 'All');
        await tester.ensureVisible(find.text('Health history'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Health history'));
        await tester.pumpAndSettle();
        final cards = find.byType(EntryCard).evaluate().toList();
        expect(cards.length, 2);
        expect(
          cards.every((e) => (e.widget as EntryCard).item is HistoryItem),
          isTrue,
        );
        expect(find.text('Procedure or surgery'), findsOneWidget);

        await tester.tap(find.text('Test or scan'));
        await tester.pumpAndSettle();
        expect(find.text('RECORD history h1'), findsOneWidget);
      },
    );

    testWidgets(
      'opens on today with a section per kind, and the arrows move a day at a time',
      (tester) async {
        await setUpTimeline(
          tester,
          records: Buckets(
            symptom: [
              note('n1', '2026-09-24', 'Sharp pain on the left.', worst: 7),
              note('n2', '2026-09-23', 'A dull ache.', worst: 4),
            ],
          ),
        );
        await pumpTimeline(tester, Routes.timeline);

        expect(locator<TimelineSession>().mode, TimelineMode.day);
        expect(find.text('Today'), findsOneWidget);
        for (final section in [
          'Pain and symptoms',
          'Bleeding',
          'Medicines',
          'Appointments',
          'Health history',
        ]) {
          expect(find.text(section), findsOneWidget);
        }
        expect(find.textContaining('Sharp pain on the left.'), findsOneWidget);
        // Four sections are empty and say so.
        expect(find.text('Nothing yet'), findsNWidgets(4));
        // One way to add to the day (pain, bleeding, a note): the log page. Medicines, Appointments and Health
        // history are forms of their own and keep their Add. The header has no Add: the + in the bar is on
        // every tab.
        expect(find.text('Log this day'), findsOneWidget);
        expect(find.text('Add'), findsNWidgets(3));
        // Today is the last day: no going into the future.
        expect(find.bySemanticsLabel('Day after'), findsOneWidget);
        expect(find.text('Back to today'), findsNothing);

        await tester.tap(find.bySemanticsLabel('Day before'));
        await tester.pumpAndSettle();
        expect(find.text('Yesterday'), findsOneWidget);
        expect(find.textContaining('A dull ache.'), findsOneWidget);
        expect(find.textContaining('Sharp pain on the left.'), findsNothing);

        await tester.tap(find.text('Back to today'));
        await tester.pumpAndSettle();
        expect(find.text('Today'), findsOneWidget);

        // The row of days: tapping a day opens it.
        final yesterday = formatDay(addDays(todayKey(), -1));
        await tester.tap(find.bySemanticsLabel(RegExp('^$yesterday')));
        await tester.pumpAndSettle();
        expect(find.text('Yesterday'), findsOneWidget);
        expect(find.textContaining('A dull ache.'), findsOneWidget);

        // Search is at the top of Records in every view: words in it show the matching records, whatever the
        // view; clearing it brings the view back.
        await tester.enterText(find.byType(EditableText), 'sharp');
        await tester.pumpAndSettle();
        expect(find.textContaining('Sharp pain on the left.'), findsOneWidget);
        expect(find.textContaining('A dull ache.'), findsNothing);
        expect(find.text('Pain and symptoms'), findsNothing);
        await tester.enterText(find.byType(EditableText), 'zzzz');
        await tester.pumpAndSettle();
        expect(find.text('Nothing matches “zzzz”.'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Clear search'));
        await tester.pumpAndSettle();
        expect(find.text('Pain and symptoms'), findsOneWidget);
        locator<TimelineSession>().query = '';
      },
    );
  });

  group('Overview', () {
    testWidgets('counts for 4 weeks, then 12 weeks', (tester) async {
      await setUpTimeline(tester);
      locator<TimelineSession>().mode = TimelineMode.patterns;
      await pumpTimeline(tester, Routes.timeline);
      // Overview is the default view.
      expect(find.textContaining('of the last 28 days.'), findsOneWidget);
      expect(find.text('Days with symptoms, by week'), findsOneWidget);
      await tester.tap(find.text('Last 12 weeks'));
      await tester.pumpAndSettle();
      expect(find.textContaining('of the last 84 days.'), findsOneWidget);
      expect(find.textContaining('of the last 28 days.'), findsNothing);
    });

    testWidgets('a card opens Notes filtered to what it counts', (
      tester,
    ) async {
      await setUpTimeline(tester);
      locator<TimelineSession>().mode = TimelineMode.patterns;
      await pumpTimeline(tester, Routes.timeline);
      await _scrollTo(tester, find.text('Where you felt it'));
      await tester.tap(find.text('Where you felt it'));
      await tester.pumpAndSettle();
      expect(locator<TimelineSession>().mode, TimelineMode.list);
      expect(locator<TimelineSession>().filter, TimelineFilter.symptoms);
      expect(
        find
            .byType(EntryCard)
            .evaluate()
            .every((e) => (e.widget as EntryCard).item is SymptomItem),
        isTrue,
      );
    });

    testWidgets(
      'too early: under 7 days of notes, Wren says when charts appear',
      (tester) async {
        await setUpTimeline(
          tester,
          records: Buckets(
            symptom: [note('n1', '2026-09-20', 'A dull ache.', worst: 4)],
          ),
        );
        locator<TimelineSession>().mode = TimelineMode.patterns;
        await pumpTimeline(tester, Routes.timeline);
        expect(
          find.text('Charts appear after 7 days of notes.'),
          findsOneWidget,
        );
        expect(find.text('So far: notes on 1 day.'), findsOneWidget);
      },
    );
  });

  group('Calendar', () {
    testWidgets(
      'marks bleeding, spotting and note days, and a tap opens the day sheet',
      (tester) async {
        final records = sampleBuckets();
        await setUpTimeline(
          tester,
          records: records.withKind(RecordKind.periodDay, [
            ...records.periodDay,
            periodDay('sp1', '2026-09-10', status: 'spotting'),
          ]),
        );
        locator<TimelineSession>().mode = TimelineMode.month;
        final semantics = tester.ensureSemantics();
        await pumpTimeline(tester, Routes.timeline);

        expect(find.text('September 2026'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp(r'^Fri 18 Sep 2026, bleeding logged')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp(r'^Thu 10 Sep 2026, spotting logged')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Wed 2 Sep 2026, 1 note, at worst 8 out of 10'),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp(r'^Thu 24 Sep 2026, today')),
          findsOneWidget,
        );
        // Notes on 10 days, bleeding on 6, spotting on 1 this month.
        expect(find.textContaining('Bleeding on 6 days.'), findsOneWidget);
        expect(find.textContaining('Spotting on 1 day.'), findsOneWidget);
        // The tool was never asked about and she has period days: the tracker button shows.
        expect(find.text('Period tracker'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('day-2026-09-02')));
        await tester.pumpAndSettle();
        expect(find.text('Wed 2 Sep'), findsOneWidget);
        // One button for the day, not one for a note and one for bleeding.
        expect(find.text('Log this day'), findsOneWidget);
        expect(find.text('Add a note for this day'), findsNothing);
        expect(find.text('Add bleeding'), findsNothing);
        expect(
          find.textContaining('Sharp pain across my lower belly.'),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );

    testWidgets('the period tracker button is hidden when the tool is off', (
      tester,
    ) async {
      await setUpTimeline(tester);
      await tester.runAsync(() async {
        locator<PeriodToolBloc>().set(false);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      locator<TimelineSession>().mode = TimelineMode.month;
      await pumpTimeline(tester, Routes.timeline);
      expect(find.text('Add bleeding'), findsNothing);
      expect(find.text('Period tracker'), findsNothing);
    });

    testWidgets(
      'the filter draws one layer at a time and every day still opens in full',
      (tester) async {
        await setUpTimeline(tester);
        locator<TimelineSession>().mode = TimelineMode.month;
        final semantics = tester.ensureSemantics();
        await pumpTimeline(tester, Routes.timeline);
        // All, by default: the bleeding day and the note day both read in full.
        expect(
          find.bySemanticsLabel(RegExp(r'^Fri 18 Sep 2026, bleeding logged')),
          findsOneWidget,
        );

        await tester.tap(find.text('Pain'));
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Wed 2 Sep 2026, at worst 8 out of 10$'),
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('bleeding logged')), findsNothing);

        await tester.tap(find.text('Bleeding').first);
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel(RegExp(r'^Fri 18 Sep 2026, bleeding logged$')),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('at worst')), findsNothing);
        // The month's sentence still counts everything she recorded.
        expect(find.textContaining('Bleeding on 6 days.'), findsOneWidget);

        // A note day is not drawn now, but it still opens with her note in it.
        await tester.tap(find.byKey(const ValueKey('day-2026-09-02')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Sharp pain across my lower belly.'),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'the Cycle layer counts her days from each logged start; nothing is drawn after today',
      (tester) async {
        // Seed: a period logged 18–23 Sep 2026; today is Thu 24 Sep.
        await setUpTimeline(tester);
        locator<TimelineSession>().mode = TimelineMode.month;
        final semantics = tester.ensureSemantics();
        await pumpTimeline(tester, Routes.timeline);
        // The fifth chip can sit past the edge of the scrolling row.
        await tester.ensureVisible(find.text('Cycle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cycle'));
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(
            RegExp(
              r'^Fri 18 Sep 2026, bleeding logged, day 1 of your cycle, '
              r'in a textbook 28-day cycle this falls in the period phase$',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            RegExp(
              r'^Thu 24 Sep 2026, today, day 7 of your cycle, .*follicular phase$',
            ),
          ),
          findsOneWidget,
        );
        // Tomorrow has no cycle day: her count stops at today, and nothing after it is estimated.
        expect(
          find.bySemanticsLabel(RegExp(r'^Fri 25 Sep 2026.*cycle')),
          findsNothing,
        );
        expect(find.bySemanticsLabel(RegExp('estimated')), findsNothing);
        expect(find.textContaining('Estimated'), findsNothing);
        expect(find.text('Follicular'), findsOneWidget);
        expect(
          find.textContaining('Don’t use it to plan or avoid pregnancy.'),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'the Cycle layer is not offered while the period tracker is off',
      (tester) async {
        await setUpTimeline(tester);
        await tester.runAsync(() async {
          locator<PeriodToolBloc>().set(false);
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        locator<TimelineSession>().mode = TimelineMode.month;
        await pumpTimeline(tester, Routes.timeline);
        expect(find.text('Pain'), findsOneWidget);
        expect(find.text('Cycle'), findsNothing);
      },
    );

    testWidgets('a day with nothing on it says so', (tester) async {
      await setUpTimeline(tester);
      locator<TimelineSession>().mode = TimelineMode.month;
      await pumpTimeline(tester, Routes.timeline);
      await tester.tap(find.byKey(const ValueKey('day-2026-09-01')));
      await tester.pumpAndSettle();
      expect(find.text('Nothing recorded on this day.'), findsOneWidget);
    });
  });
}
