// Her dated record as a CSV file (9 Dec 2026): one row per symptom note and one per logged bleeding day, oldest
// first, for a spreadsheet or to keep her own copy. Only what she entered: nothing is counted, filled in or
// guessed. An answer she did not give is an empty cell, never a 0 (no pain number is not "pain 0").
//
// Three files, because the three things have different shapes: her dated notes and bleeding days
// ([recordsToCsv]), her logged periods ([periodsToCsv]) and her care records ([careToCsv]: treatments,
// appointments, health history, which can have approximate dates).
import '../../models/records.dart';
import '../path/daily_report.dart';
import '../period/periods.dart';
import 'format.dart';

const recordsCsvColumns = [
  'date',
  'kind',
  'pain_usually_0_to_10',
  'pain_at_worst_0_to_10',
  'pain_in_words',
  'where',
  'got_in_the_way_of',
  'how_long',
  'tiredness_0_to_10',
  'bleeding',
  'flow',
  'in_my_words',
];

/// One CSV cell (RFC 4180): quoted when it holds a comma, a quote or a line break. A cell that a spreadsheet
/// would run as a formula (it starts with = + - or @) gets a leading apostrophe, so her own words can never
/// become a formula when the file is opened.
String csvCell(Object? value) {
  var s = value == null ? '' : '$value';
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp('[",\r\n]'))) return '"${s.replaceAll('"', '""')}"';
  return s;
}

String _num(num? n) =>
    n == null ? '' : (n == n.roundToDouble() ? '${n.round()}' : '$n');

String _where(SymptomData s) => [
  ...?s.zones,
  if ((s.whereText ?? '').isNotEmpty) s.whereText!,
  if ((s.zones ?? const []).isEmpty && (s.whereText ?? '').isEmpty) s.where,
].where((v) => v.isNotEmpty).join('; ');

/// The whole file, with a header row. Rows are in date order; on one day, bleeding comes before notes.
String recordsToCsv(Buckets records) {
  final rows =
      <({String date, int order, List<Object?> cells})>[
        for (final r in records.periodDay)
          (
            date: r.data.date,
            order: 0,
            cells: [
              r.data.date,
              'bleeding',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              bleedingStatusLabel[bleedingStatus(r.data)] ?? '',
              r.data.flow ?? '',
              r.data.note,
            ],
          ),
        for (final r in records.symptom)
          (
            date: r.data.date,
            order: 1,
            cells: [
              r.data.date,
              'note',
              _num(r.data.typical),
              _num(worstOf(r.data)),
              r.data.strengthText ?? '',
              _where(r.data),
              (r.data.impacts ?? const <String>[]).join('; '),
              r.data.duration,
              _num(r.data.fatigue),
              '',
              '',
              r.data.words,
            ],
          ),
      ]..sort((a, b) {
        final d = a.date.compareTo(b.date);
        return d != 0 ? d : a.order.compareTo(b.order);
      });
  final out = StringBuffer()..write(recordsCsvColumns.join(','));
  for (final row in rows) {
    out
      ..write('\r\n')
      ..write(row.cells.map(csvCell).join(','));
  }
  out.write('\r\n');
  return out.toString();
}

String _csv(List<String> columns, Iterable<List<Object?>> rows) {
  final out = StringBuffer()..write(columns.join(','));
  for (final row in rows) {
    assert(row.length == columns.length);
    out
      ..write('\r\n')
      ..write(row.map(csvCell).join(','));
  }
  out.write('\r\n');
  return out.toString();
}

const periodsCsvColumns = [
  'period_started',
  'last_day_logged',
  'days_logged',
  'flow',
  'days_since_previous_start',
  'pain_at_worst_0_to_10',
];

/// Her logged periods, oldest first: one row per run of bleeding days (the period tracker's own list, see
/// period/periods.dart). Counts of days she logged; no average, no next date. The oldest has no "since".
String periodsToCsv(Buckets records) => _csv(periodsCsvColumns, [
  for (final p in loggedPeriods(records.periodDay, records.symptom).reversed)
    [p.start, p.end, p.days, p.flows, p.gap ?? '', _num(p.worstPain)],
]);

const careCsvColumns = [
  'kind',
  'date',
  'date_is',
  'stopped',
  'stopped_is',
  'name',
  'type',
  'dose',
  'helped',
  'side_effects',
  'why',
  'what_i_said',
  'what_i_was_told',
  'tests_or_what_was_done',
  'result_or_what_happened',
  'what_happened_next',
  'next_step',
  'notes',
];

/// 'exact' | 'month' | 'year', in words a spreadsheet reader understands. An approximate date keeps its
/// placeholder day in the date column, so this column is what stops "around 2019" reading as an exact day.
String _precision(String date, DatePrecision p) => date.isEmpty
    ? ''
    : switch (p) {
        'month' => 'month only',
        'year' => 'year only',
        _ => 'exact day',
      };

/// Treatments tried, appointments and health history, in that order, each oldest first. Her own entries, as
/// entered: what she ticked under "what happened next" is listed, never counted or judged here.
String careToCsv(Buckets records) {
  int byDate(String a, String b) => a.compareTo(b);
  final medicines = [...records.medicine]
    ..sort((a, b) => byDate(a.data.started, b.data.started));
  final appointments = [...records.appointment]
    ..sort((a, b) => byDate(a.data.date, b.data.date));
  final history = [...records.history]
    ..sort((a, b) => byDate(a.data.date, b.data.date));
  return _csv(careCsvColumns, [
    for (final m in medicines.map((r) => r.data))
      [
        'treatment',
        m.started,
        _precision(m.started, m.startedPrecision),
        m.stopped,
        _precision(m.stopped, m.stoppedPrecision),
        m.name,
        m.category ?? '',
        m.dose ?? '',
        m.helped ?? '',
        m.sideEffects ?? '',
        '',
        '',
        '',
        '',
        m.happened,
        '',
        '',
        '',
      ],
    for (final a in appointments.map((r) => r.data))
      [
        'appointment',
        a.date,
        _precision(a.date, a.datePrecision),
        '',
        '',
        a.who,
        a.seenBy ?? '',
        '',
        '',
        '',
        a.why,
        a.said ?? '',
        a.told,
        a.tests,
        '',
        (a.outcomes ?? const <String>[]).join('; '),
        a.next,
        a.notes,
      ],
    for (final h in history.map((r) => r.data))
      [
        'health history',
        h.date,
        _precision(h.date, h.datePrecision),
        '',
        '',
        '',
        h.type,
        '',
        '',
        '',
        '',
        '',
        h.told,
        h.done,
        h.result,
        '',
        '',
        '',
      ],
  ]);
}

const dailyCsvColumns = ['date', 'what', 'my_answer'];

/// What she tracks each day: one row for each answer, oldest first, in her order within a day. These answers are
/// kept on her phone only, so this file is also the one copy she can keep somewhere else.
String dailyToCsv(List<DailyTrack> tracks) {
  final dates = {for (final t in tracks) ...t.days.keys}.toList()..sort();
  return _csv(dailyCsvColumns, [
    for (final d in dates)
      for (final t in tracks)
        if (t.days[d] != null) [d, t.name, t.answers[t.days[d]!]],
  ]);
}
