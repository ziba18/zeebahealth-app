// Material theme mapped onto the Zeeba tokens, so stock widgets (text fields, dialogs, switches, date
// pickers) already look like the app. Screens still style text with ZType.
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildAppTheme() {
  final scheme = (ZTheme.dark ? ColorScheme.dark : ColorScheme.light)(
    primary: ZColors.accent,
    onPrimary: ZColors.onAccent,
    secondary: ZColors.ink2,
    surface: ZColors.surface,
    onSurface: ZColors.ink,
    error: ZColors.error,
    onError: ZColors.white,
    outline: ZColors.borderStrong,
    outlineVariant: ZColors.hairline,
  );
  return ThemeData(
    colorScheme: scheme,
    // A phone's sizes everywhere. In a browser (the design preview) Material makes its controls 8 points
    // shorter by default, so a text box that is 50 high on a phone was 37 there.
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: ZColors.canvas,
    splashFactory:
        NoSplash.splashFactory, // iOS feel: press states, not ripples
    highlightColor: Colors.transparent,
    textTheme: TextTheme(
      displayLarge: ZType.largeTitle,
      headlineMedium: ZType.title,
      titleLarge: ZType.section,
      titleMedium: ZType.headline,
      bodyLarge: ZType.body,
      bodyMedium: ZType.secondary,
      bodySmall: ZType.caption,
      labelLarge: ZType.headline,
    ),
    // iOS-style page slide (with back-swipe) on every platform, like the RN native stack.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: ZColors.ink),
    dividerColor: ZColors.hairline,
  );
}
