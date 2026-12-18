import 'package:flutter_test/flutter_test.dart';
import 'package:zeebahealth/styles/tokens.dart';

void main() {
  test('every whole pain number 0 to 10 has the colour of its band', () {
    // The same five bands as the doctor's document (shared severityStep): 0–2, 3–4, 5–6, 7–8, 9–10.
    const bands = [0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4];
    for (var n = 0; n <= 10; n++) {
      expect(painColor(n), severityRamp[bands[n]], reason: 'pain $n');
      expect(painColor(n), severityColor(n).bg, reason: 'pain $n');
    }
  });

  test('a number outside 0 to 10 is refused, not drawn as 0 or 10', () {
    expect(() => painColor(-1), throwsRangeError);
    expect(() => painColor(11), throwsRangeError);
  });

  test('the digit on each band stays readable (never colour alone)', () {
    expect(severityFg, hasLength(severityRamp.length));
    for (var n = 0; n <= 10; n++) {
      final c = severityColor(n);
      final l1 = c.bg.computeLuminance(), l2 = c.fg.computeLuminance();
      final ratio =
          (l1 > l2 ? l1 + 0.05 : l2 + 0.05) / (l1 > l2 ? l2 + 0.05 : l1 + 0.05);
      expect(ratio, greaterThan(4.5), reason: 'pain $n');
    }
  });

  test('each textbook phase has its own colour, from the palette, in light and dark', () {
    for (final dark in [false, true]) {
      ZTheme.apply(dark: dark);
      final colours = CyclePhaseColors.ids.map(CyclePhaseColors.of).toSet();
      expect(colours, hasLength(4), reason: dark ? 'dark' : 'light');
      expect(CyclePhaseColors.of('period'), ZColors.clay);
      expect(CyclePhaseColors.of('follicular'), ZColors.teal);
      expect(CyclePhaseColors.of('ovulation'), ZColors.gold);
      expect(CyclePhaseColors.of('luteal'), ZColors.dataDeep);
      // Not a phase (a day past the textbook 28): the neutral track, never a phase colour.
      expect(CyclePhaseColors.of(null), ZColors.chartTrack);
      expect(CyclePhaseColors.quiet('nonsense'), ZColors.chartTrack);
      expect(CyclePhaseColors.quiet('luteal').a, lessThan(1));
    }
    ZTheme.apply(dark: false);
  });
}
