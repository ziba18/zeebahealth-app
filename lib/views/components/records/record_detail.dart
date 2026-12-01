// Port of rn_legacy/components/zeeba/records/RecordDetail.tsx (state in blocs/record_detail_bloc.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/record_detail_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'grouped_rows.dart';
import 'record_date_field.dart';
import 'urgent_note.dart';

/// Stored values (not translated): what she ticked is saved as written.
const _helpedOptions = ['Helped', 'A little', 'No', 'Not sure'];

List<ChipOption> _opts(Iterable<String> values) => [
  for (final v in values) ChipOption(v),
];

/// Medicine / appointment / health-history detail + editor. Used by Profile → Records (back → the list) and by
/// records opened from Evidence (back → Evidence). `id == 'new'` adds a record. `onDone` runs after Back, Save
/// and Delete — it should return to `backLabel`'s screen. Leaving with unsaved edits (Back, or a swipe /
/// system back) asks "Discard changes?" in-page.
class RecordDetail extends StatelessWidget {
  const RecordDetail({
    super.key,
    required this.kind,
    required this.id,
    required this.backLabel,
    required this.onDone,
  });

  final RecordKind kind;
  final String id;
  final String backLabel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<RecordDetailBloc>(param1: (kind: kind, id: id)),
    child: _RecordDetailView(backLabel: backLabel, onDone: onDone),
  );
}

class _RecordDetailView extends StatefulWidget {
  const _RecordDetailView({required this.backLabel, required this.onDone});
  final String backLabel;
  final VoidCallback onDone;

  @override
  State<_RecordDetailView> createState() => _RecordDetailViewState();
}

