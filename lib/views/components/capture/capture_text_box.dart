// The plain text boxes of the capture flow (RN bare <TextInput>s styled in CaptureSheet / FollowUp / NotedCard /
// ZoneEditor): 17/24 regular ink, radius 12, 16 padding. Controlled by [value]: when the value changes from
// outside (dictation filling her words), the box shows it with the caret at the end.
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';

enum CaptureBoxLook {
  /// White box, strong 1px border, accent 2px ring when focused (inputs in follow-ups and the noted card).
  outline,

  /// White box, hairline border, accent 2px ring when focused (the "Type" step).
  typed,

  /// Soft accent fill, no border (her transcript on the Speak step).
  transcript,

  /// Grey box, no border, an ink 2px ring when focused: the note box of the plain pages (ChatGPT's picture of
  /// the Log page and Lovable's `.note-input`, 18 Dec 2026).
  plain,

  /// White box with small corners and no border, for a box that sits inside a grey card: the note box of
  /// Juno's "Anything else?" page (18 Dec 2026). A thin ink ring when focused.
  card,
}

class CaptureTextBox extends StatefulWidget {
  const CaptureTextBox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.semanticsHint,
    this.placeholder,
    this.placeholderColor,
    this.look = CaptureBoxLook.outline,
    this.multiline = false,
    this.minHeight = 52,
    this.minLines = 1,
    this.maxHeight,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onSubmitted,
    this.textInputAction = TextInputAction.done,
    this.rightInset = 0,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String semanticsLabel;
  final String? semanticsHint;
  final String? placeholder;

  /// Null = the secondary ink.
  final Color? placeholderColor;
  final CaptureBoxLook look;
  final bool multiline;
  final double minHeight;

  /// Lines the box is tall before she types (multiline only). More than 1 gives a box to write in, not a line.
  final int minLines;

  /// Bounded box that scrolls inside, so the caret and the last line stay visible above the keyboard.
  final double? maxHeight;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted;
  final TextInputAction textInputAction;

  /// Room kept clear at the right of the text for a button laid over the box (the mic in the note field).
  final double rightInset;

  @override
  State<CaptureTextBox> createState() => _CaptureTextBoxState();
}

class _CaptureTextBoxState extends State<CaptureTextBox> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  )..selection = TextSelection.collapsed(offset: widget.value.length);

  @override
  void didUpdateWidget(CaptureTextBox old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text) {
      _c.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    OutlineInputBorder border(Color c, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(
        w.look == CaptureBoxLook.card ? 10 : ZRadii.input,
      ),
      borderSide: width == 0
          ? BorderSide.none
          : BorderSide(color: c, width: width),
    );
    final (fill, idle, focus) = switch (w.look) {
      CaptureBoxLook.outline => (
        ZColors.surface,
        border(ZColors.borderStrong, 1),
        border(ZColors.accent, 2),
      ),
      CaptureBoxLook.typed => (
        ZColors.surface,
        border(ZColors.hairline, 1),
        border(ZColors.accent, 2),
      ),
      CaptureBoxLook.transcript => (
        ZColors.accentTint,
        border(ZColors.accentTint, 0),
        border(ZColors.accentTint, 0),
      ),
      // The two looks of the signed-in pages: a pale edge and the cursor while she types, not a black ring
      // (the search box in Records is the same).
      CaptureBoxLook.plain => (
        ZColors.sunken,
        border(ZColors.sunken, 0),
        border(ZColors.focusEdge, 1.5),
      ),
      CaptureBoxLook.card => (
        ZColors.surface,
        border(ZColors.surface, 0),
        border(ZColors.focusEdge, 1.5),
      ),
    };
    return Semantics(
      label: w.semanticsLabel,
      hint: w.semanticsHint,
      child: TextField(
        controller: _c,
        focusNode: w.focusNode,
        onChanged: w.onChanged,
        // RN editable={false}: same look, no typing.
        readOnly: !w.enabled,
        autofocus: w.autofocus,
        maxLines: w.multiline ? null : 1,
        minLines: w.multiline ? w.minLines : 1,
        keyboardType: w.multiline
            ? TextInputType.multiline
            : TextInputType.text,
        textInputAction: w.multiline && w.onSubmitted == null
            ? TextInputAction.newline
            : w.textInputAction,
        onSubmitted: w.onSubmitted == null ? null : (_) => w.onSubmitted!(),
        textCapitalization: TextCapitalization.sentences,
        textAlignVertical: w.multiline
            ? TextAlignVertical.top
            : TextAlignVertical.center,
        cursorColor: ZColors.ink,
        style: ZFont.regular.copyWith(
          fontSize: 17,
          height: 24 / 17,
          color: ZColors.ink,
        ),
        decoration: InputDecoration(
          hintText: w.placeholder,
          hintStyle: ZFont.regular.copyWith(
            fontSize: 17,
            height: 24 / 17,
            color: w.placeholderColor ?? ZColors.ink2,
          ),
          filled: true,
          fillColor: fill,
          // A mouse over the box must not grey it (a white box on a grey card would vanish into the card).
          hoverColor: const Color(0x00000000),
          isDense: true,
          constraints: BoxConstraints(
            minHeight: w.minHeight,
            maxHeight: w.maxHeight ?? double.infinity,
          ),
          // The fill is as tall as the words and the room round them (InputDecoration's own minimum does
          // not stretch it), so the room under the words is what brings a box of [minLines] lines up to
          // [minHeight]: the log pages' note box is 140 high, as Juno's is, where it came out at 128.
          contentPadding: EdgeInsets.fromLTRB(
            ZSpace.md,
            ZSpace.md,
            ZSpace.md + w.rightInset,
            w.multiline && w.minHeight - ZSpace.md - w.minLines * 24 > ZSpace.md
                ? w.minHeight - ZSpace.md - w.minLines * 24
                : ZSpace.md,
          ),
          enabledBorder: idle,
          focusedBorder: focus,
          border: idle,
        ),
      ),
    );
  }
}
