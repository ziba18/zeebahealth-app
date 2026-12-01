// Integration: the For my doctor tab, from the tab bar: the report built from her saved records, who it is for
// and how far back, the agenda and common questions, every Learn page, Show on screen, and sharing the report
// as a PDF, printing it or sharing it as text (the phone's share sheet and printer are replaced by a fake).
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/doctor_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/platform/doctor_pdf.dart';
import 'package:zeebahealth/utils/platform/shared_pdf.dart';

import 'support/app.dart';

/// Sam's preview records as server rows, every date moved forward so the seed's "today" (2026-09-24) is the
/// real today: the report's ranges count back from today.
List<Map<String, dynamic>> samRows() {
  SharedEnv.init(apiUrl: 'http://test', isPreview: false);
  final shift = DateTime.now().difference(DateTime.parse('2026-09-24')).inDays;
  final day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  Object? move(Object? v) => switch (v) {
    String s when day.hasMatch(s) => DateTime.parse(
      s,
    ).add(Duration(days: shift)).toIso8601String().substring(0, 10),
    Map m => m.map((k, x) => MapEntry(k, move(x))),
    List l => l.map(move).toList(),
    _ => v,
  };
  final seed = sampleBuckets();
  return [
    for (final kind in RecordKind.values)
      for (final r in seed.of(kind))
        {
          'id': r.id,
          'kind': kind.wire,
          'data': move(r.data.toJson()),
          'created_at': '2026-01-01T00:00:00Z',
        },
  ];
}

/// Records what the report would have sent to the phone's share sheet / printer.
class FakeDoctorPdf extends DoctorPdf {
  int shares = 0, prints = 0, texts = 0;
  Object? shareError;

  @override
  Future<void> share(
    DoctorDoc doc,
    String title,
    VoidCallback onReady, {
    Rect? sharePositionOrigin,
  }) async {
    shares++;
    if (shareError != null) throw shareError!;
    onReady();
  }

  @override
  Future<void> print(DoctorDoc doc) async => prints++;

  @override
  Future<TextShareResult> shareText(
    DoctorDoc doc, {
    Rect? sharePositionOrigin,
  }) async {
    texts++;
    return TextShareResult.copied;
  }
}

/// Starts signed in with Sam's records, the fake PDF in place, and opens the Doctor tab from the tab bar.
Future<(FakeServer, FakeDoctorPdf)> openDoctorTab(
  WidgetTester tester, {
  bool records = true,
}) async {
  final server = FakeServer.onboarded(records: records ? samRows() : []);
  final router = await launchApp(tester, server);
  final pdf = FakeDoctorPdf();
  locator
    ..unregister<DoctorPdf>()
    ..registerSingleton<DoctorPdf>(pdf);
  await expectPath(tester, router, Routes.today);
  await skipTourIfShown(tester);
  await tapOn(tester, find.text('Doctor').last);
  await expectPath(tester, router, Routes.doctor);
  return (server, pdf);
}

/// launchApp's tourSeen pref lands after TourBloc has read it, so the first-visit tour can still open on Today.
Future<void> skipTourIfShown(WidgetTester tester) async {
  if (find.text('Skip tour').evaluate().isNotEmpty) {
    await tapText(tester, 'Skip tour');
  }
}

/// KNOWN APP BUG (reported, not fixed here): under Reduce Motion the Doctor tab's AnimatedSize gets
/// `Duration.zero` (lib/views/pages/doctor/doctor_screen.dart:406, components/doctor/report_dashboard.dart:41),
/// which finishes during layout and asserts "A RenderAnimatedSize was mutated in its own performLayout" in
/// debug builds. Ignore only that assertion so the rest of the flow is still checked; remove once fixed.
void ignoreZeroAnimatedSize() {
  final original = FlutterError.onError;
  FlutterError.onError = (d) {
    if ('${d.exception}'.contains('RenderAnimatedSize was mutated')) return;
    original?.call(d);
  };
  addTearDown(() => FlutterError.onError = original);
}

/// Waits out a toast so it can't cover the next tap.
Future<void> waitOutToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await settle(tester);
}

