// Access + refresh tokens (port of the token half of rn_legacy/lib/api.ts).
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../cache/hive_store.dart';
import '../cache/storage_keys.dart';

class TokenStore {
  // This device only: tokens are not carried to another phone by a backup restore. On web (design preview
  // only) flutter_secure_storage falls back to browser storage.
  static const _secure = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static const _accessKey = SecureKeys.accessToken;
  static const _refreshKey = SecureKeys.refreshToken;

  // Keychain items can outlive an uninstall on iOS, while the app's Hive boxes are wiped with the app. A
  // marker kept in Hive tells a fresh install from an update, so a reinstalled app never wakes up signed in
  // as the previous user.
  static const _installMarker = PrefKeys.installMarker;

  final HiveStore _hive;
  TokenStore(this._hive);

  Future<String?> _read(String key) async {
    try {
      return await _secure.read(key: key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _dropTokensFromPreviousInstall() async {
    if (kIsWeb) return;
    try {
      if (_hive.prefs.get(_installMarker) != null) return;
      await clear();
      await _hive.prefs.put(_installMarker, '1');
    } catch (_) {}
  }

  /// The saved access token, checking first that it was not left behind by a previous install.
  Future<String?> storedAccessToken() async {
    await _dropTokensFromPreviousInstall();
    return _read(_accessKey);
  }

  Future<String?> get access => _read(_accessKey);
  Future<String?> get refresh => _read(_refreshKey);

  Future<void> save(String access, String refresh) async {
    await Future.wait([
      _secure.write(key: _accessKey, value: access),
      _secure.write(key: _refreshKey, value: refresh),
    ]);
  }

  Future<void> clear() async {
    try {
      await Future.wait([
        _secure.delete(key: _accessKey),
        _secure.delete(key: _refreshKey),
      ]);
    } catch (_) {}
  }
}
