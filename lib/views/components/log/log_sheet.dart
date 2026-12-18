// The log page: the ONE place a day's entry is made (18 Dec 2026, owner: "I hate the bleeding log and today log …
// reconstruct the whole thing"). Every way in opens it: the + in the bar, Today's button, a day in Records, the
// period tracker, the home-screen widget. Mounted once in the tabs shell; it opens whenever CaptureBloc says so.
//
// One page for one day, top to bottom, one Save:
//   Pain      one number; with it, where it is and what it stopped (both optional)
//   Bleeding  Bleeding or Spotting; with Bleeding, how heavy (optional)
//   Note      her own words, typed, or spoken with the mic button on the note's card
//   Something else: the longer forms (a medicine, an appointment, a test or result)
//
// HOW IT LOOKS IS COPIED FROM REAL APPS, part by part (owner, 18 Dec 2026: "I don't want to see any AI slop UI
// design. Everything should be copied from a real app reference"). Do not restyle a part from imagination: open
// the reference, then change it.
//   - Each part in its own grey rounded card, a white icon tile and the part's name at its top: Juno's cards on
//     "How bad is it?", "When did it happen?" and "Anything else?" (the owner's own screen recording of Juno
//     3.15.1, 14 Dec 2026: Miro board, section 6, pages 12 to 15).
//   - The pain number: Juno's slider on those pages and on "How's your energy?" (a dotted rounded track, a white
//     thumb, the number large above it as "6/10", a word at each end). PainSliderLook.dots.
//   - "Where is it?" and "What it stopped": rows in a white panel inside the card, the answer or "Add ›" at the
//     end, as Juno's "Log date / Log time / Duration · Add ›".
//   - Bleeding: round icons in a row with the name under each and a tick badge on the chosen one: Flo's symptom
//     screen ("Log and track symptoms", Flo's App Store page, read 18 Dec 2026). Bleeding and Spotting are two
//     answers, and nobody is asked where a period starts or ends, as in Clue (Clue Support, read 18 Dec 2026).
//   - The note: Juno's "Anything else?" card: a white text box in the card, round buttons at the end of the
//     card's title row (theirs: body, camera, picture; ours: the mic).
//   - "Something else": one grey row per form with its tile and a chevron: Juno's "Log a symptom" list and
//     Clue's "What do you want to track?" list (Clue's App Store page, read 18 Dec 2026).
//   - One black Save pinned at the bottom: Juno's "Save" on "Anything else?".
//
// Logic: blocs/log_bloc.dart. It replaces Today's slider and row of buttons, the five-step note sheet, the
// bleeding sheet and the Add sheet of eight tiles.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/log_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../capture/capture_text_box.dart';
import '../capture/waveform.dart';
import '../capture/zone_editor.dart';
import '../kit/kit.dart';

class LogSheet extends StatefulWidget {
  const LogSheet({super.key, required this.onMore});

  /// She chose one of the longer forms under "Something else". Called once this page has saved what she had
  /// entered (or closed, with nothing entered), with the day this page was for.
  final void Function(RecordKind kind, String day) onMore;

  @override
  State<LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<LogSheet> {
  // A new session per open, decided during build so stale state never flashes.
  int _session = 0;
  bool _wasOpen = false;
  CaptureOptions _frozen = const CaptureOptions();

  @override
  Widget build(BuildContext context) {
    final open = context.select((CaptureBloc b) => b.open);
    if (open && !_wasOpen) {
      _session += 1;
      _frozen = context.read<CaptureBloc>().options;
    }
    _wasOpen = open;
    if (_session == 0) return const SizedBox.shrink();
    final options = _frozen;
    return KeyedSubtree(
      key: ValueKey(_session),
      child: ChangeNotifierProvider(
        create: (_) => locator<LogBloc>(param1: options),
        child: _LogPage(visible: open, onMore: widget.onMore),
      ),
    );
  }
}

class _LogPage extends StatefulWidget {
  const _LogPage({required this.visible, required this.onMore});
  final bool visible;
  final void Function(RecordKind kind, String day) onMore;

