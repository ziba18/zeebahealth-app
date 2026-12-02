// Profile → Zeeba Health Plus: the paid plan (state in blocs/subscription_bloc.dart). Only reachable when the
// build sells it (SUBSCRIPTIONS_ENABLED=1 and a store key).
//
// Apple guideline 3.1.2 / Schedule 2 §3.8(b) (policy.md §5): before the buy button she sees the title, the
// length and price of each period, what is included, that it renews, any trial and what follows it, and
// working links to the terms and the privacy policy; and there is a Restore purchases button.
// The title, the description of what is included and the price all come from the store listing, so the app
// makes no price or feature claim of its own: write those in App Store Connect / Play Console.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../blocs/subscription_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/platform/purchases.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';

bool get _android => defaultTargetPlatform == TargetPlatform.android;

Future<void> _open(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// (3, 'month') → "3 months".
String _length((int, String) p) => 'plus.length'.tr(
  namedArgs: {
    'count': '${p.$1}',
    'units': (p.$1 == 1 ? 'plus.unit_${p.$2}' : 'plus.units_${p.$2}').tr(),
  },
);

/// "£4.99 a month" · "£12.99 every 3 months" · "£49.99, paid once".
String planPriceLine(PlanOption o) {
  final p = o.period;
  if (p == null) return 'plus.price_once'.tr(namedArgs: {'price': o.price});
  if (p.$1 == 1) {
    return 'plus.price_one'.tr(
      namedArgs: {'price': o.price, 'unit': 'plus.unit_${p.$2}'.tr()},
    );
  }
  return 'plus.price_many'.tr(
    namedArgs: {
      'price': o.price,
      'count': '${p.$1}',
      'units': 'plus.units_${p.$2}'.tr(),
    },
  );
}

/// "Free for 7 days, then £4.99 a month." or null when the store has no introductory offer.
String? planIntroLine(PlanOption o) {
  final length = o.introPeriod, price = o.introPrice;
  if (length == null || price == null) return null;
  final args = {'length': _length(length), 'then': planPriceLine(o)};
  return o.introIsFree
      ? 'plus.intro_free'.tr(namedArgs: args)
      : 'plus.intro_paid'.tr(namedArgs: {...args, 'price': price});
}

class PlusScreen extends StatefulWidget {
  const PlusScreen({super.key});

  @override
  State<PlusScreen> createState() => _PlusScreenState();
}

class _PlusScreenState extends State<PlusScreen> {
  /// RevenueCat's paywall could not be shown: list the plans here instead (the same products and prices).
  bool _listHere = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<SubscriptionBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) => bloc.refreshPlan());
  }

  /// The purchase screen is RevenueCat's paywall (designed in its dashboard).
  Future<void> _seePlans() async {
    final bloc = context.read<SubscriptionBloc>();
    final outcome = await bloc.openPaywall();
    if (!mounted) return;
    if (outcome == null) {
      setState(() => _listHere = true);
      unawaited(bloc.loadOptions());
      return;
    }
    _say(outcome);
  }

  /// Cancel or change the plan: RevenueCat's Customer Center, or the store's own page when that cannot open.
  Future<void> _manage() async {
    final bloc = context.read<SubscriptionBloc>();
    if (!await bloc.openCustomerCenter()) await _open(bloc.manageUrl);
  }

  void _say(PlusOutcome outcome, {bool restoring = false}) {
    final key = switch (outcome) {
      PlusOutcome.active => 'plus.done',
      PlusOutcome.notConfirmed => 'plus.not_confirmed',
      PlusOutcome.nothingToRestore => 'plus.nothing_to_restore',
      PlusOutcome.failed => restoring ? 'plus.restore_failed' : 'plus.failed',
      PlusOutcome.cancelled => null,
    };
    if (key != null) showToast(key.tr());
  }

  Future<void> _buy(PlanOption option) async =>
      _say(await context.read<SubscriptionBloc>().buy(option));

  Future<void> _restore() async =>
      _say(await context.read<SubscriptionBloc>().restore(), restoring: true);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SubscriptionBloc>();
    final isPlus = context.select((SubscriptionBloc b) => b.isPlus);
    final expiresAt = context.select((SubscriptionBloc b) => b.expiresAt);
    final options = context.select((SubscriptionBloc b) => b.options);
    final loading = context.select((SubscriptionBloc b) => b.loadingOptions);
    final failed = context.select((SubscriptionBloc b) => b.optionsFailed);
    final busy = context.select((SubscriptionBloc b) => b.busy);
    final anyTrial = options.any((o) => o.introIsFree);

    return ScreenLarge(
      grouped: true,
      title: 'plus.title'.tr(),
      back: ScreenBack('profile.title'.tr()),
      children: [
        if (isPlus) ...[
          Group(
            children: [
              Padding(
                padding: const EdgeInsets.all(ZSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt('plus.current'.tr(), variant: TxtVariant.headline),
                    const SizedBox(height: ZSpace.xs),
                    Txt(
                      expiresAt == null
                          ? 'plus.current_no_end'.tr()
                          : 'plus.current_until'.tr(
                              namedArgs: {
                                'date': DateFormat('d MMMM y')
                                    .format(expiresAt),
                              },
                            ),
                      variant: TxtVariant.secondary,
                    ),
                  ],
                ),
              ),
              GroupRow(
                icon: 'external-link',
                label: 'plus.manage'.tr(),
                chevron: false,
                onPressed: _manage,
              ),
            ],
          ),
        ] else if (!_listHere) ...[
          Txt('plus.intro'.tr(), variant: TxtVariant.secondary),
          const SizedBox(height: ZSpace.lg),
          Button(
            label: 'plus.see_plans'.tr(),
            loading: busy == 'paywall',
            disabled: busy != null && busy != 'paywall',
            onPressed: _seePlans,
          ),
        ] else ...[
          if (loading && options.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZSpace.xl),
              child: Txt(
                'plus.loading'.tr(),
                variant: TxtVariant.secondary,
                textAlign: TextAlign.center,
              ),
            )
          else if (failed && options.isEmpty)
            InlineError(
              message: 'plus.load_failed'.tr(),
              onRetry: bloc.loadOptions,
            )
          else if (options.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZSpace.xl),
              child: Txt(
                'plus.none'.tr(),
                variant: TxtVariant.secondary,
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: ZSpace.md),
              _OptionCard(
                option: options[i],
                busy: busy == options[i].id,
                disabled: busy != null,
                onBuy: () => _buy(options[i]),
              ),
            ],
            GroupFooter(
              (_android ? 'plus.renews_android' : 'plus.renews_ios').tr(),
              top: ZSpace.md,
            ),
            if (anyTrial) GroupFooter('plus.trial_note'.tr(), top: ZSpace.xs),
          ],
        ],
        const SizedBox(height: ZSpace.xl),
        Group(
          children: [
            GroupRow(
              icon: 'refresh',
              label: 'plus.restore'.tr(),
              chevron: false,
              onPressed: busy == null ? _restore : () {},
            ),
            GroupRow(
              icon: 'file-text',
              label: 'profile.terms'.tr(),
              onPressed: () => _open(LegalUrls.terms),
            ),
            GroupRow(
              icon: 'file-text',
              label: 'profile.privacy_policy'.tr(),
              onPressed: () => _open(LegalUrls.privacy),
            ),
          ],
        ),
      ],
    );
  }
}

