// A saved entry's own page: a pain number, a note, or both. State in EntryBloc.
//
// IT IS MADE OF THE LOG PAGES' OWN PARTS (log/log_parts.dart, Juno's, measured in the app: see the note at the
// top of log/log_sheet.dart), so a saved entry looks like the pages she filled in, asks the same things under
// the same names, and changes an answer the way the log does: a row, then a small sheet from the bottom.
//   - The frame is a record form's: the round back button, the title, one wide pill pinned at the bottom, and
//     the tab bar covered.
//   - An entry with a number: the card "Pain" with her number at its end and the white block of rows (Day,
//     How strong, How long, Where is it?, What it stopped), then the card "Note" with her words in a white box.
//   - A note without a number: the card "Note", her words, and the rows under them.
//   - A change is saved as soon as its sheet's button is pressed; the pill at the bottom only leaves.
//
// Before 19 Dec 2026 this page had its own rows ("What it felt like", "Where", "What it affected", "When",
// "Tried"), editors that opened in place, two sliders for a number the log had asked for once, a tab bar under
// it and the title "Note" over a pain number. A test agent that day: "Same record family, two layouts."
//
// What an older note holds and the log does not ask (the time of the cycle it came at, what she tried, a
// "usual" number beside the worst) is still shown, and can still be changed, on the notes that have it. A row
// for it is not offered on a note that does not: the log never asked.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/entry_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';
import '../capture/capture_text_box.dart';
import '../capture/strength_editor.dart';
import '../capture/zone_editor.dart';
import '../kit/kit.dart';
import '../log/log_parts.dart';
import '../records/urgent_note.dart';
import 'timeline_nav.dart';

String _err(String key) => key.isEmpty ? '' : 'timeline.$key'.tr();

/// The number an entry holds, or null. (An older note may hold only a "usual" number.)
num? _painOf(SymptomData s) => worstOf(s) ?? typicalOf(s);

/// A note that holds a "usual" number or words about its strength: its editor keeps both sliders.
bool _twoNumbers(SymptomData s) =>
    typicalOf(s) != null || (s.strengthText ?? '').trim().isNotEmpty;

class EntryDetail extends StatefulWidget {
  const EntryDetail({super.key, required this.from});
  final String from;

  @override
  State<EntryDetail> createState() => _EntryDetailState();
}

