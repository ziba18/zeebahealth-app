// Port of rn_legacy/lib/records/summary.ts.
//
// The ONE document model for the For my doctor tab. `buildDoctorSummary` turns Sam's records +
// the builder's choices into a typed `DoctorDoc`; the on-screen preview / Show on screen
// (views/components/doctor/document_view.dart) and the PDF (`summaryToHtml`, or a pdf-package renderer
// reading the same model) both render that same model, so they can never say different things.
//
// Rules (every string produced here): it only repeats what Sam entered. Never a condition name,
// an interpretation, a threshold label, a cause ("linked to"), a trend or a suggestion. No averages
// — strength is shown as the raw values Sam gave (or a min–max of them). Sections and fields with
// no data are omitted from `sections` (never an empty label); the 13 PRODUCT §4 areas in `domains`
// each get one line, "Not recorded" when empty, so a clinician can tell "not logged" from "left out". "Not sure" / "Skip" / "It varies" /
// "Nothing today" are never counted as impacts; an unanswered strength is never 0.
import 'dart:math' as math;

import '../../models/records.dart';
import '../js.dart';
import '../path/daily_report.dart';
import '../path/path_plan.dart' show DayTrack;
import 'counts.dart';
import 'dates.dart';
import 'fields.dart';
import 'format.dart';

// ---- cycles (kept for other callers) --------------------------------------------------------

class _MutCycle {
  final String start;
  String? end;
  int? length;
  int? cycleLength;
  _MutCycle(this.start);
}

/// Period days → one Cycle per logged start, newest first. Only arithmetic on the user's own dates.
List<Cycle> deriveCycles(List<PeriodDayData> days) {
  final sorted = stableSorted(days, (a, b) => a.date.compareTo(b.date));
  final cycles = <_MutCycle>[];
  for (final day in sorted) {
    if (day.isStart) cycles.add(_MutCycle(day.date));
    if (day.isEnd) {
      _MutCycle? open;
      for (final c in cycles.reversed) {
        if (c.end == null && c.start.compareTo(day.date) <= 0) {
          open = c;
          break;
        }
      }
      if (open != null) {
        open.end = day.date;
        open.length = inclusiveDays(open.start, day.date);
      }
    }
  }
  for (var i = 0; i < cycles.length - 1; i++) {
    cycles[i].cycleLength = diffDays(cycles[i].start, cycles[i + 1].start);
  }
  return [
    for (final c in cycles.reversed)
      Cycle(
        start: c.start,
        end: c.end,
        length: c.length,
        cycleLength: c.cycleLength,
      ),
  ];
}

String periodSummary(List<PeriodDayData> days) {
  final all = deriveCycles(days);
  if (all.isEmpty) return 'No period dates logged';
  final latest = all.first;
  if (latest.end == null) {
    return 'Period started: ${formatDate(latest.start, short: true)}';
  }
  return 'Period logged: ${formatRange(latest.start, latest.end!)}';
}

// ---- builder choices ------------------------------------------------------------------------

const visitTypes = [
  'First time talking about this',
  'Follow-up',
  'Seeing a specialist',
  'Other',
];

/// One of [visitTypes].
typedef VisitType = String;

enum RangeChoice {
  since('since'),
  threeMonths('3m'),
  sixMonths('6m');

  const RangeChoice(this.wire);
  final String wire;
}

const rangeLabel = <RangeChoice, String>{
  RangeChoice.since: 'Since last appointment',
  RangeChoice.threeMonths: 'Last 3 months',
  RangeChoice.sixMonths: 'Last 6 months',
};

/// "Since last appointment" never reaches further back than this (the strip shows ≤ 93 days anyway).
const sinceMaxMonths = 6;

enum SectionId {
  words,
  frequency,
  periods,
  bowelBladder,
  impacts,
  tried,
  appointments,
  history,
  sex,
  mood,
  eating,
  daily,
}

/// Who the report is for. Only changes the ORDER of what she recorded (a gynaecology history starts with
/// bleeding, then pain with sex, bowel and bladder); never adds wording of our own and never names a condition.
enum Audience { gp, gynae }

const audienceLabel = <Audience, String>{
  Audience.gp: 'GP',
  Audience.gynae: 'Gynaecology',
};

/// Printed in the page's meta line.
const _audienceMeta = <Audience, String>{
  Audience.gp: 'For a GP appointment',
  Audience.gynae: 'For a gynaecology appointment',
};

class SectionMeta {
  final SectionId id;
  final String title;
  final bool sensitive;
  const SectionMeta(this.id, this.title, this.sensitive);
}

/// Section titles, in document order. Sensitive ones are off unless switched on per summary.
// Order (evidence pack, 18 Nov 2026): (agenda) · at a glance · treatments tried · appointments — her case on
// page 1 — then app-blueprint §3.7a: main symptoms pattern · periods · associated (the sensitive ones sit here)
// · impact · history · in my words.
const sectionMeta = <SectionMeta>[
  SectionMeta(SectionId.tried, 'Treatments tried', false),
  SectionMeta(SectionId.appointments, 'Appointments', false),
  SectionMeta(SectionId.frequency, 'How often and how strong', false),
  SectionMeta(SectionId.periods, 'Periods logged', false),
  SectionMeta(SectionId.daily, 'What I track each day', false),
  SectionMeta(SectionId.bowelBladder, 'Bowel and bladder', false),
  SectionMeta(SectionId.sex, 'Sex & intimacy', true),
  SectionMeta(SectionId.mood, 'Mood', true),
  SectionMeta(SectionId.eating, 'Eating', true),
  SectionMeta(SectionId.impacts, 'What it affected', false),
  SectionMeta(SectionId.history, 'Health history', false),
  SectionMeta(SectionId.words, 'Symptoms in my words', false),
];

// ---- the 13 areas (PRODUCT.md §4), in §3.7a order -------------------------------------------

enum DomainId {
  agenda,
  pain,
  fatigue,
  bleeding,
  bowelBladder,
  sexPain,
  mood,
  skinHair,
  eating,
  impact,
  tried,
  history,
  fertility,
}

class DomainMeta {
  final DomainId id;
  final String heading;

  /// The sensitive switch that governs the area (off → "Not included", data or not).
  final SectionId? section;
  const DomainMeta(this.id, this.heading, [this.section]);
}

const domains = <DomainMeta>[
  DomainMeta(DomainId.agenda, 'Appointments and what I want from them'),
  DomainMeta(DomainId.pain, 'Pain'),
  DomainMeta(DomainId.fatigue, 'Tiredness and sleep'),
  DomainMeta(DomainId.bleeding, 'Bleeding and periods'),
  DomainMeta(DomainId.bowelBladder, 'Bowel and bladder'),
  DomainMeta(DomainId.sexPain, 'Pain with sex', SectionId.sex),
  DomainMeta(DomainId.mood, 'Mood', SectionId.mood),
  DomainMeta(DomainId.skinHair, 'Skin and hair'),
  DomainMeta(DomainId.eating, 'Weight and eating', SectionId.eating),
  DomainMeta(DomainId.impact, 'What it affected'),
  DomainMeta(DomainId.tried, 'What I’ve tried'),
  DomainMeta(DomainId.history, 'Health history'),
  DomainMeta(DomainId.fertility, 'Plans for pregnancy'),
];

const notRecorded = 'Not recorded';

/// Shown for a sensitive area that is switched off — the same words whether or not it has data.
const notIncluded = 'Not included in this summary';

enum DomainState {
  recorded('recorded'),
  notRecorded('not-recorded'),
  notIncluded('not-included');

  const DomainState(this.wire);
  final String wire;
}

class DomainLine {
  final DomainId id;
  final String heading;
  final DomainState state;

  /// The facts as counts / her choices, or [notRecorded] / [notIncluded].
  final String text;

  /// "First noticed: …" (as reported) for symptom groups with notes; '' otherwise. Never computed.
  final String onset;
  const DomainLine({
    required this.id,
    required this.heading,
    required this.state,
    required this.text,
    required this.onset,
  });
}

/// Symptom groups that carry a patient-entered "When did you first notice this?" (pm/prd/onset-and-treatments.md).
enum OnsetGroup { pain, bleeding, bowelBladder, fatigue, mood, skinHair }

class Onset {
  final int? month;
  final int? year;
  final bool? notSure;
  const Onset({this.month, this.year, this.notSure});
}

const fertilityOptions = [
  'Trying to get pregnant',
  'Not now',
  'Not sure',
  'Prefer not to say',
];

/// One of [fertilityOptions].
typedef FertilityWish = String;

/// Gynaecology order: the evidence pack, then bleeding, then the questions a gynaecology history asks next.
const _gynaeOrder = <SectionId>[
  SectionId.tried,
  SectionId.appointments,
  SectionId.periods,
  SectionId.frequency,
  SectionId.daily,
  SectionId.sex,
  SectionId.bowelBladder,
  SectionId.impacts,
  SectionId.history,
  SectionId.mood,
  SectionId.eating,
  SectionId.words,
];

/// Section ids in document order for this audience.
List<SectionId> sectionOrder([Audience audience = Audience.gp]) =>
    audience == Audience.gynae
    ? _gynaeOrder
    : [for (final m in sectionMeta) m.id];

bool isSensitive(SectionId id) {
  for (final s in sectionMeta) {
    if (s.id == id) return s.sensitive;
  }
  return false;
}

/// Is this section in the document? Sensitive → only when explicitly true; others → unless false.
bool sectionIncluded(SectionId id, Map<SectionId, bool> include) =>
    isSensitive(id) ? include[id] == true : include[id] != false;

// ---- dates ----------------------------------------------------------------------------------

/// Same day `n` months earlier (clamped to the month's length).
String monthsBefore(String key, int n) {
  final p = parseKey(key);
  final total = p.y * 12 + p.m0 - n;
  final ny = (total / 12).floor();
  final nm = total - ny * 12;
  return toKey(ny, nm, math.min(p.d, daysInMonth(ny, nm)));
}

/// "24 Sep 2026" / "Around June 2015" / "Around 2015" — the doctor page's single-date format.
String docDate(String key, [DatePrecision precision = 'exact']) {
  if (key.isEmpty) return '';
  final p = parseKey(key);
  if (precision == 'year') return 'Around ${p.y}';
  if (precision == 'month') return 'Around ${monthNames[p.m0]} ${p.y}';
  return formatShortDate(key, YearMode.always);
}

String _lowerAround(String s) => s.replaceFirst(RegExp(r'^Around'), 'around');

/// The doctor page's ONE range format. Two exact dates → the compact `formatRange` ("14 Jul–29 Sep
/// 2026", which every date range on the page uses). Anything else — an approximate side, or an open
/// end such as "still taking" — gets a spaced en dash: "Around June 2015 – around June 2016",
/// "Around June 2015 – still taking".
String docRange(
  String a,
  DatePrecision ap,
  String b,
  DatePrecision bp, [
  String openEnd = 'still taking',
]) {
  if (a.isEmpty) return '';
  if (b.isEmpty) return '${docDate(a, ap)} – $openEnd';
  if (ap == 'exact' && bp == 'exact') return formatRange(a, b, YearMode.always);
  final s = docDate(a, ap);
  final e = docDate(b, bp);
  if (s == e) return s;
  return '$s – ${_lowerAround(e)}';
}

// ---- the model ------------------------------------------------------------------------------

/// The same facts as [DocQuote.facts] split by question, for the printed table; '' where Sam gave no answer.
class DocQuoteParts {
  final String where;
  final String strength;
  final String timing;
  const DocQuoteParts({
    required this.where,
    required this.strength,
    required this.timing,
  });
}

