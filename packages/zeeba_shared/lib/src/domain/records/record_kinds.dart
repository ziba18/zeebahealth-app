// Port of rn_legacy/components/zeeba/records/recordKinds.ts (data + display text only).
// Records (Profile → Records, and record details opened from Timeline): kinds, labels and the
// display text for each record. All dates go through format.dart, so approximate
// dates always read approximate ("Around April 2019"), never as a made-up exact day.
//
// The RN `RecordDataKind` ('medicine' | 'appointment' | 'history') is the matching subset of [RecordKind].
import '../../models/records.dart';
import 'dates.dart';
import 'format.dart';

/// Store kinds that are "records".
const recordDataKinds = [
  RecordKind.medicine,
  RecordKind.appointment,
  RecordKind.history,
];

const historyTypes = <HistoryType>[
  'Told to me by a doctor',
  'Test or scan',
  'Procedure or surgery',
  'Emergency visit',
];

class KindInfo {
  /// Route segment used by the Profile list screens: Routes.records(slug). 'medicines' | 'appointments' | 'history'.
  final String slug;

  /// List screen title + the BackChevron label pointing at it.
  final String listTitle;

  /// Detail screen title for an existing record.
  final String title;

  /// Detail screen title for a new record.
  final String newTitle;
  final String empty;
  final String addLabel;
  final String saved;
  final String deleted;
  const KindInfo({
    required this.slug,
    required this.listTitle,
    required this.title,
    required this.newTitle,
    required this.empty,
    required this.addLabel,
    required this.saved,
    required this.deleted,
  });
}

const kindInfo = <RecordKind, KindInfo>{
  RecordKind.medicine: KindInfo(
    // Shown as "Treatments tried" since 18 Nov 2026 (the store kind and route slug stay 'medicine' / 'medicines').
    slug: 'medicines',
    listTitle: 'Treatments tried',
    title: 'Treatment',
    newTitle: 'Add a treatment',
    empty: 'No treatments yet.',
    addLabel: 'Add a treatment',
    saved: 'Treatment saved.',
    deleted: 'Treatment deleted.',
  ),
  RecordKind.appointment: KindInfo(
    slug: 'appointments',
    listTitle: 'Appointments',
    title: 'Appointment',
    newTitle: 'Add an appointment',
    empty: 'No appointments yet.',
    addLabel: 'Add an appointment',
    saved: 'Appointment saved.',
    deleted: 'Appointment deleted.',
  ),
  RecordKind.history: KindInfo(
    slug: 'history',
    listTitle: 'Health history',
    title: 'Health history',
    newTitle: 'Add to health history',
    empty: 'No health history yet.',
    addLabel: 'Add to health history',
    saved: 'Saved to health history.',
    deleted: 'Entry deleted.',
  ),
};

/// Accepts the list slug ("medicines"), the store kind ("medicine") or Timeline's plural
/// ("appointments") — whatever a route passes. Unknown → null.
RecordKind? toDataKind(String? raw) {
  final v = raw?.toLowerCase();
  if (v == 'medicine' || v == 'medicines') return RecordKind.medicine;
  if (v == 'appointment' || v == 'appointments') return RecordKind.appointment;
  if (v == 'history' || v == 'health' || v == 'health-history') {
    return RecordKind.history;
  }
  return null;
}

// ---- display text -------------------------------------------------------------------------

/// "Around April 2019" for a one-off (identical start/stop collapse),
/// "Started around June 2015 · Stopped around June 2016", "Started Thu 24 Sep".
String medicineDates(MedicineData m) {
  final started = formatRecordDateInline(m.started, m.startedPrecision);
  final stopped = formatRecordDateInline(m.stopped, m.stoppedPrecision);
  if (started.isEmpty) return stopped.isNotEmpty ? 'Stopped $stopped' : '';
  if (m.stopped.isNotEmpty &&
      m.stopped == m.started &&
      m.stoppedPrecision == m.startedPrecision) {
    return formatRecordDate(m.started, m.startedPrecision);
  }
  return joinFacts([
    'Started $started',
    stopped.isNotEmpty ? 'Stopped $stopped' : '',
  ]);
}

String recordTitle(RecordKind kind, RecordData data) {
  if (kind == RecordKind.medicine) {
    final n = (data as MedicineData).name.trim();
    return n.isNotEmpty ? n : 'Treatment';
  }
  if (kind == RecordKind.appointment) {
    // The name she typed, else her "Who you saw" answer (the form accepts either), else the kind.
    final a = data as AppointmentData;
    final w = a.who.trim();
    if (w.isNotEmpty) return w;
    final seen = (a.seenBy ?? '').trim();
    return seen.isNotEmpty ? seen : 'Appointment';
  }
  final t = (data as HistoryData).type;
  return t.isNotEmpty ? t : 'Health history';
}

/// The FactLine under a record's title in lists.
String recordFacts(RecordKind kind, RecordData data) {
  if (kind == RecordKind.medicine) {
    final m = data as MedicineData;
    return joinFacts([medicineDates(m), m.dose]);
  }
  if (kind == RecordKind.appointment) {
    final a = data as AppointmentData;
    return formatRecordDate(a.date, a.datePrecision);
  }
  // Health history: the category is the title, so lead the facts with the date and the first
  // thing Sam wrote ("Around March 2023 · MRI was clear") so similar rows can be told apart.
  final h = data as HistoryData;
  final said = [
    h.told,
    h.done,
    h.result,
  ].map((t) => t.trim()).firstWhere((t) => t.isNotEmpty, orElse: () => '');
  return joinFacts([
    formatRecordDate(h.date, h.datePrecision),
    said.split('\n')[0],
  ]);
}

/// Sort key (newest first): the record's own date. Approximate dates sort by their placeholder day.
String recordSortKey(RecordKind kind, RecordData data) => switch (data) {
  MedicineData m => m.started,
  AppointmentData a => a.date,
  HistoryData h => h.date,
  _ => '',
};

/// Newest first (stable, like JS sort).
List<Rec<T>> sortRecords<T extends RecordData>(
  RecordKind kind,
  List<Rec<T>> recs,
) {
  final idx = List<int>.generate(recs.length, (i) => i)
    ..sort((a, b) {
      final c = recordSortKey(
        kind,
        recs[b].data,
      ).compareTo(recordSortKey(kind, recs[a].data));
      return c != 0 ? c : a - b;
    });
  return [for (final i in idx) recs[i]];
}

/// Is date `a` before date `b`, compared only as finely as the coarser of the two precisions?
/// ("Around 2019" is not before "Thu 4 Apr 2019".)
bool isBeforeAtPrecision(
  String a,
  DatePrecision pa,
  String b,
  DatePrecision pb,
) {
  if (a.isEmpty || b.isEmpty) return false;
  final x = parseKey(a);
  final y = parseKey(b);
  if (pa == 'year' || pb == 'year') return x.y < y.y;
  if (pa == 'month' || pb == 'month') return x.y * 12 + x.m0 < y.y * 12 + y.m0;
  return a.compareTo(b) < 0;
}
