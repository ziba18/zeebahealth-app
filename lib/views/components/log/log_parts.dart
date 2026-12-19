// The parts the log pages are made of, shared with the page of a saved entry (timeline/entry_detail.dart) so
// that a saved entry looks like the pages she filled in: the grey card with a white tile and a name, the white
// block of rows in it, a row that asks ("Add" and an arrow, or her answer), and a row to tick.
//
// THEY ARE JUNO'S, COPIED: see the note at the top of log_sheet.dart for what was measured and where.
import 'dart:math' as math;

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
    final labelStyle = ZFont.medium.copyWith(
      fontSize: 17,
      height: 22 / 17,
      color: ZColors.ink,
    );
    final valueStyle = number && value.isNotEmpty
        ? ZFont.roundedBold.copyWith(
            fontSize: 19,
            height: 24 / 19,
            color: ZColors.data,
          )
        : ZFont.regular.copyWith(
            fontSize: 16,
            height: 21 / 16,
            color: value.isEmpty ? ZColors.ink2 : ZColors.ink,
          );
    Widget words(TextAlign align) => Txt(
      value.isEmpty ? 'log.add'.tr() : value,
      maxLines: valueLines,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      maxScale: 1.3,
      style: valueStyle,
    );
    final arrow = ZIcon('chevron-right', size: 18, color: ZColors.ink3);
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
          Flexible(child: words(TextAlign.end)),
          const SizedBox(width: ZSpace.xxs),
          arrow,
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
          // so "What it stopped" is always on one line. A short answer sits beside it, at the row's end. An
          // answer that does not fit on one line there goes UNDER the question, where it has the row's whole
          // width (see [_under]). Until 19 Dec 2026 a long answer stayed beside the question, in the third
          // of the row that was left: two things the pain stopped stacked three ragged lines high.
          child: LayoutBuilder(
            builder: (context, box) {
              final tile = SizedBox(
                width: _tile,
                child: Center(
                  child: ZIcon(icon, size: 20, color: ZColors.ink2),
                ),
              );
              final question = Txt(label, maxScale: 1.4, style: labelStyle);
              if (_under(context, box.maxWidth, labelStyle, valueStyle)) {
                return Row(
                  children: [
                    tile,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          question,
                          const SizedBox(height: 2),
                          words(TextAlign.start),
                        ],
                      ),
                    ),
                    const SizedBox(width: ZSpace.xxs),
                    arrow,
                  ],
                );
              }
              return Row(
                children: [
                  tile,
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: (box.maxWidth - _tile) * 0.66,
                    ),
                    child: question,
                  ),
                  const SizedBox(width: ZSpace.sm),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: end,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The room the row's picture takes at its start.
  static const double _tile = 56;

  /// Whether her answer goes under the question: when it would not fit on one line in what is left beside
  /// it. A number, "Add" and the day's pill always stay beside it.
  bool _under(
    BuildContext context,
    double width,
    TextStyle labelStyle,
    TextStyle valueStyle,
  ) {
    if (pill || number || value.isEmpty) return false;
    final direction = Directionality.of(context);
    final scale = MediaQuery.textScalerOf(context);
    // As Txt draws them: the body style under the row's own.
    final body = txtStyle(TxtVariant.body);
    final q = TextPainter(
      text: TextSpan(text: label, style: body.merge(labelStyle)),
      textDirection: direction,
      textScaler: scale.clamp(maxScaleFactor: 1.4),
      maxLines: 1,
    )..layout();
    final asked = math.min(q.width, (width - _tile) * 0.66);
    q.dispose();
    // What is left: the row less its picture, the question, the gap after it, and the arrow with its gap.
    // Two points are kept back, so a measure that is a hair out never leaves a word cut at the row's end.
    final beside = width - _tile - asked - ZSpace.sm - ZSpace.xxs - 18 - 2;
    if (beside <= 0) return true;
    final a = TextPainter(
      text: TextSpan(text: value, style: body.merge(valueStyle)),
      textDirection: direction,
      textScaler: scale.clamp(maxScaleFactor: 1.3),
      maxLines: 1,
    )..layout(maxWidth: beside);
    final over = a.didExceedMaxLines;
    a.dispose();
    return over;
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
