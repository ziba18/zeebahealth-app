// Port of rn_legacy/components/zeeba/kit-parts/legacy.tsx.
// Older kit components kept so auth / onboarding / profile sub-screens port 1:1. They are restyled on the new
// tokens. New screens use ScreenLarge / Button / ConfirmCard instead (see design/KIT.md). ZTextField and
// SwitchRow are still the right inputs for forms.
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use (cupertino_ui is not a direct dependency yet; these are the same widgets)
import 'package:flutter/cupertino.dart'
    show CupertinoActivityIndicator, CupertinoSwitch;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';
import 'controls.dart';
import 'field_label.dart';
import 'icon.dart';
import 'layout.dart';
import 'press_spring.dart';
import 'txt.dart';

// ---- inputs (current) ---------------------------------------------------------------------

/// Labelled text input: 50 tall, radius 12, borderStrong outline, white well, 2 px accent ring when focused,
/// 2 px error ring with an error. The label is the kit FieldLabel (17/600 ink); `optional` adds " · Optional"
/// inline; `hint` sits under it.
///
/// Controlled like RN (`value` + `onChanged`): the field keeps an internal controller in step with `value`.
/// Pass `controller` instead when the screen owns one.
class ZTextField extends StatefulWidget {
  const ZTextField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.controller,
    this.placeholder,
    this.multiline = false,
    this.maxLength,
    this.hint,
    this.error,
    this.secret = false,
    this.optional = false,
    this.subLabel = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofillHints,
    this.autocorrect = true,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
  });

  final String label;
  final String? value;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final String? placeholder;
  final bool multiline;
  final int? maxLength;
  final String? hint;
  final String? error;

  /// Password field with a Show / Hide button.
  final bool secret;

  /// Shows " · Optional" inline after the label.
  final bool optional;

  /// Quiet label for a part of a larger field (Day / Month / Year under "Date of birth"): secondary text, not
  /// the 17/600 field label.
  final bool subLabel;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  State<ZTextField> createState() => _ZTextFieldState();
}

class _ZTextFieldState extends State<ZTextField> {
  late final TextEditingController _own = TextEditingController(
    text: widget.value ?? '',
  );
  TextEditingController get _c => widget.controller ?? _own;
  bool _shown = false;

  @override
  void didUpdateWidget(ZTextField old) {
    super.didUpdateWidget(old);
    final v = widget.value;
    if (widget.controller == null && v != null && v != _own.text) {
      _own.value = TextEditingValue(
        text: v,
        selection: TextSelection.collapsed(offset: v.length),
      );
    }
  }

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final hasError = w.error != null && w.error!.isNotEmpty;
    // A filled box with no outline: plain white on a grey card (Juno's boxes on its grey cards, and the note
    // box of the log pages), the grey fill on the white page or a sheet (as the search box in Records and
    // the boxes of the log's small sheets). Until 19 Dec 2026 a box on white was white with an outline, and
    // a black ring while in use: the only outlined box left on the signed-in pages.
    final onGrey = OnGrey.of(context);
    const resting = Color(0x00000000);
    // One line of words is 22 high: 52 in all on a grey card (the forms: a white box the height of the log
    // pages' rows), 46 elsewhere, as before.
    final padV = onGrey ? 15.0 : ZSpace.sm;
    OutlineInputBorder border(Color c, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(ZRadii.input),
      borderSide: BorderSide(color: c, width: width),
    );
    final field = Semantics(
      label: w.label,
      hint: hasError ? w.error : null,
      child: TextField(
        controller: _c,
        focusNode: w.focusNode,
        onChanged: w.onChanged,
        onSubmitted: w.onSubmitted,
        obscureText: w.secret && !_shown,
        maxLines: w.multiline ? null : 1,
        minLines: w.multiline ? 4 : 1,
        maxLength: w.maxLength,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        keyboardType: w.multiline ? TextInputType.multiline : w.keyboardType,
        textCapitalization: w.textCapitalization,
        autofillHints: w.autofillHints,
        autocorrect: w.autocorrect && !w.secret,
        enableSuggestions: !w.secret,
        autofocus: w.autofocus,
        textInputAction: w.textInputAction,
        textAlignVertical: w.multiline
            ? TextAlignVertical.top
            : TextAlignVertical.center,
        cursorColor: ZColors.ink,
        style: ZFont.regular.copyWith(fontSize: 17, color: ZColors.ink),
        decoration: InputDecoration(
          hintText: w.placeholder,
          hintStyle: ZFont.regular.copyWith(fontSize: 17, color: ZColors.ink2),
          filled: true,
          fillColor: onGrey ? ZColors.surface : ZColors.sunken,
          // A mouse over the box must not tint it (a browser only: the tint made a white box look switched off).
          hoverColor: const Color(0x00000000),
          counterText: '',
          isDense: true,
          constraints: BoxConstraints(
            minHeight: w.multiline ? 112 : ZHeights.primary,
          ),
          contentPadding: EdgeInsets.fromLTRB(
            ZSpace.md,
            w.multiline ? 14 : padV,
            ZSpace.md,
            w.multiline ? ZSpace.sm : padV,
          ),
          enabledBorder: hasError
              ? border(ZColors.error, 2)
              : border(resting, 1),
          // The box she is typing in: a pale edge and the cursor, as the log pages' note box has.
          focusedBorder: hasError
              ? border(ZColors.error, 2)
              : border(ZColors.focusEdge, 1.5),
          border: border(resting, 1),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (w.subLabel)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs),
            child: Txt(w.label, variant: TxtVariant.secondary),
          )
        else
          FieldLabel(
            label: w.label,
            optional: w.optional,
            hint: w.hint,
            margin: EdgeInsets.zero,
          ),
        const SizedBox(height: ZSpace.sm),
        if (w.secret)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: field),
              const SizedBox(width: ZSpace.xs),
              PressSpring(
                scale: false,
                onPressed: () => setState(() => _shown = !_shown),
                semanticsLabel: (_shown ? 'kit.hide_x' : 'kit.show_x').tr(
                  namedArgs: {'label': w.label.toLowerCase()},
                ),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: ZHeights.primary,
                    minWidth: 72,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
                  decoration: BoxDecoration(
                    color: ZColors.surface,
                    borderRadius: BorderRadius.circular(ZRadii.input),
                    border: Border.all(color: ZColors.borderStrong),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ZIcon(
                        _shown ? 'eye-off' : 'eye',
                        size: 20,
                        color: ZColors.ink,
                      ),
                      const SizedBox(height: 2),
                      Txt(
                        (_shown ? 'kit.hide' : 'kit.show').tr(),
                        variant: TxtVariant.caption,
                        color: ZColors.ink,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )
        else
          field,
        if (hasError)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Txt(
                w.error!,
                variant: TxtVariant.secondary,
                color: ZColors.error,
              ),
            ),
          ),
      ],
    );
  }
}

