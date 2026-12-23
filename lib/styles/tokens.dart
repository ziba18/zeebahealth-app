// Design tokens: port of rn_legacy/constants/zeebaUI.ts.
// Light = "ChatGPT neutral", the look the owner approved herself on 23 Nov 2026: white page, near-black ink, grey
// fills, hairline borders, one black main button. Colour is kept for DATA only (the pain scale, bleeding, saved,
// errors, her charts). It was put back on 18 Dec 2026, after she said of the colours then in the app: "i hate the
// colors we have". Between 7 and 18 Dec the developer's side had replaced it three times ("Bloom" violet, cream
// and burgundy, then "Clay"); none of the three had been seen or approved by her. "Clay" is kept below as
// [ZPalette.clayTheme] so it can be compared, not used.
// Light mode only (owner, 20 Nov 2026: "keep everything in light mode for now. the dark mode is so ugly and
// annoying"). The dark palette stays in this file for a later redesign; utils/platform/app_appearance.dart keeps
// it switched off (`darkModeEnabled`).
import 'package:flutter/painting.dart';
import 'package:zeeba_shared/zeeba_shared.dart' show CycleParam, severityStep;

// One severityStep for the app (shared domain, used by the doctor document too).
export 'package:zeeba_shared/zeeba_shared.dart' show severityStep;

