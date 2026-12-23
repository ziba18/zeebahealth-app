// One small sheet for every question asked before something is lost: leaving the log pages or a form with
// something entered, deleting an entry. It is Juno's, seen and measured in the app (closing "Log a symptom"
// with something entered, 18 Dec 2026): a small sheet from the bottom with a round close button, a grey tile
// with a picture, the question in bold, one grey line, and two pills side by side, the way back in grey at
// the start and the thing itself in black at the end. Before 19 Dec 2026 a form and a saved note asked in a
// red-outlined card inside the page, which was nobody's design.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'controls.dart' show BigPill;
import 'icon.dart';
import 'sheet.dart';
import 'txt.dart';

class AskSheet extends StatelessWidget {
  const AskSheet({
    super.key,
    required this.visible,
    required this.title,
    required this.message,
    required this.keepLabel,
    required this.onKeep,
    required this.actLabel,
    required this.onAct,
    this.icon = 'log-out',
    this.danger = false,
    this.keepKey,
    this.actKey,
    this.busy = false,
  });

  final bool visible;

  /// The question ("Leave without saving?").
  final String title;

  /// One grey line under it: what happens if she goes on.
  final String message;

  /// The way back ("Keep editing", "Cancel"): the grey pill, the round close button, the scrim and Back.
  final String keepLabel;
  final VoidCallback onKeep;

  /// The thing itself ("Discard", "Delete"): the black pill.
  final String actLabel;
  final VoidCallback onAct;

  /// The picture in the tile: a way out for leaving, the bin for deleting.
  final IconName icon;

  /// The thing cannot be undone (deleting): the picture is red. A question about leaving is in ink: until
  /// 19 Dec 2026 every one of these had a red cross, and a tester read "Leave without saving?" as an error.
  final bool danger;
  final Key? keepKey;
  final Key? actKey;

  /// The thing is being done: the black pill spins and cannot be pressed again.
  final bool busy;

  @override
  Widget build(BuildContext context) => ZSheet(
    visible: visible,
    onClose: onKeep,
    roundClose: true,
    closeLabel: keepLabel,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Juno's sheet is airy: the tile sits 64 under the close button's row, and the two pills 83 under
        // the grey line (measured in the app, 18 Dec 2026).
        const SizedBox(height: 52),
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ZIcon(
            icon,
            size: 24,
            color: danger ? ZColors.error : ZColors.ink,
            strokeWidth: 2.2,
          ),
        ),
        const SizedBox(height: ZSpace.lg),
        Txt(
          title,
          header: true,
          textAlign: TextAlign.center,
          maxScale: 1.3,
          style: ZFont.display.copyWith(
            fontSize: 24,
            height: 30 / 24,
            letterSpacing: -0.3,
            color: ZColors.ink,
          ),
        ),
        const SizedBox(height: ZSpace.sm),
        Txt(
          message,
          textAlign: TextAlign.center,
          maxScale: 1.4,
          style: ZFont.regular.copyWith(
            fontSize: 16,
            height: 22 / 16,
            color: ZColors.ink2,
          ),
        ),
        const SizedBox(height: 56),
        Row(
          children: [
            Expanded(
              child: BigPill(
                key: keepKey,
                label: keepLabel,
                quiet: true,
                onPressed: onKeep,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BigPill(
                key: actKey,
                label: actLabel,
                onPressed: onAct,
                loading: busy,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
