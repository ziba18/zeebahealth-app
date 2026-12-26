// Port of rn_legacy/lib/preview/seed.ts.
// The "Sam" persona used in design-preview mode — ported from the Lovable prototype
// (design/lovable-reference/ZeebaApp.tsx, initial* arrays) and mapped onto our record types.
// Preview "today" is 2026-09-24 (SharedEnv.previewToday).
import '../domain/records/dates.dart';
import '../env.dart';
import '../models/profile.dart';
import '../models/records.dart';

final _legs = RegExp('legs', caseSensitive: false);
final _back = RegExp('back', caseSensitive: false);

SymptomData _symptom(
  String date,
  String words,
  String where,
  int worst,
  String duration,
  bool stopped,
  String stoppedWords, {
  List<String>? impacts,
  bool? urinePain,
  bool? bowelPain,
  String? mood,
  List<String>? zones,
}) => SymptomData(
  date: date,
  words: words,
  where: where,
  worst: worst,
  score: worst,
  duration: duration,
  stopped: stopped,
  stoppedWords: stoppedWords,
  source: 'typed',
  zones:
      zones ??
      [
        'Lower tummy centre',
        if (_legs.hasMatch(where)) 'Legs',
        if (_back.hasMatch(where)) 'Lower back',
      ],
  impacts: impacts,
  urinePain: urinePain,
  bowelPain: bowelPain,
  mood: mood,
);

List<SymptomData> _symptoms() => [
  _symptom(
    '2026-07-08',
    'Dull ache low down that would not settle.',
    'Lower belly',
    4,
    'Most of the evening',
    false,
    '',
  ),
  _symptom(
    '2026-07-19',
    'Sharp pain across my lower belly and my back felt tight.',
    'Lower belly and lower back',
    6,
    'About three hours',
    true,
    'I had to cancel plans.',
    impacts: ['Cancelled plans'],
  ),
  _symptom(
    '2026-07-25',
    'Stinging, dragging pain low down when I passed urine, and I needed to go much more often. It felt sore all day.',
    'Lower belly, just above the pubic bone',
    5,
    'All day, worse each time I went',
    true,
    'I could not concentrate at work.',
    urinePain: true,
  ),
  _symptom(
    '2026-07-31',
    'Tired all day and a heavy feeling low down.',
    'Lower belly',
    5,
    'All day',
    false,
    '',
  ),
  _symptom(
    '2026-08-09',
    'Squeezing pain that came in waves.',
    'Across my lower belly',
    7,
    'On and off all day',
    true,
    'I left work early.',
    impacts: ['Left work or study early'],
    mood: 'Low and flat all day, and I cried on the way home.',
  ),
  _symptom(
    '2026-08-16',
    'Pain down both legs and I felt very worn out.',
    'Lower belly and legs',
    7,
    'From lunchtime until bedtime',
    true,
    'I could not cook.',
  ),
  _symptom(
    '2026-08-22',
    'It hurt low down when I opened my bowels, a sharp stabbing pain deep inside. It only happens around my period.',
    'Lower belly and deep inside',
    7,
    'A few minutes each time, then an ache for about an hour',
    true,
    'I was late for work because I could not leave the toilet.',
    bowelPain: true,
    zones: ['Lower tummy centre', 'Deep inside', 'Bottom'],
  ),
  _symptom(
    '2026-08-24',
    'A dull, heavy pain low down.',
    'Lower belly',
    5,
    'A few hours',
    false,
    '',
  ),
  _symptom(
    '2026-09-02',
    'Sharp pain across my lower belly.',
    'Across my lower belly',
    8,
    'Most of the morning',
    true,
    'I was too sore to get out of bed.',
    mood: 'Irritable and worn down, I snapped at people.',
  ),
  _symptom(
    '2026-09-07',
    'Squeezing pain and I felt dizzy.',
    'Lower belly',
    6,
    'About four hours',
    false,
    '',
  ),
  _symptom(
    '2026-09-11',
    'Squeezing pain across my lower belly. I have had pain like this for about 12 years.',
    'Across my lower belly',
    6,
    'On and off all day',
    false,
    '',
  ),
  _symptom(
    '2026-09-13',
    'Sharp pain across my lower belly and down both legs.',
    'Lower belly and both legs',
    8,
    'Most of the morning',
    true,
    'I was too sore to go to work.',
  ),
  _symptom(
    '2026-09-15',
    'I felt very tired and had a heavy, squeezing pain low down.',
    'Lower belly',
    6,
    'From lunchtime until bedtime',
    false,
    '',
  ),
  _symptom(
    '2026-09-17',
    'The pain was sharp and went down my legs. I also felt dizzy and lightheaded.',
    'Lower belly and legs',
    9,
    'About five hours',
    true,
    "I couldn't stand up without help.",
  ),
  _symptom(
    '2026-09-19',
    'Squeezing pain across my lower belly and I felt very tired.',
    'Across my lower belly',
    7,
    'On and off all day',
    true,
    'I had to lie down for the afternoon.',
  ),
  _symptom(
    '2026-09-21',
    'Sharp pain low down that was worse during my period.',
    'Lower belly',
    8,
    'From early morning until evening',
    true,
    'I could not do the shopping or cook.',
  ),
  _symptom(
    '2026-09-23',
    'Strong squeezing pain across my lower belly, sometimes running down my legs.',
    'Lower belly and legs',
    8,
    'About six hours',
    true,
    'I had to leave work and go home.',
    impacts: ['Left work or study early'],
  ),
  _symptom(
    '2026-09-24',
    'Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired.',
    'Across my lower belly and down my legs',
    9,
    'Since early this morning',
    true,
    "I couldn't move around or stand without help.",
  ),
];

