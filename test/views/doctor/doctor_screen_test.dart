import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/doctor_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/platform/shared_pdf.dart';
import 'package:zeebahealth/views/components/kit/kit.dart' show Toggle;
import 'package:zeebahealth/views/pages/doctor/doctor_screen.dart';
import 'package:zeebahealth/views/pages/doctor/show_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'doctor_fakes.dart';

/// Every piece of text on screen (all overlays included).
List<String> allText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((r) => r.text.toPlainText())
    .toList();

/// "0 days", "0 notes"… (a zero count) anywhere in [texts]; digits before the 0 ("10 days") don't count.
/// The space may be the one a line does not break at ("31 notes" on the "Report for" line is written so).
final _zeroCount = RegExp(
  r'(?<![\d.,/])0[ \u00A0](day|days|night|nights|note|notes|time|times)\b',
);

/// Scrolls [f] into view, lets the scroll settle, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> openOptions(WidgetTester tester) =>
    tapVisible(tester, find.text('Change'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets('renders the dashboard from the seed', (tester) async {
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const DoctorScreen());
    expect(find.text('For my doctor'), findsWidgets);
    expect(find.text('Read my report'), findsOneWidget);
    expect(find.text('Report for'), findsOneWidget);
    expect(find.text('Appointment today'), findsOneWidget);
    expect(find.text('What I’d like from today'), findsOneWidget);
    expect(find.text('Choose from common questions'), findsOneWidget);
    expect(find.text('Before and after your appointment'), findsOneWidget);
    expect(find.text('Questions to ask your GP'), findsOneWidget);
    for (final p in learnPages) {
      expect(find.text(p.title), findsOneWidget);
    }
    expect(find.text('Share PDF'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'with no records it shows the empty state and no share bar actions',
    (tester) async {
      await tester.runAsync(() => setUpDoctor(seed: false));
      await pumpInApp(tester, const DoctorScreen());
      expect(
        find.text('Your report fills in as you add notes.'),
        findsOneWidget,
      );
      expect(find.text('Add a note'), findsOneWidget);
      expect(find.text('Read my report'), findsNothing);
      expect(find.text('Report for'), findsNothing);
      // Who it's for stays; the range and visit type need something recorded.
      // Nothing recorded at all: no settings to choose between (RN).
      expect(find.text('WHO IS IT FOR?'), findsNothing);
      expect(find.text('HOW FAR BACK?'), findsNothing);
    },
  );

  testWidgets('audience, range and visit type change the document', (
    tester,
  ) async {
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const DoctorScreen());
    final bloc = locator<DoctorBloc>();
    expect(bloc.doc.audience, Audience.gp);
    expect(find.textContaining('GP · '), findsOneWidget);

    await openOptions(tester);
    await tapVisible(tester, find.text('Gynaecology'));
    expect(bloc.doc.audience, Audience.gynae);
    expect(
      find.text(
        'Periods and bleeding first, then pain, sex, bowel and bladder.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Gynaecology · '), findsWidgets);

    await tapVisible(tester, find.text('6 months'));
    expect(bloc.result.range, RangeChoice.sixMonths);
    expect(bloc.doc.from, '2026-03-24');
    expect(find.textContaining(bloc.doc.rangeLabel), findsWidgets);

    await tapVisible(tester, find.text('Follow-up'));
    expect(bloc.visitType, 'Follow-up');
    expect(bloc.doc.meta, contains('Follow-up'));
  });

  testWidgets(
    'hiding a quote removes it; sensitive sections are off by default',
    (tester) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const DoctorScreen());
      await openOptions(tester);
      final bloc = locator<DoctorBloc>();

      // Private section: listed, switched off, and left out of the document.
      expect(find.text('Sex & intimacy'), findsOneWidget);
      expect(
        find.text('Private · only added if you turn it on'),
        findsOneWidget,
      );
      expect(bloc.doc.sections.any((s) => s.id == SectionId.sex), isFalse);

      final first = bloc.doc.section<WordsSection>()!.quotes.first;
      expect(find.text('“${first.text}”'), findsWidgets);
      final hide = find.bySemanticsLabel(
        'Leave out the note from ${first.dateLabel}',
      );
      await tapVisible(tester, hide);
      expect(
        bloc.doc.section<WordsSection>()!.quotes.any(
          (q) => q.text == first.text,
        ),
        isFalse,
      );
      expect(find.text('1 note left out by you'), findsOneWidget);

      final sexToggle = find.byWidgetPredicate(
        (w) => w is Toggle && w.label == 'Include Sex & intimacy in the report',
      );
      await tapVisible(tester, sexToggle);
      expect(bloc.doc.sections.any((s) => s.id == SectionId.sex), isTrue);
    },
  );

  testWidgets(
    'the agenda saves through saveDoctorNote when a question loses focus',
    (tester) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const DoctorScreen());
      await tapVisible(tester, find.text('Add a question'));
      await tester.enterText(find.byType(TextField), 'Could I have a scan?');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(
        locator<RecordsBloc>().records.doctorNote.single.data.text,
        'Could I have a scan?',
      );
      expect(locator<DoctorBloc>().doc.agendaBlock?.questions, [
        'Could I have a scan?',
      ]);

      // A priority chip writes its sentence and saves straight away.
      await tapVisible(tester, find.text('Pain'));
      expect(
        locator<RecordsBloc>().records.doctorNote.single.data.text,
        'My main priority is pain.\nCould I have a scan?',
      );
    },
  );

  testWidgets('Share PDF goes through the PDF path, then reportShared', (
    tester,
  ) async {
    final f = (await tester.runAsync(() => setUpDoctor()))!;
    await pumpInApp(tester, const DoctorScreen());
    await tester.tap(find.text('Share PDF'));
    await tester.pumpAndSettle();
    expect(f.pdf.shares, 1);
    expect(identical(f.pdf.lastDoc, locator<DoctorBloc>().doc), isTrue);
    expect(f.milestones.shared, 1);
    expect(find.text('Report ready to share.'), findsOneWidget);

    f.pdf.shareError = StateError('no');
    await tester.tap(find.text('Share PDF'));
    await tester.pumpAndSettle();
    expect(
      find.text('The report couldn’t be made into a PDF. Please try again.'),
      findsOneWidget,
    );
    expect(f.milestones.shared, 1);

    await tester.tap(find.text('Print'));
    await tester.pumpAndSettle();
    expect(f.pdf.prints, 1);
    await tester.pump(const Duration(seconds: 4)); // let the toast time out
    await tester.pumpAndSettle();
  });

  testWidgets('Share as text: copied toast, and a failure toast', (
    tester,
  ) async {
    final f = (await tester.runAsync(() => setUpDoctor()))!;
    await pumpInApp(tester, const DoctorScreen());
    await tapVisible(tester, find.text('Read my report'));
    expect(find.text('Your report'), findsOneWidget);
    await tapVisible(tester, find.text('Share as text'));
    expect(f.pdf.texts, 1);
    expect(
      find.text('Copied. Paste it into a message or form.'),
      findsOneWidget,
    );

    f.pdf.textError = StateError('nope');
    await tester.tap(find.text('Share as text'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t share the text just now.'), findsOneWidget);

    f.pdf
      ..textError = null
      ..textResult = TextShareResult.shared;
    await tester.tap(find.text('Share as text'));
    await tester.pumpAndSettle();
    expect(f.pdf.texts, 3);
    await tester.pump(const Duration(seconds: 4)); // let the toast time out
    await tester.pumpAndSettle();
  });

  testWidgets('no "dismissed" and no zero counts in the rendered pack', (
    tester,
  ) async {
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const DoctorScreen());
    await openOptions(tester);
    await tapVisible(tester, find.text('Read my report'));
    final texts = allText(tester);
    expect(texts.where((t) => t.toLowerCase().contains('dismiss')), isEmpty);
    expect(texts.where(_zeroCount.hasMatch), isEmpty);
    final doc = locator<DoctorBloc>().doc;
    expect(doc.glance.where((g) => g.value == '0'), isEmpty);
    expect(summaryToHtml(doc).toLowerCase(), isNot(contains('dismiss')));
    expect(summaryToText(doc).toLowerCase(), isNot(contains('dismiss')));
  });

  testWidgets(
    'a question ticked on the common-questions page shows under "My questions" the first time',
    (tester) async {
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const DoctorScreen());
      expect(find.text('Add a question'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      // What ticking a question on "Questions to ask your GP" does while this page waits under it. The
      // first such change was never shown here (the second was): the list stayed empty though the
      // question was on her report.
      locator<DoctorBloc>().setAgenda(commonQuestions[1]);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        commonQuestions[1],
      );
      expect(find.text('Add another question'), findsOneWidget);

      // And taken off again there, it goes from here too.
      locator<DoctorBloc>().setAgenda('');
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Add a question'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '"Report for" keeps its dates whole and the card one height, open and closed, on a small phone',
    (tester) async {
      tester.view
        ..physicalSize = const Size(320, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const DoctorScreen());
      final dates = locator<DoctorBloc>().doc.rangeLabel;
      // Who it is for and how much on one line, the dates on a line of their own under it. (As one run of
      // words it broke inside the dates.) The spaces may be the ones a line does not break at.
      final line = find.textContaining('GP · ');
      expect(line, findsOneWidget);
      final words = tester.widget<Text>(line).data!.replaceAll('\u00A0', ' ');
      expect(words, startsWith('GP · '));
      expect(words, endsWith('\n$dates'));
      expect(words.split('\n').first, isNot(contains(dates)));
      final closed = tester.getSize(line);

      await openOptions(tester);
      expect(find.text('Done'), findsOneWidget);
      // "Done" is a shorter word than "Change": the line beside it is laid out as it was (the same lines,
      // the same height; its width to within a point).
      final open = tester.getSize(find.textContaining('GP · ').first);
      expect(open.height, closed.height);
      expect(open.width, closeTo(closed.width, 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'with motion reduced, "Change" opens and closes the options without an error',
    (tester) async {
      // The block used to sit in an AnimatedSize with no duration, which trips Flutter's own check when
      // its size changes.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.runAsync(() => setUpDoctor());
      await pumpInApp(tester, const DoctorScreen());
      await openOptions(tester);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Gynaecology'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Done'));
      expect(find.text('Change'), findsOneWidget);
      expect(find.text('Gynaecology'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders at 320 wide without overflow', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const DoctorScreen());
    expect(tester.takeException(), isNull);
    await openOptions(tester);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('Read my report'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Show on screen renders the document in large type', (
    tester,
  ) async {
    await tester.runAsync(() => setUpDoctor());
    await pumpInApp(tester, const ShowScreen());
    final doc = locator<DoctorBloc>().doc;
    expect(find.text(doc.title), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(
      find.text('What I’d like from today'),
      findsNothing,
    ); // no agenda written yet
    expect(find.text('Treatments tried'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Show on screen with nothing to share', (tester) async {
    await tester.runAsync(() => setUpDoctor(seed: false));
    await pumpInApp(tester, const ShowScreen());
    expect(find.text('Nothing to share yet.'), findsOneWidget);
  });
}