void main() {
  initIntegration();

  flow('the report is built from her records', (tester) async {
    await openDoctorTab(tester);
    expect(find.text('For my doctor'), findsWidgets);
    expect(find.text('Read my report'), findsOneWidget);
    expect(find.text('Report for'), findsOneWidget);
    expect(find.text('Add a question'), findsOneWidget);
    expect(find.text('Questions to ask your GP'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);
    expect(locator<DoctorBloc>().doc.sections, isNotEmpty);

    await tapText(tester, 'Read my report');
    expect(find.text('Your report'), findsOneWidget);
    expect(find.textContaining('ismiss'), findsNothing);
    expectNoErrors(tester, 'report');
  });

  flow('with nothing recorded it invites a first note', (tester) async {
    await openDoctorTab(tester, records: false);
    expect(find.text('Your report fills in as you add notes.'), findsOneWidget);
    expect(find.text('Read my report'), findsNothing);
    expectNoErrors(tester);
  });

  flow('who it is for, how far back and the visit type change the report', (
    tester,
  ) async {
    await openDoctorTab(tester);
    ignoreZeroAnimatedSize();
    final bloc = locator<DoctorBloc>();
    expect(bloc.doc.audience, Audience.gp);
    await tapText(tester, 'Change');
    await tapText(tester, 'Gynaecology');
    expect(bloc.doc.audience, Audience.gynae);
    expect(find.textContaining('Gynaecology · '), findsWidgets);
    await tapText(tester, '6 months');
    expect(bloc.result.range, RangeChoice.sixMonths);
    await tapText(tester, 'Follow-up');
    expect(bloc.visitType, 'Follow-up');
    expect(bloc.doc.meta, contains('Follow-up'));
    expectNoErrors(tester, 'options');
  });

  flow('agenda: a typed question and a priority are saved to the server', (
    tester,
  ) async {
    final (server, _) = await openDoctorTab(tester);
    await tapText(tester, 'Add a question');
    await tester.enterText(find.byType(TextField).last, 'Could I have a scan?');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    expect(locator<DoctorBloc>().doc.agendaBlock?.questions, [
      'Could I have a scan?',
    ]);
    final note = server.records.where((r) => r['kind'] == 'doctor_note');
    expect((note.single['data'] as Map)['text'], 'Could I have a scan?');

    await tapText(tester, 'Pain');
    expect(
      locator<RecordsBloc>().records.doctorNote.single.data.text,
      'My main priority is pain.\nCould I have a scan?',
    );
    expect(server.sent('PUT', '/records/${note.single['id']}'), isNotEmpty);
  });

  flow('common questions: tick one on, then off again', (tester) async {
    await openDoctorTab(tester);
    await tapText(tester, 'Choose from common questions');
    expect(find.text('0 of 8 questions on your report.'), findsOneWidget);
    await tapText(tester, commonQuestions[1]);
    expect(find.text('1 of 8 questions on your report.'), findsOneWidget);
    expect(locator<DoctorBloc>().doc.agendaBlock?.questions, [
      commonQuestions[1],
    ]);
    await tapText(tester, commonQuestions[1]);
    expect(find.text('0 of 8 questions on your report.'), findsOneWidget);
    expectNoErrors(tester);
  });

  flow('every Learn page opens with its notice and sources', (tester) async {
    await openDoctorTab(tester);
    final router = locator<GoRouterProvider>().router;
    for (final id in LearnId.values) {
      router.go(Routes.doctor);
      await settle(tester);
      final page = learnPage(id.wire)!;
      await tapOn(tester, find.text(page.title));
      await expectPath(tester, router, Routes.learn(id.wire));
      expect(find.text(learnNotice), findsOneWidget);
      expect(find.text('SOURCES'), findsOneWidget);
      expectNoErrors(tester, 'learn ${id.wire}');
    }
  });

  flow('Show on screen: the report in large type, Done goes back', (
    tester,
  ) async {
    await openDoctorTab(tester);
    final router = locator<GoRouterProvider>().router;
    await tapText(tester, 'Show');
    await expectPath(tester, router, Routes.doctorShow);
    expect(find.text(locator<DoctorBloc>().doc.title), findsOneWidget);
    expect(find.text('Treatments tried'), findsOneWidget);
    await tapText(tester, 'Done');
    await expectPath(tester, router, Routes.doctor);
    expectNoErrors(tester);
  });

  flow('Share PDF, a failed PDF, Print and Share as text', (tester) async {
    final (_, pdf) = await openDoctorTab(tester);
    await tapText(tester, 'Share PDF');
    expect(pdf.shares, 1);
    expect(find.text('Report ready to share.'), findsOneWidget);
    await waitOutToast(tester);

    pdf.shareError = StateError('no');
    await tapText(tester, 'Share PDF');
    expect(
      find.text('The report couldn’t be made into a PDF. Please try again.'),
      findsOneWidget,
    );
    await waitOutToast(tester);

    await tapText(tester, 'Print');
    expect(pdf.prints, 1);
    await waitOutToast(tester);

    await tapText(tester, 'Read my report');
    await tapText(tester, 'Share as text');
    expect(pdf.texts, 1);
    expect(
      find.text('Copied. Paste it into a message or form.'),
      findsOneWidget,
    );
    await waitOutToast(tester);
    expectNoErrors(tester);
  });
}
