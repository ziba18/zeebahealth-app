// The appointments that matter today (26 Dec 2026): the one coming up within a week, and the one she has just had and
// written nothing about yet. Exact dates only.
import '../../models/records.dart';
import 'dates.dart';

/// Her next visit from [today] to a week ahead, the nearest first; null when there is none.
Rec<AppointmentData>? visitToPrepare(
  Iterable<Rec<AppointmentData>> all,
  String today,
) => _nearest(
  all.where((r) => _between(r.data, today, addDays(today, 7))),
  (a, b) => a.compareTo(b),
);

/// The latest visit of the last fortnight with nothing about how it went; null when there is none. Today's own visit
/// is not one: it may still be to come.
Rec<AppointmentData>? visitToWriteUp(
  Iterable<Rec<AppointmentData>> all,
  String today,
) => _nearest(
  all.where(
    (r) =>
        _between(r.data, addDays(today, -14), addDays(today, -1)) &&
        !_writtenUp(r.data),
  ),
  (a, b) => b.compareTo(a),
);

bool _between(AppointmentData a, String from, String to) =>
    a.datePrecision == 'exact' &&
    a.date.compareTo(from) >= 0 &&
    a.date.compareTo(to) <= 0;

/// `why` and `said` can be written before the visit, so they do not count.
bool _writtenUp(AppointmentData a) =>
    (a.outcomes ?? const []).isNotEmpty ||
    [a.told, a.tests, a.next, a.notes].any((t) => t.trim().isNotEmpty);

Rec<AppointmentData>? _nearest(
  Iterable<Rec<AppointmentData>> list,
  int Function(String a, String b) order,
) => (list.toList()..sort((a, b) => order(a.data.date, b.data.date)))
    .firstOrNull;