class _RecordDetailViewState extends State<_RecordDetailView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollTo({required bool end}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = end ? _scroll.position.maxScrollExtent : 0.0;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: ZMotion.base,
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _requestBack() {
    final bloc = context.read<RecordDetailBloc>();
    if (bloc.requestBack()) {
      widget.onDone();
    } else {
      _scrollTo(end: false);
    }
  }

  void _discard() {
    final held = context.read<RecordDetailBloc>().discard();
    if (held?.held ?? false) {
      // The held swipe / system back: let it through now.
      if (context.canPop()) {
        context.pop();
      } else {
        widget.onDone();
      }
    } else {
      widget.onDone();
    }
  }

  Future<void> _save() async {
    final bloc = context.read<RecordDetailBloc>();
    if (await bloc.save()) {
      Haptics.success();
      showToast(kindInfo[bloc.kind]!.saved);
      widget.onDone();
    }
  }

  Future<void> _delete() async {
    final bloc = context.read<RecordDetailBloc>();
    if (await bloc.delete()) {
      showToast(kindInfo[bloc.kind]!.deleted);
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecordDetailBloc>();
    final kind = bloc.kind;
    final info = kindInfo[kind]!;
    final hasDraft = context.select((RecordDetailBloc b) => b.draft != null);
    if (!hasDraft) {
      final loaded = context.select((RecordDetailBloc b) => b.loaded);
      return ScreenLarge(
        title: info.title,
        back: ScreenBack(widget.backLabel, onPressed: widget.onDone),
        children: [if (loaded) EmptyState(message: 'records.gone'.tr())],
      );
    }

    final dirty = context.select((RecordDetailBloc b) => b.dirty);
    final leaving = context.select((RecordDetailBloc b) => b.leaving);
    final discardAsk = context.select((RecordDetailBloc b) => b.discardAsk);
    final confirming = context.select((RecordDetailBloc b) => b.confirming);
    final isNew = bloc.isNew;

    // Swipe-back / system back: hold it and ask first.
    return PopScope(
      canPop: !dirty || leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        context.read<RecordDetailBloc>().holdPop();
        _scrollTo(end: false);
      },
      child: ScreenLarge(
        grouped: true,
        title: isNew ? info.newTitle : info.title,
        back: ScreenBack(widget.backLabel, onPressed: _requestBack),
        scrollController: _scroll,
        children: [
          if (discardAsk != null)
            Padding(
              padding: const EdgeInsets.only(bottom: ZSpace.xl),
              child: ConfirmCard(
                title: 'records.discard_title'.tr(),
                message: 'records.discard_message'.tr(),
                actions: [
                  ConfirmAction(
                    label: 'records.discard'.tr(),
                    variant: ButtonVariant.destructive,
                    onPressed: _discard,
                  ),
                  ConfirmAction(
                    label: 'records.keep_editing'.tr(),
                    variant: ButtonVariant.secondary,
                    onPressed: () =>
                        context.read<RecordDetailBloc>().keepEditing(),
                  ),
                ],
              ),
            ),
          switch (kind) {
            RecordKind.medicine => const _MedicineFields(),
            RecordKind.appointment => const _AppointmentFields(),
            _ => const _HistoryFields(),
          },
          const SizedBox(height: ZSpace.xl),
          _SaveBlock(onSave: _save),
          if (kind == RecordKind.appointment && !isNew) ...[
            const SizedBox(height: ZSpace.xl),
            // The same link on every saved appointment, whatever she ticked: a fixed reading page, never chosen
            // by her data.
            PressableCard(
              onPressed: () => context.go(Routes.learn('next-steps')),
              semanticsLabel: 'records.referrals'.tr(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt('records.referrals'.tr(), variant: TxtVariant.headline),
                  Txt(
                    'records.referrals_detail'.tr(),
                    variant: TxtVariant.secondary,
                  ),
                ],
              ),
            ),
          ],
          if (!isNew && !confirming) ...[
            const SizedBox(height: ZSpace.xl),
            Button(
              label: 'records.delete_entry'.tr(),
              variant: ButtonVariant.destructive,
              icon: 'trash-2',
              alignStart: true,
              onPressed: () {
                context.read<RecordDetailBloc>().askDelete();
                // Delete confirm replaces the button at the very end of the page: bring all of it into view.
                _scrollTo(end: true);
              },
            ),
          ],
          if (!isNew && confirming) ...[
            const SizedBox(height: ZSpace.xl),
            ConfirmCard(
              destructive: true,
              title: 'records.delete_title'.tr(),
              message: 'records.delete_message'.tr(),
              actions: [
                ConfirmAction(
                  label: 'records.delete'.tr(),
                  variant: ButtonVariant.destructive,
                  onPressed: _delete,
                ),
                ConfirmAction(
                  label: 'records.cancel'.tr(),
                  variant: ButtonVariant.secondary,
                  onPressed: () =>
                      context.read<RecordDetailBloc>().cancelDelete(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Range error, save error, Save, and what's still needed.
class _SaveBlock extends StatelessWidget {
  const _SaveBlock({required this.onSave});
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final rangeError = context.select((RecordDetailBloc b) => b.rangeError);
    final error = context.select((RecordDetailBloc b) => b.error);
    final canSave = context.select((RecordDetailBloc b) => b.canSave);
    final busy = context.select(
      (RecordDetailBloc b) => b.busy && !b.confirming,
    );
    final missing = context.select((RecordDetailBloc b) => b.missing.join('|'));
    final need = missing.isEmpty
        ? ''
        : 'records.add_to_save'.tr(
            namedArgs: {
              'need': missing
                  .split('|')
                  .map((k) => k.tr())
                  .join('records.and'.tr()),
            },
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rangeError.isNotEmpty) ...[
          InlineError(message: rangeError.tr()),
          const SizedBox(height: ZSpace.xs),
        ],
        if (error.isNotEmpty) ...[
          InlineError(message: error.tr()),
          const SizedBox(height: ZSpace.xs),
        ],
        Button(
          label: 'records.save'.tr(),
          onPressed: onSave,
          disabled: !canSave,
          loading: busy,
        ),
        if (need.isNotEmpty) ...[
          const SizedBox(height: ZSpace.xs),
          Txt(need, variant: TxtVariant.secondary, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

// ---- per-kind fields ----------------------------------------------------------------------------------------

/// Reads one value of the draft, cast to the kind's data class.
T _sel<D extends RecordData, T>(BuildContext context, T Function(D d) f) =>
    context.select((RecordDetailBloc b) => f(b.draft! as D));

void _edit<D extends RecordData>(BuildContext context, void Function(D d) f) =>
    context.read<RecordDetailBloc>().edit((d) => f(d as D));

class _Urgent extends StatelessWidget {
  const _Urgent();

  @override
  Widget build(BuildContext context) {
    final text = context.select((RecordDetailBloc b) => textOf(b.draft!));
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.xl),
      child: UrgentNote(text: text),
    );
  }
}

/// The urgent line above the group (it renders nothing for ordinary text, and then takes no space).
class _WithUrgent extends StatelessWidget {
  const _WithUrgent({required this.fields});
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final urgent = context.select(
      (RecordDetailBloc b) => urgentSignpost(textOf(b.draft!)) != null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (urgent) const _Urgent(),
        FieldGroup(children: fields),
      ],
    );
  }
}

class _MedicineFields extends StatelessWidget {
  const _MedicineFields();

  @override
  Widget build(BuildContext context) {
    final isNew = context.read<RecordDetailBloc>().isNew;
    final category = _sel<MedicineData, String?>(context, (d) => d.category);
    final name = _sel<MedicineData, String>(context, (d) => d.name);
    final dose = _sel<MedicineData, String>(context, (d) => d.dose ?? '');
    final started = _sel<MedicineData, String>(context, (d) => d.started);
    final startedPrecision = _sel<MedicineData, String>(
      context,
      (d) => d.startedPrecision,
    );
    final stopped = _sel<MedicineData, String>(context, (d) => d.stopped);
    final stoppedPrecision = _sel<MedicineData, String>(
      context,
      (d) => d.stoppedPrecision,
    );
    final helped = _sel<MedicineData, String?>(context, (d) => d.helped);
    final sideEffects = _sel<MedicineData, String>(
      context,
      (d) => d.sideEffects ?? '',
    );
    final happened = _sel<MedicineData, String>(context, (d) => d.happened);
    // Only read when the field first builds: an existing record with no stop date opens on "Still using".
    final initiallyOngoing = !isNew && stopped.isEmpty;
    return _WithUrgent(
      fields: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: 'records.what_kind'.tr(), optional: true),
            ChipGroup.single(
              options: _opts(treatmentCategories),
              ghosts: const [],
              allowDeselect: true,
              value: category,
              onChanged: (v) =>
                  _edit<MedicineData>(context, (d) => d.category = v),
              semanticsLabel: 'records.what_kind_a11y'.tr(),
            ),
          ],
        ),
        ZTextField(
          label: 'records.name'.tr(),
          hint: 'records.name_hint'.tr(),
          value: name,
          onChanged: (v) => _edit<MedicineData>(context, (d) => d.name = v),
        ),
        ZTextField(
          label: 'records.dose'.tr(),
          optional: true,
          value: dose,
          onChanged: (v) => _edit<MedicineData>(context, (d) => d.dose = v),
        ),
        RecordDateField(
          label: 'records.started'.tr(),
          value: started,
          precision: startedPrecision,
          onChanged: (v, p) => _edit<MedicineData>(
            context,
            (d) => d
              ..started = v
              ..startedPrecision = p,
          ),
        ),
        RecordDateField(
          label: 'records.stopped'.tr(),
          optional: true,
          ongoingLabel: 'records.still_using'.tr(),
          initiallyOngoing: initiallyOngoing,
          value: stopped,
          precision: stoppedPrecision,
          min: started.isNotEmpty && startedPrecision == 'exact'
              ? started
              : null,
          onChanged: (v, p) => _edit<MedicineData>(
            context,
            (d) => d
              ..stopped = v
              ..stoppedPrecision = p,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: 'records.did_help'.tr()),
            ChipGroup.single(
              options: _opts(_helpedOptions),
              allowDeselect: true,
              value: helped,
              onChanged: (v) =>
                  _edit<MedicineData>(context, (d) => d.helped = v),
              semanticsLabel: 'records.did_help'.tr(),
            ),
          ],
        ),
        ZTextField(
          label: 'records.side_effects'.tr(),
          optional: true,
          hint: 'records.own_words'.tr(),
          multiline: true,
          value: sideEffects,
          onChanged: (v) =>
              _edit<MedicineData>(context, (d) => d.sideEffects = v),
        ),
        ZTextField(
          label: 'records.noticed'.tr(),
          hint: 'records.own_words'.tr(),
          multiline: true,
          value: happened,
          onChanged: (v) => _edit<MedicineData>(context, (d) => d.happened = v),
        ),
      ],
    );
  }
}

/// An upcoming appointment (or one with no date yet) only asks forward-looking questions. "I was told / Tests or
/// prescriptions / What happens next" appear under "After the appointment" once the date is today or past — or
/// whenever Sam already wrote something in them.
class _AppointmentFields extends StatelessWidget {
  const _AppointmentFields();

  @override
  Widget build(BuildContext context) {
    final seenBy = _sel<AppointmentData, String?>(context, (d) => d.seenBy);
    final who = _sel<AppointmentData, String>(context, (d) => d.who);
    final date = _sel<AppointmentData, String>(context, (d) => d.date);
    final datePrecision = _sel<AppointmentData, String>(
      context,
      (d) => d.datePrecision,
    );
    final why = _sel<AppointmentData, String>(context, (d) => d.why);
    final said = _sel<AppointmentData, String>(context, (d) => d.said ?? '');
    final told = _sel<AppointmentData, String>(context, (d) => d.told);
    final outcomes = _sel<AppointmentData, String>(
      context,
      (d) => (d.outcomes ?? const []).join('\n'),
    );
    final tests = _sel<AppointmentData, String>(context, (d) => d.tests);
    final next = _sel<AppointmentData, String>(context, (d) => d.next);
    final notes = _sel<AppointmentData, String>(context, (d) => d.notes);
    final outcomeList = outcomes.isEmpty
        ? const <String>[]
        : outcomes.split('\n');

    final ahead =
        date.isEmpty ||
        isUpcoming(AppointmentData(date: date, datePrecision: datePrecision));
    final hasAfter =
        said.trim().isNotEmpty ||
        told.trim().isNotEmpty ||
        tests.trim().isNotEmpty ||
        next.trim().isNotEmpty ||
        outcomeList.isNotEmpty;

    return _WithUrgent(
      fields: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: 'records.who_saw'.tr()),
            ChipGroup.single(
              options: _opts(seenByOptions),
              ghosts: const [],
              allowDeselect: true,
              value: seenBy,
              onChanged: (v) =>
                  _edit<AppointmentData>(context, (d) => d.seenBy = v),
              semanticsLabel: 'records.who_saw'.tr(),
            ),
          ],
        ),
        ZTextField(
          label: 'records.name_place'.tr(),
          optional: true,
          hint: 'records.name_place_hint'.tr(),
          value: who,
          onChanged: (v) => _edit<AppointmentData>(context, (d) => d.who = v),
        ),
        RecordDateField(
          label: 'records.date'.tr(),
          allowFuture: true,
          value: date,
          precision: datePrecision,
          onChanged: (v, p) => _edit<AppointmentData>(
            context,
            (d) => d
              ..date = v
              ..datePrecision = p,
          ),
        ),
        ZTextField(
          label: ahead ? 'records.what_for'.tr() : 'records.why_went'.tr(),
          optional: true,
          multiline: true,
          value: why,
          onChanged: (v) => _edit<AppointmentData>(context, (d) => d.why = v),
        ),
        if (!ahead || hasAfter) ...[
          Txt(
            'records.after'.tr(),
            variant: TxtVariant.groupLabel,
            header: true,
          ),
          ZTextField(
            label: 'records.what_said'.tr(),
            optional: true,
            hint: 'records.own_words'.tr(),
            multiline: true,
            value: said,
            onChanged: (v) =>
                _edit<AppointmentData>(context, (d) => d.said = v),
          ),
          ZTextField(
            label: 'records.they_said'.tr(),
            hint: 'records.own_words'.tr(),
            multiline: true,
            value: told,
            onChanged: (v) =>
                _edit<AppointmentData>(context, (d) => d.told = v),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldLabel(label: 'records.happened_next'.tr(), optional: true),
              ChipGroup.multi(
                options: _opts(outcomeOptions),
                ghosts: const [],
                exclusive: const [],
                values: outcomeList,
                onChanged: (v) =>
                    _edit<AppointmentData>(context, (d) => d.outcomes = v),
                semanticsLabel: 'records.happened_next'.tr(),
              ),
            ],
          ),
          ZTextField(
            label: 'records.tests'.tr(),
            optional: true,
            multiline: true,
            value: tests,
            onChanged: (v) =>
                _edit<AppointmentData>(context, (d) => d.tests = v),
          ),
          ZTextField(
            label: 'records.next_steps'.tr(),
            optional: true,
            multiline: true,
            value: next,
            onChanged: (v) =>
                _edit<AppointmentData>(context, (d) => d.next = v),
          ),
        ],
        ZTextField(
          label: 'records.anything_else'.tr(),
          optional: true,
          multiline: true,
          value: notes,
          onChanged: (v) => _edit<AppointmentData>(context, (d) => d.notes = v),
        ),
      ],
    );
  }
}

