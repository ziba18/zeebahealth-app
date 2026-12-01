// Shapes of the user-entered records kept in the backend's generic `health_records` store
// (see backend/app/models/record.py). Port of rn_legacy/types/records.ts.
// Dates are 'YYYY-MM-DD'; when `*Precision` is 'month' or 'year' the day (and month) are placeholders and
// the UI shows "Around …".
//
// Every data class keeps the JSON keys it does not know in `extra` and writes them back in toJson(), so a
// record saved by a newer build never loses fields when an older one edits it. Optional fields are null
// when absent; toJson() leaves null fields out, as the RN app did with `undefined`.

typedef Json = Map<String, dynamic>;

Json _clean(Json m) => m..removeWhere((_, v) => v == null);
Json _rest(Json j, Set<String> known) => {
  for (final e in j.entries)
    if (!known.contains(e.key)) e.key: e.value,
};
String _s(Object? v) => v is String ? v : (v == null ? '' : '$v');
String? _sn(Object? v) => v is String ? v : null;
num? _n(Object? v) => v is num ? v : null;
bool? _b(Object? v) => v is bool ? v : null;
List<String>? _ls(Object? v) =>
    v is List ? v.whereType<String>().toList() : null;

/// 'exact' | 'month' | 'year'
typedef DatePrecision = String;

/// 'None' | 'Light' | 'Medium' | 'Heavy'
typedef Flow = String;

/// 'voice' | 'typed' | 'quick'. 'quick' = the Today "Rough day" log, which has NO words.
typedef CaptureSource = String;

enum RecordKind {
  symptom,
  appointment,
  medicine,
  history,
  periodDay('period_day'),
  doctorNote('doctor_note');

  const RecordKind([this._wire]);
  final String? _wire;
  String get wire => _wire ?? name;
  static RecordKind? fromWire(String s) {
    for (final k in values) {
      if (k.wire == s) return k;
    }
    return null;
  }
}

/// Base for every record payload.
abstract class RecordData {
  Json toJson();
}

/// One symptom note. Older saved records only have date/words/where/score/duration/stopped/stoppedWords, so
/// every newer field is nullable and readers must tolerate its absence. Read strength through
/// logic/records/format.dart (`worstOf`, `formatStrength`), never `score` directly.
class SymptomData implements RecordData {
  String date;

  /// Sam's own words, verbatim (voice transcript or typed). '' for a quick "Rough day" log.
  String words;
  String where;

  /// Legacy single 0–10 score = "at worst". New code writes `worst` (and keeps `score` equal to it).
  num? score;

  /// 0–10 "usually".
  num? typical;

  /// 0–10 "at worst".
  num? worst;

  /// 'It varies' | 'Not sure', chosen instead of a number.
  String? strengthText;

  /// Named body zones, e.g. 'Lower tummy'.
  List<String>? zones;

  /// "Where" beyond the zones: her own words, or 'Not sure' / 'It varies'.
  String? whereText;

  /// "Got in the way of" chips. Never contains 'Not sure' / 'Skip' (filter before counting).
  List<String>? impacts;

  /// "When": period timing (a WHEN_OPTIONS value, 'Not sure' / 'It varies', or her own phrase). NOT how long.
  String? when;

  /// What has been tried, in Sam's words.
  String? tried;
  CaptureSource? source;

  /// Starter chip that opened the capture ('Pain today', …). Internal: never displayed as her words.
  String? tag;

  /// When the note was written (ISO 8601), only for notes about today.
  String? createdAt;

  /// "How long": her words ("Since Tuesday"); '' if not given.
  String duration;

  /// Legacy "stopped me doing things". New captures derive it from `impacts.length > 0`.
  bool? stopped;
  String stoppedWords;
  // Holistic fields, all optional and patient-entered.
  /// '1-2' | '3-5' | '6+'
  String? products;
  bool? flooding;
  bool? clots;
  bool? bleedingBetween;
  bool? bleedingAfterSex;
  bool? bowelPain;
  bool? urinePain;

  /// Tiredness 0–10 as given.
  num? fatigue;
  List<String>? skinHair;

