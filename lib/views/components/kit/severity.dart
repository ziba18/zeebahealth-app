// Port of rn_legacy/components/zeeba/kit-parts/severity.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'pain_slider.dart';
import 'txt.dart';

/// 0–10 "how strong" answer (Usually / At worst). Since 10 Nov 2026 it is the PainSlider (snaps to whole
/// numbers, nothing pre-selected, Clear to un-answer), so every 0–10 in the app works the same way. Since
/// 18 Dec 2026 it also looks the same as the log pages': the pill with a dot at each number and a white knob,
/// copied from Juno's "How bad is it?" (see the note at the top of log/log_sheet.dart).
class SeverityRow extends StatelessWidget {
  const SeverityRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.showLabel = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  /// Group name: shown as a FieldLabel above the slider and read by screen readers.
  final String? label;

  /// One line under the label saying what the number means.
  final String? hint;

  /// Set false to keep `label` for screen readers only.
  final bool showLabel;

  @override
  Widget build(BuildContext context) => PainSlider(
    value: value,
    onChanged: onChanged,
    label: label,
    hint: hint,
    showLabel: showLabel,
    clearable: true,
    readout: true,
    look: PainSliderLook.dots,
  );
}

/// Display-only severity: ramp colour + the digit (the colour is never shown without the number).
class SeverityTag extends StatelessWidget {
  const SeverityTag({super.key, required this.value, this.suffix});

  final int value;

  /// e.g. "/10" or "/10 at worst" — the words sit inside the pill (N7).
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final c = severityColor(value);
    final rest = (suffix ?? '').replaceAll('/10', '');
    return Semantics(
      label: 'kit.out_of_10'.tr(namedArgs: {'n': '$value'}) + rest,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 28),
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: Center(
          widthFactor: 1,
          child: Txt(
            '$value${suffix ?? ''}',
            maxScale: 1.4,
            style: ZFont.rounded.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              height: 20 / 15,
              color: c.fg,
            ),
          ),
        ),
      ),
    );
  }
}
