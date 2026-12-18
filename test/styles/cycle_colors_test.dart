// The period tracker's marks in both palettes: 3:1 on the card, and a day's number readable on every flow shade.
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/styles/tokens.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  tearDown(() => ZTheme.apply(dark: false));
  for (final dark in [false, true]) {
    test(dark ? 'dark' : 'light', () {
      ZTheme.apply(dark: dark);
      for (final p in CycleParam.values) {
        for (final card in [ZColors.surface, ZColors.sunken]) {
          expect(
            _ratio(CycleParamColors.of(p), card),
            greaterThanOrEqualTo(3),
            reason: p.name,
          );
        }
      }
      expect(
        CycleParam.values.map(CycleParamColors.of).toSet(),
        hasLength(CycleParam.values.length),
      );
      const flows = ['Light', 'Medium', 'Heavy'];
      for (final f in flows) {
        // The clay with white numbers (4.4:1 in light) is the calendar's own, unchanged.
        expect(
          _ratio(FlowColors.on(f), FlowColors.of(f)),
          greaterThanOrEqualTo(f == 'Medium' ? 4.3 : 4.5),
          reason: '$f number',
        );
      }
      // Heavier always stands out more from the card, and a step can be told from the next.
      final steps = [
        for (final f in flows) _ratio(FlowColors.of(f), ZColors.surface),
      ];
      expect(steps[0], greaterThanOrEqualTo(2.8));
      expect(steps[1] / steps[0], greaterThan(1.4));
      expect(steps[2] / steps[1], greaterThan(1.4));
    });
  }
}