  /// Mood in her own words (sensitive).
  String? mood;

  /// Weight or eating in her own words (sensitive).
  String? eating;
  Json extra;

  SymptomData({
    required this.date,
    this.words = '',
    this.where = '',
    this.score,
    this.typical,
    this.worst,
    this.strengthText,
    this.zones,
    this.whereText,
    this.impacts,
    this.when,
    this.tried,
    this.source,
    this.tag,
    this.createdAt,
    this.duration = '',
    this.stopped,
    this.stoppedWords = '',
    this.products,
    this.flooding,
    this.clots,
    this.bleedingBetween,
    this.bleedingAfterSex,
    this.bowelPain,
    this.urinePain,
    this.fatigue,
    this.skinHair,
    this.mood,
    this.eating,
    Json? extra,
  }) : extra = extra ?? {};

  static const _keys = {
    'date',
    'words',
    'where',
    'score',
    'typical',
    'worst',
    'strengthText',
    'zones',
    'whereText',
    'impacts',
    'when',
    'tried',
    'source',
    'tag',
    'createdAt',
    'duration',
    'stopped',
    'stoppedWords',
    'products',
    'flooding',
    'clots',
    'bleedingBetween',
    'bleedingAfterSex',
    'bowelPain',
    'urinePain',
    'fatigue',
    'skinHair',
    'mood',
    'eating',
  };

  factory SymptomData.fromJson(Json j) => SymptomData(
    date: _s(j['date']),
    words: _s(j['words']),
    where: _s(j['where']),
    score: _n(j['score']),
    typical: _n(j['typical']),
    worst: _n(j['worst']),
    strengthText: _sn(j['strengthText']),
    zones: _ls(j['zones']),
    whereText: _sn(j['whereText']),
    impacts: _ls(j['impacts']),
    when: _sn(j['when']),
    tried: _sn(j['tried']),
    source: _sn(j['source']),
    tag: _sn(j['tag']),
    createdAt: _sn(j['createdAt']),
    duration: _s(j['duration']),
    stopped: _b(j['stopped']),
    stoppedWords: _s(j['stoppedWords']),
    products: _sn(j['products']),
    flooding: _b(j['flooding']),
    clots: _b(j['clots']),
    bleedingBetween: _b(j['bleedingBetween']),
    bleedingAfterSex: _b(j['bleedingAfterSex']),
    bowelPain: _b(j['bowelPain']),
    urinePain: _b(j['urinePain']),
    fatigue: _n(j['fatigue']),
    skinHair: _ls(j['skinHair']),
    mood: _sn(j['mood']),
    eating: _sn(j['eating']),
    extra: _rest(j, _keys),
  );

  @override
  Json toJson() => {
    ...extra,
    ..._clean({
      'date': date,
      'words': words,
      'where': where,
      'score': score,
      'typical': typical,
      'worst': worst,
      'strengthText': strengthText,
      'zones': zones,
      'whereText': whereText,
      'impacts': impacts,
      'when': when,
      'tried': tried,
      'source': source,
      'tag': tag,
      'createdAt': createdAt,
      'duration': duration,
      'stoppedWords': stoppedWords,
      'products': products,
      'flooding': flooding,
      'clots': clots,
      'bleedingBetween': bleedingBetween,
      'bleedingAfterSex': bleedingAfterSex,
      'bowelPain': bowelPain,
      'urinePain': urinePain,
      'fatigue': fatigue,
      'skinHair': skinHair,
      'mood': mood,
      'eating': eating,
    }),
    // `stopped` is part of the old shape and is written even when null.
    'stopped': stopped,
  };

  SymptomData copy() => SymptomData.fromJson(toJson());
}

class AppointmentData implements RecordData {
  String date;
  DatePrecision datePrecision;

  /// Free text: the person or place. Older records only have this, not `seenBy`.
  String who;

  /// SEEN_BY_OPTIONS value (evidence pack, 18 Nov 2026). Null on older records.
  String? seenBy;

  /// "What I said", in her words.
  String? said;

