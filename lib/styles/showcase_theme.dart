// The look of the guided tour's card. The card is drawn by the flow_showcase package, which reads its colours,
// text styles and buttons from Flutter's own Material library (`package:flutter/material.dart`), not from
// `material_ui`, which the rest of the app is themed with. Without this the card would use Flutter's stock
// purple. MaterialAppChild puts this theme above the navigator; nothing else in the app reads it.
// flow_showcase is built on Flutter's own Material library, so its theme has to come from there.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as fm;
import 'package:flutter/widgets.dart';

import 'tokens.dart';

fm.ThemeData buildShowcaseTheme({bool tight = false}) {
  final scheme = fm.ColorScheme.fromSeed(
    seedColor: ZColors.accent,
    primary: ZColors.accent,
    onPrimary: ZColors.onAccent,
    surface: ZColors.raised,
    onSurface: ZColors.ink,
  );
  return fm.ThemeData(
    colorScheme: scheme,
    splashFactory: fm.NoSplash.splashFactory,
    textTheme: fm.TextTheme(
      titleMedium: ZType.headline,
      bodyMedium: ZType.secondary,
    ),
    // A dark pill for Next / Done, plain text for Skip: the app's own button look.
    elevatedButtonTheme: fm.ElevatedButtonThemeData(
      style: fm.ElevatedButton.styleFrom(
        backgroundColor: ZColors.accent,
        foregroundColor: ZColors.onAccent,
        elevation: 0,
        // 84 across for "Next" and for "Done" alike (with 20 at each side "Done" came out 2 wider, and the
        // row of step dots beside it has no room to give on a 360-wide phone). [tight], on a phone
        // narrower than that: 64 across with smaller words, which is what leaves the twelve dots their 232.
        minimumSize: Size(tight ? 64 : 84, 48),
        padding: EdgeInsets.symmetric(horizontal: tight ? 10 : 16),
        shape: const StadiumBorder(),
        textStyle: ZType.headline.copyWith(
          color: ZColors.onAccent,
          fontSize: tight ? 15 : null,
        ),
      ),
    ),
    textButtonTheme: fm.TextButtonThemeData(
      style: fm.TextButton.styleFrom(
        foregroundColor: ZColors.ink2,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: ZType.secondary,
      ),
    ),
  );
}
