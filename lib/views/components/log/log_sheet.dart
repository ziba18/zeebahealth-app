// The log page: the ONE place a day's entry is made (18 Dec 2026, owner: "I hate the bleeding log and today log …
// reconstruct the whole thing"). Every way in opens it: the + in the bar, Today's button, a day in Records, the
// period tracker, the home-screen widget. Mounted once in the tabs shell; it opens whenever CaptureBloc says so.
//
// One page for one day, top to bottom, one Save (after Clue's tracking screen and Flo's symptom screen: sections
// down the page, bleeding first-class, no "started / ended" question):
//   Pain      one number; with it, where it is and what it stopped (both optional)
//   Bleeding  Bleeding or Spotting; with Bleeding, how heavy (optional)
//   Note      her own words, typed, or spoken with the mic at the end of the field
//   Something else: the longer forms (a medicine, an appointment, a test or result)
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
          const SizedBox(height: ZSpace.xl),
          const _Bleeding(),
          const SizedBox(height: ZSpace.xl),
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

/// A section's name ("Pain", "Bleeding", "Note").
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Txt(text, variant: TxtVariant.title, header: true);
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
    final past = context.select((LogBloc b) => !b.isToday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('log.pain'.tr()),
        const SizedBox(height: ZSpace.sm),
        PainSlider(
          value: pain,
          onChanged: bloc.setPain,
          label: 'log.pain_slider'.tr(),
          showLabel: false,
          readout: true,
          clearable: true,
          size: PainSliderSize.large,
          minLabel: 'today.min_label'.tr(),
          maxLabel: 'today.max_label'.tr(),
        ),
        // Asked only once there is a number above 0: the two things a doctor asks next, both optional.
        // 0 is her saying "no pain": there is nowhere it is and nothing it stopped.
        if (pain != null && pain > 0) ...[
          const SizedBox(height: ZSpace.lg),
          FieldLabel(label: 'log.where'.tr(), optional: true),
          if (whereOpen) ...[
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
          ] else ...[
            if (zones.isNotEmpty) ...[
              Txt(zones.join(', ')),
              const SizedBox(height: ZSpace.xs),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: Button(
                label: (zones.isEmpty ? 'log.where_show' : 'log.where_change')
                    .tr(),
                variant: ButtonVariant.secondary,
                small: true,
                onPressed: bloc.toggleWhere,
              ),
            ),
          ],
          const SizedBox(height: ZSpace.lg),
          FieldLabel(label: 'log.stopped'.tr(), optional: true),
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
        _SectionTitle('log.bleeding'.tr()),
        const SizedBox(height: ZSpace.sm),
        // No "started / still going / ended": that is worked out from the days beside this one.
        ChipGroup.single(
          semanticsLabel: 'log.bleeding_label'.tr(),
          options: [
            ChipOption(logBleedBleeding, label: 'log.bleeding_yes'.tr()),
            ChipOption(logBleedSpotting, label: 'log.bleeding_spotting'.tr()),
          ],
          value: value,
          allowDeselect: true,
          onChanged: bloc.setBleed,
        ),
        if (onRecord) ...[
          const SizedBox(height: ZSpace.xs),
          Txt('log.bleeding_on_record'.tr(), variant: TxtVariant.caption),
        ],
        // She untapped it: the page now looks empty, so say what Save will do.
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
          ChipGroup.single(
            semanticsLabel: 'log.flow'.tr(),
            options: ChipOption.list(logFlows),
            value: flow,
            allowDeselect: true,
            onChanged: bloc.setFlow,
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
        _SectionTitle('log.note'.tr()),
        const SizedBox(height: ZSpace.sm),
        // The mic sits in the field, at its end, where a phone keyboard's own mic would be looked for.
        Stack(
          children: [
            CaptureTextBox(
              value: words,
              onChanged: bloc.setWords,
              multiline: true,
              // One line until she writes more (it grows to 200). A taller minimum only left an empty band
              // under the field's outline.
              minHeight: 56,
              maxHeight: 200,
              look: CaptureBoxLook.typed,
              placeholder: 'log.note_placeholder'.tr(),
              placeholderColor: ZColors.ink3,
              semanticsLabel: 'log.note_label'.tr(),
              rightInset: supported ? 44 : 0,
            ),
            if (supported)
              Positioned(
                top: ZSpace.xs,
                right: ZSpace.xs,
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
                      color: recording ? ZColors.accent : ZColors.accentTint,
                      shape: BoxShape.circle,
                    ),
                    child: ZIcon(
                      'mic',
                      size: 22,
                      color: recording ? ZColors.onAccent : ZColors.accent,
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
      _SectionTitle('log.more'.tr()),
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
      constraints: const BoxConstraints(minHeight: 56),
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
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZColors.accentTint,
              shape: BoxShape.circle,
            ),
            child: ZIcon(icon, size: 18, color: ZColors.accent),
          ),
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
