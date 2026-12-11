import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/capture_sheet_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/save_moment_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;
  late RecordsBloc records;
  late CaptureBloc capture;
  late SaveMomentBloc moment;
  var online = true;
  final posted = <Map<String, dynamic>>[];

  setUp(() async {
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    online = true;
    posted.clear();
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      if (o.method == 'POST' && o.path == '/records') {
        if (!online) return const Reply.offline();
        final body = (o.data as Map).cast<String, dynamic>();
        posted.add(body);
        return Reply(201, {
          'id': 'n${posted.length}',
          'kind': body['kind'],
          'data': body['data'],
          'created_at': 'now',
        });
      }
      return const Reply(200, {'records': [], 'next_cursor': null});
    });
    records = RecordsBloc(dm);
    await records.load('u1');
    capture = CaptureBloc(dm)
      ..openCapture(const CaptureOptions(mode: CaptureMode.type));
    moment = SaveMomentBloc(dm);
  });
  tearDown(() async {
    records.dispose();
    capture.dispose();
    moment.dispose();
    await disposeTestStorage();
  });

  CaptureSheetBloc bloc([
    CaptureOptions o = const CaptureOptions(mode: CaptureMode.type),
  ]) => CaptureSheetBloc(dm, records, capture, moment, o);

  test('applyOther: a number answers strength; "since …" is how long, never when; impacts keep her words', () {
    final d = emptyDraft('2026-09-24').copyWith(strengthText: 'Not sure');
    final s = applyOther(Question.strength, 'about 8', d);
    expect(s.worst, 8);
    expect(s.strengthText, isNull);
    expect(
      applyOther(Question.when, 'since Tuesday', d).duration,
      'since Tuesday',
    );
    expect(applyOther(Question.when, 'mornings', d).when, 'mornings');
    final i = applyOther(
      Question.impact,
      'missed a wedding',
      d.copyWith(impacts: ['Nothing today']),
    );
    expect(i.impacts, ['missed a wedding']);
    expect(i.stoppedWords, 'missed a wedding');
  });

  test('firstFilledField opens the first row Zeeba Health filled in (her words last)', () {
    expect(firstFilledField(emptyDraft('d')), NotedField.words);
    expect(
      firstFilledField(emptyDraft('d').copyWith(worst: 5)),
      NotedField.strength,
    );
    expect(
      firstFilledField(
        emptyDraft('d').copyWith(zones: ['Lower back'], worst: 5),
      ),
      NotedField.where,
    );
  });

  test('continue pre-fills only from her words and asks only for the gaps', () {
    final b = bloc()..setWords('My lower back hurts, 6 out of 10');
    b.continueFromCapture();
    expect(b.draft.zones, ['Lower back']);
    expect(b.draft.worst, 6);
    expect(b.questions, [Question.when, Question.impact]);
    expect(b.stage, CaptureStage.questions);
    b.chooseEscape(Question.when, 'Not sure');
    expect(b.draft.when, 'Not sure');
    b.chooseEscape(Question.impact, 'Skip'); // Skip saves nothing
    expect(b.draft.impacts, isEmpty);
    expect(b.stage, CaptureStage.review);
    b.dispose();
  });

  test('requestClose with words asks first; without words it closes', () {
    final b = bloc()..setWords('x');
    b.requestClose();
    expect(b.confirmClose, isTrue);
    expect(capture.open, isTrue);
    b.keepEditing();
    b.setWords('');
    b.requestClose();
    expect(capture.open, isFalse);
    b.dispose();
  });

  test(
    'save sends the note, closes the sheet and hands the save moment over',
    () async {
      final b = bloc()..setWords('  Cramps, 9 out of 10  ');
      b.continueFromCapture();
      final r = await b.save(failedMessage: 'failed');
      expect(r, isNotNull);
      expect(r!.hard, isTrue);
      expect(r.pending, isFalse);
      expect(r.notes, 1);
      final data = posted.single['data'] as Map;
      expect(data['words'], 'Cramps, 9 out of 10');
      expect(data['source'], 'typed');
      expect(data['worst'], 9);
      expect(capture.open, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(moment.flight?.value, 9);
      moment.flightDone(true);
      expect(moment.doctorBump.value, 1);
      b.dispose();
    },
  );

  test('offline save is kept in the outbox, pending', () async {
    online = false;
    final b = bloc()..setWords('Headache');
    final r = await b.save(failedMessage: 'failed');
    expect(r!.pending, isTrue);
    expect((dm.outbox.read().single.data as SymptomData).words, 'Headache');
    expect(records.records.symptom.single.pending, isTrue);
    b.dispose();
  });
}
