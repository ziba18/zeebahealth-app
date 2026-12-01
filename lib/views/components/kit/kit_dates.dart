// The few date helpers the kit needs (DatePill, DayChooser): rn_legacy/lib/records/dates.ts + format.ts.
// Kit-internal (not exported from kit.dart).
//
// The basic helpers delegate to the shared domain (one "today" for the whole app: the preview's pinned date and
// the web `?today=` override included); the two display formatters below are the kit's own RN copies.
import 'package:zeeba_shared/zeeba_shared.dart' as shared;

const kitMonthNames = shared.monthNames;
const kitWeekdayLetters = shared.weekdayLetters;
const _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
]; // DateTime.weekday 1..7

String kitToKey(int year, int month0, int day) =>
    shared.toKey(year, month0, day);
({int y, int m0, int d}) kitParseKey(String key) => shared.parseKey(key);

/// Today's date key. Design preview pins today to the seeded persona's date.
String kitTodayKey() => shared.todayKey();
String kitAddDays(String key, int n) => shared.addDays(key, n);
int kitDaysInMonth(int year, int month0) => shared.daysInMonth(year, month0);

/// 0 = Monday … 6 = Sunday, for the first day of the month.
int kitFirstWeekdayOffset(int year, int month0) =>
    shared.firstWeekdayOffset(year, month0);

/// "Wed 24 Sep" this year, "Wed 24 Sep 2025" otherwise (`alwaysYear` forces the year).
String kitFormatDay(String key, {bool alwaysYear = false}) {
  if (key.isEmpty) return '';
  final p = kitParseKey(key);
  final wd = _weekdays[DateTime.utc(p.y, p.m0 + 1, p.d).weekday - 1];
  final showYear = alwaysYear || p.y != kitParseKey(kitTodayKey()).y;
  return '$wd ${p.d} ${kitMonthNames[p.m0].substring(0, 3)}${showYear ? ' ${p.y}' : ''}';
}

/// "Today", "Yesterday", else [kitFormatDay]. For the DatePill.
/// The two words come from kit.json through the caller (they are UI strings).
String kitFormatRelativeDay(
  String key, {
  required String today,
  required String yesterday,
}) {
  final t = kitTodayKey();
  if (key == t) return today;
  if (key == kitAddDays(t, -1)) return yesterday;
  return kitFormatDay(key);
}
