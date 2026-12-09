// Port of rn_legacy/app/(auth)/verify-email.tsx.
// Confirms the email on a password account with the six-digit code sent at sign-up. Can't be swiped away.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/verify_email_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../components/auth/auth_screen.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/field.dart';
import '../../components/onboarding/scaffold.dart';
import 'forgot_password_screen.dart' show codeInputStyle;

String _t(String key) => key.isEmpty ? '' : key.tr();

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<VerifyEmailBloc>(),
    child: const _VerifyView(),
  );
}

class _VerifyView extends StatelessWidget {
  const _VerifyView();

  Future<void> _confirm(BuildContext context) async {
    final route = await context.read<VerifyEmailBloc>().confirm();
    if (route != null && context.mounted) context.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VerifyEmailBloc>();
    final email = bloc.email;
    final code = context.select((VerifyEmailBloc b) => b.code);
    final codeError = context.select((VerifyEmailBloc b) => b.codeError);
    final note = context.select((VerifyEmailBloc b) => b.note);
    final error = context.select((VerifyEmailBloc b) => b.error);
    final busy = context.select((VerifyEmailBloc b) => b.busy);
    return AuthScreen(
      back: false,
      canPop: false,
      title: 'auth.verify_title'.tr(),
      subtitle: email != null
          ? 'auth.verify_sent_to'.tr(namedArgs: {'email': email})
          : 'auth.verify_sent'.tr(),
      mood: codeError.isNotEmpty || error.isNotEmpty
          ? WrenMood.thinking
          : code.length == 6
          ? WrenMood.happy
          : WrenMood.idle,
      children: [
        Rise(
          index: 1,
          child: Field(
            label: 'auth.code_label'.tr(),
            value: code,
            onChanged: bloc.setCode,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            placeholder: 'auth.code_placeholder'.tr(),
            maxLength: 6,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _confirm(context),
            error: _t(codeError),
            hint: 'auth.verify_hint'.tr(),
            inputStyle: codeInputStyle,
            textAlign: TextAlign.center,
            minHeight: 68,
          ),
        ),
        Rise(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (note.isNotEmpty) ...[
                  Semantics(
                    liveRegion: true,
                    child: Txt(
                      _t(note),
                      variant: TxtVariant.secondary,
                      color: ZColors.ink,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: ZSpace.xxs),
                ],
                if (error.isNotEmpty) ...[
                  InlineError(message: _t(error)),
                  const SizedBox(height: ZSpace.xxs),
                ],
                FlowButton(
                  label: (busy ? 'auth.checking' : 'auth.confirm_email').tr(),
                  loading: busy,
                  onPressed: () => _confirm(context),
                ),
                const SizedBox(height: ZSpace.xxs),
                FlowButton(
                  label: 'auth.send_new_code'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: bloc.resend,
                ),
                const SizedBox(height: ZSpace.xxs),
                FlowButton(
                  label: 'auth.sign_out'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: () async {
                    await bloc.signOut();
                    if (context.mounted) context.pushNamed(RouteNames.welcome);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
