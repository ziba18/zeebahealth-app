import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/timeline_bloc.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/kit/kit.dart' show ZIconButton;
import 'package:zeebahealth/views/components/timeline/entry_card.dart';
import 'package:zeebahealth/views/components/timeline/history_row.dart';

import '../../support/fakes.dart';
import 'timeline_harness.dart';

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

  group('Records list', () {
    testWidgets(
      'one list, newest first: one label, then one plain line per entry',
      (tester) async {
        await setUpTimeline(tester);
        await pumpTimeline(tester, Routes.timeline);

        // The list is the page: it is what Records opens on.
        expect(locator<TimelineSession>().mode, TimelineMode.list);
        expect(find.text('Records'), findsWidgets);
        // One label over the whole list, as over ChatGPT's list of chats. No label per day, week or month.
        expect(find.text('Newest first'), findsOneWidget);
        for (final gone in [
          'Today',
          'Yesterday',
          'Previous 7 days',
          'Previous 30 days',
        ]) {
          expect(find.text(gone), findsNothing, reason: gone);
        }
        // Her words are the title of the row: the first sentence, and nothing at the end of the row.
        expect(
          find.text('Very sharp pain across my lower belly'),
          findsOneWidget,
        );
        expect(find.textContaining('· pain'), findsNothing);
        expect(find.textContaining('24 Sep'), findsNothing);
        // The day and the number are still read out (today is Thu 24 Sep 2026).
        expect(
          find.bySemanticsLabel(
            RegExp(
              r'Very sharp pain across my lower belly\. Thu 24 Sep\. 9 out of 10',
            ),
          ),
          findsOneWidget,
        );
        // An appointment today is a row like any other.
        expect(find.text('Specialist clinic'), findsOneWidget);

        // Six bleeding days in a row are one line, named by its days.
        await _scrollTo(tester, find.text('Period · 18–23 Sep'));
        expect(
          find.bySemanticsLabel(RegExp(r'Period · 18–23 Sep\. 6 days')),
          findsOneWidget,
        );

        // Years back is further down the same list.
        await _scrollTo(tester, find.text('Hospital clinic'));
        expect(find.text('Hospital clinic'), findsOneWidget);
      },
    );

    testWidgets(
      'no cards, no row of filters, no day page: the scattered lists are gone',
      (tester) async {
        await setUpTimeline(tester);
        await pumpTimeline(tester, Routes.timeline);
        expect(find.byType(EntryCard), findsNothing);
        expect(find.byType(HistoryRow), findsWidgets);
        for (final gone in [
          'Day',
          'Month',
          'All',
          'Symptoms',
          'Appointments',
          'Treatments',
          'Last 14 days',
          'Pain and symptoms',
          'This week',
          'Summary',
          'Days with symptoms, by week',
        ]) {
          expect(find.text(gone), findsNothing, reason: gone);
        }
      },
    );

    testWidgets(
      'search: words from a note, the name of a kind of entry, and nothing found',
      (tester) async {
        await setUpTimeline(
          tester,
          records: Buckets(
            symptom: [
              note('n1', '2026-09-24', 'Sharp pain on the left.', worst: 7),
              note('n2', '2026-09-23', 'A dull ache.', worst: 4),
            ],
            appointment: [
              Rec<AppointmentData>(
                id: 'a1',
                data: AppointmentData(date: '2026-09-22', who: 'GP surgery'),
                createdAt: '2026-09-22T10:00:00.000Z',
              ),
            ],
          ),
        );
        await pumpTimeline(tester, Routes.timeline);
        expect(find.byType(HistoryRow), findsNWidgets(3));

        await tester.enterText(find.byType(EditableText), 'sharp');
        await tester.pumpAndSettle();
        expect(find.text('Sharp pain on the left'), findsOneWidget);
        expect(find.text('A dull ache'), findsNothing);
        expect(find.text('GP surgery'), findsNothing);

        // A kind of entry is found by its name: this is what the row of filter chips was for.
        await tester.enterText(find.byType(EditableText), 'appointment');
        await tester.pumpAndSettle();
        expect(find.text('GP surgery'), findsOneWidget);
        expect(find.byType(HistoryRow), findsOneWidget);

        await tester.enterText(find.byType(EditableText), 'zzzz');
        await tester.pumpAndSettle();
        expect(find.text('Nothing matches “zzzz”.'), findsOneWidget);
        expect(find.byType(HistoryRow), findsNothing);

        await tester.tap(find.bySemanticsLabel('Clear search'));
        await tester.pumpAndSettle();
        expect(find.byType(HistoryRow), findsNWidgets(3));
        locator<TimelineSession>().query = '';
      },
    );

    testWidgets(
      'a row is its title alone; the day and the number are read out, not drawn',
      (tester) async {
        await setUpTimeline(
          tester,
          records: Buckets(
            symptom: [
              note('n1', '2026-09-24', 'Sharp pain on the left.', worst: 7),
              note('n3', '2026-09-20', 'It woke me up. Twice.', worst: 8),
              note('n4', '2026-09-20', '', worst: 5, zones: ['Lower tummy']),
              note('n5', '2026-09-19', 'Could not eat.'),
              note(
                'n6',
                '2026-09-18',
                'A dragging ache low down that would not ease whatever I tried all day',
                worst: 6,
              ),
            ],
          ),
        );
        await pumpTimeline(tester, Routes.timeline);

        // The first sentence of her words.
        expect(find.text('Sharp pain on the left'), findsOneWidget);
        expect(find.text('It woke me up'), findsOneWidget);
        expect(find.text('Could not eat'), findsOneWidget);
        // A long sentence is cut between words, and says so.
        expect(
          find.text('A dragging ache low down that would not ease whatever I…'),
          findsOneWidget,
        );
        // A number saved without words is the number and where it was.
        expect(find.text('Pain 5/10 · Lower tummy'), findsOneWidget);
        // Nothing else is drawn on a row: no day, no time, no number at its end.
        expect(find.textContaining('Sep'), findsNothing);
        expect(find.textContaining('8/10'), findsNothing);
        // A screen reader still gets the day and the number.
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Note\. It woke me up\. Sun 20 Sep\. 8 out of 10$'),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            RegExp(r'Pain 5/10 · Lower tummy\. Sun 20 Sep\. 5 out of 10$'),
          ),
          findsOneWidget,
        );
        // No number: the day alone. Nothing is made up.
        expect(
          find.bySemanticsLabel(RegExp(r'^Note\. Could not eat\. Sat 19 Sep$')),
          findsOneWidget,
        );

        expect(titleFromWords('One. Two.'), 'One');
        expect(titleFromWords('No full stop'), 'No full stop');
        expect(titleFromWords('Line one\nline two'), 'Line one');
        expect(
          titleFromWords('It was 3.5 hours of pain!'),
          'It was 3.5 hours of pain',
        );
      },
    );

    testWidgets('a note waiting in the outbox says so', (tester) async {
      await setUpTimeline(
        tester,
        records: Buckets(
          symptom: [
            note('pending-1', '2026-09-24', 'Written offline.', pending: true),
          ],
        ),
      );
      await pumpTimeline(tester, Routes.timeline);
      expect(find.text('Written offline'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Saved on this phone, will send when you are online'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'no records: Wren points to Today, and the header has no second Add button',
      (tester) async {
        await setUpTimeline(tester, records: const Buckets());
        final router = await pumpTimeline(tester, Routes.timeline);
        expect(find.text('Your evidence starts on Today.'), findsOneWidget);
        expect(find.text('Add a note'), findsNothing);
        // Nothing to search yet.
        expect(find.byType(EditableText), findsNothing);
        await tester.tap(find.text('Go to Today'));
        await tester.pumpAndSettle();
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          Routes.today,
        );
      },
    );

    testWidgets('a row opens its entry', (tester) async {
      await setUpTimeline(tester);
      await pumpTimeline(tester, Routes.timeline);
      await tester.tap(find.text('Specialist clinic'));
      await tester.pumpAndSettle();
      expect(
        find.text('RECORD appointments seed-appointment-4'),
        findsOneWidget,
      );
    });

    testWidgets(
      'health history (a test, a scan, what a doctor said) is on the list and opens',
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

        // The kind, then what she said was done. What she was told stays inside the entry.
        expect(find.text('Test or scan · Ultrasound'), findsOneWidget);
        expect(find.textContaining('Nothing was found.'), findsNothing);
        expect(
          find.text('Procedure or surgery · A procedure for the fibroids'),
          findsOneWidget,
        );
        // An approximate date ("around June 2020") keeps its month: it is never put on a made-up day.
        expect(
          find.bySemanticsLabel(RegExp(r'fibroids\. Around June 2020$')),
          findsOneWidget,
        );

        await tester.tap(find.text('Test or scan · Ultrasound'));
        await tester.pumpAndSettle();
        expect(find.text('RECORD history h1'), findsOneWidget);
      },
    );

    testWidgets(
      'the button in the header opens the calendar, and brings the list back',
      (tester) async {
        await setUpTimeline(tester);
        await pumpTimeline(tester, Routes.timeline);
        expect(find.text('September 2026'), findsNothing);

        const button = ValueKey('records-calendar');
        expect(
          tester.widget<ZIconButton>(find.byKey(button)).label,
          'Calendar',
        );
        await tester.tap(find.byKey(button));
        await tester.pumpAndSettle();
        expect(locator<TimelineSession>().mode, TimelineMode.month);
        // One button, two faces: from the calendar it is the way back to the list.
        expect(tester.widget<ZIconButton>(find.byKey(button)).label, 'List');
        expect(find.text('September 2026'), findsOneWidget);
        expect(find.byType(HistoryRow), findsNothing);

        // Words in the search box show the matching entries over the calendar too.
        await tester.enterText(find.byType(EditableText), 'specialist');
        await tester.pumpAndSettle();
        expect(find.text('Specialist clinic'), findsOneWidget);
        expect(find.text('September 2026'), findsNothing);
        await tester.tap(find.bySemanticsLabel('Clear search'));
        await tester.pumpAndSettle();
        expect(find.text('September 2026'), findsOneWidget);

        await tester.tap(find.byKey(button));
        await tester.pumpAndSettle();
        expect(locator<TimelineSession>().mode, TimelineMode.list);
        expect(find.text('Newest first'), findsOneWidget);
        locator<TimelineSession>().query = '';
      },
    );

    testWidgets('renders at 320 wide without overflow', (tester) async {
      await setUpTimeline(tester);
      await pumpTimeline(tester, Routes.timeline, width: 320);
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.text('Hospital clinic'));
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('records-calendar')));
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text: the rows still fit', (tester) async {
      await setUpTimeline(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpTimeline(tester, Routes.timeline, width: 320);
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.text('Period · 18–23 Sep'));
      expect(tester.takeException(), isNull);
    });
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
          find.textContaining('Sharp pain across my lower belly'),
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
          find.textContaining('Sharp pain across my lower belly'),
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
