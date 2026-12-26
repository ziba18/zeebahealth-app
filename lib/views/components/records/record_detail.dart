// Port of rn_legacy/components/zeeba/records/RecordDetail.tsx (state in blocs/record_detail_bloc.dart).
//
// A NEW record is asked ONE QUESTION A PAGE, as Juno's "Add medication" asks (owner, 21 Dec 2026: "Yes, copy
// Juno exactly"). The pages are the log pages' frame (log/log_sheet.dart, measured in Juno 3.16.1): the
// question as the title in bold 26, Juno's dots for how far she is under it, one grey card holding the one
// question, and ONE pinned pill: black "Continue", then "Save" on the last page; grey while the page still
// needs something, and its words then say what ("Add a name"). Back goes to the page before; on the first
// page it leaves, as before. The pages follow each other sideways. A page is never left out because it is
// optional: "Continue" passes it, as in Juno.
//   - Medicine or treatment: what it is called, what kind, how much, when she started, still using or when
//     she stopped, did it help, anything to add (side effects, what she noticed).
//   - Appointment: who she saw (and their name or the place), when, what it is for (why she went, once it
//     is past), what happened (only once it is today or past), anything to add.
//   - Test or result: what it was, when, what she was told, anything to add (what was done, the result).
// A SAVED record still opens as one page with a card for each question: a page per question does not suit
// changing one answer (the owner was told so when she chose this).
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
import '../reminders/record_reminder.dart';
import 'grouped_rows.dart';
import 'record_date_field.dart';
import 'urgent_note.dart';

/// Stored values (not translated): what she ticked is saved as written.
const _helpedOptions = ['Helped', 'A little', 'No', 'Not sure'];

List<ChipOption> _opts(Iterable<String> values) => [
  for (final v in values) ChipOption(v),
];

/// One page of a new record: which question it asks, its title, and what must be there before "Continue".
class _Page {
  const _Page(this.id, this.title, [this.needs = const []]);
  final String id;

  /// records.json key of the question, as the page's title.
  final String title;

  /// `missingFor` keys this page answers: "Continue" waits for them.
  final List<String> needs;
}

const _toldByDoctorType = 'Told to me by a doctor';

/// The pages of a new record, in order. An appointment's "What happened" page is there only once its date
/// is today or past (as on the one-page form).
List<_Page> _pagesFor(RecordData d) {
  if (d is MedicineData) {
    return const [
      _Page('name', 'records.page_name', ['records.need_name']),
      _Page('kind', 'records.page_kind'),
      _Page('dose', 'records.page_dose'),
      _Page('started', 'records.page_started', ['records.need_started']),
      _Page('stopped', 'records.page_stopped'),
      _Page('helped', 'records.page_helped'),
      _Page('more', 'records.page_more'),
    ];
  }
  if (d is AppointmentData) {
    final ahead =
        d.date.isEmpty ||
        isUpcoming(
          AppointmentData(date: d.date, datePrecision: d.datePrecision),
        );
    return [
      const _Page('who', 'records.page_who', ['records.need_who']),
      _Page(
        'when',
        ahead ? 'records.page_when_ahead' : 'records.page_when_past',
        const ['records.need_date'],
      ),
      _Page('why', ahead ? 'records.page_why_ahead' : 'records.page_why_past'),
      if (!ahead) const _Page('after', 'records.page_after'),
      const _Page('notes', 'records.page_more'),
    ];
  }
  final h = d as HistoryData;
  return [
    const _Page('what', 'records.page_what', ['records.need_what']),
    const _Page('when', 'records.page_when_past', ['records.need_when']),
    _Page(
      'told',
      h.type == _toldByDoctorType
          ? 'records.page_told_doctor'
          : 'records.page_told',
    ),
    const _Page('more', 'records.page_more'),
  ];
}