class DocQuote {
  final String date;
  final String dateLabel;
  final String text;
  final String facts;
  final DocQuoteParts? parts;
  const DocQuote({
    required this.date,
    required this.dateLabel,
    required this.text,
    required this.facts,
    this.parts,
  });
}

/// One definition row on the page: "Why I went" | Sam's text.
class DocLine {
  final String label;
  final String text;
  const DocLine(this.label, this.text);
}

class FreqBar {
  /// "Days with a note", or a body zone Sam picked ("Lower back").
  final String label;
  final int days;
  final int total;

  /// "usually 4–6/10, at worst 9/10" — raw values Sam gave; '' when none.
  final String strength;
  const FreqBar({
    required this.label,
    required this.days,
    required this.total,
    required this.strength,
  });
}

class HeatDay {
  final String date;

  /// Highest number Sam gave that day; null = note(s) with no number, or no note.
  final num? value;
  final bool logged;

  /// Bleeding logged (started / ongoing / ended). Never true for spotting.
  final bool bleeding;

  /// Spotting logged — drawn and counted separately from bleeding.
  final bool spotting;
  const HeatDay({
    required this.date,
    required this.value,
    required this.logged,
    required this.bleeding,
    required this.spotting,
  });
}

class HeatStripModel {
  final String from;
  final String to;
  final String label;
  final List<HeatDay> days;

  /// Set when the strip shows only the end of a longer range.
  final String windowNote;
  const HeatStripModel({
    required this.from,
    required this.to,
    required this.label,
    required this.days,
    required this.windowNote,
  });
}

class PeriodRun {
  final String range;
  final int days;
  final String flows;
  final List<DocQuote> notes;
  const PeriodRun({
    required this.range,
    required this.days,
    required this.flows,
    required this.notes,
  });
}

enum GlanceId {
  days,
  peak,
  impact,
  periods,
  missed,
  leftEarly,
  cancelled,
  sleep,
}

/// One "At a glance" figure at the top of the page and the dashboard. Counts and the highest number she
/// gave — never an average, a score or a trend.
class GlanceStat {
  final GlanceId id;
  final String label;
  final String value;

  /// "/ 91 days", "/10".
  final String unit;
  final String sub;
  const GlanceStat({
    required this.id,
    required this.label,
    required this.value,
    required this.unit,
    required this.sub,
  });
}

/// `{ label, days }` count row (same shape as counts.dart's DayCount).
typedef CountItem = DayCount;

class TriedItem {
  final String title;
  final String dates;
  final String noticed;

  /// Her category in lower case ("the pill"); '' for older records.
  final String kind;

  /// Her answer alone ("A little"); '' when not answered.
  final String helpedAnswer;

  /// "Did it help? A little" — her answer; '' when not answered.
  final String helped;

  /// Side effects in her words; '' when none given.
  final String sideEffects;
  const TriedItem({
    required this.title,
    required this.dates,
    required this.noticed,
    required this.kind,
    required this.helpedAnswer,
    required this.helped,
    required this.sideEffects,
  });
}

class DatedItem {
  final String date;
  final String title;
  final List<DocLine> lines;

  /// Appointments: "What happened next" as she ticked it (or her own words), for the page-1 table.
  final String? outcome;
  const DatedItem({
    required this.date,
    required this.title,
    required this.lines,
    this.outcome,
  });
}

/// One section of the document. Switch on the subtype (or [id]).
sealed class DocSection {
  final SectionId id;
  final String title;
  const DocSection(this.id, this.title);
}

class WordsSection extends DocSection {
  final List<DocQuote> quotes;
  final String more;
  const WordsSection({
    required String title,
    required this.quotes,
    required this.more,
  }) : super(SectionId.words, title);
}

class FrequencySection extends DocSection {
  final String windowLabel;
  final List<FreqBar> bars;
  final HeatStripModel strip;
  final String caption;
  const FrequencySection({
    required String title,
    required this.windowLabel,
    required this.bars,
    required this.strip,
    required this.caption,
  }) : super(SectionId.frequency, title);
}

class PeriodsSection extends DocSection {
  final List<PeriodRun> runs;
  final String spotting;

  /// Bleeding answers from her notes ("Flooding on 2 days"), counts only.
  final List<String> details;
  const PeriodsSection({
    required String title,
    required this.runs,
    required this.spotting,
    required this.details,
  }) : super(SectionId.periods, title);
}

/// Her daily answers (tiredness, sleep, coffee, anything she named), counted. Mood is not here: see [CountSection].
class DailySection extends DocSection {
  final List<DailyRow> rows;
  const DailySection({required String title, required this.rows})
    : super(SectionId.daily, title);
}

/// impacts | sex | mood | eating | bowelBladder
class CountSection extends DocSection {
  final List<CountItem> items;
  final List<DocQuote> quotes;
  const CountSection(
    super.id,
    super.title, {
    required this.items,
    required this.quotes,
  });
}

class TriedSection extends DocSection {
  final List<TriedItem> items;
  final List<DocQuote> quotes;
  const TriedSection({
    required String title,
    required this.items,
    required this.quotes,
  }) : super(SectionId.tried, title);
}

class HistorySection extends DocSection {
  final List<DatedItem> items;
  final String more;
  final String family;
  const HistorySection({
    required String title,
    required this.items,
    required this.more,
    required this.family,
  }) : super(SectionId.history, title);
}

class AppointmentsSection extends DocSection {
  final List<DatedItem> items;
  final String more;

  /// Today's appointment and later ones — never shown as past.
  final List<DatedItem> upcoming;

  /// "6 since March 2024" — past appointments she saved; '' when none.
  final String since;

  /// Counts of her own "What happened next" ticks, most first ("New prescription 3 · Nothing offered 2"). Never zeros.
  final String outcomes;
  const AppointmentsSection({
    required String title,
    required this.items,
    required this.more,
    required this.upcoming,
    required this.since,
    required this.outcomes,
  }) : super(SectionId.appointments, title);
}

class AgendaBlock {
  final String title;

  /// "My main priority is pain." exactly as the chip wrote it (or as she edited it); '' when no chip sentence.
  final String priority;

  /// The rest of her note, one item per line or sentence, her words unchanged.
  final List<String> questions;
  const AgendaBlock({
    required this.title,
    required this.priority,
    required this.questions,
  });
}

class DoctorDoc {
  final String title;

  /// "14 Jul–29 Sep 2026 · Follow-up · Made 24 Sep 2026"
  final String meta;
  final String from;
  final String to;
  final String rangeLabel;
  final String agenda;

  /// "What I’d like from today" when the appointment is today, else "… from this appointment".
  final String agendaTitle;

  /// The agenda split for page 1 (rendered FIRST): her main-priority sentence, then her questions. Null when empty.
  final AgendaBlock? agendaBlock;

  /// Included sections with data, in document order.
  final List<DocSection> sections;

  /// Every section that HAS data (included or not) — drives the Sections switches.
  final List<SectionMeta> available;
  final int entries;

  /// One line per PRODUCT §4 area, in DOMAINS order — "Not recorded" when empty.
  final List<DomainLine> domains;
  final Audience audience;

  /// "At a glance" figures, only those with data.
  final List<GlanceStat> glance;

  /// Quotes she took out of "Symptoms in my words" (the next ones fill their place).
  final int wordsHidden;

  /// Days the counts are out of: the range, starting at her first entry if that is later (min 14 days).
  final int spanDays;

  /// "9 of 13 areas recorded" — a count, never a percentage or a quality score.
  final String completeness;
  final String footer;

  /// Nothing to share: no included section with data.
  final bool empty;

  const DoctorDoc({
    required this.title,
    required this.meta,
    required this.from,
    required this.to,
    required this.rangeLabel,
    required this.agenda,
    required this.agendaTitle,
    required this.agendaBlock,
    required this.sections,
    required this.available,
    required this.entries,
    required this.domains,
    required this.audience,
    required this.glance,
    required this.wordsHidden,
    required this.spanDays,
    required this.completeness,
    required this.footer,
    required this.empty,
  });

  /// The first section of type [T], or null.
  T? section<T extends DocSection>() {
    for (final s in sections) {
      if (s is T) return s;
    }
    return null;
  }
}

class SummaryInput {
  final List<Rec<SymptomData>> symptoms;
  final List<Rec<PeriodDayData>> periodDays;
  final List<Rec<MedicineData>> medicines;
  final List<Rec<HistoryData>> history;
  final List<Rec<AppointmentData>> appointments;

  /// Sam's display name, if it's a real name.
  final String? name;

  /// "When did you first notice this?" per symptom group, exactly as entered.
  final Map<OnsetGroup, Onset>? onset;

  /// Her answer to the optional pregnancy-plans question.
  final FertilityWish? fertility;

  /// Optional free text "Family health history, as you were told it" (NICE NG73 1.3.2 [2024]: clinicians ask
  /// about first-degree relatives). Shown verbatim in her words; omitted when empty.
  final String? familyHistory;

  /// What she tracks each day, kept on her phone (domain/path/daily_report.dart).
  final List<DailyTrack> daily;

  const SummaryInput({
    required this.symptoms,
    required this.periodDays,
    required this.medicines,
    required this.history,
    required this.appointments,
    this.name,
    this.onset,
    this.fertility,
    this.familyHistory,
    this.daily = const [],
  });

  /// From the records store's buckets.
  factory SummaryInput.fromBuckets(
    Buckets b, {
    String? name,
    Map<OnsetGroup, Onset>? onset,
    FertilityWish? fertility,
    String? familyHistory,
  }) => SummaryInput(
    symptoms: b.symptom,
    periodDays: b.periodDay,
    medicines: b.medicine,
    history: b.history,
    appointments: b.appointment,
    name: name,
    onset: onset,
    fertility: fertility,
    familyHistory: familyHistory,
  );
}

const familyHistoryLabel = 'Family health history, as I was told it';

class SummaryOptions {
  final String from;
  final String to;

  /// "Today" (todayKey()) — the generated date.
  final String today;
  final VisitType? visitType;
  final String? agenda;

  /// True when the next appointment is today (changes the agenda heading).
  final bool appointmentToday;
  final Map<SectionId, bool> include;
  final Audience audience;

  /// `quoteKey`s of notes she chose to leave out of "Symptoms in my words".
  final List<String> hiddenQuotes;

  const SummaryOptions({
    required this.from,
    required this.to,
    required this.today,
    this.visitType,
    this.agenda,
    this.appointmentToday = false,
    this.include = const {},
    this.audience = Audience.gp,
    this.hiddenQuotes = const [],
  });
}

/// Stable id for a quoted note (date + its words), used to leave one out of the page.
String quoteKey(String date, String text) =>
    '$date|${text.length > 80 ? text.substring(0, 80) : text}';

final _priorityRe = RegExp(
  r'^(My main priority is [^.?!\n]*[.?!]?)\s*',
  caseSensitive: false,
);
final _questionSplit = RegExp(r'\n+|(?<=[?!.])\s+(?=\S)');

/// Split the appointment note into the main-priority line and her questions. No rewording, no inference.
AgendaBlock? agendaBlockOf(String? note, String title) {
  var rest = _clean(note);
  if (rest.isEmpty) return null;
  final m = _priorityRe.firstMatch(rest);
  final priority = m != null ? m.group(1)!.trim() : '';
  if (m != null) rest = rest.substring(m.group(0)!.length);
  final questions = rest
      .split(_questionSplit)
      .map((q) => q.trim())
      .where((q) => q.isNotEmpty)
      .toList();
  return AgendaBlock(title: title, priority: priority, questions: questions);
}

