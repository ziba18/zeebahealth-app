import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  late RecordsBloc bloc;
  var online = true;
  var serverNotes = <Map<String, dynamic>>[];

  setUp(() async {
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    online = true;
    serverNotes = [];
    var seq = 0;
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      if (!online) return const Reply.offline();
      if (o.method == 'GET' && o.path == '/records') {
        return Reply(200, {'records': serverNotes, 'next_cursor': null});
      }
      if (o.method == 'POST' && o.path == '/records') {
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
    });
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
    expect(dm.outbox.read().single.data.words, 'edited');
    expect(bloc.records.symptom.single.data.words, 'edited');
  });

  test(
    'other kinds are not queued offline: the error reaches the caller',
    () async {
      await bloc.load('u1');
      online = false;
      await expectLater(
        bloc.create(RecordKind.medicine, MedicineData(name: 'Ibuprofen')),
        throwsA(isA<ApiError>()),
      );
      expect(dm.outbox.read(), isEmpty);
    },
  );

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
