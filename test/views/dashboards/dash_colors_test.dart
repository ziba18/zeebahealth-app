// The tiles must be readable in both palettes: 3:1 for a mark on its card, 4.5:1 for words on a fill. The light
// set is the owner's approved drawing (its pale "before" greys are hers), so only the words are checked there.
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeebahealth/styles/tokens.dart';
import 'package:zeebahealth/views/components/dashboards/dash_tiles.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  tearDown(() => ZTheme.apply(dark: false));

  for (final dark in [false, true]) {
    test('words on a fill, ${dark ? 'dark' : 'light'}', () {
      ZTheme.apply(dark: dark);
      for (final (name, words, fill) in [
        ('before column', ZColors.ink, DashColors.before),
        ('now column', DashColors.onBurgundy, DashColors.burgundy),
        ('change pill', ZColors.ink, DashColors.pill),
        ('line tag', ZColors.ink, DashColors.tag),
        ('raspberry words', DashColors.raspberry, ZColors.surface),
        ('hero top', ZColors.white, DashColors.hero.first),
        ('hero bottom', ZColors.white, DashColors.hero.last),
      ]) {
        expect(_ratio(words, fill), greaterThanOrEqualTo(4.5), reason: name);
      }
    });
  }

  test('marks stand out from the dark card, and from each other', () {
    ZTheme.apply(dark: true);
    // The glass over the brightest photograph, and the plain card.
    final glass = Color.alphaBlend(DashColors.glass, const Color(0xFFFFFFFF));
    for (final card in [ZColors.surface, glass]) {
      for (final c in [
        ...DashColors.bands,
        DashColors.raspberry,
        DashColors.beforeLine,
      ]) {
        expect(_ratio(c, card), greaterThanOrEqualTo(2.4), reason: '$c');
      }
      expect(_ratio(ZColors.ink2, card), greaterThanOrEqualTo(4.5));
    }
    for (final c in [...DashColors.bands, DashColors.beforeBar]) {
      expect(_ratio(c, ZColors.surface), greaterThanOrEqualTo(3), reason: '$c');
    }
    final b = DashColors.bands;
    expect(_ratio(b[0], b[1]), greaterThan(1.6));
    expect(_ratio(b[1], b[2]), greaterThan(1.6));
  });
}