String agendaTitleFor([bool appointmentToday = false]) => appointmentToday
    ? 'What I’d like from today'
    : 'What I’d like from this appointment';

const _stripMaxDays = 93; // three rows of 31 on the A4 page
const _maxQuotes = 5;
const _maxListed =
    3; // history items on the page; the rest are counted ("N earlier …")
/// Ties in the outcome counts follow the form's order; her own other words sort last.
int _outcomeRank(String o) {
  final i = outcomeOptions.indexOf(o);
  return i < 0 ? 99 : i;
}

const _packListed =
    6; // past appointments in the evidence pack table (18 Nov 2026)

String _clean(String? s) => (s ?? '').trim();
String _plural(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : (many ?? '${one}s')}';

num _max(Iterable<num> xs) => xs.reduce((a, b) => a > b ? a : b);
num _min(Iterable<num> xs) => xs.reduce((a, b) => a < b ? a : b);

/// "4–6/10" or "6/10" from raw values.
String _spread(List<num> values) {
  if (values.isEmpty) return '';
  final lo = _min(values);
  final hi = _max(values);
  // Word joiners (U+2060) around the en dash: "6–9/10" never wraps as "6–" / "9/10" (review 3, #6).
  return lo == hi ? '${jsNum(hi)}/10' : '${jsNum(lo)}⁠–⁠${jsNum(hi)}/10';
}

/// Raw strength values for a group of notes: "usually 6/10, worst 9/10".
String _groupStrength(Iterable<SymptomData> notes) {
  final typical = <num>[];
  final worst = <num>[];
  final quick = <num>[];
  for (final s in notes) {
    if (s.source == 'quick') {
      final n = worstOf(s) ?? typicalOf(s);
      if (n != null) quick.add(n);
      continue;
    }
    final t = typicalOf(s);
    final w = worstOf(s);
    if (t != null) typical.add(t);
    if (w != null) worst.add(w);
  }
  return [
    typical.isNotEmpty ? 'usually ${_spread(typical)}' : '',
    worst.isNotEmpty ? 'worst ${jsNum(_max(worst))}/10' : '',
    quick.isNotEmpty ? 'numbers without a note ${_spread(quick)}' : '',
  ].where((x) => x.isNotEmpty).join(', ');
}

/// A field value for the fact line. Real answers show as given; an escape answer keeps its field
/// name so it can't be misread ("Where: it varies"); Skip shows nothing.
String _factValue(String field, String? value) {
  final v = _clean(value);
  return v.isEmpty || v == 'Skip' ? '' : labelEscape(field, v);
}

String _strengthFacts(SymptomData s) {
  if (s.source == 'quick') {
    final n = worstOf(s) ?? typicalOf(s);
    return n == null ? '' : '${jsNum(n)}/10';
  }
  final t = typicalOf(s);
  final w = worstOf(s);
  return joinFacts([
    t != null ? 'usually ${jsNum(t)}/10' : '',
    w != null ? 'at worst ${jsNum(w)}/10' : '',
    _factValue('How strong', s.strengthText),
  ]);
}

/// Where: zones + Sam's "somewhere else" words (`whereText`), else the legacy free-text `where`.
String _whereFacts(SymptomData s) => _factValue('Where', formatWhere(s));

/// Timing is two separate answers and both are shown: When (the period-timing chip, e.g. "Only
/// around my period") and How long (Sam's words, e.g. "since Tuesday"). formatWhen/formatDuration
/// move a legacy "Since Tuesday" out of `when`.
String _timingFacts(SymptomData s) {
  final when = _factValue('When', formatWhen(s));
  final dur = _factValue('How long', formatDuration(s));
  if (when.isNotEmpty &&
      dur.isNotEmpty &&
      when.toLowerCase() == dur.toLowerCase()) {
    return when;
  }
  return joinFacts([when, dur]);
}

DocQuote _quoteOf(SymptomData s, String text, [bool withFacts = true]) =>
    DocQuote(
      date: s.date,
      dateLabel: formatDay(s.date, YearMode.always),
      text: text,
      facts: withFacts
          ? joinFacts([_whereFacts(s), _strengthFacts(s), _timingFacts(s)])
          : '',
      parts: withFacts
          ? DocQuoteParts(
              where: _whereFacts(s),
              strength: _strengthFacts(s),
              timing: _timingFacts(s),
            )
          : null,
    );

/// A note with the moment it was saved — orders notes that share a day (newest saved first).
class _TimedNote {
  final SymptomData s;
  final String at;
  _TimedNote(this.s, this.at);
}

/// Newest first: by the note's day, then `noteSortTime` — the same order as `compareNotesNewestFirst`.
int _newestFirst(_TimedNote a, _TimedNote b) {
  final c = b.s.date.compareTo(a.s.date);
  return c != 0 ? c : b.at.compareTo(a.at);
}

/// Which notes get quoted (≤ MAX_QUOTES): ALWAYS the newest one (by day, then by when it was
/// saved — so a note typed today beats an older note on the same day), then the strongest, then
/// the newest — at most one more per day while other days are left — shown newest first. The rest are
/// counted in the section's "N more notes in my words" line, never silently dropped.
List<_TimedNote> _pickQuotes(List<_TimedNote> notes, int max) {
  final sorted = stableSorted(notes, _newestFirst);
  if (sorted.length <= max) return sorted;
  // The newest note doesn't use up its day: a stronger note from the same day can still be quoted.
  final rank = stableSorted(sorted.sublist(1), (a, b) {
    final c = (peakOf(b.s) ?? -1) - (peakOf(a.s) ?? -1);
    return c != 0 ? c.sign.toInt() : _newestFirst(a, b);
  });
  final picked = <_TimedNote>[sorted[0]];
  final days = <String>{};
  for (final n in rank) {
    if (picked.length >= max) break;
    if (days.contains(n.s.date)) continue;
    picked.add(n);
    days.add(n.s.date);
  }
  for (final n in rank) {
    if (picked.length >= max) break;
    if (!picked.contains(n)) picked.add(n);
  }
  return stableSorted(picked, _newestFirst);
}

/// Consecutive bleeding days (spotting excluded) → runs, oldest first.
List<List<PeriodDayData>> _periodRuns(List<PeriodDayData> days) {
  final sorted = stableSorted(
    days.where((d) => bleedingStatus(d) != 'spotting'),
    (a, b) => a.date.compareTo(b.date),
  );
  final runs = <List<PeriodDayData>>[];
  for (final d in sorted) {
    final last = runs.isEmpty ? null : runs.last;
    final prev = last?.last;
    final continues =
        prev != null &&
        diffDays(prev.date, d.date) <= 1 &&
        bleedingStatus(d) != 'started';
    if (continues) {
      last!.add(d);
    } else {
      runs.add([d]);
    }
  }
  return runs;
}

/// "around June 2015 (as reported)" — only what she typed; never derived from note dates.
String onsetText(Onset? o) {
  if (o == null) return 'First noticed: $notRecorded';
  final hasYear = o.year != null && o.year != 0;
  if (o.notSure == true && !hasYear) {
    return 'First noticed: not sure (as reported)';
  }
  if (!hasYear) return 'First noticed: $notRecorded';
  final m = o.month;
  final when = m != null && m >= 1 && m <= 12
      ? '${monthNames[m - 1]} ${o.year}'
      : '${o.year}';
  return 'First noticed: around $when (as reported)';
}

String _bandLabel(String b) => b.replaceFirst('-', '–');

class _Fact {
  final String text;
  final OnsetGroup? onset;
  const _Fact(this.text, [this.onset]);
}

/// The 13 PRODUCT §4 areas, one line each, in DOMAINS order. Counts and her own choices only.
List<DomainLine> _domainLines(
  SummaryInput input,
  SummaryOptions options,
  List<SymptomData> notes,
  List<PeriodDayData> bleedDays,
  List<CountItem> impactItems,
  int triedCount,
) {
  final from = options.from;
  final to = options.to;
  final include = options.include;
  final total = inclusiveDays(from, to);
  int of(bool Function(SymptomData s) has) => nOfN(notes, from, to, has).days;
  String dayText(int n) => '$n of ${_plural(total, 'day')}';
  String onsetFor(OnsetGroup g) => onsetText(input.onset?[g]);

  final facts = <DomainId, _Fact>{};
  // Appointments and agenda.
  final appts = input.appointments
      .where((r) => r.data.date.isNotEmpty || _clean(r.data.who).isNotEmpty)
      .length;
  facts[DomainId.agenda] = _Fact(
    joinFacts([
      _clean(options.agenda).isNotEmpty ? 'Agenda written' : '',
      appts > 0 ? '${_plural(appts, 'appointment')} saved' : '',
    ]),
  );
  // Pain: any note with a number, a zone or her words that isn't only a quick log.
  bool painNote(SymptomData s) =>
      peakOf(s) != null ||
      (s.zones ?? const []).isNotEmpty ||
      (s.source != 'quick' && _clean(s.words).isNotEmpty);
  final painDays = of(painNote);
  final range = strengthRange(notes.where(painNote));
  facts[DomainId.pain] = _Fact(
    painDays > 0
        ? joinFacts([
            'Notes on ${dayText(painDays)}',
            range != null
                ? 'numbers given ${_spread([range.low, range.high])}'
                : '',
          ])
        : '',
    OnsetGroup.pain,
  );
  // Days she answered one of her daily questions, by tracker id.
  int answered(String id) => input.daily
      .where((t) => t.id == id)
      .fold(0, (n, t) => n + t.within(from, to).length);
  final dailyTired = answered(DayTrack.tired.name);
  final dailySleep = answered(DayTrack.sleep.name);
  final dailyMood = answered(DayTrack.mood.name);
  final dailySkin = answered(DayTrack.skin.name);
  // Tiredness and sleep.
  final tiredDays = of((s) => s.fatigue != null);
  final sleepDays = of((s) => realImpacts(s).contains('Sleep'));
  final tired = notes.map((s) => s.fatigue).whereType<num>().toList();
  facts[DomainId.fatigue] = _Fact(
    joinFacts([
      tiredDays > 0
          ? 'Tiredness given on ${dayText(tiredDays)} (${_spread(tired)})'
          : '',
      sleepDays > 0 ? 'sleep affected on ${_plural(sleepDays, 'day')}' : '',
      dailyTired > 0 ? 'tiredness answered on ${dayText(dailyTired)}' : '',
      dailySleep > 0 ? 'sleep answered on ${dayText(dailySleep)}' : '',
    ]),
    OnsetGroup.fatigue,
  );
  // Bleeding and periods: logged days + heaviness as reported on notes.
  final bleeding = bleedDays
      .where((d) => bleedingStatus(d) != 'spotting')
      .toList();
  final spotting = bleedDays
      .where((d) => bleedingStatus(d) == 'spotting')
      .toList();
  final starts = _periodRuns(bleedDays).length;
  final bands = [
    for (final b in const ['1-2', '3-5', '6+']) (b, of((s) => s.products == b)),
  ].where((e) => e.$2 > 0);
  final flood = of((s) => s.flooding == true);
  final clots = of((s) => s.clots == true);
  final between = of((s) => s.bleedingBetween == true);
  facts[DomainId.bleeding] = _Fact(
    joinFacts([
      starts > 0
          ? '${_plural(starts, 'period')} logged (${_plural(bleeding.map((d) => d.date).toSet().length, 'bleeding day')})'
          : '',
      spotting.isNotEmpty
          ? 'spotting on ${_plural(spotting.map((d) => d.date).toSet().length, 'day')}'
          : '',
      ...bands.map(
        (e) =>
            '${_bandLabel(e.$1)} pads or tampons a day on ${_plural(e.$2, 'day')}',
      ),
      flood > 0 ? 'flooding on ${_plural(flood, 'day')}' : '',
      clots > 0 ? 'clots on ${_plural(clots, 'day')}' : '',
      between > 0
          ? 'bleeding between periods on ${_plural(between, 'day')}'
          : '',
    ]),
    OnsetGroup.bleeding,
  );
  final bowel = of((s) => s.bowelPain == true);
  final urine = of((s) => s.urinePain == true);
  facts[DomainId.bowelBladder] = _Fact(
    joinFacts([
      bowel > 0 ? 'pain opening bowels on ${_plural(bowel, 'day')}' : '',
      urine > 0 ? 'pain passing urine on ${_plural(urine, 'day')}' : '',
    ]),
    OnsetGroup.bowelBladder,
  );
  final sexDays = of((s) => realImpacts(s).contains('Sex'));
  final afterSex = of((s) => s.bleedingAfterSex == true);
  facts[DomainId.sexPain] = _Fact(
    joinFacts([
      sexDays > 0 ? 'got in the way of sex on ${_plural(sexDays, 'day')}' : '',
      afterSex > 0 ? 'bleeding after sex on ${_plural(afterSex, 'day')}' : '',
    ]),
  );
  final moodNotes = of((s) => _clean(s.mood).isNotEmpty);
  facts[DomainId.mood] = _Fact(
    joinFacts([
      moodNotes > 0 ? '${_plural(moodNotes, 'note')} in my words' : '',
      dailyMood > 0 ? 'mood answered on ${dayText(dailyMood)}' : '',
    ]),
    OnsetGroup.mood,
  );
  final skin = <String, Set<String>>{};
  for (final s in notes) {
    for (final c in s.skinHair ?? const <String>[]) {
      skin.putIfAbsent(c, () => <String>{}).add(s.date);
    }
  }
  facts[DomainId.skinHair] = _Fact(
    joinFacts([
      for (final e in skin.entries)
        '${e.key} · ${_plural(e.value.length, 'day')}',
      if (dailySkin > 0) 'skin answered on ${dayText(dailySkin)}',
    ]),
    OnsetGroup.skinHair,
  );
  final eating = of((s) => _clean(s.eating).isNotEmpty);
  facts[DomainId.eating] = _Fact(
    eating > 0 ? '${_plural(eating, 'note')} in my words' : '',
  );
  facts[DomainId.impact] = _Fact(
    joinFacts([
      for (final c in impactItems) '${c.label} · ${_plural(c.days, 'day')}',
    ]),
  );
  facts[DomainId.tried] = _Fact(
    triedCount > 0 ? '${_plural(triedCount, 'thing')} listed' : '',
  );
  final family = _clean(input.familyHistory);
  facts[DomainId.history] = _Fact(
    joinFacts([
      input.history.isNotEmpty
          ? '${_plural(input.history.length, 'item')} saved'
          : '',
      family.isNotEmpty ? 'Family history in my words' : '',
    ]),
  );
  facts[DomainId.fertility] = _Fact(
    input.fertility != null && input.fertility!.isNotEmpty
        ? '${input.fertility} (as chosen)'
        : '',
  );

  return [
    for (final d in domains)
      if (d.section != null && !sectionIncluded(d.section!, include))
        DomainLine(
          id: d.id,
          heading: d.heading,
          state: DomainState.notIncluded,
          text: notIncluded,
          onset: '',
        )
      else
        () {
          final f = facts[d.id]!;
          final hasData = f.text != '';
          return DomainLine(
            id: d.id,
            heading: d.heading,
            state: hasData ? DomainState.recorded : DomainState.notRecorded,
            text: hasData ? f.text : notRecorded,
            // AC1: the onset line only appears for a group with at least one note.
            onset: f.onset != null && hasData ? onsetFor(f.onset!) : '',
          );
        }(),
  ];
}

