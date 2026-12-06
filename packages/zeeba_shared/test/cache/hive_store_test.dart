import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:zeeba_shared/src/cache/hive_store.dart';

void main() {
  late Directory tmp;
  final keyA = List<int>.generate(32, (i) => i);
  final keyB = List<int>.generate(32, (i) => 255 - i);

  setUp(() => tmp = Directory.systemTemp.createTempSync('zeeba_hive_'));
  tearDown(() async {
    await Hive.close();
    tmp.deleteSync(recursive: true);
  });

  Future<HiveStore> open(List<int> key, {required bool isNew}) async {
    final store = HiveStore();
    await store.open(testPath: tmp.path, testKey: (key: key, isNew: isNew));
    return store;
  }

  test('the same key reads back what was written', () async {
    final first = await open(keyA, isNew: true);
    await first.outbox.put('n1', 'note');
    await first.prefs.put('tour', 'seen');
    await Hive.close();

    final second = await open(keyA, isNew: false);
    expect(second.outbox.get('n1'), 'note');
    expect(second.prefs.get('tour'), 'seen');
  });

  test(
    'a new key starts the encrypted boxes again and keeps the plain one',
    () async {
      final first = await open(keyA, isNew: true);
      await first.cache.put('me', 'x');
      await first.prefs.put('tour', 'seen');
      await Hive.close();

      final second = await open(keyB, isNew: true);
      expect(second.cache.isEmpty, isTrue);
      expect(second.prefs.get('tour'), 'seen');
      await second.cache.put('me', 'y');
      await Hive.close();

      expect((await open(keyB, isNew: false)).cache.get('me'), 'y');
    },
  );

  test(
    'a wrong key that is not new still opens, with the box started again',
    () async {
      final first = await open(keyA, isNew: true);
      await first.chats.put('c', 'x');
      await Hive.close();

      final second = await open(keyB, isNew: false);
      expect(second.chats.isEmpty, isTrue);
    },
  );
}