  @override
  State<_LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<_LogPage> {
  @override
  void didUpdateWidget(_LogPage old) {
    super.didUpdateWidget(old);
    // Stop listening when the page goes away.
    if (old.visible && !widget.visible) {
      context.read<LogBloc>().cancelDictation();
    }
  }

  /// True when it saved (the page is closing).
  Future<bool> _save() async {
    final r = await context.read<LogBloc>().save(
      failedMessage: 'log.failed'.tr(),
    );
    if (r == null) return false;
    Haptics.success();
    // One wording whatever was saved (a number, bleeding, a note, or all three), and the day whenever it is
    // not today. Before, a save with a number said only "Pain 5/10 is on your record", without the day.
    final today = r.date == todayKey();
    final String message;
    if (r.pending) {
      message = 'log.saved_pending'.tr();
    } else if (!r.entry && r.bleeding == DayBleed.none) {
      // All she did was take the bleeding off the day.
      message = today
          ? 'log.removed'.tr()
          : 'log.removed_day'.tr(namedArgs: {'day': formatDay(r.date)});
    } else {
      final saved = today
          ? 'log.saved'.tr()
          : 'log.saved_day'.tr(namedArgs: {'day': formatDay(r.date)});
      message = r.hard ? '$saved ${'log.saved_hard'.tr()}' : saved;
    }
    showToast(
      message,
      mood: r.pending ? null : (r.hard ? WrenMood.comfort : WrenMood.proud),
    );
    return true;
  }

  /// "Something else": what she has entered is saved first, so nothing is lost and nothing is asked.
  Future<void> _more(RecordKind kind) async {
    final bloc = context.read<LogBloc>();
    final day = bloc.date;
    if (bloc.dirty) {
      if (!await _save()) return;
    } else {
      bloc.close();
    }
    if (!mounted) return;
    widget.onMore(kind, day);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final confirmClose = context.select((LogBloc b) => b.confirmClose);
    final saveError = context.select((LogBloc b) => b.saveError);
    final signpost = context.select((LogBloc b) => b.signpost);
    final date = context.select((LogBloc b) => b.date);
    final canSave = context.select((LogBloc b) => b.canSave);
    final dirty = context.select((LogBloc b) => b.dirty);
    final saving = context.select((LogBloc b) => b.saving);
    final hadBleeding = context.select((LogBloc b) => b.hadBleeding);
    final removes = context.select((LogBloc b) => b.removesBleeding);

    Widget? footer;
    if (!confirmClose) {
      footer = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // A failed save shows next to the button that failed, never somewhere down the scroll.
          if (saveError.isNotEmpty) ...[
            InlineError(message: saveError),
            const SizedBox(height: ZSpace.sm),
          ],
          Button(
            label: 'log.save'.tr(),
            onPressed: _save,
            disabled: !canSave,
            loading: saving,
          ),
          // A greyed-out Save with no reason reads as broken: say what it is waiting for. On a day whose
          // bleeding is already saved the page opens with it chosen, so the reason is "nothing has changed".
          if (!dirty) ...[
            const SizedBox(height: ZSpace.xxs),
            Txt(
              (hadBleeding ? 'log.save_hint_same' : 'log.save_hint').tr(),
              variant: TxtVariant.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    }

    final Widget body;
    if (confirmClose) {
      body = ConfirmCard(
        title: 'log.keep_title'.tr(),
        // When Save would take bleeding off the day, say so: here "Save" removes and "Discard" keeps.
        message: (removes ? 'log.keep_removes' : 'capture.keep_message').tr(),
        actions: [
          ConfirmAction(
            label: 'log.save'.tr(),
            variant: ButtonVariant.primary,
            onPressed: _save,
          ),
          ConfirmAction(
            label: 'capture.discard'.tr(),
            variant: ButtonVariant.secondary,
            onPressed: bloc.close,
          ),
          ConfirmAction(
            label: 'capture.keep_editing'.tr(),
            variant: ButtonVariant.text,
            onPressed: bloc.keepEditing,
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _DayChooser(),
          const _Pain(),
          const SizedBox(height: ZSpace.sm),
          const _Bleeding(),
          const SizedBox(height: ZSpace.sm),
          const _Note(),
          const SizedBox(height: ZSpace.xl),
          _More(onMore: _more),
        ],
      );
    }

    return ZSheet(
      visible: widget.visible,
      onClose: bloc.requestClose,
      full: true,
      title: 'log.title'.tr(),
      header: confirmClose
          ? null
          : DatePill(value: date, onPressed: bloc.toggleChoosingDate),
      footer: footer,
      closeLabel: (confirmClose ? 'capture.keep_editing' : 'capture.close')
          .tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (confirmClose && saveError.isNotEmpty) ...[
            InlineError(message: saveError),
            const SizedBox(height: ZSpace.md),
          ],
          // Fixed line only: no label, no score, nothing stored; the entry saves as usual.
          if (signpost != null && !confirmClose) ...[
            ZCard(
              tone: CardTone.sunken,
              child: Semantics(liveRegion: true, child: Txt(signpost)),
            ),
            const SizedBox(height: ZSpace.md),
          ],
          body,
        ],
      ),
    );
  }
}

/// One part of the page in its own grey rounded card: a white icon tile and the part's name at the top, the
/// answer under them (Juno's cards: see the note at the top of this file).
class _PartCard extends StatelessWidget {
  const _PartCard({
    required this.icon,
    required this.title,
    required this.children,
    this.tint,
    this.trailing,
  });
  final IconName icon;
  final String title;
  final List<Widget> children;

  /// The icon's colour: a data colour on the pain and bleeding cards, ink otherwise.
  final Color? tint;

  /// A round button at the end of the title row (the mic on the note's card).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(ZSpace.sm),
    decoration: BoxDecoration(
      color: ZColors.sunken,
      borderRadius: BorderRadius.circular(ZRadii.card),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Tile(icon: icon, tint: tint),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Txt(title, variant: TxtVariant.headline, header: true),
            ),
            trailing ?? const SizedBox.shrink(),
          ],
        ),
        const SizedBox(height: ZSpace.sm),
        ...children,
      ],
    ),
  );
}

