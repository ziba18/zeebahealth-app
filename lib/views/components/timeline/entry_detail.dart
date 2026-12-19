// Symptom entry detail: the same NotedRow layout as the capture "Here's what I noted" card, every row editable in
// place with the same editors. Date via DatePill + DayChooser (no future). Delete asks first in Juno's small
// sheet (kit/ask_sheet.dart). Port of rn_legacy/components/zeeba/timeline/EntryDetail.tsx; state in EntryBloc.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/entry_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import '../records/urgent_note.dart';
import '../capture/strength_editor.dart';
import '../capture/zone_editor.dart';
import 'entry_editors.dart' show EntryInput;
import 'timeline_nav.dart';

String _err(String key) => key.isEmpty ? '' : 'timeline.$key'.tr();

class EntryDetail extends StatefulWidget {
  const EntryDetail({super.key, required this.from});
  final String from;

  @override
  State<EntryDetail> createState() => _EntryDetailState();
}

class _EntryDetailState extends State<EntryDetail> {
  late final EntryBloc _bloc = context.read<EntryBloc>();
  final _scroll = ScrollController();
  final _editorKey = GlobalKey();
  int _revealed = 0;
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
    _scroll.dispose();
    super.dispose();
  }

  void _back() {
    if (_left || !mounted) return;
    _left = true;
    goBack(context, widget.from);
  }

  void _onBloc() {
    // The note was removed elsewhere (e.g. sample data cleared) while this screen was open: don't strand her on
    // a dead page — return to where she came from.
    if (_bloc.gone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _back());
      return;
    }
    // First layout of a just-opened editor: bring all of it (Done included) on screen (N9).
    if (_bloc.editing != null && _revealed != _bloc.opening) {
      _revealed = _bloc.opening;
      _reveal(_editorKey);
    }
  }

  void _reveal(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: ZMotion.base,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> _save([SymptomData? next]) async {
    if (await _bloc.save(next)) Haptics.success();
  }

  Future<void> _delete() async {
    if (await _bloc.delete()) {
      _back();
      showToast('timeline.note_deleted'.tr());
    } else {
      // It could not be deleted: the question closes, so the reason under it on the page can be read.
      _bloc.cancelDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = context.select((EntryBloc b) => b.rec);
    final back = ScreenBack(widget.from, onPressed: _back);
    if (rec == null) {
      final deleting = context.select((EntryBloc b) => b.deleting);
      return ScreenLarge(
        title: 'timeline.note'.tr(),
        back: back,
        children: [
          if (!deleting) EmptyState(message: 'timeline.note_gone'.tr()),
        ],
      );
    }
    final s = rec.data;
    // Title names the thing; the date lives once, in the DatePill under it (#27).
    final title = s.source == 'quick'
        ? 'timeline.rough_day'.tr()
        : s.source == 'voice'
        ? 'timeline.voice_note'.tr()
        : 'timeline.note'.tr();
    return ScreenLarge(
      title: title,
      back: back,
      scrollController: _scroll,
      children: [
        _DateRow(editorKey: _editorKey, onSave: _save),
        const SizedBox(height: ZSpace.lg),
        const _Urgent(),
        _Rows(editorKey: _editorKey, onSave: _save),
        const SizedBox(height: ZSpace.lg),
        const _OuterError(),
        _DeleteArea(onAsk: _bloc.askDelete, onDelete: _delete),
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.editorKey, required this.onSave});
  final GlobalKey editorKey;
  final Future<void> Function([SymptomData? next]) onSave;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EntryBloc>();
    final shown = context.select((EntryBloc b) => b.shown?.date ?? '');
    final editing = context.select(
      (EntryBloc b) => b.editing == EntryField.date,
    );
    final draftDate = context.select((EntryBloc b) => b.draft?.date);
    final error = context.select((EntryBloc b) => b.error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DatePill(value: shown, onPressed: () => bloc.toggle(EntryField.date)),
        if (editing && draftDate != null) ...[
          const SizedBox(height: ZSpace.xs),
          ZCard(
            key: editorKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DayChooser(
                  value: draftDate,
                  onChanged: (k) => onSave(bloc.draft!.copy()..date = k),
                ),
                InlineError(message: _err(error)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Urgent extends StatelessWidget {
  const _Urgent();

  @override
  Widget build(BuildContext context) {
    final text = context.select((EntryBloc b) {
      final d = b.draft ?? b.shown;
      return d == null ? '' : textOf(d);
    });
    final line = urgentSignpost(text);
    if (line == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.lg),
      child: UrgentNote(text: text),
    );
  }
}

class _OuterError extends StatelessWidget {
  const _OuterError();

  @override
  Widget build(BuildContext context) {
    final editing = context.select((EntryBloc b) => b.editing != null);
    final error = context.select((EntryBloc b) => b.error);
    if (editing || error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.lg),
      child: InlineError(message: _err(error)),
    );
  }
}

/// "Delete entry", and the question it asks first: Juno's small sheet (kit/ask_sheet.dart), as the log pages
/// ask before they close. Before 19 Dec 2026 the question was a red-outlined card in the page.
class _DeleteArea extends StatelessWidget {
  const _DeleteArea({required this.onAsk, required this.onDelete});
  final VoidCallback onAsk;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final confirming = context.select((EntryBloc b) => b.confirming);
    final deleting = context.select((EntryBloc b) => b.deleting);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Button(
          variant: ButtonVariant.destructive,
          icon: 'trash-2',
          alignStart: true,
          label: 'timeline.delete_entry'.tr(),
          onPressed: onAsk,
        ),
        AskSheet(
          visible: confirming,
          icon: 'trash-2',
          title: 'timeline.delete_note_title'.tr(),
          message: 'timeline.delete_message'.tr(),
          keepLabel: 'timeline.cancel'.tr(),
          onKeep: context.read<EntryBloc>().cancelDelete,
          actLabel: 'timeline.delete'.tr(),
          onAct: onDelete,
          busy: deleting,
        ),
      ],
    );
  }
}

/// The card of rows: each row, or its editor in place when open.
class _Rows extends StatelessWidget {
  const _Rows({required this.editorKey, required this.onSave});
  final GlobalKey editorKey;
  final Future<void> Function([SymptomData? next]) onSave;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EntryBloc>();
    final s = context.select((EntryBloc b) => b.rec?.data);
    final editing = context.select((EntryBloc b) => b.editing);
    // The draft is edited in place: its revision says when it changed.
    context.select((EntryBloc b) => b.draftRev);
    final draft = bloc.draft;
    if (s == null) return const SizedBox.shrink();
    final isQuick = s.source == 'quick';

    Widget editor(String label, Widget control) => _EditorBlock(
      key: editorKey,
      label: label,
      onDone: () => onSave(),
      child: control,
    );

    final words = s.words.trim();
    // A grey card with a hairline between the rows: Juno's own lists (its log pages and "Choose the form",
    // seen in the app, 19 Dec 2026). The same card as the log pages, so a saved note looks like the page she
    // filled in.
    return ZCard(
      tone: CardTone.sunken,
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpace.md,
        vertical: ZSpace.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What it felt like — her own words only (never for a quick log without words).
          if (editing == EntryField.words && draft != null)
            editor(
              'timeline.felt_like'.tr(),
              _TextEditor(
                initial: draft.words,
                multiline: true,
                placeholder: 'timeline.in_your_words'.tr(),
                semanticsLabel: 'timeline.felt_like_a11y'.tr(),
                onChanged: (t) => bloc.set((d) => d.words = t),
              ),
            )
          else
            NotedRow(
              first: true,
              label: 'timeline.felt_like'.tr(),
              quote: words.isEmpty ? null : words,
              onPressed: () => bloc.start(EntryField.words),
              addLabel: 'timeline.add_felt_like'.tr(),
            ),
          if (editing == EntryField.where && draft != null)
            editor(
              'timeline.where'.tr(),
              ZoneEditor(
                value: draft.zones ?? const [],
                onChanged: (z) => bloc.set((d) => d.zones = z),
                text:
                    draft.whereText ??
                    ((draft.zones?.isNotEmpty ?? false) ? '' : draft.where),
                onTextChanged: (t) => bloc.set((d) => d.whereText = t),
              ),
            )
          else
            NotedRow(
              label: 'timeline.where'.tr(),
              value: formatWhere(s),
              onPressed: () => bloc.start(EntryField.where),
              addLabel: 'timeline.add_where'.tr(),
            ),
          if (editing == EntryField.strength && draft != null)
            editor(
              'timeline.how_strong'.tr(),
              isQuick
                  ? SeverityRow(
                      label: 'timeline.how_strong'.tr(),
                      showLabel: false,
                      value: worstOf(draft)?.round(),
                      onChanged: (n) => bloc.set(
                        (d) => d
                          ..worst = n
                          ..score = n,
                      ),
                    )
                  : StrengthEditor(
                      typical: typicalOf(draft),
                      worst: worstOf(draft),
                      strengthText: draft.strengthText,
                      onChanged: (v) => bloc.set(
                        (d) => d
                          ..typical = v.typical
                          ..worst = v.worst
                          ..score = v.worst
                          ..strengthText = v.strengthText,
                      ),
                    ),
            )
          else
            NotedRow(
              label: 'timeline.how_strong'.tr(),
              value: formatStrength(s),
              onPressed: () => bloc.start(EntryField.strength),
              addLabel: 'timeline.add_how_strong'.tr(),
            ),
          if (editing == EntryField.when && draft != null)
            editor(
              'timeline.when'.tr(),
              ChipGroup.single(
                rows: true,
                semanticsLabel: 'timeline.when'.tr(),
                options: ChipOption.list([...whenOptions, 'Not sure']),
                value: draft.when,
                allowDeselect: true,
                onChanged: (v) => bloc.set((d) => d.when = v),
              ),
            )
          else
            NotedRow(
              label: 'timeline.when'.tr(),
              value: formatWhen(s),
              onPressed: () => bloc.start(EntryField.when),
              addLabel: 'timeline.add_when'.tr(),
            ),
          // How long — her free text ("since Tuesday"). Separate from When: a chip never clears it.
          if (editing == EntryField.duration && draft != null)
            editor(
              'timeline.how_long'.tr(),
              _TextEditor(
                initial: draft.duration,
                placeholder: 'timeline.how_long_placeholder'.tr(),
                semanticsLabel: 'timeline.how_long_a11y'.tr(),
                onChanged: (t) => bloc.set((d) => d.duration = t),
              ),
            )
          else
            NotedRow(
              label: 'timeline.how_long'.tr(),
              value: formatDuration(s),
              onPressed: () => bloc.start(EntryField.duration),
              addLabel: 'timeline.add_how_long'.tr(),
            ),
          if (editing == EntryField.impacts && draft != null)
            editor(
              'timeline.affected'.tr(),
              ChipGroup.multi(
                rows: true,
                semanticsLabel: 'timeline.affected'.tr(),
                // Older notes may hold a value no longer offered ('Work or study'): keep it showing so it can be
                // unticked.
                options: ChipOption.list([
                  ...impactOptions,
                  ...(draft.impacts ?? const <String>[]).where(
                    (i) => !impactOptions.contains(i) && i != 'Not sure',
                  ),
                  'Not sure',
                ]),
                exclusive: const ['Nothing today', 'Not sure'],
                values: draft.impacts ?? const [],
                onChanged: (v) => bloc.set((d) => d.impacts = v),
              ),
            )
          else
            NotedRow(
              label: 'timeline.affected'.tr(),
              quote: s.stoppedWords.trim().isEmpty
                  ? null
                  : s.stoppedWords.trim(),
              value: gotInWayValue(s),
              onPressed: () => bloc.start(EntryField.impacts),
              addLabel: 'timeline.add_affected'.tr(),
            ),
          if (editing == EntryField.tried && draft != null)
            editor(
              'timeline.tried'.tr(),
              _TextEditor(
                initial: draft.tried ?? '',
                multiline: true,
                placeholder: 'timeline.in_your_words'.tr(),
                semanticsLabel: 'timeline.tried_a11y_field'.tr(),
                onChanged: (t) => bloc.set((d) => d.tried = t),
              ),
            )
          else
            NotedRow(
              label: 'timeline.tried'.tr(),
              quote: (s.tried ?? '').trim().isEmpty ? null : s.tried!.trim(),
              onPressed: () => bloc.start(EntryField.tried),
              addLabel: 'timeline.add_tried'.tr(),
            ),
        ],
      ),
    );
  }
}

