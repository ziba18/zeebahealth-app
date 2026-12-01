// Port of rn_legacy/components/zeeba/kit-parts/FieldLabel.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'txt.dart';

/// THE form-field label (review 1, V5) — one style for every field/question group:
/// label 17/22 600 ink; `optional` renders inline as " · Optional" in 15/400 ink2; `hint` sits below in
/// 15/20 ink2; 12 pt to the control underneath. Leave 32 pt between field groups.
/// Not for in-card row labels (NotedRow uses caption) or scale captions.
///
/// RN `nativeID` (accessibilityLabelledBy) has no Flutter equivalent: give the control its own Semantics label.
class FieldLabel extends StatelessWidget {
  const FieldLabel({
    super.key,
    required this.label,
    this.optional = false,
    this.hint,
    this.margin,
  });

  final String label;
  final bool optional;
  final String? hint;

  /// Replaces the default 12 pt gap under the label (RN `style`).
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? const EdgeInsets.only(bottom: ZSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt.rich(
            TextSpan(
              children: [
                TextSpan(text: label),
                if (optional)
                  TextSpan(
                    text: 'kit.optional'.tr(),
                    style: ZType.secondary.copyWith(color: ZColors.ink2),
                  ),
              ],
            ),
            variant: TxtVariant.fieldLabel,
          ),
          if (hint != null) ...[
            const SizedBox(height: ZSpace.xxs),
            Txt(hint!, variant: TxtVariant.secondary),
          ],
        ],
      ),
    );
  }
}