  /// "What happened next" as she ticked it: OUTCOME_OPTIONS values. Counted, never judged.
  List<String>? outcomes;
  String why;
  String told;
  String tests;
  String next;
  String notes;
  Json extra;

  AppointmentData({
    required this.date,
    this.datePrecision = 'exact',
    this.who = '',
    this.seenBy,
    this.said,
    this.outcomes,
    this.why = '',
    this.told = '',
    this.tests = '',
    this.next = '',
    this.notes = '',
    Json? extra,
  }) : extra = extra ?? {};

  static const _keys = {
    'date',
    'datePrecision',
    'who',
    'seenBy',
    'said',
    'outcomes',
    'why',
    'told',
    'tests',
    'next',
    'notes',
  };

  factory AppointmentData.fromJson(Json j) => AppointmentData(
    date: _s(j['date']),
    datePrecision: _sn(j['datePrecision']) ?? 'exact',
    who: _s(j['who']),
    seenBy: _sn(j['seenBy']),
    said: _sn(j['said']),
    outcomes: _ls(j['outcomes']),
    why: _s(j['why']),
    told: _s(j['told']),
    tests: _s(j['tests']),
    next: _s(j['next']),
    notes: _s(j['notes']),
    extra: _rest(j, _keys),
  );

  @override
  Json toJson() => {
    ...extra,
    ..._clean({
      'date': date,
      'datePrecision': datePrecision,
      'who': who,
      'seenBy': seenBy,
      'said': said,
      'outcomes': outcomes,
      'why': why,
      'told': told,
      'tests': tests,
      'next': next,
      'notes': notes,
    }),
  };

  AppointmentData copy() => AppointmentData.fromJson(toJson());
}

/// A medicine record is any treatment she has tried (shown as "Treatments tried" since 18 Nov 2026).
class MedicineData implements RecordData {
  String name;

  /// TREATMENT_CATEGORIES value; null on older records (read as a medicine).
  String? category;
  String? dose;
  String started;
  DatePrecision startedPrecision;

  /// '' = ongoing
  String stopped;
  DatePrecision stoppedPrecision;
  String happened;

  /// 'Helped' | 'A little' | 'No' | 'Not sure'; null = not answered.
  String? helped;

  /// Side effects in her own words.
  String? sideEffects;
  Json extra;

  MedicineData({
    required this.name,
    this.category,
    this.dose,
    this.started = '',
    this.startedPrecision = 'exact',
    this.stopped = '',
    this.stoppedPrecision = 'exact',
    this.happened = '',
    this.helped,
    this.sideEffects,
    Json? extra,
  }) : extra = extra ?? {};

  static const _keys = {
    'name',
    'category',
    'dose',
    'started',
    'startedPrecision',
    'stopped',
    'stoppedPrecision',
    'happened',
    'helped',
    'sideEffects',
  };

  factory MedicineData.fromJson(Json j) => MedicineData(
    name: _s(j['name']),
    category: _sn(j['category']),
    dose: _sn(j['dose']),
    started: _s(j['started']),
    startedPrecision: _sn(j['startedPrecision']) ?? 'exact',
    stopped: _s(j['stopped']),
    stoppedPrecision: _sn(j['stoppedPrecision']) ?? 'exact',
    happened: _s(j['happened']),
    helped: _sn(j['helped']),
    sideEffects: _sn(j['sideEffects']),
    extra: _rest(j, _keys),
  );

  @override
  Json toJson() => {
    ...extra,
    ..._clean({
      'name': name,
      'category': category,
      'dose': dose,
      'started': started,
      'startedPrecision': startedPrecision,
      'stopped': stopped,
      'stoppedPrecision': stoppedPrecision,
      'happened': happened,
      'helped': helped,
      'sideEffects': sideEffects,
    }),
  };

  MedicineData copy() => MedicineData.fromJson(toJson());
}

/// 'Told to me by a doctor' | 'Test or scan' | 'Procedure or surgery' | 'Emergency visit'
typedef HistoryType = String;

class HistoryData implements RecordData {
  HistoryType type;
  String date;
  DatePrecision datePrecision;
  String told;
  String done;
  String result;
  Json extra;

