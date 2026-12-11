// "Here's what I noted." — Sam's own words in quotes (and nothing else in quotes), tidy values for everything
// chosen, "+ Add …" chips for gaps. Tap a row to edit it in place; one row at a time, and the row's value is
// hidden while its editor is open so nothing shows three times. Port of
// rn_legacy/components/zeeba/capture/NotedCard.tsx (`firstFilledField` lives in blocs/capture_sheet_bloc.dart).
// "When" (period timing) and "How long" (her words, e.g. "Since Tuesday") are separate rows and never overwrite
// each other (UX #4). "Tried" is her words, so it shows in the serif.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_sheet_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'capture_text_box.dart';
import 'strength_editor.dart';
import 'zone_editor.dart';

class NotedCard extends StatefulWidget {
  const NotedCard({super.key});

  @override
  State<NotedCard> createState() => _NotedCardState();
}

class _NotedCardState extends State<NotedCard> {
  final _editorKey = GlobalKey();
  NotedField? _revealed;

  // N9: reveal each newly opened editor once (not on every relayout while she types): its top sits 16 pt under
  // the sheet's sticky header, never below the fold.
  void _maybeReveal(NotedField? editing) {
    if (editing == null) {
      _revealed = null;
      return;
    }
    if (_revealed == editing) return;
    _revealed = editing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _editorKey.currentContext;
      final ro = ctx?.findRenderObject();
      if (ctx == null || ro == null || !ro.attached) return;
      final position = Scrollable.maybeOf(ctx)?.position;
      final viewport = RenderAbstractViewport.maybeOf(ro);
      if (position == null || viewport == null) return;
      final target = (viewport.getOffsetToReveal(ro, 0).offset - ZSpace.md)
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      position.animateTo(
        target,
        duration: const Duration(milliseconds: 370),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CaptureSheetBloc>();
    final draft = context.select((CaptureSheetBloc b) => b.draft);
    final past = context.select((CaptureSheetBloc b) => b.past);
    final editing = context.select((CaptureSheetBloc b) => b.editingRow);
    _maybeReveal(editing);

    final today = todayKey();
    final minDate = ([addDays(today, -13), draft.date]..sort())[0];
    void toggle(NotedField f) =>
        bloc.setEditingRow(bloc.editingRow == f ? null : f);
    void done() => bloc.setEditingRow(null);

    Widget editor(String label, Widget child, {bool first = false}) =>
        Container(
          key: _editorKey,
          padding: const EdgeInsets.symmetric(vertical: ZSpace.md),
          decoration: first
              ? null
              : BoxDecoration(
                  border: Border(top: BorderSide(color: ZColors.hairline)),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ZSpace.sm,
            children: [
              Txt(label, variant: TxtVariant.caption),
              child,
              Button(
                label: 'capture.done'.tr(),
                variant: ButtonVariant.secondary,
                onPressed: done,
              ),
            ],
          ),
        );

    Widget textInput(
      String value,
      ValueChanged<String> set,
      String label, {
      String? placeholder,
      bool multi = false,
    }) => CaptureTextBox(
      value: value,
      onChanged: set,
      autofocus: true,
      multiline: multi,
      minHeight: multi ? 120 : 52,
      placeholder: placeholder,
      onSubmitted: done,
      semanticsLabel: label,
    );

    final whenIsOption =
        whenOptions.contains(draft.when) || isEscape(draft.when);
    final customImpacts = draft.impacts.where(
      (i) => !impactOptions.contains(i) && !isEscape(i),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(
          'capture.noted_title'.tr(),
          variant: TxtVariant.title,
          header: true,
        ),
        const SizedBox(height: ZSpace.xxs),
        Txt('capture.noted_sub'.tr(), variant: TxtVariant.secondary),
        const SizedBox(height: ZSpace.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DatePill(
            value: draft.date,
            onPressed: () => toggle(NotedField.date),
          ),
        ),
        if (editing == NotedField.date) ...[
          const SizedBox(height: ZSpace.xs),
          DayChooser(
            value: draft.date,
            min: minDate,
            max: today,
            onChanged: (k) {
              bloc.patch((d) => d.copyWith(date: k));
              done();
            },
          ),
        ],
        const SizedBox(height: ZSpace.md),
        ZCard(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpace.md,
            vertical: ZSpace.xxs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (editing == NotedField.words)
                editor(
                  'capture.felt'.tr(),
                  textInput(
                    draft.words,
                    (words) => bloc.patch((d) => d.copyWith(words: words)),
                    'capture.felt_input'.tr(),
                    multi: true,
                  ),
                  first: true,
                )
              else
                NotedRow(
                  first: true,
                  label: 'capture.felt'.tr(),
                  quote: draft.words,
                  addLabel: 'capture.felt_add'.tr(),
                  onPressed: () => toggle(NotedField.words),
                ),

              if (editing == NotedField.where)
                editor(
                  'capture.where'.tr(),
                  ZoneEditor(
                    value: draft.zones,
                    onChanged: (zones) =>
                        bloc.patch((d) => d.copyWith(zones: zones)),
                    text: draft.whereText,
                    onTextChanged: (whereText) =>
                        bloc.patch((d) => d.copyWith(whereText: whereText)),
                    onSubmit: done,
                  ),
                )
              else
                NotedRow(
                  label: 'capture.where'.tr(),
                  value: whereLabel(draft),
                  addLabel: 'capture.where_add'.tr(),
                  onPressed: () => toggle(NotedField.where),
                ),

              if (editing == NotedField.strength)
                editor(
                  'capture.strength'.tr(),
                  StrengthEditor(
                    typical: draft.typical,
                    worst: draft.worst,
                    strengthText: draft.strengthText,
                    onChanged: (v) => bloc.patch((d) => withStrength(d, v)),
                  ),
                )
              else
                NotedRow(
                  label: 'capture.strength'.tr(),
                  value: strengthLabel(
                    typical: draft.typical,
                    worst: draft.worst,
                    strengthText: draft.strengthText,
                  ),
                  addLabel: 'capture.strength_add'.tr(),
                  onPressed: () => toggle(NotedField.strength),
                ),

              if (editing == NotedField.when)
                editor(
                  'capture.when'.tr(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ZSpace.sm,
                    children: [
                      ChipGroup.single(
                        rows: true,
                        semanticsLabel: 'capture.when_happens'.tr(),
                        options: ChipOption.list([
                          ...whenOptions,
                          'Not sure',
                          'It varies',
                        ]),
                        value: whenIsOption ? draft.when : null,
                        allowDeselect: true,
                        onChanged: (v) =>
                            bloc.patch((d) => d.copyWith(when: v ?? '')),
                      ),
                      CaptureTextBox(
                        value: whenIsOption ? '' : draft.when,
                        onChanged: (when) =>
                            bloc.patch((d) => d.copyWith(when: when)),
                        placeholder: 'capture.when_own'.tr(),
                        onSubmitted: done,
                        semanticsLabel: 'capture.when_input'.tr(),
                      ),
                    ],
                  ),
                )
              else
                NotedRow(
                  label: 'capture.when'.tr(),
                  value: draft.when,
                  addLabel: 'capture.when_add'.tr(),
                  onPressed: () => toggle(NotedField.when),
                ),

              if (editing == NotedField.duration)
                editor(
                  'capture.duration'.tr(),
                  textInput(
                    draft.duration,
                    (duration) =>
                        bloc.patch((d) => d.copyWith(duration: duration)),
                    'capture.duration_input'.tr(),
                    placeholder: 'capture.duration_placeholder'.tr(),
                  ),
                )
              else
                NotedRow(
                  label: 'capture.duration'.tr(),
                  value: draft.duration,
                  addLabel: 'capture.duration_add'.tr(),
                  onPressed: () => toggle(NotedField.duration),
                ),

              if (editing == NotedField.impact)
                editor(
                  'capture.impact'.tr(),
                  ChipGroup.multi(
                    rows: true,
                    semanticsLabel: 'capture.what_affected'.tr(),
                    options: [
                      for (final v in [
                        ...impactOptions,
                        ...customImpacts,
                        'Not sure',
                        'It varies',
                      ])
                        ChipOption(v, label: impactLabel(v, past)),
                    ],
                    exclusive: const ['Nothing today', 'Not sure', 'It varies'],
                    values: draft.impacts,
                    onChanged: (impacts) =>
                        bloc.patch((d) => d.copyWith(impacts: impacts)),
                  ),
                )
              else
                NotedRow(
                  label: 'capture.impact'.tr(),
                  value: impactsLabel(draft, past),
                  addLabel: 'capture.impact_add'.tr(),
                  onPressed: () => toggle(NotedField.impact),
                ),

              if (editing == NotedField.tried)
                editor(
                  'capture.tried'.tr(),
                  textInput(
                    draft.tried,
                    (tried) => bloc.patch((d) => d.copyWith(tried: tried)),
                    'capture.tried_input'.tr(),
                    placeholder: 'capture.tried_placeholder'.tr(),
                    multi: true,
                  ),
                )
              else
                NotedRow(
                  label: 'capture.tried'.tr(),
                  quote: draft.tried,
                  addLabel: 'capture.tried_add'.tr(),
                  onPressed: () => toggle(NotedField.tried),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
