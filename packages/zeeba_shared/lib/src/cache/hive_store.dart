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

class HiveStore {
  static const _keyName = 'zeeba_hive_key';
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
  Future<void> open({String? testPath}) async {
    if (testPath != null) {
      Hive.init(testPath);
    } else {
      await Hive.initFlutter();
    }
    final cipher = testPath != null ? null : await _cipher();
    Future<Box<String>> openBox(String name, {bool encrypted = true}) async {
      try {
        return await Hive.openBox<String>(
          name,
          encryptionCipher: encrypted ? cipher : null,
        );
      } catch (_) {
        // Unreadable (e.g. the key was lost with a keychain reset): start the box again rather than fail to open.
        await Hive.deleteBoxFromDisk(name);
        return Hive.openBox<String>(
          name,
          encryptionCipher: encrypted ? cipher : null,
        );
      }
    }

    cache = await openBox('zeeba_cache');
    outbox = await openBox('zeeba_outbox');
    chats = await openBox('zeeba_chats');
    prefs = await openBox('zeeba_prefs', encrypted: false);
  }

  Future<HiveAesCipher?> _cipher() async {
    // Web (design preview only) has no secure key store worth the name; leave the browser's boxes plain.
    if (kIsWeb) return null;
    try {
      var b64 = await _secure.read(key: _keyName);
      if (b64 == null) {
        b64 = base64UrlEncode(Hive.generateSecureKey());
        await _secure.write(key: _keyName, value: b64);
      }
      return HiveAesCipher(base64Url.decode(b64));
    } catch (_) {
      return null;
    }
  }
}
