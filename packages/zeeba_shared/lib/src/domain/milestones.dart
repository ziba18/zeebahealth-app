// Port of the pure part of rn_legacy/lib/milestones.ts.
// Milestones of the record (11 Nov 2026). The only thing the app ever celebrates is the record itself growing:
// first entry, 3, 5, 7, 14, 28, 60 and 90 days on the record, and the first report shared. Each one is celebrated
// once. From 3 days on she can share a picture of the number (the count and the brand only, never what she recorded).
//
// Rules (scratchpad research, gamification.md §6 — and the brief):
//   - No streaks. The number is a total that only goes up; a gap is never shown or counted against her.
//   - Wren reacts to the act of recording, never to the pain number. If the entry that crosses a milestone is an
//     8-or-worse day, the celebration is HELD until her next entry on a later, easier day.
//   - Kept on this phone only (pref `zeeba.milestones`, one block per signed-in user). Nothing is sent.
//   - Days already on the record when this phone first sees them are marked quietly, without a celebration.
//
// Storage (app side, a MilestonesBloc): the pref [milestonesPrefKey] holds a JSON object { userId: Saved.toJson() }.
// All reads/writes run one at a time (the RN code chained them on one promise). Never read or write it in design
// preview (treat it as {}). The transitions below are pure; after each one that returns a new Saved, write it back
// under the signed-in user's id (read the whole object, replace that user's entry, write it). `showing` (a
// celebration is on screen, so Today's own Wren steps aside) and `ready` are in-memory bloc state.
import 'dart:convert';

import '../models/records.dart';
import 'records/dates.dart';
import 'records/format.dart';
import 'tour.dart' show previewParam;
import '../cache/storage_keys.dart';

const milestonesPrefKey = PrefKeys.milestones;

// Saved by name, so new ones can be added anywhere; never rename one.
enum MilestoneId {
  first,
  days3,
  days5,
  days7,
  days14,
  days28,
  days60,
  days90,
  shared,
}

MilestoneId? _idOf(Object? v) {
  for (final m in MilestoneId.values) {
    if (m.name == v) return m;
  }
  return null;
}

const dayMilestones = <({MilestoneId id, int days})>[
  (id: MilestoneId.days3, days: 3),
  (id: MilestoneId.days5, days: 5),
  (id: MilestoneId.days7, days: 7),
  (id: MilestoneId.days14, days: 14),
  (id: MilestoneId.days28, days: 28),
  (id: MilestoneId.days60, days: 60),
  (id: MilestoneId.days90, days: 90),
];

/// From this many days the celebration offers "Share" (a picture of the number): the first card unlocks here
/// (3 Dec 2026: was 7).
const shareFromDays = 3;

/// A day at this number or above is a hard day: warmth, never confetti.
const hardDayFrom = 8;

// ---- What the record holds ------------------------------------------------------------------------------------

class DayOnRecord {
  final String date;

  /// The highest number she gave that day, or null if she gave none.
  num? worst;

  /// Bleeding or spotting was logged that day.
  bool bleeding;
  DayOnRecord(this.date, {this.worst, this.bleeding = false});
}

/// Every day that has anything on the record, oldest first. Days without an entry simply are not in the list.
List<DayOnRecord> daysOnRecord(
  List<Rec<SymptomData>> symptoms,
  List<Rec<PeriodDayData>> periodDays,
) {
  final byDate = <String, DayOnRecord>{};
  DayOnRecord get(String date) =>
      byDate.putIfAbsent(date, () => DayOnRecord(date));
  for (final r in symptoms) {
    if (r.data.date.isEmpty) continue;
    final d = get(r.data.date);
    final n = peakOf(r.data);
    if (n != null && (d.worst == null || n > d.worst!)) d.worst = n;
  }
  for (final r in periodDays) {
    if (r.data.date.isEmpty) continue;
    final d = get(r.data.date);
    if (r.data.flow != 'None') d.bleeding = true;
  }
  return byDate.values.toList()..sort((a, b) => a.date.compareTo(b.date));
}

class RecordFacts {
  final int days;
  final int entries;
  const RecordFacts({required this.days, required this.entries});
}

RecordFacts factsOf(
  List<Rec<SymptomData>> symptoms,
  List<Rec<PeriodDayData>> periodDays,
) => RecordFacts(
  days: daysOnRecord(symptoms, periodDays).length,
  entries: symptoms.length + periodDays.length,
);

