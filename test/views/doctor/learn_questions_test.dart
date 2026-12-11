import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/doctor_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/pages/doctor/learn_screen.dart';
import 'package:zeebahealth/views/pages/doctor/questions_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'doctor_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  for (final id in LearnId.values) {
    testWidgets('learn page ${id.wire} renders its fixed content', (
      tester,
    ) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, LearnScreen(page: id.wire));
      final page = learnPage(id.wire)!;
      expect(find.text(page.title), findsWidgets);
      expect(find.text(learnNotice), findsOneWidget);
      for (final b in page.blocks.where((b) => b.heading != null)) {
        expect(find.text(b.heading!), findsOneWidget);
      }
      expect(find.text('Sources'), findsOneWidget);
      for (final s in page.sources) {
        expect(find.text(s.label), findsWidgets);
      }
      // Fixed reading: none of her data on the page.
      expect(find.textContaining('Specialist clinic'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'an unknown learn page shows nothing (and goes back to the tab in the app)',
    (tester) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const LearnScreen(page: 'not-a-page'));
      expect(find.text(learnNotice), findsNothing);
      expect(find.text('Sources'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'questions: the fixed list, nothing ticked; a tap adds it to the report and saves',
    (tester) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const QuestionsScreen());
      expect(find.text('Questions to ask your GP'), findsWidgets);
      for (final q in commonQuestions) {
        expect(find.text(q), findsOneWidget);
      }
      expect(find.text('0 of 8 questions on your report.'), findsOneWidget);

      await tester.tap(find.text(commonQuestions[1]));
      await tester.pumpAndSettle();
      expect(find.text('1 of 8 questions on your report.'), findsOneWidget);
      expect(locator<DoctorBloc>().doc.agendaBlock?.questions, [
        commonQuestions[1],
      ]);
      expect(
        locator<RecordsBloc>().records.doctorNote.single.data.text,
        commonQuestions[1],
      );

      await tester.tap(find.text(commonQuestions[1]));
      await tester.pumpAndSettle();
      expect(find.text('0 of 8 questions on your report.'), findsOneWidget);
      expect(locator<DoctorBloc>().doc.agendaBlock, isNull);
    },
  );

  testWidgets('questions: a full list says so and adds nothing', (
    tester,
  ) async {
    await tester.runAsync(() => setUpDoctor());
    locator<DoctorBloc>().setAgenda(commonQuestions.take(8).join('\n'));
    await pumpInApp(tester, const QuestionsScreen());
    final last = find.text(commonQuestions[9]);
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Your list holds up to 8 questions. Remove one to add another.',
      ),
      findsOneWidget,
    );
    expect(locator<DoctorBloc>().doc.agendaBlock?.questions, hasLength(8));
  });

  testWidgets('questions render at 320 wide', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const QuestionsScreen());
    expect(tester.takeException(), isNull);
    await pumpInApp(tester, LearnScreen(page: LearnId.pmos.wire));
    expect(tester.takeException(), isNull);
  });
}