/// Plain-text export of the same model (copy/paste into a portal or an email to oneself).
String summaryToText(DoctorDoc doc) {
  final lines = <String>[doc.title, doc.meta, ''];
  // Agenda first (blueprint §3.7a): priority line, then her questions; omitted entirely when empty.
  final ab = doc.agendaBlock;
  if (ab != null) {
    lines.add(ab.title.toUpperCase());
    if (ab.priority.isNotEmpty) lines.add(ab.priority);
    for (final q in ab.questions) {
      lines.add('- $q');
    }
    lines.add('');
  }
  if (doc.glance.isNotEmpty) {
    lines.add('AT A GLANCE');
    for (final g in doc.glance) {
      lines.add('${g.label}: ${g.value}${g.unit} (${g.sub})');
    }
    lines.add('');
  }
  lines.add('AREAS (${doc.completeness})');
  for (final d in doc.domains) {
    lines.add('${d.heading}: ${d.text}');
    if (d.onset.isNotEmpty) lines.add('  ${d.onset}');
    if (d.id == DomainId.history && d.state == DomainState.recorded) {
      final h = doc.section<HistorySection>();
      if (h != null && h.family.isNotEmpty) {
        lines.add('  $familyHistoryLabel: "${h.family}"');
      }
    }
  }
  final daily = doc.section<DailySection>();
  if (daily != null) {
    lines.addAll(['', daily.title.toUpperCase()]);
    for (final r in daily.rows) {
      lines.add('${r.name}: ${r.counts}');
      if (r.beforePeriod.isNotEmpty) lines.add('  ${r.beforePeriod}');
    }
  }
  final words = doc.section<WordsSection>();
  if (words != null) {
    lines.addAll(['', 'IN MY WORDS']);
    for (final q in words.quotes) {
      lines.add('${q.dateLabel}: "${q.text}"');
    }
  }
  lines.addAll(['', doc.footer]);
  return lines.join('\n').replaceAll('⁠', '');
}