/// One set of colours. The app shows [ZPalette.light]; [ZPalette.dark] is kept for later and switched off.
///
/// Light is neutral: white, near-black and greys, so the only colour on a screen is HER DATA (the pain scale,
/// bleeding, saved, errors, the charts) and the pictures (Wren, the photographs, the clay icons). The doctor's
/// report keeps its own ink-on-white colours (shared DocColors). Contrast, both palettes: ink and ink2 on canvas
/// and on cards above 4.5:1 (ink above 7:1); onAccent on accent and on accent2 above 4.5:1.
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
    required this.teal,
    required this.tealTint,
    required this.gold,
    required this.goldTint,
    required this.data,
    required this.dataDeep,
    this.action = const Color(0xFFB90F36),
    this.actionPressed = const Color(0xFF8E0B29),
    this.hero = const Color(0xFF153CC5),
    this.thread = const Color(0xFFDCAA32),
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

  /// Supporting colours beside the burgundy (owner, 8 Dec 2026): a dusty blue and a caramel brown, for chart
  /// series and small icons. Never for a button or for anything that means saved, bleeding or an error.
  final Color teal;
  final Color tealTint;
  final Color gold;
  final Color goldTint;

  /// HER data when a chart has one series (a line, a row of bars, a counted number): the raspberry of the pain
  /// scale and of the dashboards. [dataDeep] is the burgundy beside it. Never a button, a link or a tab: those
  /// are ink ([accent]).
  final Color data;
  final Color dataDeep;

  /// The four main colours of the look the owner chose on 23 Dec 2026 (kit/marble.dart): the ONE main button of a
  /// page (crimson), the arch and the tab she is on (blue), and the fine lines (gold, never for words).
  final Color action, actionPressed, hero, thread;

  // 23 Dec 2026, the owner: "i like the design in c3 but the colors in c5" (Lovable's looks, Miro section 12).
  // The colours are C5's own: 153CC5, B90F36, DCAA32, 101014, FFFFFF, and its pale fill EFF2FC. Bleeding, saved
  // and error keep theirs, so a calendar still tells bleeding from pain. What follows is what it replaced:
  // Light = "ChatGPT neutral" (owner-approved, 23 Nov 2026; put back 18 Dec 2026). The chrome values are the ones
  // this file had on 1 Dec 2026 (commit c5d7861). The data colours (bleeding, saved, error, the two supporting
  // chart colours) are today's and untouched, so every chart and calendar keeps its meaning.
  // Contrast: ink on white 19:1, ink2 on white 6.7:1, white on the main button 19:1, outline on white 3.2:1.
  static const light = ZPalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFEFF2FC),
    hairline: Color(0xFFE5E5E5),
    cardBorder: Color(0x1A000000),
    borderStrong: Color(0xFF85868F),
    ink: Color(0xFF101014),
    ink2: Color(0xFF595959),
    ink3: Color(0xFF595959),
    accent: Color(0xFF101014),
    accent2: Color(0xFF101014),
    accentPressed: Color(0xFF3A3A3A),
    accentTint: Color(0xFFEFF2FC),
    onAccent: Color(0xFFFFFFFF),
    glow: Color(0x00000000),
    clay: Color(0xFFC4572E),
    clayTint: Color(0xFFFAE5DA),
    onClay: Color(0xFFFFFFFF),
    saved: Color(0xFF2E7566),
    savedTint: Color(0xFFDFF0EA),
    error: Color(0xFFC4161C),
    errorTint: Color(0xFFFCE3E3),
    chartTrack: Color(0xFFE6EAF7),
    white: Color(0xFFFFFFFF),
    scrim: Color(0x4D000000),
    tabBar: Color(0xF0FFFFFF),
    tabBarTranslucent: Color(0xB8FFFFFF),
    glassEdge: Color(0x1A000000),
    teal: Color(0xFF3F7C8C),
    tealTint: Color(0xFFE0EEF1),
    gold: Color(0xFFA8732A),
    goldTint: Color(0xFFF6EAD3),
    data: Color(0xFFB90F36),
    dataDeep: Color(0xFF153CC5),
  );

  // "Clay" (14 Dec 2026, the developer's side; NOT approved by the owner, and not used since 18 Dec 2026): taken from the clay icons the owner approved (the "Record ready / Charts ready /
  // Report ready" card). The burgundy and raspberry are the icons' own materials (clay_icon.dart `burg`, `rasp`),
  // so the main button runs burgundy → raspberry like the microphone; the page is the blush the card sat on; the
  // ink is the card's deep maroon. Before it: the cream-and-burgundy of 8 Dec, in git history. Data colours
  // (pain ramp, bleeding, saved, errors) are unchanged. Kept only so the two can be compared.
  // Contrast: ink on canvas 15:1, ink2 on canvas 7.3:1, white on accent 10:1, white on accent2 5.6:1.
  static const clayTheme = ZPalette(
    canvas: Color(0xFFFDF2EF),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFF8E4E1),
    hairline: Color(0xFFF0DAD8),
    cardBorder: Color(0x147A1F3A),
    borderStrong: Color(0xFF8E7379),
    ink: Color(0xFF3A0F1E),
    ink2: Color(0xFF6B4650),
    ink3: Color(0xFF6B4650),
    accent: Color(0xFF7A1F3A),
    accent2: Color(0xFFC4245A),
    accentPressed: Color(0xFF5C1129),
    accentTint: Color(0xFFFBE3E8),
    onAccent: Color(0xFFFFFFFF),
    glow: Color(0x1FC4245A),
    clay: Color(0xFFC4572E),
    clayTint: Color(0xFFFAE5DA),
    onClay: Color(0xFFFFFFFF),
    saved: Color(0xFF2E7566),
    savedTint: Color(0xFFDFF0EA),
    error: Color(0xFFC4161C),
    errorTint: Color(0xFFFCE3E3),
    chartTrack: Color(0xFFF6E4E2),
    white: Color(0xFFFFFFFF),
    scrim: Color(0x593A0F1E),
    tabBar: Color(0xF5FFFFFF),
    tabBarTranslucent: Color(0xE6FFFFFF),
    glassEdge: Color(0x147A1F3A),
    teal: Color(0xFF3F7C8C),
    tealTint: Color(0xFFE0EEF1),
    gold: Color(0xFFA8732A),
    goldTint: Color(0xFFF6EAD3),
    data: Color(0xFFC4245A),
    dataDeep: Color(0xFF7A1F3A),
  );

  static const dark = ZPalette(
    canvas: Color(0xFF171013),
    surface: Color(0xFF23181B),
    raised: Color(0xFF2D1F23),
    sunken: Color(0xFF33242A),
    hairline: Color(0xFF402D33),
    cardBorder: Color(0x14FFFFFF),
    borderStrong: Color(0xFFA89189),
    ink: Color(0xFFFBF3EE),
    ink2: Color(0xFFCDB6AE),
    ink3: Color(0xFFCDB6AE),
    accent: Color(0xFFF4A3B5),
    accent2: Color(0xFFF7BFA8),
    accentPressed: Color(0xFFE58CA1),
    accentTint: Color(0xFF4A222E),
    onAccent: Color(0xFF2A0F18),
    glow: Color(0x33A8284C),
    clay: Color(0xFFF08A5E),
    clayTint: Color(0xFF3D2218),
    onClay: Color(0xFF2A0F06),
    saved: Color(0xFF7FCDB6),
    savedTint: Color(0xFF16332C),
    error: Color(0xFFFF6B78),
    errorTint: Color(0xFF3D1A20),
    chartTrack: Color(0xFF3A282C),
    white: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
    tabBar: Color(0xF523181B),
    tabBarTranslucent: Color(0xE623181B),
    glassEdge: Color(0x1FFFFFFF),
    teal: Color(0xFF8CC4D4),
    tealTint: Color(0xFF1B323A),
    gold: Color(0xFFE5B96B),
    goldTint: Color(0xFF3A2C14),
    data: Color(0xFFF4A3B5),
    dataDeep: Color(0xFFF4A3B5),
  );
}

