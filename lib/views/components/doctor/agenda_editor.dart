// Port of rn_legacy/components/zeeba/doctor/AgendaEditor.tsx.
// "What I'd like from this appointment", edited in place: one main priority (a chip writes a plain sentence) and
// her questions as a numbered list she can add to, edit and remove. It prints first on the page, word for word.
// Stored as one note (priority line, then one question per line), the same string agendaBlockOf() splits for the
// document, so nothing about the saved format changes.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/dictation.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';

// Symptom areas only: no treatments, no conditions.
const agendaPriorities = [
  'Pain',
  'Bleeding',
  'Tiredness',
  'Mood',
  'Bowel or bladder',
];
String prioritySentence(String p) => 'My main priority is ${p.toLowerCase()}.';
const _maxQuestions = 8;

/// The saved note for a priority sentence and questions (one per line; line breaks inside a question become spaces).
String serialiseAgenda(String priority, List<String> questions) => [
  priority.trim(),
  for (final q in questions) q.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim(),
].where((s) => s.isNotEmpty).join('\n');

class _Row {
  _Row(this.id, String text)
    : ctrl = TextEditingController(text: text),
      focus = FocusNode();
  final int id;
  final TextEditingController ctrl;
  final FocusNode focus;

  void dispose() {
    ctrl.dispose();
    focus.dispose();
  }
}

