// Port of rn_legacy/lib/outbox.ts.
// Offline outbox for symptom notes: a save that fails for want of a connection is kept on the phone and sent
// when the app is back online. Each item carries a client id and flushes run one at a time, so the phone
// sends a note once; there is no server-side idempotency key yet, so a crash between a successful send and
// removing it from the queue could send it again. Cleared on sign-out. Only symptom notes are queued.
import 'dart:convert';
import 'dart:math';

import '../models/records.dart';
import 'hive_store.dart';

const pendingPrefix = 'pending-';

class OutboxItem {
  final String clientId;
  final String userId;
  final SymptomData data;
  final String queuedAt;
  const OutboxItem({
    required this.clientId,
    required this.userId,
    required this.data,
    required this.queuedAt,
  });

  OutboxItem withData(SymptomData d) => OutboxItem(
    clientId: clientId,
    userId: userId,
    data: d,
    queuedAt: queuedAt,
  );

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'userId': userId,
    'data': data.toJson(),
    'queuedAt': queuedAt,
  };

  static OutboxItem? fromJson(Map<String, dynamic> j) {
    if (j['clientId'] is! String || j['userId'] is! String || j['data'] is! Map)
      return null;
    return OutboxItem(
      clientId: j['clientId'] as String,
      userId: j['userId'] as String,
      data: SymptomData.fromJson((j['data'] as Map).cast<String, dynamic>()),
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
          if (OutboxItem.fromJson(
                (jsonDecode(raw) as Map).cast<String, dynamic>(),
              )
              case final item?)
            item,
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> enqueue(OutboxItem item) async {
    try {
      if (!_hive.outbox.containsKey(item.clientId))
        await _hive.outbox.put(item.clientId, jsonEncode(item.toJson()));
    } catch (_) {
      // storage unavailable: the note stays in memory for this session only
    }
  }

  /// Replace a queued note's data, keeping its place and client id.
  Future<bool> replace(String clientId, SymptomData data) async {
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