DoctorDoc buildDoctorSummary(SummaryInput input, SummaryOptions options) {
  final from = options.from;
  final to = options.to;
  final today = options.today;
  final include = options.include;
  bool inRangeD(String d) => inRange(d, from, to);

  final timed = stableSorted(
    input.symptoms
        .where((r) => inRangeD(r.data.date))
        .map((r) => _TimedNote(r.data, noteSortTime(r))),
    _newestFirst,
  );
  final notes = [for (final n in timed) n.s]; // newest first
  final bleedDays = input.periodDays
      .map((r) => r.data)
      .where((d) => inRangeD(d.date))
      .toList();
  final rangeLabelText = formatRange(from, to, YearMode.always);
  final all = <DocSection>[];

  // 1. Symptoms in my words — real words only (never quick logs or chip answers).
  final hidden = options.hiddenQuotes.toSet();
  final allWorded = timed
      .where((n) => n.s.source != 'quick' && _clean(n.s.words).isNotEmpty)
      .toList();
  final worded = allWorded
      .where((n) => !hidden.contains(quoteKey(n.s.date, _clean(n.s.words))))
      .toList();
  final wordsHidden = allWorded.length - worded.length;
  final quotes = _pickQuotes(
    worded,
    _maxQuotes,
  ).map((n) => _quoteOf(n.s, _clean(n.s.words))).toList();
  final unquoted = worded.length - quotes.length;
  if (quotes.isNotEmpty) {
    all.add(
      WordsSection(
        title: 'Symptoms in my words',
        quotes: quotes,
        more: unquoted > 0
            ? '${_plural(unquoted, 'more note')} in my words, saved in Zeeba Health.'
            : '',
      ),
    );
  }

  // 2. How often and how strong — over the strip window (the range, or its last 93 days).
  if (notes.isNotEmpty) {
    final cappedFrom = inclusiveDays(from, to) > _stripMaxDays
        ? addDays(to, -(_stripMaxDays - 1))
        : from;
    // Days before the first entry were never recorded, so they are not shown as days with no note: the
    // window starts at the first entry (at least 14 days wide, so a new user's strip is not one cell).
    final firstEntry = ([
      ...notes.map((s) => s.date),
      ...bleedDays.map((d) => d.date),
    ]..sort()).first;
    final startAt = firstEntry.compareTo(addDays(to, -13)) < 0
        ? firstEntry
        : addDays(to, -13);
    final stripFrom = startAt.compareTo(cappedFrom) > 0 ? startAt : cappedFrom;
    final windowNotes = notes
        .where((s) => s.date.compareTo(stripFrom) >= 0)
        .toList();
    final total = inclusiveDays(stripFrom, to);
    final bleedSet = bleedDays
        .where((d) => bleedingStatus(d) != 'spotting')
        .map((d) => d.date)
        .toSet();
    final spotSet = bleedDays
        .where(
          (d) => bleedingStatus(d) == 'spotting' && !bleedSet.contains(d.date),
        )
        .map((d) => d.date)
        .toSet();
    final byDay = <String, List<SymptomData>>{};
    for (final s in windowNotes) {
      byDay.putIfAbsent(s.date, () => []).add(s);
    }

    final days = <HeatDay>[];
    for (var k = stripFrom; k.compareTo(to) <= 0; k = addDays(k, 1)) {
      final list = byDay[k] ?? const <SymptomData>[];
      final peaks = list.map(peakOf).whereType<num>().toList();
      days.add(
        HeatDay(
          date: k,
          logged: list.isNotEmpty,
          value: peaks.isNotEmpty ? _max(peaks) : null,
          bleeding: bleedSet.contains(k),
          spotting: spotSet.contains(k),
        ),
      );
    }

    final noteDays = daysWith(windowNotes, stripFrom, to);
    final bars = <FreqBar>[];
    if (noteDays > 0) {
      bars.add(
        FreqBar(
          label: 'Days with a note',
          days: noteDays,
          total: total,
          strength: _groupStrength(windowNotes),
        ),
      );
      for (final z in zoneDays(windowNotes).take(maxZoneRows)) {
        bars.add(
          FreqBar(
            label: bodyZoneLabels[z.label] ?? z.label,
            days: z.days,
            total: total,
            strength: _groupStrength(
              windowNotes.where((s) => (s.zones ?? const []).contains(z.label)),
            ),
          ),
        );
      }
    }

    final moreZones = math.max(0, zoneDays(windowNotes).length - maxZoneRows);
    final bleedOverlap = byDay.keys.where(bleedSet.contains).length;
    final bleedInWindow = days.any((d) => d.bleeding);
    final spotDays = days.where((d) => d.spotting).length;
    final windowLabel = formatRange(stripFrom, to, YearMode.always);
    if (noteDays > 0) {
      all.add(
        FrequencySection(
          title: 'How often and how strong',
          windowLabel:
              '$windowLabel · '
              '${stripFrom != from && stripFrom.compareTo(cappedFrom) <= 0 ? 'the last ' : ''}'
              '${_plural(total, 'day')}'
              '${stripFrom != from && stripFrom.compareTo(cappedFrom) <= 0 ? ' only' : ''}',
          bars: bars,
          strip: HeatStripModel(
            from: stripFrom,
            to: to,
            label: windowLabel,
            days: days,
            windowNote: stripFrom == from
                ? ''
                : stripFrom.compareTo(cappedFrom) > 0
                ? 'Starts near your first entry; earlier days were not recorded.'
                : 'Shows the last $total days of the range.',
          ),
          caption:
              'Notes were logged on $noteDays of $total days'
              '${bleedInWindow ? (bleedOverlap > 0 ? '; $bleedOverlap of those ${bleedOverlap == 1 ? 'was a bleeding day' : 'were bleeding days'}.' : '; none of those were bleeding days.') : '.'}'
              '${spotDays > 0 ? ' Spotting logged on ${_plural(spotDays, 'day')}.' : ''}'
              '${moreZones > 0 ? ' $moreZones more ${moreZones == 1 ? 'area was' : 'areas were'} marked on fewer days.' : ''}',
        ),
      );
    }
  }

  // 3. Periods logged — raw dates, lengths and flow as entered.
  final runs = _periodRuns(bleedDays).reversed.map((run) {
    final start = run.first.date;
    final end = run.last.date;
    final flows = <String>[];
    for (final d in run) {
      final f = d.flow;
      if (f != null && f.isNotEmpty && f != 'None' && !flows.contains(f)) {
        flows.add(f);
      }
    }
    return PeriodRun(
      range: formatRange(start, end, YearMode.always),
      days: inclusiveDays(start, end),
      // Safety flow-wording-rule.md: the word is hers (picked from the Flow list), never our label.
      flows: flows.isNotEmpty ? 'Flow (as logged): ${flows.join(', ')}' : '',
      notes: [
        for (final d in run)
          if (_clean(d.note).isNotEmpty)
            DocQuote(
              date: d.date,
              dateLabel: formatDay(d.date),
              text: _clean(d.note),
              facts: '',
            ),
      ],
    );
  }).toList();
  final spottingDays =
      bleedDays
          .where((d) => bleedingStatus(d) == 'spotting')
          .map((d) => d.date)
          .toList()
        ..sort();
  int noteDaysWith(bool Function(SymptomData s) has) =>
      nOfN(notes, from, to, has).days;
  final bandDays = [
    for (final b in const ['1-2', '3-5', '6+'])
      (b, noteDaysWith((s) => s.products == b)),
  ].where((e) => e.$2 > 0);
  final bleedDetails = <String>[
    ...bandDays.map(
      (e) =>
          '${_bandLabel(e.$1)} pads or tampons a day on ${_plural(e.$2, 'day')}',
    ),
    ...<(String, bool Function(SymptomData))>[
          ('Flooding', (s) => s.flooding == true),
          ('Clots', (s) => s.clots == true),
          ('Bleeding between periods', (s) => s.bleedingBetween == true),
        ]
        .map((e) => (e.$1, noteDaysWith(e.$2)))
        .where((e) => e.$2 > 0)
        .map((e) => '${e.$1} on ${_plural(e.$2, 'day')}'),
  ];
  if (runs.isNotEmpty || spottingDays.isNotEmpty || bleedDetails.isNotEmpty) {
    all.add(
      PeriodsSection(
        title: 'Periods logged',
        runs: runs,
        spotting: spottingDays.isNotEmpty
            ? 'Spotting logged: ${spottingDays.map((d) => formatShortDate(d, YearMode.always)).join(', ')}'
            : '',
        details: bleedDetails,
      ),
    );
  }

  // 3b. Bowel and bladder — days she answered yes (pm: a gynaecology history asks about both).
  final bbItems =
      <(String, bool Function(SymptomData))>[
            ('Pain opening bowels', (s) => s.bowelPain == true),
            ('Pain passing urine', (s) => s.urinePain == true),
          ]
          .map((e) => CountItem(e.$1, noteDaysWith(e.$2)))
          .where((c) => c.days > 0)
          .toList();
  if (bbItems.isNotEmpty) {
    all.add(
      CountSection(
        SectionId.bowelBladder,
        'Bowel and bladder',
        items: bbItems,
        quotes: const [],
      ),
    );
  }

  // 4. What it got in the way of (Sex goes to its own sensitive section).
  final impactItems = impactDays(notes, (i) => i != 'Sex');
  final legacyStopped = notes
      .where((s) => s.impacts == null && s.stopped == true)
      .toList();
  if (legacyStopped.isNotEmpty) {
    impactItems.add(
      CountItem(
        'Stopped me doing things',
        legacyStopped.map((s) => s.date).toSet().length,
      ),
    );
  }
  final stoppedQuotes = notes
      .where((s) => _clean(s.stoppedWords).isNotEmpty)
      .take(3)
      .map((s) => _quoteOf(s, _clean(s.stoppedWords), false))
      .toList();
  if (impactItems.isNotEmpty || stoppedQuotes.isNotEmpty) {
    all.add(
      CountSection(
        SectionId.impacts,
        'What it affected',
        items: impactItems,
        quotes: stoppedQuotes,
      ),
    );
  }

  // 5. What I've tried — medicines (all) + "tried" words from notes in range.
  final meds = stableSorted(
    input.medicines.map((r) => r.data),
    (a, b) => b.started.compareTo(a.started),
  );
  final tried = [
    for (final m in meds)
      if (_clean(m.name).isNotEmpty)
        TriedItem(
          title: joinFacts([_clean(m.name), _clean(m.dose)]),
          kind:
              m.category != null &&
                  m.category!.isNotEmpty &&
                  m.category != 'Something else'
              ? m.category![0].toLowerCase() + m.category!.substring(1)
              : '',
          dates: docRange(
            m.started,
            m.startedPrecision,
            m.stopped,
            m.stoppedPrecision,
            'now',
          ),
          noticed: _clean(m.happened),
          helped: m.helped != null && m.helped!.isNotEmpty
              ? 'Did it help? ${m.helped}'
              : '',
          helpedAnswer: m.helped ?? '',
          sideEffects: _clean(m.sideEffects),
        ),
  ];
  final triedQuotes = notes
      .where((s) => _clean(s.tried).isNotEmpty)
      .take(3)
      .map((s) => _quoteOf(s, _clean(s.tried), false))
      .toList();
  if (tried.isNotEmpty || triedQuotes.isNotEmpty) {
    all.add(
      TriedSection(
        title: 'Treatments tried',
        items: tried,
        quotes: triedQuotes,
      ),
    );
  }

  // 6. Appointments. One that hasn't happened yet is never written up as past, and today's is the
  //    visit being prepared for (review 3, #5): anything dated today or later is listed under
  //    "Coming up" (today's labelled "Today"), with "What it's for" plus anything already written
  //    from it. Past ones: most recent first, labels only for fields Sam filled in. Both groups
  //    use the same date format.
  final appts = input.appointments
      .map((r) => r.data)
      .where((a) => a.date.isNotEmpty || _clean(a.who).isNotEmpty)
      .toList();
  bool isAhead(AppointmentData a) =>
      a.date.isNotEmpty && a.date.compareTo(today) >= 0;
  final ahead = stableSorted(
    appts.where(isAhead),
    (a, b) => a.date.compareTo(b.date),
  );
  final past = stableSorted(
    appts.where((a) => !isAhead(a)),
    (a, b) => b.date.compareTo(a.date),
  );
  String apptDate(AppointmentData a) => a.date == today
      ? 'Today'
      : a.datePrecision == 'exact'
      ? formatDay(a.date, YearMode.always)
      : docDate(a.date, a.datePrecision);
  List<DocLine> afterLines(AppointmentData a) => [
    DocLine('What I said', _clean(a.said)),
    DocLine('What they said', _clean(a.told)),
    DocLine('Tests or prescriptions', _clean(a.tests)),
    DocLine('Next steps', _clean(a.next)),
  ];
  String apptTitle(AppointmentData a) {
    final seen = _clean(a.seenBy);
    final who = _clean(a.who);
    if (who.isNotEmpty &&
        (seen.isEmpty ||
            seen == 'Other' ||
            who.toLowerCase() == seen.toLowerCase())) {
      return seen.isNotEmpty && seen != 'Other' ? seen : who;
    }
    final j = joinFacts([seen, who]);
    return j.isNotEmpty ? j : 'Appointment';
  }

  // Page-1 column: her ticks in OUTCOME_OPTIONS order, else her own words for next steps.
  String outcomeOf(AppointmentData a) =>
      a.outcomes != null && a.outcomes!.isNotEmpty
      ? a.outcomes!.join(' · ')
      : _clean(a.next);
  if (appts.isNotEmpty) {
    final tally = <String, int>{};
    for (final a in past) {
      for (final o in (a.outcomes ?? const <String>[]).toSet()) {
        tally[o] = (tally[o] ?? 0) + 1;
      }
    }
    final oldest = past.isNotEmpty ? past.last : null;
    String since = '';
    if (oldest != null && oldest.date.isNotEmpty) {
      final p = parseKey(oldest.date);
      since =
          '${past.length} since ${oldest.datePrecision == 'year' ? '${p.y}' : '${monthNames[p.m0]} ${p.y}'}';
    }
    all.add(
      AppointmentsSection(
        title: 'Appointments',
        upcoming: [
          for (final a in ahead)
            DatedItem(
              date: apptDate(a),
              title: apptTitle(a),
              lines: [
                DocLine('What it’s for', _clean(a.why)),
                if (a.date == today) ...afterLines(a),
              ].where((l) => l.text.isNotEmpty).toList(),
            ),
        ],
        items: [
          for (final a in past.take(_packListed))
            DatedItem(
              date: apptDate(a),
              title: apptTitle(a),
              outcome: outcomeOf(a),
              lines: [
                DocLine('Why I went', _clean(a.why)),
                ...afterLines(a),
              ].where((l) => l.text.isNotEmpty).toList(),
            ),
        ],
        more: past.length > _packListed
            ? '${_plural(past.length - _packListed, 'earlier appointment')} saved in Zeeba Health.'
            : '',
        since: since,
        outcomes: stableSorted(
          tally.entries,
          (x, y) => y.value != x.value
              ? y.value - x.value
              : _outcomeRank(x.key) - _outcomeRank(y.key),
        ).map((e) => '${e.key} ${e.value}').join(' · '),
      ),
    );
  }

  // 7. Health history — "Around" dates.
  final hist = stableSorted(
    input.history.map((r) => r.data),
    (a, b) => b.date.compareTo(a.date),
  );
  final familyText = _clean(input.familyHistory);
  if (hist.isNotEmpty || familyText.isNotEmpty) {
    all.add(
      HistorySection(
        title: 'Health history',
        items: [
          for (final h in hist.take(_maxListed))
            DatedItem(
              date: docDate(h.date, h.datePrecision),
              title: h.type,
              lines: [
                DocLine('I was told', _clean(h.told)),
                DocLine('What was done', _clean(h.done)),
                DocLine('Result or how it went', _clean(h.result)),
              ].where((l) => l.text.isNotEmpty).toList(),
            ),
        ],
        more: hist.length > _maxListed
            ? '${_plural(hist.length - _maxListed, 'earlier item')} saved in Zeeba Health.'
            : '',
        family: familyText,
      ),
    );
  }

  // 8. Sensitive sections — only when such data exists (mood / eating have no fields yet).
  // Private: everything about sex lives here, behind its own switch (off unless she turns it on).
  final sexItems = impactDays(
    notes,
    (i) => i == 'Sex',
  ).map((c) => CountItem('Got in the way of sex', c.days)).toList();
  final afterSexDays = nOfN(
    notes,
    from,
    to,
    (s) => s.bleedingAfterSex == true,
  ).days;
  if (afterSexDays > 0) {
    sexItems.add(CountItem('Bleeding after sex', afterSexDays));
  }
  if (sexItems.isNotEmpty) {
    all.add(
      CountSection(
        SectionId.sex,
        'Sex & intimacy',
        items: sexItems,
        quotes: const [],
      ),
    );
  }

  // 9. What she tracks each day (kept on her phone; the report is made there too). Mood keeps its own switch.
  final daily = dailyRows(input.daily, from, to, input.periodDays);
  if (daily.isNotEmpty) {
    all.add(DailySection(title: 'What I track each day', rows: daily));
  }
  final moodCounts = [
    for (final t in input.daily)
      if (t.isMood)
        for (final c in dailyCounts(t, from, to)) CountItem(c.answer, c.days),
  ];
  if (moodCounts.isNotEmpty) {
    all.add(
      CountSection(
        SectionId.mood,
        'Mood',
        items: moodCounts,
        quotes: const [],
      ),
    );
  }

  final audience = options.audience;
  final ids = sectionOrder(audience);
  final sortedAll = stableSorted(
    all,
    (a, b) => ids.indexOf(a.id) - ids.indexOf(b.id),
  );
  final available = [
    for (final id in ids)
      if (sortedAll.any((s) => s.id == id))
        sectionMeta.firstWhere((m) => m.id == id),
  ];
  final sections = sortedAll
      .where((s) => sectionIncluded(s.id, include))
      .toList();
  final domainList = _domainLines(
    input,
    options,
    notes,
    bleedDays,
    impactItems,
    tried.length + triedQuotes.length,
  );
  final recorded = domainList
      .where((d) => d.state == DomainState.recorded)
      .length;
  final agenda = _clean(options.agenda);
  final entries = noteCount(input.symptoms, from: from, to: to);
  final name = _clean(input.name);

  // At a glance: over the same window as the day-by-day strip, so the two always agree.
  final glance = <GlanceStat>[];
  // Days before her first entry were never recorded, so they are not counted as days without symptoms.
  final anyDates = [
    ...input.symptoms.map((r) => r.data.date),
    ...input.periodDays.map((r) => r.data.date),
  ].where((d) => d.compareTo(to) <= 0).toList()..sort();
  final firstAny = anyDates.isEmpty ? null : anyDates.first;
  final floor = addDays(to, -13);
  final glanceFrom =
      firstAny != null && firstAny.isNotEmpty && firstAny.compareTo(from) > 0
      ? (firstAny.compareTo(floor) < 0
            ? firstAny
            : (floor.compareTo(from) < 0 ? from : floor))
      : from;
  final gNotes = notes.where((s) => s.date.compareTo(glanceFrom) >= 0).toList();
  final gTotal = inclusiveDays(glanceFrom, to);
  final gDays = daysWith(gNotes, glanceFrom, to);
  if (gDays > 0) {
    glance.add(
      GlanceStat(
        id: GlanceId.days,
        label: 'Days with symptoms',
        value: '$gDays',
        unit: ' / $gTotal',
        sub:
            'days with a note, since ${formatShortDate(glanceFrom, YearMode.never)}',
      ),
    );
  }
  final dayPeaks = <String, num>{};
  for (final s in gNotes) {
    final p = peakOf(s);
    if (p != null) dayPeaks[s.date] = math.max(p, dayPeaks[s.date] ?? 0);
  }
  if (dayPeaks.isNotEmpty) {
    final hi = _max(dayPeaks.values);
    // No threshold of our own ("7 or more"): just how many days she gave this highest number.
    glance.add(
      GlanceStat(
        id: GlanceId.peak,
        label: 'Highest number given',
        value: jsNum(hi),
        unit: '/10',
        sub:
            'given on ${_plural(dayPeaks.values.where((v) => v == hi).length, 'day')}',
      ),
    );
  }
  // What it stopped (evidence pack): days she ticked each, over the same window. Counts only. Older notes'
  // "got in the way of" values are not relabelled as missed days; they stay in "What it affected".
  final lifeTiles = <GlanceStat>[];
  if (sectionIncluded(SectionId.impacts, include)) {
    int daysOf(String v) => gNotes
        .where((s) => realImpacts(s).contains(v))
        .map((s) => s.date)
        .toSet()
        .length;
    const life = <(GlanceId, String, String, String)>[
      (
        GlanceId.missed,
        'Missed work or study',
        'Days off work or study',
        'day',
      ),
      (
        GlanceId.leftEarly,
        'Left work or study early',
        'Left work or study early',
        'day',
      ),
      (GlanceId.cancelled, 'Cancelled plans', 'Plans cancelled', 'day'),
      (GlanceId.sleep, 'Broken sleep', 'Nights of broken sleep', 'night'),
    ];
    for (final (id, value, label, unit) in life) {
      final n = daysOf(value);
      if (n > 0) {
        lifeTiles.add(
          GlanceStat(
            id: id,
            label: label,
            value: '$n',
            unit: '',
            sub:
                '${n == 1 ? unit : '${unit}s'} ticked, since ${formatShortDate(glanceFrom, YearMode.never)}',
          ),
        );
      }
    }
  }
  final inWay = gNotes
      .where(
        (s) => s.impacts != null
            ? realImpacts(s).any((i) => i != 'Sex')
            : s.stopped == true,
      )
      .map((s) => s.date)
      .toSet();
  if (inWay.isNotEmpty && lifeTiles.isEmpty) {
    final topList = impactDays(gNotes, (i) => i != 'Sex');
    final top = topList.isEmpty ? null : topList.first;
    glance.add(
      GlanceStat(
        id: GlanceId.impact,
        label: 'Got in the way',
        value: '${inWay.length}',
        unit: ' / $gTotal',
        sub: top != null
            ? 'days · most often ${top.label.toLowerCase()}'
            : 'days noted',
      ),
    );
  }
  final starts = _periodRuns(bleedDays).length;
  if (starts > 0) {
    final bleedN = bleedDays
        .where((d) => bleedingStatus(d) != 'spotting')
        .map((d) => d.date)
        .toSet()
        .length;
    final periodsTile = GlanceStat(
      id: GlanceId.periods,
      label: 'Periods logged',
      value: '$starts',
      unit: '',
      sub: '${_plural(bleedN, 'bleeding day')} in total',
    );
    if (audience == Audience.gynae) {
      glance.insert(0, periodsTile);
    } else {
      glance.add(periodsTile);
    }
  }
  glance.addAll(lifeTiles);
  final pack =
      sections.any(
        (x) =>
            (x is TriedSection && x.items.isNotEmpty) ||
            (x is AppointmentsSection &&
                (x.items.isNotEmpty || x.upcoming.isNotEmpty)),
      ) ||
      lifeTiles.isNotEmpty;

  return DoctorDoc(
    title: pack
        ? (name.isNotEmpty ? 'Evidence pack — $name' : 'Evidence pack')
        : name.isNotEmpty
        ? 'Symptom summary — $name'
        : 'Symptom summary',
    meta: joinFacts([
      rangeLabelText,
      _audienceMeta[audience],
      options.visitType ?? '',
      'Made ${formatShortDate(today, YearMode.always)}',
    ]),
    audience: audience,
    glance: glance,
    wordsHidden: wordsHidden,
    spanDays: gTotal,
    from: from,
    to: to,
    rangeLabel: rangeLabelText,
    agenda: agenda,
    agendaTitle: agendaTitleFor(options.appointmentToday),
    agendaBlock: agendaBlockOf(
      agenda,
      agendaTitleFor(options.appointmentToday),
    ),
    sections: sections,
    available: available,
    entries: entries,
    domains: domainList,
    completeness: '$recorded of ${_plural(domains.length, 'area')} recorded',
    footer:
        'Patient-reported via Zeeba Health · not clinically verified · $rangeLabelText · ${_plural(entries, 'entry', 'entries')}',
    // An agenda on its own isn't a summary: nothing to share until a section has data.
    empty: sections.isEmpty,
  );
}

