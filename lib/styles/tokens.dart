// Design tokens: port of rn_legacy/constants/zeebaUI.ts.
// Light = "Bloom" (7 Dec 2026, asked for by the owner through the developer; NOT yet seen or approved by her):
// lilac-white page, white cards with a soft tinted shadow, aubergine ink, a violet accent with a gradient main
// button. Before it: "ChatGPT neutral" (23 Nov 2026, owner-approved), in git history. Data colours unchanged.
// Light and dark (dark added 7 Dec 2026 at the developer's request; the owner said "keep everything in light
// mode for now" on 20 Nov 2026 and has not seen it). The app follows the phone's appearance setting.
import 'package:flutter/painting.dart';
import 'package:zeeba_shared/zeeba_shared.dart' show severityStep;

// One severityStep for the app (shared domain, used by the doctor document too).
export 'package:zeeba_shared/zeeba_shared.dart' show severityStep;

/// One set of colours. The app has two: [ZPalette.light] and [ZPalette.dark].
///
/// "Bloom" (7 Dec 2026): a lilac-white page, white cards, aubergine ink and a violet accent; at night a deep
/// aubergine page, raised plum cards, soft-white ink and a light violet accent that carries DARK text (so both a
/// filled button and an accent-coloured link stay readable). Colour for DATA keeps its meaning in both (the pain
/// scale, bleeding, saved, errors) and the doctor's report keeps its own ink-on-white colours (shared
/// DocColors). Contrast, both palettes: ink and ink2 on canvas and on cards above 7:1; onAccent on accent and on
/// accent2 above 5:1; accent as text on cards above 5.9:1.
class ZPalette {
  const ZPalette({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.sunken,
    required this.hairline,
    required this.cardBorder,
    required this.borderStrong,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.accent,
    required this.accent2,
    required this.accentPressed,
    required this.accentTint,
    required this.onAccent,
    required this.glow,
    required this.clay,
    required this.clayTint,
    required this.onClay,
    required this.saved,
    required this.savedTint,
    required this.error,
    required this.errorTint,
    required this.chartTrack,
    required this.white,
    required this.scrim,
    required this.tabBar,
    required this.tabBarTranslucent,
    required this.glassEdge,
  });
  final Color canvas;
  final Color surface;
  final Color raised;
  final Color sunken;
  final Color hairline;
  final Color cardBorder;
  final Color borderStrong;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color accent;
  final Color accent2;
  final Color accentPressed;
  final Color accentTint;
  final Color onAccent;
  final Color glow;
  final Color clay;
  final Color clayTint;
  final Color onClay;
  final Color saved;
  final Color savedTint;
  final Color error;
  final Color errorTint;
  final Color chartTrack;
  final Color white;
  final Color scrim;
  final Color tabBar;
  final Color tabBarTranslucent;
  final Color glassEdge;