// ---- The decision (pure, so it can be reasoned about) ----------------------------------------------------------

class HeldMilestone {
  final MilestoneId id;

  /// The hard day it was crossed on.
  final String date;
  const HeldMilestone(this.id, this.date);
}

class Saved {
  /// Celebrated (or quietly marked): id → ISO time.
  final Map<MilestoneId, String> done;

  /// Crossed on a hard day; waiting for an entry on a later, easier day. `date` is that hard day.
  final List<HeldMilestone> held;

  /// Ready to celebrate as soon as the screen is free.
  final List<MilestoneId> queue;
  const Saved({
    this.done = const {},
    this.held = const [],
    this.queue = const [],
  });

  Map<String, dynamic> toJson() => {
    'done': {for (final e in done.entries) e.key.name: e.value},
    'held': [
      for (final h in held) {'id': h.id.name, 'date': h.date},
    ],
    'queue': [for (final q in queue) q.name],
  };

  /// Tolerant read of one user's block (the RN `clean`): unknown ids and malformed entries are dropped.
  factory Saved.fromJson(Object? j) {
    if (j is! Map) return emptySaved();
    final done = <MilestoneId, String>{};
    final d = j['done'];
    if (d is Map) {
      for (final e in d.entries) {
        final id = _idOf(e.key);
        if (id != null && e.value is String) done[id] = e.value as String;
      }
    }
    final held = <HeldMilestone>[];
    final h = j['held'];
    if (h is List) {
      for (final x in h) {
        if (x is Map && _idOf(x['id']) != null && x['date'] is String) {
          held.add(HeldMilestone(_idOf(x['id'])!, x['date'] as String));
        }
      }
    }
    final queue = <MilestoneId>[];
    final q = j['queue'];
    if (q is List) {
      for (final x in q) {
        final id = _idOf(x);
        if (id != null) queue.add(id);
      }
    }
    return Saved(done: done, held: held, queue: queue);
  }
}

Saved emptySaved() => const Saved();

/// The whole pref value ({ userId: Saved }); {} when missing or unreadable.
Map<String, Saved> readMilestonesDisk(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final parsed = jsonDecode(raw);
    if (parsed is! Map) return {};
    return {
      for (final e in parsed.entries) '${e.key}': Saved.fromJson(e.value),
    };
  } catch (_) {
    return {};
  }
}

String writeMilestonesDisk(Map<String, Saved> disk) =>
    jsonEncode({for (final e in disk.entries) e.key: e.value.toJson()});

class AddedEntry {
  final String date;
  final num? worst;
  const AddedEntry(this.date, this.worst);
}

bool _known(Saved s, MilestoneId id) =>
    s.done.containsKey(id) ||
    s.queue.contains(id) ||
    s.held.any((h) => h.id == id);

/// First sight of a record on this phone: whatever it already holds is marked without a celebration.
Saved baseline(Saved saved, RecordFacts facts, String now) {
  final done = {...saved.done};
  if (facts.entries > 0 && !_known(saved, MilestoneId.first)) {
    done[MilestoneId.first] = now;
  }
  for (final m in dayMilestones) {
    if (facts.days >= m.days && !_known(saved, m.id)) done[m.id] = now;
  }
  return Saved(done: done, held: saved.held, queue: saved.queue);
}

String _latestDate(List<AddedEntry> added) =>
    (added.map((e) => e.date).toList()..sort()).last;