List<PeriodDayData> _period(List<(String, Flow, String?)> dates) => [
  for (var i = 0; i < dates.length; i++)
    () {
      final status = i == 0
          ? 'started'
          : (i == dates.length - 1 ? 'ended' : 'ongoing');
      return PeriodDayData(
        date: dates[i].$1,
        status: status,
        isStart: status == 'started',
        isEnd: status == 'ended',
        flow: dates[i].$2,
        note: dates[i].$3 ?? '',
      );
    }(),
];

List<PeriodDayData> _periodDays() => [
  ..._period([
    ('2026-09-18', 'Medium', null),
    ('2026-09-19', 'Heavy', null),
    ('2026-09-20', 'Heavy', null),
    ('2026-09-21', 'Medium', null),
    ('2026-09-22', 'Medium', null),
    ('2026-09-23', 'Medium', null),
  ]),
  ..._period([
    ('2026-08-21', 'Medium', null),
    ('2026-08-22', 'Heavy', 'Had to change every hour'),
    ('2026-08-23', 'Heavy', null),
    ('2026-08-24', 'Medium', null),
    ('2026-08-25', 'Medium', null),
    ('2026-08-26', 'Medium', null),
  ]),
  ..._period([
    ('2026-07-24', 'Medium', null),
    ('2026-07-25', 'Heavy', null),
    ('2026-07-26', 'Heavy', null),
    ('2026-07-27', 'Medium', null),
    ('2026-07-28', 'Medium', null),
    ('2026-07-29', 'Medium', null),
  ]),
  ..._period([
    ('2026-06-26', 'Medium', null),
    ('2026-06-27', 'Heavy', null),
    ('2026-06-28', 'Heavy', null),
    ('2026-06-29', 'Heavy', null),
    ('2026-06-30', 'Medium', null),
    ('2026-07-01', 'Medium', null),
    ('2026-07-02', 'Medium', null),
  ]),
];

List<AppointmentData> _appointments() => [
  AppointmentData(
    date: '2015-06-01',
    datePrecision: 'month',
    who: 'GP',
    seenBy: 'GP',
    outcomes: ['Scan', 'New prescription'],
    why: 'Very sharp pain during my periods and heavy bleeding',
    told: 'The ultrasound showed nothing. Maybe it could be in your mind.',
    tests: 'Ultrasound. Birth control pills and pain relievers.',
    next: 'Come back if it continues.',
    notes: '',
  ),
  AppointmentData(
    date: '2018-05-01',
    datePrecision: 'month',
    who: 'Different clinic',
    seenBy: 'Other',
    outcomes: ['Scan', 'Come back if it gets worse'],
    why: 'The pain was getting worse each month',
    told: "We didn't find anything on the scan.",
    tests: 'Another ultrasound. Pain relievers.',
    next: 'Return if it gets worse.',
    notes: '',
  ),
  AppointmentData(
    date: '2020-03-01',
    datePrecision: 'month',
    who: 'Hospital clinic',
    seenBy: 'Other specialist',
    outcomes: ['Something else'],
    why: 'Ongoing pain and heavy bleeding',
    told: 'There are fibroids, and another problem with my bowel.',
    tests: 'A procedure was arranged for the fibroids.',
    next: 'Follow up after the procedure.',
    notes: '',
  ),
  AppointmentData(
    date: '2026-09-24',
    datePrecision: 'exact',
    who: 'Specialist clinic',
    seenBy: 'Gynaecology',
    why: 'The pain is too much to work or move around',
    told: '',
    tests: 'An examination, an ultrasound and an MRI were arranged.',
    next: '',
    notes: "I arrived crying and couldn't stand without help.",
  ),
];

