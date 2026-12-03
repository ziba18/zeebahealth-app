// Port of rn_legacy/lib/records/format.ts.
// The ONE place that turns record data into display text. en-GB, always:
//   "Wed 24 Sep" (this year) · "Wed 24 Sep 2025" (other years) · "Sep", never "Sept"
//   ranges "11–24 Sep 2026" / "27 Jul–2 Aug" · "Around April 2019" / "Around 2019"
// Pure functions over plain data — no widgets, no intl (DateFormat output varies by device/locale).
import '../../models/records.dart';
import '../js.dart';
import 'dates.dart';
import 'fields.dart';

const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
String _mon(int m0) => monthNames[m0].substring(0, 3); // Sep, not Sept

String _weekday(String key) {
  final p = parseKey(key);
  return _weekdays[DateTime.utc(p.y, p.m0 + 1, p.d).weekday % 7];
}

int _currentYear() => parseKey(todayKey()).y;

enum YearMode { auto, always, never }

bool _showYear(int y, YearMode mode) =>
    mode == YearMode.always || (mode == YearMode.auto && y != _currentYear());

// ---- single dates -------------------------------------------------------------------------

/// "Wed 24 Sep" this year, "Wed 24 Sep 2025" otherwise.
String formatDay(String key, [YearMode year = YearMode.auto]) {
  if (key.isEmpty) return '';
  final p = parseKey(key);
  return '${_weekday(key)} ${p.d} ${_mon(p.m0)}${_showYear(p.y, year) ? ' ${p.y}' : ''}';
}

/// "24 Sep" / "24 Sep 2025" — no weekday (tight spaces, PDF tables).
String formatShortDate(String key, [YearMode year = YearMode.auto]) {
  if (key.isEmpty) return '';
  final p = parseKey(key);
  return '${p.d} ${_mon(p.m0)}${_showYear(p.y, year) ? ' ${p.y}' : ''}';
}

/// "Today", "Yesterday", else `formatDay`. For the DatePill and capture copy.
String formatRelativeDay(String key) {
  final today = todayKey();
  if (key == today) return 'Today';
  if (key == addDays(today, -1)) return 'Yesterday';
  return formatDay(key);
}

/// A record date that may be approximate: "Around April 2019", "Around 2019", or for exact
/// dates `formatDay` ("Thu 24 Sep"). Empty key → '' (callers decide on "Not entered").
String formatRecordDate(String key, [DatePrecision precision = 'exact']) {
  if (key.isEmpty) return '';
  final p = parseKey(key);
  if (precision == 'year') return 'Around ${p.y}';
  if (precision == 'month') return 'Around ${monthNames[p.m0]} ${p.y}';
  return formatDay(key);
}

/// Same, but lower-case "around" for mid-sentence use: "Started around April 2019".
String formatRecordDateInline(String key, [DatePrecision precision = 'exact']) {
  final s = formatRecordDate(key, precision);
  return s.startsWith('Around') ? 'around${s.substring(6)}' : s;
}

// ---- ranges -------------------------------------------------------------------------------

/// "11–24 Sep 2026", "27 Jul–2 Aug", "28 Dec 2025–3 Jan 2026". Identical start/end collapse to
/// one date. `year`: auto adds the year only when it isn't this year; always (doctor page,
/// PDF footer) always adds it.
String formatRange(String start, String end, [YearMode year = YearMode.auto]) {
  if (start.isEmpty && end.isEmpty) return '';
  if (end.isEmpty || start == end) {
    return formatShortDate(start.isNotEmpty ? start : end, year);
  }
  if (start.isEmpty) return formatShortDate(end, year);
  final a = start.compareTo(end) <= 0 ? start : end;
  final b = start.compareTo(end) <= 0 ? end : start;
  final s = parseKey(a);
  final e = parseKey(b);
  if (s.y != e.y) {
    return '${formatShortDate(a, YearMode.always)}–${formatShortDate(b, YearMode.always)}';
  }
  final tail = _showYear(e.y, year) ? ' ${e.y}' : '';
  if (s.m0 == e.m0) return '${s.d}–${e.d} ${_mon(e.m0)}$tail';
  return '${s.d} ${_mon(s.m0)}–${e.d} ${_mon(e.m0)}$tail';
}

/// A range whose ends may be approximate (medicines, history) — the same rule as the doctor page
/// (review 2, N20). Two exact dates → the compact `formatRange` ("24 Jun–24 Sep 2026"); an
/// approximate side or an open end → a spaced en dash: "Around June 2015 – around June 2016",
/// "Around June 2015 – still taking". Identical sides collapse to one.
String formatRecordRange(
  String start, {
  DatePrecision startPrecision = 'exact',
  String end = '',
  DatePrecision endPrecision = 'exact',
  String openEnd = '',
  YearMode year = YearMode.auto,
}) {
  if (start.isEmpty) return '';
  String side(String k, DatePrecision p) =>
      p == 'exact' ? formatShortDate(k, year) : formatRecordDate(k, p);
  if (end.isEmpty) {
    return openEnd.isNotEmpty
        ? '${side(start, startPrecision)} – $openEnd'
        : side(start, startPrecision);
  }
  if (startPrecision == 'exact' && endPrecision == 'exact') {
    return formatRange(start, end, year);
  }
  final s = side(start, startPrecision);
  final e = side(end, endPrecision);
  if (s == e) return s;
  return '$s – ${e.replaceFirst(RegExp(r'^Around'), 'around')}';
}

