// "How strong" editor — shared by the capture follow-up, the noted card and Timeline's entry detail. Port of
// rn_legacy/components/zeeba/capture/StrengthEditor.tsx. Two SeverityRows (Usually / At worst), nothing
// pre-selected, plus "It varies" / "Not sure" as real answers. Picking a number clears the text answer and vice
// versa.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../blocs/capture_sheet_bloc.dart' show StrengthValue;
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

export '../../../blocs/capture_sheet_bloc.dart'
    show StrengthValue, withStrength;

/// Answer VALUES (saved as `strengthText`), shown as they are.
const _textAnswers = ['It varies', 'Not sure'];

class StrengthEditor extends StatelessWidget {
  const StrengthEditor({
    super.key,
    required this.typical,
    required this.worst,
    required this.strengthText,
    required this.onChanged,
    this.showTextAnswers = true,
  });

  final num? typical;
  final num? worst;
  final String? strengthText;
  final ValueChanged<StrengthValue> onChanged;

  /// Hide the It varies / Not sure chips (the capture follow-up shows its own escape row).
  final bool showTextAnswers;

  @override
  Widget build(BuildContext context) {
    final t = typical;
    final w = worst;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ZSpace.xl,
      children: [
        SeverityRow(
          label: 'capture.usually'.tr(),
          hint: 'capture.usually_hint'.tr(),
          value: t?.round(),
          onChanged: (n) =>
              onChanged((typical: n, worst: w, strengthText: null)),
        ),
        SeverityRow(
          label: 'capture.at_worst'.tr(),
          hint: 'capture.at_worst_hint'.tr(),
          value: w?.round(),
          onChanged: (n) =>
              onChanged((typical: t, worst: n, strengthText: null)),
        ),
        if (showTextAnswers)
          Wrap(
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [
              for (final a in _textAnswers)
                ZChip(
                  label: a,
                  ghost: true,
                  selected: strengthText == a,
                  onPressed: () => onChanged(
                    strengthText == a
                        ? (typical: t, worst: w, strengthText: null)
                        : (typical: null, worst: null, strengthText: a),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
