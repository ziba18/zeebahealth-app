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
          _Section('add.feel'.tr()),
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
          ]),
          _Section('add.care'.tr()),
          _Tiles([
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
          ]),
          _Section('add.remind'.tr()),
          _Tiles([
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

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ZSpace.md, bottom: ZSpace.xs),
    child: Txt(text, variant: TxtVariant.groupLabel),
  );
}

class _Tile {
  const _Tile(this.icon, this.key, this.onPressed, {this.clay = false});
  final String icon;

  /// add.json key: the title; `<key>_hint` is the line under it.
  final String key;
  final VoidCallback onPressed;
  final bool clay;
}

/// Full-width rows: an icon tile, what it is, one line on what happens. Rows (not a grid) so the words never
/// truncate on a narrow phone or with large text.
class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles);
  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) => Column(
    spacing: ZSpace.xs,
    children: [
      for (final t in tiles)
        PressScale(
          key: ValueKey(t.key),
          onPressed: t.onPressed,
          haptic: PressHaptic.selection,
          semanticsLabel: '${t.key.tr()}. ${'${t.key}_hint'.tr()}',
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpace.sm,
              vertical: ZSpace.xs,
            ),
            decoration: BoxDecoration(
              color: ZColors.surface,
              borderRadius: BorderRadius.circular(ZRadii.tile),
              border: Border.all(color: ZColors.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: t.clay ? ZColors.clayTint : ZColors.accentTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: ZIcon(
                    t.icon,
                    size: 22,
                    color: t.clay ? ZColors.clay : ZColors.accent,
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Txt(
                        t.key.tr(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Txt('${t.key}_hint'.tr(), variant: TxtVariant.secondary),
                    ],
                  ),
                ),
                ZIcon('chevron-right', size: 18, color: ZColors.ink3),
              ],
            ),
          ),
        ),
    ],
  );
}
