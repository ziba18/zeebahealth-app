// Port of rn_legacy/lib/outbox.ts.
// Outbox for new entries: every new record is written here first, then sent. A save therefore never waits on
// the connection, and an entry made with no connection is sent when the app is back online. Each item carries
// a client id and is sent once at a time; there is no server-side idempotency key yet, so a crash between a
// successful send and removing it from the queue could send it again. Cleared on sign-out. Any kind of record
// is queued (10 Dec 2026; before that only symptom notes were, and items from then carry no `kind`).
import 'dart:convert';
import 'dart:math';

import '../models/records.dart';
import 'hive_store.dart';

const pendingPrefix = 'pending-';

class OutboxItem {
  final String clientId;
  final String userId;
  final RecordKind kind;
  final RecordData data;
  final String queuedAt;
  const OutboxItem({
    required this.clientId,
    required this.userId,
    required this.data,
    required this.queuedAt,
    this.kind = RecordKind.symptom,
  });

  OutboxItem withData(RecordData d) => OutboxItem(
    clientId: clientId,
    userId: userId,
    kind: kind,
    data: d,
    queuedAt: queuedAt,
  );

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'userId': userId,
    'kind': kind.wire,
    'data': data.toJson(),
    'queuedAt': queuedAt,
  };

  static OutboxItem? fromJson(Map<String, dynamic> j) {
    if (j['clientId'] is! String ||
        j['userId'] is! String ||
        j['data'] is! Map) {
      return null;
    }
    // Items queued before 10 Dec 2026 have no kind: they are symptom notes.
    final kind = j['kind'] is String
        ? RecordKind.fromWire(j['kind'] as String)
        : RecordKind.symptom;
    if (kind == null) return null;
    return OutboxItem(
      clientId: j['clientId'] as String,
      userId: j['userId'] as String,
      kind: kind,
      data: recordDataFromJson(
        kind,
        (j['data'] as Map).cast<String, dynamic>(),
      ),
      queuedAt: j['queuedAt'] as String? ?? '',
    );
  }
}

class Outbox {
  // One Hive entry per note, keyed by client id. Hive keeps keys sorted, and a client id starts with the time
  // it was made (fixed-width base 36), so reading the values gives the queue in the order the notes were saved.
  final HiveStore _hive;
  Outbox(this._hive);

  final _rand = Random();

  List<OutboxItem> read() {
    try {
      return [
        for (final raw in _hive.outbox.values)
          ?OutboxItem.fromJson(
            (jsonDecode(raw) as Map).cast<String, dynamic>(),
          ),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> enqueue(OutboxItem item) async {
    try {
      if (!_hive.outbox.containsKey(item.clientId)) {
        await _hive.outbox.put(item.clientId, jsonEncode(item.toJson()));
      }
    } catch (_) {
      // storage unavailable: the note stays in memory for this session only
    }
  }

  /// One queued entry, or null once it has been sent or removed.
  OutboxItem? get(String clientId) {
    try {
      final raw = _hive.outbox.get(clientId);
      if (raw == null) return null;
      return OutboxItem.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Replace a queued entry's data, keeping its place and client id.
  Future<bool> replace(String clientId, RecordData data) async {
    final raw = _hive.outbox.get(clientId);
    if (raw == null) return false;
    final item = OutboxItem.fromJson(
      (jsonDecode(raw) as Map).cast<String, dynamic>(),
    );
    if (item == null) return false;
    await _hive.outbox.put(clientId, jsonEncode(item.withData(data).toJson()));
    return true;
  }

  Future<void> dequeue(String clientId) async {
    try {
      await _hive.outbox.delete(clientId);
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await _hive.outbox.clear();
    } catch (_) {}
  }

  String newClientId() =>
      'c-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}-${_rand.nextInt(1 << 30).toRadixString(36)}';
}