/// One closing line on the page: which of the 13 areas have nothing in this time span, so a clinician
/// can tell "not logged" from "left out". '' when every area is recorded.
String coverageLine(DoctorDoc doc) {
  List<String> names(DomainState st) => [
    for (final d in doc.domains)
      if (d.state == st) d.heading,
  ];
  final missing = names(DomainState.notRecorded);
  final off = names(DomainState.notIncluded);
  if (missing.isEmpty && off.isEmpty) return '';
  return [
    '${doc.completeness}.',
    missing.isNotEmpty ? 'Not recorded: ${missing.join(', ')}.' : '',
    off.isNotEmpty ? '$notIncluded: ${off.join(', ')}.' : '',
  ].where((x) => x.isNotEmpty).join(' ');
}

/// Text for one count item: "Work or study · 4 days".
String countText(CountItem c) => '${c.label} · ${_plural(c.days, 'day')}';

/// Text for one bar: "Days with a note · 8 of 93 days".
String barText(FreqBar b) =>
    '${b.label} · ${b.days} of ${_plural(b.total, 'day')}';

/// "6 days"
String daysText(int n) => _plural(n, 'day');

// ---- PDF / print HTML -----------------------------------------------------------------------

/// Document colours: always ink on white paper, in light AND dark mode and in the PDF. Plain hex.
abstract final class DocColors {
  static const ink = '#000000';
  static const ink2 = '#55555C';
  static const ink3 = '#6C6C72';
  static const hairline = '#D8D8DE';
  static const borderStrong = '#8E8E93';
  static const track = '#EDEDF0';
  static const clay = '#E8562A';
  static const clayTint = '#FDE6DC';
  static const white = '#FFFFFF';
}

const _rampLight = ['#F9D3DE', '#F2A0B8', '#E8628A', '#C81E55', '#93103A'];
const _rampFgLight = ['#000000', '#000000', '#000000', '#FFFFFF', '#FFFFFF'];

/// Ramp step (0–4) for a 0–10 score (port of constants/zeebaUI.ts severityStep).
int severityStep(num n) {
  final v = math.max(0, math.min(10, jsRound(n)));
  if (v <= 2) return 0;
  if (v <= 4) return 1;
  if (v <= 6) return 2;
  if (v <= 8) return 3;
  return 4;
}

/// Ramp fill + digit colour for a 0–10 value (light-only hex: the document is always paper).
({String bg, String fg}) docSeverity(num n) {
  final step = severityStep(n);
  return (bg: _rampLight[step], fg: _rampFgLight[step]);
}

/// Split strip days into rows of `perRow`.
List<List<HeatDay>> stripRows(List<HeatDay> days, int perRow) => [
  for (var i = 0; i < days.length; i += perRow)
    days.sublist(i, math.min(days.length, i + perRow)),
];

/// Runs of consecutive bleeding days (or, with `spotting: true`, spotting days) within one strip
/// row → [first index, last index].
List<(int, int)> bleedRuns(List<HeatDay> row, {bool spotting = false}) {
  final runs = <(int, int)>[];
  for (var i = 0; i < row.length; i++) {
    final d = row[i];
    if (!(spotting ? d.spotting : d.bleeding)) continue;
    if (runs.isNotEmpty && runs.last.$2 == i - 1) {
      runs[runs.length - 1] = (runs.last.$1, i);
    } else {
      runs.add((i, i));
    }
  }
  return runs;
}

/// The printed page's type scale in pt (PDF CSS and the on-screen 'page' DocumentView share it):
/// body 10.5/14.5, Sam's quotes 12/16, meta 9/12, section heads 12/16 600, footer 8.
abstract final class PageType {
  static const title = [22, 26];
  static const meta = [9, 12];
  static const head = [12, 16];
  static const body = [10.5, 14.5];
  static const quote = [12, 16];
  static const lead = [13, 17.5];
  static const label = [9, 14.5];
  static const footer = [8, 11];
  static const stripLabel = 8.5;
  static const stripDigit = 9;

  /// Space above each section rule, and between items.
  static const section = 14;
  static const item = 6;
}

/// The strip's key, under it on every rendering. Bleeding is a solid clay underline, spotting a thin
/// dashed one — told apart by shape, so both survive B/W print.
const stripKey =
    'Number = highest strength given that day (0–10). Dot = a note with no number.';
const stripBleedKey = 'bleeding logged';
const stripSpotKey = 'spotting logged';

/// Sub-labels inside Appointments when one is still ahead.
const apptAhead = 'Coming up';
const apptPast = 'Earlier';

