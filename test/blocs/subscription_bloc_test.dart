// The paid plan: the phone is never believed. `plan` only changes from what the server answers.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/subscription_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/platform/purchases.dart';

import '../support/fakes.dart';

class FakeStore extends PurchasesPlatform {
  FakeStore({this.on = true});
  bool on;
  String? signedInAs;
  bool signedOut = false;
  bool restored = false;

  /// true = bought, false = she closed the sheet, null = the store failed.
  bool? buyResult = true;

  @override
  bool get available => on;
  @override
  Future<void> signIn(String userId) async => signedInAs = userId;
  @override
  Future<void> signOut() async => signedOut = true;
  @override
  Future<List<PlanOption>> options() async => const [monthly];
  @override
  Future<bool> buy(PlanOption option) async =>
      buyResult ?? (throw StateError('store down'));
  @override
  Future<void> restore() async => restored = true;

  /// true = bought in the paywall, false = closed it, null = the paywall could not be shown.
  bool? paywallResult = true;
  bool centreOpens = true;

  @override
  Future<bool> showPaywall() async =>
      paywallResult ?? (throw StateError('no paywall'));
  @override
  Future<void> showCustomerCenter() async {
    if (!centreOpens) throw StateError('no customer centre');
  }
}

const monthly = PlanOption(
  id: 'plus_monthly',
  title: 'Zeeba Health Plus',
  description: 'From the store listing',
  price: '£4.99',
  period: (1, 'month'),
);

void main() {
  late DataManager dm;
  late UserBloc user;
  late ScriptedAdapter http;

  /// What the server's own table says; a purchase only shows once this changes.
  var serverPlan = 'free';
  var refreshFails = false;

  setUp(() async {
    SharedEnv.init(apiUrl: 'http://test', isPreview: false);
    serverPlan = 'free';
    refreshFails = false;
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    http = ScriptedAdapter((o) {
      if (o.path.endsWith('/billing/refresh') && refreshFails) {
        return const Reply(503, {'detail': 'try again'});
      }
      if (o.path.contains('/billing/')) {
        return Reply(200, {
          'plan': serverPlan,
          'expires_at': serverPlan == 'free'
              ? null
              : '2027-01-01T00:00:00+00:00',
          'billing_enabled': true,
        });
      }
      return const Reply(404);
    });
    dm.api.dio.httpClientAdapter = http;
    user = UserBloc(dm);
  });
  tearDown(disposeTestStorage);

  void signIn() {
    user.session = 't';
    user.setUser(const AuthUser({'id': 'user-1', 'email': 'her@example.com'}));
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 120));

  test('switched off: no store, no server call, no plan', () async {
    final store = FakeStore(on: false);
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    await settle();
    await bloc.loadOptions();
    expect(bloc.available, isFalse);
    expect(store.signedInAs, isNull);
    expect(http.requests, isEmpty);
    expect(await bloc.buy(monthly), PlusOutcome.cancelled);
    expect(bloc.isPlus, isFalse);
  });

  test(
    'signs in to the store with the account id only, and reads the plan',
    () async {
      final store = FakeStore();
      final bloc = SubscriptionBloc(dm, user, store);
      signIn();
      await settle();
      expect(store.signedInAs, 'user-1');
      expect(bloc.plan, 'free');
      await bloc.loadOptions();
      expect(bloc.options.single.id, 'plus_monthly');
    },
  );

  test('a purchase counts only once the server confirms it', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    await settle();

    // The store says bought, the server still says free: not Plus.
    expect(await bloc.buy(monthly), PlusOutcome.notConfirmed);
    expect(bloc.isPlus, isFalse);

    serverPlan = 'plus';
    expect(await bloc.buy(monthly), PlusOutcome.active);
    expect(bloc.isPlus, isTrue);
    expect(bloc.expiresAt, isNotNull);
    expect(bloc.busy, isNull);
  });

  test('closing the sheet or a store failure changes nothing', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    await settle();
    final before = http.requests.length;
    store.buyResult = false;
    expect(await bloc.buy(monthly), PlusOutcome.cancelled);
    store.buyResult = null;
    expect(await bloc.buy(monthly), PlusOutcome.failed);
    expect(http.requests.length, before);
    expect(bloc.isPlus, isFalse);
  });

  test('restore: found, nothing found, and could not check', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    await settle();
    expect(await bloc.restore(), PlusOutcome.nothingToRestore);
    expect(store.restored, isTrue);
    refreshFails = true;
    expect(await bloc.restore(), PlusOutcome.failed);
    refreshFails = false;
    serverPlan = 'plus';
    expect(await bloc.restore(), PlusOutcome.active);
  });

  test('paywall: bought counts once the server confirms; closed changes nothing; not shown is null', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    await settle();

    store.paywallResult = false;
    expect(await bloc.openPaywall(), PlusOutcome.cancelled);
    store.paywallResult = null;
    expect(await bloc.openPaywall(), isNull);
    store.paywallResult = true;
    expect(await bloc.openPaywall(), PlusOutcome.notConfirmed);
    expect(bloc.isPlus, isFalse);
    serverPlan = 'plus';
    expect(await bloc.openPaywall(), PlusOutcome.active);
    expect(bloc.busy, isNull);
  });

  test('customer centre: the plan is read again afterwards; false when it cannot open', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    serverPlan = 'plus';
    await settle();
    expect(bloc.isPlus, isTrue);
    serverPlan = 'free'; // she cancelled in the centre and the period has ended
    expect(await bloc.openCustomerCenter(), isTrue);
    expect(bloc.isPlus, isFalse);
    store.centreOpens = false;
    expect(await bloc.openCustomerCenter(), isFalse);
  });

  test('signing out forgets the plan and signs the store out', () async {
    final store = FakeStore();
    final bloc = SubscriptionBloc(dm, user, store);
    signIn();
    serverPlan = 'plus';
    await settle();
    expect(bloc.isPlus, isTrue);
    await user.signOut();
    expect(bloc.isPlus, isFalse);
    expect(bloc.options, isEmpty);
    expect(store.signedOut, isTrue);
  });

  test('parseIsoPeriod reads the store period forms', () {
    expect(parseIsoPeriod('P1M'), (1, 'month'));
    expect(parseIsoPeriod('P3M'), (3, 'month'));
    expect(parseIsoPeriod('P1Y'), (1, 'year'));
    expect(parseIsoPeriod('P7D'), (7, 'day'));
    expect(parseIsoPeriod('P1W'), (1, 'week'));
    expect(parseIsoPeriod(null), isNull);
    expect(parseIsoPeriod('P1M2D'), isNull);
  });
}
