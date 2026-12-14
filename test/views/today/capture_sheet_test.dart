import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/blocs/save_moment_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/capture/capture_sheet.dart';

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
  var online = true;

  Future<void> start(WidgetTester tester, CaptureOptions options) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(400 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    posted = [];
    online = true;
    await tester.runAsync(
      () => setUpTestApp(
        adapter: ScriptedAdapter((o) {
          if (o.method == 'POST' && o.path == '/records') {
            if (!online) return const Reply.offline();
            final body = (o.data as Map).cast<String, dynamic>();
            posted.add(body);
            return Reply(201, {
              'id': 'n${posted.length}',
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
    // App-wide blocs that write Hive (milestones, tour) are created on the real clock (else tearDown hangs).
    await tester.runAsync(() async {
      locator<MilestonesBloc>();
      locator<TourBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await pumpInApp(tester, const CaptureSheet());
    locator<CaptureBloc>().openCapture(options);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(text));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  testWidgets(
    'typed note → follow-ups for the gaps only → noted card → save writes her words verbatim',
    (tester) async {
      await start(tester, const CaptureOptions(mode: CaptureMode.type));
      // Voice is unavailable on the test platform: no Speak/Type switch.
      expect(find.text('Speak'), findsNothing);

      const words = 'Sharp pain in my lower back, 7 out of 10, since Tuesday';
      await tester.enterText(find.byType(EditableText), words);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Where (lower back), strength (7) and how long were in her words: only "when" and "impact" are asked.
      expect(
        find.text(
          'Is it only around your period, at other times too, or all the time?',
        ),
        findsOneWidget,
      );
      // A simple step: the question, its answers, Skip and "Something else" (which holds the rest).
      expect(find.bySemanticsLabel('Step 1 of 2'), findsOneWidget);
      expect(find.textContaining('Why I’m asking'), findsNothing);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Not sure'), findsNothing);
      await tester.tap(find.text('Something else'));
      await tester.pumpAndSettle();
      expect(find.text('Not sure'), findsOneWidget);
      expect(find.text('It varies'), findsOneWidget);
      await tester.tap(find.text('Something else'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All the time'));
      await tester.pump(
        const Duration(milliseconds: 500),
      ); // the chip shows for a beat, then moves on
      await tester.pumpAndSettle();

      expect(
        find.text('Did it stop you doing anything today?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Broken sleep'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Here’s what I noted.'), findsOneWidget);
      expect(find.text('Lower back'), findsOneWidget);
      expect(find.text('7/10 at worst'), findsOneWidget);
      expect(find.text('Since Tuesday'), findsOneWidget);

      await tapAndWait(tester, 'Looks right, save');
      expect(posted, hasLength(1));
      final data = (posted.single['data'] as Map).cast<String, dynamic>();
      expect(posted.single['kind'], 'symptom');
      expect(data['words'], words);
      expect(data['zones'], ['Lower back']);
      expect(data['worst'], 7);
      expect(data['score'], 7);
      expect(data['impacts'], ['Broken sleep']);
      expect(data['stopped'], isTrue);
      expect(data['when'], 'All the time');
      expect(data['duration'], 'Since Tuesday');
      expect(data['source'], 'typed');
      expect(
        data['createdAt'],
        isNotNull,
      ); // a note about today carries when it was written
      expect(locator<CaptureBloc>().open, isFalse);
      expect(find.text('Saved. 1 note ready for your doctor.'), findsOneWidget);

      // The save moment: once the sheet is out of the way, a chip flies to the Doctor tab.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      expect(locator<SaveMomentBloc>().flight?.value, 7);
    },
  );

  testWidgets(
    'a note about another day has no createdAt; "Save now" saves from the questions',
    (tester) async {
      final yesterday = addDays(todayKey(), -1);
      await start(
        tester,
        CaptureOptions(mode: CaptureMode.type, date: yesterday),
      );
      expect(find.textContaining('Note for '), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Cramps all evening');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.text('How strong was it, usually and at its worst?'),
        findsOneWidget,
      );
      await tapAndWait(tester, 'Save now');

      final data = (posted.single['data'] as Map).cast<String, dynamic>();
      expect(data['date'], yesterday);
      expect(data['words'], 'Cramps all evening');
      expect(data.containsKey('createdAt'), isFalse);
    },
  );

  testWidgets(
    'her words alone are a note: "Save now" saves from the first step, and reads them like Continue does',
    (tester) async {
      await start(tester, const CaptureOptions(mode: CaptureMode.type));
      await tester.enterText(
        find.byType(EditableText),
        'Pelvic pain, 7 out of 10',
      );
      await tester.pumpAndSettle();
      expect(find.text('Continue'), findsOneWidget);
      await tapAndWait(tester, 'Save now');

      final data = (posted.single['data'] as Map).cast<String, dynamic>();
      expect(data['words'], 'Pelvic pain, 7 out of 10');
      expect(data['worst'], 7);
    },
  );

  testWidgets('offline save lands pending in the outbox and says so', (
    tester,
  ) async {
    await start(
      tester,
      const CaptureOptions(mode: CaptureMode.type, tag: 'Just a quick note'),
    );
    online = false;
    await tester.enterText(find.byType(EditableText), 'Headache since lunch');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    // "Just a quick note" asks nothing: straight to the noted card.
    await tapAndWait(tester, 'Looks right, save');

    final dm = locator<DataManager>();
    expect(dm.outbox.read(), hasLength(1));
    expect(
      (dm.outbox.read().single.data as SymptomData).words,
      'Headache since lunch',
    );
    expect(
      (dm.outbox.read().single.data as SymptomData).tag,
      'Just a quick note',
    );
    final rec = locator<RecordsBloc>().records.symptom.single;
    expect(rec.pending, isTrue);
    expect(
      find.text('Saved on this phone. It will send when you’re online.'),
      findsOneWidget,
    );
  });

  testWidgets('urgent words show the 999 / 111 line before saving', (
    tester,
  ) async {
    await start(tester, const CaptureOptions(mode: CaptureMode.type));
    expect(find.textContaining('999'), findsNothing);
    await tester.enterText(
      find.byType(EditableText),
      "My bleeding won't stop and I'm soaking a pad every hour",
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('999'), findsOneWidget);
    expect(posted, isEmpty);
  });

  testWidgets(
    'asking to speak where voice is unavailable shows the RN copy and the typing box',
    (tester) async {
      await start(
        tester,
        const CaptureOptions(mode: CaptureMode.speak, startRecording: true),
      );
      expect(
        find.text('To speak your note, tap the microphone on your keyboard.'),
        findsOneWidget,
      );
      expect(find.text('Tap to start'), findsNothing);
      expect(find.byType(EditableText), findsOneWidget);
    },
  );

  testWidgets(
    'closing with unsaved words asks “Keep this note?”; Discard closes without saving',
    (tester) async {
      await start(tester, const CaptureOptions(mode: CaptureMode.type));
      await tester.enterText(find.byType(EditableText), 'Tired');
      await tester.pumpAndSettle();
      locator<CaptureBloc>(); // still open
      await tester.tap(find.bySemanticsLabel('Close').last);
      await tester.pumpAndSettle();
      expect(find.text('Keep this note?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(locator<CaptureBloc>().open, isFalse);
      expect(posted, isEmpty);
    },
  );

  testWidgets(
    'a topic chip changes the form: its own heading and example, and no pain questions for mood',
    (tester) async {
      await start(
        tester,
        const CaptureOptions(mode: CaptureMode.type, tag: 'Mood'),
      );
      expect(
        find.text('How have you been feeling in yourself?'),
        findsOneWidget,
      );
      expect(find.text('What’s been going on\nwith your body?'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'Low all week');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      // Mood is not a pain to rate or place.
      expect(find.textContaining('How strong'), findsNothing);
      expect(find.textContaining('Where do you feel it'), findsNothing);
      expect(
        find.text(
          'Is it only around your period, at other times too, or all the time?',
        ),
        findsOneWidget,
      );
      // Back on a later question → the question before; back on the first → her words, still there.
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Did it stop you doing'), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Is it only around your period, at other times too, or all the time?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(
        find.text('How have you been feeling in yourself?'),
        findsOneWidget,
      );
      expect(find.text('Low all week'), findsOneWidget);
    },
  );
}
