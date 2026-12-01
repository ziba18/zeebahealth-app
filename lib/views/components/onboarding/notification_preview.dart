// Port of rn_legacy/components/zeeba/onboarding/NotificationPreview.tsx.
// A picture of the daily reminder as it will arrive on her lock screen, so the permission question that
// follows makes sense. The words are the real ones the app schedules (utils/platform/notifications.dart, which
// keeps them in Dart with a straight apostrophe, as RN's lib/notifications.ts did): keep them the same.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart' hide BigButton;

class NotificationPreview extends StatelessWidget {
  const NotificationPreview({super.key, this.when});

  /// "9:00 am", or null for "now".
  final String? when;

  @override
  Widget build(BuildContext context) {
    final title = 'onboarding.preview_title'.tr();
    final body = 'onboarding.preview_body'.tr();
    return Semantics(
      image: true,
      label: 'onboarding.preview_a11y'.tr(
        namedArgs: {'title': title, 'body': body},
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          ZSpace.sm,
          ZSpace.sm,
          ZSpace.md,
          ZSpace.sm,
        ),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ZColors.hairline, width: 0.5),
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 2),
              blurRadius: 6,
              color: Color(0x0F000000),
            ),
            BoxShadow(
              offset: Offset(0, 14),
              blurRadius: 34,
              color: Color(0x1F000000),
            ),
          ],
        ),
        child: Row(
          children: [
            // The app icon: Wren on bone, in both appearances (an icon does not change with the theme).
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFFBF0EC),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Wren(size: 34, animated: false, decorative: true),
            ),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Txt(
                          title,
                          maxLines: 1,
                          style: ZFont.semibold.copyWith(
                            fontSize: 15,
                            height: 20 / 15,
                            color: ZColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: ZSpace.xs),
                      Txt(
                        when ?? 'onboarding.now'.tr(),
                        style: ZFont.regular.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          color: ZColors.ink2,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Txt(
                    body,
                    style: ZFont.regular.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      color: ZColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
