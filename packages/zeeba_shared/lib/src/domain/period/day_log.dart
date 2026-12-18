// Everything she entered on one date, gathered from the different kinds of record, for the period tracker's wheel
// and calendar (16 Dec 2026). Her own entries only: a field with no answer stays empty, nothing is worked out from
// another day, and a date that is not exact ("around April") belongs to no day.
import '../../models/records.dart';
import '../records/format.dart';

/// The things drawn as dots beside the bleeding, in the order they are stacked.
enum CycleParam { pain, tiredness, life, notes, care }

class DayLog {
  bool bleeding = false;
  bool spotting = false;

  /// 'Light' | 'Medium' | 'Heavy' as she picked it; null when she did not say.
  String? flow;

  /// Highest pain number she gave that day (0 is her saying "no pain").
  num? pain;

  /// Highest tiredness number she gave that day.
  num? tiredness;

  /// What it stopped, in the words she ticked or wrote.
  final List<String> stopped = [];

  /// A note said it stopped her, perhaps without saying what.
  bool gotInTheWay = false;

  /// Her words, oldest first.
  final List<String> words = [];

  /// Notes that hold something other than the fields above.
  int notes = 0;
  final List<String> started = [];
  final List<String> ended = [];
  final List<String> appointments = [];

  bool has(CycleParam p) => switch (p) {
    CycleParam.pain => pain != null,
    CycleParam.tiredness => tiredness != null,
    CycleParam.life => gotInTheWay,
    CycleParam.notes => notes > 0,
    CycleParam.care =>
      started.isNotEmpty || ended.isNotEmpty || appointments.isNotEmpty,
  };

  List<CycleParam> get params => CycleParam.values.where(has).toList();
}

num? _max(num? a, num? b) => a == null
    ? b
    : b == null || a > b
    ? a
    : b;

/// Date key → what she entered on it. Dates without an entry are absent.
Map<String, DayLog> dayLogs(Buckets records) {
  final out = <String, DayLog>{};
  DayLog on(String date) => out.putIfAbsent(date, DayLog.new);

  for (final r in records.periodDay) {
    final d = r.data;
    if (d.date.isEmpty) continue;
    final log = on(d.date);
    final spotting = bleedingStatus(d) == 'spotting';
    if (spotting) {
      log.spotting = true;
    } else if (d.flow != 'None') {
      log.bleeding = true;
      log.flow = d.flow != null && d.flow!.isNotEmpty ? d.flow : null;
    }
    if (d.note.trim().isNotEmpty) {
      log.notes++;
      log.words.add(d.note.trim());
    }
  }
  for (final r in records.symptom) {
    final s = r.data;
    if (s.date.isEmpty) continue;
    final log = on(s.date);
    final pain = peakOf(s);
    final life = gotInTheWay(s);
    log.pain = _max(log.pain, pain);
    log.tiredness = _max(log.tiredness, s.fatigue);
    if (life) {
      log.gotInTheWay = true;
      final what = realImpacts(s);
      for (final w in what.isNotEmpty ? what : [s.stoppedWords.trim()]) {
        if (w.isNotEmpty && !log.stopped.contains(w)) log.stopped.add(w);
      }
    }
    final words = s.words.trim();
    if (words.isNotEmpty) log.words.add(words);
    // A number on its own is already its own dot; anything else she saved is a note.
    if (words.isNotEmpty || (pain == null && s.fatigue == null && !life)) {
      log.notes++;
    }
  }
  for (final r in records.medicine) {
    final m = r.data;
    if (m.started.isNotEmpty && m.startedPrecision == 'exact') {
      on(m.started).started.add(m.name);
    }
    if (m.stopped.isNotEmpty && m.stoppedPrecision == 'exact') {
      on(m.stopped).ended.add(m.name);
    }
  }
  for (final r in records.appointment) {
    final a = r.data;
    if (a.date.isEmpty || a.datePrecision != 'exact') continue;
    final who = a.who.trim();
    on(a.date).appointments.add(who.isNotEmpty ? who : a.seenBy ?? '');
  }
  return out;
}
