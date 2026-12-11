// The one capture sheet. Port of rn_legacy/components/zeeba/capture/CaptureSheet.tsx. Mounted once in MainShell's
// overlay Stack and opened from anywhere with `context.read<CaptureBloc>().openCapture(CaptureOptions(...))`.
//   1. Speak or type  →  2. follow-ups only for gaps  →  3. "Here's what I noted"  →  save.
// "Save now" saves from step 1 on (her words alone are a note). X / Android back / swipe / scrim always close; with unsaved words
// the sheet first asks "Keep this note?" in-page (never a dialog). State: CaptureSheetBloc, one per opening.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/capture_sheet_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'capture_text_box.dart';
import 'follow_up.dart';
import 'mic_button.dart';
import 'noted_card.dart';
import 'waveform.dart';

/// Mount once. Re-creates the flow (fresh state) every time the sheet opens; between openings the last flow
/// stays mounted with `visible: false` so the sheet can animate away.
class CaptureSheet extends StatefulWidget {
  const CaptureSheet({super.key});

  @override
  State<CaptureSheet> createState() => _CaptureSheetState();
}

class _CaptureSheetState extends State<CaptureSheet> {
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
        create: (_) => locator<CaptureSheetBloc>(param1: options),
        child: _CaptureFlow(visible: open),
      ),
    );
  }
}

class _CaptureFlow extends StatefulWidget {
  const _CaptureFlow({required this.visible});
  final bool visible;

  @override
  State<_CaptureFlow> createState() => _CaptureFlowState();
}

class _CaptureFlowState extends State<_CaptureFlow> {
  final _scroll = ScrollController();
  (CaptureStage, int)? _step;

