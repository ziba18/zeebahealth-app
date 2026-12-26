// App-wide (singleton in the locator). Port of rn_legacy/stores/recordsStore.ts.
// Views read it with `context.select((RecordsBloc b) => b.records)`; page blocs get it injected.
import 'dart:async';
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

/// The copy kept on the phone holds only what the server has confirmed; entries still waiting live in the outbox.
Buckets _withoutPending(Buckets b) {
  var out = b;
  for (final k in RecordKind.values) {
    if (b.of(k).any((r) => r.pending)) {
      out = out.withKind(k, b.of(k).where((r) => !r.pending).toList());
    }
  }
  return out;
}

/// The server said no in a way that waiting can fix (signed out, consent not recorded yet, too many requests):
/// a queued entry is kept for the next try, never thrown away.
bool _retryLater(Object e) =>
    e is ApiError && const {401, 403, 408, 425, 429}.contains(e.status);

String _same(RecordData d) => jsonEncode(d.toJson());

/// What one send of a queued entry came to. [rec]: the server has it. [kept]: still queued for another try.
/// Neither: the server refused it for good and it was taken off the queue. [error]: why it was not sent.
typedef _Sent = ({Rec<RecordData>? rec, bool kept, Object? error});

class RecordsBloc extends BaseBloc {
  RecordsBloc(super.dataManager);

  Buckets records = const Buckets();

  /// User id the data belongs to.
  String? loadedFor;
  String error = '';

  /// True while the screen shows the copy kept on this phone because the server could not be reached.
  bool stale = false;

  /// How long a save waits for the server to confirm. After that the entry is already safe on this phone, so
  /// she is told so and it is sent in the background: Save never hangs on a slow or blocked connection.
  Duration saveWait = const Duration(seconds: 4);

  bool _flushing = false;
  bool _flushAgain = false;
  Timer? _cacheTimer;

  /// Entries being sent right now, by client id (each is sent once at a time).
  final _sending = <String, Future<_Sent>>{};

  /// The server id an entry got once it was sent, by the id it had while waiting. A screen opened on the
  /// waiting entry keeps working after the id changes under it.
  final _sentAs = <String, String>{};

  /// The id [id] goes by now (itself, unless it was a waiting entry that has since been sent).
  String idNow(String id) => _sentAs[id] ?? id;

  void _setRecords(Buckets b) {
    records = b;
    notify();
    // Keep the phone's copy in step with every change she makes, so an offline start shows them.
    if (SharedEnv.isPreview || loadedFor == null) return;
    _cacheTimer?.cancel();
    _cacheTimer = Timer(const Duration(milliseconds: 400), () {
      final owner = loadedFor;
      if (owner != null) {
        unawaited(
          dataManager.offlineCache.writeRecords(
            owner,
            _withoutPending(records),
          ),
        );
      }
    });
  }

  Rec<RecordData> _pendingRec(OutboxItem i) => recFor(
    i.kind,
    id: pendingPrefix + i.clientId,
    data: i.data,
    createdAt: i.queuedAt,
    pending: true,
  );

  /// Entries still waiting in the outbox stay on screen, marked pending, until they are sent.
  (Buckets, int) _addWaiting(Buckets b, String userId) {
    final waiting = dataManager.outbox
        .read()
        .where((i) => i.userId == userId)
        .toList();
    var out = b;
    for (final i in waiting) {
      out = out.withKind(i.kind, [...out.of(i.kind), _pendingRec(i)]);
    }
    return (out, waiting.length);
  }

  /// `quiet` refreshes in the background: no loading state, and a failure leaves what is on screen alone.
  Future<void> load(String userId, {bool quiet = false}) async {
    quiet = quiet && loadedFor == userId;
    if (!quiet) {
      error = '';
      loading = true;
    }
    try {
      var buckets = await dataManager.listRecords();
      // The preview has no server to keep what was saved in the first conversation or since: carry it over.
      if (SharedEnv.isPreview) {
        for (final k in RecordKind.values) {
          final mine = records.of(k).where((r) => r.id.startsWith('local-'));
          if (mine.isNotEmpty) {
            buckets = buckets.withKind(k, [...buckets.of(k), ...mine]);
          }
        }
      }
      if (!SharedEnv.isPreview) {
        unawaited(dataManager.offlineCache.writeRecords(userId, buckets));
      } // before the waiting notes
      final (withWaiting, waiting) = _addWaiting(buckets, userId);
      loadedFor = userId;
      stale = false;
      records = withWaiting;
      loading = false;
      notify();
      if (waiting > 0) unawaited(flushOutbox());
    } catch (e) {
      if (quiet) return; // background refresh: keep what is on screen
      // No connection (or the server is down): show the copy kept on this phone, if there is one.
      final saved = !SharedEnv.isPreview && isOfflineError(e)
          ? dataManager.offlineCache.readRecords(userId)
          : null;
      if (saved != null) {
        loadedFor = userId;
        stale = true;
        records = _addWaiting(saved, userId).$1;
      } else {
        error = "We couldn't load your information. Check your connection and try again.";
      }
      loading = false;
      notify();
    }
  }

