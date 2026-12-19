import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
      final a = tester.getRect(
        find.text('Missed work or study, Broken sleep'),
      );
      expect(a.top, greaterThanOrEqualTo(q.bottom));
      expect(a.left, closeTo(q.left, 0.5));
      expect(a.width, greaterThan(250));

      // Nothing yet: "Add" stays at the row's end.
      final add = tester.getRect(find.text('Add'));
      final where = tester.getRect(find.text('Where is it?'));
      expect(add.left, greaterThan(where.right));
      expect(add.center.dy, closeTo(where.center.dy, 2));
    },
  );
}
