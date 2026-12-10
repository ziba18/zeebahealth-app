import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  setUp(() async => dm = await testDataManager());
  tearDown(disposeTestStorage);

  SymptomData note(String words) =>
      SymptomData(date: '2026-09-01', words: words);

  test('outbox keeps queue order, replaces in place, dequeues', () async {
    final ids = <String>[];
    for (final w in ['a', 'b', 'c']) {
      final id = dm.outbox.newClientId();
      ids.add(id);
      await dm.outbox.enqueue(
        OutboxItem(clientId: id, userId: 'u', data: note(w), queuedAt: 't'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(dm.outbox.read().map((i) => (i.data as SymptomData).words), [
      'a',
      'b',
      'c',
    ]);
    expect(await dm.outbox.replace(ids[1], note('B')), isTrue);
    expect(dm.outbox.read().map((i) => (i.data as SymptomData).words), [
      'a',
      'B',
      'c',
    ]);
    await dm.outbox.dequeue(ids[0]);
    expect(dm.outbox.read().map((i) => (i.data as SymptomData).words), [
      'B',
      'c',
    ]);
    expect(await dm.outbox.replace('missing', note('x')), isFalse);
  });

  test('enqueue is idempotent per client id', () async {
    final item = OutboxItem(
      clientId: 'c-1',
      userId: 'u',
      data: note('a'),
      queuedAt: 't',
    );
    await dm.outbox.enqueue(item);
    await dm.outbox.enqueue(item);
    expect(dm.outbox.read(), hasLength(1));
  });

  test('offline cache round-trips records and is per account', () async {
    final b = const Buckets().withKind(RecordKind.symptom, [
      Rec<SymptomData>(
        id: '1',
        data: note('pain')..zones = ['Lower tummy'],
        createdAt: 't',
      ),
    ]);
    await dm.offlineCache.writeRecords('u1', b);
    final back = dm.offlineCache.readRecords('u1')!;
    expect(back.symptom.single.data.zones, ['Lower tummy']);
    expect(dm.offlineCache.readRecords('someone-else'), isNull);
    await dm.offlineCache.clearRecords();
    expect(dm.offlineCache.readRecords('u1'), isNull);
  });

  test('offline cache session round-trip and clear', () async {
    await dm.offlineCache.writeSession(
      const AuthUser({'id': 'u1', 'email': 'a@b.c'}),
      const Profile({'id': 'u1', 'display_name': 'Sam'}),
    );
    expect(dm.offlineCache.readSession()!.profile.displayName, 'Sam');
    await dm.offlineCache.clear();
    expect(dm.offlineCache.readSession(), isNull);
  });

  test(
    'a fresh install drops tokens left in the keychain by a previous install',
    () async {
      await disposeTestStorage();
      dm = await testDataManager(
        secure: {'zeeba_access_token': 'stale', 'zeeba_refresh_token': 'stale'},
      );
      expect(await dm.tokens.storedAccessToken(), isNull);
      await dm.tokens.save('a', 'r');
      expect(await dm.tokens.storedAccessToken(), 'a'); // marker now set: kept
    },
  );

  test('records keep unknown fields when edited', () {
    final d = SymptomData.fromJson({
      'date': '2026-09-01',
      'words': 'x',
      'futureField': 42,
      'stopped': null,
    });
    d.words = 'y';
    expect(d.toJson()['futureField'], 42);
    expect(d.toJson()['words'], 'y');
    expect(d.toJson().containsKey('stopped'), isTrue);
  });
}
