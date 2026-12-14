// The one door to data (blueprint: UI → Bloc → DataManager → Dio + Hive). Blocs never touch Dio or Hive.
// Port of the network/storage parts of rn_legacy/stores/recordsStore.ts, authStore.ts and lib/api.ts.
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show CancelToken;

import '../cache/hive_store.dart';
import '../cache/offline_cache.dart';
import '../cache/outbox.dart';
import '../env.dart';
import '../models/profile.dart';
import '../models/records.dart';
import '../network/api_client.dart';
import '../network/api_error.dart';
import '../network/token_store.dart';
import '../preview/seed.dart';

/// One row from `/records`.
class ServerRecord {
  final String id;
  final RecordKind kind;
  final RecordData data;
  final String createdAt;
  ServerRecord(this.id, this.kind, this.data, this.createdAt);

  static ServerRecord? fromJson(Map<String, dynamic> j) {
    final kind = RecordKind.fromWire(j['kind'] as String? ?? '');
    if (kind == null || j['data'] is! Map) {
      return null; // a kind this build does not know
    }
    return ServerRecord(
      j['id'] as String,
      kind,
      recordDataFromJson(kind, (j['data'] as Map).cast<String, dynamic>()),
      j['created_at'] as String? ?? '',
    );
  }

  Rec<RecordData> toRec() =>
      recFor(kind, id: id, data: data, createdAt: createdAt);
}

typedef SignedIn = ({String token, AuthUser user, Profile profile});

class DataManager {
  final HiveStore hive;
  late final TokenStore tokens = TokenStore(hive);
  late final ApiClient api = ApiClient(tokens);
  late final OfflineCache offlineCache = OfflineCache(hive);
  late final Outbox outbox = Outbox(hive);

  DataManager(this.hive);

  /// Opens local storage. Call once at bootstrap, before anything reads data.
  static Future<DataManager> create() async {
    final hive = HiveStore();
    await hive.open();
    return DataManager(hive);
  }

  set onSessionExpired(void Function() cb) => api.onSessionExpired = cb;

  void warmBackend() {
    if (!SharedEnv.isPreview) api.warm();
  }

  // ---------- small on-phone settings (was AsyncStorage keys) ----------
  String? pref(String key) => hive.prefs.get(key);
  Future<void> setPref(String key, String? value) async {
    try {
      value == null
          ? await hive.prefs.delete(key)
          : await hive.prefs.put(key, value);
    } catch (_) {}
  }