/// Editor block shown in place of a row: caption label, control, Done / Cancel. A white box in the grey card,
/// as the note box is on the log pages.
class _EditorBlock extends StatelessWidget {
  const _EditorBlock({
    super.key,
    required this.label,
    required this.child,
    required this.onDone,
  });
  final String label;
  final Widget child;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EntryBloc>();
    final saving = context.select((EntryBloc b) => b.saving);
    final error = context.select((EntryBloc b) => b.error);
    // A white box: what is inside is on white again, so its chips keep their outline.
    return OnGrey(
      value: false,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: ZSpace.xs),
        padding: const EdgeInsets.all(ZSpace.sm),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(ZRadii.input),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(label, variant: TxtVariant.caption),
            const SizedBox(height: ZSpace.sm),
            child,
            if (error.isNotEmpty) ...[
              const SizedBox(height: ZSpace.sm),
              InlineError(message: _err(error)),
            ],
            const SizedBox(height: ZSpace.sm),
            Row(
              children: [
                Button(
                  variant: ButtonVariant.text,
                  label: 'timeline.cancel'.tr(),
                  onPressed: bloc.cancel,
                ),
                const SizedBox(width: ZSpace.sm),
                // The one black button of the box, as "Done" is on the log pages' small sheets.
                Expanded(
                  child: Button(
                    label: 'timeline.done'.tr(),
                    loading: saving,
                    onPressed: onDone,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A text field that starts from the draft's value and reports each change.
class _TextEditor extends StatefulWidget {
  const _TextEditor({
    required this.initial,
    required this.placeholder,
    required this.semanticsLabel,
    required this.onChanged,
    this.multiline = false,
  });
  final String initial;
  final String placeholder;
  final String semanticsLabel;
  final ValueChanged<String> onChanged;
  final bool multiline;

  @override
  State<_TextEditor> createState() => _TextEditorState();
}

class _TextEditorState extends State<_TextEditor> {
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EntryInput(
    controller: _ctrl,
    placeholder: widget.placeholder,
    semanticsLabel: widget.semanticsLabel,
    onChanged: widget.onChanged,
    multiline: widget.multiline,
    autofocus: true,
  );
}
