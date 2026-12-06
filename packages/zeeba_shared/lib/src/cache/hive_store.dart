// The phone's own storage, in Hive boxes (was AsyncStorage). Opened once at bootstrap.
//   cache   her account details + records for offline use (offline_cache.dart)
//   outbox  symptom notes waiting to be sent (outbox.dart)
//   chats   Today chats, kept on this phone only
//   prefs   small settings (period tool choice, tour seen, install marker, …)
// The boxes that hold health data are encrypted with a key kept in the secure store (keychain / keystore).
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'hive_box_manager.dart';
import 'storage_keys.dart';

class HiveStore {
  static const _secure = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  late final Box<String> cache;
  late final Box<String> outbox;
  late final Box<String> chats;
  late final Box<String> prefs;

  /// [testPath]: tests open plain boxes in a temporary folder (no plugins, no key store).
  /// [testKey]: tests that need encrypted boxes pass the key themselves, and whether it was only just made.
  Future<void> open({
    String? testPath,
    ({List<int> key, bool isNew})? testKey,
  }) async {
    if (testPath != null) {
      Hive.init(testPath);
    } else {
      await Hive.initFlutter();
    }
    final HiveAesCipher? cipher;
    final bool keyIsNew;
    if (testKey != null) {
      cipher = HiveAesCipher(testKey.key);
      keyIsNew = testKey.isNew;
    } else if (testPath != null) {
      cipher = null;
      keyIsNew = false;
    } else {
      (cipher, keyIsNew) = await _cipher();
    }
    Future<Box<String>> openBox(String name, {bool encrypted = true}) async {
      final boxCipher = encrypted ? cipher : null;
      // A key made a moment ago cannot read a box written with an earlier one (the key store was reset, or the
      // app is now signed by another team and can no longer see the old key). Start the box again up front,
      // so opening it does not throw at all.
      if (boxCipher != null && keyIsNew) {
        try {
          await Hive.deleteBoxFromDisk(name);
        } catch (_) {}
      }
      try {
        return await HiveBoxManager.getBox<String>(name, cipher: boxCipher);
      } catch (_) {
        // Unreadable for any other reason (a damaged file): start the box again rather than fail to open.
        await Hive.deleteBoxFromDisk(name);
        return HiveBoxManager.getBox<String>(name, cipher: boxCipher);
      }
    }

    cache = await openBox(HiveBoxes.cache);
    outbox = await openBox(HiveBoxes.outbox);
    chats = await openBox(HiveBoxes.chats);
    prefs = await openBox(HiveBoxes.prefs, encrypted: false);
  }

  /// The boxes' key, and whether it was made just now (true = nothing on disk can have been written with it).
  Future<(HiveAesCipher?, bool)> _cipher() async {
    // Web (design preview only) has no secure key store worth the name; leave the browser's boxes plain.
    if (kIsWeb) return (null, false);
    try {
      var b64 = await _secure.read(key: SecureKeys.hiveKey);
      final isNew = b64 == null;
      if (b64 == null) {
        b64 = base64UrlEncode(Hive.generateSecureKey());
        await _secure.write(key: SecureKeys.hiveKey, value: b64);
      }
      return (HiveAesCipher(base64Url.decode(b64)), isNew);
    } catch (_) {
      return (null, false);
    }
  }
}