/// Spotting underline: stroke width and dash pattern (pt on the page, scaled on screen).
const spotStroke = 1.5;
const spotDash = [2.5, 2];

/// "Since your last appointment (Around March 2020) · showing the last 6 months" helper text.
String sinceNote(String lastDate, DatePrecision precision, bool capped) {
  final when = precision == 'exact'
      ? formatShortDate(lastDate, YearMode.always)
      : _lowerAround(docDate(lastDate, precision));
  return capped
      ? 'Since your last appointment ($when) · showing the last $sinceMaxMonths months'
      : 'Since your last appointment ($when)';
}

/// Sam's words as printed: typographic apostrophes (render only — the stored words are unchanged).
String docCurly(String t) => t
    .replaceAllMapped(RegExp(r"(\w)'"), (m) => '${m[1]}’')
    .replaceAll("'", '’');

String _esc(String t) => t
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll('\n', '<br/>');

const _sans =
    "Inter, -apple-system, 'Helvetica Neue', Helvetica, Arial, sans-serif";
const _serif =
    "'Instrument Serif', 'Iowan Old Style', Georgia, 'Times New Roman', serif";

String _n(num v) => jsNum(v);

/// Inline SVG heat-strip, 31 days per row, digit inside each cell. Bleeding = one continuous solid
/// clay underline per run of days; spotting = a thin dashed clay underline (no tint: a tint prints
/// the same grey as a low-strength cell). Sized in pt to the A4 content width (516 pt), so the
/// digits print at 9 pt; a 2 pt gap keeps neighbouring high cells from touching.
String _stripSvg(HeatStripModel strip) {
  const perRow = 31;
  const labelW = 36;
  const gap = 2;
  const cell = 13.5;
  const band = 3;
  const rowH = cell + band + 9;
  final rows = stripRows(strip.days, perRow);
  const width = labelW + perRow * (cell + gap);
  final height = rows.length * rowH;
  final out = StringBuffer(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${_n(width)} ${_n(height)}" width="${_n(width)}pt" height="${_n(height)}pt" style="max-width:100%;height:auto" role="img" aria-label="Day-by-day strip">',
  );
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    final y = r * rowH;
    out.write(
      '<text x="0" y="${_n(y + cell / 2 + PageType.stripLabel * 0.35)}" font-family="$_sans" font-size="${_n(PageType.stripLabel)}" fill="${DocColors.ink2}">${_esc(formatShortDate(row[0].date, YearMode.never))}</text>',
    );
    out.write(
      '<rect x="$labelW" y="${_n(y + cell + 0.75)}" width="${_n(row.length * (cell + gap) - gap)}" height="0.5" fill="${DocColors.borderStrong}"/>',
    );
    for (var i = 0; i < row.length; i++) {
      final d = row[i];
      final x = labelW + i * (cell + gap);
      if (d.logged && d.value != null) {
        final s = docSeverity(d.value!);
        out.write(
          '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(cell)}" height="${_n(cell)}" rx="2" fill="${s.bg}" stroke="${DocColors.borderStrong}" stroke-width="0.4"/>',
        );
        out.write(
          '<text x="${_n(x + cell / 2)}" y="${_n(y + cell / 2 + PageType.stripDigit * 0.36)}" text-anchor="middle" font-family="$_sans" font-weight="500" font-size="${_n(PageType.stripDigit)}" fill="${s.fg}">${_n(d.value!)}</text>',
        );
      } else if (d.logged) {
        out.write(
          '<rect x="${_n(x + 0.5)}" y="${_n(y + 0.5)}" width="${_n(cell - 1)}" height="${_n(cell - 1)}" rx="2" fill="${DocColors.white}" stroke="${DocColors.borderStrong}" stroke-width="0.8"/>',
        );
        out.write(
          '<circle cx="${_n(x + cell / 2)}" cy="${_n(y + cell / 2)}" r="1.6" fill="${DocColors.ink}"/>',
        );
      }
    }
    for (final (a, b) in bleedRuns(row)) {
      final x = labelW + a * (cell + gap);
      out.write(
        '<rect x="${_n(x)}" y="${_n(y + cell + 2)}" width="${_n((b - a + 1) * (cell + gap) - gap)}" height="$band" fill="${DocColors.clay}"/>',
      );
    }
    for (final (a, b) in bleedRuns(row, spotting: true)) {
      final x = labelW + a * (cell + gap);
      final ly = y + cell + 2 + band / 2;
      out.write(
        '<line x1="${_n(x)}" y1="${_n(ly)}" x2="${_n(x + (b - a + 1) * (cell + gap) - gap)}" y2="${_n(ly)}" stroke="${DocColors.clay}" stroke-width="${_n(spotStroke)}" stroke-dasharray="${spotDash.map(_n).join(' ')}"/>',
      );
    }
  }
  out.write('</svg>');
  return out.toString();
}

String _quoteHtml(DocQuote q) {
  // No facts → the date sits on the quote's line; otherwise facts go on a meta line under it.
  if (q.facts.isEmpty) {
    return '<div class="q"><p><span class="serif">“${_esc(docCurly(q.text))}”</span> <span class="meta">${_esc(q.dateLabel)}</span></p></div>';
  }
  return '<div class="q"><p class="serif">“${_esc(docCurly(q.text))}”</p><p class="meta">${_esc(joinFacts([q.dateLabel, q.facts]))}</p></div>';
}

String _cell(String? t) =>
    t != null && t.isNotEmpty ? _esc(t) : '<span class="sep">–</span>';

/// Notes as a table. Empty cells print an en dash, so "not answered" is visible, never read as "none".
String _wordsTableHtml(List<DocQuote> quotes) {
  final rows = quotes
      .map(
        (q) =>
            '<tr><td class="nw">${_esc(q.dateLabel)}</td><td>${_cell(q.parts?.where)}</td><td>${_cell(q.parts?.strength)}</td><td>${_cell(q.parts?.timing)}</td><td class="serif">“${_esc(docCurly(q.text))}”</td></tr>',
      )
      .join();
  return '<table class="notes"><thead><tr><th>Date</th><th>Where</th><th>How strong</th><th>How long</th><th>In my words</th></tr></thead><tbody>$rows</tbody></table>';
}

/// Visits and history as a compact table on the page (date · what · details), so a typical
/// summary stays on one A4 page. Each detail keeps its label ("I was told: ...") so nothing is
/// read as the app's own words. The on-screen document uses its own layout.
String _datedTableHtml(List<DatedItem> items) {
  final rows = items.map((a) {
    final details = a.lines
        .map(
          (l) =>
              '<div><span class="muted">${_esc(l.label)}:</span> ${_esc(l.text)}</div>',
        )
        .join();
    return '<tr><td>${_esc(a.date)}</td><td class="strong">${_esc(a.title)}</td><td>${details.isNotEmpty ? details : '<span class="sep">–</span>'}</td></tr>';
  }).join();
  return '<table class="notes dated"><tbody>$rows</tbody></table>';
}

const packWordsTitle = 'In my words: appointments and treatments';

/// "In my words": what she noticed about each treatment and what was said at each appointment (page 1 lists only the facts).
String _packWordsHtml(DoctorDoc doc) {
  final tried = doc.section<TriedSection>();
  final appts = doc.section<AppointmentsSection>();
  final treatRows = tried == null
      ? <DatedItem>[]
      : [
          for (final t in tried.items)
            if (t.noticed.isNotEmpty)
              DatedItem(
                date: t.dates,
                title: t.title,
                lines: [DocLine('What I noticed', t.noticed)],
              ),
        ];
  final apptRows = appts == null
      ? <DatedItem>[]
      : appts.items.where((a) => a.lines.isNotEmpty).toList();
  if (treatRows.isEmpty && apptRows.isEmpty) return '';
  return '<section><h2>${_esc(packWordsTitle)}</h2>${apptRows.isNotEmpty ? '<p class="sub">Appointments</p>${_datedTableHtml(apptRows)}' : ''}${treatRows.isNotEmpty ? '<p class="sub">Treatments</p>${_datedTableHtml(treatRows)}' : ''}</section>';
}

String _sectionHtml(DocSection s) {
  final html = _sectionInner(s);
  // The strip block stays whole; other sections may break between items (each item, quote and
  // heading-with-first-line stays together), which keeps a typical summary to two pages.
  return s.id == SectionId.frequency
      ? html.replaceFirst('<section>', '<section class="keep">')
      : html;
}

String _sectionInner(DocSection s) {
  final head = '<h2>${_esc(s.title)}</h2>';
  switch (s) {
    case WordsSection():
      final more = s.more.isNotEmpty
          ? '<p class="meta">${_esc(s.more)}</p>'
          : '';
      // Printed as a table (date · where · how strong · how long · my words): a GP can scan down a column.
      if (s.quotes.any((q) => q.parts != null && q.facts.isNotEmpty)) {
        return '<section>$head${_wordsTableHtml(s.quotes)}$more</section>';
      }
      return '<section>$head${s.quotes.map(_quoteHtml).join()}$more</section>';
    case FrequencySection():
      final bars = s.bars.map((b) {
        final pct = b.total > 0 ? math.max(1.5, (b.days / b.total) * 100) : 0;
        return '<div class="bar"><p><span class="strong">${_esc(barText(b))}</span>${b.strength.isNotEmpty ? '<span class="muted"> · ${_esc(b.strength)}</span>' : ''}</p>\n          <div class="track"><div class="fill" style="width:${pct.toStringAsFixed(1)}%"></div></div></div>';
      }).join();
      final bleedKey =
          '${s.strip.days.any((d) => d.bleeding) ? ' <span class="key"></span> = $stripBleedKey.' : ''}'
          '${s.strip.days.any((d) => d.spotting) ? ' <span class="key spot"></span> = $stripSpotKey.' : ''}';
      return '<section>$head<p class="meta">${_esc(s.windowLabel)}</p>$bars\n        <div class="strip">${_stripSvg(s.strip)}</div>\n        <p class="meta">${_esc(stripKey)}$bleedKey</p>\n        <p class="meta">${_esc(joinFacts([s.caption, s.strip.windowNote]))}</p></section>';
    case PeriodsSection():
      final runs = s.runs
          .map(
            (r) =>
                '<div class="item"><p><span class="strong">${_esc(r.range)}</span> · ${_esc(daysText(r.days))}${r.flows.isNotEmpty ? ' · ${_esc(r.flows)}' : ''}</p>${r.notes.map(_quoteHtml).join()}</div>',
          )
          .join();
      return '<section>$head$runs${s.spotting.isNotEmpty ? '<p>${_esc(s.spotting)}</p>' : ''}${s.details.isNotEmpty ? '<p class="item"><span class="muted">From my notes:</span> ${s.details.map(_esc).join('<span class="sep"> · </span>')}</p>' : ''}</section>';
    case DailySection():
      // The widths are on the cells: the page's own table styles are for the four-column notes table.
      final rows = s.rows
          .map(
            (r) =>
                '<tr><td class="strong">${_esc(r.name)}</td><td>${_esc(r.counts)}${r.beforePeriod.isNotEmpty ? '<div class="muted">${_esc(r.beforePeriod)}</div>' : ''}</td></tr>',
          )
          .join();
      return '<section>$head<table class="notes"><thead><tr><th style="width:120pt">Each day</th><th style="width:auto">My answers</th></tr></thead><tbody>$rows</tbody></table></section>';
    case CountSection():
      return '<section>$head${s.items.isNotEmpty ? '<p class="item">${s.items.map((c) => _esc(countText(c))).join('<span class="sep"> · </span>')}</p>' : ''}${s.quotes.map(_quoteHtml).join()}</section>';
    case TriedSection():
      // Evidence pack (page 1): one row per treatment — name · kind, dates, her "did it help?", side effects
      // in her words. What she noticed is printed in full under "In my words" later in the document.
      final rows = s.items
          .map(
            (t) =>
                '<tr><td><span class="strong">${_esc(t.title)}</span>${t.kind.isNotEmpty ? '<span class="muted"> · ${_esc(t.kind)}</span>' : ''}</td><td>${_cell(t.dates)}</td><td>${_cell(t.helpedAnswer)}</td><td>${_cell(t.sideEffects)}</td></tr>',
          )
          .join();
      final table = s.items.isNotEmpty
          ? '<table class="notes pack"><thead><tr><th>Treatment</th><th>Dates</th><th>Did it help?</th><th>Side effects, in my words</th></tr></thead><tbody>$rows</tbody></table>'
          : '';
      return '<section>$head$table${s.quotes.map(_quoteHtml).join()}</section>';
    case AppointmentsSection():
      // Evidence pack (page 1): date · who · what happened next. What was said at each is printed later.
      final rows = s.items
          .map(
            (a) =>
                '<tr><td>${_esc(a.date)}</td><td>${_esc(a.title)}</td><td>${_cell(a.outcome)}</td></tr>',
          )
          .join();
      final past = s.items.isNotEmpty
          ? '<table class="notes pack appts"><thead><tr><th>Date</th><th>Seen by</th><th>What happened next</th></tr></thead><tbody>$rows</tbody></table>'
          : '';
      final ahead = s.upcoming.isNotEmpty
          ? '<p class="sub">${_esc(apptAhead)}</p>${_datedTableHtml(s.upcoming)}${s.items.isNotEmpty ? '<p class="sub">${_esc(apptPast)}</p>' : ''}'
          : '';
      final title = s.since.isNotEmpty
          ? '<h2>${_esc(s.title)} · ${_esc(s.since)}</h2>'
          : head;
      return '<section>$title$ahead$past${s.outcomes.isNotEmpty ? '<p class="meta tally">${_esc(s.outcomes)}</p>' : ''}${s.more.isNotEmpty ? '<p class="meta">${_esc(s.more)}</p>' : ''}</section>';
    case HistorySection():
      return '<section>$head${_datedTableHtml(s.items)}${s.more.isNotEmpty ? '<p class="meta">${_esc(s.more)}</p>' : ''}${s.family.isNotEmpty ? '<p><span class="muted">${_esc(familyHistoryLabel)}:</span> <span class="serif">“${_esc(docCurly(s.family))}”</span></p>' : ''}</section>';
  }
}