  @override
  void didUpdateWidget(_CaptureFlow old) {
    super.didUpdateWidget(old);
    // Stop listening when the sheet goes away.
    if (old.visible && !widget.visible) {
      context.read<CaptureSheetBloc>().cancelDictation();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Every step (and every question) opens at the top, heading and "Why I'm asking" visible (UX #8).
  void _topOnNewStep(CaptureStage stage, int q) {
    final step = (stage, q);
    if (_step == step) return;
    final first = _step == null;
    _step = step;
    if (first) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  Future<void> _save() async {
    final r = await context.read<CaptureSheetBloc>().save(
      failedMessage: 'capture.save_failed'.tr(),
    );
    if (r == null) return;
    Haptics.success();
    showToast(
      r.pending
          ? 'capture.saved_pending'.tr()
          : r.hard
          ? 'capture.saved_hard'.tr()
          : 'capture.saved'.tr(namedArgs: {'notes': notesLabel(r.notes)}),
      mood: r.pending ? null : (r.hard ? WrenMood.comfort : WrenMood.proud),
    );
  }

  void _fixSomething() {
    context.read<CaptureSheetBloc>().fixSomething();
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 370),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CaptureSheetBloc>();
    final stage = context.select((CaptureSheetBloc b) => b.stage);
    final qIndex = context.select((CaptureSheetBloc b) => b.qIndex);
    final confirmClose = context.select((CaptureSheetBloc b) => b.confirmClose);
    final saveError = context.select((CaptureSheetBloc b) => b.saveError);
    final signpost = context.select((CaptureSheetBloc b) => b.signpost);
    final hasWords = context.select(
      (CaptureSheetBloc b) => b.draft.words.trim().isNotEmpty,
    );
    _topOnNewStep(stage, qIndex);

    // ---- header / footer ----
    Widget? header;
    // Step 1 has no header: the field comes first, and the other way in (speak / type) is a row under it
    // (12 Dec 2026, after MyFitnessPal's log screen; the Speak | Type switch used to sit above the question).
    if (!confirmClose && stage == CaptureStage.questions) {
      header = const _Progress();
    }

    Widget? footer;
    if (!confirmClose) {
      footer = switch (stage) {
        // Her words alone are a complete note: saving is one tap from the first step (10 Dec 2026, "saving is
        // hard"). Continue stays the main button, because the follow-ups make the note more use to a doctor.
        CaptureStage.capture => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: ZSpace.xxs,
          children: [
            const _ContinueButton(),
            // Nothing to save yet, no button: an empty form shows one action, not two greyed-out ones.
            if (hasWords)
              _SaveButton(
                label: 'capture.save_now'.tr(),
                text: true,
                onSave: _save,
                needsWords: true,
              ),
          ],
        ),
        // Both ways on are always in view: Continue (the next question) and Save now.
        CaptureStage.questions => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: ZSpace.xxs,
          children: [
            const _QuestionContinue(),
            _SaveButton(
              label: 'capture.save_now'.tr(),
              text: true,
              onSave: _save,
            ),
          ],
        ),
        // Sticky, so saving never sits below seven rows of scrolling.
        CaptureStage.review => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: ZSpace.xxs,
          children: [
            _SaveButton(label: 'capture.looks_right'.tr(), onSave: _save),
            // One primary, then a quiet row of two text actions (V13).
            Row(
              spacing: ZSpace.xs,
              children: [
                Expanded(
                  child: Button(
                    label: 'capture.fix'.tr(),
                    variant: ButtonVariant.text,
                    onPressed: _fixSomething,
                  ),
                ),
                Expanded(
                  child: Button(
                    label: 'capture.add_more'.tr(),
                    variant: ButtonVariant.text,
                    onPressed: bloc.addMore,
                  ),
                ),
              ],
            ),
          ],
        ),
      };
      // A failed save shows in the sticky footer, next to the button that failed, never somewhere down the scroll.
      if (saveError.isNotEmpty) {
        footer = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            InlineError(message: saveError),
            const SizedBox(height: ZSpace.sm),
            footer,
          ],
        );
      }
    }

    // ---- body ----
    final Widget body;
    if (confirmClose) {
      body = ConfirmCard(
        title: 'capture.keep_title'.tr(),
        message: 'capture.keep_message'.tr(),
        actions: [
          ConfirmAction(
            label: 'capture.save_it'.tr(),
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
    } else if (stage == CaptureStage.capture) {
      body = const _CaptureStep();
    } else if (stage == CaptureStage.questions && bloc.question != null) {
      final q = bloc.question!;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FollowUp(key: ValueKey('$q-$qIndex'), question: q),
          const _OtherError(),
        ],
      );
    } else {
      body = const NotedCard();
    }

    return ZSheet(
      visible: widget.visible,
      onClose: bloc.requestClose,
      full: true,
      scrollController: _scroll,
      header: header,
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
          // Fixed line only (H4): no label, no score, nothing stored; the note saves as usual. Shown on every
          // step, because "Save now" saves without reaching the noted card.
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

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    final n = context.select((CaptureSheetBloc b) => b.questions.length);
    final i = context.select((CaptureSheetBloc b) => b.qIndex) + 1;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 24),
      child: Row(
        children: [
          // Back: the question before this one, or her words from the first question.
          PressSpring(
            scale: false,
            onPressed: context.read<CaptureSheetBloc>().previousQuestion,
            semanticsLabel: 'capture.back_label'.tr(),
            builder: (context, pressed, child) =>
                Opacity(opacity: pressed ? 0.6 : 1, child: child),
            child: Container(
              height: 44,
              padding: const EdgeInsets.only(right: ZSpace.sm),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZIcon('chevron-left', size: 20, color: ZColors.accent),
                  const SizedBox(width: 2),
                  Txt(
                    'capture.back'.tr(),
                    variant: TxtVariant.body,
                    color: ZColors.accent,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Txt('capture.more_detail'.tr(), variant: TxtVariant.caption),
          ),
          if (n > 1)
            Semantics(
              label: 'capture.q_of_label'.tr(namedArgs: {'i': '$i', 'n': '$n'}),
              excludeSemantics: true,
              child: Txt(
                'capture.q_of'.tr(namedArgs: {'i': '$i', 'n': '$n'}),
                variant: TxtVariant.caption,
              ),
            ),
        ],
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton();

  @override
  Widget build(BuildContext context) {
    final empty = context.select(
      (CaptureSheetBloc b) => b.draft.words.trim().isEmpty,
    );
    final recording = context.select((CaptureSheetBloc b) => b.recording);
    return Button(
      label: 'capture.continue'.tr(),
      onPressed: context.read<CaptureSheetBloc>().continueFromCapture,
      disabled: empty || recording,
      semanticsHint: recording ? 'capture.stop_first'.tr() : null,
    );
  }
}

/// A follow-up's Continue: on to the next question with what she chose, or with her own words when she typed
/// some ("Use these words": her words win for this question only, never silently).
class _QuestionContinue extends StatelessWidget {
  const _QuestionContinue();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CaptureSheetBloc>();
    final q = context.select((CaptureSheetBloc b) => b.question);
    if (q == null) return const SizedBox.shrink();
    final typed = context.select(
      (CaptureSheetBloc b) => b.other.trim().isNotEmpty && !b.recordingOther,
    );
    final answered = context.select(
      (CaptureSheetBloc b) => followUpAnswered(q, b.draft),
    );
    final saving = context.select((CaptureSheetBloc b) => b.saving);
    return Button(
      label: (typed ? 'capture.use_words' : 'capture.continue').tr(),
      onPressed: typed ? () => bloc.submitOther(q) : bloc.nextQuestion,
      disabled: saving || (!typed && !answered),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.label,
    required this.onSave,
    this.text = false,
    this.needsWords = false,
  });
  final String label;
  final VoidCallback onSave;
  final bool text;

  /// Step 1: nothing to save until she has said or typed something, and not while the mic is on.
  final bool needsWords;

  @override
  Widget build(BuildContext context) {
    final saving = context.select((CaptureSheetBloc b) => b.saving);
    final blocked =
        needsWords &&
        context.select(
          (CaptureSheetBloc b) => b.draft.words.trim().isEmpty || b.recording,
        );
    return Button(
      label: label,
      variant: text ? ButtonVariant.text : ButtonVariant.primary,
      onPressed: onSave,
      loading: saving,
      disabled: blocked,
    );
  }
}

class _OtherError extends StatelessWidget {
  const _OtherError();

  @override
  Widget build(BuildContext context) {
    final toOther = context.select(
      (CaptureSheetBloc b) => b.target == DictationTarget.other,
    );
    final error = context.select((CaptureSheetBloc b) => b.dictationError);
    if (!toOther || error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: InlineError(message: error),
    );
  }
}

/// Topic tag (hidden note tag, set by Today's chips) → the suffix of its `capture.prompt…` and
/// `capture.type_placeholder…` strings.
const _topicKeys = {
  'Tummy, bowel or bladder': '_bowel',
  'Tired': '_tired',
  'Mood': '_mood',
  'Skin or hair': '_skin',
  'Something new': '_other',
};

/// Step 1: speak or type her words.
class _CaptureStep extends StatelessWidget {
  const _CaptureStep();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CaptureSheetBloc>();
    final mode = context.select((CaptureSheetBloc b) => b.mode);
    final past = context.select((CaptureSheetBloc b) => b.past);
    final date = context.select((CaptureSheetBloc b) => b.draft.date);
    final words = context.select((CaptureSheetBloc b) => b.draft.words);
    final recording = context.select((CaptureSheetBloc b) => b.recording);
    final supported = context.select((CaptureSheetBloc b) => b.voiceSupported);
    final notice = context.select((CaptureSheetBloc b) => b.voiceNotice);
    final speak = mode == CaptureMode.speak;
    // The chip she tapped on Today decides what the form asks ('' = the general form).
    final topic = _topicKeys[bloc.tag] ?? '';
    // Nothing said yet: sit the mic lower so the step does not read as an empty sheet.
    final idleSpeak = speak && words.isEmpty && !recording;
    final micLabel =
        (recording
                ? 'capture.mic_stop'
                : words.trim().isNotEmpty
                ? 'capture.mic_add'
                : 'capture.mic_start')
            .tr();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(
          'capture.prompt$topic'.tr(),
          variant: TxtVariant.title,
          header: true,
        ),
        if (past) ...[
          const SizedBox(height: ZSpace.xs),
          Txt(
            'capture.note_for'.tr(namedArgs: {'day': formatDay(date)}),
            variant: TxtVariant.caption,
          ),
        ],
        if ((notice || !supported) && !speak) ...[
          const SizedBox(height: ZSpace.sm),
          Txt('capture.voice_unavailable'.tr(), variant: TxtVariant.caption),
        ],
        if (speak) ...[
          if (words.isNotEmpty || recording) ...[
            const SizedBox(height: ZSpace.lg),
            CaptureTextBox(
              value: words,
              onChanged: bloc.setWords,
              enabled: !recording,
              multiline: true,
              minHeight: 120,
              look: CaptureBoxLook.transcript,
              placeholder: recording ? 'capture.listening'.tr() : null,
              semanticsLabel: 'capture.your_words'.tr(),
              semanticsHint: 'capture.your_words_hint'.tr(),
            ),
          ],
          SizedBox(height: idleSpeak ? ZSpace.xxl * 2 : ZSpace.xl),
          Column(
            spacing: ZSpace.xs,
            children: [
              if (recording) const _LiveWaveform(),
              MicButton(
                recording: recording,
                onPressed: () => bloc.toggleMic(DictationTarget.words),
                semanticsLabel: recording
                    ? 'capture.stop_recording'.tr()
                    : micLabel,
              ),
              ExcludeSemantics(
                child: Txt(
                  micLabel,
                  variant: TxtVariant.secondary,
                  color: ZColors.ink,
                  style: ZFont.medium,
                ),
              ),
              if (idleSpeak)
                Txt(
                  'capture.then_asks'.tr(),
                  variant: TxtVariant.caption,
                  textAlign: TextAlign.center,
                ),
            ],
          ),
          const _WordsError(),
          if (!recording) ...[
            const SizedBox(height: ZSpace.xl),
            _OtherWay(
              icon: 'pencil',
              title: 'capture.type_instead'.tr(),
              detail: 'capture.type_instead_detail'.tr(),
              onPressed: () => bloc.switchMode(CaptureMode.type),
            ),
          ],
        ] else ...[
          const SizedBox(height: ZSpace.lg),
          // The mic sits in the field, at its end, where a phone keyboard's own mic would be looked for
          // (12 Dec 2026: it was a "Speak instead" row under the field, and before that a Speak | Type switch).
          Stack(
            children: [
              CaptureTextBox(
                value: words,
                onChanged: bloc.setWords,
                autofocus: true,
                multiline: true,
                minHeight: 132,
                maxHeight: 220,
                look: CaptureBoxLook.typed,
                placeholder: 'capture.type_placeholder$topic'.tr(),
                placeholderColor: ZColors.ink3,
                semanticsLabel: 'capture.your_words'.tr(),
                rightInset: supported ? 44 : 0,
              ),
              if (supported)
                Positioned(
                  top: ZSpace.xs,
                  right: ZSpace.xs,
                  child: PressScale(
                    onPressed: () {
                      bloc.switchMode(CaptureMode.speak);
                      bloc.toggleMic(DictationTarget.words);
                    },
                    haptic: PressHaptic.selection,
                    semanticsLabel: 'capture.speak_instead'.tr(),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ZColors.accentTint,
                        shape: BoxShape.circle,
                      ),
                      child: ZIcon('mic', size: 22, color: ZColors.accent),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The other way to give her words (speak, or type), as one row under the field.
class _OtherWay extends StatelessWidget {
  const _OtherWay({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onPressed,
  });
  final String icon, title, detail;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    onPressed: onPressed,
    haptic: PressHaptic.selection,
    semanticsLabel: '$title. $detail',
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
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
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZColors.accentTint,
              shape: BoxShape.circle,
            ),
            child: ZIcon(icon, size: 20, color: ZColors.accent),
          ),
          const SizedBox(width: ZSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Txt(detail, variant: TxtVariant.secondary),
              ],
            ),
          ),
          ZIcon('chevron-right', size: 18, color: ZColors.ink3),
        ],
      ),
    ),
  );
}

class _LiveWaveform extends StatelessWidget {
  const _LiveWaveform();

  @override
  Widget build(BuildContext context) {
    final recording = context.select((CaptureSheetBloc b) => b.recording);
    final seconds = context.select((CaptureSheetBloc b) => b.seconds);
    return Waveform(recording: recording, seconds: seconds);
  }
}

class _WordsError extends StatelessWidget {
  const _WordsError();

  @override
  Widget build(BuildContext context) {
    final error = context.select((CaptureSheetBloc b) => b.dictationError);
    if (error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: InlineError(message: error),
    );
  }
}