List<MedicineData> _medicines() => [
  MedicineData(
    name: 'Birth control pills',
    category: 'The pill',
    started: '2015-06-01',
    startedPrecision: 'month',
    stopped: '2016-06-01',
    stoppedPrecision: 'month',
    happened: 'No relief from the pain.',
    helped: 'No',
  ),
  MedicineData(
    name: 'Pain relievers',
    category: 'Painkiller',
    started: '2015-06-01',
    startedPrecision: 'month',
    stopped: '',
    stoppedPrecision: 'exact',
    happened: 'Sometimes helps for a short while, often no relief.',
    helped: 'A little',
  ),
  MedicineData(
    name: 'Cortisone injections at the emergency department',
    category: 'Something else',
    started: '2019-04-01',
    startedPrecision: 'month',
    stopped: '2019-04-01',
    stoppedPrecision: 'month',
    happened: 'Gave me a little relief for a few days.',
    helped: 'A little',
  ),
];

List<HistoryData> _history() => [
  HistoryData(
    type: 'Test or scan',
    date: '2015-06-01',
    datePrecision: 'month',
    told: 'Nothing was found.',
    done: 'Ultrasound',
    result: 'I was sent home with no answers.',
  ),
  HistoryData(
    type: 'Test or scan',
    date: '2018-05-01',
    datePrecision: 'month',
    told: 'Nothing was found.',
    done: 'Ultrasound',
    result: 'Still no explanation for the pain.',
  ),
  HistoryData(
    type: 'Emergency visit',
    date: '2019-04-01',
    datePrecision: 'month',
    told: '',
    done: 'Cortisone injection and pain medication',
    result: 'Some relief for a few days, then the pain came back.',
  ),
  HistoryData(
    type: 'Told to me by a doctor',
    date: '2020-03-01',
    datePrecision: 'month',
    told: 'I have fibroids and another problem with my bowel.',
    done: '',
    result: 'I was told these could be part of it.',
  ),
  HistoryData(
    type: 'Procedure or surgery',
    date: '2020-06-01',
    datePrecision: 'month',
    told: '',
    done: 'A procedure for the fibroids',
    result: 'The pain eased for a while, then it came back.',
  ),
];

// The newest record keeps 14:10 (the pinned preview day); older ones vary so the Timeline doesn't read as one batch.
const _times = ['14:10', '08:35', '19:20', '12:05', '21:40', '07:50', '16:25'];

List<Rec<T>> _recs<T extends RecordData>(
  String kind,
  List<T> items,
  String Function(T t) dateOf,
) => [
  for (var i = 0; i < items.length; i++)
    Rec<T>(
      id: 'seed-$kind-${i + 1}',
      data: items[i],
      createdAt: '${dateOf(items[i])}T${_times[i % _times.length]}:00.000Z',
    ),
];

bool _seedEmpty() {
  try {
    return RegExp(
      r'[?&]seed=empty\b',
    ).hasMatch(Uri.base.query.isEmpty ? '' : '?${Uri.base.query}');
  } catch (_) {
    return false;
  }
}

/// A fresh copy of Sam's records, every call (so edits never mutate the seed).
Buckets sampleBuckets() {
  // Design preview only: /doctor?seed=empty shows the first-run screens (no records at all).
  if (SharedEnv.isPreview && _seedEmpty()) return const Buckets();
  return Buckets(
    symptom: _recs('symptom', _symptoms(), (d) => d.date),
    periodDay: _recs('period', _periodDays(), (d) => d.date),
    appointment: _recs('appointment', _appointments(), (d) => d.date),
    medicine: _recs('medicine', _medicines(), (d) => d.started),
    history: _recs('history', _history(), (d) => d.date),
  );
}

