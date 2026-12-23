import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeebahealth/styles/tokens.dart';
import 'package:zeebahealth/utils/platform/app_appearance.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

/// Counts how often its state is created: a refresh must not throw anything away.
class _Field extends StatefulWidget {
  const _Field();
  @override
  State<_Field> createState() => _FieldState();
}

int _created = 0;

class _FieldState extends State<_Field> {
  final controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    _created++;
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ZColors.canvas,
    child: Column(
      children: [
        TextField(controller: controller),
        const Txt('Hello', variant: TxtVariant.body),
      ],
    ),
  );
}

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _ratio(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  tearDown(AppAppearance.instance.reset);

  test('both palettes keep text readable (contrast)', () {
    for (final p in [ZPalette.light, ZPalette.dark]) {
      for (final bg in [p.canvas, p.surface, p.raised]) {
        expect(_ratio(p.ink, bg), greaterThan(7), reason: 'ink');
        expect(_ratio(p.ink2, bg), greaterThan(4.5), reason: 'ink2');
        expect(_ratio(p.accent, bg), greaterThan(4.5), reason: 'accent text');
        expect(_ratio(p.borderStrong, bg), greaterThan(3), reason: 'outline');
      }
      expect(_ratio(p.onAccent, p.accent), greaterThan(4.5));
      expect(_ratio(p.onAccent, p.accent2), greaterThan(4.5));
      expect(_ratio(p.error, p.surface), greaterThan(4.5));
      expect(_ratio(p.saved, p.surface), greaterThan(4.5));
    }
  });

  testWidgets(
    'switching to dark recolours the screen in place and keeps what she typed',
    (tester) async {
      _created = 0;
      // The switch itself, for the day the owner asks for a dark look. In the app it is off (next test).
      AppAppearance.darkModeEnabled = true;
      AppAppearance.instance.init();
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: _Field())),
      );
      await tester.enterText(find.byType(TextField), 'half a note');
      Color page() => tester
          .widget<ColoredBox>(
            find
                .descendant(
                  of: find.byType(_Field),
                  matching: find.byType(ColoredBox),
                )
                .first,
          )
          .color;
      Color ink() {
        final rich = tester.widget<RichText>(
          find.descendant(
            of: find.byType(Txt),
            matching: find.byType(RichText),
          ),
        );
        return rich.text.style!.color!;
      }

      expect(ZTheme.dark, isFalse);
      expect(page(), ZPalette.light.canvas);
      expect(ink(), ZPalette.light.ink);

      AppAppearance.instance.setMode(AppearanceMode.dark);
      await tester.pump();
      expect(ZTheme.dark, isTrue);
      expect(page(), ZPalette.dark.canvas);
      expect(ink(), ZPalette.dark.ink);
      expect(find.text('half a note'), findsOneWidget);
      expect(_created, 1, reason: 'nothing was rebuilt from scratch');

      // "Same as phone": follows the phone's setting, live.
      AppAppearance.instance.setMode(AppearanceMode.system);
      await tester.pump();
      expect(page(), ZPalette.light.canvas);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pump();
      expect(page(), ZPalette.dark.canvas);
      expect(find.text('half a note'), findsOneWidget);
    },
  );

  testWidgets(
    'light only (owner, 20 Nov 2026): a dark phone or an old choice of dark still gets the light palette',
    (tester) async {
      expect(AppAppearance.darkModeEnabled, isFalse);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      AppAppearance.instance.init();
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: _Field())),
      );
      expect(ZTheme.dark, isFalse);
      expect(ZTheme.palette, same(ZPalette.light));

      AppAppearance.instance.setMode(AppearanceMode.dark);
      await tester.pump();
      expect(ZTheme.dark, isFalse);
      expect(ZTheme.palette, same(ZPalette.light));
      // The home-screen widget is told the same.
      expect(AppAppearance.instance.shown, AppearanceMode.light);
    },
  );

  test('the light page is white with near-black ink, and colour is left for her data', () {
    const p = ZPalette.light;
    expect(p.canvas, const Color(0xFFFFFFFF));
    expect(p.surface, const Color(0xFFFFFFFF));
    expect(p.ink, const Color(0xFF101014));
    // Links and chosen chips are ink; the one main button is crimson (owner, 23 Dec 2026).
    expect(p.action, const Color(0xFFB90F36));
    expect(_ratio(p.onAccent, p.action), greaterThan(4.5));
    expect(_ratio(p.white, p.hero), greaterThan(4.5));
    expect(p.accent, p.ink);
    expect(p.accent2, p.ink);
    // Her data keeps its colours.
    expect(p.data, const Color(0xFFB90F36));
    expect(p.dataDeep, const Color(0xFF153CC5));
    expect(_ratio(p.data, p.surface), greaterThan(4.5));
  });

  test('one tap moves to the next choice', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    AppAppearance.instance.init();
    expect(AppAppearance.instance.mode.value, AppearanceMode.system);
    AppAppearance.instance.cycle();
    expect(AppAppearance.instance.mode.value, AppearanceMode.light);
    AppAppearance.instance.cycle();
    expect(AppAppearance.instance.mode.value, AppearanceMode.dark);
    AppAppearance.instance.cycle();
    expect(AppAppearance.instance.mode.value, AppearanceMode.system);
  });
}