/// The white rounded tile that holds a part's icon. Juno's tiles hold a small picture; ours hold the line icon
/// the same part has in Records.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, this.tint});
  final IconName icon;
  final Color? tint;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(12),
    ),
    child: ZIcon(icon, size: 20, color: tint ?? ZColors.ink),
  );
}

/// The white panel inside a card that holds its follow-up rows, a hairline between them (Juno's "When did it
/// happen?" card: Log date, Log time, Duration).
class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
              color: ZColors.hairline,
            ),
          children[i],
        ],
      ],
    ),
  );
}

/// One follow-up as a row: a line icon, what it asks, and at the end her answer, or "Add", with a chevron
/// (Juno's "Duration · Add ›"). A tap opens the answer under the row; another tap closes it.
class _AskRow extends StatelessWidget {
  const _AskRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.open,
    required this.onPressed,
  });
  final IconName icon;
  final String label;

  /// Her answer in a few words ('' = none yet).
  final String value;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    onPressed: onPressed,
    to: 0.99,
    haptic: PressHaptic.selection,
    semanticsLabel: value.isEmpty ? label : '$label: $value',
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpace.sm,
          vertical: ZSpace.xs,
        ),
        child: Row(
          children: [
            ZIcon(icon, size: 20, color: ZColors.ink),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Txt(
                label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: ZSpace.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Txt(
                value.isEmpty ? 'log.add'.tr() : value,
                variant: TxtVariant.secondary,
                color: value.isEmpty ? ZColors.ink2 : ZColors.ink,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(width: ZSpace.xxs),
            ZIcon(
              open ? 'chevron-up' : 'chevron-right',
              size: 18,
              color: ZColors.ink3,
            ),
          ],
        ),
      ),
    ),
  );
}

class _DayChooser extends StatelessWidget {
  const _DayChooser();

  @override
  Widget build(BuildContext context) {
    final choosing = context.select((LogBloc b) => b.choosingDate);
    if (!choosing) return const SizedBox.shrink();
    final date = context.select((LogBloc b) => b.date);
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.lg),
      child: DayChooser(
        value: date,
        onChanged: context.read<LogBloc>().chooseDate,
      ),
    );
  }
}

