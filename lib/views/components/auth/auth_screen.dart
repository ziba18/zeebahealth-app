// Port of rn_legacy/components/auth/AuthScreen.tsx.
// The frame for the sign-in family (sign in, sign up with email, check your email, forgot password):
// Back at the top left, a large title with a short reason under it, a small Wren keeping company at the
// right, then the form. The form scrolls as one piece and makes room for the keyboard by itself.
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../kit/kit.dart' hide BigButton;
import '../onboarding/scaffold.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.mood = WrenMood.idle,
    this.back = true,
    this.backLabel,
    this.onBack,
    this.canPop = true,
    required this.children,
  });

  final String title;
  final String? subtitle;

  /// Wren's face: happy when the form is ready to send, thinking when something needs fixing.
  final WrenMood mood;
  final bool back;
  final String? backLabel;
  final VoidCallback? onBack;

  /// False on the email-code step (RN `gestureEnabled: false`).
  final bool canPop;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Small phones: a smaller Wren and less air, so the main button of the sign-in form is on the first screen.
    final short = usableHeight(context) < 700;
    return WebPageTitle(
      title: title,
      child: FlowScreen(
        back: back,
        backLabel: backLabel,
        onBack: onBack,
        canPop: canPop,
        contentPadding: EdgeInsets.only(
          top: back ? ZSpace.xs : ZSpace.xl,
          bottom: ZSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Rise(
              child: Padding(
                padding: EdgeInsets.only(
                  top: short ? 0 : ZSpace.xs,
                  bottom: short ? ZSpace.sm : ZSpace.lg,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Txt(
                            title,
                            variant: TxtVariant.largeTitle,
                            header: true,
                            style: const TextStyle(
                              fontSize: 32,
                              height: 38 / 32,
                              letterSpacing: -0.4,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: ZSpace.xxs),
                            Txt(subtitle!, color: ZColors.ink2),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Wren(mood: mood, size: short ? 62 : 84, decorative: true),
                  ],
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// "or" between the Apple / Google buttons and the email form.
class OrLine extends StatelessWidget {
  const OrLine({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: ZSpace.md),
      child: Row(
        children: [
          const Expanded(
            child: SizedBox(
              height: 0.5,
              child: ColoredBox(color: ZColors.borderStrong),
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          Txt(label, variant: TxtVariant.caption),
          const SizedBox(width: ZSpace.sm),
          const Expanded(
            child: SizedBox(
              height: 0.5,
              child: ColoredBox(color: ZColors.borderStrong),
            ),
          ),
        ],
      ),
    ),
  );
}
