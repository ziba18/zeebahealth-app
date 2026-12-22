import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/doctor_bloc.dart';
import 'package:zeebahealth/blocs/doctor_tab_bloc.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/questions_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';

import '../support/fakes.dart';
import '../views/doctor/doctor_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(disposeTestStorage);

  test(
    'builds the document from the seed and caches it until an input changes',
    () async {
      await setUpDoctor();
      final bloc = locator<DoctorBloc>();
      final doc = bloc.doc;
      expect(doc.empty, isFalse);
      expect(identical(bloc.doc, doc), isTrue, reason: 'cached between reads');
      expect(
        bloc.result.range,
        RangeChoice.threeMonths,
        reason: 'last appointment is years ago',
      );
      expect(bloc.result.hasLast, isTrue);
      expect(bloc.result.upcoming?.data.date, '2026-09-24');

      bloc.setAudience(Audience.gynae);
      expect(identical(bloc.doc, doc), isFalse);
      expect(bloc.doc.audience, Audience.gynae);

      final before = bloc.doc;
      bloc.setRange(RangeChoice.sixMonths);
      expect(bloc.result.range, RangeChoice.sixMonths);
      expect(bloc.doc.from.compareTo(before.from) < 0, isTrue);

      bloc.setVisitType('Follow-up');
      expect(bloc.doc.meta, contains('Follow-up'));

      final records = locator<RecordsBloc>();
      final cached = bloc.doc;
      records.records = const Buckets();
      records.notifyListeners();
      expect(identical(bloc.doc, cached), isFalse);
      // What she tracks each day makes a report by itself; with that gone too, there is none.
      expect(bloc.doc.sections.single, isA<DailySection>());
      await locator<PathBloc>().clear();
      expect(bloc.doc.empty, isTrue);
    },
  );

  test(
    'sensitive sections are off by default; hiding a quote removes it',
    () async {
      await setUpDoctor();
      final bloc = locator<DoctorBloc>();
      expect(bloc.doc.available.any((m) => m.id == SectionId.sex), isTrue);
      expect(bloc.doc.sections.any((s) => s.id == SectionId.sex), isFalse);
      bloc.setInclude(SectionId.sex, true);
      expect(bloc.doc.sections.any((s) => s.id == SectionId.sex), isTrue);

      final q = bloc.doc.section<WordsSection>()!.quotes.first;
      bloc.hideQuote(quoteKey(q.date, q.text));
      expect(
        bloc.doc.section<WordsSection>()!.quotes.any((x) => x.text == q.text),
        isFalse,
      );
      expect(bloc.doc.wordsHidden, 1);
      bloc.showAllQuotes();
      expect(
        bloc.doc.section<WordsSection>()!.quotes.any((x) => x.text == q.text),
        isTrue,
      );
    },
  );

  test('the saved note loads as the agenda unless she already typed', () async {
    await setUpDoctor();
    final bloc = locator<DoctorBloc>();
    final records = locator<RecordsBloc>();
    await records.saveDoctorNote('Can I have a scan?');
    expect(bloc.agenda, 'Can I have a scan?');
    bloc.setAgenda('My own words?');
    await records.saveDoctorNote('Something else?');
    expect(bloc.agenda, 'My own words?');
  });

  test(
    'DoctorTabBloc saves the agenda via saveDoctorNote, once per change',
    () async {
      await setUpDoctor();
      final tab = locator<DoctorTabBloc>();
      final records = locator<RecordsBloc>();
      tab.doctor.setAgenda('My main priority is pain.\nCould I have a scan?');
      await tab.saveAgenda();
      expect(
        records.records.doctorNote.single.data.text,
        'My main priority is pain.\nCould I have a scan?',
      );
      expect(tab.noteError, isFalse);
      await tab.saveAgenda(); // unchanged: no second record
      expect(records.records.doctorNote, hasLength(1));
    },
  );

  test('share goes through the PDF path, then reportShared; a failure shows the error; cancel does not', () async {
    final f = await setUpDoctor();
    final tab = locator<DoctorTabBloc>();
    var ready = 0;
    await tab.share('Share your report', () => ready++);
    expect(f.pdf.shares, 1);
    expect(ready, 1);
    expect(f.milestones.shared, 1);
    expect(tab.busy, isNull);
    expect(tab.actionError, DoctorActionError.none);

    f.pdf.shareError = StateError('boom');
    await tab.share('Share your report', () {});
    expect(tab.actionError, DoctorActionError.pdf);
    expect(f.milestones.shared, 1);

    f.pdf.shareError = Exception('User did not complete the share');
    await tab.share('Share your report', () {});
    expect(tab.actionError, DoctorActionError.none);

    await tab.print();
    expect(f.pdf.prints, 1);
  });

  test(
    'QuestionsBloc adds and removes a common question and holds at most 8',
    () async {
      await setUpDoctor();
      final qb = locator<QuestionsBloc>();
      final records = locator<RecordsBloc>();
      qb.doctor.setAgenda('My main priority is pain.');
      await qb.toggle(commonQuestions[0]);
      expect(qb.questions, [commonQuestions[0]]);
      expect(qb.priority, 'My main priority is pain.');
      expect(
        records.records.doctorNote.single.data.text,
        'My main priority is pain.\n${commonQuestions[0]}',
      );
      await qb.toggle(commonQuestions[0]);
      expect(qb.questions, isEmpty);

      for (var i = 0; i < 8; i++) {
        await qb.toggle(commonQuestions[i]);
      }
      expect(qb.full, isTrue);
      expect(await qb.toggle(commonQuestions[8]), isFalse);
      expect(qb.error, QuestionsError.full);
      expect(qb.questions, hasLength(8));
    },
  );
}
