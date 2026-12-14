// "Add": the one place to put anything into the app (7 Dec 2026). Before this, a note started on Today, a
// medicine or an appointment lived three taps down in Profile, and a reminder somewhere else again. Now the
// same sheet opens from Today and from Evidence, and every kind of entry is one tap from it. It adds no new
// kind of data: each tile opens the form that already existed.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../reminders/reminder_sheet.dart';

/// [onBleeding] opens the screen's own bleeding sheet (Today and Evidence each own one). [from] is the visible
/// title of the screen it was opened from: the back label of a record form.
Future<void> showAddSheet(
  BuildContext context, {
  required VoidCallback onBleeding,
  required String from,
}) {
  // The sheet lives on the root navigator; the tiles act on the screen underneath once it has closed.
  final capture = context.read<CaptureBloc>();
  final router = GoRouter.of(context);
  void record(RecordKind kind) => router.pushNamed(
    RouteNames.recordDetail,
    pathParameters: {'kind': kindInfo[kind]!.slug, 'id': 'new'},
    queryParameters: {'from': from},
  );
  // What she chose. It runs only once the sheet has gone: a sheet leaves with an animation and then removes the
  // top route, which would otherwise be the form the tile had just opened.
  VoidCallback? chosen;
  return showZSheet(
    context,
    title: 'add.title'.tr(),
    builder: (sheetContext, close) {
      void then(VoidCallback action) {
        chosen = action;
        close();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Tiles([
            _Tile(
              'zap',
              'add.symptom',
              () => then(
                () => capture.openCapture(
                  const CaptureOptions(mode: CaptureMode.type),
                ),
              ),
            ),
            _Tile(
              'mic',
              'add.speak',
              () => then(
                () => capture.openCapture(
                  const CaptureOptions(mode: CaptureMode.speak),
                ),
              ),
            ),
            _Tile(
              'droplet',
              'add.bleeding',
              () => then(onBleeding),
              clay: true,
            ),

            _Tile(
              'pill',
              'add.medicine',
              () => then(() => record(RecordKind.medicine)),
            ),
            _Tile(
              'stethoscope',
              'add.appointment',
              () => then(() => record(RecordKind.appointment)),
            ),
            _Tile(
              'clipboard-list',
              'add.history',
              () => then(() => record(RecordKind.history)),
            ),

            _Tile(
              'bell',
              'add.remind_medicine',
              () => then(() => showReminderSheet(context)),
            ),
            _Tile(
              'calendar',
              'add.remind_appointment',
              () => then(
                () =>
                    showReminderSheet(context, kind: ReminderKind.appointment),
              ),
            ),
          ]),
        ],
      );
    },
  ).then((_) => chosen?.call());
}

class _Tile {
  const _Tile(this.icon, this.key, this.onPressed, {this.clay = false});
  final String icon;

  /// add.json key: `<key>_short` is the caption under the circle; the key itself and `<key>_hint` are what a
  /// screen reader says.
  final String key;
  final VoidCallback onPressed;
  final bool clay;
}

/// Everything she can add, three to a row: a circle with an icon and a short caption under it (15 Dec 2026,
/// developer: "forms should be simplified"). It was eight full-width rows under three headings, each with a
/// second line, and did not fit one screen. The longer wording is still what a screen reader reads.
class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles);
  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ZSpace.sm),
    child: Column(
      spacing: ZSpace.md,
      children: [
        for (var r = 0; r < tiles.length; r += 3)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = r; i < r + 3; i++)
                Expanded(
                  child: i < tiles.length
                      ? _circle(tiles[i])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    ),
  );

  Widget _circle(_Tile t) => PressScale(
    key: ValueKey(t.key),
    onPressed: t.onPressed,
    haptic: PressHaptic.selection,
    semanticsLabel: '${t.key.tr()}. ${'${t.key}_hint'.tr()}',
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZSpace.xxs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.clay ? ZColors.clayTint : ZColors.accentTint,
              shape: BoxShape.circle,
            ),
            child: ZIcon(
              t.icon,
              size: 28,
              color: t.clay ? ZColors.clay : ZColors.accent,
            ),
          ),
          const SizedBox(height: ZSpace.xs),
          Txt(
            '${t.key}_short'.tr(),
            textAlign: TextAlign.center,
            maxLines: 2,
            maxScale: 1.4,
            style: ZFont.semibold.copyWith(
              fontSize: 14,
              height: 18 / 14,
              color: ZColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