class AgendaEditor extends StatefulWidget {
  const AgendaEditor({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onCommit,
    required this.title,
    this.error = '',
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// Save now (on blur, after a chip, after removing a row).
  final VoidCallback onCommit;
  final String title;
  final String error;

  @override
  State<AgendaEditor> createState() => _AgendaEditorState();
}

class _AgendaEditorState extends State<AgendaEditor> {
  var _nextId = 1;
  String _priority = '';
  List<_Row> _rows = [];
  late String _emitted = widget.value;
  int? _dictatingId;
  late final DictationController _dictation = DictationController(
    onTranscript: _onTranscript,
  );

  @override
  void initState() {
    super.initState();
    _loadFrom(widget.value);
  }

  void _loadFrom(String value) {
    final b = agendaBlockOf(value, widget.title);
    _priority = b?.priority ?? '';
    final old = _rows;
    // Disposed after the frame: the old fields still hold them until this build replaces them.
    if (old.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final r in old) {
          r.dispose();
        }
      });
    }
    _rows = [for (final q in b?.questions ?? const <String>[]) _newRow(q)];
  }

  _Row _newRow(String text) {
    final r = _Row(_nextId++, text);
    // Blur saves (RN onBlur={onCommit}).
    r.focus.addListener(() {
      if (!r.focus.hasFocus && mounted) widget.onCommit();
    });
    return r;
  }

  @override
  void didUpdateWidget(AgendaEditor old) {
    super.didUpdateWidget(old);
    // A note loaded from the server (or changed elsewhere) replaces the list; our own edits don't.
    if (widget.value != _emitted) {
      _emitted = widget.value;
      _loadFrom(widget.value);
    }
  }

  @override
  void dispose() {
    _dictation.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _push() {
    final next = serialiseAgenda(_priority, [
      for (final r in _rows) r.ctrl.text,
    ]);
    _emitted = next;
    widget.onChanged(next);
  }

  void _onTranscript(String transcript) {
    final id = _dictatingId;
    if (id == null || !mounted) return;
    final row = _rows.where((r) => r.id == id).firstOrNull;
    if (row == null) return;
    row.ctrl.text = transcript.trim();
    _push();
  }

  void _choosePriority(String? v) {
    setState(() => _priority = v != null ? prioritySentence(v) : '');
    _push();
    widget.onCommit();
  }

  void _remove(_Row row) {
    Haptics.light();
    setState(
      () => _rows = [
        for (final r in _rows)
          if (r.id != row.id) r,
      ],
    );
    _push();
    widget.onCommit();
    // Disposed after the frame: the field may still be focused (its blur fires the commit again, harmlessly).
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  /// Adds a row (or reuses a trailing empty one); returns its id, or null when the list is full.
  int? _add({bool focus = true}) {
    if (_rows.length >= _maxQuestions) return null;
    // Reuse a trailing empty row instead of stacking blanks.
    final last = _rows.lastOrNull;
    if (last != null && last.ctrl.text.trim().isEmpty) {
      if (focus) last.focus.requestFocus();
      return last.id;
    }
    final row = _newRow('');
    setState(() => _rows = [..._rows, row]);
    if (focus) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => row.focus.requestFocus(),
      );
    }
    return row.id;
  }

  Future<void> _toggleMic() async {
    Haptics.light();
    if (_dictation.recording) {
      await _dictation.stop();
      _dictatingId = null;
      widget.onCommit();
      return;
    }
    final id = _add(focus: false);
    if (id == null) return;
    _dictatingId = id;
    await _dictation.start();
  }

  @override
  Widget build(BuildContext context) {
    final chip = agendaPriorities
        .where((p) => _priority == prioritySentence(p))
        .firstOrNull;
    final filled = _rows.where((r) => r.ctrl.text.trim().isNotEmpty).length;
    final full = _rows.length >= _maxQuestions;
    final addLabel = _rows.isNotEmpty
        ? 'doctor.add_another_question'.tr()
        : 'doctor.add_question'.tr();

    // The flat grey card of the log pages: its chips and boxes are white.
    return ZCard(
      tone: CardTone.sunken,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt(
                      widget.title,
                      variant: TxtVariant.headline,
                      header: true,
                    ),
                    const SizedBox(height: 2),
                    Txt(
                      'doctor.agenda_caption'.tr(),
                      variant: TxtVariant.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ZColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: ZIcon(
                        'message-circle',
                        size: 18,
                        color: ZColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZSpace.sm + ZSpace.xxs),
          Txt('doctor.main_priority'.tr(), variant: TxtVariant.groupLabel),
          if (_priority.isNotEmpty && chip == null) ...[
            const SizedBox(height: ZSpace.sm),
            Txt(_priority, variant: TxtVariant.quote),
          ],
          const SizedBox(height: ZSpace.sm),
          ChipGroup.single(
            options: [for (final p in agendaPriorities) ChipOption(p)],
            value: chip,
            allowDeselect: true,
            onChanged: _choosePriority,
            semanticsLabel: 'doctor.main_priority_a11y'.tr(),
          ),
          const SizedBox(height: ZSpace.sm + ZSpace.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Txt(
                  'doctor.my_questions'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
              ),
              if (filled > 0)
                Txt(
                  'doctor.questions_count'.tr(
                    namedArgs: {'n': '$filled', 'max': '$_maxQuestions'},
                  ),
                  variant: TxtVariant.caption,
                ),
            ],
          ),
          for (final (i, row) in _rows.indexed) ...[
            const SizedBox(height: ZSpace.xs),
            _QuestionRow(
              key: ValueKey(row.id),
              row: row,
              index: i,
              onChanged: (_) {
                setState(() {});
                _push();
              },
              onSubmitted: () => _add(),
              onRemove: () => _remove(row),
            ),
          ],
          const SizedBox(height: ZSpace.sm),
          Row(
            children: [
              Expanded(
                child: _AddQuestionButton(
                  label: addLabel,
                  disabled: full,
                  onPressed: () {
                    Haptics.light();
                    _add();
                  },
                ),
              ),
              ListenableBuilder(
                listenable: _dictation,
                builder: (context, _) => !_dictation.supported
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: ZSpace.xs),
                        child: ZIconButton(
                          icon: _dictation.recording ? 'square' : 'mic',
                          label: _dictation.recording
                              ? 'doctor.stop_dictating'.tr()
                              : 'doctor.dictate_question'.tr(),
                          onPressed: _toggleMic,
                          color: ZColors.accent,
                        ),
                      ),
              ),
            ],
          ),
          ListenableBuilder(
            listenable: _dictation,
            builder: (context, _) {
              final err = _dictation.error.isNotEmpty
                  ? _dictation.error
                  : widget.error;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_dictation.recording) ...[
                    const SizedBox(height: ZSpace.sm),
                    Txt('doctor.listening'.tr(), variant: TxtVariant.caption),
                  ],
                  if (err.isNotEmpty) ...[
                    const SizedBox(height: ZSpace.sm),
                    InlineError(message: err),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    super.key,
    required this.row,
    required this.index,
    required this.onChanged,
    required this.onSubmitted,
    required this.onRemove,
  });
  final _Row row;
  final int index;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final n = '${index + 1}';
    final style = ZType.body;
    return Container(
      padding: const EdgeInsets.only(left: ZSpace.sm),
      decoration: BoxDecoration(
        color: OnGrey.of(context) ? ZColors.surface : ZColors.sunken,
        borderRadius: BorderRadius.circular(ZRadii.input),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: ZSpace.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 14),
                child: Text(
                  n,
                  style: ZFont.rounded.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: ZColors.accent,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: ZSpace.xs),
          Expanded(
            child: Semantics(
              label: 'doctor.question_n'.tr(namedArgs: {'n': n}),
              child: TextField(
                controller: row.ctrl,
                focusNode: row.focus,
                onChanged: onChanged,
                onSubmitted: (_) => onSubmitted(),
                // Wraps like RN multiline, but Return moves on to the next question (RN submitBehavior="submit").
                maxLines: null,
                minLines: 1,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(200)],
                cursorColor: ZColors.ink,
                style: style,
                decoration: InputDecoration(
                  hintText: 'doctor.type_question'.tr(),
                  hintStyle: style.copyWith(color: ZColors.ink2),
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: ZSpace.sm,
                  ),
                  constraints: const BoxConstraints(minHeight: 44),
                ),
              ),
            ),
          ),
          ZIconButton(
            icon: 'x',
            size: 20,
            label: 'doctor.remove_question'.tr(namedArgs: {'n': n}),
            onPressed: onRemove,
            color: ZColors.ink2,
          ),
        ],
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(ZRadii.input),
    ).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ZColors.borderStrong;
    for (final m in (Path()..addRRect(rr)).computeMetrics()) {
      var d = 0.0;
      var on = true;
      while (d < m.length) {
        final len = on ? 4.0 : 3.0;
        if (on) {
          canvas.drawPath(m.extractPath(d, math.min(d + len, m.length)), paint);
        }
        d += len;
        on = !on;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => false;
}

class _AddQuestionButton extends StatelessWidget {
  const _AddQuestionButton({
    required this.label,
    required this.disabled,
    required this.onPressed,
  });
  final String label;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      scale: false,
      disabled: disabled,
      onPressed: onPressed,
      semanticsLabel: label,
      builder: (context, pressed, child) => Opacity(
        opacity: disabled
            ? 0.4
            : pressed
            ? 0.6
            : 1,
        child: child,
      ),
      child: CustomPaint(
        painter: const _DashedRRectPainter(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
            child: Row(
              children: [
                ZIcon('plus', size: 18, color: ZColors.accent),
                const SizedBox(width: ZSpace.xs),
                Flexible(child: Txt(label, color: ZColors.accent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
