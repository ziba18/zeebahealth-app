// Port of rn_legacy/components/zeeba/onboarding/Field.tsx.
// The text field for sign-in and first-run screens: a clear label above, a big 56 pt well, a plain-word
// "Show" / "Hide" on passwords, and an error that says what to do in a full sentence.
//
// Controlled like RN (`value` + `onChanged`): the field keeps its own controller in step with `value`, so a
// screen that cleans what she typed (digits only, six at most) sees the cleaned text in the box.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart' hide BigButton;

class Field extends StatefulWidget {
  const Field({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.error,
    this.secret = false,
    this.hideLabel = false,
    this.inputStyle,
    this.textAlign = TextAlign.start,
    this.minHeight = 52,
    this.placeholder,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.autofocus = false,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.maxLength,
    this.focusNode,
    this.inputFormatters,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? hint;
  final String? error;

  /// A password: hidden until she taps "Show".
  final bool secret;

  /// Hide the label visually (the question above already asks it); screen readers still get it.
  final bool hideLabel;
  final TextStyle? inputStyle;
  final TextAlign textAlign;

  /// The input's own minimum height (RN inputStyle minHeight).
  final double minHeight;
  final String? placeholder;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<Field> createState() => _FieldState();
}

class _FieldState extends State<Field> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  );
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  bool _shown = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focus.hasFocus != _focused) setState(() => _focused = _focus.hasFocus);
  }

  @override
  void didUpdateWidget(Field old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
    if (widget.value != _c.text) {
      _c.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final hasError = w.error != null && w.error!.isNotEmpty;
    final style = ZFont.regular
        .copyWith(fontSize: 17, color: ZColors.ink)
        .merge(w.inputStyle);
    final input = Semantics(
      label: w.label,
      hint: hasError ? w.error : w.hint,
      textField: true,
      child: TextField(
        controller: _c,
        focusNode: _focus,
        onChanged: w.onChanged,
        onSubmitted: w.onSubmitted,
        obscureText: w.secret && !_shown,
        maxLines: 1,
        maxLength: w.maxLength,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        keyboardType: w.keyboardType,
        textCapitalization: w.textCapitalization,
        autocorrect: w.autocorrect && !w.secret,
        enableSuggestions: !w.secret && w.autocorrect,
        autofocus: w.autofocus,
        autofillHints: w.autofillHints,
        textInputAction: w.textInputAction,
        inputFormatters: w.inputFormatters,
        textAlign: w.textAlign,
        cursorColor: ZColors.ink,
        style: style,
        decoration: InputDecoration(
          hintText: w.placeholder,
          hintStyle: style.copyWith(color: ZColors.borderStrong),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          counterText: '',
          isDense: true,
          constraints: BoxConstraints(minHeight: w.minHeight),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: ZSpace.md,
            vertical: ZSpace.sm,
          ),
        ),
      ),
    );

    final well = Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 2,
          color: hasError
              ? ZColors.error
              : _focused
              ? ZColors.accent
              : ZColors.hairline,
        ),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            color: Color(0x0A000000),
          ),
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 14,
            color: Color(0x0A000000),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: Center(child: input)),
          if (w.secret)
            Padding(
              padding: const EdgeInsets.only(right: ZSpace.xxs),
              child: PressScale(
                haptic: PressHaptic.none,
                semanticsLabel:
                    (_shown
                            ? 'onboarding.hide_password'
                            : 'onboarding.show_password')
                        .tr(),
                onPressed: () => setState(() => _shown = !_shown),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZIcon(
                        _shown ? 'eye-off' : 'eye',
                        size: 20,
                        color: ZColors.accent,
                      ),
                      const SizedBox(width: ZSpace.xxs),
                      Txt(
                        (_shown ? 'onboarding.hide' : 'onboarding.show').tr(),
                        style: ZFont.semibold.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: ZColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!w.hideLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.xs, left: ZSpace.xxs),
            child: ExcludeSemantics(
              child: Txt(
                w.label,
                style: ZFont.semibold.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  color: ZColors.ink,
                ),
              ),
            ),
          ),
        well,
        if (hasError)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs, left: ZSpace.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ZIcon('alert-circle', size: 18, color: ZColors.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Txt(
                      w.error!,
                      style: ZFont.medium.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        color: ZColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (w.hint != null)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs, left: ZSpace.xxs),
            child: Txt(w.hint!, variant: TxtVariant.caption),
          ),
      ],
    );
  }
}
