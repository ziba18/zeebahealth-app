// Port of rn_legacy/components/zeeba/kit-parts/Txt.tsx.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';

/// The type scale (`ZType`), named like the RN variants. The last seven are old names still used by
/// auth / onboarding / profile sub-screens: don't use them in new code.
enum TxtVariant {
  largeTitle,
  hero,
  statement,
  title,
  quote,
  headline,
  body,
  secondary,
  caption,
  numeral,
  metric,
  tab,
  fieldLabel,
  groupLabel,
  section,
  eyebrow,
  // legacy
  display,
  h2,
  h3,
  bodyBold,
  small,
  smallBold,
  tiny,
}

// Built once per palette (light / dark), not once per app run: the styles carry colours.
ZPalette? _stylesFor;
Map<TxtVariant, TextStyle>? _stylesCache;
Map<TxtVariant, TextStyle> get _styles {
  if (!identical(_stylesFor, ZTheme.palette) || _stylesCache == null) {
    _stylesFor = ZTheme.palette;
    _stylesCache = _buildStyles();
  }
  return _stylesCache!;
}

Map<TxtVariant, TextStyle> _buildStyles() => {
  TxtVariant.largeTitle: ZType.largeTitle,
  TxtVariant.hero: ZType.hero,
  TxtVariant.statement: ZType.statement,
  TxtVariant.title: ZType.title,
  TxtVariant.quote: ZType.quote,
  TxtVariant.headline: ZType.headline,
  TxtVariant.body: ZType.body,
  TxtVariant.secondary: ZType.secondary,
  TxtVariant.caption: ZType.caption,
  TxtVariant.numeral: ZType.numeral,
  TxtVariant.metric: ZType.metric,
  TxtVariant.tab: ZType.tab,
  TxtVariant.fieldLabel: ZType.fieldLabel,
  TxtVariant.groupLabel: ZType.groupLabel,
  TxtVariant.section: ZType.section,
  TxtVariant.eyebrow: ZType.eyebrow,
  TxtVariant.display: ZType.largeTitle,
  TxtVariant.h2: ZType.title,
  TxtVariant.h3: ZType.headline,
  TxtVariant.bodyBold: ZType.headline,
  TxtVariant.small: ZType.secondary,
  TxtVariant.smallBold: ZType.secondary
      .merge(ZFont.semibold)
      .copyWith(color: ZColors.ink),
  TxtVariant.tiny: ZFont.regular.copyWith(
    fontSize: 13,
    height: 18 / 13,
    color: ZColors.ink2,
  ),
};

/// The TextStyle of a variant (for spans and custom text).
TextStyle txtStyle(TxtVariant v) => _styles[v]!;

/// No variant is set in capitals any more (12 Dec 2026). Card and section labels used to be small capitals
/// ("PAIN NUMBER, DAY BY DAY"); they are now written as sentences, a little larger and bolder, which reads
/// faster and matches the plain headings on Today. Kept as a function so one line brings capitals back.
bool _uppercase(TxtVariant v) => false;

/// All text. `variant` is the type scale (`ZType`). `quote` renders the serif italic: use it ONLY for her own
/// words (via [Quote]). Never pass a fontWeight for the serif (it has one face).
///
/// [maxScale] = RN `maxFontSizeMultiplier` (caps Dynamic Type / font scale for this text).
/// [header] = RN `accessibilityRole="header"`.
class Txt extends StatelessWidget {
  const Txt(
    String this.data, {
    super.key,
    this.variant = TxtVariant.body,
    this.color,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.semanticsLabel,
    this.maxScale,
    this.header = false,
    this.softWrap,
  }) : span = null;

  /// Rich text (RN nested `<Txt>`): children spans inherit the variant style.
  const Txt.rich(
    InlineSpan this.span, {
    super.key,
    this.variant = TxtVariant.body,
    this.color,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.semanticsLabel,
    this.maxScale,
    this.header = false,
    this.softWrap,
  }) : data = null;

  final String? data;
  final InlineSpan? span;
  final TxtVariant variant;
  final Color? color;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final String? semanticsLabel;
  final double? maxScale;
  final bool header;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    var s = txtStyle(variant);
    if (color != null) s = s.copyWith(color: color);
    if (style != null) s = s.merge(style);
    final scaler = maxScale == null
        ? null
        : MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxScale!);
    final text = data != null
        ? Text(
            _uppercase(variant) ? data!.toUpperCase() : data!,
            style: s,
            maxLines: maxLines,
            overflow:
                overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
            textAlign: textAlign,
            semanticsLabel: semanticsLabel,
            textScaler: scaler,
            softWrap: softWrap,
          )
        : Text.rich(
            span!,
            style: s,
            maxLines: maxLines,
            overflow:
                overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
            textAlign: textAlign,
            semanticsLabel: semanticsLabel,
            textScaler: scaler,
            softWrap: softWrap,
          );
    return header ? Semantics(header: true, child: text) : text;
  }
}

/// Typographic punctuation for DISPLAY only (the stored words never change): straight apostrophes → ’ and
/// "..." → …. In a serif italic a straight ' renders as a tick.
String curly(String text) => text.replaceAll("'", '’').replaceAll('...', '…');

/// Her words in the serif, wrapped in curly quotes (apostrophes curled for display).
class Quote extends StatelessWidget {
  const Quote(this.text, {super.key, this.maxLines, this.style});
  final String text;
  final int? maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Txt(
    '“${curly(text)}”',
    variant: TxtVariant.quote,
    maxLines: maxLines,
    style: style,
  );
}
