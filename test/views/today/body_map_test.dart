import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/views/components/capture/body_map.dart';
import 'package:zeebahealth/views/components/capture/zone_editor.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// The middle cell of a region in the generated grid, as a fraction of the picture (0–1 across, 0–1 down).
Offset _centreOf(String name, String view) {
  final ids = bodyRegions
      .where((r) => r.name == name && r.view == view)
      .map((r) => r.id)
      .toSet();
  final cells = <(int, int)>[];
  for (var y = 0; y < bodyGrid.length; y++) {
    for (var x = 0; x < bodyGrid[y].length; x++) {
      if (ids.contains(bodyGrid[y].codeUnitAt(x) - 48)) cells.add((x, y));
    }
  }
  final (cx, cy) = cells[cells.length ~/ 2];
  return Offset((cx + 0.5) / gridW, (cy + 0.5) / gridH);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'taps map to the region names (sides are HER left and right); empty space does nothing',
    (tester) async {
      await tester.runAsync(() => setUpTestApp());
      final toggled = <String>[];
      await pumpInApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 400,
            child: BodyMap(value: const [], onToggle: toggled.add),
          ),
        ),
      );
      final box = tester.getRect(find.byType(BodyMap));
      final width = box.width;
      final height = width / bodyAspect;
      Future<void> tapAt(Offset f) async {
        await tester.tapAt(box.topLeft + Offset(f.dx * width, f.dy * height));
        await tester.pumpAndSettle();
      }

      for (final (name, view) in [
        ('Lower tummy', 'front'),
        ('Left hip', 'front'),
        ('Right hip', 'front'),
        ('Lower back', 'back'),
        ('Head or neck', 'front'),
      ]) {
        await tapAt(_centreOf(name, view));
      }
      expect(toggled, [
        'Lower tummy',
        'Left hip',
        'Right hip',
        'Lower back',
        'Head or neck',
      ]);

      // On the front view her left hip is on the RIGHT of the picture.
      expect(
        _centreOf('Left hip', 'front').dx,
        greaterThan(_centreOf('Right hip', 'front').dx),
      );

      await tapAt(const Offset(0.01, 0.01));
      expect(toggled, hasLength(5));
      // Same lookup as RN regionAt.
      final p = _centreOf('Pelvis', 'front');
      expect(bodyRegionNameAt(p.dx, p.dy), 'Pelvis');
    },
  );

  testWidgets(
    'the same places as a list: the front, then the back, each under its own label',
    (tester) async {
      tester.view.physicalSize = const Size(400, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpTestApp());
      var chosen = <String>[];
      await pumpInApp(
        tester,
        SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => ZoneEditor(
              value: chosen,
              onChanged: (v) => setState(() => chosen = v),
            ),
          ),
        ),
      );
      // Closed until asked for: the picture is the first way.
      expect(find.text('Tummy and pelvis'), findsNothing);
      expect(find.text('Lower back'), findsNothing);
      await tester.tap(find.text('Pick from a list instead'));
      await tester.pumpAndSettle();
      // Five short lists by part of the body, the tummy and pelvis first.
      for (final label in [
        'Tummy and pelvis',
        'Back',
        'Head and chest',
        'Shoulders and arms',
        'Legs and feet',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // No place of the picture is left without a list.
      expect(find.text('Other places'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Pelvis')).dy,
        lessThan(tester.getTopLeft(find.text('Back')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Lower back')).dy,
        greaterThan(tester.getTopLeft(find.text('Back')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Lower back')).dy,
        lessThan(tester.getTopLeft(find.text('Head and chest')).dy),
      );
      // A left and a right follow each other, left first.
      final left = tester.getTopLeft(find.text('Left hip'));
      final right = tester.getTopLeft(find.text('Right hip'));
      expect(
        left.dy < right.dy || (left.dy == right.dy && left.dx < right.dx),
        isTrue,
      );
      // One answer, whichever list a place is chosen from.
      await tester.tap(find.text('Lower back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pelvis'));
      await tester.pumpAndSettle();
      expect(chosen, ['Lower back', 'Pelvis']);
      await tester.tap(find.text('Hide the list'));
      await tester.pumpAndSettle();
      expect(find.text('Tummy and pelvis'), findsNothing);
      // What was chosen from the list is still chosen, and the line under the picture says so.
      expect(find.text('Lower back · Pelvis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('marked parts are coloured and read out', (tester) async {
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(
      tester,
      SizedBox(
        width: 400,
        child: BodyMap(value: const ['Lower tummy'], onToggle: (_) {}),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp('Marked: Lower tummy')),
      findsOneWidget,
    );
    expect(
      find.byType(Image),
      findsNWidgets(2),
    ); // the figure + the one coloured region
  });
}
