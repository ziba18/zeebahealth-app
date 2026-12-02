// Profile → Zeeba Health Plus: what Apple asks to be on screen before the buy button, from the store's words.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/subscription_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/platform/purchases.dart';
import 'package:zeebahealth/views/pages/profile/plus_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

class _Store extends PurchasesPlatform {
  @override
  bool get available => true;
  @override
  Future<void> signIn(String userId) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<List<PlanOption>> options() async => const [
    PlanOption(
      id: 'plus_monthly',
      title: 'Zeeba Health Plus',
      description: 'Words from the store listing.',
      price: '£4.99',
      period: (1, 'month'),
      introPrice: '£0.00',
      introPeriod: (7, 'day'),
      introIsFree: true,
    ),
    PlanOption(
      id: 'plus_quarterly',
      title: 'Zeeba Health Plus (3 months)',
      description: '',
      price: '£12.99',
      period: (3, 'month'),
    ),
  ];
  // No RevenueCat paywall in a widget test: the screen falls back to its own list of the same products.
  @override
  Future<bool> showPaywall() async => throw StateError('no paywall');
  @override
  Future<void> showCustomerCenter() async => throw StateError('no centre');
  @override
  Future<bool> buy(PlanOption option) async => true;
  @override
  Future<void> restore() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  Future<void> open(WidgetTester tester, {required String plan}) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await setUpTestApp(
        adapter: ScriptedAdapter(
          (o) => o.path.contains('/billing/')
              ? Reply(200, {
                  'plan': plan,
                  'expires_at': plan == 'free'
                      ? null
                      : '2027-01-05T12:00:00+00:00',
                  'billing_enabled': true,
                })
              : const Reply(404),
        ),
      );
      await locator.unregister<PurchasesPlatform>();
      locator.registerSingleton<PurchasesPlatform>(_Store());
      await locator.resetLazySingleton<SubscriptionBloc>();
      locator<UserBloc>()
        ..session = 't'
        ..setUser(const AuthUser({'id': 'u1', 'email': 'her@example.com'}));
      locator<SubscriptionBloc>();
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await pumpInApp(tester, const PlusScreen());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'free plan: title, price per period, trial, renewal, restore and legal links',
    (tester) async {
      await open(tester, plan: 'free');
      // The way in is one button; the paywall cannot open here, so the plans are listed on the page instead.
      expect(find.text('See plans'), findsOneWidget);
      expect(find.text('Subscribe'), findsNothing);
      await tester.tap(find.text('See plans'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Words from the store listing.'), findsOneWidget);
      expect(find.text('£4.99 a month'), findsOneWidget);
      expect(find.text('Free for 7 days, then £4.99 a month.'), findsOneWidget);
      expect(find.text('£12.99 every 3 months'), findsOneWidget);
      expect(find.text('Subscribe'), findsNWidgets(2));
      expect(find.textContaining('renews automatically'), findsOneWidget);
      expect(find.textContaining('charged when it ends'), findsOneWidget);
      expect(find.text('Restore purchases'), findsOneWidget);
      expect(find.text('Terms of use'), findsOneWidget);
      expect(find.text('Privacy policy'), findsOneWidget);
    },
  );

  testWidgets(
    'on Plus: says so, shows the end of the period and where to cancel',
    (tester) async {
      await open(tester, plan: 'plus');
      expect(find.text('You’re on Zeeba Health Plus'), findsOneWidget);
      expect(
        find.text('Your current period runs to 5 January 2027.'),
        findsOneWidget,
      );
      expect(find.text('Manage or cancel'), findsOneWidget);
      expect(find.text('Subscribe'), findsNothing);
      expect(find.text('Restore purchases'), findsOneWidget);
    },
  );
}
