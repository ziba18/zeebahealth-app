import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';

import '../../support/app_harness.dart' show tapPainNumber;
import '../../support/fakes.dart';
import 'timeline_harness.dart';

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  Buckets one() => Buckets(
    symptom: [
      Rec<SymptomData>(
        id: 'n1',
        data: SymptomData(
          date: '2026-09-20',
          words: "It's a dragging ache, like a weight low down.",
          worst: 7,
          score: 7,
          typical: 4,
          zones: ['Lower tummy'],
          when: 'Only around my period',
          duration: 'Since Tuesday',
          impacts: ['Missed work or study'],
        ),
        createdAt: '2026-09-20T09:00:00.000Z',
      ),
    ],
  );

  testWidgets('shows her words verbatim and the facts', (tester) async {
    await setUpTimeline(tester, records: one());
    await pumpTimeline(tester, '/timeline/entry/n1?from=Evidence');

    // It holds a number: the page is "Pain" (its title and the card's name), with a card for her note.
    expect(find.text('Pain'), findsNWidgets(2));
    expect(find.text('Note'), findsOneWidget);
    // The log pages' own names for what they asked.
    expect(find.text('Where is it?'), findsOneWidget);
    expect(find.text('What it stopped'), findsOneWidget);
    expect(find.text('How strong'), findsOneWidget);
    // Her words, curly-quoted for display only.
    expect(
      find.text('It’s a dragging ache, like a weight low down.'),
      findsOneWidget,
    );
    expect(find.text('Lower tummy'), findsOneWidget);
    expect(find.text('4/10 usually · 7/10 at worst'), findsOneWidget);
    expect(find.text('Only around my period'), findsOneWidget);
    expect(find.text('Since Tuesday'), findsOneWidget);
    expect(find.text('Missed work or study'), findsOneWidget);
    // The log never asked what she tried: no empty row for it on a note that has none.
    expect(find.text('Tried'), findsNothing);
    // One wide button pinned at the bottom, as on the log pages and the forms.
    expect(find.byKey(const ValueKey('entry-done')), findsOneWidget);
    // The round back button, read out as "Back to Evidence".
    expect(find.byKey(const Key('back:Evidence')), findsOneWidget);
  });

  testWidgets('a row opens a small sheet; its button saves that answer', (
    tester,
  ) async {
    final rb = await setUpTimeline(tester, records: one());
    await pumpTimeline(tester, '/timeline/entry/n1?from=Evidence');
    await tester.tap(find.text('Since Tuesday'));
    await tester.pumpAndSettle();
    // The log pages' own question, in a sheet over the page.
    expect(find.text('How long has it lasted?'), findsOneWidget);
    // Nothing changed yet: the button says so and cannot be pressed, as a form's does.
    expect(find.text('No changes to save'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'Since Monday');
    await tester.pumpAndSettle();
    expect(find.text('No changes to save'), findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(rb.records.symptom.single.data.duration, 'Since Monday');
    expect(find.text('How long has it lasted?'), findsNothing);
    expect(find.text('Since Monday'), findsOneWidget);
  });

  testWidgets(
    'a pain number logged alone: one number, one slider to change it',
    (tester) async {
      final rb = await setUpTimeline(
        tester,
        records: Buckets(
          symptom: [
            Rec<SymptomData>(
              id: 'q1',
              data: SymptomData(
                date: '2026-09-20',
                words: '',
                worst: 7,
                score: 7,
                source: 'quick',
              ),
              createdAt: '2026-09-20T09:00:00.000Z',
            ),
          ],
        ),
      );
      await pumpTimeline(tester, '/timeline/entry/q1?from=Records');
      // "Pain", not "Note": what Today and Records call it.
      expect(find.text('Pain'), findsNWidgets(2));
      // Her number, once: on the row that changes it.
      expect(find.text('7/10'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('entry-strength')));
      await tester.pumpAndSettle();
      expect(find.text('How strong is it?'), findsOneWidget);
      // The log asked for one number: one slider, not "usually" and "at worst".
      expect(find.byKey(const ValueKey('pain-slider-track')), findsOneWidget);
      await tapPainNumber(tester, 3);
      // An entry that holds a pain number keeps one: no "Clear" here (cleared, it became a "Note" that
      // still held where the pain was and what it stopped).
      expect(find.text('Clear'), findsNothing);
      await tester.runAsync(() async {
        await tester.tap(find.text('Save'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(rb.records.symptom.single.data.worst, 3);
      expect(find.text('3/10'), findsOneWidget);
    },
  );

  testWidgets(
    'delete asks first in a small sheet, then removes the entry and goes back',
    (tester) async {
      final rb = await setUpTimeline(tester, records: one());
      final router = await pumpTimeline(
        tester,
        '/timeline/entry/n1?from=Today',
      );
      await _tapVisible(tester, find.text('Delete entry'));
      expect(find.text('Delete this entry?'), findsOneWidget);
      expect(rb.records.symptom, hasLength(1));
      await tester.runAsync(() async {
        await tester.tap(find.text('Delete'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(rb.records.symptom, isEmpty);
      // Opened from Today: back goes to Today.
      expect(router.routerDelegate.currentConfiguration.uri.path, '/today');
      expect(find.text('Entry deleted.'), findsOneWidget);
    },
  );

  testWidgets('a pending (outbox) note opens too', (tester) async {
    await setUpTimeline(
      tester,
      records: Buckets(
        symptom: [
          note(
            'pending-x',
            '2026-09-24',
            'Typed with no signal.',
            pending: true,
          ),
        ],
      ),
    );
    await pumpTimeline(tester, '/timeline/entry/pending-x');
    // Words without a number: the page and its one card are "Note".
    expect(find.text('Note'), findsNWidgets(2));
    expect(find.text('Pain'), findsNothing);
    expect(find.text('Typed with no signal.'), findsOneWidget);
  });

  testWidgets('a crafted from label falls back to Records', (tester) async {
    final RecordsBloc _ = await setUpTimeline(tester, records: one());
    await pumpTimeline(tester, '/timeline/entry/n1?from=Click%20here%20now');
    expect(find.byKey(const Key('back:Click here now')), findsNothing);
    expect(find.byKey(const Key('back:Records')), findsOneWidget);
  });
}