/// Medicine / appointment / health-history detail + editor. Used by Profile → Records (back → the list) and by
/// records opened from Evidence (back → Evidence). `id == 'new'` adds a record. `onDone` runs after Back, Save
/// and Delete — it should return to `backLabel`'s screen. Leaving with unsaved edits (Back, or a swipe /
/// system back) asks "Discard changes?", and Delete asks first too: each in Juno's small sheet
/// (kit/ask_sheet.dart), as the log pages ask before they close.
class RecordDetail extends StatelessWidget {
  const RecordDetail({
    super.key,
    required this.kind,
    required this.id,
    required this.backLabel,
    required this.onDone,
    this.onSaved,
    this.day,
  });

  final RecordKind kind;
  final String id;
  final String backLabel;
  final VoidCallback onDone;

  /// Runs after Save, in place of [onDone], where the page that opened this one must know she saved: the log
  /// page comes back only when she left its form without saving.
  final VoidCallback? onSaved;

  /// For a new record: the day it starts on (YYYY-MM-DD), when she came from a day.
  final String? day;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) =>
        locator<RecordDetailBloc>(param1: (kind: kind, id: id), param2: day),
    child: _RecordDetailView(
      backLabel: backLabel,
      onDone: onDone,
      onSaved: onSaved,
    ),
  );
}

class _RecordDetailView extends StatefulWidget {
  const _RecordDetailView({
    required this.backLabel,
    required this.onDone,
    this.onSaved,
  });
  final String backLabel;
  final VoidCallback onDone;
  final VoidCallback? onSaved;

  @override
  State<_RecordDetailView> createState() => _RecordDetailViewState();
}

class _RecordDetailViewState extends State<_RecordDetailView> {
  final _scroll = ScrollController();

  /// A new record's page (one question a page), counted from 0.
  int _page = 0;

  /// The last move went forward (the next page comes in from the right) or back.
  bool _forward = true;

