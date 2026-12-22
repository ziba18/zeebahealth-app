// The log pages on screen, walked as she would: which day and what to log, how strong, where, anything to add;
// one Save on the last page there is, and no question about whether bleeding "started" or "ended".
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/log/log_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  late List<Map<String, dynamic>> posted;
  // The longer forms she asked for, each with the day the page was for and whether the pages held something
  // of hers when they stepped aside.
  late List<(RecordKind, String, bool)> more;

  Future<void> start(
    WidgetTester tester, [
    CaptureOptions options = const CaptureOptions(),
    List<Map<String, dynamic>> onServer = const [],
  ]) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(400 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    posted = [];
    more = [];
    await tester.runAsync(
      () => setUpTestApp(
        adapter: ScriptedAdapter((o) {
          if (o.method == 'POST' && o.path == '/records') {
            final body = (o.data as Map).cast<String, dynamic>();
            posted.add(body);
            return Reply(201, {
              'id': 'n${posted.length}',
              'kind': body['kind'],
              'data': body['data'],
              'created_at': 'now',
            });
          }
          return Reply(200, {'records': onServer, 'next_cursor': null});
        }),
      ),
    );
    await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
    // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
    await tester.runAsync(() async {
      locator<MilestonesBloc>();
      locator<TourBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await pumpInApp(
      tester,
      LogSheet(onMore: (kind, day, hers) => more.add((kind, day, hers))),
    );
    locator<CaptureBloc>().openCapture(options);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text(text).last);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> dataOf(Map<String, dynamic> body) =>
      (body['data'] as Map).cast<String, dynamic>();

  final primaryButton = find.byKey(const ValueKey('log-primary'));

  /// The pinned button at the bottom of the page: "Continue", then "Save". Saving talks to the (fake) server,
  /// so it is given real time.
  Future<void> primary(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(primaryButton);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(ValueKey(key));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Ticks (or unticks) a card of the first page: 'pain', 'bleeding' or 'note'.
  Future<void> tick(WidgetTester tester, String what) =>
      tapKey(tester, 'log-pick-$what');

  /// The words on the pinned button.
  Finder onButton(String words) =>
      find.descendant(of: primaryButton, matching: find.text(words));

  testWidgets(
    'what she tracks each day: one card, one tap each, kept on the phone',
    (tester) async {
      await start(tester);
      final path = locator<PathBloc>();
      await tester.runAsync(() async {
        path
          ..addTrack('tired')
          ..addTrack(ownTracker('Sore knees'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      locator<CaptureBloc>().openCapture(
        const CaptureOptions(start: LogStart.path),
      );
      await tester.pumpAndSettle();
      if (find.byKey(const ValueKey('log-card-path')).evaluate().isEmpty) {
        await tick(tester, 'path');
        await primary(tester);
      }
      expect(find.text('How was your day?'), findsOneWidget);
      expect(find.text('Sore knees'), findsOneWidget);
      // Nothing answered: the button says what it waits for, and saves nothing.
      expect(onButton('Choose at least one answer'), findsOneWidget);
      await tapAndWait(tester, 'Worn out');
      await primary(tester);
      expect(path.day(todayKey()), {'tired': 3});
      // Not one of the server's records.
      expect(posted, isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'four pages for a day: what to log, how strong, when, anything to add; one Save writes it all',
    (tester) async {
      await start(tester);
      // Page 1: what to log. A whole page, not a sheet over the page she was on: it starts at the top edge of
      // the screen (a sheet stops short of it and has a grabber first).
      expect(find.text('Log today'), findsOneWidget);
      // No total until something is ticked: how many pages there are depends on it.
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('1 of 4'), findsNothing);
      expect(tester.getTopLeft(find.text('Log today')).dy, lessThan(60));
      expect(find.byKey(const ValueKey('log-close')), findsOneWidget);
      expect(find.byKey(const ValueKey('log-back')), findsNothing);
      // The day is over the cards, in a pill to tap, so it is never in doubt and is chosen first.
      expect(find.byKey(const ValueKey('log-day')), findsOneWidget);
      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('Bleeding'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Something else'), findsOneWidget);
      // Nothing is asked until she says what she is logging.
      expect(find.byKey(const ValueKey('pain-slider-track')), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      // The button is off, and its words say what it is waiting for.
      expect(onButton('Tick what to log'), findsOneWidget);
      await primary(tester);
      expect(find.text('Log today'), findsOneWidget);

      await tick(tester, 'pain');
      expect(onButton('Continue'), findsOneWidget);
      expect(find.text('1 of 4'), findsOneWidget);
      expect(find.text('Step 1'), findsNothing);
      await tick(tester, 'bleeding');
      expect(onButton('Continue'), findsOneWidget);
      await primary(tester);

      // Page 2: how strong, how heavy. A card for each thing she ticked; with two things asked the title
      // names both, and the bleeding card carries its own question.
      expect(find.text('Pain and bleeding'), findsOneWidget);
      expect(find.text('How strong is it?'), findsNothing);
      expect(find.text('How heavy? · Optional'), findsOneWidget);
      expect(find.text('2 of 4'), findsOneWidget);
      expect(find.byKey(const ValueKey('log-back')), findsOneWidget);
      // No number until she chooses one, and the page waits for it.
      expect(find.text('0 to 10'), findsOneWidget);
      expect(onButton('Choose a pain number'), findsOneWidget);
      // Nothing to clear before a number is chosen.
      expect(find.text('Clear'), findsNothing);
      await primary(tester);
      expect(find.text('Pain and bleeding'), findsOneWidget);
      await tapPainNumber(tester, 6);
      expect(find.text('6/10'), findsOneWidget);
      expect(find.text('0 to 10'), findsNothing);
      expect(onButton('Continue'), findsOneWidget);
      // A chosen number can be taken back here, and the page waits for one again.
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('0 to 10'), findsOneWidget);
      expect(onButton('Choose a pain number'), findsOneWidget);
      await tapPainNumber(tester, 6);
      expect(find.text('6/10'), findsOneWidget);
      expect(onButton('Continue'), findsOneWidget);
      // Bleeding: how heavy is one optional answer. She is never asked whether it started, is still going
      // or ended.
      expect(find.text('How heavy? · Optional'), findsOneWidget);
      expect(find.text('Spotting'), findsOneWidget);
      expect(find.text('What’s happening?'), findsNothing);
      expect(find.text('Still going'), findsNothing);
      expect(find.text('Ended'), findsNothing);
      await tester.tap(find.text('Heavy'));
      await tester.pumpAndSettle();
      await primary(tester);

      // Page 3: about the pain she gave a number for (the day is beside the count): how long it has been
      // going on in her words, where it is and what it stopped. The day is not asked again.
      expect(find.text('About the pain'), findsOneWidget);
      expect(find.text('3 of 4'), findsOneWidget);
      expect(find.text(' · Today'), findsOneWidget);
      expect(find.byKey(const ValueKey('log-day')), findsNothing);
      expect(find.text('6/10'), findsOneWidget);
      expect(find.text('Where is it?'), findsOneWidget);
      expect(find.text('Add'), findsNWidgets(3));
      await tapKey(tester, 'log-how-long');
      expect(find.text('How long has it lasted?'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Since Tuesday');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('How long has it lasted?'), findsNothing);
      // Her answer shows on the row.
      expect(find.text('Since Tuesday'), findsOneWidget);
      expect(find.text('Add'), findsNWidgets(2));
      expect(find.text('What did it stop?'), findsNothing);
      await tapKey(tester, 'log-stopped');
      expect(find.text('What did it stop?'), findsOneWidget);
      await tester.tap(find.text('Broken sleep'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('What did it stop?'), findsNothing);
      expect(find.text('Broken sleep'), findsOneWidget);
      await primary(tester);

      // Page 4: anything to add. The note alone.
      expect(find.text('Anything to add?'), findsOneWidget);
      expect(find.text('4 of 4'), findsOneWidget);
      expect(find.text('Where is it?'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'Cramps all evening');
      await tester.pumpAndSettle();
      expect(onButton('Save'), findsOneWidget);
      await primary(tester);

      expect(posted.map((p) => p['kind']), ['period_day', 'symptom']);
      final day = dataOf(posted.first);
      expect(day['date'], todayKey());
      expect(day['status'], 'started');
      expect(day['flow'], 'Heavy');
      final entry = dataOf(posted.last);
      expect(entry['worst'], 6);
      expect(entry['impacts'], ['Broken sleep']);
      expect(entry['duration'], 'Since Tuesday');
      expect(entry['words'], 'Cramps all evening');
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets('one number is a whole entry: tick, choose, Continue, Save', (
    tester,
  ) async {
    await start(tester);
    await tick(tester, 'pain');
    await primary(tester);
    await tapPainNumber(tester, 6);
    await primary(tester);
    await primary(tester);
    // The last page asks nothing she has to answer.
    expect(onButton('Save'), findsOneWidget);
    await primary(tester);

    expect(posted.single['kind'], 'symptom');
    final data = dataOf(posted.single);
    expect(data['source'], 'quick');
    expect(data['worst'], 6);
    expect(locator<CaptureBloc>().open, isFalse);
  });

  testWidgets('her words alone are a note: two pages, nothing to rate', (
    tester,
  ) async {
    await start(tester);
    await tick(tester, 'note');
    expect(find.text('1 of 2'), findsOneWidget);
    expect(onButton('Continue'), findsOneWidget);
    await primary(tester);
    expect(find.text('Your note'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    // Nothing about pain was asked for, so nothing about pain is on the page.
    expect(find.text('Where is it?'), findsNothing);
    // A note needs words: the button says so until there are some.
    expect(onButton('Write your note'), findsOneWidget);
    await primary(tester);
    expect(posted, isEmpty);
    await tester.enterText(find.byType(EditableText), 'Cramps all evening');
    await tester.pumpAndSettle();
    await primary(tester);

    expect(posted.single['kind'], 'symptom');
    final data = dataOf(posted.single);
    expect(data['words'], 'Cramps all evening');
    expect(data['source'], 'typed');
    expect(data['date'], todayKey());
  });

  testWidgets('Back goes to the page before and keeps what she chose', (
    tester,
  ) async {
    await start(tester);
    await tick(tester, 'pain');
    await primary(tester);
    await tapPainNumber(tester, 4);
    await tapKey(tester, 'log-back');
    expect(find.text('Log today'), findsOneWidget);
    expect(onButton('Continue'), findsOneWidget);
    await primary(tester);
    expect(find.text('4/10'), findsOneWidget);
    // The phone's own Back button does the same.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Log today'), findsOneWidget);
    expect(locator<CaptureBloc>().open, isTrue);
  });

  testWidgets(
    'the phone\'s Back button puts a small sheet away and stays on the page',
    (tester) async {
      await start(tester, const CaptureOptions(start: LogStart.pain));
      await tapPainNumber(tester, 5);
      await primary(tester);
      expect(find.text('About the pain'), findsOneWidget);
      await tapKey(tester, 'log-stopped');
      expect(find.text('What did it stop?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('What did it stop?'), findsNothing);
      expect(find.text('About the pain'), findsOneWidget);
    },
  );

  testWidgets('the day is chosen on the first page: its pill opens the days', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Which day?'), findsNothing);
    await tapKey(tester, 'log-day');
    expect(find.text('Which day?'), findsOneWidget);
    // The phone's Back button puts the days away; the pages stay open on the first page.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Which day?'), findsNothing);
    expect(find.text('Log today'), findsOneWidget);
    expect(locator<CaptureBloc>().open, isTrue);
  });

  testWidgets(
    'bleeding alone is two pages: what to log, how heavy, and Save is there',
    (tester) async {
      await start(tester);
      await tick(tester, 'bleeding');
      expect(find.text('1 of 2'), findsOneWidget);
      expect(onButton('Continue'), findsOneWidget);
      await primary(tester);
      // The title is the question, so the card says only that it need not be answered.
      expect(find.text('How heavy is it?'), findsOneWidget);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('Choose one, or leave it empty.'), findsOneWidget);
      expect(find.text('How heavy? · Optional'), findsNothing);
      await tester.tap(find.text('Medium'));
      await tester.pumpAndSettle();
      expect(onButton('Save'), findsOneWidget);
      await primary(tester);
      expect(posted.single['kind'], 'period_day');
      expect(dataOf(posted.single)['flow'], 'Medium');
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets(
    'closing with something entered asks first; with nothing entered it just closes',
    (tester) async {
      await start(tester);
      await tick(tester, 'pain');
      await primary(tester);
      await tapPainNumber(tester, 7);
      await tapKey(tester, 'log-close');
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tapKey(tester, 'log-keep');
      expect(find.text('Leave without saving?'), findsNothing);
      expect(find.text('7/10'), findsOneWidget);
      expect(locator<CaptureBloc>().open, isTrue);
      await tapKey(tester, 'log-close');
      await tapKey(tester, 'log-discard');
      expect(locator<CaptureBloc>().open, isFalse);
      expect(posted, isEmpty);

      // Opened again, with nothing entered: the close button closes at once.
      locator<CaptureBloc>().openCapture();
      await tester.pumpAndSettle();
      expect(find.text('Log today'), findsOneWidget);
      await tapKey(tester, 'log-close');
      expect(find.text('Leave without saving?'), findsNothing);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets(
    'a button that says what to log opens on that page, and Back is the first page',
    (tester) async {
      await start(tester, const CaptureOptions(start: LogStart.bleeding));
      expect(find.text('How heavy is it?'), findsOneWidget);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('log-back')), findsOneWidget);
      // How heavy does not have to be answered: the button saves as it is.
      expect(onButton('Save'), findsOneWidget);
      await primary(tester);
      expect(posted.single['kind'], 'period_day');
      expect(dataOf(posted.single)['flow'], isNull);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets('"Add a note" opens on the box to write in', (tester) async {
    await start(tester, const CaptureOptions(start: LogStart.note));
    expect(find.text('Your note'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget);
    await tapKey(tester, 'log-back');
    expect(find.text('Log today'), findsOneWidget);
    // Note is ticked, as if she had ticked it herself.
    expect(onButton('Continue'), findsOneWidget);
  });

  testWidgets(
    '"Something else" saves nothing: the pages step aside as she left them, and come back',
    (tester) async {
      await start(tester);
      await tick(tester, 'pain');
      await primary(tester);
      await tapPainNumber(tester, 4);
      await tapKey(tester, 'log-back');
      await tapAndWait(tester, 'Appointment');

      // Nothing was written on the way to the form (19 Dec 2026: it used to save the number she had not
      // pressed Save on).
      expect(posted, isEmpty);
      expect(locator<RecordsBloc>().records.symptom, isEmpty);
      expect(more, [(RecordKind.appointment, todayKey(), true)]);
      final capture = locator<CaptureBloc>();
      expect(capture.open, isFalse);
      expect(capture.suspended, isTrue);

      // The form is left: the same pages come back, with her tick and her number.
      expect(capture.resumeCapture(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Log today'), findsOneWidget);
      expect(onButton('Continue'), findsOneWidget);
      await primary(tester);
      expect(find.text('4/10'), findsOneWidget);
      // And the one Save still writes it.
      await primary(tester);
      await primary(tester);
      await primary(tester);
      expect(posted.single['kind'], 'symptom');
      expect(dataOf(posted.single)['worst'], 4);
    },
  );

  testWidgets(
    '"Something else" with nothing entered just opens the longer form',
    (tester) async {
      await start(tester);
      await tapAndWait(tester, 'Medicine or treatment');

      expect(posted, isEmpty);
      // Nothing of hers is on the pages: after a saved form they need not come back.
      expect(more, [(RecordKind.medicine, todayKey(), false)]);
      expect(locator<CaptureBloc>().open, isFalse);
    },
  );

  testWidgets('the longer form is handed the day the pages were for', (
    tester,
  ) async {
    final yesterday = addDays(todayKey(), -1);
    await start(tester, CaptureOptions(date: yesterday));
    await tapAndWait(tester, 'Appointment');
    expect(more, [(RecordKind.appointment, yesterday, false)]);
  });

  testWidgets(
    '0 is "no pain": it does not ask where it is or what it stopped',
    (tester) async {
      await start(tester);
      await tick(tester, 'pain');
      await primary(tester);
      await tapPainNumber(tester, 0);
      expect(find.text('0/10'), findsOneWidget);
      // The page about the pain itself has nothing to ask, so it is left out.
      expect(find.text('2 of 3'), findsOneWidget);
      await primary(tester);
      expect(find.text('Anything to add?'), findsOneWidget);
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('About the pain'), findsNothing);
      expect(find.text('Where is it?'), findsNothing);
      expect(find.text('What it stopped'), findsNothing);
      await primary(tester);
      expect(dataOf(posted.single)['worst'], 0);
    },
  );

  testWidgets('a day whose bleeding is already saved: it is not ticked, a note asks nothing about it, '
      'and ticking it is how it is changed or taken off', (tester) async {
    await start(tester, const CaptureOptions(), [
      {
        'id': 'p1',
        'kind': 'period_day',
        'data': {'date': todayKey(), 'status': 'started', 'flow': 'Light'},
        'created_at': 'now',
      },
    ]);
    expect(find.text('Logged: Light. Tick to change.'), findsOneWidget);
    // Nothing is ticked for her.
    expect(onButton('Tick what to log'), findsOneWidget);
    // A note logged now is asked nothing about bleeding: there is nothing to rate.
    await tick(tester, 'note');
    expect(find.text('1 of 2'), findsOneWidget);
    expect(onButton('Continue'), findsOneWidget);
    await tick(tester, 'note');

    await tick(tester, 'bleeding');
    expect(find.text('Logged: Light.'), findsOneWidget);
    await primary(tester);
    expect(find.text('How heavy is it?'), findsOneWidget);
    // It is logged already, and she has changed nothing: the button says so.
    expect(onButton('Nothing new to save'), findsOneWidget);

    // The one way to take it off: the page says what will happen, the button is named for it, and how
    // heavy can no longer be answered (it would contradict "no bleeding").
    await tapKey(tester, 'log-no-bleeding');
    expect(
      find.text('This day will have no bleeding on your record.'),
      findsOneWidget,
    );
    expect(onButton('Take bleeding off this day'), findsOneWidget);
    expect(onButton('Save'), findsNothing);
    // The title no longer asks how heavy: it asks what the button will do.
    expect(find.text('Take bleeding off?'), findsOneWidget);
    expect(find.text('How heavy is it?'), findsNothing);
    await tester.tap(find.text('Heavy'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(onButton('Take bleeding off this day'), findsOneWidget);
    // On the first page the card says the same.
    await tapKey(tester, 'log-back');
    expect(find.text('Will be taken off this day.'), findsOneWidget);
    await primary(tester);
    // Leaving now says what happens to the bleeding.
    await tapKey(tester, 'log-close');
    expect(
      find.text('Nothing changes: the bleeding stays on this day.'),
      findsOneWidget,
    );
    await tapKey(tester, 'log-keep');
    // Unticked: the bleeding stays as her record holds it.
    await tapKey(tester, 'log-no-bleeding');
    expect(
      find.text('This day will have no bleeding on your record.'),
      findsNothing,
    );
    expect(onButton('Nothing new to save'), findsOneWidget);
    // Nothing of hers would be lost now: closing just closes.
    await tapKey(tester, 'log-close');
    expect(find.text('Leave without saving?'), findsNothing);
    expect(locator<CaptureBloc>().open, isFalse);
    expect(posted, isEmpty);
  });

  testWidgets(
    'an earlier day: the title does not say the date the pill under it gives',
    (tester) async {
      final day = addDays(todayKey(), -5);
      await start(tester, CaptureOptions(date: day));
      expect(find.text('Log an earlier day'), findsOneWidget);
      expect(find.byKey(const ValueKey('log-day')), findsOneWidget);
      await tick(tester, 'bleeding');
      await primary(tester);
      await primary(tester);
      expect(dataOf(posted.single)['date'], day);
    },
  );

  testWidgets('a note alone: the box is ready to type in, and a tick with nothing written is not '
      'something to lose', (tester) async {
    await start(tester);
    await tick(tester, 'note');
    await primary(tester);
    expect(find.text('Your note'), findsOneWidget);
    // The cursor is in the box without a tap.
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    // Nothing written: closing just closes.
    await tapKey(tester, 'log-close');
    expect(find.text('Leave without saving?'), findsNothing);
    expect(locator<CaptureBloc>().open, isFalse);
    expect(posted, isEmpty);
  });

  testWidgets('a day that is not today is named on the pages', (tester) async {
    final yesterday = addDays(todayKey(), -1);
    await start(tester, CaptureOptions(date: yesterday));
    expect(find.text('Log yesterday'), findsOneWidget);
    await tick(tester, 'pain');
    await primary(tester);
    // From the second page on, the day is beside the count.
    expect(find.text(' · Yesterday'), findsOneWidget);
    await tapPainNumber(tester, 3);
    await primary(tester);
    expect(find.text(' · Yesterday'), findsOneWidget);
    await primary(tester);
    await primary(tester);
    expect(dataOf(posted.single)['date'], yesterday);
  });
}
