// Port of rn_legacy/app/(auth)/register.tsx.
// Create account, the way mainstream apps do it: one line of reason, then Continue with Apple / Google /
// email, equal size, Apple first. Choosing email opens a short form on the same route (email + password;
// Wren asks her name afterwards, so there is less to type here). `?with=email` opens the form directly.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/register_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/auth/auth_screen.dart';
import '../../components/auth/legal_links.dart';
import '../../components/auth/social_auth_buttons.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/field.dart';
import '../../components/onboarding/scaffold.dart';

String _t(String key) => key.isEmpty ? '' : key.tr();

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String? withParam;
    try {
      withParam = GoRouterState.of(context).uri.queryParameters['with'];
    } catch (_) {} // not under a GoRouter (tests that pump the screen alone)
    return ChangeNotifierProvider(
      create: (_) {
        final b = locator<RegisterBloc>();
        if (withParam == 'email') b.step = RegisterStep.email;
        return b;
      },
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatelessWidget {
  const _RegisterView();

  @override
  Widget build(BuildContext context) {
    final step = context.select((RegisterBloc b) => b.step);
    return WebPageTitle(
      title: 'auth.register_page_title'.tr(),
      child: step == RegisterStep.choose ? const _Choose() : const _EmailForm(),
    );
  }
}

class _Choose extends StatelessWidget {
  const _Choose();

  @override
  Widget build(BuildContext context) {
    final height = usableHeight(context);
    final wren = height < 700
        ? 112.0
        : height < 800
        ? 140.0
        : 164.0;
    return FlowScreen(
      glow: GlowStrength.full,
      scroll: false,
      back: true,
      footer: [
        Rise(
          delay: const Duration(milliseconds: 160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SocialAuthButtons(
                mode: SocialAuthMode.signup,
                onEmail: context.read<RegisterBloc>().showEmailForm,
              ),
              const SizedBox(height: ZSpace.xxs),
              FlowButton(
                label: 'auth.have_account'.tr(),
                variant: ButtonVariant.text,
                onPressed: () => context.pushNamed(RouteNames.login),
              ),
              const SizedBox(height: ZSpace.xxs),
              const LegalLinks(),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZSpace.xs),
        child: FillOrScroll(
          // Very short windows: the picture gives way first, so the words always fit.
          builder: (context, height) {
            final fit = (height - 130) / wrenAspect;
            final size = fit < wren ? (fit < 0 ? 0.0 : fit) : wren;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (size >= 48) ...[
                  Pop(
                    child: SizedBox(
                      height: size * wrenAspect,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Halo(size: size * 1.8),
                          Wren(
                            mood: WrenMood.happy,
                            size: size,
                            interactive: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: ZSpace.lg),
                ],
                Rise(
                  delay: const Duration(milliseconds: 80),
                  child: Column(
                    children: [
                      Txt(
                        'auth.register_title'.tr(),
                        header: true,
                        textAlign: TextAlign.center,
                        style: ZFont.bold.copyWith(
                          fontSize: 32,
                          height: 38 / 32,
                          letterSpacing: -0.6,
                          color: ZColors.ink,
                        ),
                      ),
                      const SizedBox(height: ZSpace.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const ClayIcon(ClayIconName.lock, size: 30),
                          const SizedBox(width: ZSpace.xs),
                          Flexible(
                            child: Txt(
                              'auth.register_reason'.tr(),
                              style: ZFont.regular.copyWith(
                                fontSize: 17,
                                height: 22 / 17,
                                letterSpacing: -0.3,
                                color: ZColors.ink2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmailForm extends StatefulWidget {
  const _EmailForm();

  @override
  State<_EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<_EmailForm> {
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final route = await context.read<RegisterBloc>().submit();
    if (route != null && mounted) context.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RegisterBloc>();
    final hasError = context.select((RegisterBloc b) => b.hasError);
    final ready = context.select((RegisterBloc b) => b.ready);
    final email = context.select((RegisterBloc b) => b.email);
    final password = context.select((RegisterBloc b) => b.password);
    final emailError = context.select((RegisterBloc b) => b.emailError);
    final passwordError = context.select((RegisterBloc b) => b.passwordError);
    final error = context.select((RegisterBloc b) => b.error);
    final loading = context.select((RegisterBloc b) => b.loading);
    return AuthScreen(
      title: 'auth.signup_title'.tr(),
      subtitle: 'auth.register_reason'.tr(),
      mood: hasError
          ? WrenMood.thinking
          : ready
          ? WrenMood.happy
          : WrenMood.idle,
      onBack: bloc.backToChoose,
      children: [
        Rise(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Field(
                label: 'auth.email'.tr(),
                value: email,
                onChanged: bloc.setEmail,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                placeholder: 'auth.email_placeholder'.tr(),
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                error: _t(emailError),
              ),
              const SizedBox(height: ZSpace.lg),
              Field(
                label: 'auth.password'.tr(),
                hint: 'auth.password_hint'.tr(),
                secret: true,
                value: password,
                onChanged: bloc.setPassword,
                focusNode: _passwordFocus,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _register(),
                error: _t(passwordError),
              ),
            ],
          ),
        ),
        Rise(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error.isNotEmpty) ...[
                  InlineError(message: _t(error)),
                  const SizedBox(height: ZSpace.xs),
                ],
                FlowButton(
                  label: (loading ? 'auth.creating' : 'auth.create_account')
                      .tr(),
                  loading: loading,
                  onPressed: _register,
                ),
                const SizedBox(height: ZSpace.xs),
                const LegalLinks(),
                const SizedBox(height: ZSpace.xs),
                FlowButton(
                  label: 'auth.have_account'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: () => context.pushNamed(RouteNames.login),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
