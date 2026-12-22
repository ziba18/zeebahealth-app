// A browser refresh on a page opened over a tab builds the tab under it without ever laying it out. A closed sheet
// on that tab must not stop the page on top from answering a tap (22 Dec 2026).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/views/components/kit/sheet.dart';

void main() {
  testWidgets('a closed sheet on a covered page leaves the page on top alone', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/top',
        routes: {
          '/': (_) => Scaffold(
            body: ZSheet(
              visible: false,
              onClose: () {},
              child: const SizedBox.shrink(),
            ),
          ),
          '/top': (_) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => taps++,
                child: const Text('Tap'),
              ),
            ),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(taps, 1);
  });
}