class _Pain extends StatelessWidget {
  const _Pain();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final pain = context.select((LogBloc b) => b.pain);
    final zones = context.select((LogBloc b) => b.zones);
    final impacts = context.select((LogBloc b) => b.impacts);
    final whereOpen = context.select((LogBloc b) => b.whereOpen);
    final stoppedOpen = context.select((LogBloc b) => b.stoppedOpen);
    final past = context.select((LogBloc b) => !b.isToday);
    return _PartCard(
      icon: 'zap',
      tint: ZColors.data,
      title: 'log.pain'.tr(),
      children: [
        PainSlider(
          value: pain,
          onChanged: bloc.setPain,
          label: 'log.pain_slider'.tr(),
          showLabel: false,
          readout: true,
          clearable: true,
          look: PainSliderLook.dots,
          minLabel: 'today.min_label'.tr(),
          maxLabel: 'today.max_label'.tr(),
        ),
        // Asked only once there is a number above 0: the two things a doctor asks next, both optional.
        // 0 is her saying "no pain": there is nowhere it is and nothing it stopped.
        if (pain != null && pain > 0) ...[
          const SizedBox(height: ZSpace.sm),
          _Panel(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AskRow(
                    icon: 'user',
                    label: 'log.where'.tr(),
                    value: zones.join(', '),
                    open: whereOpen,
                    onPressed: bloc.toggleWhere,
                  ),
                  if (whereOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZSpace.sm,
                        0,
                        ZSpace.sm,
                        ZSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ZoneEditor(value: zones, onChanged: bloc.setZones),
                          const SizedBox(height: ZSpace.xs),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Button(
                              label: 'log.where_hide'.tr(),
                              variant: ButtonVariant.secondary,
                              small: true,
                              onPressed: bloc.toggleWhere,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AskRow(
                    icon: 'activity',
                    label: 'log.stopped_label'.tr(),
                    value: [for (final v in impacts) impactLabel(v, past)]
                        .join(', '),
                    open: stoppedOpen,
                    onPressed: bloc.toggleStopped,
                  ),
                  if (stoppedOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZSpace.sm,
                        0,
                        ZSpace.sm,
                        ZSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Txt(
                            'log.stopped'.tr(),
                            variant: TxtVariant.secondary,
                          ),
                          const SizedBox(height: ZSpace.xs),
                          ChipGroup.multi(
                            semanticsLabel: 'log.stopped_label'.tr(),
                            options: [
                              for (final v in impactOptions)
                                ChipOption(v, label: impactLabel(v, past)),
                            ],
                            ghosts: const [],
                            exclusive: const ['Nothing today'],
                            values: impacts,
                            onChanged: bloc.setImpacts,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One answer as a round icon with its name under it, and a ring and a tick badge on the chosen one: Flo's
/// symptom screen ("Log and track symptoms" on Flo's App Store page, read 18 Dec 2026). The colour is the
/// bleeding colour the calendars and charts already use.
class _RoundChoice extends StatelessWidget {
  const _RoundChoice({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.drops,
    this.dropSize = 18,
  });
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  /// How many drops sit in the circle, and how big each is.
  final int drops;
  final double dropSize;

  @override
  Widget build(BuildContext context) => PressScale(
    onPressed: onPressed,
    to: 0.94,
    haptic: PressHaptic.selection,
    semanticsLabel: label,
    checked: selected,
    child: SizedBox(
      width: 72,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Chosen: a ring, a gap, then the disc (Flo). Not chosen: the disc alone, full size.
                Positioned.fill(
                  child: Container(
                    padding: EdgeInsets.all(selected ? 3 : 0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? ZColors.clay : ZColors.sunken,
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZColors.clayTint,
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < drops; i++)
                              ZIcon(
                                'droplet',
                                size: dropSize,
                                color: ZColors.clay,
                                strokeWidth: 2,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZColors.clay,
                        border: Border.all(color: ZColors.sunken, width: 2),
                      ),
                      child: ZIcon(
                        'check',
                        size: 12,
                        color: ZColors.onClay,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ZSpace.xxs),
          Txt(
            label,
            variant: TxtVariant.caption,
            color: ZColors.ink,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    ),
  );
}

class _Bleeding extends StatelessWidget {
  const _Bleeding();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final value = context.select((LogBloc b) => b.bleedValue);
    final flow = context.select((LogBloc b) => b.flow);
    final onRecord = context.select(
      (LogBloc b) => b.hadBleeding && !b.bleedingChanged,
    );
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final oldNote = context.select((LogBloc b) => b.savedBleedingNote);
    return _PartCard(
      icon: 'droplet',
      tint: ZColors.clay,
      title: 'log.bleeding'.tr(),
      children: [
        // No "started / still going / ended": that is worked out from the days beside this one. A tap on the
        // chosen one takes it off again.
        Semantics(
          container: true,
          label: 'log.bleeding_label'.tr(),
          child: Wrap(
            spacing: ZSpace.sm,
            runSpacing: ZSpace.sm,
            children: [
              _RoundChoice(
                label: 'log.bleeding_yes'.tr(),
                selected: value == logBleedBleeding,
                drops: 1,
                dropSize: 26,
                onPressed: () => bloc.setBleed(
                  value == logBleedBleeding ? null : logBleedBleeding,
                ),
              ),
              _RoundChoice(
                label: 'log.bleeding_spotting'.tr(),
                selected: value == logBleedSpotting,
                drops: 1,
                dropSize: 14,
                onPressed: () => bloc.setBleed(
                  value == logBleedSpotting ? null : logBleedSpotting,
                ),
              ),
            ],
          ),
        ),
        if (onRecord) ...[
          const SizedBox(height: ZSpace.xs),
          Txt('log.bleeding_on_record'.tr(), variant: TxtVariant.caption),
        ],
        // She untapped it: the card now looks empty, so say what Save will do.
        if (removes) ...[
          const SizedBox(height: ZSpace.xs),
          Semantics(
            liveRegion: true,
            child: Txt(
              oldNote.isEmpty
                  ? 'log.bleeding_removes'.tr()
                  : 'log.bleeding_removes_note'.tr(
                      namedArgs: {'note': oldNote},
                    ),
              variant: TxtVariant.caption,
              color: ZColors.ink,
            ),
          ),
        ],
        if (value == logBleedBleeding) ...[
          const SizedBox(height: ZSpace.md),
          FieldLabel(label: 'log.flow'.tr(), optional: true),
          Semantics(
            container: true,
            label: 'log.flow'.tr(),
            child: Wrap(
              spacing: ZSpace.sm,
              runSpacing: ZSpace.sm,
              children: [
                for (var i = 0; i < logFlows.length; i++)
                  _RoundChoice(
                    label: logFlows[i],
                    selected: flow == logFlows[i],
                    drops: i + 1,
                    dropSize: 16,
                    onPressed: () =>
                        bloc.setFlow(flow == logFlows[i] ? null : logFlows[i]),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final words = context.select((LogBloc b) => b.words);
    final recording = context.select((LogBloc b) => b.recording);
    final seconds = context.select((LogBloc b) => b.seconds);
    final supported = context.select((LogBloc b) => b.voiceSupported);
    final error = context.select((LogBloc b) => b.dictationError);
    return _PartCard(
      icon: 'pencil',
      title: 'log.note'.tr(),
      // The mic is a round button at the end of the card's title row, where Juno's note card has its own.
      trailing: supported
          ? PressScale(
              onPressed: bloc.toggleMic,
              haptic: PressHaptic.selection,
              semanticsLabel:
                  (recording ? 'capture.stop_recording' : 'log.note_speak')
                      .tr(),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: recording ? ZColors.accent : ZColors.surface,
                  shape: BoxShape.circle,
                ),
                child: ZIcon(
                  'mic',
                  size: 22,
                  color: recording ? ZColors.onAccent : ZColors.ink,
                ),
              ),
            )
          : null,
      children: [
        CaptureTextBox(
          value: words,
          onChanged: bloc.setWords,
          multiline: true,
          // A box to write in (three lines), as on Juno's "Anything else?"; it grows to 200.
          minLines: 3,
          minHeight: 56,
          maxHeight: 200,
          look: CaptureBoxLook.typed,
          placeholder: 'log.note_placeholder'.tr(),
          placeholderColor: ZColors.ink3,
          semanticsLabel: 'log.note_label'.tr(),
        ),
        if (recording) ...[
          const SizedBox(height: ZSpace.sm),
          Waveform(recording: recording, seconds: seconds),
        ],
        if (error.isNotEmpty) ...[
          const SizedBox(height: ZSpace.sm),
          InlineError(message: error),
        ],
      ],
    );
  }
}

/// The longer forms, one row each. They are records of their own (a medicine, an appointment, a result), not part
/// of a day's entry, so they open their own form.
class _More extends StatelessWidget {
  const _More({required this.onMore});
  final void Function(RecordKind kind) onMore;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Txt('log.more'.tr(), variant: TxtVariant.headline, header: true),
      const SizedBox(height: ZSpace.sm),
      _MoreRow(
        icon: 'pill',
        label: 'log.more_medicine'.tr(),
        onPressed: () => onMore(RecordKind.medicine),
      ),
      const SizedBox(height: ZSpace.xs),
      _MoreRow(
        icon: 'stethoscope',
        label: 'log.more_appointment'.tr(),
        onPressed: () => onMore(RecordKind.appointment),
      ),
      const SizedBox(height: ZSpace.xs),
      _MoreRow(
        icon: 'clipboard-list',
        label: 'log.more_history'.tr(),
        onPressed: () => onMore(RecordKind.history),
      ),
    ],
  );
}

/// One form as a grey rounded row: its tile, its name, a chevron (Juno's "Log a symptom" list; Clue's "What do
/// you want to track?" list).
class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final String icon, label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    onPressed: onPressed,
    haptic: PressHaptic.selection,
    semanticsLabel: label,
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpace.sm,
        vertical: ZSpace.xs,
      ),
      decoration: BoxDecoration(
        color: ZColors.sunken,
        borderRadius: BorderRadius.circular(ZRadii.tile),
      ),
      child: Row(
        children: [
          _Tile(icon: icon),
          const SizedBox(width: ZSpace.sm),
          Expanded(
            child: Txt(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ZIcon('chevron-right', size: 18, color: ZColors.ink3),
        ],
      ),
    ),
  );
}
