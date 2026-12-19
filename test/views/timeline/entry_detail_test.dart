import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';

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

    expect(find.text('Note'), findsOneWidget);
    // Her words, curly-quoted for display only.
    expect(
      find.text('“It’s a dragging ache, like a weight low down.”'),
      findsOneWidget,
    );
    expect(find.text('Lower tummy'), findsOneWidget);
    expect(find.text('4/10 usually · 7/10 at worst'), findsOneWidget);
    expect(find.text('Only around my period'), findsOneWidget);
    expect(find.text('Since Tuesday'), findsOneWidget);
    expect(find.text('Missed work or study'), findsOneWidget);
    expect(find.text('Add what you tried'), findsOneWidget);
    // The round back button, read out as "Back to Evidence".
    expect(find.byKey(const Key('back:Evidence')), findsOneWidget);
  });

  testWidgets('editing a row saves it in place', (tester) async {
    final rb = await setUpTimeline(tester, records: one());
    await pumpTimeline(tester, '/timeline/entry/n1?from=Evidence');
    await tester.tap(find.text('Since Tuesday'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Since Monday');
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Done'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(rb.records.symptom.single.data.duration, 'Since Monday');
    expect(find.text('Since Monday'), findsOneWidget);
  });

  testWidgets(
    'delete asks first in a small sheet, then removes the note and goes back',
    (tester) async {
      final rb = await setUpTimeline(tester, records: one());
      final router = await pumpTimeline(
        tester,
        '/timeline/entry/n1?from=Today',
      );
      await _tapVisible(tester, find.text('Delete entry'));
      expect(find.text('Delete this note?'), findsOneWidget);
      expect(rb.records.symptom, hasLength(1));
      await tester.runAsync(() async {
        await tester.tap(find.text('Delete'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(rb.records.symptom, isEmpty);
      // Opened from Today: back goes to Today.
      expect(router.routerDelegate.currentConfiguration.uri.path, '/today');
      expect(find.text('Note deleted.'), findsOneWidget);
    },
  );

  testWidgets('a pending (outbox) note opens too', (tester) async {
    // (A wide view: the test font draws every glyph full-width, and the kit's AddFieldChip row doesn't wrap.)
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
    await pumpTimeline(tester, '/timeline/entry/pending-x', width: 430);
    expect(find.text('“Typed with no signal.”'), findsOneWidget);
  });

  testWidgets('a crafted from label falls back to Records', (tester) async {
    final RecordsBloc _ = await setUpTimeline(tester, records: one());
    await pumpTimeline(tester, '/timeline/entry/n1?from=Click%20here%20now');
    expect(find.byKey(const Key('back:Click here now')), findsNothing);
    expect(find.byKey(const Key('back:Records')), findsOneWidget);
  });
}