/// Design preview only, never a real user: Sam's seed plus made-up entries dated back from the preview's
/// "today", so the dashboards (last 7 days, last 12 weeks, each beside the same time before) are filled in.
/// Same pattern as the synthetic rows in design/dashboards/make_dataset.py: a pain number on every one of the
/// last 14 days, and before her first seed note a scatter of entries that gather around two more periods.
/// Fixed arithmetic, no clock and no randomness from outside: the same rows every time. Ids start "preview-".
Buckets sampleBucketsWithRecent() {
  final seed = sampleBuckets();
  if (seed.symptom.isEmpty) return seed;
  final today = SharedEnv.previewToday;
  // A small fixed generator (the same numbers on a phone and in a browser).
  var state = 18;
  double next() {
    state = (state * 48271) % 2147483647;
    return state / 2147483647;
  }

  int between(int lo, int hi) => lo + (next() * (hi - lo + 1)).floor();

  final noteDates = {for (final r in seed.symptom) r.data.date};
  final firstNote = noteDates.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
  final firstPeriod = seed.periodDay
      .map((r) => r.data.date)
      .fold<String>(firstNote, (a, b) => b.compareTo(a) < 0 ? b : a);

  // Two more periods, 28 and 56 days before her first seed one.
  final extraPeriods = <PeriodDayData>[
    for (final back in const [56, 28])
      ..._period([
        for (final (i, flow) in const [
          'Medium',
          'Heavy',
          'Heavy',
          'Medium',
          'Medium',
          'Light',
        ].indexed)
          (addDays(firstPeriod, i - back), flow, null),
      ]),
  ];
  final bleedDates = {
    for (final r in seed.periodDay) r.data.date,
    for (final d in extraPeriods) d.date,
  };

  const impacts = [
    'Left work or study early',
    'Cancelled plans',
    'Day off work or study',
    'Broken sleep',
  ];
  final extraNotes = <SymptomData>[];
  final start = addDays(today, -167);
  final lastFortnight = addDays(today, -13);
  for (var d = start; d.compareTo(today) <= 0; d = addDays(d, 1)) {
    if (noteDates.contains(d)) continue;
    final nearBleed = [
      0,
      1,
      2,
    ].any((k) => bleedDates.contains(addDays(d, k)));
    final daily = d.compareTo(lastFortnight) >= 0;
    final early = d.compareTo(firstNote) < 0;
    final roll = next();
    if (!daily && !(early && roll < (nearBleed ? 0.75 : 0.2))) continue;
    final score = nearBleed ? between(6, 9) : between(2, 6);
    final zones = <String>[
      if (next() < 0.85) 'Lower tummy centre',
      if (next() < 0.35) 'Lower back',
      if (score >= 7 && next() < 0.3) 'Legs',
      if (next() < 0.2) 'Left hip',
      if (nearBleed && next() < 0.15) 'Deep inside',
    ];
    if (zones.isEmpty) zones.add('Lower back');
    final stopped = score >= 7 || (score >= 5 && next() < 0.3);
    extraNotes.add(
      SymptomData(
        date: d,
        worst: score,
        score: score,
        source: 'quick',
        zones: zones,
        stopped: stopped,
        impacts: stopped && next() < 0.7
            ? [impacts[between(0, impacts.length - 1)]]
            : null,
      ),
    );
  }

  List<Rec<T>> extra<T extends RecordData>(
    String kind,
    List<T> items,
    String Function(T t) dateOf,
  ) => [
    for (final (i, item) in items.indexed)
      Rec<T>(
        id: 'preview-$kind-${i + 1}',
        data: item,
        createdAt:
            '${dateOf(item)}T${_times[(i + 3) % _times.length]}:00.000Z',
      ),
  ];

  return Buckets(
    symptom: [...seed.symptom, ...extra('symptom', extraNotes, (d) => d.date)],
    periodDay: [
      ...seed.periodDay,
      ...extra('period', extraPeriods, (d) => d.date),
    ],
    appointment: seed.appointment,
    medicine: [
      ...seed.medicine,
      ...extra('medicine', [
        MedicineData(
          name: previewTablets,
          category: 'The pill',
          dose: 'One a day',
          started: addDays(today, -42),
          startedPrecision: 'exact',
          stopped: '',
          stoppedPrecision: 'exact',
        ),
      ], (d) => d.started),
    ],
    history: seed.history,
  );
}

/// The treatment Sam started six weeks before the preview's today.
const previewTablets = 'Mini pill';

const previewProfile = Profile({
  'id': 'preview-sam',
  'display_name': 'Sam',
  'date_of_birth': null,
  'avatar_url': null,
  'average_cycle_length': 28,
  'average_period_length': 6,
  'cycle_regularity': 'unknown',
  'onboarding_complete': true,
  'timezone': 'Europe/London',
  'dark_mode': false,
  'notifications_enabled': false,
  'daily_log_reminder_enabled': false,
  'daily_log_reminder_time': '20:00',
  'created_at': '2026-09-01T09:00:00.000Z',
  'updated_at': '2026-09-01T09:00:00.000Z',
});

const previewEmail = 'sam@example.com';