  void _go(int page) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _forward = page > _page;
      _page = page;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _requestBack() {
    if (context.read<RecordDetailBloc>().requestBack()) widget.onDone();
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
      // Wren beside the words, as on a save from the log pages (one saved message in the app); a save that is
      // still waiting to be sent has the plain tick there too.
      showToast(
        bloc.savedPending
            ? 'capture.saved_pending'.tr()
            : kindInfo[bloc.kind]!.saved,
        proud: !bloc.savedPending,
      );
      (widget.onSaved ?? widget.onDone)();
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
        logHead: true,
        back: ScreenBack(widget.backLabel, onPressed: widget.onDone),
        children: [if (loaded) EmptyState(message: 'records.gone'.tr())],
      );
    }

    final dirty = context.select((RecordDetailBloc b) => b.dirty);
    final leaving = context.select((RecordDetailBloc b) => b.leaving);
    final asking = context.select((RecordDetailBloc b) => b.discardAsk != null);
    final confirming = context.select((RecordDetailBloc b) => b.confirming);
    final deleting = context.select(
      (RecordDetailBloc b) => b.busy && b.confirming,
    );
    final isNew = bloc.isNew;
    if (isNew) {
      return _pager(context, dirty: dirty, leaving: leaving, asking: asking);
    }

    // Swipe-back / system back: hold it and ask first.
    return PopScope(
      canPop: !dirty || leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // A question is already up: Back answers it (its sheet closes). It is not asked a second one.
        if (asking || confirming) return;
        context.read<RecordDetailBloc>().holdPop();
      },
      child: ScreenLarge(
        grouped: true,
        // The log pages' head: a form is a page of the log (Juno's "Add medication" has the same title row
        // as its log pages).
        logHead: true,
        title: isNew ? info.newTitle : info.title,
        back: ScreenBack(widget.backLabel, onPressed: _requestBack),
        scrollController: _scroll,
        // Pinned: Save (and what is still needed for it) never sits below a long form (10 Dec 2026).
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SaveBlock(onSave: _save),
            // This page's two questions. They sit here, outside the scrolling form, so they are there
            // wherever she has scrolled to.
            AskSheet(
              visible: asking,
              title: 'records.discard_title'.tr(),
              message: 'records.discard_message'.tr(),
              keepLabel: 'records.keep_editing'.tr(),
              onKeep: () => context.read<RecordDetailBloc>().keepEditing(),
              actLabel: 'records.discard'.tr(),
              onAct: _discard,
            ),
            if (!isNew)
              AskSheet(
                visible: confirming,
                icon: 'trash-2',
                danger: true,
                title: 'records.delete_title'.tr(),
                message: 'records.delete_message'.tr(),
                keepLabel: 'records.cancel'.tr(),
                onKeep: () => context.read<RecordDetailBloc>().cancelDelete(),
                actLabel: 'records.delete'.tr(),
                onAct: _delete,
                busy: deleting,
              ),
          ],
        ),
        children: [
          // Short form first: the optional questions she has not answered wait behind "+ ..." chips.
          ChangeNotifierProvider(
            create: (_) => _Reveal(),
            child: switch (kind) {
              RecordKind.medicine => const _MedicineFields(),
              RecordKind.appointment => const _AppointmentFields(),
              _ => const _HistoryFields(),
            },
          ),
          // Its reminder, on the thing itself. It reads the draft, so a stop date just chosen counts.
          Builder(
            builder: (context) {
              context.select((RecordDetailBloc b) => b.revision);
              return RecordReminder(data: bloc.draft!);
            },
          ),
          if (kind == RecordKind.appointment && !isNew) ...[
            const SizedBox(height: ZSpace.xl),
            // The same link on every saved appointment, whatever she ticked: a fixed reading page, never chosen
            // by her data.
            PressableCard(
              // The grey card of this page's questions (it was the one white card with an outline here).
              flat: true,
              onPressed: () => context.pushNamed(
                RouteNames.learn,
                pathParameters: {'page': 'next-steps'},
              ),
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
          if (!isNew) ...[
            const SizedBox(height: ZSpace.xl),
            Button(
              label: 'records.delete_entry'.tr(),
              variant: ButtonVariant.destructive,
              icon: 'trash-2',
              alignStart: true,
              onPressed: () => context.read<RecordDetailBloc>().askDelete(),
            ),
          ],
        ],
      ),
    );
  }

  /// A new record: one question a page (see the top of this file).
  Widget _pager(
    BuildContext context, {
    required bool dirty,
    required bool leaving,
    required bool asking,
  }) {
    final bloc = context.read<RecordDetailBloc>();
    final kind = bloc.kind;
    // The pages depend on the draft (an appointment's date decides whether "What happened" is asked).
    context.select((RecordDetailBloc b) => b.revision);
    final pages = _pagesFor(bloc.draft!);
    final at = _page.clamp(0, pages.length - 1);
    final page = pages[at];
    final last = at == pages.length - 1;
    final missing = bloc.missing;
    final need = page.needs.where(missing.contains).toList();
    final field = switch (kind) {
      RecordKind.medicine => _MedicineFields(only: page.id),
      RecordKind.appointment => _AppointmentFields(only: page.id),
      _ => _HistoryFields(only: page.id),
    };
    final reduce = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: (!dirty && at == 0) || leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (asking) return;
        // A swipe or the phone's Back goes to the page before, as the round button does.
        if (at > 0) {
          _go(at - 1);
        } else {
          context.read<RecordDetailBloc>().holdPop();
        }
      },
      child: ScreenLarge(
        grouped: true,
        logHead: true,
        rise: false,
        title: page.title.tr(),
        subtitleChild: PageDots(count: pages.length, at: at),
        // Back: the page before; on the first page, where she came from. The cross at the end of the title
        // row leaves from any page (the log pages' close button).
        back: at == 0
            ? ScreenBack(widget.backLabel, onPressed: _requestBack)
            : ScreenBack(
                'records.previous_page'.tr(),
                onPressed: () => _go(at - 1),
              ),
        right: at == 0
            ? null
            : RoundIconButton(
                key: const ValueKey('record-close'),
                icon: 'x',
                label: 'capture.close'.tr(),
                onPressed: _requestBack,
              ),
        scrollController: _scroll,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (last)
              _SaveBlock(onSave: _save)
            else
              BigPill(
                key: const ValueKey('record-continue'),
                label: need.isEmpty
                    ? 'records.continue'.tr()
                    : 'records.add_need'.tr(
                        namedArgs: {'need': need.first.tr()},
                      ),
                enabled: need.isEmpty && bloc.rangeError.isEmpty,
                onPressed: () => _go(at + 1),
              ),
            AskSheet(
              visible: asking,
              title: 'records.discard_title'.tr(),
              message: 'records.discard_message'.tr(),
              keepLabel: 'records.keep_editing'.tr(),
              onKeep: () => context.read<RecordDetailBloc>().keepEditing(),
              actLabel: 'records.discard'.tr(),
              onAct: _discard,
            ),
          ],
        ),
        children: [
          // The pages follow each other sideways, as the log pages do: the next one comes in from the right.
          AnimatedSwitcher(
            duration: reduce ? Duration.zero : ZMotion.base,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            transitionBuilder: (child, animation) {
              final coming = child.key == ValueKey(page.id);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: Offset((coming == _forward) ? 0.25 : -0.25, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: IgnorePointer(ignoring: !coming, child: child),
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(page.id),
              child: ChangeNotifierProvider(
                create: (_) => _Reveal(),
                child: field,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Juno's dots under a new record's question: one for each page, the page she is on in ink, the rest pale.
/// A screen reader hears "Question 2 of 6".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.at});
  final int count, at;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'records.page_of'.tr(
      namedArgs: {'n': '${at + 1}', 'count': '$count'},
    ),
    child: ExcludeSemantics(
      child: SizedBox(
        key: const ValueKey('record-dots'),
        height: 20,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : ZMotion.fast,
                margin: const EdgeInsetsDirectional.only(end: 6),
                width: i == at ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i <= at ? ZColors.ink : ZColors.borderStrong,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ),
    ),
  );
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
    // A saved record with nothing changed: the pill is grey, and says why.
    final unchanged = context.select(
      (RecordDetailBloc b) => !b.isNew && !b.dirty,
    );
    // One thing at a time, the first that is missing, as the log pages' pill does ("Choose a pain number"):
    // "Add a name to save", then "Add when you started to save". Until 19 Dec 2026 it joined them all
    // ("Add when and what you were told to save": a tester found it a mouthful on a button).
    final need = missing.isEmpty
        ? ''
        : 'records.add_to_save'.tr(
            namedArgs: {'need': missing.split('|').first.tr()},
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
        // The one wide pill of the log pages (Juno's): black "Save"; grey while something is still missing,
        // and then its words say what ("Add a name to save.").
        BigPill(
          key: const ValueKey('record-save'),
          label: need.isNotEmpty
              ? need
              : (unchanged ? 'records.no_changes' : 'records.save').tr(),
          onPressed: onSave,
          enabled: canSave,
          loading: busy,
        ),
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
  const _WithUrgent({required this.fields, this.more = const []});
  final List<Widget> fields;

  /// The optional questions still tucked away: (key, label). Shown as "+ label" chips under the group.
  final List<(String, String)> more;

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
        if (more.isNotEmpty) ...[
          GroupFooter('records.add_more'.tr(), top: ZSpace.md),
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xxs),
            child: Semantics(
              container: true,
              label: 'records.add_more'.tr(),
              child: Wrap(
                spacing: ZSpace.xs,
                children: [
                  for (final (key, label) in more)
                    AddFieldChip(
                      inline: true,
                      label: label,
                      onPressed: () => context.read<_Reveal>().show(key),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Which optional questions are on screen. A question with an answer is always shown; an empty one waits
/// behind its chip until she asks for it, and then stays for the rest of the visit (even if she clears it).
class _Reveal extends ChangeNotifier {
  final _shown = <String>{};

  /// The question she just asked for: its text box takes the keyboard.
  String? just;

  /// True when [key] should be drawn. [filled] = it already holds an answer.
  bool has(String key, {required bool filled}) {
    if (filled) _shown.add(key);
    return _shown.contains(key);
  }

  void show(String key) {
    _shown.add(key);
    just = key;
    notifyListeners();
  }
}

/// One page of a new record: its question's card(s), with the urgent line over them where her words need it.
/// Every question on the page is shown (nothing waits behind a "+" chip: the page is the question).
Widget _onePage(List<Widget> fields) => _WithUrgent(fields: fields);

class _MedicineFields extends StatelessWidget {
  const _MedicineFields({this.only});

  /// A new record's page ([_Page.id]); null = the whole form, for a saved record.
  final String? only;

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
    final reveal = context.watch<_Reveal>();
    final paged = only != null;

    Widget kindField() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // On its own page the title asks it: the card holds the answers alone.
        if (!paged) FieldLabel(label: 'records.what_kind'.tr(), optional: true),
        ChipGroup.single(
          options: _opts(treatmentCategories),
          ghosts: const [],
          allowDeselect: true,
          value: category,
          onChanged: (v) => _edit<MedicineData>(context, (d) => d.category = v),
          semanticsLabel: 'records.what_kind_a11y'.tr(),
        ),
      ],
    );
    Widget nameField() => ZTextField(
      label: 'records.name'.tr(),
      hint: 'records.name_hint'.tr(),
      autofocus: paged,
      value: name,
      onChanged: (v) => _edit<MedicineData>(context, (d) => d.name = v),
    );
    Widget doseField() => ZTextField(
      label: 'records.dose'.tr(),
      optional: true,
      autofocus: paged || reveal.just == 'dose',
      value: dose,
      onChanged: (v) => _edit<MedicineData>(context, (d) => d.dose = v),
    );
    Widget startedField() => RecordDateField(
      label: 'records.started'.tr(),
      value: started,
      precision: startedPrecision,
      onChanged: (v, p) => _edit<MedicineData>(
        context,
        (d) => d
          ..started = v
          ..startedPrecision = p,
      ),
    );
    Widget stoppedField() => RecordDateField(
      label: 'records.stopped'.tr(),
      optional: true,
      ongoingLabel: 'records.still_using'.tr(),
      initiallyOngoing: initiallyOngoing,
      value: stopped,
      precision: stoppedPrecision,
      // "Around March 2024" starts, at the earliest, on 1 March 2024. (Until 26 Dec 2026 only an exact start
      // counted: earlier years were offered, and then Continue stayed grey without saying why.)
      min: started.length < 10
          ? null
          : switch (startedPrecision) {
              'exact' => started,
              'month' => '${started.substring(0, 7)}-01',
              _ => '${started.substring(0, 4)}-01-01',
            },
      onChanged: (v, p) => _edit<MedicineData>(
        context,
        (d) => d
          ..stopped = v
          ..stoppedPrecision = p,
      ),
    );
    Widget helpedField() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!paged) FieldLabel(label: 'records.did_help'.tr()),
        ChipGroup.single(
          rows: true,
          options: _opts(_helpedOptions),
          allowDeselect: true,
          value: helped,
          onChanged: (v) => _edit<MedicineData>(context, (d) => d.helped = v),
          semanticsLabel: 'records.did_help'.tr(),
        ),
      ],
    );
    Widget sideField() => ZTextField(
      label: 'records.side_effects'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'side',
      hint: 'records.own_words'.tr(),
      multiline: true,
      value: sideEffects,
      onChanged: (v) => _edit<MedicineData>(context, (d) => d.sideEffects = v),
    );
    Widget noticedField() => ZTextField(
      label: 'records.noticed'.tr(),
      optional: paged,
      autofocus: !paged && reveal.just == 'noticed',
      hint: 'records.own_words'.tr(),
      multiline: true,
      value: happened,
      onChanged: (v) => _edit<MedicineData>(context, (d) => d.happened = v),
    );

    if (paged) {
      return _onePage(switch (only) {
        'name' => [nameField()],
        'kind' => [kindField()],
        'dose' => [doseField()],
        'started' => [startedField()],
        'stopped' => [stoppedField()],
        'helped' => [helpedField()],
        _ => [sideField(), noticedField()],
      });
    }

    final showDose = reveal.has('dose', filled: dose.isNotEmpty);
    // A saved treatment keeps its "Still using" answer in view; a new one asks only when she wants to say.
    final showStopped = reveal.has(
      'stopped',
      filled: !isNew || stopped.isNotEmpty,
    );
    final showSide = reveal.has('side', filled: sideEffects.isNotEmpty);
    final showNoticed = reveal.has('noticed', filled: happened.isNotEmpty);
    return _WithUrgent(
      more: [
        if (!showDose) ('dose', 'records.dose'.tr()),
        if (!showStopped) ('stopped', 'records.stopped'.tr()),
        if (!showSide) ('side', 'records.side_effects'.tr()),
        if (!showNoticed) ('noticed', 'records.noticed'.tr()),
      ],
      fields: [
        kindField(),
        nameField(),
        if (showDose) doseField(),
        startedField(),
        if (showStopped) stoppedField(),
        helpedField(),
        if (showSide) sideField(),
        if (showNoticed) noticedField(),
      ],
    );
  }
}

/// An upcoming appointment (or one with no date yet) only asks forward-looking questions. "I was told / Tests or
/// prescriptions / What happens next" appear under "After the appointment" once the date is today or past — or
/// whenever Sam already wrote something in them.
class _AppointmentFields extends StatelessWidget {
  const _AppointmentFields({this.only});

  /// A new record's page ([_Page.id]); null = the whole form, for a saved record.
  final String? only;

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
    final after = !ahead || hasAfter;
    final reveal = context.watch<_Reveal>();
    final paged = only != null;

    Widget seenByField() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!paged) FieldLabel(label: 'records.who_saw'.tr()),
        ChipGroup.single(
          rows: true,
          options: _opts(seenByOptions),
          ghosts: const [],
          allowDeselect: true,
          value: seenBy,
          onChanged: (v) =>
              _edit<AppointmentData>(context, (d) => d.seenBy = v),
          semanticsLabel: 'records.who_saw'.tr(),
        ),
      ],
    );
    Widget whoField() => ZTextField(
      label: 'records.name_place'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'who',
      hint: 'records.name_place_hint'.tr(),
      value: who,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.who = v),
    );
    Widget dateField() => RecordDateField(
      label: 'records.when'.tr(),
      allowFuture: true,
      value: date,
      precision: datePrecision,
      onChanged: (v, p) => _edit<AppointmentData>(
        context,
        (d) => d
          ..date = v
          ..datePrecision = p,
      ),
    );
    Widget whyField() => ZTextField(
      label: ahead ? 'records.what_for'.tr() : 'records.why_went'.tr(),
      optional: true,
      autofocus: paged,
      multiline: true,
      value: why,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.why = v),
    );
    Widget saidField() => ZTextField(
      label: 'records.what_said'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'said',
      hint: 'records.own_words'.tr(),
      multiline: true,
      value: said,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.said = v),
    );
    Widget toldField() => ZTextField(
      label: 'records.they_said'.tr(),
      hint: 'records.own_words'.tr(),
      optional: true,
      multiline: true,
      value: told,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.told = v),
    );
    Widget outcomesField() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: 'records.happened_next'.tr(), optional: true),
        ChipGroup.multi(
          options: _opts(outcomeOptions),
          ghosts: const [],
          // "Nothing offered" cannot be true together with a scan or a referral.
          exclusive: const ['Nothing offered'],
          values: outcomeList,
          onChanged: (v) =>
              _edit<AppointmentData>(context, (d) => d.outcomes = v),
          semanticsLabel: 'records.happened_next'.tr(),
        ),
      ],
    );
    Widget testsField() => ZTextField(
      label: 'records.tests'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'tests',
      multiline: true,
      value: tests,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.tests = v),
    );
    Widget nextField() => ZTextField(
      label: 'records.next_steps'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'next',
      multiline: true,
      value: next,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.next = v),
    );
    Widget notesField() => ZTextField(
      label: 'records.anything_else'.tr(),
      optional: true,
      autofocus: paged || reveal.just == 'notes',
      multiline: true,
      value: notes,
      onChanged: (v) => _edit<AppointmentData>(context, (d) => d.notes = v),
    );

    if (paged) {
      return _onePage(switch (only) {
        'who' => [seenByField(), whoField()],
        'when' => [dateField()],
        'why' => [whyField()],
        'after' => [
          toldField(),
          outcomesField(),
          saidField(),
          testsField(),
          nextField(),
        ],
        _ => [notesField()],
      });
    }

    final showWho = reveal.has('who', filled: who.isNotEmpty);
    final showNotes = reveal.has('notes', filled: notes.isNotEmpty);
    final showSaid = reveal.has('said', filled: said.isNotEmpty);
    final showTests = reveal.has('tests', filled: tests.isNotEmpty);
    final showNext = reveal.has('next', filled: next.isNotEmpty);

    return _WithUrgent(
      more: [
        if (!showWho) ('who', 'records.name_place'.tr()),
        if (after && !showSaid) ('said', 'records.what_said'.tr()),
        if (after && !showTests) ('tests', 'records.tests'.tr()),
        if (after && !showNext) ('next', 'records.next_steps_short'.tr()),
        if (!showNotes) ('notes', 'records.anything_else'.tr()),
      ],
      fields: [
        seenByField(),
        if (showWho) whoField(),
        dateField(),
        whyField(),
        if (after) ...[
          FieldHeading('records.after'.tr()),
          if (showSaid) saidField(),
          toldField(),
          outcomesField(),
          if (showTests) testsField(),
          if (showNext) nextField(),
        ],
        if (showNotes) notesField(),
      ],
    );
  }
}