/// Which palette is showing. Set by [ZTheme.apply] (utils/platform/app_appearance.dart; light only while its
/// `darkModeEnabled` is false); every `ZColors.x` and `ZType.x` reads it when a widget builds, so NOTHING that uses them may be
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

  /// The edge of a text box while she is typing in it, on the signed-in pages: a pale grey, a step darker
  /// than the grey fill, with the cursor. (19 Dec 2026: a black ring round the box she was typing in read as
  /// a web form; the phone's own boxes, and Juno's, show the cursor alone. The sign-up and sign-in pages keep
  /// their own ring.)
  static Color get focusEdge => Color.lerp(hairline, borderStrong, 0.35)!;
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
  static Color get teal => ZTheme.palette.teal;
  static Color get tealTint => ZTheme.palette.tealTint;
  static Color get gold => ZTheme.palette.gold;
  static Color get goldTint => ZTheme.palette.goldTint;
  static Color get data => ZTheme.palette.data;
  static Color get dataDeep => ZTheme.palette.dataDeep;
  static Color get action => ZTheme.palette.action;
  static Color get actionPressed => ZTheme.palette.actionPressed;
  static Color get hero => ZTheme.palette.hero;
  static Color get thread => ZTheme.palette.thread;
}

/// The main button's fill: one flat crimson (23 Dec 2026; it was ink). Text on it is `ZColors.onAccent`.
class ZGradients {
  static LinearGradient get accent => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ZColors.action, ZColors.action],
  );
  static LinearGradient get accentPressed => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ZColors.actionPressed, ZColors.actionPressed],
  );
}

