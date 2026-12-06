// Port of rn_legacy/lib/offlineCache.ts.
// A copy of her account details and her records, kept on this phone so the app opens and shows what she has
// recorded when there is no connection. The server stays the source of truth: every successful load replaces
// the copy. It is removed on sign-out, account deletion and account switch.
import 'dart:convert';

import '../models/profile.dart';
import '../models/records.dart';
import 'hive_store.dart';
import 'storage_keys.dart';

class OfflineCache {
  static const _sessionKey = CacheKeys.session;
  static const _ownerKey = CacheKeys.recordsOwner;
  static String _kindKey(RecordKind kind) => CacheKeys.records(kind.wire);

  final HiveStore _hive;
  OfflineCache(this._hive);

  ({AuthUser user, Profile profile})? readSession() {
    try {
      final raw = _hive.cache.get(_sessionKey);
      if (raw == null) return null;
      final parsed = jsonDecode(raw);
      if (parsed is! Map ||
          parsed['user'] is! Map ||
          parsed['profile'] is! Map) {
        return null;
      }
      final user = AuthUser((parsed['user'] as Map).cast<String, dynamic>());
      if (user.id.isEmpty) return null;
      return (
        user: user,
        profile: Profile((parsed['profile'] as Map).cast<String, dynamic>()),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> writeSession(AuthUser user, Profile profile) async {
    try {
      await _hive.cache.put(
        _sessionKey,
        jsonEncode({'user': user.toJson(), 'profile': profile.toJson()}),
      );
    } catch (_) {}
  }

  /// Her records as last seen, or null when this phone holds no copy for this account.
  Buckets? readRecords(String userId) {
    try {
      if (_hive.cache.get(_ownerKey) != userId) return null;
      final lists = <RecordKind, List<Rec<RecordData>>>{};
      for (final kind in RecordKind.values) {
        final raw = _hive.cache.get(_kindKey(kind));
        final parsed = raw == null ? const [] : jsonDecode(raw);
        lists[kind] = [
          if (parsed is List)
            for (final row in parsed.whereType<Map>())
              recFromJson(kind, row.cast<String, dynamic>()),
        ];
      }
      return Buckets.fromLists(lists);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeRecords(String userId, Buckets buckets) async {
    try {
      await _hive.cache.putAll({
        _ownerKey: userId,
        for (final kind in RecordKind.values)
          _kindKey(kind): jsonEncode([
            for (final r in buckets.of(kind)) r.toJson(),
          ]),
      });
    } catch (_) {
      // storage full or unavailable: nothing is lost, the server has the records
    }
  }

  Future<void> clearRecords() async {
    try {
      await _hive.cache.deleteAll(
        _hive.cache.keys
            .where((k) => '$k'.startsWith(CacheKeys.recordsPrefix))
            .toList(),
      );
    } catch (_) {}
  }

  /// Sign-out, account deletion, a rejected session: nothing of hers stays on the phone.
  Future<void> clear() async {
    try {
      await _hive.cache.clear();
    } catch (_) {}
  }
}