  // ---------- chats (kept on this phone only) ----------
  List<dynamic>? readChats(String userId) {
    final raw = hive.chats.get(userId);
    if (raw == null) return null;
    try {
      final parsed = jsonDecode(raw);
      return parsed is List ? parsed : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeChats(String userId, List<dynamic> chats) async {
    if (SharedEnv.isPreview) return;
    try {
      await hive.chats.put(userId, jsonEncode(chats));
    } catch (_) {}
  }

  Future<void> deleteChats(String userId) async {
    try {
      await hive.chats.delete(userId);
    } catch (_) {}
  }

  /// `POST /chat` (Today chat; backend/app/routers/chat.py). Body `{"messages": [{"role": "user"|"assistant",
  /// "content": "…"}]}`, at most 20 (MAX_MESSAGES), user first and user last, each content non-blank and at
  /// most 2000 characters. Answers `{"reply": "…"}`. Only the words go: never a file, a filename or who she is.
  /// Throws ApiError (429 = rate limit / daily quota).
  Future<String> sendChat(
    List<({String role, String content})> messages, {
    CancelToken? cancel,
  }) async {
    final res =
        await api.post('/chat', {
              'messages': [
                for (final m in messages)
                  {'role': m.role, 'content': m.content},
              ],
            }, cancel)
            as Map;
    return '${res['reply'] ?? ''}';
  }

  // ---------- auth ----------
  Future<SignedIn> _signedIn(dynamic tokensJson) async {
    final t = (tokensJson as Map).cast<String, dynamic>();
    await tokens.save(
      t['access_token'] as String,
      t['refresh_token'] as String,
    );
    final res = await Future.wait([api.get('/auth/me'), api.get('/me')]);
    return (
      token: t['access_token'] as String,
      user: AuthUser((res[0] as Map).cast<String, dynamic>()),
      profile: Profile((res[1] as Map).cast<String, dynamic>()),
    );
  }

  Future<SignedIn> login(String email, String password) async => _signedIn(
    await api.post('/auth/login', {'email': email, 'password': password}),
  );

  Future<SignedIn> register(
    String email,
    String password, [
    String? displayName,
  ]) async => _signedIn(
    await api.post('/auth/register', {
      'email': email,
      'password': password,
      'display_name': ?displayName,
    }),
  );

  Future<SignedIn> loginWithApple(
    String idToken, [
    String? displayName,
  ]) async => _signedIn(
    await api.post('/auth/apple', {
      'id_token': idToken,
      'display_name': ?displayName,
    }),
  );

  Future<SignedIn> loginWithGoogle(
    String idToken, {
    String? displayName,
    String? accessToken,
  }) async => _signedIn(
    await api.post('/auth/google', {
      'id_token': idToken,
      'display_name': ?displayName,
      'access_token': ?accessToken,
    }),
  );

  /// Finish "forgot password": the emailed code plus a new password signs her in.
  Future<SignedIn> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async => _signedIn(
    await api.post('/auth/reset-password', {
      'email': email,
      'code': code,
      'new_password': newPassword,
    }),
  );

  /// Who the saved token belongs to (launch check).
  Future<({AuthUser user, Profile profile})> fetchSession({
    Duration? timeout,
  }) async {
    final res = await Future.wait([
      api.get('/auth/me', timeout: timeout),
      api.get('/me', timeout: timeout),
    ]);
    return (
      user: AuthUser((res[0] as Map).cast<String, dynamic>()),
      profile: Profile((res[1] as Map).cast<String, dynamic>()),
    );
  }

  Future<Profile> fetchProfile() async =>
      Profile((await api.get('/me') as Map).cast<String, dynamic>());

  /// `PATCH /me` with server (snake_case) fields; returns the updated profile.
  Future<Profile> updateProfile(Map<String, dynamic> changes) async =>
      Profile((await api.patch('/me', changes) as Map).cast<String, dynamic>());

  Future<void> deleteAccount() async => api.delete('/me');

  /// Drops everything of hers kept on this phone (tokens, records copy, outbox). Chats and settings that
  /// belong to her are removed by their blocs.
  Future<void> wipeLocal() async {
    await outbox.clear();
    await offlineCache.clear();
    await tokens.clear();
  }

  // ---------- records ----------
  int _localSeq = 0;

  /// Preview only: set to true to see the failed-save (offline) state.
  bool previewOffline = false;

  /// Every record, oldest first. The server sends pages; keep asking until there is no next page.
  /// Preview: Sam's seed records.
  Future<Buckets> listRecords() async {
    if (SharedEnv.isPreview) {
      return SharedEnv.previewRecent ? sampleBucketsWithRecent() : sampleBuckets();
    }
    final lists = {for (final k in RecordKind.values) k: <Rec<RecordData>>[]};
    String? after;
    do {
      final page =
          await api.get(
                after != null
                    ? '/records?after=${Uri.encodeQueryComponent(after)}'
                    : '/records',
              )
              as Map;
      for (final row in (page['records'] as List).whereType<Map>()) {
        final r = ServerRecord.fromJson(row.cast<String, dynamic>());
        if (r != null) lists[r.kind]!.add(r.toRec());
      }
      after = page['next_cursor'] as String?;
    } while (after != null);
    return Buckets.fromLists(lists);
  }

  Future<Rec<RecordData>> createRecord(RecordKind kind, RecordData data) async {
    if (SharedEnv.isPreview) {
      if (previewOffline) throw 'offline';
      return recFor(
        kind,
        id: 'local-${DateTime.now().millisecondsSinceEpoch}-${++_localSeq}',
        data: data,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );
    }
    final row =
        await api.post('/records', {'kind': kind.wire, 'data': data.toJson()})
            as Map;
    return ServerRecord.fromJson(row.cast<String, dynamic>())!.toRec();
  }

  Future<void> updateRecord(String id, RecordData data) async {
    if (SharedEnv.isPreview) return;
    await api.put('/records/$id', {'data': data.toJson()});
  }

  Future<void> deleteRecord(String id) async {
    if (SharedEnv.isPreview) return;
    await api.delete('/records/$id');
  }

  /// Any other endpoint (consent, verify email, friends, …): decoded JSON.
  Future<dynamic> get(String path, {Duration? timeout}) =>
      api.get(path, timeout: timeout);
  Future<dynamic> post(String path, [Object? body]) => api.post(path, body);
  Future<dynamic> put(String path, Object body) => api.put(path, body);
  Future<dynamic> patch(String path, Object body) async {
    // Design preview: there is no server, so a change to her own profile simply succeeds and the set-up
    // questions can be walked through. Nothing is kept.
    if (SharedEnv.isPreview && path == '/me') {
      return <String, dynamic>{
        ...previewProfile.json,
        if (body is Map) ...body.cast<String, dynamic>(),
      };
    }
    return api.patch(path, body);
  }
  Future<dynamic> delete(String path) => api.delete(path);

  static bool isOffline(Object e) => isOfflineError(e);
}
