// The parts the log pages are made of, shared with the page of a saved entry (timeline/entry_detail.dart) so
// that a saved entry looks like the pages she filled in: the grey card with a white tile and a name, the white
// block of rows in it, a row that asks ("Add" and an arrow, or her answer), and a row to tick.
//
// THEY ARE JUNO'S, COPIED: see the note at the top of log_sheet.dart for what was measured and where.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

/// A grey card of the later pages: a white tile and the name, then what the page asks about it.
class LogCard extends StatelessWidget {
  const LogCard({
    super.key,
    required this.picture,
    required this.name,
    required this.child,
    this.trailing,
  });
  final ClayIconName picture;
  final String name;
  final Widget child;

  /// At the end of the name's line (her pain number; the round mic button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final end = trailing;
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ZColors.sunken,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ClayTile(picture),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Txt(
                    name,
                    header: true,
                    maxScale: 1.4,
                    // The weight and size of a card's name on the first page.
                    style: ZFont.semibold.copyWith(
                      fontSize: 18,
                      height: 24 / 18,
                      color: ZColors.ink,
                    ),
                  ),
                ),
                if (end != null) ...[const SizedBox(width: ZSpace.xs), end],
              ],
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      ),
    );
  }
}

/// The white block of rows inside a card, a hairline between them that starts under the rows' names.
class LogRows extends StatelessWidget {
  const LogRows({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Container(
              height: 1,
              margin: const EdgeInsets.only(left: 56),
              color: ZColors.hairline,
            ),
          children[i],
        ],
      ],
    ),
  );
}

/// One row of the white block: a line icon, what it asks, and at the end her answer. An answer still to give
/// reads "Add" with an arrow; with [pill] the answer is a grey pill, black while its chooser is open.
class LogAskRow extends StatelessWidget {
  const LogAskRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
    this.pill = false,
    this.open = false,
    this.valueLines = 6,
    this.number = false,
  });
  final IconName icon;
  final String label;

  /// Her answer is her pain number ("7/10"): it is drawn in the data colour, as the number is wherever it
  /// shows.
  final bool number;

  /// How many lines her answer may take before it is cut. Six, on the log pages and on a saved entry alike,
  /// so that what she ticked is there whole: two things the pain stopped, or three places, used to end in
  /// "Bro…" after two lines (and with one line "Missed work or study" was cut to "Missed work or…").
  final int valueLines;

  /// Her answer in a few words ('' = none yet).
  final String value;
  final VoidCallback onPressed;
  final bool pill;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final Widget end;
    if (pill) {
      end = Container(
        // 37 high with its one line of words.
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: open ? ZColors.ink : ZColors.hairline,
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: Txt(
          value,
          maxLines: 1,
          maxScale: 1.3,
          style: ZFont.medium.copyWith(
            fontSize: 16,
            height: 21 / 16,
            color: open ? ZColors.onAccent : ZColors.ink,
          ),
        ),
      );
    } else {
      end = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Txt(
              value.isEmpty ? 'log.add'.tr() : value,
              maxLines: valueLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              maxScale: 1.3,
              style: number && value.isNotEmpty
                  ? ZFont.roundedBold.copyWith(
                      fontSize: 19,
                      height: 24 / 19,
                      color: ZColors.data,
                    )
                  : ZFont.regular.copyWith(
                      fontSize: 16,
                      height: 21 / 16,
                      color: value.isEmpty ? ZColors.ink2 : ZColors.ink,
                    ),
            ),
          ),
          const SizedBox(width: ZSpace.xxs),
          ZIcon('chevron-right', size: 18, color: ZColors.ink3),
        ],
      );
    }
    return PressSpring(
      onPressed: () {
        KitHaptics.selection();
        onPressed();
      },
      scale: false,
      semanticsLabel: value.isEmpty ? label : '$label: $value',
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : const Color(0x00000000),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.only(right: 10, top: 6, bottom: 6),
          // The question is laid out first and takes the room its words need (up to two thirds of the row),
          // so "What it stopped" is always on one line; her answer has what is left and as many lines as
          // it needs (up to [valueLines]). Until 19 Dec 2026 the answer was given room first, and a long
          // answer on a saved entry broke the question over two lines.
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Center(
                    child: ZIcon(icon, size: 20, color: ZColors.ink2),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (box.maxWidth - 56) * 0.66,
                  ),
                  child: Txt(
                    label,
                    maxScale: 1.4,
                    style: ZFont.medium.copyWith(
                      fontSize: 17,
                      height: 22 / 17,
                      color: ZColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: end,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of the white block that is an answer by itself: its words, and a circle to tick at the end.
class LogTickRow extends StatelessWidget {
  const LogTickRow({
    super.key,
    required this.label,
    required this.on,
    required this.onPressed,
  });
  final String label;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: () {
      KitHaptics.selection();
      onPressed();
    },
    scale: false,
    semanticsLabel: label,
    checked: on,
    builder: (context, pressed, child) => ColoredBox(
      color: pressed ? ZColors.sunken : const Color(0x00000000),
      child: child,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
        child: Row(
          children: [
            Expanded(
              child: Txt(
                label,
                maxScale: 1.4,
                style: ZFont.medium.copyWith(
                  fontSize: 17,
                  height: 22 / 17,
                  color: ZColors.ink,
                ),
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            TickCircle(on: on),
          ],
        ),
      ),
    ),
  );
}
