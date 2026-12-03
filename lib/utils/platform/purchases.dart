// The paid plan's store side: RevenueCat's SDK in front of Apple / Google in-app purchase, behind one small
// class so SubscriptionBloc never calls the plugin directly and tests can swap in a fake.
//
// What this is NOT: the source of truth for the plan. The phone is never believed about what was bought; after
// a purchase or a restore the bloc asks our server (POST /billing/refresh), which asks RevenueCat itself.
//
// Privacy (policy.md §5): RevenueCat is signed in to with our random account id only. Never call
// Purchases.setEmail / setDisplayName / setAttributes, and never send anything she has recorded.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../config.dart';

/// One thing she can buy, as the store describes it. The words and the price come from the store listing
/// (App Store Connect / Play Console), already in her currency, so the app never states a price of its own.
class PlanOption {
  const PlanOption({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.period,
    this.introPrice,
    this.introPeriod,
    this.introIsFree = false,
    this.handle,
  });

  /// The store's product id (e.g. `plus_monthly`).
  final String id;
  final String title;
  final String description;

  /// Localised price for one period, tax included, e.g. "£4.99".
  final String price;

  /// How long one period is: (count, unit) where unit is 'day' | 'week' | 'month' | 'year'. Null for a
  /// one-off purchase that does not renew.
  final (int, String)? period;

  /// An introductory offer, when the store has one for this product: its price ("£0.00" for a free trial) and
  /// how long it lasts in total.
  final String? introPrice;
  final (int, String)? introPeriod;
  final bool introIsFree;

  /// The plugin's own object for this option (a RevenueCat `Package`); opaque to everything but this file.
  final Object? handle;

  bool get renews => period != null;
}

/// 'P1M' → (1, 'month'). Only the single-unit forms the stores use for subscription periods.
(int, String)? parseIsoPeriod(String? iso) {
  if (iso == null) return null;
  final m = RegExp(r'^P(\d+)([DWMY])$').firstMatch(iso.trim().toUpperCase());
  if (m == null) return null;
  final n = int.parse(m.group(1)!);
  if (n < 1) return null;
  return (
    n,
    const {'D': 'day', 'W': 'week', 'M': 'month', 'Y': 'year'}[m.group(2)]!,
  );
}

class PurchasesPlatform {
  PurchasesPlatform();