/// Pain scale 0–10 in five steps of one crimson, pale to deep. Always shown with the digit.
const severityRamp = [
  Color(0xFFF9DDE3),
  Color(0xFFF0A9B8),
  Color(0xFFDB6681),
  Color(0xFFB90F36),
  Color(0xFF650820),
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

/// One colour for each of the four textbook cycle phases (9 Dec 2026), so the cycle ring, the wheel and the
/// calendar's Cycle layer read the same. All four are colours the palette already had: clay (the bleeding
/// colour) for the period, the two supporting colours for the middle phases, the burgundy for the last. They are
/// always shown with the phase's name; an id that is not a phase gets the neutral track. The last phase is a DATA
/// colour ([ZColors.dataDeep]), not the button colour.
abstract final class CyclePhaseColors {
  static const ids = ['period', 'follicular', 'ovulation', 'luteal'];

  static Color of(String? id) => switch (id) {
    'period' => ZColors.clay,
    'follicular' => ZColors.teal,
    'ovulation' => ZColors.gold,
    'luteal' => ZColors.dataDeep,
    _ => ZColors.chartTrack,
  };

  /// The same phase, quiet: the phases she is not in.
  static Color quiet(String? id) => id == null || !ids.contains(id)
      ? ZColors.chartTrack
      : of(id).withValues(alpha: ZTheme.dark ? 0.42 : 0.32);
}

/// Bleeding by how heavy she said it was (16 Dec 2026): three steps either side of the clay. Heavier is deeper on
/// the light card and brighter on the dark one, so it always stands out more. No flow given = the plain clay.
abstract final class FlowColors {
  static Color of(String? flow) => switch (flow) {
    'Light' => Color(ZTheme.dark ? 0xFFB9592F : 0xFFDB8059),
    'Heavy' => Color(ZTheme.dark ? 0xFFFFC9AE : 0xFF7F2A10),
    _ => ZColors.clay,
  };

  /// A day's number written on [of].
  static Color on(String? flow) => switch (flow) {
    'Light' => ZTheme.dark ? ZColors.white : ZColors.ink,
    _ => ZColors.onClay,
  };
}

/// The period tracker's dots, one colour for each thing she can record beside bleeding. Kept apart from the clay
/// and from the textbook phases; always shown with the name (the chips under the wheel, the list for the day).
abstract final class CycleParamColors {
  static Color of(CycleParam p) {
    final (light, dark) = switch (p) {
      CycleParam.pain => (0xFFB90F36, 0xFFFF8FB0),
      CycleParam.tiredness => (0xFF8A5CC2, 0xFFC9A6F5),
      CycleParam.life => (0xFFB26A00, 0xFFF2C14E),
      CycleParam.notes => (0xFF2F6DB5, 0xFF86B9F5),
      CycleParam.care => (0xFF2E7566, 0xFF7FCDB6),
    };
    return Color(ZTheme.dark ? dark : light);
  }
}

/// The one colour for a whole pain number, 0 to 10: the same ramp on the calendar, the charts, the notes and the
/// doctor's document. Anything outside 0–10 is a mistake in the caller, not a pain level, so it throws instead of
/// being quietly drawn as 0 or 10. "No number given" has no colour: do not call this with a made-up 0.
Color painColor(int level) {
  if (level < 0 || level > 10) {
    throw RangeError.range(level, 0, 10, 'level', 'A pain number is 0 to 10');
  }
  return severityRamp[severityStep(level)];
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

  /// Headings: the page's title, Wren's greeting, the arch (Lovable's C3 has Baskerville there, which only
  /// Apple's devices carry). Newsreader's own display cut; its weight is set by the font, not by fontWeight.
  static const display = TextStyle(
    fontFamily: _serif,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('opsz', 72), FontVariation('wght', 500)],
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
  static TextStyle get largeTitle => ZFont.display.copyWith(
    fontSize: 34,
    height: _h(34, 41),
    letterSpacing: -0.6,
    color: ZColors.ink,
  );

  /// The Today prompt.
  static TextStyle get hero => ZFont.display.copyWith(
    fontSize: 22,
    height: _h(22, 27),
    letterSpacing: -0.26,
    color: ZColors.ink,
  );

  /// A data sentence above a chart ("Symptoms on 10 of the last 28 days.").
  static TextStyle get statement => ZFont.display.copyWith(
    fontSize: 26,
    height: _h(26, 31),
    letterSpacing: -0.4,
    color: ZColors.ink,
  );
  static TextStyle get title => ZFont.display.copyWith(
    fontSize: 22,
    height: _h(22, 28),
    letterSpacing: -0.2,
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
  static TextStyle get groupLabel => ZFont.semibold.copyWith(
    fontSize: 15,
    height: _h(15, 20),
    letterSpacing: -0.2,
    color: ZColors.ink,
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
    fontSize: 13,
    height: _h(13, 18),
    letterSpacing: 0,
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
  // No animation in the app is shorter than 370 ms (developer, 12 Dec 2026: shorter ones were over before
  // they could be seen). Keep new durations at or above [min].
  static const min = Duration(milliseconds: 370);
  static const fast = Duration(milliseconds: 370);
  static const base = Duration(milliseconds: 400);
  static const sheet = Duration(milliseconds: 420);

  /// Wren's flight between screens, and the fade of the page she lands on: long enough to follow.
  static const flight = Duration(milliseconds: 1500);
  static const toast = Duration(milliseconds: 3000);
}

class ZLayout {
  static const gutter = 16.0;
  static const maxContentWidth = 600.0;
}
