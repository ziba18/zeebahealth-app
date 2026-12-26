// The medicines she ticks as taken today (26 Dec 2026). Which ones are offered comes from her own treatments; the
// tick is one more daily answer (DayChecks), so it is kept, exported, printed and deleted with the others and, like
// them, never leaves the phone.
//
// It is a tick and nothing more: no dose is suggested, no day is called missed, and a day without a tick says
// nothing (she may simply not have opened the app).
import '../../models/records.dart';
import 'path_patterns.dart';

const _prefix = 'med:';

/// The kinds that are taken, not had done: a coil, physio or a heat pad is not something to tick each day.
const _notTaken = {
  'Coil, implant or injection',
  'Physio',
  'Diet change',
  'Heat or TENS',
};

/// The id a medicine's ticks are kept under. By name, because a record gets a new id when it is sent.
String medicineTrackId(String name) => '$_prefix${name.trim().toLowerCase()}';

/// It is taken (a tablet, a cream), not something that was put in or done.
bool isTakenMedicine(MedicineData m) =>
    m.name.trim().isNotEmpty && !_notTaken.contains(m.category);

bool isMedicineTrack(String id) => id.startsWith(_prefix);

/// The medicines she is taking on [today], as she named them, the newest start first.
List<Rec<MedicineData>> medicinesToTick(
  Iterable<Rec<MedicineData>> all,
  String today,
) {
  final seen = <String>{};
  final list = [
    for (final r in all)
      if (isTakenMedicine(r.data) &&
          r.data.started.compareTo(today) <= 0 &&
          (r.data.stopped.isEmpty || r.data.stopped.compareTo(today) > 0))
        r,
  ]..sort((a, b) => b.data.started.compareTo(a.data.started));
  return [
    for (final r in list)
      if (seen.add(medicineTrackId(r.data.name))) r,
  ];
}

/// Every medicine with a tick, the most ticked first: its id and the name to show (hers, as her treatments have it
/// now; else as it was when she ticked it).
List<({String id, String name})> tickedMedicines(
  DayChecks checks,
  Iterable<Rec<MedicineData>> all,
) {
  final names = {
    for (final r in all) medicineTrackId(r.data.name): r.data.name.trim(),
  };
  final days = <String, int>{};
  for (final day in checks.values) {
    for (final id in day.keys) {
      if (isMedicineTrack(id)) days[id] = (days[id] ?? 0) + 1;
    }
  }
  final ids = days.keys.toList()
    ..sort((a, b) {
      final n = days[b]!.compareTo(days[a]!);
      return n != 0 ? n : a.compareTo(b);
    });
  return [
    for (final id in ids)
      (
        id: id,
        name: names[id] ?? _capital(id.substring(_prefix.length)),
      ),
  ];
}

String _capital(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