  String get _apiKey {
    final own = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => Config.revenueCatIosKey,
      TargetPlatform.android => Config.revenueCatAndroidKey,
      _ => null,
    };
    if (own == null) return ''; // not a phone
    final key = own.isNotEmpty ? own : Config.revenueCatKey;
    // The Test Store sells pretend products: never in a build that real people install.
    if (kReleaseMode && key.startsWith('test_')) return '';
    return key;
  }

  /// True when this build can sell the plan: the switch is on, this is a phone, and its store key is set.
  bool get available => subscriptionsEnabled && !kIsWeb && _apiKey.isNotEmpty;

  bool _configured = false;
  String? _signedInAs;

  /// Sign-in and sign-out run one after the other, never side by side: the bloc starts the SDK when the
  /// account is known and again when the purchase screen opens, and two `configure` calls at once (or a
  /// `logOut` landing in the middle of one) leave the SDK on the wrong account or not started.
  Future<void> _queue = Future<void>.value();

  Future<void> _inTurn(Future<void> Function() step) {
    final next = _queue.then((_) => step());
    _queue = next.catchError((_) {});
    return next;
  }

  /// Start the SDK for this account (our random user id, nothing else). Safe to call again.
  /// Throws when the SDK could not be started (wrong key, no connection): the caller decides what to show.
  Future<void> signIn(String userId) {
    if (!available) return Future<void>.value();
    return _inTurn(() async {
      if (_signedInAs == userId) return;
      try {
        if (!_configured) {
          // Debug builds only: the SDK's own account of what it is doing, in the run console.
          if (kDebugMode) await Purchases.setLogLevel(LogLevel.debug);
          await Purchases.configure(
            PurchasesConfiguration(_apiKey)..appUserID = userId,
          );
          _configured = true;
        } else {
          await Purchases.logIn(userId);
        }
        _signedInAs = userId;
      } catch (e) {
        if (kDebugMode) debugPrint('RevenueCat: could not start: $e');
        rethrow;
      }
    });
  }

  /// Forget the account on this phone (sign-out, account deletion).
  Future<void> signOut() => _inTurn(() async {
    if (!_configured || _signedInAs == null) return;
    _signedInAs = null;
    try {
      await Purchases.logOut();
    } catch (e) {
      if (kDebugMode) debugPrint('RevenueCat: could not sign out: $e');
    }
  });

  /// What the store is offering now (RevenueCat's current offering). Empty when nothing is set up.
  Future<List<PlanOption>> options() async {
    if (_signedInAs == null) return const [];
    final current = (await Purchases.getOfferings()).current;
    if (current == null) return const [];
    return [for (final package in current.availablePackages) _option(package)];
  }

  PlanOption _option(Package package) {
    final p = package.storeProduct;
    final intro = p.introductoryPrice;
    (int, String)? introPeriod;
    if (intro != null) {
      final unit = switch (intro.periodUnit) {
        PeriodUnit.day => 'day',
        PeriodUnit.week => 'week',
        PeriodUnit.month => 'month',
        PeriodUnit.year => 'year',
        _ => null,
      };
      final count =
          intro.periodNumberOfUnits * (intro.cycles < 1 ? 1 : intro.cycles);
      if (unit != null && count > 0) introPeriod = (count, unit);
    }
    return PlanOption(
      id: p.identifier,
      title: p.title,
      description: p.description,
      price: p.priceString,
      period: parseIsoPeriod(p.subscriptionPeriod),
      // An offer whose length we cannot state is not shown at all (Apple's own sheet still shows it).
      introPrice: introPeriod == null ? null : intro?.priceString,
      introPeriod: introPeriod,
      introIsFree: introPeriod != null && intro?.price == 0,
      handle: package,
    );
  }

  /// Opens the store's own purchase sheet. True when she bought, false when she closed the sheet.
  /// Anything else (no connection, payment declined, purchases not allowed on this phone) throws.
  Future<bool> buy(PlanOption option) async {
    final package = option.handle;
    if (package is! Package) throw StateError('Not a store option');
    try {
      await Purchases.purchase(PurchaseParams.package(package));
      return true;
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      rethrow;
    }
  }

  /// RevenueCat's own paywall for the current offering (designed in its dashboard: Tools → Paywalls; with none
  /// designed it shows a default one). True when she bought or restored, false when she closed it. Throws when
  /// the paywall could not be shown at all, so the caller can fall back to the built-in list.
  Future<bool> showPaywall() async {
    if (_signedInAs == null) throw StateError('Store not started');
    final result = await RevenueCatUI.presentPaywall(displayCloseButton: true);
    return switch (result) {
      PaywallResult.purchased || PaywallResult.restored => true,
      PaywallResult.cancelled => false,
      PaywallResult.notPresented ||
      PaywallResult.error => throw StateError('Paywall not shown'),
    };
  }

  /// RevenueCat's Customer Center: cancel, change plan, ask for a refund, restore. Throws when it cannot be
  /// shown (the caller then opens the store's own subscriptions page).
  Future<void> showCustomerCenter() async {
    if (_signedInAs == null) throw StateError('Store not started');
    await RevenueCatUI.presentCustomerCenter();
  }

  /// Ask the store what this Apple ID / Google account already owns.
  Future<void> restore() async {
    if (_signedInAs == null) return;
    await Purchases.restorePurchases();
  }

  /// Where she cancels or changes a subscription: the store's own page (the app cannot cancel for her).
  String get manageUrl => defaultTargetPlatform == TargetPlatform.android
      ? 'https://play.google.com/store/account/subscriptions'
      : 'https://apps.apple.com/account/subscriptions';
}
