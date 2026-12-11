// Shared "Add bleeding" sheet: opened from Today and from Evidence (month view + day sheet) and the period
// tracker. Port of rn_legacy/components/zeeba/LogBleedingSheet.tsx; state lives in LogBleedingBloc.
//
// Usage: keep `visible` in the page and place the sheet anywhere in the page tree (ZSheet draws into the root
// overlay):  LogBleedingSheet(visible: open, onClose: () => setState(() => open = false), date: day)
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/log_bleeding_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import '../records/urgent_note.dart';

class LogBleedingSheet extends StatelessWidget {
  const LogBleedingSheet({
    super.key,
    required this.visible,
    required this.onClose,
    this.date,
    this.onSaved,
  });

  final bool visible;
  final VoidCallback onClose;

  /// Preset day (e.g. the day sheet's date). Defaults to today.
  final String? date;
  final ValueChanged<PeriodDayData>? onSaved;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<LogBleedingBloc>(),
    child: _Sheet(
      visible: visible,
      onClose: onClose,
      date: date,
      onSaved: onSaved,
    ),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.visible,
    required this.onClose,
    this.date,
    this.onSaved,
  });
  final bool visible;
  final VoidCallback onClose;
  final String? date;
  final ValueChanged<PeriodDayData>? onSaved;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _note = TextEditingController();
  late final LogBleedingBloc _bloc = context.read<LogBleedingBloc>();
  String? _shownDate;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_syncNote);
    if (widget.visible) _open();
  }

  // Choosing another day loads that day's saved note into the bloc; show it in the box too, so what she sees is
  // what Save writes (RN's note field was controlled). Typing doesn't change the day, so it never resets her text.
  void _syncNote() {
    if (_bloc.date == _shownDate) return;
    _shownDate = _bloc.date;
    if (_note.text != _bloc.note) _note.text = _bloc.note;
  }

  @override
  void didUpdateWidget(_Sheet old) {
    super.didUpdateWidget(old);
    if (widget.visible && (!old.visible || old.date != widget.date)) _open();
  }

  // After the frame: opening notifies the bloc's listeners, which can't happen while the tree is building.
  void _open() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _shownDate = null; // a fresh opening always shows the day's saved note
      _bloc.open(widget.date);
      _syncNote();
    });
  }

  @override
  void dispose() {
    _bloc.removeListener(_syncNote);
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bloc = context.read<LogBleedingBloc>();
    final wasToday = bloc.isToday;
    final day = await bloc.save(failedMessage: 'bleeding.failed'.tr());
    if (day == null || !mounted) return;
    Haptics.success();
    widget.onSaved?.call(day);
    widget.onClose();
    final what =
        (day.status == 'spotting'
                ? 'bleeding.what_spotting'
                : 'bleeding.what_bleeding')
            .tr();
    showToast(
      bloc.savedPending
          ? 'capture.saved_pending'.tr()
          : wasToday
          ? 'bleeding.saved_today'.tr(namedArgs: {'what': what})
          : 'bleeding.saved_day'.tr(
              namedArgs: {'what': what, 'day': formatRelativeDay(day.date)},
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBleedingBloc>();
    final date = context.select((LogBleedingBloc b) => b.date);
    final canSave = context.select((LogBleedingBloc b) => b.canSave);
    final saving = context.select((LogBleedingBloc b) => b.saving);
    return ZSheet(
      visible: widget.visible,
      onClose: widget.onClose,
      title: 'bleeding.title'.tr(),
      titleIcon: ZSheetTitleIcon('droplet', color: ZColors.clay),
      header: DatePill(value: date, onPressed: bloc.toggleChoosingDate),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: ZSpace.xxs,
        children: [
          Button(
            label: 'bleeding.save'.tr(),
            onPressed: _save,
            disabled: !canSave,
            loading: saving,
          ),
          // A greyed-out Save with no reason reads as broken: say the one thing it is waiting for.
          if (!canSave)
            Txt(
              'bleeding.choose_first'.tr(),
              variant: TxtVariant.caption,
              textAlign: TextAlign.center,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ZSpace.xxl,
        children: [
          const _DateChooser(),
          const _StatusChips(),
          const _FlowChips(),
          const _NoteUrgent(),
          ZTextField(
            label: 'bleeding.note_label'.tr(),
            optional: true,
            controller: _note,
            onChanged: bloc.setNote,
            placeholder: 'bleeding.note_placeholder'.tr(),
            multiline: true,
            maxLength: 500,
          ),
          const _Error(),
        ],
      ),
    );
  }
}

class _DateChooser extends StatelessWidget {
  const _DateChooser();
  @override
  Widget build(BuildContext context) {
    final choosing = context.select((LogBleedingBloc b) => b.choosingDate);
    if (!choosing) return const SizedBox.shrink();
    final date = context.select((LogBleedingBloc b) => b.date);
    return DayChooser(
      value: date,
      onChanged: context.read<LogBleedingBloc>().chooseDate,
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips();
  @override
  Widget build(BuildContext context) {
    final status = context.select((LogBleedingBloc b) => b.status);
    final isToday = context.select((LogBleedingBloc b) => b.isToday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: 'bleeding.whats_happening'.tr()),
        ChipGroup.single(
          rows: true,
          semanticsLabel: 'bleeding.status_label'.tr(),
          options: [
            ChipOption(
              'started',
              label:
                  (isToday
                          ? 'bleeding.status_started_today'
                          : 'bleeding.status_started_day')
                      .tr(),
            ),
            ChipOption('ongoing', label: 'bleeding.status_ongoing'.tr()),
            ChipOption('ended', label: 'bleeding.status_ended'.tr()),
            ChipOption('spotting', label: 'bleeding.status_spotting'.tr()),
          ],
          value: status,
          onChanged: context.read<LogBleedingBloc>().setStatus,
        ),
      ],
    );
  }
}

class _FlowChips extends StatelessWidget {
  const _FlowChips();
  @override
  Widget build(BuildContext context) {
    final spotting = context.select(
      (LogBleedingBloc b) => b.status == 'spotting',
    );
    if (spotting) return const SizedBox.shrink();
    final flow = context.select((LogBleedingBloc b) => b.flow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: 'bleeding.flow'.tr(), optional: true),
        ChipGroup.single(
          semanticsLabel: 'bleeding.flow'.tr(),
          options: ChipOption.list(bleedingFlows),
          value: flow,
          allowDeselect: true,
          onChanged: context.read<LogBleedingBloc>().setFlow,
        ),
      ],
    );
  }
}

class _NoteUrgent extends StatelessWidget {
  const _NoteUrgent();
  @override
  Widget build(BuildContext context) =>
      UrgentNote(text: context.select((LogBleedingBloc b) => b.note));
}

class _Error extends StatelessWidget {
  const _Error();
  @override
  Widget build(BuildContext context) =>
      InlineError(message: context.select((LogBleedingBloc b) => b.error));
}