  static const light = ZPalette(
    canvas: Color(0xFFFDF8F9),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFF8ECEF),
    hairline: Color(0xFFF1E1E6),
    cardBorder: Color(0x0F8E1B3F),
    borderStrong: Color(0xFF8F7A81),
    ink: Color(0xFF2A1019),
    ink2: Color(0xFF6B5059),
    ink3: Color(0xFF6B5059),
    accent: Color(0xFF8E1B3F),
    accent2: Color(0xFFC2315A),
    accentPressed: Color(0xFF74142F),
    accentTint: Color(0xFFFBE6EC),
    onAccent: Color(0xFFFFFFFF),
    glow: Color(0x1FC2315A),
    clay: Color(0xFFE8562A),
    clayTint: Color(0xFFFDE6DC),
    onClay: Color(0xFFFFFFFF),
    saved: Color(0xFF1E7A35),
    savedTint: Color(0xFFE3F4E6),
    error: Color(0xFFD70015),
    errorTint: Color(0xFFFDE4E6),
    chartTrack: Color(0xFFF4E6EA),
    white: Color(0xFFFFFFFF),
    scrim: Color(0x592A1019),
    tabBar: Color(0xF5FFFFFF),
    tabBarTranslucent: Color(0xE6FFFFFF),
    glassEdge: Color(0x148E1B3F),
  );

  static const dark = ZPalette(
    canvas: Color(0xFF180E12),
    surface: Color(0xFF24161B),
    raised: Color(0xFF2E1C23),
    sunken: Color(0xFF34202A),
    hairline: Color(0xFF3F2832),
    cardBorder: Color(0x14FFFFFF),
    borderStrong: Color(0xFFA68D95),
    ink: Color(0xFFFBF0F3),
    ink2: Color(0xFFCBB0B8),
    ink3: Color(0xFFCBB0B8),
    accent: Color(0xFFFF9DB6),
    accent2: Color(0xFFFFB8A6),
    accentPressed: Color(0xFFF0879F),
    accentTint: Color(0xFF4A2230),
    onAccent: Color(0xFF2A0F18),
    glow: Color(0x33C2315A),
    clay: Color(0xFFFF7A52),
    clayTint: Color(0xFF3D2019),
    onClay: Color(0xFF2A0F06),
    saved: Color(0xFF5BD07A),
    savedTint: Color(0xFF173322),
    error: Color(0xFFFF6B78),
    errorTint: Color(0xFF3D1A20),
    chartTrack: Color(0xFF3A242D),
    white: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
    tabBar: Color(0xF524161B),
    tabBarTranslucent: Color(0xE624161B),
    glassEdge: Color(0x1FFFFFFF),
  );
}

/// Which palette is showing. Set by [ZTheme.apply] (utils/platform/app_appearance.dart follows the phone's
/// setting); every `ZColors.x` and `ZType.x` reads it when a widget builds, so NOTHING that uses them may be
/// `const` or kept in a `final` across builds.
abstract final class ZTheme {
  static ZPalette _palette = ZPalette.light;
  static bool _dark = false;

  static bool get dark => _dark;
  static ZPalette get palette => _palette;

  /// Returns true when it changed (the caller then rebuilds the screen).
  static bool apply({required bool dark}) {
    if (dark == _dark) return false;
    _dark = dark;
    _palette = dark ? ZPalette.dark : ZPalette.light;
    return true;
  }
}

/// The app's colours, from the palette showing now. (Getters, not constants: see [ZTheme].)
class ZColors {
  static Color get canvas => ZTheme.palette.canvas;
  static Color get surface => ZTheme.palette.surface;
  static Color get raised => ZTheme.palette.raised;
  static Color get sunken => ZTheme.palette.sunken;
  static Color get hairline => ZTheme.palette.hairline;
  static Color get cardBorder => ZTheme.palette.cardBorder;
  static Color get borderStrong => ZTheme.palette.borderStrong;
  static Color get ink => ZTheme.palette.ink;
  static Color get ink2 => ZTheme.palette.ink2;
  static Color get ink3 => ZTheme.palette.ink3;
  static Color get accent => ZTheme.palette.accent;
  static Color get accent2 => ZTheme.palette.accent2;
  static Color get accentPressed => ZTheme.palette.accentPressed;
  static Color get accentTint => ZTheme.palette.accentTint;
  static Color get onAccent => ZTheme.palette.onAccent;
  static Color get glow => ZTheme.palette.glow;
  static Color get clay => ZTheme.palette.clay;
  static Color get clayTint => ZTheme.palette.clayTint;
  static Color get onClay => ZTheme.palette.onClay;
  static Color get saved => ZTheme.palette.saved;
  static Color get savedTint => ZTheme.palette.savedTint;
  static Color get error => ZTheme.palette.error;
  static Color get errorTint => ZTheme.palette.errorTint;
  static Color get chartTrack => ZTheme.palette.chartTrack;
  static Color get white => ZTheme.palette.white;
  static Color get scrim => ZTheme.palette.scrim;
  static Color get tabBar => ZTheme.palette.tabBar;
  static Color get tabBarTranslucent => ZTheme.palette.tabBarTranslucent;
  static Color get glassEdge => ZTheme.palette.glassEdge;
}