/// The kit switch (review 1, UX #15): accent track when on, border-strong track when off (a hairline off-track
/// was invisible), white thumb in both states. The iOS switch on every platform. Use this (or SwitchRow)
/// instead of a bare Switch.
class Toggle extends StatelessWidget {
  const Toggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.disabled = false,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: CupertinoSwitch(
        value: value,
        onChanged: disabled ? null : onChanged,
        activeTrackColor: ZColors.accent,
        inactiveTrackColor: ZColors.borderStrong,
        thumbColor: ZColors.surface,
        inactiveThumbColor: ZColors.surface,
      ),
    );
  }
}

/// A labelled on/off row with a switch.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    this.description,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZHeights.primary),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZSpace.xs),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(label, variant: TxtVariant.headline),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Txt(description!, variant: TxtVariant.secondary),
                  ],
                ],
              ),
            ),
            const SizedBox(width: ZSpace.md),
            Toggle(value: value, onChanged: onChanged, label: label),
          ],
        ),
      ),
    );
  }
}

// ---- legacy layout ------------------------------------------------------------------------

/// Legacy header row: just the profile avatar, right-aligned.
class MainHeader extends StatelessWidget {
  const MainHeader({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(
      horizontal: ZLayout.gutter,
      vertical: ZSpace.xs,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [HeaderAvatar()],
    ),
  );
}

/// Legacy screen wrapper (auth, onboarding, profile sub-screens). New tabs use ScreenLarge.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.children,
    this.header = true,
    this.scroll = true,
    this.padding,
    this.bottomSafeArea = false,
  });

  final List<Widget> children;
  final bool header;
  final bool scroll;

  /// Replaces the content padding (RN `contentStyle`). Default 16 all round, 40 at the bottom when scrolling.
  final EdgeInsets? padding;

  /// Screens outside the tab bar (sign-in, onboarding) also need the bottom inset (RN `edges={['top','bottom']}`).
  final bool bottomSafeArea;

  @override
  Widget build(BuildContext context) {
    final pad =
        padding ??
        (scroll
            ? const EdgeInsets.fromLTRB(
                ZLayout.gutter,
                ZLayout.gutter,
                ZLayout.gutter,
                ZSpace.xxxl,
              )
            : EdgeInsets.zero);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    final body = scroll
        ? SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: pad.copyWith(
              bottom: pad.bottom + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: column,
          )
        : Padding(padding: pad, child: column);
    return Material(
      color: ZColors.canvas,
      child: SafeArea(
        bottom: bottomSafeArea,
        child: Column(
          children: [
            if (header) const MainHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ZLayout.maxContentWidth,
                  ),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Txt(title, variant: TxtVariant.largeTitle, header: true),
        if (subtitle != null) ...[
          const SizedBox(height: ZSpace.xs),
          Txt(subtitle!, variant: TxtVariant.body, color: ZColors.ink2),
        ],
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.right,
  });
  final String title;
  final String? subtitle;
  final Widget? right;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt(title, variant: TxtVariant.title, header: true),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Txt(subtitle!, variant: TxtVariant.secondary),
              ],
            ],
          ),
        ),
        if (right != null) ...[const SizedBox(width: ZSpace.sm), right!],
      ],
    ),
  );
}

