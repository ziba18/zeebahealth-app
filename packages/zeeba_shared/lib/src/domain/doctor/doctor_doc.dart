// Port of the pure data-building part of rn_legacy/components/zeeba/doctor/useDoctorDoc.ts.
// Session state for the For my doctor builder (lives until the app is closed) and the one function
// that turns records + builder choices into the DoctorDoc used by the builder, the preview,
// Show on screen and the PDF. The RN zustand store + useMemo hook become an app-side bloc that holds a
// [DoctorBuilderState] (in memory, not persisted) and caches [buildDoctorDoc]'s result until its inputs change.
import '../../models/records.dart';
import '../human_name.dart';
import '../path/daily_report.dart';
import '../records/summary.dart';

class DoctorBuilderState {
  final VisitType? visitType;

  /// null = not chosen yet → default (since last appointment if there is one, else 3 months).
  final RangeChoice? range;
  final String agenda;

  /// True once Sam has typed in the agenda field this session (stops the saved note overwriting it).
  final bool agendaTouched;
  final Map<SectionId, bool> include;

  /// GP or gynaecology: changes the order of the report only.
  final Audience audience;

  /// quoteKey()s of notes taken out of "Symptoms in my words".
  final List<String> hiddenQuotes;

  const DoctorBuilderState({
    this.visitType,
    this.range,
    this.agenda = '',
    this.agendaTouched = false,
    this.include = const {},
    this.audience = Audience.gp,
    this.hiddenQuotes = const [],
  });

  DoctorBuilderState _with({
    Object? visitType = _keep,
    Object? range = _keep,
    String? agenda,
    bool? agendaTouched,
    Map<SectionId, bool>? include,
    Audience? audience,
    List<String>? hiddenQuotes,
  }) => DoctorBuilderState(
    visitType: identical(visitType, _keep)
        ? this.visitType
        : visitType as VisitType?,
    range: identical(range, _keep) ? this.range : range as RangeChoice?,
    agenda: agenda ?? this.agenda,
    agendaTouched: agendaTouched ?? this.agendaTouched,
    include: include ?? this.include,
    audience: audience ?? this.audience,
    hiddenQuotes: hiddenQuotes ?? this.hiddenQuotes,
  );

  DoctorBuilderState setAudience(Audience a) => _with(audience: a);
  DoctorBuilderState hideQuote(String key) => hiddenQuotes.contains(key)
      ? this
      : _with(hiddenQuotes: [...hiddenQuotes, key]);
  DoctorBuilderState showAllQuotes() => _with(hiddenQuotes: const []);
  DoctorBuilderState setVisitType(VisitType? v) => _with(visitType: v);
  DoctorBuilderState setRange(RangeChoice r) => _with(range: r);
  DoctorBuilderState setAgenda(String t) =>
      _with(agenda: t, agendaTouched: true);

  /// The saved appointment note arrived: used only if she hasn't typed this session.
  DoctorBuilderState loadAgenda(String t) =>
      agendaTouched ? this : _with(agenda: t);
  DoctorBuilderState setInclude(SectionId id, bool on) =>
      _with(include: {...include, id: on});
}

const _keep = Object();

/// Upcoming (today or later, exact date) appointment and the last one before today.
({Rec<AppointmentData>? upcoming, Rec<AppointmentData>? last})
appointmentAnchors(List<Rec<AppointmentData>> appointments, String today) {
  final dated = appointments.where((r) => r.data.date.isNotEmpty).toList();
  final up = dated
      .where(
        (r) =>
            r.data.datePrecision == 'exact' &&
            r.data.date.compareTo(today) >= 0,
      )
      .toList();
  Rec<AppointmentData>? upcoming;
  for (final r in up) {
    if (upcoming == null || r.data.date.compareTo(upcoming.data.date) < 0) {
      upcoming = r;
    }
  }
  Rec<AppointmentData>? last;
  for (final r in dated.where((r) => r.data.date.compareTo(today) < 0)) {
    if (last == null || r.data.date.compareTo(last.data.date) > 0) last = r;
  }
  return (upcoming: upcoming, last: last);
}

class DoctorDocResult {
  final DoctorDoc doc;
  final RangeChoice range;
  final bool hasLast;

  /// Line under the range choice when "Since last appointment" is chosen ('' otherwise).
  final String rangeNote;
  final Rec<AppointmentData>? upcoming;
  final Rec<AppointmentData>? last;
  const DoctorDocResult({
    required this.doc,
    required this.range,
    required this.hasLast,
    required this.rangeNote,
    this.upcoming,
    this.last,
  });
}

/// The RN `useDoctorDoc()` body. `today` = todayKey(); `rawName` = the profile's display_name.
DoctorDocResult buildDoctorDoc(
  Buckets records,
  String? rawName,
  DoctorBuilderState b,
  String today, {
  List<DailyTrack> daily = const [],
}) {
  final anchors = appointmentAnchors(records.appointment, today);
  final upcoming = anchors.upcoming;
  final last = anchors.last;
  // "Since last appointment" = since the last appointment BEFORE today, reaching back at most
  // 6 months (an appointment years ago would otherwise make a years-long range). It's the
  // default only when that appointment is recent enough to be a real "since".
  final cap = monthsBefore(today, sinceMaxMonths);
  final lastRecent = last != null && last.data.date.compareTo(cap) >= 0;
  final chosen = b.range;
  final RangeChoice range = chosen == RangeChoice.since && last == null
      ? RangeChoice.threeMonths
      : chosen ?? (lastRecent ? RangeChoice.since : RangeChoice.threeMonths);
  final from = range == RangeChoice.since && last != null
      ? (lastRecent ? last.data.date : cap)
      : monthsBefore(today, range == RangeChoice.sixMonths ? 6 : 3);
  final rangeNote = range == RangeChoice.since && last != null
      ? sinceNote(last.data.date, last.data.datePrecision, !lastRecent)
      : '';
  final doc = buildDoctorSummary(
    SummaryInput(
      symptoms: records.symptom,
      periodDays: records.periodDay,
      medicines: records.medicine,
      history: records.history,
      appointments: records.appointment,
      name: isHumanName(rawName) ? rawName!.trim() : null,
      daily: daily,
    ),
    SummaryOptions(
      from: from,
      to: today,
      today: today,
      visitType: b.visitType,
      agenda: b.agenda,
      include: b.include,
      audience: b.audience,
      hiddenQuotes: b.hiddenQuotes,
      appointmentToday: upcoming?.data.date == today,
    ),
  );
  return DoctorDocResult(
    doc: doc,
    range: range,
    hasLast: last != null,
    rangeNote: rangeNote,
    upcoming: upcoming,
    last: last,
  );
}
