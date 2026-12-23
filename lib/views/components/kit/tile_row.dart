// The card row with a tile: one grey card with a white tile and a picture, a name (and a quiet line under
// it), and at its end a circle to tick, or an arrow for a row that opens something.
//
// THIS ROW IS A COPY OF JUNO'S, NOT A DESIGN (owner, 18 Dec 2026: "make it exactly like the apps I told you").
// Juno 3.16.1 draws one row everywhere: the list on "Log a symptom", "Today's tasks" on its Home, and the
// "Today" lists of its Medication and Pacing tabs (seen in the app on the owner's Mac and in Juno's own App
// Store pictures). Sizes are the Mac measurements divided by 0.77 (the phone app is shown at 77% there):
//   - a grey card 74 to 76 high, corners of 20, 8 between two cards;
//   - a white tile 56 across with corners of 13, 10 from the card's edge, a picture in it;
//   - the name in semibold 18, a quiet line of 14 under it where there is one;
//   - at the end a circle 24 across: an outline, or filled with a white tick. The chosen card has a 2 pt ring.
// Not copied: Juno's pictures and words; its orange ring and tick are our black ones. A row that opens
// something ends in an arrow where Juno's ends in a circle to tick (Juno's rows are things to do; ours can be
// things already saved, and a tick there would look like a box to untick).
// Used by the log pages (log/log_sheet.dart) and by Today's log (log/today_log_card.dart). Do not make
// another card row: change this one.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'clay_icon.dart';
import 'icon.dart';
import 'kit_haptics.dart';
import 'marble.dart';
import 'press_spring.dart';
import 'txt.dart';

/// The white tile with a picture in it, at the start of a card.
class ClayTile extends StatelessWidget {
  const ClayTile(this.picture, {super.key, this.size = 44, this.radius = 10});
  final ClayIconName picture;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: ClayIcon(picture, size: size * 0.74),
  );
}

/// The circle at the end of a card: an outline, or filled with a tick.
class TickCircle extends StatelessWidget {
  const TickCircle({super.key, required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? ZColors.ink : null,
      border: on ? null : Border.all(color: ZColors.borderStrong, width: 2),
    ),
    child: on
        ? ZIcon('check', size: 15, color: ZColors.onAccent, strokeWidth: 2.4)
        : null,
  );
}

/// One card: a white tile with a picture, the name, and at the end a circle to tick (or an arrow, for a card
/// that opens something).
class TileRow extends StatelessWidget {
  const TileRow({
    super.key,
    required this.picture,
    required this.name,
    required this.onPressed,
    this.ticked,
    this.caption,
    this.captionStrong = false,
    this.captionLines,
    this.value,
    this.valueColor,
    this.semanticsLabel,
    this.semanticsHint,
    this.lined = false,
  });

  /// On Today: a row with a hairline over it, no card and no picture (kit/marble.dart).
  final bool lined;
  final ClayIconName picture;
  final String name;
  final VoidCallback onPressed;

  /// Null: the card opens something, and ends in an arrow.
  final bool? ticked;

  /// A quiet line under the name.
  final String? caption;

  /// The caption says what Save will do: it is in ink, and read out when it appears.
  final bool captionStrong;

  /// Null: the caption wraps. A number: it is cut at the end of that many lines.
  final int? captionLines;

  /// Short words before the arrow (her pain number).
  final String? value;

  /// Null: ink.
  final Color? valueColor;

  /// Null: the name, the value and the caption, in that order.
  final String? semanticsLabel;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final on = ticked == true;
    final line = caption;
    final end = value;
    final spoken = semanticsLabel ?? [name, ?end, ?line].join('. ');
    if (lined) {
      return LineRow(
        label: name,
        caption: line,
        captionLines: captionLines,
        value: end,
        valueColor: valueColor,
        semanticsLabel: spoken,
        semanticsHint: semanticsHint,
        onPressed: onPressed,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.xs),
      child: PressSpring(
        onPressed: () {
          KitHaptics.selection();
          onPressed();
        },
        to: 0.985,
        semanticsLabel: spoken,
        semanticsHint: semanticsHint,
        checked: ticked,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          // With the 2 pt ring, the tile sits 10 from the card's edge.
          padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: on ? ZColors.ink : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              ClayTile(picture, size: 56, radius: 13),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Txt(
                      name,
                      maxScale: 1.4,
                      style: ZFont.semibold.copyWith(
                        fontSize: 18,
                        height: 24 / 18,
                        color: ZColors.ink,
                      ),
                    ),
                    if (line != null)
                      Semantics(
                        liveRegion: captionStrong,
                        child: Txt(
                          line,
                          maxScale: 1.4,
                          maxLines: captionLines,
                          overflow: captionLines == null
                              ? null
                              : TextOverflow.ellipsis,
                          style: ZFont.regular.copyWith(
                            fontSize: 14,
                            height: 19 / 14,
                            color: captionStrong ? ZColors.ink : ZColors.ink2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              if (end != null) ...[
                Txt(
                  end,
                  maxLines: 1,
                  maxScale: 1.3,
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 18,
                    height: 24 / 18,
                    color: valueColor ?? ZColors.ink,
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
              ],
              if (ticked == null)
                ZIcon('chevron-right', size: 20, color: ZColors.ink3)
              else
                TickCircle(on: on),
            ],
          ),
        ),
      ),
    );
  }
}