  HistoryData({
    required this.type,
    required this.date,
    this.datePrecision = 'exact',
    this.told = '',
    this.done = '',
    this.result = '',
    Json? extra,
  }) : extra = extra ?? {};

  static const _keys = {
    'type',
    'date',
    'datePrecision',
    'told',
    'done',
    'result',
  };

  factory HistoryData.fromJson(Json j) => HistoryData(
    type: _s(j['type']),
    date: _s(j['date']),
    datePrecision: _sn(j['datePrecision']) ?? 'exact',
    told: _s(j['told']),
    done: _s(j['done']),
    result: _s(j['result']),
    extra: _rest(j, _keys),
  );

  @override
  Json toJson() => {
    ...extra,
    'type': type,
    'date': date,
    'datePrecision': datePrecision,
    'told': told,
    'done': done,
    'result': result,
  };

  HistoryData copy() => HistoryData.fromJson(toJson());
}

/// Log-bleeding status: 'started' | 'ongoing' | 'ended' | 'spotting'. Spotting is its own status, never
/// inferred from flow.
typedef BleedingStatus = String;

/// One logged bleeding day. Older records have isStart/isEnd/flow but no `status`; read the status through
/// `bleedingStatus()` in logic/records/format.dart. `flow` is optional with no default.
class PeriodDayData implements RecordData {
  String date;
  BleedingStatus? status;
  bool isStart;
  bool isEnd;
  Flow? flow;
  String note;
  Json extra;

  PeriodDayData({
    required this.date,
    this.status,
    this.isStart = false,
    this.isEnd = false,
    this.flow,
    this.note = '',
    Json? extra,
  }) : extra = extra ?? {};

  static const _keys = {'date', 'status', 'isStart', 'isEnd', 'flow', 'note'};

  factory PeriodDayData.fromJson(Json j) => PeriodDayData(
    date: _s(j['date']),
    status: _sn(j['status']),
    isStart: _b(j['isStart']) ?? false,
    isEnd: _b(j['isEnd']) ?? false,
    flow: _sn(j['flow']),
    note: _s(j['note']),
    extra: _rest(j, _keys),
  );

  @override
  Json toJson() => {
    ...extra,
    ..._clean({
      'date': date,
      'status': status,
      'isStart': isStart,
      'isEnd': isEnd,
      'flow': flow,
      'note': note,
    }),
  };

  PeriodDayData copy() => PeriodDayData.fromJson(toJson());
}

class DoctorNoteData implements RecordData {
  String text;
  Json extra;

  DoctorNoteData({required this.text, Json? extra}) : extra = extra ?? {};

  factory DoctorNoteData.fromJson(Json j) =>
      DoctorNoteData(text: _s(j['text']), extra: _rest(j, const {'text'}));

  @override
  Json toJson() => {...extra, 'text': text};
}

RecordData recordDataFromJson(RecordKind kind, Json j) => switch (kind) {
  RecordKind.symptom => SymptomData.fromJson(j),
  RecordKind.appointment => AppointmentData.fromJson(j),
  RecordKind.medicine => MedicineData.fromJson(j),
  RecordKind.history => HistoryData.fromJson(j),
  RecordKind.periodDay => PeriodDayData.fromJson(j),
  RecordKind.doctorNote => DoctorNoteData.fromJson(j),
};

/// One stored record (port of `Rec<T>`).
class Rec<T extends RecordData> {
  final String id;
  final T data;
  final String createdAt;

  /// Saved on this phone, not yet sent (offline outbox).
  final bool pending;

  const Rec({
    required this.id,
    required this.data,
    required this.createdAt,
    this.pending = false,
  });

  Rec<T> withData(T d) =>
      Rec(id: id, data: d, createdAt: createdAt, pending: pending);

  Json toJson() => {
    'id': id,
    'data': data.toJson(),
    'createdAt': createdAt,
    if (pending) 'pending': true,
  };
}