/// Gradients: the main button and small highlights. Text on them is `ZColors.onAccent`.
class ZGradients {
  static LinearGradient get accent => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ZColors.accent, ZColors.accent2],
  );
  static LinearGradient get accentPressed => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ZColors.accentPressed, ZColors.accent],
  );
}

/// Pain scale 0–10 in five steps (a burgundy spectrum, blush to deep wine). Always shown with the digit.
const severityRamp = [
  Color(0xFFF8DCE3),
  Color(0xFFEDAABB),
  Color(0xFFD76A88),
  Color(0xFFB0284F),
  Color(0xFF6E1230),
];
const severityFg = [
  Color(0xFF000000),
  Color(0xFF000000),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFFFFFFFF),
];

/// Fill + legible text colour for a 0–10 score. Also used for the doctor document and the PDF (ink on white).
({Color bg, Color fg}) severityColor(num n) {
  final step = severityStep(n);
  return (bg: severityRamp[step], fg: severityFg[step]);
}

// ---------- Type: Apple's own faces ----------
// Sans = the platform system font (SF Pro on iOS, Roboto on Android). Flutter's default family on iOS is
// already SF, so `null` keeps it. Numbers use tabular figures; the serif is Newsreader (bundled stand-in for
// New York) and is used ONLY for her quoted words.
const String? _sans = null;
const _serif = 'Newsreader';
const _tabular = [FontFeature.tabularFigures()];

class ZFont {
  static const regular = TextStyle(
    fontFamily: _sans,
    fontWeight: FontWeight.w400,
  );
  static const medium = TextStyle(
    fontFamily: _sans,
    fontWeight: FontWeight.w500,
  );
  static const semibold = TextStyle(
    fontFamily: _sans,
    fontWeight: FontWeight.w600,
  );
  static const bold = TextStyle(fontFamily: _sans, fontWeight: FontWeight.w700);
  static const rounded = TextStyle(
    fontFamily: _sans,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );
  static const roundedBold = TextStyle(
    fontFamily: _sans,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );

  /// The app's statements, in the serif (rarely used: SF is the app's voice).
  static const serif = TextStyle(
    fontFamily: _serif,
    fontWeight: FontWeight.w400,
  );

  /// HER words, always.
  static const serifItalic = TextStyle(
    fontFamily: _serif,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
  );
}

/// RN lineHeight (px) → Flutter height (multiplier).
double _h(double size, double lineHeight) => lineHeight / size;

/// iOS text styles. Everything the app says = SF Pro; numbers = tabular; ONLY her quoted words = serif italic.
/// Names match the RN `type` variants so ported code reads the same: `ZType.headline`.
class ZType {
  static TextStyle get largeTitle => ZFont.bold.copyWith(
    fontSize: 34,
    height: _h(34, 41),
    letterSpacing: 0.37,
    color: ZColors.ink,
  );

  /// The Today prompt.
  static TextStyle get hero => ZFont.bold.copyWith(
    fontSize: 22,
    height: _h(22, 27),
    letterSpacing: -0.26,
    color: ZColors.ink,
  );

