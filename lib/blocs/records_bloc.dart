// App-wide (singleton in the locator). Port of rn_legacy/stores/recordsStore.ts.
// Views read it with `context.select((RecordsBloc b) => b.records)`; page blocs get it injected.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

/// The copy kept on the phone holds only what the server has confirmed; notes still waiting live in the outbox.
Buckets _withoutPending(Buckets b) =>
    b.withKind(RecordKind.symptom, b.symptom.where((r) => !r.pending).toList());

class RecordsBloc extends BaseBloc {
  RecordsBloc(super.dataManager);

  Buckets records = const Buckets();

  /// User id the data belongs to.
  String? loadedFor;
  String error = '';

  /// True while the screen shows the copy kept on this phone because the server could not be reached.
  bool stale = false;

  bool _flushing = false;
  Timer? _cacheTimer;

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

  /// Notes still waiting in the outbox stay on screen, marked pending, until they are sent.
  (Buckets, int) _addWaiting(Buckets b, String userId) {
    final waiting = dataManager.outbox
        .read()
        .where((i) => i.userId == userId)
        .toList();
    final symptoms = [
      ...b.symptom,
      for (final i in waiting)
        Rec<SymptomData>(
          id: pendingPrefix + i.clientId,
          data: i.data,
          createdAt: i.queuedAt,
          pending: true,
        ),
    ];
    return (b.withKind(RecordKind.symptom, symptoms), waiting.length);
  }

  /// `quiet` refreshes in the background: no loading state, and a failure leaves what is on screen alone.
  Future<void> load(String userId, {bool quiet = false}) async {
    quiet = quiet && loadedFor == userId;
    if (!quiet) {
      error = '';
      loading = true;
    }
    try {
      final buckets = await dataManager.listRecords();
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

  /// Send notes saved while offline; safe to call any time (one run at a time, each note once).
  Future<void> flushOutbox() async {
    if (_flushing) return;
    _flushing = true;
    try {
      final userId = loadedFor;
      for (final item in dataManager.outbox.read()) {
        final pendingId = pendingPrefix + item.clientId;
        if (item.userId != userId) {
          await dataManager.outbox.dequeue(item.clientId);
          continue;
        }
        try {
          final rec = await dataManager.createRecord(
            RecordKind.symptom,
            item.data,
          );
          await dataManager.outbox.dequeue(item.clientId);
          _setRecords(
            records.withKind(RecordKind.symptom, [
              for (final r in records.symptom) r.id == pendingId ? rec : r,
            ]),
          );
        } catch (e) {
          if (isOfflineError(e)) {
            break;
          } // still offline: keep the rest, try again later
          await dataManager.outbox.dequeue(item.clientId);
          _setRecords(
            records.withKind(
              RecordKind.symptom,
              records.symptom.where((r) => r.id != pendingId).toList(),
            ),
          );
        }
      }
    } finally {
      _flushing = false;
    }
  }

  Future<Rec<RecordData>> create(RecordKind kind, RecordData data) async {
    Rec<RecordData> rec;
    try {
      rec = await dataManager.createRecord(kind, data);
    } catch (e) {
      final userId = loadedFor;
      if (kind != RecordKind.symptom || userId == null || !isOfflineError(e)) {
        rethrow;
      }
      // No connection: keep the note on this phone and send it later (never lose a note).
      final clientId = dataManager.outbox.newClientId();
      final queuedAt = DateTime.now().toUtc().toIso8601String();
      await dataManager.outbox.enqueue(
        OutboxItem(
          clientId: clientId,
          userId: userId,
          data: data as SymptomData,
          queuedAt: queuedAt,
        ),
      );
      final pending = Rec<SymptomData>(
        id: pendingPrefix + clientId,
        data: data,
        createdAt: queuedAt,
        pending: true,
      );
      _setRecords(
        records.withKind(RecordKind.symptom, [...records.symptom, pending]),
      );
      return pending;
    }
    _setRecords(records.withKind(kind, [...records.of(kind), rec]));
    return rec;
  }

  Future<void> update(RecordKind kind, String id, RecordData data) async {
    if (id.startsWith(pendingPrefix)) {
      // Not sent yet: change the queued copy, same client id.
      final ok = await dataManager.outbox.replace(
        id.substring(pendingPrefix.length),
        data as SymptomData,
      );
      if (!ok) {
        throw StateError('This note was just sent. Open it again to edit it.');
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
    if (id.startsWith(pendingPrefix)) {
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

  /// Insert-or-update one period day per date, then apply all changes to state at once.
  Future<void> savePeriodDays(List<PeriodDayData> days) async {
    final existing = records.periodDay;
    // Settle every request: if one fails, the ones that did save must still land in state, otherwise saving
    // that date again would POST a duplicate record for it.
    final results = <Rec<PeriodDayData>>[];
    await Future.wait(
      days.map((data) async {
        try {
          final found = existing
              .where((r) => r.data.date == data.date)
              .firstOrNull;
          if (found != null) {
            await dataManager.updateRecord(found.id, data);
            results.add(found.withData(data));
          } else {
            results.add(
              await dataManager.createRecord(RecordKind.periodDay, data)
                  as Rec<PeriodDayData>,
            );
          }
        } catch (_) {}
      }),
    );
    final byDate = {for (final r in results) r.data.date: r};
    final kept = records.periodDay.where(
      (r) => !byDate.containsKey(r.data.date),
    );
    _setRecords(records.withKind(RecordKind.periodDay, [...kept, ...results]));
    if (results.length < days.length) {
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