class _HistoryFields extends StatelessWidget {
  const _HistoryFields();

  @override
  Widget build(BuildContext context) {
    final type = _sel<HistoryData, String>(context, (d) => d.type);
    final date = _sel<HistoryData, String>(context, (d) => d.date);
    final datePrecision = _sel<HistoryData, String>(
      context,
      (d) => d.datePrecision,
    );
    final told = _sel<HistoryData, String>(context, (d) => d.told);
    final done = _sel<HistoryData, String>(context, (d) => d.done);
    final result = _sel<HistoryData, String>(context, (d) => d.result);
    return _WithUrgent(
      fields: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: 'records.what_was'.tr()),
            ChipGroup.single(
              options: _opts(historyTypes),
              ghosts: const [],
              value: type.isEmpty ? null : type,
              onChanged: (v) =>
                  _edit<HistoryData>(context, (d) => d.type = v ?? ''),
              semanticsLabel: 'records.what_was'.tr(),
            ),
          ],
        ),
        RecordDateField(
          label: 'records.when'.tr(),
          value: date,
          precision: datePrecision,
          onChanged: (v, p) => _edit<HistoryData>(
            context,
            (d) => d
              ..date = v
              ..datePrecision = p,
          ),
        ),
        ZTextField(
          label: 'records.told'.tr(),
          hint: 'records.own_words'.tr(),
          multiline: true,
          value: told,
          onChanged: (v) => _edit<HistoryData>(context, (d) => d.told = v),
        ),
        ZTextField(
          label: 'records.done'.tr(),
          optional: true,
          multiline: true,
          value: done,
          onChanged: (v) => _edit<HistoryData>(context, (d) => d.done = v),
        ),
        ZTextField(
          label: 'records.result'.tr(),
          optional: true,
          hint: 'records.result_hint'.tr(),
          multiline: true,
          value: result,
          onChanged: (v) => _edit<HistoryData>(context, (d) => d.result = v),
        ),
      ],
    );
  }
}
