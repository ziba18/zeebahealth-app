import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// A node with the tab-bar role must never reach the platform without tabs ("a TabBar cannot be empty"). That
/// happened on a phone when a clip (a sheet sliding in, a scroll edge) hid every tab but still showed the tab
/// bar's own padding. The tab-bar node now covers only its tabs, so whatever hides them hides it too.
void main() {
  tearDown(disposeTestStorage);

  // Shows only the top [visible] points of the control, like a sheet edge or a scroll view's edge.
  Widget clipped(double visible) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 300,
      height: visible,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: 200,
          child: SegmentedControl<int>(
            semanticsLabel: 'Speak or type',
            options: const [
              SegmentOption(0, 'Speak'),
              SegmentOption(1, 'Type'),
            ],
            value: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );

  for (final visible in [1.0, 3.0, 5.0, 7.0, 47.0, 48.0]) {
    testWidgets(
      'segmented control clipped to ${visible}pt has no empty tab bar',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.runAsync(() => setUpTestApp());
        await pumpInApp(tester, clipped(visible));
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }
}
