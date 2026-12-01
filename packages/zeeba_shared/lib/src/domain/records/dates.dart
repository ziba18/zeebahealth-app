// Port of rn_legacy/lib/records/dates.ts. Date keys are 'YYYY-MM-DD' strings; all arithmetic is in UTC so a
// daylight-saving change never shifts a day.
import '../../env.dart';
import '../../models/records.dart';

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String _pad(int n) => n.toString().padLeft(2, '0');

/// A date key from a year, a 0-based month and a day.
String toKey(int year, int month0, int day) =>
    '$year-${_pad(month0 + 1)}-${_pad(day)}';

/// The parts of a date key; month is 0-based. Missing month/day read as 1 (like the RN code).
typedef KeyParts = ({int y, int m0, int d});

KeyParts parseKey(String key) {
  final parts = key.split('-');
  int at(int i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0;
  final m = at(1);
  final d = at(2);
  return (y: at(0), m0: (m == 0 ? 1 : m) - 1, d: d == 0 ? 1 : d);
}

final _todayParam = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Today's date key. The ONLY source of "today" in the app — never call `DateTime.now()` for it, because
/// design-preview mode pins today to 2026-09-24 to match the seeded persona.
String todayKey() {
  if (SharedEnv.isPreview) {
    // Design preview only: /doctor?today=2026-09-18 shows the days-before-the-appointment states.
    // (Web reads it from the page address; on a phone Uri.base has no query, so the pinned day is used.)
    try {
      final q = Uri.base.queryParameters['today'];
      if (q != null && _todayParam.hasMatch(q)) return q;
    } catch (_) {}
    return SharedEnv.previewToday;
  }
  final n = DateTime.now();
  return toKey(n.year, n.month - 1, n.day);
}

DateTime _utc(String key) {
  final p = parseKey(key);
  return DateTime.utc(p.y, p.m0 + 1, p.d);
}

String addDays(String key, int n) {
  final t = _utc(key).add(Duration(days: n));
  return toKey(t.year, t.month - 1, t.day);
}

int diffDays(String from, String to) => _utc(to).difference(_utc(from)).inDays;

int inclusiveDays(String start, String end) => diffDays(start, end) + 1;

int daysInMonth(int year, int month0) => DateTime.utc(year, month0 + 2, 0).day;

/// 0 = Monday … 6 = Sunday, for the first day of the month.
int firstWeekdayOffset(int year, int month0) =>
    DateTime.utc(year, month0 + 1, 1).weekday - 1;

String formatDate(String key, {bool short = false}) {
  final p = parseKey(key);
  final month = short ? monthNames[p.m0].substring(0, 3) : monthNames[p.m0];
  return '${p.d} $month ${p.y}';
}

/// Legacy long form ("24 September 2026" for exact). New UI uses `formatRecordDate` in format.dart.
String formatRecordDateLong(String key, DatePrecision precision) {
  if (key.isEmpty) return 'Not entered';
  final p = parseKey(key);
  if (precision == 'year') return 'Around ${p.y}';
  if (precision == 'month') return 'Around ${monthNames[p.m0]} ${p.y}';
  return formatDate(key);
}

/// Monday (date key) of the week containing `key`.
String mondayOf(String key) {
  final dow = _utc(key).weekday - 1;
  return addDays(key, -dow);
}

bool isFuture(String key) => key.isNotEmpty && key.compareTo(todayKey()) > 0;

/// Short day + month for the header, e.g. "24 Sep".
String headerDate() {
  final p = parseKey(todayKey());
  return '${p.d} ${monthNames[p.m0].substring(0, 3)}';
}