class Section extends StatelessWidget {
  const Section({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: ZSpace.xxl),
    padding: const EdgeInsets.only(top: ZSpace.xl),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: ZColors.hairline)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

// ---- legacy buttons -----------------------------------------------------------------------

enum BigButtonVariant { primary, outline, destructive, ghost }

/// Legacy 50-tall button. New code: `Button`.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BigButtonVariant.primary,
    this.icon,
    this.disabled = false,
    this.selected,
    this.semanticsLabel,
    this.textColor,
  });

  final String label;
  final VoidCallback onPressed;
  final BigButtonVariant variant;
  final IconName? icon;
  final bool disabled;

  /// For toggle buttons: accentTint + 2px accent border when true.
  final bool? selected;
  final String? semanticsLabel;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final on = selected == true;
    final primary = variant == BigButtonVariant.primary;
    final bg = on
        ? ZColors.accentTint
        : disabled && primary
        ? ZColors.sunken
        : primary
        ? ZColors.accent
        : variant == BigButtonVariant.destructive
        ? ZColors.error
        : const Color(0x00000000);
    final fg =
        textColor ??
        (on
            ? ZColors.accent
            : disabled && primary
            ? ZColors.ink2
            : primary
            ? ZColors.onAccent
            : variant == BigButtonVariant.destructive
            ? ZColors.white
            : ZColors.ink);
    final borderColor = on
        ? ZColors.accent
        : variant == BigButtonVariant.outline
        ? ZColors.borderStrong
        : const Color(0x00000000);
    return Opacity(
      opacity: disabled && !primary ? 0.5 : 1,
      child: PressSpring(
        scale: false,
        disabled: disabled,
        onPressed: onPressed,
        semanticsLabel: semanticsLabel ?? label,
        selected: selected,
        builder: (context, pressed, child) => Container(
          constraints: const BoxConstraints(minHeight: ZHeights.primary),
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpace.lg,
            vertical: ZSpace.sm,
          ),
          decoration: BoxDecoration(
            color: pressed && primary && !on
                ? ZColors.accentPressed
                : pressed && !primary && !on
                ? ZColors.sunken
                : bg,
            borderRadius: BorderRadius.circular(ZRadii.pill),
            border: Border.all(color: borderColor, width: on ? 2 : 1),
          ),
          child: child,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              ZIcon(icon!, size: 20, color: fg),
              const SizedBox(width: ZSpace.xs),
            ],
            Flexible(
              child: Txt(
                label,
                variant: TxtVariant.headline,
                color: fg,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Legacy back button (accent chevron + word). New code: `BackChevron`.
class ZBackButton extends StatelessWidget {
  const ZBackButton({super.key, this.label, this.onPressed});

  /// Default "Back".
  final String? label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = label ?? 'kit.back'.tr();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Transform.translate(
        offset: const Offset(-6, 0),
        child: PressSpring(
          scale: false,
          onPressed:
              onPressed ??
              () {
                if (context.canPop()) context.pop();
              },
          semanticsLabel: text,
          builder: (context, pressed, child) =>
              Opacity(opacity: pressed ? 0.6 : 1, child: child),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.only(right: ZSpace.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZIcon('chevron-left', size: 24, color: ZColors.accent),
                  Txt(text, variant: TxtVariant.body, color: ZColors.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---- misc ---------------------------------------------------------------------------------

/// "Step 2 of 3" with a bar, for onboarding.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = 'kit.step_of'.tr(
      namedArgs: {'step': '$step', 'total': '$total'},
    );
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(text, variant: TxtVariant.caption),
            const SizedBox(height: ZSpace.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(ZRadii.pill),
              child: SizedBox(
                height: 8,
                child: ColoredBox(
                  color: ZColors.sunken,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: total == 0
                        ? 0
                        : (step / total).clamp(0.0, 1.0),
                    child: ColoredBox(color: ZColors.accent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen "please wait" state.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ZColors.canvas,
    child: Semantics(
      liveRegion: true,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoActivityIndicator(radius: 16, color: ZColors.accent),
            if (message != null) ...[
              const SizedBox(height: ZSpace.md),
              Txt(message!, variant: TxtVariant.body, color: ZColors.ink2),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Full-screen fallback when something crashed, instead of the app closing.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = error is Error || error is Exception
        ? error.toString()
        : '$error';
    return Material(
      color: ZColors.canvas,
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.all(ZSpace.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('kit.error_title'.tr(), variant: TxtVariant.title),
              const SizedBox(height: ZSpace.md),
              Txt('kit.error_body'.tr(), variant: TxtVariant.body),
              const SizedBox(height: ZSpace.md),
              SelectableText(text, style: ZType.secondary),
              const SizedBox(height: ZSpace.md),
              Button(label: 'kit.try_again'.tr(), onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green confirmation line, e.g. "Saved." Prefer showToast() in new code.
class SuccessNote extends StatelessWidget {
  const SuccessNote({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Txt(
        message,
        variant: TxtVariant.secondary,
        color: ZColors.saved,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}

class Upcoming extends StatelessWidget {
  const Upcoming({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs, vertical: 2),
    decoration: BoxDecoration(
      color: ZColors.sunken,
      borderRadius: BorderRadius.circular(ZRadii.pill),
    ),
    child: Txt(
      'kit.upcoming'.tr(),
      variant: TxtVariant.caption,
      color: ZColors.ink2,
    ),
  );
}

/// Legacy list row. New code: `PressableCard`.
class RecordRow extends StatelessWidget {
  const RecordRow({
    super.key,
    required this.title,
    this.subtitle,
    this.detail,
    required this.onPressed,
    this.upcoming = false,
    this.icon,
  });
  final String title;
  final String? subtitle;
  final String? detail;
  final VoidCallback onPressed;
  final bool upcoming;
  final IconName? icon;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: [
        title,
        subtitle,
        upcoming ? 'kit.upcoming'.tr() : null,
      ].where((s) => s != null && s.isNotEmpty).join('. '),
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: BoxDecoration(
          color: pressed ? ZColors.canvas : ZColors.surface,
          borderRadius: BorderRadius.circular(ZRadii.card),
          border: Border.all(color: ZColors.hairline),
        ),
        child: child,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            ZIcon(icon!, size: 24, color: ZColors.ink),
            const SizedBox(width: ZSpace.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: ZSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Txt(title, variant: TxtVariant.headline),
                    if (upcoming) const Upcoming(),
                  ],
                ),
                if (subtitle != null)
                  Txt(subtitle!, variant: TxtVariant.secondary, maxLines: 2),
                if (detail != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Txt(
                      detail!,
                      variant: TxtVariant.secondary,
                      maxLines: 4,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          ZIcon('chevron-right', size: 20, color: ZColors.ink3),
        ],
      ),
    );
  }
}

/// Legacy delete confirm. New code: `ConfirmCard(destructive: true)`.
class ConfirmDelete extends StatelessWidget {
  const ConfirmDelete({
    super.key,
    required this.name,
    required this.onCancel,
    required this.onDelete,
  });
  final String name;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ConfirmCard(
    destructive: true,
    title: 'kit.delete_x'.tr(namedArgs: {'name': name}),
    message: 'kit.cannot_undo'.tr(),
    actions: [
      ConfirmAction(
        label: 'kit.delete'.tr(),
        variant: ButtonVariant.primary,
        onPressed: onDelete,
      ),
      ConfirmAction(
        label: 'kit.cancel'.tr(),
        variant: ButtonVariant.secondary,
        onPressed: onCancel,
      ),
    ],
  );
}

class FutureDateMessage extends StatelessWidget {
  const FutureDateMessage({
    super.key,
    required this.onKeep,
    required this.onChange,
  });
  final VoidCallback onKeep;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => ZCard(
    tone: CardTone.sunken,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt('kit.future_date'.tr(), variant: TxtVariant.headline),
        const SizedBox(height: ZSpace.sm),
        Row(
          children: [
            Expanded(
              child: BigButton(label: 'kit.keep_it'.tr(), onPressed: onKeep),
            ),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: BigButton(
                label: 'kit.change_date'.tr(),
                variant: BigButtonVariant.outline,
                onPressed: onChange,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
