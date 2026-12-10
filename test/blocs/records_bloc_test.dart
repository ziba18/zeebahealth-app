import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  late RecordsBloc bloc;
  var online = true;
  var delay = Duration.zero;
  int? postStatus;
  final requests = <String>[];
  var serverNotes = <Map<String, dynamic>>[];

  setUp(() async {
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    online = true;
    delay = Duration.zero;
    postStatus = null;
    requests.clear();
    serverNotes = [];
    var seq = 0;
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      requests.add('${o.method} ${o.path}');
      if (!online) return const Reply.offline();
      if (o.method == 'GET' && o.path == '/records') {
        return Reply(200, {'records': serverNotes, 'next_cursor': null});
      }
      if (o.method == 'POST' && o.path == '/records') {
        if (postStatus != null) return Reply(postStatus!, {'detail': 'no'});
        final body = o.data as Map;
        final row = {
          'id': 's${++seq}',
          'kind': body['kind'],
          'data': body['data'],
          'created_at': 'now',
        };
        serverNotes.add(row);
        return Reply(201, row);
      }
      if (o.method == 'PUT' || o.method == 'DELETE') return const Reply(204);
      return const Reply(404);
    }, delay: () => delay);
    bloc = RecordsBloc(dm);
  });
  tearDown(() async {
    bloc.dispose();
    await disposeTestStorage();
  });

  SymptomData note(String w) => SymptomData(date: '2026-09-01', words: w);

  test('load fills buckets and clears loading', () async {
    serverNotes = [
      {
        'id': 'a',
        'kind': 'symptom',
        'data': {'date': '2026-09-01', 'words': 'pain'},
        'created_at': 't',
      },
    ];
    await bloc.load('u1');
    expect(bloc.loading, isFalse);
    expect(bloc.loadedFor, 'u1');
    expect(bloc.records.symptom.single.data.words, 'pain');
    expect(bloc.stale, isFalse);
  });

  test(
    'a note saved offline is kept (pending) and sent once back online',
    () async {
      await bloc.load('u1');
      online = false;
      final rec = await bloc.create(RecordKind.symptom, note('offline note'));
      expect(rec.pending, isTrue);
      expect(bloc.records.symptom.single.pending, isTrue);
      expect(dm.outbox.read(), hasLength(1));

      online = true;
      await bloc.flushOutbox();
      expect(dm.outbox.read(), isEmpty);
      expect(bloc.records.symptom.single.pending, isFalse);
      expect(bloc.records.symptom.single.id, startsWith('s'));
      expect(serverNotes, hasLength(1));
    },
  );

  test('editing a pending note changes the queued copy', () async {
    await bloc.load('u1');
    online = false;
    final rec = await bloc.create(RecordKind.symptom, note('first'));
    await bloc.update(RecordKind.symptom, rec.id, note('edited'));
    expect((dm.outbox.read().single.data as SymptomData).words, 'edited');
    expect(bloc.records.symptom.single.data.words, 'edited');
  });

  test(
    'every kind is kept on the phone offline and sent once back online',
    () async {
      await bloc.load('u1');
      online = false;
      final med = await bloc.create(
        RecordKind.medicine,
        MedicineData(name: 'Ibuprofen'),
      );
      await bloc.savePeriodDays([
        PeriodDayData(date: '2026-09-01', isStart: true),
      ]);
      expect(med.pending, isTrue);
      expect(bloc.records.medicine.single.pending, isTrue);
      expect(bloc.records.periodDay.single.pending, isTrue);
      expect(dm.outbox.read(), hasLength(2));

      // Changing the waiting day changes the queued copy: still one record for that date.
      await bloc.savePeriodDays([
        PeriodDayData(date: '2026-09-01', isStart: true, flow: 'Heavy'),
      ]);
      expect(bloc.records.periodDay, hasLength(1));
      expect(dm.outbox.read(), hasLength(2));

      // A fresh start with no connection still shows both.
      final fresh = RecordsBloc(dm);
      await fresh.load('u1');
      expect(fresh.records.medicine.single.pending, isTrue);
      expect(fresh.records.periodDay.single.data.flow, 'Heavy');
      fresh.dispose();

      online = true;
      await bloc.flushOutbox();
      expect(dm.outbox.read(), isEmpty);
      expect(bloc.records.medicine.single.pending, isFalse);
      expect(bloc.records.periodDay.single.pending, isFalse);
      expect(bloc.records.periodDay.single.data.flow, 'Heavy');
      expect(serverNotes, hasLength(2));
    },
  );

  test(
    'a slow server never holds Save: kept on the phone, then lands',
    () async {
      await bloc.load('u1');
      bloc.saveWait = const Duration(milliseconds: 20);
      delay = const Duration(milliseconds: 120);
      final rec = await bloc.create(RecordKind.symptom, note('slow'));
      expect(rec.pending, isTrue);
      expect(bloc.records.symptom.single.pending, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(bloc.records.symptom.single.pending, isFalse);
      expect(dm.outbox.read(), isEmpty);
      expect(serverNotes, hasLength(1));
      // A screen opened on the waiting entry still finds it.
      expect(bloc.idNow(rec.id), bloc.records.symptom.single.id);
      await bloc.update(RecordKind.symptom, rec.id, note('edited after'));
      expect(bloc.records.symptom.single.data.words, 'edited after');
    },
  );

  test(
    'edited or deleted while it is on its way: the server ends up the same',
    () async {
      await bloc.load('u1');
      bloc.saveWait = const Duration(milliseconds: 20);
      delay = const Duration(milliseconds: 120);
      final a = await bloc.create(RecordKind.symptom, note('first words'));
      await bloc.update(RecordKind.symptom, a.id, note('second words'));
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(bloc.records.symptom.single.data.words, 'second words');
      expect(bloc.records.symptom.single.pending, isFalse);
      expect(requests.where((r) => r.startsWith('PUT')), hasLength(1));

      final b = await bloc.create(RecordKind.symptom, note('gone'));
      await bloc.remove(RecordKind.symptom, b.id);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(bloc.records.symptom, hasLength(1));
      expect(requests.where((r) => r.startsWith('DELETE')), hasLength(1));
      expect(dm.outbox.read(), isEmpty);
    },
  );

  test(
    'refused while she waits: the error reaches the form and nothing is kept',
    () async {
      await bloc.load('u1');
      postStatus = 422;
      await expectLater(
        bloc.create(RecordKind.symptom, note('bad')),
        throwsA(isA<ApiError>()),
      );
      expect(bloc.records.symptom, isEmpty);
      expect(dm.outbox.read(), isEmpty);
    },
  );

  test('"try later" answers never throw a waiting entry away', () async {
    await bloc.load('u1');
    online = false;
    await bloc.create(RecordKind.symptom, note('keep me'));
    online = true;
    postStatus = 429;
    await bloc.flushOutbox();
    expect(dm.outbox.read(), hasLength(1));
    expect(bloc.records.symptom.single.pending, isTrue);
    postStatus = null;
    await bloc.flushOutbox();
    expect(dm.outbox.read(), isEmpty);
    expect(bloc.records.symptom.single.pending, isFalse);
  });

  test(
    'offline start shows the phone copy (stale) plus waiting notes',
    () async {
      serverNotes = [
        {
          'id': 'a',
          'kind': 'symptom',
          'data': {'date': '2026-09-01', 'words': 'saved'},
          'created_at': 't',
        },
      ];
      await bloc.load('u1');
      await Future<void>.delayed(
        const Duration(milliseconds: 500),
      ); // cache write
      online = false;
      await bloc.create(RecordKind.symptom, note('waiting'));

      final fresh = RecordsBloc(dm);
      await fresh.load('u1');
      expect(fresh.stale, isTrue);
      expect(
        fresh.records.symptom.map((r) => r.data.words),
        containsAll(['saved', 'waiting']),
      );
      fresh.dispose();
    },
  );

  test(
    'two quick changes to the doctor note make one note with the last words',
    () async {
      await bloc.load('u1');
      delay = const Duration(milliseconds: 60);
      final first = bloc.saveDoctorNote('one question');
      final second = bloc.saveDoctorNote('two questions');
      await Future.wait([first, second]);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(bloc.records.doctorNote.single.data.text, 'two questions');
      expect(bloc.records.doctorNote.single.pending, isFalse);
      expect(serverNotes, hasLength(1));
      expect(requests.where((r) => r.startsWith('PUT')), hasLength(1));
    },
  );

  test(
    'queued entries from before other kinds were queued still load as notes',
    () {
      final old = OutboxItem.fromJson({
        'clientId': 'c-1',
        'userId': 'u1',
        'data': {'date': '2026-09-01', 'words': 'old build'},
        'queuedAt': 't',
      })!;
      expect(old.kind, RecordKind.symptom);
      expect((old.data as SymptomData).words, 'old build');
      final med = OutboxItem.fromJson(
        OutboxItem(
          clientId: 'c-2',
          userId: 'u1',
          kind: RecordKind.medicine,
          data: MedicineData(name: 'Naproxen'),
          queuedAt: 't',
        ).toJson(),
      )!;
      expect((med.data as MedicineData).name, 'Naproxen');
    },
  );

  test('offline with no copy shows the load error', () async {
    online = false;
    await bloc.load('u1');
    expect(bloc.error, contains("couldn't load"));
  });

  test('savePeriodDays upserts by date (no duplicates)', () async {
    await bloc.load('u1');
    await bloc.savePeriodDays([
      PeriodDayData(date: '2026-09-01', isStart: true),
    ]);
    await bloc.savePeriodDays([
      PeriodDayData(date: '2026-09-01', isStart: true, flow: 'Heavy'),
    ]);
    expect(bloc.records.periodDay, hasLength(1));
    expect(bloc.records.periodDay.single.data.flow, 'Heavy');
  });

  test('reset after a load clears outbox and records', () async {
    await bloc.load('u1');
    online = false;
    await bloc.create(RecordKind.symptom, note('x'));
    await bloc.reset();
    expect(bloc.records.symptom, isEmpty);
    expect(dm.outbox.read(), isEmpty);
  });
}