/// Timeline week header for the week starting `monday`: "This week", "Last week", "27 Jul–2 Aug".
String weekLabel(String monday) {
  final thisWeek = mondayOf(todayKey());
  if (monday == thisWeek) return 'This week';
  if (monday == addDays(thisWeek, -7)) return 'Last week';
  return formatRange(monday, addDays(monday, 6));
}

// ---- symptoms -----------------------------------------------------------------------------

/// "At worst" score, tolerating old records (score) and new ones (worst).
num? worstOf(SymptomData s) => s.worst ?? s.score;

num? typicalOf(SymptomData s) => s.typical;

/// The highest number Sam gave for this note (for severity tags / heat-strips).
num? peakOf(SymptomData s) {
  final w = worstOf(s);
  final t = typicalOf(s);
  if (w == null) return t;
  if (t == null) return w;
  return w > t ? w : t;
}

/// Non-breaking spaces inside one fact, so "9/10 at worst" never wraps as "9/10 at / worst" (V12).
String _keepTogether(String fact) => fact.replaceAll(' ', ' ');

/// "6/10 usually · 9/10 at worst", "9/10 at worst", "It varies", "8/10" (quick Rough-day log).
/// Returns '' when nothing was given — callers render nothing, never "0/10" or "Not set".
/// Each fact's own spaces are non-breaking (lines only break at " · ").
String formatStrength(SymptomData s) {
  final typical = typicalOf(s);
  final worst = worstOf(s);
  if (s.source == 'quick') {
    final n = worst ?? typical;
    return n == null ? '' : '${jsNum(n)}/10';
  }
  return [
    typical != null ? _keepTogether('${jsNum(typical)}/10 usually') : '',
    worst != null ? _keepTogether('${jsNum(worst)}/10 at worst') : '',
    s.strengthText ?? '',
  ].where((x) => x.isNotEmpty).join(' · ');
}

/// The escape answers ("Not sure", "It varies") that are stored as values.
const escapeValues = ['Not sure', 'It varies'];
bool isEscapeValue(String? v) =>
    v != null && v.isNotEmpty && escapeValues.contains(v.trim());

final _durationRe = RegExp(r'^(since|for)\b', caseSensitive: false);

/// Timing is two separate questions (review 1, UX #4):
///  - `when` — period timing: a WHEN_OPTIONS chip, Not sure / It varies, or her own phrase;
///  - `duration` — "How long": her words such as "Since Tuesday".
/// Older notes put "Since Tuesday" in `when`; this reads those as the duration (display only).
({String when, String duration}) splitTiming({String? when, String? duration}) {
  final w = (when ?? '').trim();
  final d = (duration ?? '').trim();
  final isOption = whenOptions.contains(w) || isEscapeValue(w);
  if (w.isNotEmpty && d.isEmpty && !isOption && _durationRe.hasMatch(w)) {
    return (when: '', duration: w);
  }
  return (when: w, duration: d);
}

/// The "When" row: "Only around my period", "It varies", … ('' when unanswered).
String formatWhen(SymptomData s) =>
    splitTiming(when: s.when, duration: s.duration).when;

/// The "How long" row: "Since Tuesday" ('' when unanswered).
String formatDuration(SymptomData s) =>
    splitTiming(when: s.when, duration: s.duration).duration;

// 'Nothing today' is an answer ("no"), but not something that got in the way.
const _nonAnswers = {'Not sure', 'Skip', 'It varies', 'Nothing today'};

/// "Got in the way of" items that are real answers (drops Not sure / Skip / It varies).
List<String> realImpacts(SymptomData s) => (s.impacts ?? const <String>[])
    .where((i) => !_nonAnswers.contains(i))
    .toList();

/// Did this note say it got in the way of something? New: impacts; old: `stopped`.
bool gotInTheWay(SymptomData s) {
  if (s.impacts != null) return realImpacts(s).isNotEmpty;
  return s.stopped == true;
}

/// Where, tidy: zones joined, plus her own words / an escape answer (`whereText`) after " · ".
/// Older notes without `whereText`: zones joined, else the free-text `where`.
String formatWhere(SymptomData s) {
  final zones = s.zones != null && s.zones!.isNotEmpty
      ? s.zones!.join(', ')
      : '';
  if (s.whereText != null) return joinFacts([zones, s.whereText]);
  return zones.isNotEmpty ? zones : s.where.trim();
}

