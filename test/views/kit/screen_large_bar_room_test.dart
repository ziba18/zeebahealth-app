import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// A page opened on top of a tab covers the tab bar, so the tab's own page under it grows by the bar's height.
/// A tab scrolled to its end must be exactly where she left it when she comes back (on the report tab, whose
/// last rows each open a page, the list sat lower by the bar's height after every visit).
void main() {
  tearDown(disposeTestStorage);

  Future<ScrollController> pumpPage(
    WidgetTester tester,
    ValueNotifier<double> height, {
    required bool pushed,
  }) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: ValueListenableBuilder<double>(
          valueListenable: height,
          builder: (context, h, child) =>
              SizedBox(width: 390, height: h, child: child),
          child: ScreenLarge(
            title: 'Tab',
            scrollController: scroll,
            rise: false,
            back: pushed ? ScreenBack('Records', onPressed: () {}) : null,
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 50, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    return scroll;
  }

  testWidgets(
    'a tab scrolled to its end keeps its place while a page covers the tab bar',
    (tester) async {
      final height = ValueNotifier<double>(500);
      addTearDown(height.dispose);
      final scroll = await pumpPage(tester, height, pushed: false);
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final end = scroll.offset;
      expect(end, greaterThan(1000));

      // A page covers the bar: the tab's own page is 80 taller.
      height.value = 580;
      await tester.pumpAndSettle();
      expect(scroll.offset, closeTo(end, 0.01));
      expect(scroll.position.maxScrollExtent, closeTo(end, 0.01));

      // The bar is back.
      height.value = 500;
      await tester.pumpAndSettle();
      expect(scroll.offset, closeTo(end, 0.01));
      expect(scroll.position.maxScrollExtent, closeTo(end, 0.01));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a pushed page adds no such room: it never has the bar under it',
    (tester) async {
      final height = ValueNotifier<double>(500);
      addTearDown(height.dispose);
      final scroll = await pumpPage(tester, height, pushed: true);
      final end = scroll.position.maxScrollExtent;
      height.value = 580;
      await tester.pumpAndSettle();
      expect(scroll.position.maxScrollExtent, closeTo(end - 80, 0.01));
      expect(tester.takeException(), isNull);
    },
  );
}
