import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// ZSheet draws into the root overlay. While its page is covered by a pushed page it must step aside (not float
/// over the new page), and come back when the page is uncovered.
void main() {
  tearDown(disposeTestStorage);

  testWidgets(
    'an open sheet hides while its page is covered and returns after',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.runAsync(() => setUpTestApp());
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => Column(
            children: [
              ZSheet(
                visible: true,
                onClose: () {},
                title: 'My sheet',
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (c) => Scaffold(
                        body: Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(c).pop(),
                            child: const Text('Back'),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Open page'),
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.text('My sheet'), findsOneWidget);

      await tester.tap(find.text('Open page'));
      await tester.pumpAndSettle();
      expect(
        find.text('My sheet'),
        findsNothing,
        reason: 'the sheet must not float over the pushed page',
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('My sheet'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
}
