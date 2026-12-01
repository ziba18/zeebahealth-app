// The outlined text input used by the entry detail's word fields (What it felt like, How long, Tried).
// The "How strong" and "Where" editors are the shared capture ones (components/capture/strength_editor.dart and
// zone_editor.dart), as in RN.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show InputDecoration, OutlineInputBorder, TextField;

import '../../../styles/tokens.dart';

/// Outlined 17 pt text input used by the entry detail's word fields (RN styles.input / inputMulti).
class EntryInput extends StatelessWidget {
  const EntryInput({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.semanticsLabel,
    required this.onChanged,
    this.multiline = false,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String placeholder;
  final String semanticsLabel;
  final ValueChanged<String> onChanged;
  final bool multiline;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final style = ZFont.regular.copyWith(
      fontSize: 17,
      height: 24 / 17,
      color: ZColors.ink,
    );
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(ZRadii.input),
      borderSide: BorderSide(color: c),
    );
    return Semantics(
      label: semanticsLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: multiline ? 96 : 0),
        child: TextField(
          controller: controller,
          autofocus: autofocus,
          style: style,
          cursorColor: ZColors.ink,
          maxLines: multiline ? null : 1,
          minLines: multiline ? 3 : 1,
          keyboardType: multiline
              ? TextInputType.multiline
              : TextInputType.text,
          textAlignVertical: TextAlignVertical.top,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: style.copyWith(color: ZColors.ink3),
            filled: true,
            fillColor: ZColors.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: ZSpace.md,
              vertical: ZSpace.sm,
            ),
            enabledBorder: border(ZColors.borderStrong),
            focusedBorder: border(ZColors.ink),
            border: border(ZColors.borderStrong),
          ),
        ),
      ),
    );
  }
}
