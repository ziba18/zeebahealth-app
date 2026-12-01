// App-wide (singleton in the locator). Port of the store in rn_legacy/lib/milestones.ts and of the watcher in
// rn_legacy/components/zeeba/guide/MilestoneCelebration.tsx (useMilestoneWatcher); the pure rules and the words
// are in the shared domain/milestones.dart.
//
// Milestones of the record (11 Nov 2026). The only thing the app ever celebrates is the record itself growing:
// first entry, 3, 7, 14 and 28 days on the record, and the first report shared. Each one is celebrated once.
//   - No streaks. The number is a total that only goes up; a gap is never shown or counted against her.
//   - Wren reacts to the act of recording, never to the pain number. If the entry that crosses a milestone is an
//     8-or-worse day, the celebration is HELD until her next entry on a later, easier day.
//   - Kept on this phone only (pref `zeeba.milestones`, one block per signed-in user). Nothing is sent.
//   - Days already on the record when this phone first sees them are marked quietly, without a celebration.
//
// This bloc watches RecordsBloc itself (records loaded → hydrate; entries added → recordChanged; records emptied
// on sign-out → forget) and UserBloc (signed out → forget). Views read `next`, `showing`, `days`.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeeba_shared/zeeba_shared.dart'
    as ms
    show hydrateMilestones, recordChanged, reportShared, milestoneSeen;

import 'records_bloc.dart';
import 'user_bloc.dart';

/// What the watcher last saw of the record (RN `prev` ref).
class _Seen {
  _Seen(
    this.user,
    this.symptoms,
    this.periodDays,
    this.sym,
    this.per,
    this.facts,
  );
  final String user;
  final List<Rec<SymptomData>> symptoms;
  final List<Rec<PeriodDayData>> periodDays;
  final Set<String> sym;
  final Set<String> per;
  final RecordFacts facts;
}

class MilestonesBloc extends BaseBloc {
  MilestonesBloc(super.dataManager, this.records, this.user) {
    records.addListener(_onRecords);
    user.addListener(_onUser);
    _onRecords();
  }

  final RecordsBloc records;
  final UserBloc user;

  Saved saved = emptySaved();

  /// The signed-in user whose milestones are in memory.
  String? userId;

  /// The phone's memory has been read for this user.
  bool ready = false;

  /// A celebration is on screen right now (Today's own Wren steps aside: one Wren per screen).
  bool showing = false;

  /// Days on the record right now (the celebration's number, so its sentence is always true).
  int days = 0;

  /// The next celebration waiting for a free screen, or null.
  MilestoneId? get next => saved.queue.isEmpty ? null : saved.queue.first;

  /// Something is waiting to be celebrated (Today holds the tour back until it has been).
  bool get celebrating => saved.queue.isNotEmpty;

  // ---- one thing at a time: reads and writes of the phone's memory never overlap ----
  Future<void> _chain = Future<void>.value();
  Future<void> _inOrder(FutureOr<void> Function() fn) {
    _chain = _chain.then((_) => fn()).catchError((Object _) {});
    return _chain;
  }

  Map<String, Saved> _readDisk() {
    if (SharedEnv.isPreview) return {};
    try {
      return readMilestonesDisk(dataManager.pref(milestonesPrefKey));
    } catch (_) {
      return {};
    }
  }

  Future<void> _persist() async {
    final id = userId;
    if (id == null || SharedEnv.isPreview) return;
    try {
      final disk = _readDisk();
      disk[id] = saved;
      await dataManager.setPref(milestonesPrefKey, writeMilestonesDisk(disk));
    } catch (_) {}
  }

  Future<void> _apply(Saved s) {
    saved = s;
    notify();
    return _persist();
  }

  String _now() => DateTime.now().toUtc().toIso8601String();

  // ---- the watcher ----
  _Seen? _prev;

  void _onRecords() {
    final loadedFor = records.loadedFor;
    if (loadedFor == null) {
      if (_prev != null) _forget();
      _prev = null;
      return;
    }
    final symptoms = records.records.symptom;
    final periodDays = records.records.periodDay;
    final before = _prev;
    // RecordsBloc also notifies for loading flags and errors: nothing to do unless the record itself changed.
    if (before != null &&
        before.user == loadedFor &&
        identical(before.symptoms, symptoms) &&
        identical(before.periodDays, periodDays)) {
      return;
    }
    final facts = factsOf(symptoms, periodDays);
    final sym = {for (final r in symptoms) r.id};
    final per = {for (final r in periodDays) r.data.date};
    _prev = _Seen(loadedFor, symptoms, periodDays, sym, per, facts);
    if (days != facts.days) {
      days = facts.days;
      notify();
    }
    if (before == null || before.user != loadedFor) {
      unawaited(_hydrate(loadedFor, facts));
      return;
    }
    final newSym = symptoms.where((r) => !before.sym.contains(r.id)).toList();
    final goneSym = before.sym.where((id) => !sym.contains(id)).length;
    // An offline note getting its real id is a swap, not a new entry.
    final swapped = newSym.isNotEmpty && goneSym == newSym.length;
    final added = <AddedEntry>[
      if (!swapped)
        for (final r in newSym) AddedEntry(r.data.date, peakOf(r.data)),
      for (final r in periodDays)
        if (!before.per.contains(r.data.date)) AddedEntry(r.data.date, null),
    ];
    if (added.isNotEmpty) unawaited(_recordChanged(before.facts, facts, added));
  }

  void _onUser() {
    // Signed out: forget at once (the records empty a moment later, which the watcher also handles).
    if (user.user == null && userId != null) _forget();
  }

  /// Her records have just loaded on this phone.
  Future<void> _hydrate(String id, RecordFacts facts) => _inOrder(() async {
    final disk = _readDisk();
    saved = ms.hydrateMilestones(disk[id] ?? emptySaved(), facts, _now());
    userId = id;
    ready = true;
    notify();
    await _persist();
  });

  void _forget() {
    unawaited(
      _inOrder(() {
        saved = emptySaved();
        userId = null;
        ready = false;
        days = 0;
        notify();
      }),
    );
  }

  /// Entries were added while the app is open.
  Future<void> _recordChanged(
    RecordFacts before,
    RecordFacts after,
    List<AddedEntry> added,
  ) => _inOrder(() async {
    if (!ready) return;
    await _apply(ms.recordChanged(saved, before, after, added, _now()));
  });

  /// The first report left the app (the Doctor tab calls this after a successful share). It is celebrated
  /// later, away from that tab: the Doctor tab never shows the mascot.
  void reportShared() {
    unawaited(
      _inOrder(() async {
        if (!ready) return;
        final next = ms.reportShared(saved);
        if (next != null) await _apply(next);
      }),
    );
  }

  /// She tapped "Carry on" (or "See it on my report"): that milestone is done for good.
  Future<void> markSeen(MilestoneId id) =>
      _inOrder(() => _apply(ms.milestoneSeen(saved, id, _now())));

  /// The celebration came on screen / went away (MilestoneHost).
  void setShowing(bool value) {
    if (showing == value) return;
    showing = value;
    notify();
  }

  /// Completes when every queued read/write has finished (tests).
  Future<void> get idle => _chain;

  @override
  void dispose() {
    records.removeListener(_onRecords);
    user.removeListener(_onUser);
    super.dispose();
  }
}