  /// A data sentence above a chart ("Symptoms on 10 of the last 28 days.").
  static TextStyle get statement => ZFont.bold.copyWith(
    fontSize: 26,
    height: _h(26, 31),
    letterSpacing: -0.4,
    color: ZColors.ink,
  );
  static TextStyle get title => ZFont.bold.copyWith(
    fontSize: 22,
    height: _h(22, 28),
    letterSpacing: 0.35,
    color: ZColors.ink,
  );
  static TextStyle get quote => ZFont.serifItalic.copyWith(
    fontSize: 18,
    height: _h(18, 25),
    color: ZColors.ink,
  );
  static TextStyle get headline => ZFont.semibold.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    letterSpacing: -0.41,
    color: ZColors.ink,
  );
  static TextStyle get body => ZFont.regular.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    letterSpacing: -0.41,
    color: ZColors.ink,
  );
  static TextStyle get secondary => ZFont.regular.copyWith(
    fontSize: 15,
    height: _h(15, 20),
    letterSpacing: -0.24,
    color: ZColors.ink2,
  );
  static TextStyle get caption => ZFont.regular.copyWith(
    fontSize: 13,
    height: _h(13, 18),
    letterSpacing: -0.08,
    color: ZColors.ink2,
  );
  static TextStyle get numeral => ZFont.roundedBold.copyWith(
    fontSize: 48,
    height: _h(48, 52),
    color: ZColors.ink,
  );

  /// Dashboard tile number.
  static TextStyle get metric => ZFont.roundedBold.copyWith(
    fontSize: 34,
    height: _h(34, 40),
    color: ZColors.ink,
  );
  static TextStyle get tab => ZFont.medium.copyWith(
    fontSize: 10,
    height: _h(10, 12),
    letterSpacing: 0.1,
    color: ZColors.ink3,
  );
  static TextStyle get fieldLabel => ZFont.semibold.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    color: ZColors.ink,
  );

  /// iOS grouped-list header: small uppercase (uppercase the string yourself; Flutter has no textTransform).
  static TextStyle get groupLabel => ZFont.regular.copyWith(
    fontSize: 13,
    height: _h(13, 18),
    letterSpacing: -0.08,
    color: ZColors.ink2,
  );

  /// A section over cards ("This week").
  static TextStyle get section => ZFont.bold.copyWith(
    fontSize: 20,
    height: _h(20, 25),
    letterSpacing: 0.38,
    color: ZColors.ink,
  );

  /// Small caps label above a big number ("WORST THIS WEEK"); uppercase the string yourself.
  static TextStyle get eyebrow => ZFont.semibold.copyWith(
    fontSize: 12,
    height: _h(12, 16),
    letterSpacing: 0.4,
    color: ZColors.ink2,
  );
}

/// 4-pt grid.
class ZSpace {
  static const xxs = 4.0,
      xs = 8.0,
      sm = 12.0,
      md = 16.0,
      lg = 20.0,
      xl = 24.0,
      xxl = 32.0,
      xxxl = 40.0,
      huge = 56.0;
}

class ZRadii {
  static const input = 14.0,
      card = 24.0,
      tile = 22.0,
      row = 14.0,
      sheet = 28.0,
      pill = 999.0;
}

class ZHeights {
  static const primary = 50.0,
      secondary = 44.0,
      chip = 36.0,
      addChip = 36.0,
      segmented = 32.0,
      datePill = 36.0,
      minHit = 44.0;

  /// Tab bar content height, excluding the bottom safe-area inset.
  static const tabBar = 56.0;
  static const toast = 48.0;

  /// Bottom padding every ScreenLarge scroll ends with (toast + gap + 24).
  static const toastClearance = 80.0;
}

/// iOS cards are flat: no resting shadows. Only floating things (sheet, toast, the PDF paper) lift.
class ZShadows {
  static const sheet = [
    BoxShadow(offset: Offset(0, -8), blurRadius: 32, color: Color(0x2E000000)),
  ];
  static const toast = [
    BoxShadow(offset: Offset(0, 8), blurRadius: 28, color: Color(0x2E000000)),
  ];
  static const thumb = [
    BoxShadow(offset: Offset(0, 1), blurRadius: 3, color: Color(0x24000000)),
  ];
  static const paper = [
    BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0F000000)),
    BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x29000000)),
  ];
}

class ZMotion {
  static const fast = Duration(milliseconds: 200);
  static const base = Duration(milliseconds: 240);
  static const sheet = Duration(milliseconds: 260);
  static const toast = Duration(milliseconds: 3000);
}

class ZLayout {
  static const gutter = 16.0;
  static const maxContentWidth = 600.0;
}