/// First line of Sam's words, for cards. '' for quick logs (they have no words).
String firstLine(SymptomData s) => s.words.split('\n')[0].trim();

/// Join display facts with " · ", skipping empties: FactLine's text.
String joinFacts(Iterable<String?> parts) => parts
    .where((p) => p != null && p.trim().isNotEmpty)
    .cast<String>()
    .join(' · ');

/// "Where: it varies" — an escape answer on its own is meaningless without its field name (UX #12).
String labelEscape(String field, String value) =>
    isEscapeValue(value) ? '$field: ${value.trim().toLowerCase()}' : value;

/// "Lower tummy left · 6/10 usually · 9/10 at worst". Escape answers carry their field name:
/// "Where: it varies · How strong: not sure".
String symptomFacts(SymptomData s) {
  final strength = formatStrength(s);
  return joinFacts([
    labelEscape('Where', formatWhere(s)),
    s.strengthText != null &&
            s.strengthText!.isNotEmpty &&
            strength == s.strengthText
        ? labelEscape('How strong', strength)
        : strength,
  ]);
}

SymptomData _symptomOf(Object x) =>
    x is Rec ? x.data as SymptomData : x as SymptomData;

/// THE note count. Every "N notes ready", toast and summary count must use this so the
/// numbers always agree. Counts symptom notes (including quick Rough-day logs), optionally
/// limited to an inclusive date range. `symptoms` holds `Rec<SymptomData>` or `SymptomData`.
int noteCount(Iterable<Object> symptoms, {String? from, String? to}) {
  if (from == null && to == null) return symptoms.length;
  return symptoms.where((x) {
    final d = _symptomOf(x).date;
    return (from == null || from.isEmpty || d.compareTo(from) >= 0) &&
        (to == null || to.isEmpty || d.compareTo(to) <= 0);
  }).length;
}

/// "1 note" / "12 notes".
String notesLabel(int n) => '$n ${n == 1 ? 'note' : 'notes'}';

// ---- bleeding -----------------------------------------------------------------------------

/// Status of a bleeding day, tolerating old records without `status`.
BleedingStatus bleedingStatus(PeriodDayData d) {
  if (d.status != null && d.status!.isNotEmpty) return d.status!;
  if (d.isStart) return 'started';
  if (d.isEnd) return 'ended';
  return 'ongoing';
}

const bleedingStatusLabel = <String, String>{
  'started': 'Period started',
  'ongoing': 'Period',
  'ended': 'Period ended',
  'spotting': 'Spotting',
};

/// Card title for a bleeding day + optional flow: "Period started · Heavy".
String bleedingFacts(PeriodDayData d) => joinFacts([
  bleedingStatusLabel[bleedingStatus(d)],
  d.flow != null && d.flow != 'None' ? d.flow : '',
]);

// ---- note times ---------------------------------------------------------------------------

String _iso(DateTime t) => t.toUtc().toIso8601String();

/// `SymptomData.createdAt` for a note being saved now about day `dateKey`: an ISO timestamp with
/// the current local time on that day, or null when the note is about another day (it has no
/// time of its own). Built from `todayKey()`'s date + the clock, so preview (today pinned to
/// 24 Sep 2026) still gets a sensible same-day time.
String? noteStamp(String dateKey) {
  if (dateKey.isEmpty || dateKey != todayKey()) return null;
  final p = parseKey(dateKey);
  final now = DateTime.now();
  return _iso(DateTime(p.y, p.m0 + 1, p.d, now.hour, now.minute, now.second));
}

/// "15:10" — local 24-hour time of an ISO timestamp; '' when missing/invalid.
String formatTimeOfDay(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final t = DateTime.tryParse(iso)?.toLocal();
  if (t == null) return '';
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// When a note was written, for display and same-day ordering: `data.createdAt` (new notes), else
/// the record's createdAt when it falls on the note's own day (older notes); '' otherwise — a
/// back-dated note has no time of its own.
String noteWrittenAt(Rec<SymptomData> rec) {
  final own = rec.data.createdAt;
  if (own != null && own.isNotEmpty) return own;
  final t = DateTime.tryParse(rec.createdAt)?.toLocal();
  if (t == null) return '';
  final local = toKey(t.year, t.month - 1, t.day);
  return local == rec.data.date ? rec.createdAt : '';
}

/// The moment a note sorts by within its day: when it was written, else when it was saved.
String noteSortTime(Rec<SymptomData> rec) {
  final w = noteWrittenAt(rec);
  return w.isNotEmpty ? w : rec.createdAt;
}

/// THE "newest note" order (review 3, #4): by the note's day, then by `noteSortTime`. Today's
/// "Your latest note", Timeline and the GP document's quotes all use this so they always agree.
/// Use with a stable sort (`stableSorted`) when ties matter.
int compareNotesNewestFirst(Rec<SymptomData> a, Rec<SymptomData> b) {
  final c = b.data.date.compareTo(a.data.date);
  return c != 0 ? c : noteSortTime(b).compareTo(noteSortTime(a));
}