/// One thing to buy: the store's title and description, the price for each period, any introductory offer,
/// then the button.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.busy,
    required this.disabled,
    required this.onBuy,
  });
  final PlanOption option;
  final bool busy;
  final bool disabled;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final price = planPriceLine(option);
    final intro = planIntroLine(option);
    return Group(
      children: [
        Padding(
          padding: const EdgeInsets.all(ZSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt(
                option.title.isEmpty ? 'plus.title'.tr() : option.title,
                variant: TxtVariant.headline,
              ),
              if (option.description.isNotEmpty) ...[
                const SizedBox(height: ZSpace.xs),
                Txt(option.description, variant: TxtVariant.secondary),
              ],
              const SizedBox(height: ZSpace.sm),
              Txt(price, variant: TxtVariant.title),
              if (intro != null) ...[
                const SizedBox(height: ZSpace.xxs),
                Txt(intro, variant: TxtVariant.secondary),
              ],
              const SizedBox(height: ZSpace.md),
              Button(
                label: (option.renews ? 'plus.subscribe' : 'plus.buy').tr(),
                semanticsLabel: 'plus.subscribe_a11y'.tr(
                  namedArgs: {
                    'title': option.title.isEmpty
                        ? 'plus.title'.tr()
                        : option.title,
                    'price': price,
                  },
                ),
                loading: busy,
                disabled: disabled && !busy,
                onPressed: onBuy,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
