// Port of rn_legacy/app/(auth)/forgot-password.tsx.
// Two steps: ask for a code by email, then enter the code with a new password. The server answers the first
// step the same way whether or not the address has an account. If email isn't set up on the server (503) the
// screen falls back to the support address.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../blocs/forgot_password_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../components/auth/auth_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/field.dart';
import '../../components/onboarding/scaffold.dart';

String _t(String key) => key.isEmpty ? '' : key.tr();

/// The six-digit code: big, spaced, centred, tabular figures.
final codeInputStyle = ZFont.rounded.copyWith(
  fontSize: 30,
  letterSpacing: 10,
  fontFeatures: const [FontFeature.tabularFigures()],
);

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<ForgotPasswordBloc>(),
    child: const _ForgotView(),
  );
}

class _ForgotView extends StatelessWidget {
  const _ForgotView();

  @override
  Widget build(BuildContext context) =>
      switch (context.select((ForgotPasswordBloc b) => b.step)) {
        ForgotStep.unavailable => const _Unavailable(),
        ForgotStep.code => const _CodeStep(),
        ForgotStep.email => const _EmailStep(),
      };
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) => AuthScreen(
    title: 'auth.forgot_title'.tr(),
    backLabel: 'auth.sign_in_label'.tr(),
    mood: WrenMood.thinking,
    children: [
      Rise(
        index: 1,
        child: Container(
          padding: const EdgeInsets.all(ZSpace.lg),
          decoration: BoxDecoration(
            color: ZColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: ZColors.hairline, width: 0.5),
            boxShadow: const [
              BoxShadow(
                offset: Offset(0, 1),
                blurRadius: 2,
                color: Color(0x0A000000),
              ),
              BoxShadow(
                offset: Offset(0, 6),
                blurRadius: 18,
                color: Color(0x0D000000),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt('auth.reset_unavailable'.tr()),
              const SizedBox(height: ZSpace.sm),
              const SelectionArea(
                child: Txt(supportEmail, variant: TxtVariant.headline),
              ),
            ],
          ),
        ),
      ),
      Rise(
        index: 2,
        child: Padding(
          padding: const EdgeInsets.only(top: ZSpace.xl),
          child: FlowButton(
            label: 'auth.email_support'.tr(),
            icon: 'send',
            onPressed: () async {
              try {
                await launchUrl(
                  Uri.parse(
                    'mailto:$supportEmail?subject=${Uri.encodeComponent('auth.support_subject'.tr())}',
                  ),
                );
              } catch (_) {}
            },
          ),
        ),
      ),
    ],
  );
}

class _CodeStep extends StatelessWidget {
  const _CodeStep();

  Future<void> _finish(BuildContext context) async {
    final route = await context.read<ForgotPasswordBloc>().finish();
    if (route != null && context.mounted) context.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ForgotPasswordBloc>();
    final email = context.select((ForgotPasswordBloc b) => b.email);
    final code = context.select((ForgotPasswordBloc b) => b.code);
    final password = context.select((ForgotPasswordBloc b) => b.password);
    final hasError = context.select((ForgotPasswordBloc b) => b.hasError);
    final ready = context.select((ForgotPasswordBloc b) => b.codeReady);
    final codeError = context.select((ForgotPasswordBloc b) => b.codeError);
    final passwordError = context.select(
      (ForgotPasswordBloc b) => b.passwordError,
    );
    final passwordDetail = context.select(
      (ForgotPasswordBloc b) => b.passwordDetail,
    );
    final error = context.select((ForgotPasswordBloc b) => b.error);
    final busy = context.select((ForgotPasswordBloc b) => b.busy);
    return AuthScreen(
      title: 'auth.new_password_title'.tr(),
      subtitle: 'auth.code_sent_to'.tr(namedArgs: {'email': email}),
      mood: hasError
          ? WrenMood.thinking
          : ready
          ? WrenMood.happy
          : WrenMood.idle,
      onBack: bloc.backToEmail,
      children: [
        Rise(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Field(
                label: 'auth.code_label'.tr(),
                value: code,
                onChanged: bloc.setCode,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                placeholder: 'auth.code_placeholder'.tr(),
                maxLength: 6,
                error: _t(codeError),
                inputStyle: codeInputStyle,
                textAlign: TextAlign.center,
                minHeight: 68,
              ),
              const SizedBox(height: ZSpace.lg),
              Field(
                label: 'auth.new_password'.tr(),
                hint: 'auth.password_hint'.tr(),
                secret: true,
                value: password,
                onChanged: bloc.setPassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _finish(context),
                error: passwordDetail.isNotEmpty
                    ? passwordDetail
                    : _t(passwordError),
              ),
            ],
          ),
        ),
        Rise(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.sm, left: ZSpace.xxs),
            child: Txt('auth.code_caption'.tr(), variant: TxtVariant.caption),
          ),
        ),
        Rise(
          index: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error.isNotEmpty) ...[
                  InlineError(message: _t(error)),
                  const SizedBox(height: ZSpace.xxs),
                ],
                FlowButton(
                  label: (busy ? 'auth.saving' : 'auth.save_and_sign_in').tr(),
                  loading: busy,
                  onPressed: () => _finish(context),
                ),
                const SizedBox(height: ZSpace.xxs),
                FlowButton(
                  label: 'auth.send_new_code'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: bloc.requestCode,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmailStep extends StatelessWidget {
  const _EmailStep();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ForgotPasswordBloc>();
    final email = context.select((ForgotPasswordBloc b) => b.email);
    final hasError = context.select((ForgotPasswordBloc b) => b.hasError);
    final ready = context.select((ForgotPasswordBloc b) => b.emailReady);
    final emailError = context.select((ForgotPasswordBloc b) => b.emailError);
    final error = context.select((ForgotPasswordBloc b) => b.error);
    final busy = context.select((ForgotPasswordBloc b) => b.busy);
    return AuthScreen(
      title: 'auth.forgot_title'.tr(),
      subtitle: 'auth.forgot_subtitle'.tr(),
      backLabel: 'auth.sign_in_label'.tr(),
      mood: hasError
          ? WrenMood.thinking
          : ready
          ? WrenMood.happy
          : WrenMood.idle,
      children: [
        Rise(
          index: 1,
          child: Field(
            label: 'auth.email'.tr(),
            value: email,
            onChanged: bloc.setEmail,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            placeholder: 'auth.email_placeholder'.tr(),
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => bloc.requestCode(),
            error: _t(emailError),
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
                  const SizedBox(height: ZSpace.xxs),
                ],
                FlowButton(
                  label: (busy ? 'auth.sending' : 'auth.email_me_code').tr(),
                  loading: busy,
                  onPressed: bloc.requestCode,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
