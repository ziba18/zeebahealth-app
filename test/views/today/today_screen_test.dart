import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/blocs/save_moment_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/dashboards/dash_tiles.dart';
import 'package:zeebahealth/views/components/kit/kit.dart' show TileRow;
import 'package:zeebahealth/views/components/log/log_sheet.dart';
import 'package:zeebahealth/views/pages/today/today_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  // Wren breathes and the first-run Save button pulses for ever; under Reduce Motion they stay still, so the
  // test clock can settle.
  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets(
    'Today estimates the next period as a range, and not at all with the period tracker off',
    (tester) async {
      reduceMotion(tester);
      tester.view.physicalSize = const Size(400 * 3, 900 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp(preview: true));
      await tester.runAsync(() => locator<RecordsBloc>().load('preview-sam'));
      await tester.runAsync(() async {
        locator<MilestonesBloc>();
        locator<TourBloc>();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await pumpInApp(tester, const TodayScreen());
      // Owner, 22 Dec 2026: the next period may be estimated (nothing else may).
      expect(find.text('Next period'), findsOneWidget);
      expect(find.textContaining('Estimated'), findsWidgets);
      // Logging a period and the tracker are on Today, not in Profile (owner, 22 Dec 2026).
      expect(find.text('Log a period day'), findsOneWidget);
      expect(find.text('Period tracker'), findsOneWidget);
      expect(find.textContaining('ertile'), findsNothing);
      expect(find.textContaining('vulation'), findsNothing);
      expect(find.textContaining('Pregnancy'), findsNothing);

      await tester.runAsync(() async {
        locator<PeriodToolBloc>().set(false);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('Next period'), findsNothing);
    },
  );

  testWidgets(
    'renders with the preview seed: greeting, today’s log, At a glance and the 7-day pain tile',
    (tester) async {
      reduceMotion(tester);
      tester.view.physicalSize = const Size(400 * 3, 900 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp(preview: true));
      await tester.runAsync(() => locator<RecordsBloc>().load('preview-sam'));
      // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
      await tester.runAsync(() async {
        locator<MilestonesBloc>();
        locator<TourBloc>();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await pumpInApp(tester, const TodayScreen());

      expect(find.text('Today'), findsWidgets);
      // No date line under the title (removed 9 Dec 2026 to keep the header small).
      expect(find.text(longDate(todayKey())), findsNothing);
      expect(find.text('Record'), findsNothing);
      expect(find.text('Today’s log'), findsOneWidget);
      // The "Prove" and "Reach" cards are gone (owner, 12 Dec 2026): a record summary and plain rows.
      expect(find.text('Prove'), findsNothing);
      expect(find.text('Reach'), findsNothing);
      // One "At a glance" card (14 Dec 2026) in place of the pills, the three numbers and the doctor rows.
      expect(find.text('At a glance'), findsOneWidget);
      expect(find.text('Your record'), findsOneWidget);
      expect(find.textContaining('days recorded'), findsOneWidget);
      expect(find.text('Days recorded'), findsNothing);
      expect(find.text('For your doctor'), findsNothing);
      expect(find.text('My report'), findsOneWidget);
      // The footer signposts; it does not lead with a disclaimer (owner, 24 Nov 2026).
      expect(
        find.text('If you feel very unwell, contact your GP, NHS 111 or 999.'),
        findsOneWidget,
      );
      expect(find.textContaining('can’t diagnose'), findsNothing);
      // Today's log (18 Dec 2026), after Juno's "Today" list: "+ Add" beside the heading and one card row for
      // each thing on her record today (the seed has one pain number, 9). The slider, the row of eight round
      // buttons, the green "Done for today" tick and the pills are gone.
      expect(find.byKey(const ValueKey('today-add')), findsOneWidget);
      expect(find.bySemanticsLabel('Add to today'), findsOneWidget);
      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('9/10'), findsOneWidget);
      expect(find.text('Done for today'), findsNothing);
      expect(find.text('Log today'), findsNothing);
      expect(find.text('Nothing logged yet today.'), findsNothing);
      expect(find.text('Pain number'), findsNothing);
      expect(find.text('Bowel or bladder'), findsNothing);
      expect(find.text('Mood'), findsNothing);
      // Under "At a glance": the 7-day pain lines, from her own records (seed: 9 at most in both weeks).
      expect(find.byType(WeekLinesTile), findsOneWidget);
      expect(find.text('Pain over time'), findsOneWidget);
      expect(find.textContaining('/10 highest'), findsOneWidget);
      expect(find.text('The same as the 7 days before'), findsOneWidget);
      // Today is kept minimal: her other charts are on the Charts tab, not here.
      expect(find.text('Your last 4 weeks'), findsNothing);
      expect(find.textContaining('Today’s records'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renders empty (first run): nothing logged yet, and one button to log today',
    (tester) async {
      reduceMotion(tester);
      await tester.runAsync(
        () => setUpTestApp(
          adapter: ScriptedAdapter(
            (o) => const Reply(200, {'records': [], 'next_cursor': null}),
          ),
        ),
      );
      await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
      await tester.runAsync(
        () => locator<DataManager>().setPref(tourPrefKey, 'seen'),
      ); // the tour is the Guide's
      // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
      await tester.runAsync(() async {
        locator<MilestonesBloc>();
        locator<TourBloc>();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await pumpInApp(tester, const TodayScreen());

      expect(
        find.text('Let’s start your record. One number is enough.'),
        findsOneWidget,
      );
      // Nothing today, as Juno's empty "Today": a picture, one grey line and one grey pill (and "+ Add" beside
      // the heading). No slider on Today, no row of buttons.
      expect(find.text('Nothing logged yet today.'), findsOneWidget);
      expect(find.text('Log today'), findsOneWidget);
      expect(find.byKey(const ValueKey('today-add')), findsOneWidget);
      expect(find.text('How’s your pain right now?'), findsNothing);
      expect(find.text('Choose a number first'), findsNothing);
      // No pain number in the last 7 days: the 7-day tile is not drawn at all (never an empty chart).
      expect(find.byType(DashTile), findsNothing);
      expect(find.text('Pain over time'), findsNothing);
      // Three circles side by side, each with a short caption (the full sentence is the spoken label).
      expect(find.text('Your record'), findsOneWidget);
      expect(find.text('My report'), findsOneWidget);
      expect(find.text('Appointment'), findsOneWidget);
      expect(find.text('Nothing yet'), findsNWidgets(2));
      expect(
        find.bySemanticsLabel(RegExp('Your record starts with one entry')),
        findsOneWidget,
      );
      // "Add" twice: beside "Today's log", and on the appointment row of At a glance.
      expect(find.text('Add'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '"Log today" opens the log pages; one number saved there shows on Today as a row',
    (tester) async {
      reduceMotion(tester);
      tester.view.physicalSize = const Size(400 * 3, 900 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final posted = <Map<String, dynamic>>[];
      await tester.runAsync(
        () => setUpTestApp(
          adapter: ScriptedAdapter((o) {
            if (o.method == 'POST' && o.path == '/records') {
              final body = (o.data as Map).cast<String, dynamic>();
              posted.add(body);
              return Reply(201, {
                'id': 'q1',
                'kind': body['kind'],
                'data': body['data'],
                'created_at': 'now',
              });
            }
            return const Reply(200, {'records': [], 'next_cursor': null});
          }),
        ),
      );
      await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
      await tester.runAsync(
        () => locator<DataManager>().setPref(tourPrefKey, 'seen'),
      ); // the tour is the Guide's
      // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
      await tester.runAsync(() async {
        locator<MilestonesBloc>();
        locator<TourBloc>();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      // Today with the log page over it, as in the tabs shell.
      await pumpInApp(
        tester,
        Stack(
          children: [
            const TodayScreen(),
            LogSheet(onMore: (_, _, _) {}),
          ],
        ),
      );
      expect(locator<CaptureBloc>().open, isFalse);

      await tester.ensureVisible(find.text('Log today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log today'));
      await tester.pumpAndSettle();
      expect(locator<CaptureBloc>().open, isTrue);
      // The log pages: tick Pain, then the number, then Save on the last page.
      final next = find.byKey(const ValueKey('log-primary'));
      await tester.tap(find.byKey(const ValueKey('log-pick-pain')));
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      // One tap on the slider's line is a full entry.
      await tapPainNumber(tester, 6);
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(next);
        // Long enough for the save moment to be handed over (it waits for the pages to leave).
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      await tester.pumpAndSettle();

      expect(posted, hasLength(1));
      expect(posted.single['kind'], 'symptom');
      final data = (posted.single['data'] as Map).cast<String, dynamic>();
      expect(data['words'], '');
      expect(data['source'], 'quick');
      expect(data['worst'], 6);
      expect(data['score'], 6);
      expect(data['createdAt'], isNotNull);
      expect(locator<CaptureBloc>().open, isFalse);
      expect(find.text('Saved to your record.'), findsOneWidget);
      // Today now has a row for it, and the wide "Log today" pill has made way for "+ Add".
      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('6/10'), findsOneWidget);
      expect(find.text('Log today'), findsNothing);
      expect(find.byKey(const ValueKey('today-add')), findsOneWidget);
      // The save moment was handed to the flight (it flies to the Doctor tab in the shell).
      expect(locator<SaveMomentBloc>().flight?.value, 6);
    },
  );

  testWidgets(
    'a medicine started today is on Today\'s list; an appointment today stays in At a glance',
    (tester) async {
      reduceMotion(tester);
      final today = todayKey();
      await tester.runAsync(
        () => setUpTestApp(
          adapter: ScriptedAdapter(
            (o) => Reply(200, {
              'records': [
                {
                  'id': 'm1',
                  'kind': 'medicine',
                  'data': MedicineData(
                    name: 'Naproxen',
                    started: today,
                  ).toJson(),
                  'created_at': '',
                },
                {
                  'id': 'a1',
                  'kind': 'appointment',
                  'data': AppointmentData(
                    date: today,
                    who: 'Dr Patel',
                  ).toJson(),
                  'created_at': '',
                },
              ],
              'next_cursor': null,
            }),
          ),
        ),
      );
      await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
      await tester.runAsync(
        () => locator<DataManager>().setPref(tourPrefKey, 'seen'),
      );
      await tester.runAsync(() async {
        locator<MilestonesBloc>();
        locator<TourBloc>();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await pumpInApp(tester, const TodayScreen());

      // The list, not the empty picture: what she logged today is there to see.
      expect(find.text('Nothing logged yet today.'), findsNothing);
      // The record's one name, as its form and Profile's list have it.
      expect(find.text('Treatment'), findsOneWidget);
      // On today's list as started today, and under it to tick once taken (26 Dec 2026).
      expect(find.text('Naproxen'), findsNWidgets(2));
      // One card row: her appointment is not a second one (At a glance, under the list, shows it).
      // (The other one starts the first conversation: this account has not had it.)
      expect(find.byKey(const ValueKey('path-start')), findsOneWidget);
      expect(find.byType(TileRow), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('lays out at 320 points wide without overflow', (tester) async {
    reduceMotion(tester);
    tester.view.physicalSize = const Size(320 * 2, 640 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // The test font draws every glyph a full em wide (about 1.7× a real system font), so a one-word greeting such as
    // "Afternoon." could not fit Wren's 220-pt bubble here although it does on a phone. Scale text to roughly
    // real widths so the check catches real overflows.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.runAsync(() => setUpTestApp(preview: true));
    await tester.runAsync(() => locator<RecordsBloc>().load('preview-sam'));
    // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
    await tester.runAsync(() async {
      locator<MilestonesBloc>();
      locator<TourBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await pumpInApp(tester, const TodayScreen());
    // Scroll through the whole page.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('NHS 111 or 999'), findsOneWidget);
  });

  testWidgets('the last seven days, and the medicines to tick', (tester) async {
    reduceMotion(tester);
    tester.view.physicalSize = const Size(400 * 3, 1800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => setUpTestApp(preview: true));
    await tester.runAsync(() => locator<RecordsBloc>().load('preview-sam'));
    await tester.runAsync(() async {
      locator<MilestonesBloc>();
      locator<TourBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await pumpInApp(tester, const TodayScreen());

    expect(find.byKey(const ValueKey('week-strip')), findsOneWidget);
    // Today holds a pain number: a tap opens what is on the day.
    await tester.tap(find.byKey(ValueKey('strip-${todayKey()}')));
    await tester.pumpAndSettle();
    expect(find.text('Log this day'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close').first);
    await tester.pumpAndSettle();

    // A past day: her daily answers are there to see, and its medicines to put right.
    final past = addDays(todayKey(), -1);
    await tester.runAsync(() async {
      locator<PathBloc>().setDay(past, {'tired': 3});
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('strip-$past')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('day-row-answers')), findsOneWidget);
    expect(find.text('Medicines'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close').first);
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('med-Pain relievers'));
    expect(find.text('Medicines today'), findsOneWidget);
    expect(row, findsOneWidget);
    // Stopped long ago: not offered.
    expect(find.byKey(const ValueKey('med-Birth control pills')), findsNothing);
    final path = locator<PathBloc>();
    expect(path.taken('Pain relievers', todayKey()), isFalse);
    await tester.runAsync(() async {
      await tester.tap(row);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(path.taken('Pain relievers', todayKey()), isTrue);
    expect(find.textContaining('Taken today'), findsOneWidget);
    expect(find.textContaining('issed'), findsNothing);
  });
}