class _EntryDetailState extends State<EntryDetail> {
  late final EntryBloc _bloc = context.read<EntryBloc>();
  final _scroll = ScrollController();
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
    }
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
        // The log pages' head: this page shows what those pages saved.
        logHead: true,
        back: back,
        children: [
          if (!deleting) EmptyState(message: 'timeline.note_gone'.tr()),
        ],
      );
    }
    // The title is what Today and Records call it: "Pain" when it holds a number, "Note" when it is words.
    return ScreenLarge(
      title: (_painOf(rec.data) != null ? 'log.pain' : 'timeline.note').tr(),
      // The log pages' head: this page shows what those pages saved.
      logHead: true,
      back: back,
      scrollController: _scroll,
      footer: BigPill(
        key: const ValueKey('entry-done'),
        label: 'timeline.done'.tr(),
        onPressed: _back,
      ),
      children: [
        const _Urgent(),
        const _Cards(),
        const SizedBox(height: ZSpace.xs),
        const _OuterError(),
        _DeleteArea(onAsk: _bloc.askDelete, onDelete: _delete),
        _Sheets(onSave: _save),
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
/// ask before they close.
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
          danger: true,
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

/// The cards: what the entry holds, each answer a row that opens its small sheet.
class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EntryBloc>();
    final s = context.select((EntryBloc b) => b.rec?.data);
    if (s == null) return const SizedBox.shrink();

    final pain = _painOf(s);
    final words = s.words.trim();
    final where = formatWhere(s);
    // "Nothing today" reads "Nothing that day" on an entry for another day, as on the log pages.
    final past = s.date != todayKey();
    final stopped = [
      s.impacts != null
          ? realImpacts(s).map((i) => impactLabel(i, past)).join(', ')
          : gotInWayValue(s),
      s.stoppedWords.trim(),
    ].where((t) => t.isNotEmpty).join(' · ');
    final when = formatWhen(s);
    final tried = (s.tried ?? '').trim();
    // "Where is it?" and "What it stopped" are asked about a number above 0, as on the log pages; an older
    // note that has an answer keeps its row whatever its number.
    final asksAboutPain = (pain ?? 0) > 0;

    LogAskRow row(
      String key,
      IconName icon,
      String label,
      String value,
      EntryField field, {
      bool number = false,
      bool list = false,
    }) => LogAskRow(
      key: ValueKey('entry-$key'),
      icon: icon,
      label: label,
      value: value,
      number: number,
      list: list,
      onPressed: () => bloc.start(field),
    );

    final rows = LogRows(
      children: [
        // The day ends in its answer and an arrow, as every row under it does (it ended in a grey pill
        // with no arrow: a tester read it as a different kind of row, 19 Dec 2026).
        LogAskRow(
          key: const ValueKey('entry-day'),
          icon: 'calendar',
          label: 'log.day'.tr(),
          value: formatRelativeDay(s.date),
          onPressed: () => bloc.toggle(EntryField.date),
        ),
        row(
          'strength',
          'zap',
          'timeline.how_strong'.tr(),
          // One number reads as on Today ("7/10"), in the data colour: this row is where her number is on
          // this page. A note with a usual number as well says which is which, in plain words.
          pain != null && !_twoNumbers(s)
              ? '${jsNum(pain)}/10'
              : formatStrength(s),
          EntryField.strength,
          number: pain != null && !_twoNumbers(s),
        ),
        row(
          'how-long',
          'clock',
          'timeline.how_long'.tr(),
          formatDuration(s),
          EntryField.duration,
        ),
        if (asksAboutPain || where.isNotEmpty)
          row(
            'where',
            'map-pin',
            'log.where'.tr(),
            where,
            EntryField.where,
            list: true,
          ),
        if (asksAboutPain || stopped.isNotEmpty)
          row(
            'stopped',
            'activity',
            'log.stopped_label'.tr(),
            stopped,
            EntryField.impacts,
            list: true,
          ),
        if (when.isNotEmpty)
          row(
            'when',
            'calendar-days',
            'timeline.when'.tr(),
            when,
            EntryField.when,
          ),
        if (tried.isNotEmpty)
          row('tried', 'pill', 'timeline.tried'.tr(), tried, EntryField.tried),
      ],
    );

    // Her words, in a white box as on the last log page, as she wrote them (no quotation marks: they made
    // the box read as a quotation to look at), with the rows' arrow at its end: a tap opens the box to
    // write in.
    final box = PressSpring(
      key: const ValueKey('entry-words'),
      onPressed: () {
        KitHaptics.selection();
        bloc.start(EntryField.words);
      },
      scale: false,
      semanticsLabel: words.isEmpty
          ? 'log.note_label'.tr()
          : '${'log.note_label'.tr()}: $words',
      builder: (context, pressed, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: pressed ? ZColors.hairline : ZColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 10,
            top: 14,
            bottom: 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Txt(
                  words.isEmpty ? 'log.note_placeholder'.tr() : curly(words),
                  maxScale: 1.4,
                  style: ZFont.regular.copyWith(
                    fontSize: 17,
                    height: 24 / 17,
                    color: words.isEmpty ? ZColors.ink2 : ZColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: ZSpace.xxs),
              ZIcon('chevron-right', size: 18, color: ZColors.ink3),
            ],
          ),
        ),
      ),
    );

    if (pain == null) {
      return LogCard(
        key: const ValueKey('entry-card-note'),
        picture: ClayIconName.pencil,
        name: 'log.note'.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            box,
            const SizedBox(height: ZSpace.xs),
            rows,
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Her number is on the "How strong" row, in the data colour, where a tap changes it. (Until
        // 19 Dec 2026 it was at the card's end as well: a tester read the same number twice, two lines
        // apart.)
        LogCard(
          key: const ValueKey('entry-card-pain'),
          picture: ClayIconName.bolt,
          name: 'log.pain'.tr(),
          child: rows,
        ),
        LogCard(
          key: const ValueKey('entry-card-note'),
          picture: ClayIconName.pencil,
          name: 'log.note'.tr(),
          child: box,
        ),
      ],
    );
  }
}

/// The small sheets, one per answer: the log pages' own (a round close button, the question as the title, one
/// wide button). Its button saves that answer; the close button leaves it as it was.
class _Sheets extends StatelessWidget {
  const _Sheets({required this.onSave});
  final Future<void> Function([SymptomData? next]) onSave;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EntryBloc>();
    final saved = context.select((EntryBloc b) => b.rec?.data);
    final editing = context.select((EntryBloc b) => b.editing);
    final saving = context.select((EntryBloc b) => b.saving);
    final error = context.select((EntryBloc b) => b.error);
    // The draft is edited in place: its revision says when it changed.
    context.select((EntryBloc b) => b.draftRev);
    if (saved == null) return const SizedBox.shrink();
    // A sheet that is closing still draws: until it is gone it shows the saved entry.
    final d = bloc.draft ?? saved;
    // Grey "No changes to save" until the sheet holds something else than it opened with (the draft's
    // revision, selected above, redraws this on every change).
    final ready = bloc.changed || saving;

