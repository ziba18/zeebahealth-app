// The Today chat composer: one pill — "+" (attach) · her words · mic · send. Port of
// rn_legacy/components/zeeba/chat/Composer.tsx.
// Mic dictates INTO the box (on-device, the same DictationController as the capture sheet); she sends when ready.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../../blocs/chat_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/dictation.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import 'local_image.dart';

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.attachments,
    required this.onRemoveAttachment,
    required this.onAttach,
    required this.onSend,
    required this.sending,
    required this.placeholder,
  });

  /// Her words (the screen owns it, so it can empty it when the chat changes).
  final TextEditingController controller;

  /// Focused by the starter chips (RN ComposerHandle.focus).
  final FocusNode focusNode;
  final List<ChatAttachment> attachments;
  final ValueChanged<String> onRemoveAttachment;
  final VoidCallback onAttach;
  final VoidCallback onSend;
  final bool sending;
  final String placeholder;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  // Dictation appends to whatever was already typed when recording started.
  String _prefix = '';
  late final DictationController _dictation = DictationController(
    onTranscript: _onTranscript,
  );
  bool _wasRecording = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _dictation.addListener(_onDictation);
    widget.controller.addListener(_onText);
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(Composer old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
    }
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  void _onTranscript(String t) {
    final p = _prefix;
    final next = t.trim().isNotEmpty
        ? (p.isNotEmpty ? '$p ${t.trim()}' : t.trim())
        : p;
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _onDictation() {
    if (_wasRecording != _dictation.recording) Haptics.light();
    _wasRecording = _dictation.recording;
    if (mounted) setState(() {});
  }

  void _onText() => setState(() {});
  void _onFocus() => setState(() => _focused = widget.focusNode.hasFocus);

  void _toggleMic() {
    if (_dictation.recording) {
      unawaited(_dictation.stop());
      return;
    }
    _prefix = widget.controller.text.trim();
    _dictation.clearError();
    unawaited(_dictation.start());
  }

  bool get _canSend =>
      (widget.controller.text.trim().isNotEmpty ||
          widget.attachments.isNotEmpty) &&
      !widget.sending;

  void _send() {
    if (!_canSend) return;
    if (_dictation.recording) unawaited(_dictation.cancel());
    widget.onSend();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    widget.focusNode.removeListener(_onFocus);
    _dictation.removeListener(_onDictation);
    unawaited(_dictation.cancel());
    _dictation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recording = _dictation.recording;
    final canSend = _canSend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_dictation.error.isNotEmpty) ...[
          InlineError(message: _dictation.error),
          const SizedBox(height: ZSpace.xs),
        ],
        // Accent 2px ring on focus; padding keeps the content still.
        Container(
          padding: EdgeInsets.all(_focused ? ZSpace.xxs - 1 : ZSpace.xxs),
          decoration: BoxDecoration(
            color: ZColors.surface,
            borderRadius: BorderRadius.circular(ZRadii.sheet),
            border: Border.all(
              color: _focused ? ZColors.accent : ZColors.hairline,
              width: _focused ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.attachments.isNotEmpty)
                SizedBox(
                  height: 52 + ZSpace.xs * 2,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(ZSpace.xs),
                    itemCount: widget.attachments.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: ZSpace.xs),
                    itemBuilder: (context, i) => _AttachmentChip(
                      attachment: widget.attachments[i],
                      onRemove: widget.onRemoveAttachment,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: ZSpace.xxs / 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _RoundIcon(
                      icon: 'plus',
                      label: 'chat.attach_a11y'.tr(),
                      onPressed: widget.onAttach,
                    ),
                    const SizedBox(width: ZSpace.xxs),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 52,
                          maxHeight: 160,
                        ),
                        child: Semantics(
                          label: 'chat.message_a11y'.tr(),
                          textField: true,
                          child: _Input(
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            placeholder: recording
                                ? 'chat.listening'.tr()
                                : widget.placeholder,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: ZSpace.xxs),
                    _RoundIcon(
                      icon: recording ? 'square' : 'mic',
                      label:
                          (recording ? 'chat.stop_dictating' : 'chat.dictate')
                              .tr(),
                      onPressed: _toggleMic,
                      active: recording,
                    ),
                    const SizedBox(width: ZSpace.xxs),
                    _SendButton(enabled: canSend, onPressed: _send),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.focusNode,
    required this.placeholder,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final style = ZFont.regular.copyWith(
      fontSize: 17,
      height: 22 / 17,
      color: ZColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZSpace.xxs, vertical: 15),
      child: Stack(
        children: [
          if (controller.text.isEmpty)
            IgnorePointer(
              child: Text(
                placeholder,
                style: style.copyWith(color: ZColors.ink2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          EditableText(
            controller: controller,
            focusNode: focusNode,
            style: style,
            cursorColor: ZColors.accent,
            backgroundCursorColor: ZColors.sunken,
            minLines: 1,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.attachment, required this.onRemove});
  final ChatAttachment attachment;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final a = attachment;
    final image = a.kind == ChatAttachmentKind.image;
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      height: 52,
      padding: const EdgeInsets.only(left: ZSpace.xs),
      decoration: BoxDecoration(
        color: ZColors.canvas,
        borderRadius: BorderRadius.circular(ZRadii.input),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (image)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LocalImage(uri: a.uri, width: 40, height: 40),
            )
          else
            const ZIcon('file-text', size: 20, color: ZColors.ink2),
          const SizedBox(width: ZSpace.xs),
          Flexible(
            child: Txt(
              image ? 'chat.photo'.tr() : a.name,
              variant: TxtVariant.caption,
              color: ZColors.ink2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          PressSpring(
            onPressed: () => onRemove(a.id),
            scale: false,
            semanticsLabel: 'chat.remove'.tr(
              namedArgs: {'name': image ? 'chat.remove_photo'.tr() : a.name},
            ),
            builder: (context, pressed, child) => child!,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Center(child: ZIcon('x', size: 20)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
  });
  final IconName icon;
  final String label;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: onPressed,
    scale: false,
    selected: active,
    semanticsLabel: label,
    builder: (context, pressed, child) => Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? ZColors.accentTint : (pressed ? ZColors.sunken : null),
      ),
      child: child,
    ),
    child: Center(child: ZIcon(icon, color: ZColors.accent)),
  );
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onPressed});
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: onPressed,
    disabled: !enabled,
    scale: false,
    semanticsLabel: 'chat.send'.tr(),
    builder: (context, pressed, child) => Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: !enabled
            ? ZColors.sunken
            : (pressed ? ZColors.accentPressed : ZColors.accent),
      ),
      child: Center(
        child: ZIcon(
          'arrow-up',
          size: 20,
          color: enabled ? ZColors.onAccent : ZColors.ink2,
        ),
      ),
    ),
  );
}
