// App-wide (singleton in the locator). The paid plan, Zeeba Health Plus.
//
// One rule, the same as the server's (backend/app/services/billing.py): the phone is never believed about what
// was bought. `plan` only ever holds what GET /billing/me or POST /billing/refresh answered. The store SDK
// (utils/platform/purchases.dart) is used to show prices and to open the store's purchase sheet, nothing more.
// Never add a field here that the app can set to unlock something.
//
// Does nothing at all unless the build has SUBSCRIPTIONS_ENABLED=1 and a store key (`available`).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/purchases.dart';
import 'user_bloc.dart';

const freePlan = 'free';

/// How a purchase or a restore ended, for the view to put into words.
enum PlusOutcome {
  /// The server confirms the plan is active.
  active,

  /// She closed the store's sheet. Say nothing.
  cancelled,

  /// The store took the purchase but our server could not confirm it yet (it will, on the next check).
  notConfirmed,

  /// Restore found nothing for this Apple ID / Google account.
  nothingToRestore,

  /// The store or the connection failed; nothing was bought.
  failed,
}

class SubscriptionBloc extends BaseBloc {
  SubscriptionBloc(super.dataManager, this._user, this._store) {
    _user.addListener(_onUser);
    _onUser();
  }

  final UserBloc _user;
  final PurchasesPlatform _store;

  /// False = this build does not sell anything: show no plan row, no purchase screen.
  bool get available => _store.available;

  /// The plan the server says is in force ('free' or the entitlement name, e.g. 'plus').
  String plan = freePlan;

  /// When the current paid period ends; null for the free plan or a purchase that never expires.
  DateTime? expiresAt;
  bool get isPlus => plan != freePlan;

  /// What the store offers; empty until [loadOptions] has run.
  List<PlanOption> options = const [];
  bool loadingOptions = false;
  bool optionsFailed = false;

  /// The product id being bought, or 'restore', while the store sheet or the check is open.
  String? busy;

  String? _userId;

  void _onUser() {
    final id = _user.session == null ? null : _user.user?.id;
    if (id == _userId) return;
    _userId = id;
    plan = freePlan;
    expiresAt = null;
    options = const [];
    optionsFailed = false;
    busy = null;
    notify();
    if (!available) return;
    if (id == null) {
      unawaited(_store.signOut());
    } else {
      unawaited(_start(id));
    }
  }

  Future<void> _start(String id) async {
    try {
      await _store.signIn(id);
    } catch (_) {}
    await refreshPlan();
  }

  void _apply(dynamic json, String forUser) {
    if (json is! Map || _userId != forUser) return;
    // The server only asks RevenueCat when its own two keys are set; without them every purchase ends as
    // "couldn't confirm it yet". Say so in the run console, where the person setting this up will look.
    if (kDebugMode && json['billing_enabled'] == false) {
      debugPrint(
        'Billing: the server has billing switched off (REVENUECAT_API_KEY / REVENUECAT_WEBHOOK_SECRET '
        'are not set there), so no purchase can be confirmed.',
      );
    }
    final p = json['plan'];
    plan = p is String && p.isNotEmpty ? p : freePlan;
    final e = json['expires_at'];
    expiresAt = e is String ? DateTime.tryParse(e)?.toLocal() : null;
    notify();
  }

  /// Reads the plan from our own table (cheap; the server applies the clock). Keeps the last answer on failure.
  Future<void> refreshPlan() async {
    final id = _userId;
    if (!available || id == null) return;
    try {
      _apply(await run(dataManager.get('/billing/me')), id);
    } catch (_) {}
  }

  /// Has the server ask the payment service again (after a purchase or a restore). True when it answered.
  Future<bool> _confirm() async {
    final id = _userId;
    if (id == null) return false;
    try {
      _apply(await run(dataManager.post('/billing/refresh')), id);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadOptions() async {
    final id = _userId;
    if (!available || id == null || loadingOptions) return;
    loadingOptions = true;
    optionsFailed = false;
    notify();
    try {
      await _store.signIn(id);
      final found = await run(_store.options());
      if (found != null && _userId == id) options = found;
    } catch (_) {
      optionsFailed = true;
    } finally {
      loadingOptions = false;
      notify();
    }
  }

  Future<PlusOutcome> buy(PlanOption option) async {
    if (!available || busy != null || _userId == null) {
      return PlusOutcome.cancelled;
    }
    busy = option.id;
    notify();
    try {
      final bool bought;
      try {
        bought = await _store.buy(option);
      } catch (_) {
        return PlusOutcome.failed;
      }
      if (!bought) return PlusOutcome.cancelled;
      await _confirm();
      return isPlus ? PlusOutcome.active : PlusOutcome.notConfirmed;
    } finally {
      busy = null;
      notify();
    }
  }

  /// Opens RevenueCat's paywall. Like [buy], what she bought only counts once the server confirms it.
  /// Returns null when the paywall could not be shown, so the view can fall back to the built-in list.
  Future<PlusOutcome?> openPaywall() async {
    final id = _userId;
    if (!available || busy != null || id == null) return PlusOutcome.cancelled;
    busy = 'paywall';
    notify();
    try {
      final bool bought;
      try {
        await _store.signIn(id);
        bought = await _store.showPaywall();
      } catch (_) {
        return null;
      }
      if (!bought) return PlusOutcome.cancelled;
      await _confirm();
      return isPlus ? PlusOutcome.active : PlusOutcome.notConfirmed;
    } finally {
      busy = null;
      notify();
    }
  }

  /// Opens RevenueCat's Customer Center, then re-reads the plan (she may have cancelled or changed it there).
  /// False when it could not be shown: the view opens [manageUrl] instead.
  Future<bool> openCustomerCenter() async {
    final id = _userId;
    if (!available || id == null) return false;
    try {
      await _store.signIn(id);
      await _store.showCustomerCenter();
    } catch (_) {
      return false;
    }
    await _confirm();
    return true;
  }

  Future<PlusOutcome> restore() async {
    if (!available || busy != null || _userId == null) {
      return PlusOutcome.cancelled;
    }
    busy = 'restore';
    notify();
    try {
      try {
        await _store.restore();
      } catch (_) {
        return PlusOutcome.failed;
      }
      if (!await _confirm()) return PlusOutcome.failed;
      return isPlus ? PlusOutcome.active : PlusOutcome.nothingToRestore;
    } finally {
      busy = null;
      notify();
    }
  }

  /// Where she cancels or changes the subscription (the store's own page).
  String get manageUrl => _store.manageUrl;

  @override
  void dispose() {
    _user.removeListener(_onUser);
    super.dispose();
  }
}
