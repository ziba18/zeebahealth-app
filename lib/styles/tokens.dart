// Design tokens: port of rn_legacy/constants/zeebaUI.ts.
// Light = "ChatGPT neutral" (23 Nov 2026): white page, near-black ink, grey fills, hairline borders, one black
// main button. Colour is kept for DATA only (the pain scale, bleeding, saved, errors).
// Light mode only for now (owner, 20 Nov 2026: "keep everything in light mode for now"). The dark palette is
// kept in git history (rn_legacy/constants/zeebaUI.ts) for a later redesign.
import 'package:flutter/painting.dart';
import 'package:zeeba_shared/zeeba_shared.dart' show severityStep;

// One severityStep for the app (shared domain, used by the doctor document too).
export 'package:zeeba_shared/zeeba_shared.dart' show severityStep;

class ZColors {
  static const canvas = Color(0xFFFFFFFF);
  static const surface = Color(
    0xFFFFFFFF,
  ); // cards sit on white with a hairline edge
  static const raised = Color(0xFFFFFFFF);
  static const sunken = Color(
    0xFFF4F4F4,
  ); // input wells, pressed rows, segmented track
  static const hairline = Color(0xFFE5E5E5); // separators
  static const cardBorder = Color(0x1A000000);
  static const borderStrong = Color(
    0xFF8F8F8F,
  ); // input + chip outlines (3.2:1)
  static const ink = Color(0xFF0D0D0D);
  static const ink2 = Color(0xFF5D5D5D); // secondary label (6.7:1 on white)
  static const ink3 = Color(0xFF5D5D5D);
  static const accent = Color(
    0xFF0D0D0D,
  ); // actions, selected tab, links: ink, not a colour
  static const accentPressed = Color(0xFF3A3A3A);
  static const accentTint = Color(0xFFF4F4F4);
  static const onAccent = Color(0xFFFFFFFF);
  static const glow = Color(0x00000000); // no colour washes
  static const clay = Color(0xFFE8562A); // PERIOD / BLEEDING only
  static const clayTint = Color(0xFFFDE6DC);
  static const onClay = Color(0xFFFFFFFF);
  static const saved = Color(0xFF1E7A35);
  static const savedTint = Color(0xFFE3F4E6);
  static const error = Color(0xFFD70015);
  static const errorTint = Color(0xFFFDE4E6);
  static const chartTrack = Color(0xFFECECEC); // empty days / chart tracks
  static const white = Color(0xFFFFFFFF);
  static const scrim = Color(0x4D000000);
  static const tabBar = Color(0xF0FFFFFF);
  static const tabBarTranslucent = Color(0xB8FFFFFF);
  static const glassEdge = Color(0x1A000000);
}

/// Pain scale 0–10 in five steps (raspberry). Always shown with the digit.
const severityRamp = [
  Color(0xFFF9D3DE),
  Color(0xFFF2A0B8),
  Color(0xFFE8628A),
  Color(0xFFC81E55),
  Color(0xFF93103A),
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
  static final largeTitle = ZFont.bold.copyWith(
    fontSize: 34,
    height: _h(34, 41),
    letterSpacing: 0.37,
    color: ZColors.ink,
  );

  /// The Today prompt.
  static final hero = ZFont.bold.copyWith(
    fontSize: 22,
    height: _h(22, 27),
    letterSpacing: -0.26,
    color: ZColors.ink,
  );

  /// A data sentence above a chart ("Symptoms on 10 of the last 28 days.").
  static final statement = ZFont.bold.copyWith(
    fontSize: 26,
    height: _h(26, 31),
    letterSpacing: -0.4,
    color: ZColors.ink,
  );
  static final title = ZFont.bold.copyWith(
    fontSize: 22,
    height: _h(22, 28),
    letterSpacing: 0.35,
    color: ZColors.ink,
  );
  static final quote = ZFont.serifItalic.copyWith(
    fontSize: 18,
    height: _h(18, 25),
    color: ZColors.ink,
  );
  static final headline = ZFont.semibold.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    letterSpacing: -0.41,
    color: ZColors.ink,
  );
  static final body = ZFont.regular.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    letterSpacing: -0.41,
    color: ZColors.ink,
  );
  static final secondary = ZFont.regular.copyWith(
    fontSize: 15,
    height: _h(15, 20),
    letterSpacing: -0.24,
    color: ZColors.ink2,
  );
  static final caption = ZFont.regular.copyWith(
    fontSize: 13,
    height: _h(13, 18),
    letterSpacing: -0.08,
    color: ZColors.ink2,
  );
  static final numeral = ZFont.roundedBold.copyWith(
    fontSize: 48,
    height: _h(48, 52),
    color: ZColors.ink,
  );

  /// Dashboard tile number.
  static final metric = ZFont.roundedBold.copyWith(
    fontSize: 34,
    height: _h(34, 40),
    color: ZColors.ink,
  );
  static final tab = ZFont.medium.copyWith(
    fontSize: 10,
    height: _h(10, 12),
    letterSpacing: 0.1,
    color: ZColors.ink3,
  );
  static final fieldLabel = ZFont.semibold.copyWith(
    fontSize: 17,
    height: _h(17, 22),
    color: ZColors.ink,
  );

  /// iOS grouped-list header: small uppercase (uppercase the string yourself; Flutter has no textTransform).
  static final groupLabel = ZFont.regular.copyWith(
    fontSize: 13,
    height: _h(13, 18),
    letterSpacing: -0.08,
    color: ZColors.ink2,
  );

  /// A section over cards ("This week").
  static final section = ZFont.bold.copyWith(
    fontSize: 20,
    height: _h(20, 25),
    letterSpacing: 0.38,
    color: ZColors.ink,
  );

  /// Small caps label above a big number ("WORST THIS WEEK"); uppercase the string yourself.
  static final eyebrow = ZFont.semibold.copyWith(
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
  static const input = 12.0,
      card = 20.0,
      tile = 20.0,
      row = 12.0,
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
