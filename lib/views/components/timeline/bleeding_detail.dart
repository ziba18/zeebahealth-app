// Bleeding day detail (opened from a bleeding card): status, optional flow, optional note (her words — printed on
// the GP page, so she must be able to see and edit them), date, Save, Delete. Same rules as the Log bleeding
// sheet: status required, Spotting is its own status, flow optional.
// Port of rn_legacy/components/zeeba/timeline/BleedingDetail.tsx; state in BleedingDayBloc.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/bleeding_day_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'timeline_nav.dart';

String _err(String key) => key.isEmpty ? '' : 'timeline.$key'.tr();

/// How heavy, as a saved bleeding day holds it.
const _flows = <String>['None', 'Light', 'Medium', 'Heavy'];

class BleedingDetail extends StatefulWidget {
  const BleedingDetail({super.key, required this.from});
  final String from;

  @override
  State<BleedingDetail> createState() => _BleedingDetailState();
}

class _BleedingDetailState extends State<BleedingDetail> {
  late final BleedingDayBloc _bloc = context.read<BleedingDayBloc>();
  final _confirmKey = GlobalKey();
  late final _note = TextEditingController(text: _bloc.note);
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_onBloc);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onBloc());
  }

  @override
  void dispose() {
    _bloc.removeListener(_onBloc);
    _note.dispose();
    super.dispose();
  }

  void _onBloc() {
    // The record arrived after the screen opened: show its note.
    if (_note.text.isEmpty &&
        _bloc.note.isNotEmpty &&
        _note.text != _bloc.note) {
      _note.text = _bloc.note;
    } // Removed elsewhere (e.g. sample data cleared) while open: go back rather than strand her here.
    if (_bloc.gone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _back());
    }
  }

  void _back() {
    if (_left || !mounted) return;
    _left = true;
    goBack(context, widget.from);
  }

  Future<void> _save() async {
    if (await _bloc.save()) {
      Haptics.success();
      _back();
      showToast('timeline.saved'.tr());
    }
  }

  Future<void> _delete() async {
    if (await _bloc.delete()) {
      _back();
      showToast('timeline.bleeding_deleted'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = context.select((BleedingDayBloc b) => b.rec);
    final done = context.select((BleedingDayBloc b) => b.done);
    final back = ScreenBack(widget.from, onPressed: _back);
    if (rec == null && !done) {
      return ScreenLarge(
        title: 'timeline.bleeding'.tr(),
        back: back,
        children: [EmptyState(message: 'timeline.bleeding_gone'.tr())],
      );
    }
    final bloc = _bloc;
    final date = context.select((BleedingDayBloc b) => b.date);
    final choosingDate = context.select((BleedingDayBloc b) => b.choosingDate);
    final clash = context.select((BleedingDayBloc b) => b.clash);
    final status = context.select((BleedingDayBloc b) => b.status);
    final flow = context.select((BleedingDayBloc b) => b.flow);
    final note = context.select((BleedingDayBloc b) => b.note);
    final error = context.select((BleedingDayBloc b) => b.error);
    final busy = context.select((BleedingDayBloc b) => b.busy);
    final confirming = context.select((BleedingDayBloc b) => b.confirming);
    final changed = context.select((BleedingDayBloc b) => b.changed);
    final urgent = urgentSignpost(note);

    final statusOptions = [
      ChipOption('started', label: 'timeline.status_started'.tr()),
      ChipOption('ongoing', label: 'timeline.status_ongoing'.tr()),
      ChipOption('ended', label: 'timeline.status_ended'.tr()),
      ChipOption('spotting', label: 'timeline.status_spotting'.tr()),
    ];

    final blocks = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(
            label: 'timeline.date'.tr(),
            margin: const EdgeInsets.only(bottom: ZSpace.xxs),
          ),
          DatePill(value: date, onPressed: bloc.toggleChoosingDate),
          if (choosingDate) ...[
            const SizedBox(height: ZSpace.xs),
            ZCard(
              child: DayChooser(value: date, onChanged: bloc.chooseDate),
            ),
          ],
          if (clash) ...[
            const SizedBox(height: ZSpace.xs),
            Txt(
              'timeline.clash'.tr(namedArgs: {'day': formatDay(date)}),
              variant: TxtVariant.secondary,
            ),
          ],
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(label: 'timeline.what_was_happening'.tr()),
          ChipGroup.single(
            rows: true,
            semanticsLabel: 'timeline.bleeding_status'.tr(),
            options: statusOptions,
            value: status,
            onChanged: bloc.setStatus,
          ),
        ],
      ),
      if (status != 'spotting')
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: 'timeline.flow'.tr(), optional: true),
            ChipGroup.single(
              semanticsLabel: 'timeline.flow'.tr(),
              options: ChipOption.list(_flows),
              value: flow,
              allowDeselect: true,
              onChanged: bloc.setFlow,
            ),
          ],
        ),
      if (urgent != null)
        ZCard(
          tone: CardTone.sunken,
          child: Semantics(liveRegion: true, child: Txt(urgent)),
        ),
      ZTextField(
        label: 'timeline.anything_to_note'.tr(),
        optional: true,
        controller: _note,
        onChanged: bloc.setNote,
        placeholder: 'timeline.in_your_own_words'.tr(),
        multiline: true,
        maxLength: 500,
      ),
      if (error.isNotEmpty) InlineError(message: _err(error)),
      Button(
        label: 'timeline.save'.tr(),
        onPressed: _save,
        disabled: status == null || !changed,
        loading: busy && !confirming,
      ),
      if (confirming)
        ConfirmCard(
          key: _confirmKey,
          destructive: true,
          title: 'timeline.delete_bleeding_title'.tr(),
          message: 'timeline.delete_message'.tr(),
          actions: [
            ConfirmAction(
              label: 'timeline.delete'.tr(),
              variant: ButtonVariant.destructive,
              onPressed: _delete,
            ),
            ConfirmAction(
              label: 'timeline.cancel'.tr(),
              variant: ButtonVariant.secondary,
              onPressed: bloc.cancelDelete,
            ),
          ],
        )
      else
        Button(
          variant: ButtonVariant.destructive,
          icon: 'trash-2',
          alignStart: true,
          label: 'timeline.delete_entry'.tr(),
          onPressed: () {
            bloc.askDelete();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final ctx = _confirmKey.currentContext;
              if (ctx != null && ctx.mounted) {
                Scrollable.ensureVisible(
                  ctx,
                  duration: ZMotion.base,
                  alignmentPolicy:
                      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                );
              }
            });
          },
        ),
    ];

    return ScreenLarge(
      title: 'timeline.bleeding'.tr(),
      subtitleChild: rec != null
          ? GlyphLine(
              icon: 'droplet',
              clay: true,
              text: bleedingFacts(rec.data),
            )
          : null,
      back: back,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: ZSpace.xxl),
          blocks[i],
        ],
      ],
    );
  }
}
