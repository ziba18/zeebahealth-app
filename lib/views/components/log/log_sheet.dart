// The log page: the ONE place a day's entry is made (18 Dec 2026, owner: "I hate the bleeding log and today log …
// reconstruct the whole thing"). Every way in opens it: the + in the bar, Today's button, a day in Records, the
// period tracker, the home-screen widget. Mounted once in the tabs shell; it opens whenever CaptureBloc says so.
//
// One page for one day, top to bottom, one Save:
//   Pain      one number; with it, where it is and what it stopped (both optional)
//   Bleeding  Bleeding or Spotting; with Bleeding, how heavy (optional)
//   Note      her own words, typed, or spoken with the mic button in the note's box
//   Something else: the longer forms (a medicine, an appointment, a test or result)
//
// HOW IT LOOKS IS NOT DESIGNED HERE (owner, 18 Dec 2026, late evening: "use the chatgpt and the lovable for
// designing everything. your design sucks"). It is built from two designs made for this page that day. Do not
// restyle a part from imagination: open them (Miro board, section 9), then change it.
//   ChatGPT  the picture "Log" in her chat "Records UI Mockup" (picture D on the Miro board)
//   Lovable  project "Zeeba Health pages": src/components/health/log-sheet.tsx and src/styles.css
// Part by part:
//   - The title row: "Close" at the start, the day in the middle with a small arrow ("Today ⌄"): ChatGPT.
//     Ours keeps the cross beside the word, the app's rule for every sheet (a cross alone is a guess).
//   - Each part is a small grey name with its answer under it. No card, no icon tile: both.
//   - Pain: the number large in the pain colour, one thin line with a white knob, the digits 0 to 10 under
//     it, a word at each end: ChatGPT. "Not recorded" before she chooses, and "Clear" at the end of the
//     part's name: Lovable. PainSliderLook.line.
//   - "Where is it?" and "What it stopped": plain rows, the answer in grey at the end, a hairline under each:
//     ChatGPT. They open under the row (Lovable opens a small window with a list of words): "where" is the
//     body picture the owner approved on 23 Nov, and it needs the room.
//   - Bleeding and "How heavy?": a grey segmented control: ChatGPT (Lovable draws outlined pills). Ours starts
//     with nothing chosen, and a second tap takes the answer off: bleeding is optional, and so is how heavy.
//   - Note: a grey box, "In your own words", the mic in its corner: both.
//   - "Something else": plain rows with an arrow: both. Each opens its own form (Lovable opens a short form in
//     place): a medicine, an appointment and a result are records of their own.
//   - One black Save at the bottom: both.
// The look before this one was copied by hand from Juno and Flo (grey cards, a dotted slider, round icons); the
// owner said the pages still looked made by an AI. It is in git history (61371ff).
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
    final choosing = context.select((LogBloc b) => b.choosingDate);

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
          const _Bleeding(),
          const _Note(),
          _More(onMore: _more),
        ],
      );
    }

    return ZSheet(
      visible: widget.visible,
      onClose: bloc.requestClose,
      full: true,
      // Read out, not shown: the row shows "Close" and the day (ChatGPT's picture).
      title: 'log.title'.tr(),
      center: confirmClose
          ? const SizedBox.shrink()
          : DayTitle(
              key: const ValueKey('log-day'),
              value: date,
              open: choosing,
              onPressed: bloc.toggleChoosingDate,
            ),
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

class _DayChooser extends StatelessWidget {
  const _DayChooser();

  @override
  Widget build(BuildContext context) {
    final choosing = context.select((LogBloc b) => b.choosingDate);
    if (!choosing) return const SizedBox.shrink();
    final date = context.select((LogBloc b) => b.date);
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: DayChooser(
        value: date,
        onChanged: context.read<LogBloc>().chooseDate,
      ),
    );
  }
}