/// Build a Rec whose type argument matches [kind] (`Rec<SymptomData>` for a symptom, …). Use this, not
/// `Rec(...)`, whenever the kind is only known at run time: Buckets casts each list to its own type.
Rec<RecordData> recFor(
  RecordKind kind, {
  required String id,
  required RecordData data,
  required String createdAt,
  bool pending = false,
}) => switch (kind) {
  RecordKind.symptom => Rec<SymptomData>(
    id: id,
    data: data as SymptomData,
    createdAt: createdAt,
    pending: pending,
  ),
  RecordKind.appointment => Rec<AppointmentData>(
    id: id,
    data: data as AppointmentData,
    createdAt: createdAt,
    pending: pending,
  ),
  RecordKind.medicine => Rec<MedicineData>(
    id: id,
    data: data as MedicineData,
    createdAt: createdAt,
    pending: pending,
  ),
  RecordKind.history => Rec<HistoryData>(
    id: id,
    data: data as HistoryData,
    createdAt: createdAt,
    pending: pending,
  ),
  RecordKind.periodDay => Rec<PeriodDayData>(
    id: id,
    data: data as PeriodDayData,
    createdAt: createdAt,
    pending: pending,
  ),
  RecordKind.doctorNote => Rec<DoctorNoteData>(
    id: id,
    data: data as DoctorNoteData,
    createdAt: createdAt,
    pending: pending,
  ),
};

/// A stored record read back from JSON (offline cache).
Rec<RecordData> recFromJson(RecordKind kind, Json j) => recFor(
  kind,
  id: _s(j['id']),
  data: recordDataFromJson(kind, (j['data'] as Map).cast<String, dynamic>()),
  createdAt: _s(j['createdAt']),
  pending: j['pending'] == true,
);

class Cycle {
  final String start;
  final String? end;

  /// Period length in days, inclusive.
  final int? length;

  /// Days from this start to the next start.
  final int? cycleLength;

  const Cycle({required this.start, this.end, this.length, this.cycleLength});
}

/// All of her records, one list per kind (port of `Buckets`). Treated as immutable: stores replace it.
class Buckets {
  final List<Rec<SymptomData>> symptom;
  final List<Rec<AppointmentData>> appointment;
  final List<Rec<MedicineData>> medicine;
  final List<Rec<HistoryData>> history;
  final List<Rec<PeriodDayData>> periodDay;
  final List<Rec<DoctorNoteData>> doctorNote;

  const Buckets({
    this.symptom = const [],
    this.appointment = const [],
    this.medicine = const [],
    this.history = const [],
    this.periodDay = const [],
    this.doctorNote = const [],
  });

  List<Rec<RecordData>> of(RecordKind k) => switch (k) {
    RecordKind.symptom => symptom,
    RecordKind.appointment => appointment,
    RecordKind.medicine => medicine,
    RecordKind.history => history,
    RecordKind.periodDay => periodDay,
    RecordKind.doctorNote => doctorNote,
  };

  /// A copy with the list for [k] replaced.
  Buckets withKind(RecordKind k, List<Rec<RecordData>> list) => Buckets(
    symptom: k == RecordKind.symptom
        ? list.cast<Rec<SymptomData>>().toList()
        : symptom,
    appointment: k == RecordKind.appointment
        ? list.cast<Rec<AppointmentData>>().toList()
        : appointment,
    medicine: k == RecordKind.medicine
        ? list.cast<Rec<MedicineData>>().toList()
        : medicine,
    history: k == RecordKind.history
        ? list.cast<Rec<HistoryData>>().toList()
        : history,
    periodDay: k == RecordKind.periodDay
        ? list.cast<Rec<PeriodDayData>>().toList()
        : periodDay,
    doctorNote: k == RecordKind.doctorNote
        ? list.cast<Rec<DoctorNoteData>>().toList()
        : doctorNote,
  );

  /// Mutable copy of every list, for building up a fresh Buckets.
  Map<RecordKind, List<Rec<RecordData>>> toLists() => {
    for (final k in RecordKind.values) k: [...of(k)],
  };

  static Buckets fromLists(Map<RecordKind, List<Rec<RecordData>>> m) {
    var b = const Buckets();
    for (final e in m.entries) {
      b = b.withKind(e.key, e.value);
    }
    return b;
  }
}