    Widget sheet(
      EntryField field,
      String title,
      Widget body, {
      bool button = true,
    }) {
      final open = editing == field && bloc.draft != null;
      return ZSheet(
        visible: open,
        onClose: bloc.cancel,
        roundClose: true,
        title: title,
        footer: button
            ? BigPill(
                key: ValueKey('entry-save-${field.name}'),
                label: (ready ? 'records.save' : 'records.no_changes').tr(),
                enabled: ready,
                loading: saving,
                onPressed: () => onSave(),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            if (open && error.isNotEmpty) ...[
              const SizedBox(height: ZSpace.sm),
              InlineError(message: _err(error)),
            ],
          ],
        ),
      );
    }

    Widget textBox({
      required String value,
      required String placeholder,
      required String label,
      required ValueChanged<String> onChanged,
      bool multiline = false,
    }) => CaptureTextBox(
      value: value,
      onChanged: onChanged,
      multiline: multiline,
      minLines: multiline ? 4 : 1,
      minHeight: multiline ? 140 : 52,
      maxHeight: multiline ? 260 : null,
      look: CaptureBoxLook.plain,
      autofocus: true,
      placeholder: placeholder,
      placeholderColor: ZColors.ink2,
      semanticsLabel: label,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The day: it is saved, and the sheet closes, as soon as one is chosen.
        sheet(
          EntryField.date,
          'log.day_title'.tr(),
          DayChooser(
            value: d.date,
            onChanged: (k) => onSave((bloc.draft ?? d).copy()..date = k),
          ),
          button: false,
        ),
        sheet(
          EntryField.words,
          'log.note'.tr(),
          textBox(
            value: d.words,
            multiline: true,
            placeholder: 'log.note_placeholder'.tr(),
            label: 'log.note_label'.tr(),
            onChanged: (t) => bloc.set((x) => x.words = t),
          ),
        ),
        sheet(
          EntryField.strength,
          'log.rate_title'.tr(),
          // The log asks for one number, so one slider. A note that already holds a usual number and a
          // worst one keeps both.
          _twoNumbers(saved)
              ? StrengthEditor(
                  typical: typicalOf(d),
                  worst: worstOf(d),
                  strengthText: d.strengthText,
                  onChanged: (v) => bloc.set(
                    (x) => x
                      ..typical = v.typical
                      ..worst = v.worst
                      ..score = v.worst
                      ..strengthText = v.strengthText,
                  ),
                )
              : PainSlider(
                  value: worstOf(d)?.round(),
                  onChanged: (n) => bloc.set(
                    (x) => x
                      ..worst = n
                      ..score = n,
                  ),
                  label: 'log.pain_slider'.tr(),
                  showLabel: false,
                  readout: true,
                  // No "Clear" here: an entry that holds a pain number keeps one (it can be changed).
                  // Cleared and saved, the entry became a "Note" that still held where the pain was and
                  // what it stopped, which the log only ever asks about a number above 0 (a tester,
                  // 19 Dec 2026). Deleting the entry is how a number comes off her record.
                  look: PainSliderLook.dots,
                  minLabel: 'today.min_label'.tr(),
                  maxLabel: 'today.max_label'.tr(),
                ),
        ),
        sheet(
          EntryField.duration,
          'log.how_long_title'.tr(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Txt('log.how_long_hint'.tr(), variant: TxtVariant.secondary),
              const SizedBox(height: ZSpace.sm),
              textBox(
                value: d.duration,
                placeholder: 'timeline.how_long_placeholder'.tr(),
                label: 'timeline.how_long_a11y'.tr(),
                onChanged: (t) => bloc.set((x) => x.duration = t),
              ),
            ],
          ),
        ),
        sheet(
          EntryField.where,
          'log.where'.tr(),
          ZoneEditor(
            value: d.zones ?? const [],
            onChanged: (z) => bloc.set((x) => x.zones = z),
            text:
                d.whereText ?? ((d.zones?.isNotEmpty ?? false) ? '' : d.where),
            onTextChanged: (t) => bloc.set((x) => x.whereText = t),
          ),
        ),
        sheet(
          EntryField.impacts,
          'log.stopped'.tr(),
          ChipGroup.multi(
            rows: true,
            semanticsLabel: 'log.stopped_label'.tr(),
            // The log's own answers. An older note may hold one no longer offered ('Work or study', 'Not
            // sure'): it stays in the list so it can be unticked.
            options: [
              for (final v in [
                ...impactOptions,
                ...(d.impacts ?? const <String>[]).where(
                  (i) => !impactOptions.contains(i),
                ),
              ])
                ChipOption(v, label: impactLabel(v, d.date != todayKey())),
            ],
            ghosts: const [],
            exclusive: const ['Nothing today', 'Not sure'],
            values: d.impacts ?? const [],
            onChanged: (v) => bloc.set((x) => x.impacts = v),
          ),
        ),
        sheet(
          EntryField.when,
          'timeline.when'.tr(),
          ChipGroup.single(
            rows: true,
            semanticsLabel: 'timeline.when'.tr(),
            options: ChipOption.list([...whenOptions, 'Not sure']),
            value: d.when,
            allowDeselect: true,
            onChanged: (v) => bloc.set((x) => x.when = v),
          ),
        ),
        sheet(
          EntryField.tried,
          'timeline.tried'.tr(),
          textBox(
            value: d.tried ?? '',
            multiline: true,
            placeholder: 'timeline.in_your_words'.tr(),
            label: 'timeline.tried_a11y_field'.tr(),
            onChanged: (t) => bloc.set((x) => x.tried = t),
          ),
        ),
      ],
    );
  }
}