  /// Sign-out / account switch. The screen empties at once; the returned future completes when the phone's
  /// copy and the outbox are gone too.
  Future<void> reset() async {
    // Queued notes belong to the old account. Not on a cold start (nothing loaded yet), where the tabs shell
    // also calls reset() before the session has restored.
    final hadData = loadedFor != null;
    _cacheTimer?.cancel();
    _sentAs.clear();
    records = const Buckets();
    loadedFor = null;
    error = '';
    stale = false;
    loading = false;
    notify();
    if (hadData) {
      await Future.wait([
        dataManager.outbox.clear(),
        dataManager.offlineCache.clearRecords(),
      ]);
    }
  }

  /// Send entries still waiting on this phone; safe to call any time (one run at a time, each entry once).
  Future<void> flushOutbox() async {
    if (_flushing) {
      _flushAgain = true; // something was queued while this run was going: look again when it ends
      return;
    }
    _flushing = true;
    try {
      do {
        _flushAgain = false;
        final userId = loadedFor;
        for (final item in dataManager.outbox.read()) {
          if (item.userId != userId) {
            await dataManager.outbox.dequeue(item.clientId);
            continue;
          }
          final sent = await _send(item);
          // Still no connection, or the server asked us to wait: keep the rest in order, try again later.
          if (sent.kept) break;
        }
      } while (_flushAgain);
    } finally {
      _flushing = false;
    }
  }

  Future<_Sent> _send(OutboxItem item) =>
      _sending[item.clientId] ??= _sendOnce(item).whenComplete(() {
        // A block body on purpose: returning the removed future here would make it wait on itself.
        _sending.remove(item.clientId);
      });

  Future<_Sent> _sendOnce(OutboxItem item) async {
    final pendingId = pendingPrefix + item.clientId;
    bool mine() => loadedFor == item.userId;
    void dropFromScreen() {
      if (!mine()) return;
      _setRecords(
        records.withKind(
          item.kind,
          records.of(item.kind).where((r) => r.id != pendingId).toList(),
        ),
      );
    }

    try {
      var rec = await dataManager.createRecord(item.kind, item.data);
      // What happened to the waiting copy while the request was on its way?
      final now = dataManager.outbox.get(item.clientId);
      if (now == null) {
        // She deleted it (or signed out): take it off the server too, so it does not come back.
        try {
          await dataManager.deleteRecord(rec.id);
        } catch (_) {}
        dropFromScreen();
        return (rec: null, kept: false, error: null);
      }
      if (_same(now.data) != _same(item.data)) {
        // She edited it: the server got the older words, so send the newer ones after them.
        try {
          await dataManager.updateRecord(rec.id, now.data);
          rec = recFor(
            item.kind,
            id: rec.id,
            data: now.data,
            createdAt: rec.createdAt,
          );
        } catch (_) {}
      }
      // Not awaited: the queue is already right in memory, and nothing below needs the disk to have caught up.
      unawaited(dataManager.outbox.dequeue(item.clientId));
      if (mine()) {
        _sentAs[pendingId] = rec.id;
        _setRecords(
          records.withKind(item.kind, [
            for (final r in records.of(item.kind)) r.id == pendingId ? rec : r,
          ]),
        );
      }
      return (rec: rec, kept: false, error: null);
    } catch (e) {
      if (isOfflineError(e) || _retryLater(e)) {
        return (rec: null, kept: true, error: e);
      }
      // Refused for good (the server will never take it as it is): do not retry it for ever.
      unawaited(dataManager.outbox.dequeue(item.clientId));
      dropFromScreen();
      return (rec: null, kept: false, error: e);
    }
  }

