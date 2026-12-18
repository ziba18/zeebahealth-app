// The plain list: a quiet grey label, then one-line rows.
//
// Copied from the pages ChatGPT and Lovable designed for Zeeba Health on 18 Dec 2026 (the owner: "use the
// chatgpt and the lovable for designing everything"). ChatGPT: the chat "Records UI Mockup" in her account,
// three pictures (Records, Home, Log). Lovable: the project "Zeeba Health pages", `src/styles.css`. Both draw
// two kinds of row, and this file has both:
//   - a HISTORY row (Lovable `.history-row`, and ChatGPT's own chat history): words at the start, quiet text at
//     the end, no line under it and no arrow. `PlainRow(divider: false, chevron: false)`.
//   - a LIST row (Lovable `.plain-row`, ChatGPT's "For your doctor" rows): a hairline under it and an arrow at
//     the end when it opens something. The default.
// Do not restyle them from imagination: open those two sources (Miro board, section 9), then change this file.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'icon.dart';
import 'press_spring.dart';
import 'txt.dart';

/// The label over a group of rows ("Today", "Previous 7 days", "For your doctor"): small, semibold, grey, as
/// the labels of a chat history are.
class GroupLabel extends StatelessWidget {
  const GroupLabel(
    this.text, {
    super.key,
    this.first = false,
    this.form = false,
    this.trailing,
  });
  final String text;

  /// The first label on a page sits closer to what is above it.
  final bool first;

  /// The name of a part of a form ("Pain", "Bleeding", "Note" on the log page): one size up, as in ChatGPT's
  /// picture of the Log page.
  final bool form;

  /// Something small at the end of the label's line ("Clear" beside "Pain": Lovable's log page).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final label = Txt(
      text,
      variant: form ? TxtVariant.groupLabel : TxtVariant.eyebrow,
      color: ZColors.ink2,
      header: true,
    );
    final end = trailing;
    return Padding(
      padding: EdgeInsets.only(
        top: first ? ZSpace.xs : ZSpace.xl,
        bottom: ZSpace.xxs,
      ),
      child: end == null
          ? label
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: label),
                end,
              ],
            ),
    );
  }
}

/// One row: her words (or a name) on one line at the start; a quiet value at the end; a chevron when it opens
/// something. Rows in a group are separated by a hairline; the last one has none.
class PlainRow extends StatelessWidget {
  const PlainRow({
    super.key,
    required this.title,
    this.value,
    this.trailing,
    this.onPressed,
    this.last = false,
    this.divider = true,
    this.chevron = true,
    this.expanded,
    this.semanticsLabel,
    this.semanticsHint,
  });

  final String title;

  /// Quiet text at the end of the row (a day, a time, an answer).
  final String? value;

  /// In place of [value] when the end of the row is more than grey text (the pain number in its colour).
  final Widget? trailing;
  final VoidCallback? onPressed;

  /// The last row of a group: no hairline under it.
  final bool last;

  /// A hairline under the row. False for a history row.
  final bool divider;

  /// An arrow at the end of a row that opens something. False for a history row.
  final bool chevron;

  /// For a row that opens its answer under itself: true while it is open, and the arrow then points down
  /// (Lovable's rows under "Something else"). Null for a row that goes to another page.
  final bool? expanded;
  final String? semanticsLabel;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final end =
        trailing ??
        ((value ?? '').isEmpty
            ? null
            : Txt(
                value!,
                variant: TxtVariant.secondary,
                color: ZColors.ink2,
                maxLines: 1,
                maxScale: 1.4,
              ));
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: last || !divider
              ? null
              : Border(bottom: BorderSide(color: ZColors.hairline)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpace.sm),
          child: Row(
            children: [
              Expanded(child: Txt(title, maxLines: 1)),
              if (end != null) ...[
                const SizedBox(width: ZSpace.sm),
                // The end of the row never takes more than half the screen: her words keep room, on a small
                // phone with large text too.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.5,
                  ),
                  child: end,
                ),
              ],
              if (onPressed != null && chevron) ...[
                const SizedBox(width: ZSpace.xs),
                ZIcon(
                  expanded == true ? 'chevron-down' : 'chevron-right',
                  size: 18,
                  color: ZColors.ink3,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final label =
        semanticsLabel ??
        [title, value ?? ''].where((t) => t.isNotEmpty).join(', ');
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: row,
      );
    }
    return PressSpring(
      onPressed: onPressed,
      scale: false,
      semanticsLabel: label,
      semanticsHint: semanticsHint,
      builder: (context, pressed, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: pressed ? ZColors.sunken : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      ),
      child: row,
    );
  }
}
