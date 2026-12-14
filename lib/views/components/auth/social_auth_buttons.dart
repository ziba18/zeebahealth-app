// Port of rn_legacy/components/auth/SocialAuthButtons.tsx.
//
// The sign-in stack, the way mainstream apps show it and per Apple's HIG for Sign in with Apple:
// "Continue with Apple" first and no smaller than the others, black on light backgrounds; then
// "Continue with Google" (white with the full-colour G, per Google's branding rules); then
// "Continue with email". All 56 tall and full width.
//
// Flutter has no native Apple button view, so the Apple-styled button RN drew in Expo Go and the preview is
// used everywhere (same look, same call). The Expo Go note about Google does not apply to Flutter builds.
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use (cupertino_ui is not a direct dependency yet; same widget as the kit uses)
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../blocs/social_auth_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart' hide BigButton;
import '../kit/svg_path.dart';
import 'google_g_logo.dart';

/// Every button in the stack is this tall (Apple: never smaller than the others).
const double _height = 56;

final _appleLogo = parseSvgPath(
  'M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.87-.76-1.47.02-2.83.86-3.59 2.18-1.53 2.66-.39 6.6 1.1 8.75.73 1.05 1.6 2.24 2.73 2.2 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.32-3.52zM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.67-.92 2.66.97.08 1.96-.49 2.56-1.21z',
);
final _envelope = [
  parseSvgPath(
    'M6 5h12a3 3 0 0 1 3 3v8a3 3 0 0 1 -3 3H6a3 3 0 0 1 -3 -3V8a3 3 0 0 1 3 -3z',
  ),
  parseSvgPath('M4 8l8 5.5L20 8'),
];

class _PathPainter extends CustomPainter {
  const _PathPainter(this.paths, this.color, {this.stroke});
  final List<Path> paths;
  final Color color;
  final double? stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    final p = Paint()..color = color;
    if (stroke != null) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke!
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    for (final path in paths) {
      canvas.drawPath(path, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.color != color || old.paths != paths;
}

enum SocialAuthMode { signin, signup }

class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    this.mode = SocialAuthMode.signin,
    this.onEmail,
    this.emailLabel,
    this.plain = false,
  });

  /// One title everywhere, as Apple asks ("pick one and use it consistently"); `mode` no longer changes it.
  final SocialAuthMode mode;

  /// Show "Continue with email" as the last option.
  final VoidCallback? onEmail;
  final String? emailLabel;

  /// The sign-up page's look (MyFitnessPal's): Google first, then Apple, both white with a hairline edge.
  /// Apple allows its white-with-outline button on light backgrounds; the two stay the same size.
  final bool plain;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<SocialAuthBloc>(),
    child: _SocialAuthView(
      onEmail: onEmail,
      emailLabel: emailLabel,
      plain: plain,
    ),
  );
}

class _SocialAuthView extends StatelessWidget {
  const _SocialAuthView({this.onEmail, this.emailLabel, this.plain = false});
  final VoidCallback? onEmail;
  final String? emailLabel;
  final bool plain;

  String _name(SocialProvider p) =>
      (p == SocialProvider.apple ? 'auth.apple' : 'auth.google').tr();

  Future<void> _run(BuildContext context, SocialProvider provider) async {
    Haptics.light();
    final route = await context.read<SocialAuthBloc>().signIn(
      provider,
      previewNote: (p) =>
          'auth.social_preview_note'.tr(namedArgs: {'provider': _name(p)}),
      failed: (p, m) => 'auth.social_failed'.tr(
        namedArgs: {'provider': _name(p), 'message': m},
      ),
    );
    if (route != null && context.mounted) context.pushNamed(route);
  }

  Widget _button({
    required String label,
    required Color bg,
    required Color fg,
    Color? border,
    required Widget icon,
    required VoidCallback onPressed,
    bool disabled = false,
  }) => PressScale(
    haptic: PressHaptic.none,
    disabled: disabled,
    semanticsLabel: label,
    onPressed: onPressed,
    child: Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: ZSpace.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(_height / 2),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: ZSpace.xs + 2),
          Flexible(
            child: Txt(
              label,
              maxLines: 1,
              // Apple's own button sets its title at 43% of the height; the custom ones match it.
              style: ZFont.semibold.copyWith(
                fontSize: 20,
                height: 25 / 20,
                letterSpacing: -0.3,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  static Widget get _loading => SizedBox(
    height: _height,
    child: Center(child: CupertinoActivityIndicator(color: ZColors.ink)),
  );

  @override
  Widget build(BuildContext context) {
    final busy = context.select((SocialAuthBloc b) => b.busy);
    final note = context.select((SocialAuthBloc b) => b.note);
    final error = context.select((SocialAuthBloc b) => b.error);
    final showApple = context.read<SocialAuthBloc>().showApple;
    final apple = 'auth.continue_apple'.tr();
    final google = 'auth.continue_google'.tr();
    final email = emailLabel ?? 'auth.continue_email'.tr();
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    const edge = Color(0xFFDADCE0);
    final appleButton = busy == SocialProvider.apple
        ? _loading
        : _button(
            label: apple,
            bg: plain ? white : black,
            fg: plain ? black : white,
            border: plain ? edge : null,
            disabled: busy != null,
            icon: SizedBox.square(
              dimension: 22,
              child: CustomPaint(
                painter: _PathPainter([_appleLogo], plain ? black : white),
              ),
            ),
            onPressed: () => _run(context, SocialProvider.apple),
          );
    final googleButton = busy == SocialProvider.google
        ? _loading
        // Google's button stays white in both appearances (its branding rules), with a hairline edge.
        : _button(
            label: google,
            bg: white,
            fg: const Color(0xFF1F1F1F),
            border: edge,
            disabled: busy != null,
            icon: const GoogleGLogo(size: 22),
            onPressed: () => _run(context, SocialProvider.google),
          );
    final children = <Widget>[
      if (plain) googleButton,
      if (showApple) appleButton,
      if (!plain) googleButton,
      if (onEmail != null)
        _button(
          label: email,
          bg: ZColors.surface,
          fg: ZColors.ink,
          border: edge,
          icon: SizedBox.square(
            dimension: 22,
            child: CustomPaint(
              painter: _PathPainter(_envelope, ZColors.ink, stroke: 1.9),
            ),
          ),
          onPressed: () {
            Haptics.light();
            onEmail!();
          },
        ),
      if (note.isNotEmpty)
        Semantics(
          liveRegion: true,
          child: Txt(
            note,
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
        ),
      InlineError(message: error),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0 && !(children[i] is InlineError && error.isEmpty))
            const SizedBox(height: ZSpace.sm),
          children[i],
        ],
      ],
    );
  }
}
