// Port of rn_legacy/components/auth/LegalLinks.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../kit/kit.dart' hide BigButton;

enum LegalPage { privacy, terms }

/// Opens a public legal page in the browser. Never throws.
Future<void> openLegal(LegalPage page) async {
  try {
    await launchUrl(
      Uri.parse(
        page == LegalPage.privacy ? LegalUrls.privacy : LegalUrls.terms,
      ),
    );
  } catch (_) {}
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: PressScale(
      haptic: PressHaptic.none,
      button: false,
      semanticsLabel: label,
      onPressed: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
        child: Txt(
          label,
          style: ZFont.semibold.copyWith(
            fontSize: 14,
            height: 19 / 14,
            color: ZColors.accent,
          ),
        ),
      ),
    ),
  );
}

/// The sign-up agreement line, with the two pages as real (44 pt) links beneath it.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
        child: Txt(
          'auth.legal_line'.tr(),
          variant: TxtVariant.caption,
          textAlign: TextAlign.center,
        ),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Link(
            label: 'auth.terms'.tr(),
            onPressed: () => openLegal(LegalPage.terms),
          ),
          const SizedBox(width: ZSpace.xs),
          Container(
            width: 3,
            height: 3,
            decoration: const BoxDecoration(
              color: ZColors.ink3,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: ZSpace.xs),
          _Link(
            label: 'auth.privacy'.tr(),
            onPressed: () => openLegal(LegalPage.privacy),
          ),
        ],
      ),
    ],
  );
}