String _pt(List<num> v) =>
    'font-size: ${_n(v[0])}pt; line-height: ${_n(v[1])}pt;';

/// A4 HTML for printing / PDF (the RN app fed it to expo-print; on Flutter web it can go to the browser's
/// print, and a native PDF renderer can read the same DoctorDoc). The footer sits in a table <tfoot>,
/// which WebKit repeats on every printed page. Fonts: Inter / Instrument Serif if the device has them,
/// else the system sans + a serif italic (they can't be embedded here).
/// Type (pt): body 10.5/14.5, quotes 12/16, meta 9/12, heads 12/16 — see PageType.
String summaryToHtml(DoctorDoc doc) {
  final glance = doc.glance.isNotEmpty
      ? '<div class="glance">${doc.glance.map((g) => '<div class="g"><p class="gl">${_esc(g.label)}</p><p class="gv">${_esc(g.value)}<span class="gu">${_esc(g.unit)}</span></p><p class="gs">${_esc(g.sub)}</p></div>').join()}</div>'
      : '';
  // Evidence pack: page 1 is the agenda, the glance tiles, treatments and appointments; everything else starts
  // on page 2. Her full words about each treatment and appointment follow the other sections.
  const packIds = {SectionId.tried, SectionId.appointments};
  final packEnd = doc.sections.indexWhere((x) => !packIds.contains(x.id));
  final hasPack = packEnd > 0 && packEnd < doc.sections.length;
  final sectionsHtml = <String>[];
  for (var i = 0; i < doc.sections.length; i++) {
    final html = _sectionHtml(doc.sections[i]);
    sectionsHtml.add(
      hasPack && i == packEnd - 1
          ? html.replaceFirstMapped(
              RegExp(r'^<section( class="keep")?>'),
              (m) => '<section class="${m[1] != null ? 'keep ' : ''}pack-end">',
            )
          : html,
    );
  }
  final ab = doc.agendaBlock;
  final cover = coverageLine(doc);
  final body = [
    ab != null
        ? '<section><h2>${_esc(ab.title)}</h2>${ab.priority.isNotEmpty ? '<p class="serif lead">“${_esc(docCurly(ab.priority))}”</p>' : ''}${ab.questions.isNotEmpty ? '<ul>${ab.questions.map((q) => '<li class="serif">“${_esc(docCurly(q))}”</li>').join()}</ul>' : ''}</section>'
        : '',
    glance,
    ...sectionsHtml,
    _packWordsHtml(doc),
    cover.isNotEmpty ? '<p class="meta cover">${_esc(cover)}</p>' : '',
  ].join();
  return '''<!doctype html><html><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>${_esc(doc.title)}</title>
<style>
  @page { size: A4; margin: 12mm 14mm 10mm; @bottom-right { content: "Page " counter(page) " of " counter(pages); font-size: 8pt; color: ${DocColors.ink2}; } }
  * { box-sizing: border-box; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  html, body { margin: 0; padding: 0; background: ${DocColors.white}; }
  body { font-family: $_sans; color: ${DocColors.ink}; ${_pt(PageType.body)} }
  table.page { width: 100%; border-collapse: collapse; }
  table.page > tbody > tr > td, table.page > thead > tr > td, table.page > tfoot > tr > td { padding: 0; vertical-align: top; }
  h1 { font-family: $_serif; font-style: italic; font-weight: 400; ${_pt(PageType.title)} margin: 0; }
  .metahead { color: ${DocColors.ink2}; ${_pt(PageType.meta)} margin: 3pt 0 0; padding-bottom: 8pt; border-bottom: 1pt solid ${DocColors.ink}; }
  h2 { ${_pt(PageType.head)} font-weight: 600; margin: 0 0 5pt; }
  section { padding: ${PageType.section - 5}pt 0 ${PageType.section - 9}pt; border-bottom: 0.75pt solid ${DocColors.borderStrong}; }
  h2 { break-after: avoid; page-break-after: avoid; }
  .keep { break-inside: avoid; page-break-inside: avoid; }
  section:last-child { border-bottom: 0; }
  p { margin: 0; }
  .serif { font-family: $_serif; font-style: italic; font-weight: 400; ${_pt(PageType.quote)} }
  .serif.lead { ${_pt(PageType.lead)} }
  .q { margin: 0 0 ${PageType.item}pt; break-inside: avoid; }
  .meta { color: ${DocColors.ink2}; ${_pt(PageType.meta)} }
  .muted { color: ${DocColors.ink2}; }
  .strong { font-weight: 600; }
  .sep { color: ${DocColors.ink3}; }
  .sub { color: ${DocColors.ink2}; ${_pt(PageType.meta)} font-weight: 600; margin: 2pt 0 3pt; }
  .item { margin: 0 0 ${PageType.item}pt; break-inside: avoid; }
  table.dl { border-collapse: collapse; margin-top: 1pt; width: 100%; }
  table.dl th { width: 112pt; padding: 0 8pt 1pt 0; text-align: left; vertical-align: baseline; font-weight: 400; color: ${DocColors.ink2}; ${_pt(PageType.label)} }
  table.dl td { padding: 0 0 1pt; vertical-align: baseline; }
  table.notes { width: 100%; border-collapse: collapse; table-layout: fixed; }
  table.notes th { text-align: left; font-weight: 600; color: ${DocColors.ink2}; ${_pt(PageType.meta)} padding: 0 6pt 3pt 0; border-bottom: 0.75pt solid ${DocColors.borderStrong}; }
  table.notes td { padding: 4pt 6pt 4pt 0; vertical-align: top; border-bottom: 0.5pt solid ${DocColors.borderStrong}; break-inside: avoid; ${_pt(PageType.meta)} color: ${DocColors.ink}; }
  table.notes td.serif { ${_pt(PageType.body)} }
  table.notes td.nw { white-space: nowrap; }
  table.dated td { padding: 3pt 6pt 3pt 0; }
  table.dated td:nth-child(1) { width: 66pt; } table.dated td:nth-child(2) { width: 96pt; }
  table.dated.tried td:nth-child(1) { width: 120pt; } table.dated.tried td:nth-child(2) { width: 110pt; }
  table.dated tr:last-child td { border-bottom: 0; }
  table.notes th:nth-child(1) { width: 86pt; } table.notes th:nth-child(2) { width: 78pt; } table.notes th:nth-child(3) { width: 74pt; } table.notes th:nth-child(4) { width: 64pt; }
  .bar { margin: 3pt 0 6pt; }
  .track { height: 5pt; background: ${DocColors.track}; border: 0.5pt solid ${DocColors.borderStrong}; margin-top: 2pt; }
  .fill { height: 100%; background: ${DocColors.ink}; }
  .strip { margin: 5pt 0 3pt; }
  .key { display: inline-block; width: 12pt; height: 3pt; background: ${DocColors.clay}; vertical-align: middle; }
  .key.spot { height: 0; background: none; border-top: ${_n(spotStroke)}pt dashed ${DocColors.clay}; }
  .pack-end { break-after: page; page-break-after: always; border-bottom: 0; }
  table.notes.pack td { ${_pt(PageType.body)} }
  table.notes.pack th:nth-child(1) { width: 150pt; } table.notes.pack th:nth-child(2) { width: 118pt; } table.notes.pack th:nth-child(3) { width: 70pt; }
  table.notes.pack.appts th:nth-child(1) { width: 100pt; } table.notes.pack.appts th:nth-child(2) { width: 150pt; } table.notes.pack.appts th:nth-child(3) { width: auto; }
  .tally { padding-top: 4pt; }
  .glance { display: flex; flex-wrap: wrap; gap: 6pt; padding: 8pt 0 9pt; border-bottom: 0.75pt solid ${DocColors.borderStrong}; break-inside: avoid; }
  .g { flex: 0 0 calc(25% - 4.5pt); border: 0.75pt solid ${DocColors.borderStrong}; border-radius: 4pt; padding: 5pt 7pt 6pt; }
  .gl { color: ${DocColors.ink2}; font-size: 7.5pt; line-height: 10pt; font-weight: 600; text-transform: uppercase; letter-spacing: 0.3pt; }
  .gv { font-size: 20pt; line-height: 24pt; font-weight: 700; font-variant-numeric: tabular-nums; }
  .gu { font-size: 10pt; font-weight: 600; color: ${DocColors.ink2}; }
  .gs { color: ${DocColors.ink2}; font-size: 8pt; line-height: 10.5pt; }
  .cover { padding-top: 6pt; }
  tfoot td { padding-top: 8pt !important; color: ${DocColors.ink2}; ${_pt(PageType.footer)} }
  .footer { border-top: 0.5pt solid ${DocColors.borderStrong}; padding-top: 4pt; }
</style></head><body>
<table class="page">
  <thead><tr><td></td></tr></thead>
  <tbody><tr><td>
    <h1>${_esc(doc.title)}</h1>
    <p class="metahead">${_esc(doc.meta)}</p>
    $body
  </td></tr></tbody>
  <tfoot><tr><td><div class="footer">${_esc(doc.footer)}</div></td></tr></tfoot>
</table>
</body></html>''';
}
