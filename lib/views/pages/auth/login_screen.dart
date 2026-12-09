// Port of rn_legacy/app/(auth)/login.tsx.
// Sign in: the same family as sign-up. Apple and Google sit above the email form, so people who signed
// up with them never scroll (Apple HIG); then email and password, with "Forgot your password?" beside it.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/login_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/auth_screen.dart';
import '../../components/auth/social_auth_buttons.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/field.dart';
import '../../components/onboarding/scaffold.dart';

String _t(String key) => key.isEmpty ? '' : key.tr();

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<LoginBloc>(),
    child: const _LoginView(),
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final route = await context.read<LoginBloc>().submit();
    if (route != null && mounted) context.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LoginBloc>();
    final hasError = context.select((LoginBloc b) => b.hasError);
    final ready = context.select((LoginBloc b) => b.ready);
    final email = context.select((LoginBloc b) => b.email);
    final password = context.select((LoginBloc b) => b.password);
    final emailError = context.select((LoginBloc b) => b.emailError);
    final passwordError = context.select((LoginBloc b) => b.passwordError);
    final error = context.select((LoginBloc b) => b.error);
    final loading = context.select((LoginBloc b) => b.loading);
    return AuthScreen(
      title: 'auth.login_title'.tr(),
      subtitle: 'auth.login_subtitle'.tr(),
      mood: hasError
          ? WrenMood.thinking
          : ready
          ? WrenMood.happy
          : WrenMood.wave,
      children: [
        Rise(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SocialAuthButtons(mode: SocialAuthMode.signin),
              OrLine(label: 'auth.or_use_email'.tr()),
            ],
          ),
        ),
        Rise(
          index: 2,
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
              const SizedBox(height: ZSpace.md),
              Field(
                label: 'auth.password'.tr(),
                secret: true,
                value: password,
                onChanged: bloc.setPassword,
                focusNode: _passwordFocus,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _login(),
                error: _t(passwordError),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZSpace.xxs),
                child: FlowButton(
                  label: 'auth.forgot_link'.tr(),
                  variant: ButtonVariant.text,
                  alignStart: true,
                  onPressed: () => context.pushNamed(RouteNames.forgotPassword),
                ),
              ),
            ],
          ),
        ),
        Rise(
          index: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error.isNotEmpty) ...[
                  InlineError(message: _t(error)),
                  const SizedBox(height: ZSpace.xs),
                ],
                FlowButton(
                  label: (loading ? 'auth.signing_in' : 'auth.sign_in').tr(),
                  loading: loading,
                  onPressed: _login,
                ),
                const SizedBox(height: ZSpace.xs),
                FlowButton(
                  label: 'auth.new_here'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: () => context.pushNamed(RouteNames.register),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
