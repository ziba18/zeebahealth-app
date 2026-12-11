// One gap follow-up in the capture sheet: plain question, "Why I'm asking" right under it, the answer chips,
// ghost escapes (Not sure / It varies / Skip — saved as values, Skip saves nothing), and a "Type or say something
// else" field with its own mic. Continue is in the sheet's pinned footer (capture_sheet.dart), not here: on a
// phone it used to sit below the fold, with only "Save now" in view. Port of rn_legacy/components/zeeba/capture/FollowUp.tsx (its `applyOther` lives in
// blocs/capture_sheet_bloc.dart). Reads and changes the session's CaptureSheetBloc.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_sheet_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'capture_text_box.dart';
import 'mic_button.dart';
import 'strength_editor.dart';
import 'zone_editor.dart';

String get whyAsking => 'capture.why_asking'.tr();

String questionTitle(Question q, bool past) => switch (q) {
  Question.strength =>
    (past ? 'capture.q_strength_past' : 'capture.q_strength').tr(),
  Question.where => (past ? 'capture.q_where_past' : 'capture.q_where').tr(),
  Question.when => 'capture.q_when'.tr(),
  Question.impact => (past ? 'capture.q_impact_past' : 'capture.q_impact').tr(),
};

/// Has she answered [q]? (Continue in the sheet's footer is off until she has, or has typed something else.)
bool followUpAnswered(Question q, Draft d) => switch (q) {
  Question.strength =>
    d.typical != null || d.worst != null || d.strengthText != null,
  Question.where => d.zones.isNotEmpty || d.whereText.trim().isNotEmpty,
  // Picking a chip moves on by itself; Continue here is "nothing to add".
  Question.when => true,
  Question.impact => d.impacts.isNotEmpty,
};

/// Escape answer VALUES (saved as they are; Skip saves nothing).
const _escapes = ['Not sure', 'It varies', 'Skip'];

class FollowUp extends StatefulWidget {
  const FollowUp({super.key, required this.question});
  final Question question;

  @override
  State<FollowUp> createState() => _FollowUpState();
}

class _FollowUpState extends State<FollowUp> {
  Timer? _advance;
  bool _pickedWhen = false;

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  bool _escapeSelected(Draft d, String a) => switch (widget.question) {
    Question.strength => d.strengthText == a,
    Question.where => d.whereText == a && d.zones.isEmpty,
    Question.when => d.when == a,
    Question.impact => d.impacts.length == 1 && d.impacts[0] == a,
  };

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CaptureSheetBloc>();
    final q = widget.question;
    final draft = context.select((CaptureSheetBloc b) => b.draft);
    final past = context.select((CaptureSheetBloc b) => b.past);
    final other = context.select((CaptureSheetBloc b) => b.other);
    final voiceSupported = context.select(
      (CaptureSheetBloc b) => b.voiceSupported,
    );
    final recordingOther = context.select(
      (CaptureSheetBloc b) => b.recordingOther,
    );

    late final Widget body;
    switch (q) {
      case Question.strength:
        body = StrengthEditor(
          typical: draft.typical,
          worst: draft.worst,
          strengthText: draft.strengthText,
          showTextAnswers: false,
          onChanged: (v) => bloc.patch((d) => withStrength(d, v)),
        );
      case Question.where:
        body = ZoneEditor(
          value: draft.zones,
          onChanged: (zones) => bloc.patch(
            (d) => d.copyWith(
              zones: zones,
              whereText: isEscape(d.whereText) ? '' : d.whereText,
            ),
          ),
        );
      case Question.when:
        body = ChipGroup.single(
          rows: true,
          semanticsLabel: 'capture.when_happens'.tr(),
          options: ChipOption.list(whenOptions),
          value: whenOptions.contains(draft.when) ? draft.when : null,
          onChanged: (v) {
            if (v == null || _pickedWhen) return;
            setState(() => _pickedWhen = true);
            bloc.patch((d) => d.copyWith(when: v));
            // Let the selection show for a beat, then move on.
            _advance = Timer(
              const Duration(milliseconds: 430),
              bloc.nextQuestion,
            );
          },
        );
      case Question.impact:
        final custom = draft.impacts.where(
          (i) => !impactOptions.contains(i) && !isEscape(i),
        );
        body = ChipGroup.multi(
          rows: true,
          semanticsLabel: 'capture.what_affected'.tr(),
          options: [
            for (final v in [...impactOptions, ...custom])
              ChipOption(v, label: impactLabel(v, past)),
          ],
          ghosts: const [],
          exclusive: const ['Nothing today'],
          values: draft.impacts.where((i) => !isEscape(i)).toList(),
          onChanged: (impacts) =>
              bloc.patch((d) => d.copyWith(impacts: impacts)),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(questionTitle(q, past), variant: TxtVariant.title, header: true),
        const SizedBox(height: ZSpace.xs),
        Txt(whyAsking, variant: TxtVariant.caption),
        const SizedBox(height: ZSpace.lg),
        body,
        const SizedBox(height: ZSpace.md),
        Wrap(
          spacing: ZSpace.xs,
          runSpacing: ZSpace.xs,
          children: [
            for (final a in _escapes)
              ZChip(
                label: a,
                ghost: true,
                selected: a != 'Skip' && _escapeSelected(draft, a),
                onPressed: () => bloc.chooseEscape(q, a),
              ),
          ],
        ),
        const SizedBox(height: ZSpace.xl),
        ExcludeSemantics(
          child: FieldLabel(
            label: 'capture.other_label'.tr(),
            margin: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: ZSpace.sm),
        Row(
          children: [
            Expanded(
              child: CaptureTextBox(
                value: other,
                onChanged: bloc.setOther,
                enabled: !recordingOther,
                minHeight: 52,
                maxHeight: 52,
                semanticsLabel: 'capture.other_label'.tr(),
                onSubmitted: () {
                  if (bloc.other.trim().isNotEmpty) bloc.submitOther(q);
                },
              ),
            ),
            if (voiceSupported) ...[
              const SizedBox(width: ZSpace.xs),
              MicButton(
                size: 52,
                recording: recordingOther,
                onPressed: () => bloc.toggleMic(DictationTarget.other),
                semanticsLabel:
                    (recordingOther
                            ? 'capture.stop_recording'
                            : 'capture.say_else')
                        .tr(),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
