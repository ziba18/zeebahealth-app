import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';
import 'package:zeebahealth/views/components/log/log_parts.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'a row of the log: a short answer sits beside its question, a long one goes under it, whole',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogAskRow(
              icon: 'clock',
              label: 'How long',
              value: 'A day',
              onPressed: () {},
            ),
            LogAskRow(
              icon: 'activity',
              label: 'What it stopped',
              value: 'Missed work or study, Broken sleep',
              onPressed: () {},
            ),
            LogAskRow(
              icon: 'map-pin',
              label: 'Where is it?',
              value: '',
              onPressed: () {},
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);

      // Short: on the question's own line, after it.
      final asked = tester.getRect(find.text('How long'));
      final short = tester.getRect(find.text('A day'));
      expect(short.left, greaterThan(asked.right));
      expect(short.center.dy, closeTo(asked.center.dy, 2));

      // Long: under the question, from the same left edge, with the row's width to itself. (Beside the
      // question it had a third of the row and stacked three ragged lines high.)
      final q = tester.getRect(find.text('What it stopped'));
      final a = tester.getRect(find.text('Missed work or study, Broken sleep'));
      expect(a.top, greaterThanOrEqualTo(q.bottom));
      expect(a.left, closeTo(q.left, 0.5));
      expect(a.width, greaterThan(250));

      // Nothing yet: "Add" stays at the row's end.
      final add = tester.getRect(find.text('Add'));
      final where = tester.getRect(find.text('Where is it?'));
      expect(add.left, greaterThan(where.right));
      expect(add.center.dy, closeTo(where.center.dy, 2));

      // The question's line is a row like the others: its arrow is on that line (it was half-way down the
      // block), and the answer under it runs to the row's end, under the arrow.
      final arrow = tester.getRect(
        find
            .byWidgetPredicate((w) => w is ZIcon && w.name == 'chevron-right')
            .at(1),
      );
      expect(arrow.center.dy, closeTo(q.center.dy, 2));
      expect(a.right, closeTo(arrow.right, 1));
    },
  );

  testWidgets(
    'a list of ticked things under its question: a line ends after one of them, never inside it',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogAskRow(
              icon: 'activity',
              label: 'What it stopped',
              value: 'Missed work, Left early, Broken sleep',
              list: true,
              onPressed: () {},
            ),
            LogAskRow(
              icon: 'map-pin',
              label: 'Where is it?',
              value: 'Lower tummy',
              list: true,
              onPressed: () {},
            ),
            // Her own words are never touched, whatever commas they hold.
            LogAskRow(
              icon: 'clock',
              label: 'How long',
              value: 'Since lunch, on and off, worse at night',
              onPressed: () {},
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);

      // One thing by itself is written as it is.
      expect(find.text('Lower tummy'), findsOneWidget);
      expect(
        find.text('Since lunch, on and off, worse at night'),
        findsOneWidget,
      );
      // Three things: the spaces inside each are ones a line does not break at. In the test's font every
      // letter is 16 wide, so no two of them fit on one line of a phone: each has a line of its own
      // (three lines of 21), where plain spaces would have filled the lines word by word.
      final things = find.text(
        'Missed\u00A0work, Left\u00A0early, Broken\u00A0sleep',
      );
      expect(things, findsOneWidget);
      expect(tester.getSize(things).height, inInclusiveRange(60, 66));
      // From the question's left edge, as before.
      expect(
        tester.getRect(things).left,
        closeTo(tester.getRect(find.text('What it stopped')).left, 0.5),
      );
    },
  );
}
