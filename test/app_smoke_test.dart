// Whole-app smoke test: the real router, shell, overlays and every page, in design-preview mode with Sam's seed
// (no network). Each route must build and settle without an exception, on a phone and on a narrow phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/chat_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/material_app_child.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/styles/app_theme.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  tearDown(() async {
    dismissToast();
    await disposeTestStorage();
  });

  final seed = sampleBuckets();
  final symptomId = seed.symptom.first.id;
  final periodStart = seed.periodDay
      .firstWhere((r) => r.data.isStart, orElse: () => seed.periodDay.first)
      .data
      .date;
  final bleedingDate = seed.periodDay.first.data.date;
  String? idOf(RecordKind k) => seed.of(k).isEmpty ? null : seed.of(k).first.id;

  final routes = <String>[
    '/today',
    '/today/chat',
    '/timeline',
    '/timeline/period-tracker',
    '/timeline/entry/$symptomId?from=Today',
    '/timeline/bleeding/$bleedingDate',
    '/timeline/period/$periodStart',
    if (idOf(RecordKind.medicine) case final id?)
      '/timeline/record/medicine/$id',
    '/doctor',
    '/doctor/questions',
    '/doctor/show',
    for (final p in LearnId.values) '/doctor/learn/${p.wire}',
    '/profile',
    '/profile/edit-profile',
    '/profile/friends',
    '/profile/settings',
    for (final k in ['medicine', 'appointment', 'history'])
      '/profile/records/$k',
    for (final k in [
      RecordKind.medicine,
      RecordKind.appointment,
      RecordKind.history,
    ])
      if (idOf(k) case final id?) '/profile/records/${k.wire}/$id',
    '/not-a-page',
  ];

  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets(
      'every route builds at ${size.width.toInt()}×${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.view.reset);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );

        await tester.runAsync(() async {
          await setUpTestApp(preview: true);
          locator.registerSingleton<GoRouterProvider>(
            GoRouterProvider(locator<UserBloc>()),
          );
          // App-wide blocs that write storage are created off the test clock.
          locator<MilestonesBloc>();
          locator<TourBloc>();
          locator<ChatBloc>();
          await locator<UserBloc>().init();
        });
        loadTestStrings();
        final router = locator<GoRouterProvider>().router;
        await tester.pumpWidget(
          MultiProvider(
            providers: mainProviders,
            child: MaterialApp.router(
              theme: buildAppTheme(),
              routerConfig: router,
              builder: (context, child) => MaterialAppChild(child: child!),
            ),
          ),
        );

        // Overflows are collected per route (reported below); any other error fails the test at once.
        final overflows = <String>[];
        var where = 'splash';
        final previous = FlutterError.onError;
        FlutterError.onError = (details) {
          if ('${details.exception}'.contains('overflowed')) {
            overflows.add('$where: ${details.exception}'.split('\n').first);
          } else {
            previous?.call(details);
          }
        };
        addTearDown(() => FlutterError.onError = previous);

        Future<void> settle() async {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
        }

        await settle(); // splash → Today (preview is signed in as Sam)
        expect(tester.takeException(), isNull, reason: 'splash');

        for (final r in routes) {
          where = r;
          router.go(r);
          await settle();
          final error = tester.takeException();
          expect(error, isNull, reason: 'route $r threw: $error');
          // Flutter marks text with no Material ancestor with a yellow double underline: none anywhere.
          final unstyled = tester
              .widgetList<RichText>(find.byType(RichText))
              .where(
                (t) =>
                    t.text.style?.decoration == TextDecoration.underline &&
                    t.text.style?.decorationStyle == TextDecorationStyle.double,
              )
              .map((t) => t.text.toPlainText())
              .toList();
          expect(
            unstyled,
            isEmpty,
            reason: 'route $r has text outside Material: $unstyled',
          );
        }
        FlutterError.onError = previous;
        expect(overflows, isEmpty, reason: overflows.join('\n'));
      },
    );
  }
}
