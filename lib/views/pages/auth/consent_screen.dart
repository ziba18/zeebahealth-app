// Port of rn_legacy/app/(auth)/consent.tsx.
//
// Explicit consent to store health information (UK GDPR Article 9), asked once before anything is
// recorded. Both switches start off, nothing is pre-ticked, and the server will not save a record
// until this has been agreed. Changing `consentVersion` (utils/config.dart) asks everyone again.
//
// THE WORDING ON THIS SCREEN IS VERSIONED (consentVersion). Layout and motion may change; the strings
// (auth.consent_* in assets/locale/en-uk.json) may not.
//
// Layout: what we do with her information scrolls at the top; her decision (the two switches and the
// button) is pinned at the bottom, so it is always visible, however small the phone. Can't be swiped away.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../blocs/consent_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/auth/legal_links.dart';
import '../../components/kit/kit.dart' hide BigButton, SwitchRow;
import '../../components/onboarding/scaffold.dart';

const _points = [
  (icon: ClayIconName.heart, text: 'auth.consent_point_1'),
  (icon: ClayIconName.reach, text: 'auth.consent_point_2'),
  (icon: ClayIconName.lock, text: 'auth.consent_point_3'),
  (icon: ClayIconName.pencil, text: 'auth.consent_point_4'),
];

const _cardShadow = [
  BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0A000000)),
  BoxShadow(offset: Offset(0, 6), blurRadius: 18, color: Color(0x0D000000)),
];

/// One yes/no row: the whole row is the target (56 pt or taller), not only the small switch.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: PressScale(
      haptic: PressHaptic.selection,
      to: 0.985,
      semanticsLabel: label,
      onPressed: () => onChanged(!value),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpace.md,
          vertical: ZSpace.sm,
        ),
        child: Row(
          children: [
            Expanded(child: Txt(label)),
            const SizedBox(width: ZSpace.md),
            // The row handles the tap; the switch only shows the state (so one tap never counts twice).
            IgnorePointer(
              child: ExcludeSemantics(
                child: Toggle(value: value, onChanged: (_) {}, label: label),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<ConsentBloc>(),
    child: const _ConsentView(),
  );
}

class _ConsentView extends StatelessWidget {
  const _ConsentView();

  Future<void> _accept(BuildContext context) async {
    final route = await context.read<ConsentBloc>().accept();
    if (route != null && context.mounted) context.pushNamed(route);
  }

  Future<void> _decline(BuildContext context) async {
    await context.read<ConsentBloc>().decline();
    if (context.mounted) context.pushNamed(RouteNames.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ConsentBloc>();
    final adult = context.select((ConsentBloc b) => b.adult);
    final agree = context.select((ConsentBloc b) => b.agree);
    final saving = context.select((ConsentBloc b) => b.saving);
    final error = context.select((ConsentBloc b) => b.error);
    return WebPageTitle(
      title: 'auth.consent_title'.tr(),
      child: FlowScreen(
        canPop: false,
        contentPadding: const EdgeInsets.only(
          top: ZSpace.md,
          bottom: ZSpace.sm,
        ),
        footer: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: ZColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ZColors.hairline, width: 0.5),
              boxShadow: _cardShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  _SwitchRow(
                    label: 'auth.consent_adult'.tr(),
                    value: adult,
                    onChanged: bloc.setAdult,
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: ZSpace.md),
                    child: SizedBox(
                      height: 0.5,
                      width: double.infinity,
                      child: ColoredBox(color: ZColors.hairline),
                    ),
                  ),
                  _SwitchRow(
                    label: 'auth.consent_agree'.tr(),
                    value: agree,
                    onChanged: bloc.setAgree,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpace.md,
              vertical: ZSpace.xxs,
            ),
            child: Txt('auth.consent_footer'.tr(), variant: TxtVariant.caption),
          ),
          if (error.isNotEmpty) InlineError(message: error.tr()),
          FlowButton(
            label: (saving ? 'auth.saving' : 'auth.agree_continue').tr(),
            loading: saving,
            disabled: !adult || !agree,
            onPressed: () => _accept(context),
          ),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            children: [
              FlowButton(
                label: 'auth.read_privacy'.tr(),
                variant: ButtonVariant.text,
                small: true,
                onPressed: () => openLegal(LegalPage.privacy),
              ),
              FlowButton(
                label: 'auth.not_now_sign_out'.tr(),
                variant: ButtonVariant.text,
                small: true,
                onPressed: () => _decline(context),
              ),
            ],
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Rise(
              child: Padding(
                padding: const EdgeInsets.only(bottom: ZSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt(
                      'auth.consent_title'.tr(),
                      variant: TxtVariant.largeTitle,
                      header: true,
                      style: const TextStyle(
                        fontSize: 32,
                        height: 38 / 32,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: ZSpace.xxs),
                    Txt(
                      'auth.consent_sub'.tr(),
                      color: ZColors.ink2,
                      style: const TextStyle(fontSize: 16, letterSpacing: -0.5),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
              decoration: BoxDecoration(
                color: ZColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: ZColors.hairline, width: 0.5),
                boxShadow: _cardShadow,
              ),
              child: Column(
                children: [
                  for (var i = 0; i < _points.length; i++)
                    Rise(
                      index: i + 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: ZSpace.sm,
                        ),
                        decoration: i > 0
                            ? BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: ZColors.hairline,
                                    width: 0.5,
                                  ),
                                ),
                              )
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClayIcon(_points[i].icon, size: 34),
                            const SizedBox(width: ZSpace.sm),
                            Expanded(
                              child: Txt(
                                _points[i].text.tr(),
                                style: ZFont.regular.copyWith(
                                  fontSize: 16,
                                  height: 21 / 16,
                                  letterSpacing: -0.3,
                                  color: ZColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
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
