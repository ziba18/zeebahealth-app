import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:zeeba_shared/src/cache/hive_box_manager.dart';

void main() {
  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('zeeba_hive_mgr_');
    Hive.init(tmp.path);
  });
  tearDown(() async {
    await Hive.close();
    tmp.deleteSync(recursive: true);
  });

  test('getBox opens a box, then hands back the same open one', () async {
    final first = await HiveBoxManager.getBox<String>('b');
    await first.put('k', 'v');
    final second = await HiveBoxManager.getBox<String>('b');
    expect(identical(first, second), isTrue);
    expect(second.get('k'), 'v');
  });

  test('getBox opens a closed box again with what it held', () async {
    final first = await HiveBoxManager.getBox<String>('b');
    await first.put('k', 'v');
    await HiveBoxManager.closeBox(first);
    expect(first.isOpen, isFalse);
    await HiveBoxManager.closeBox(first); // already closed: nothing happens
    expect((await HiveBoxManager.getBox<String>('b')).get('k'), 'v');
  });

  test('withBox runs the operation and leaves the box open', () async {
    final n = await HiveBoxManager.withBox<int, String>('b', (box) async {
      await box.put('k', 'v');
      return box.length;
    });
    expect(n, 1);
    expect(Hive.isBoxOpen('b'), isTrue);
  });

  test(
    'a box that cannot be read still throws, for the caller to decide',
    () async {
      final key = List<int>.generate(32, (i) => i);
      final box = await HiveBoxManager.getBox<String>(
        'e',
        cipher: HiveAesCipher(key),
      );
      await box.put('k', 'v');
      await HiveBoxManager.closeBox(box);
      final other = HiveAesCipher(List<int>.generate(32, (i) => 255 - i));
      await expectLater(
        HiveBoxManager.getBox<String>('e', cipher: other),
        throwsA(isA<HiveError>()),
      );
    },
  );
}
