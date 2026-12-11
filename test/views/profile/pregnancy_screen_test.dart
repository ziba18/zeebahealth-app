// Profile → Tools → Pregnancy: an optional week count kept on this phone. Her own due date, or 40 weeks from the
// first day of her last period (always worded as an estimate).
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/about_bloc.dart';
import 'package:zeebahealth/blocs/pregnancy_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/pages/profile/pregnancy_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  tearDown(disposeTestStorage);

  testWidgets('off: says what it is and offers the two ways to set it up', (
    tester,
  ) async {
    await tester.runAsync(() => setUpTestApp(preview: true));
    await pumpInApp(tester, const PregnancyScreen());
    expect(find.text('I know my due date'), findsOneWidget);
    expect(find.text('Work it out from my last period'), findsOneWidget);
    expect(find.textContaining('to go'), findsNothing); // no count yet
    expect(find.text('Turn off and forget the date'), findsNothing);
  });

  testWidgets(
    'from her last period: the count, an estimate worded as one, kept on the phone, and off again',
    (tester) async {
      await tester.runAsync(() => setUpTestApp(preview: true));
      final bloc = locator<PregnancyBloc>();
      final today = todayKey();
      // Off the test's clock: the bloc writes to the phone's storage.
      await tester.runAsync(() async {
        bloc.setFromLastPeriod(addDays(today, -31));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await pumpInApp(tester, const PregnancyScreen());

      expect(find.text('4 weeks, 3 days'), findsOneWidget);
      // The eyebrow line is drawn in capitals.
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').toLowerCase() == 'trimester 1',
        ),
        findsOneWidget,
      );
      expect(find.text('249 days to go'), findsOneWidget);
      expect(find.textContaining('(estimated)'), findsOneWidget);
      expect(find.textContaining('midwife or scan'), findsOneWidget);
      final saved =
          jsonDecode(locator<DataManager>().pref(PrefKeys.pregnancy)!) as Map;
      expect(saved['due'], addDays(today, 249));
      expect(saved['estimated'], isTrue);

      // Her own date is not called an estimate.
      await tester.runAsync(() async {
        bloc.setDue(addDays(today, 100));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('(estimated)'), findsNothing);
      expect(find.text('25 weeks, 5 days'), findsOneWidget);

      await tester.ensureVisible(find.text('Turn off and forget the date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off and forget the date'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Turn off'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(bloc.isOn, isFalse);
      expect(find.text('I know my due date'), findsOneWidget);
    },
  );

  testWidgets(
    'a loss: kind words, the count gone for good, nothing to set up, her records untouched',
    (tester) async {
      await tester.runAsync(() => setUpTestApp(preview: true));
      final bloc = locator<PregnancyBloc>();
      final about = locator<AboutBloc>();
      await tester.runAsync(() async {
        about.set(lifeStage: 'Pregnancy', ageGroup: '25–34');
        bloc.setDue(addDays(todayKey(), 150));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      final notes = locator<RecordsBloc>().records.symptom.length;
      await pumpInApp(tester, const PregnancyScreen());
      await tester.ensureVisible(find.text('Turn off and forget the date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off and forget the date'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('My pregnancy ended in a loss'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('My pregnancy ended in a loss'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      expect(find.text('We’re so sorry.'), findsOneWidget);
      expect(find.textContaining('Miscarriage Association'), findsOneWidget);
      expect(bloc.isOn, isFalse);
      // Today will not offer to count weeks again; her other answers stay.
      expect(about.lifeStage, isNull);
      expect(about.ageGroup, '25–34');
      expect(find.text('I know my due date'), findsNothing);
      expect(locator<RecordsBloc>().records.symptom.length, notes);
    },
  );
}