/// One or two entries were just added: which celebrations become ready, which are held, which are released.
Saved evaluate(
  Saved saved,
  RecordFacts before,
  RecordFacts after,
  List<AddedEntry> added,
  String now,
) {
  final done = {...saved.done};
  var held = [...saved.held];
  final queue = [...saved.queue];
  final hard = added.any((e) => e.worst != null && e.worst! >= hardDayFrom);

  // An easier entry on a later day releases anything that was held.
  if (!hard && added.isNotEmpty) {
    final latest = _latestDate(added);
    final released = held.where((h) => latest.compareTo(h.date) > 0).toList();
    if (released.isNotEmpty) {
      held = held.where((h) => !released.contains(h)).toList();
      for (final h in released) {
        if (!queue.contains(h.id)) queue.add(h.id);
      }
    }
  }

  final next = Saved(done: done, held: held, queue: queue);
  final crossed = <MilestoneId>[];
  if (before.entries == 0 &&
      after.entries > 0 &&
      !_known(next, MilestoneId.first)) {
    crossed.add(MilestoneId.first);
  }
  final days = dayMilestones
      .where(
        (m) =>
            before.days < m.days && after.days >= m.days && !_known(next, m.id),
      )
      .toList();
  // Several thresholds in one go (rare): celebrate the highest, mark the rest quietly.
  for (final m in days.take(days.isEmpty ? 0 : days.length - 1)) {
    done[m.id] = now;
  }
  if (days.isNotEmpty) crossed.add(days.last.id);

  if (crossed.isNotEmpty) {
    if (hard) {
      final date = added.isNotEmpty ? _latestDate(added) : todayKey();
      for (final id in crossed) {
        held.add(HeldMilestone(id, date));
      }
    } else {
      // One card for one save. Several days saved together arrive one after another, so an earlier number may
      // still be waiting: the higher one takes its place. (26 Dec 2026: the same "5 days" card came up twice.)
      for (final id in crossed) {
        final isDays = dayMilestones.any((m) => m.id == id);
        if (isDays && queue.contains(MilestoneId.first)) {
          done[id] = now;
          continue;
        }
        if (isDays) {
          for (final m in dayMilestones) {
            if (queue.remove(m.id)) done[m.id] = now;
          }
        }
        queue.add(id);
      }
    }
  }
  return Saved(done: done, held: held, queue: queue);
}

// ---- Transitions the bloc applies (each result is written back to the pref) ----------------------------------

/// Her records have just loaded on this phone (`fromDisk` = her block from the pref, or emptySaved()).
Saved hydrateMilestones(Saved fromDisk, RecordFacts facts, String now) {
  final saved = baseline(fromDisk, facts, now);
  // Design preview only: `/today?milestone=days7` shows one celebration.
  final forced = _idOf(previewParam('milestone'));
  if (forced != null) {
    return Saved(
      done: {...saved.done}..remove(forced),
      held: saved.held,
      queue: [forced],
    );
  }
  return saved;
}

/// Entries were added while the app is open (only once hydrated).
Saved recordChanged(
  Saved current,
  RecordFacts before,
  RecordFacts after,
  List<AddedEntry> added,
  String now,
) =>
    // A big jump is not her saving an entry (a restore, a sync): mark, never celebrate.
    added.length > 2
    ? baseline(current, after, now)
    : evaluate(current, before, after, added, now);

/// The first report left the app. Returns null when nothing changes (already known).
Saved? reportShared(Saved current) {
  if (_known(current, MilestoneId.shared)) return null;
  return Saved(
    done: current.done,
    held: current.held,
    queue: [...current.queue, MilestoneId.shared],
  );
}

/// She tapped "Carry on": that milestone is done for good.
Saved milestoneSeen(Saved current, MilestoneId id, String now) => Saved(
  done: {...current.done, id: now},
  held: current.held.where((h) => h.id != id).toList(),
  queue: current.queue.where((q) => q != id).toList(),
);

// ---- Words ----------------------------------------------------------------------------------------------------

class MilestoneCopy {
  /// A number to count up to, with the words under it. Absent for the first entry.
  final int? count;
  final String? countLabel;

  /// Absent when the number and its label already say it.
  final String? title;

  /// One plain sentence of fact. Never a promise about what a doctor will do.
  final String line;

  /// The early win: a button that opens the report.
  final bool openReport;

  /// Offer "Share" (a picture of the number of days, nothing else).
  final bool share;
  const MilestoneCopy({
    this.count,
    this.countLabel,
    this.title,
    required this.line,
    this.openReport = false,
    this.share = false,
  });
}

String _dayWord(int n) => '$n dated ${n == 1 ? 'day' : 'days'}';

/// What the celebration says. `days` is what the record holds right now, so the sentence is always true.
MilestoneCopy milestoneCopy(MilestoneId id, int days) {
  if (id == MilestoneId.first) {
    return const MilestoneCopy(
      title: 'It’s already on your report',
      line:
          'Your entry is saved with its date. Everything you record goes straight into your report.',
      openReport: true,
    );
  }
  if (id == MilestoneId.shared) {
    return MilestoneCopy(
      count: days,
      countLabel: days == 1 ? 'day on your record' : 'days on your record',
      title: 'You shared your first report',
      line: 'It was made from your own dated entries, in your own words.',
    );
  }
  return MilestoneCopy(
    count: days,
    countLabel: days == 1 ? 'day on your record' : 'days on your record',
    line: 'Your record now holds ${_dayWord(days)}.',
    share: days >= shareFromDays,
  );
}