/// A quiet word at the end of a part's name ("Clear" beside "Pain"): Lovable's `.text-button`.
class _TextLink extends StatelessWidget {
  const _TextLink({
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
  });
  final String label, semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    scale: false,
    onPressed: onPressed,
    semanticsLabel: semanticsLabel,
    builder: (context, pressed, child) =>
        Opacity(opacity: pressed ? 0.6 : 1, child: child),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: ZHeights.minHit,
        minWidth: ZHeights.minHit,
      ),
      child: Align(
        alignment: AlignmentDirectional.bottomEnd,
        widthFactor: 1,
        child: Txt(label, variant: TxtVariant.secondary, color: ZColors.ink2),
      ),
    ),
  );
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
    final name = 'log.pain_slider'.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(
          'log.pain'.tr(),
          first: true,
          form: true,
          // "Clear" once there is a number: no number is an answer too. The line keeps its height when the
          // word is not there, so nothing jumps as she chooses.
          trailing: pain == null
              ? const SizedBox(height: ZHeights.minHit)
              : _TextLink(
                  label: 'kit.clear'.tr(),
                  semanticsLabel: 'kit.clear_name'.tr(
                    namedArgs: {'name': name},
                  ),
                  onPressed: () => bloc.setPain(null),
                ),
        ),
        PainSlider(
          value: pain,
          onChanged: bloc.setPain,
          label: name,
          showLabel: false,
          readout: true,
          look: PainSliderLook.line,
          minLabel: 'today.min_label'.tr(),
          maxLabel: 'today.max_label'.tr(),
        ),
        // Asked only once there is a number above 0: the two things a doctor asks next, both optional.
        // 0 is her saying "no pain": there is nowhere it is and nothing it stopped.
        if (pain != null && pain > 0) ...[
          const SizedBox(height: ZSpace.xs),
          PlainRow(
            title: 'log.where'.tr(),
            value: zones.join(', '),
            expanded: whereOpen,
            onPressed: bloc.toggleWhere,
          ),
          if (whereOpen)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZSpace.sm),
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
          PlainRow(
            title: 'log.stopped_label'.tr(),
            value: [for (final v in impacts) impactLabel(v, past)].join(', '),
            expanded: stoppedOpen,
            onPressed: bloc.toggleStopped,
          ),
          if (stoppedOpen)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZSpace.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Txt('log.stopped'.tr(), variant: TxtVariant.secondary),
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
      ],
    );
  }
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel('log.bleeding'.tr(), form: true),
        // No "started / still going / ended": that is worked out from the days beside this one. Nothing is
        // chosen to begin with, and a tap on the chosen one takes it off again.
        SegmentedControl<String?>(
          semanticsLabel: 'log.bleeding_label'.tr(),
          options: [
            SegmentOption(logBleedBleeding, 'log.bleeding_yes'.tr()),
            SegmentOption(logBleedSpotting, 'log.bleeding_spotting'.tr()),
          ],
          value: value,
          onChanged: bloc.setBleed,
          onCleared: () => bloc.setBleed(null),
        ),
        if (onRecord) ...[
          const SizedBox(height: ZSpace.xxs),
          Txt('log.bleeding_on_record'.tr(), variant: TxtVariant.caption),
        ],
        // She untapped it: the part now looks empty, so say what Save will do.
        if (removes) ...[
          const SizedBox(height: ZSpace.xxs),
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
          const SizedBox(height: ZSpace.sm),
          // Optional, and it says so (Lovable's "How heavy? Optional"): a guess must not go into the record.
          Txt.rich(
            TextSpan(
              children: [
                TextSpan(text: 'log.flow'.tr()),
                TextSpan(text: 'kit.optional'.tr()),
              ],
            ),
            variant: TxtVariant.secondary,
            color: ZColors.ink2,
          ),
          SegmentedControl<String?>(
            semanticsLabel: 'log.flow'.tr(),
            options: [for (final f in logFlows) SegmentOption(f, f)],
            value: flow,
            onChanged: bloc.setFlow,
            onCleared: () => bloc.setFlow(null),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel('log.note'.tr(), form: true),
        const SizedBox(height: ZSpace.xxs),
        Stack(
          children: [
            CaptureTextBox(
              value: words,
              onChanged: bloc.setWords,
              multiline: true,
              // A box to write in (three lines); it grows to 200.
              minLines: 3,
              minHeight: 56,
              maxHeight: 200,
              look: CaptureBoxLook.plain,
              placeholder: 'log.note_placeholder'.tr(),
              placeholderColor: ZColors.ink2,
              semanticsLabel: 'log.note_label'.tr(),
              rightInset: supported ? 36 : 0,
            ),
            // The mic sits in the corner of the box, where voice works.
            if (supported)
              Positioned(
                right: 2,
                bottom: 2,
                child: PressScale(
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
                      color: recording ? ZColors.accent : null,
                      shape: BoxShape.circle,
                    ),
                    child: ZIcon(
                      'mic',
                      size: 22,
                      color: recording ? ZColors.onAccent : ZColors.ink2,
                    ),
                  ),
                ),
              ),
          ],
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
      GroupLabel('log.more'.tr(), form: true),
      PlainRow(
        title: 'log.more_medicine'.tr(),
        onPressed: () => onMore(RecordKind.medicine),
      ),
      PlainRow(
        title: 'log.more_appointment'.tr(),
        onPressed: () => onMore(RecordKind.appointment),
      ),
      PlainRow(
        title: 'log.more_history'.tr(),
        onPressed: () => onMore(RecordKind.history),
        last: true,
      ),
    ],
  );
}