  /// Saves a new entry. It is written to this phone first and shown at once, then sent. The returned record
  /// is the server's when it answered within [saveWait]; otherwise the waiting one (`pending`), which is sent
  /// in the background and again whenever the app comes back. Throws only when the server refused the entry
  /// while she was still waiting (nothing is kept then, so her form can try again).
  Future<Rec<RecordData>> create(RecordKind kind, RecordData data) async {
    final userId = loadedFor;
    // Nothing loaded yet (first-run screens): there is no list to show it in, so wait for the server.
    // The design preview has no server at all: its "save" answers at once, unless it is set to act offline.
    if (userId == null ||
        (SharedEnv.isPreview && !dataManager.previewOffline)) {
      final rec = await dataManager.createRecord(kind, data);
      _setRecords(records.withKind(kind, [...records.of(kind), rec]));
      return rec;
    }
    final item = OutboxItem(
      clientId: dataManager.outbox.newClientId(),
      userId: userId,
      kind: kind,
      data: data,
      queuedAt: DateTime.now().toUtc().toIso8601String(),
    );
    // The queue takes it at once (in memory) and writes it to disk behind; [stored] completes when it is on
    // disk. She is only told "saved on this phone" after that.
    final stored = dataManager.outbox.enqueue(item);
    final pending = _pendingRec(item);
    _setRecords(records.withKind(kind, [...records.of(kind), pending]));

    final _Sent sent;
    try {
      sent = await _send(item).timeout(saveWait);
    } on TimeoutException {
      // Slow or blocked connection: it is safe on this phone, and the request (or the next flush) finishes it.
      await stored;
      return pending;
    }
    if (sent.rec != null) return sent.rec!;
    final e = sent.error;
    if (e != null && !isOfflineError(e)) {
      // The server said no while she is still on the form: say so, and keep nothing, so trying again cannot
      // make a second copy.
      unawaited(dataManager.outbox.dequeue(item.clientId));
      if (loadedFor == userId) {
        _setRecords(
          records.withKind(
            kind,
            records.of(kind).where((r) => r.id != pending.id).toList(),
          ),
        );
      }
      throw e;
    }
    await stored;
    return pending;
  }

  Future<void> update(RecordKind kind, String id, RecordData data) async {
    id = idNow(id);
    if (id.startsWith(pendingPrefix)) {
      // Not sent yet: change the queued copy, same client id. (If it is on its way right now, the send
      // notices the change and follows it with an update.)
      final ok = await dataManager.outbox.replace(
        id.substring(pendingPrefix.length),
        data,
      );
      if (!ok) {
        // It was sent in this very moment: wait for that to land, then change the server's copy.
        await _sending[id.substring(pendingPrefix.length)];
        final sentId = idNow(id);
        if (sentId == id) {
          throw StateError(
            'This note was just sent. Open it again to edit it.',
          );
        }
        id = sentId;
        await dataManager.updateRecord(id, data);
      }
    } else {
      await dataManager.updateRecord(id, data);
    }
    _setRecords(
      records.withKind(kind, [
        for (final r in records.of(kind))
          r.id == id
              ? recFor(
                  kind,
                  id: r.id,
                  data: data,
                  createdAt: r.createdAt,
                  pending: r.pending,
                )
              : r,
      ]),
    );
  }

  Future<void> remove(RecordKind kind, String id) async {
    id = idNow(id);
    if (id.startsWith(pendingPrefix)) {
      // If it is on its way right now, the send sees it is gone from the queue and deletes the server's copy.
      await dataManager.outbox.dequeue(id.substring(pendingPrefix.length));
    } else {
      await dataManager.deleteRecord(id);
    }
    _setRecords(
      records.withKind(
        kind,
        records.of(kind).where((r) => r.id != id).toList(),
      ),
    );
  }

  /// Insert-or-update one period day per date. A new day is kept on this phone first, like every new entry.
  Future<void> savePeriodDays(List<PeriodDayData> days) async {
    final existing = records.periodDay;
    // Settle every request: if one fails, the ones that did save are already in state, so saving that date
    // again changes it rather than adding a second record for it.
    var failed = 0;
    await Future.wait(
      days.map((data) async {
        try {
          final found = existing
              .where((r) => r.data.date == data.date)
              .firstOrNull;
          if (found != null) {
            await update(RecordKind.periodDay, found.id, data);
          } else {
            await create(RecordKind.periodDay, data);
          }
        } catch (_) {
          failed++;
        }
      }),
    );
    if (failed > 0) {
      throw StateError('Some period days could not be saved');
    }
  }

  Future<void> deletePeriodDay(String date) async {
    final found = records.periodDay
        .where((r) => r.data.date == date)
        .firstOrNull;
    if (found != null) await remove(RecordKind.periodDay, found.id);
  }

  Future<void> saveDoctorNote(String text) async {
    final current = records.doctorNote.firstOrNull;
    if (current != null) {
      await update(
        RecordKind.doctorNote,
        current.id,
        DoctorNoteData(text: text, extra: current.data.extra),
      );
    } else {
      await create(RecordKind.doctorNote, DoctorNoteData(text: text));
    }
  }

  /// Design-preview only (no-op otherwise): empty every bucket so empty states can be reviewed.
  void clearSampleData() {
    if (!SharedEnv.isPreview) return;
    records = const Buckets();
    notify();
  }

  /// Design-preview only (no-op otherwise): put Sam's seed records back.
  void restoreSampleData() {
    if (!SharedEnv.isPreview) return;
    records = sampleBuckets();
    notify();
  }

  @override
  void dispose() {
    _cacheTimer?.cancel();
    super.dispose();
  }
}