class _HistoryFields extends StatelessWidget {
  const _HistoryFields({this.only});

  /// A new record's page ([_Page.id]); null = the whole form, for a saved record.
  final String? only;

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
    final reveal = context.watch<_Reveal>();
    final paged = only != null;

    Widget typeField() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!paged) FieldLabel(label: 'records.what_was'.tr()),
        ChipGroup.single(
          rows: true,
          options: _opts(historyTypes),
          ghosts: const [],
          value: type.isEmpty ? null : type,
          onChanged: (v) =>
              _edit<HistoryData>(context, (d) => d.type = v ?? ''),
          semanticsLabel: 'records.what_was'.tr(),
        ),
      ],
    );
    Widget dateField() => RecordDateField(
      label: 'records.when'.tr(),
      value: date,
      precision: datePrecision,
      onChanged: (v, p) => _edit<HistoryData>(
        context,
        (d) => d
          ..date = v
          ..datePrecision = p,
      ),
    );
    Widget toldField() => ZTextField(
      label: 'records.told'.tr(),
      hint: 'records.own_words'.tr(),
      autofocus: paged,
      multiline: true,
      value: told,
      onChanged: (v) => _edit<HistoryData>(context, (d) => d.told = v),
    );
    Widget doneField() => ZTextField(
      label: 'records.done'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'done',
      multiline: true,
      value: done,
      onChanged: (v) => _edit<HistoryData>(context, (d) => d.done = v),
    );
    Widget resultField() => ZTextField(
      label: 'records.result'.tr(),
      optional: true,
      autofocus: !paged && reveal.just == 'result',
      hint: 'records.result_hint'.tr(),
      multiline: true,
      value: result,
      onChanged: (v) => _edit<HistoryData>(context, (d) => d.result = v),
    );

    if (paged) {
      return _onePage(switch (only) {
        'what' => [typeField()],
        'when' => [dateField()],
        'told' => [toldField()],
        _ => [doneField(), resultField()],
      });
    }

    final showDone = reveal.has('done', filled: done.isNotEmpty);
    final showResult = reveal.has('result', filled: result.isNotEmpty);
    return _WithUrgent(
      more: [
        if (!showDone) ('done', 'records.done'.tr()),
        if (!showResult) ('result', 'records.result'.tr()),
      ],
      fields: [
        typeField(),
        dateField(),
        toldField(),
        if (showDone) doneField(),
        if (showResult) resultField(),
      ],
    );
  }
}
