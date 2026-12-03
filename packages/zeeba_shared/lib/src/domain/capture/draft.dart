// Port of rn_legacy/components/zeeba/capture/draft.ts.
// The in-progress note inside the capture sheet, and how it turns into a saved SymptomData.
// Unanswered = null / empty everywhere; nothing is ever defaulted.
import '../../models/records.dart';
import '../js.dart';
import '../records/format.dart';
import 'infer.dart';

class Draft {
  final String date;

  /// Sam's own words (typed or transcribed). The only text shown in quotes.
  final String words;
  final List<String> zones;

  /// Free "where": her own words, or 'Not sure' / 'It varies'.
  final String whereText;
  final num? typical;
  final num? worst;

  /// 'It varies' | 'Not sure'
  final String? strengthText;

  /// "When" — period timing: a WHEN_OPTIONS value, her own timing phrase, or 'Not sure' / 'It varies'.
  final String when;

  /// "How long" — her words for how long it's been going on ("Since Tuesday"). Never mixed into `when`.
  final String duration;

  /// What she has tried, in her words.
  final String tried;

  /// IMPACT_OPTIONS values, her own phrase, or ['Not sure'] / ['It varies'].
  final List<String> impacts;

  /// Her own words for what got in the way (from "Type or say something else").
  final String stoppedWords;

  const Draft({
    required this.date,
    this.words = '',
    this.zones = const [],
    this.whereText = '',
    this.typical,
    this.worst,
    this.strengthText,
    this.when = '',
    this.duration = '',
    this.tried = '',
    this.impacts = const [],
    this.stoppedWords = '',
  });

  /// A copy with some fields changed. Pass `clearTypical` / `clearWorst` / `clearStrengthText` to set those to null.
  Draft copyWith({
    String? date,
    String? words,
    List<String>? zones,
    String? whereText,
    num? typical,
    bool clearTypical = false,
    num? worst,
    bool clearWorst = false,
    String? strengthText,
    bool clearStrengthText = false,
    String? when,
    String? duration,
    String? tried,
    List<String>? impacts,
    String? stoppedWords,
  }) => Draft(
    date: date ?? this.date,
    words: words ?? this.words,
    zones: zones ?? this.zones,
    whereText: whereText ?? this.whereText,
    typical: clearTypical ? null : (typical ?? this.typical),
    worst: clearWorst ? null : (worst ?? this.worst),
    strengthText: clearStrengthText
        ? null
        : (strengthText ?? this.strengthText),
    when: when ?? this.when,
    duration: duration ?? this.duration,
    tried: tried ?? this.tried,
    impacts: impacts ?? this.impacts,
    stoppedWords: stoppedWords ?? this.stoppedWords,
  );
}

Draft emptyDraft(String date) => Draft(date: date);

const draftEscapes = ['Not sure', 'It varies'];
bool isEscape(String v) => draftEscapes.contains(v);

Answered answeredOf(Draft d) => Answered(
  strength: d.typical != null || d.worst != null || d.strengthText != null,
  where: d.zones.isNotEmpty || d.whereText.trim() != '',
  when: d.when.trim() != '',
  impact: d.impacts.isNotEmpty,
);

/// Anything worth asking "Keep this note?" about.
bool hasContent(Draft d) {
  final a = answeredOf(d);
  return d.words.trim() != '' ||
      a.strength ||
      a.where ||
      a.when ||
      a.impact ||
      d.duration.trim() != '' ||
      d.tried.trim() != '';
}

// ---- tidy display values (each shown once, never quoted) ----------------------------------

String whereLabel(Draft d) => [
  d.zones.join(', '),
  d.whereText.trim(),
].where((x) => x.isNotEmpty).join(' · ');

String strengthLabel({num? typical, num? worst, String? strengthText}) => [
  typical != null ? '${jsNum(typical)}/10 usually' : '',
  worst != null ? '${jsNum(worst)}/10 at worst' : '',
  strengthText ?? '',
].where((x) => x.isNotEmpty).join(' · ');

/// "Nothing today" reads "Nothing that day" on a back-dated note.
String impactLabel(String v, bool past) =>
    past && v == 'Nothing today' ? 'Nothing that day' : v;

String impactsLabel(Draft d, bool past) =>
    d.impacts.map((i) => impactLabel(i, past)).join(' · ');

// ---- save ---------------------------------------------------------------------------------

SymptomData toSymptom(Draft d, CaptureSource source, [String? tag]) {
  final base = SymptomData(
    date: d.date,
    words: d.words.trim(),
    where: whereLabel(d),
    typical: d.typical,
    worst: d.worst,
    score: d.worst, // older builds read `score` as "at worst"
    duration: d.duration.trim(),
    stopped: null,
    stoppedWords: d.stoppedWords.trim(),
    source: source,
  );
  if (d.strengthText != null && d.strengthText!.isNotEmpty) {
    base.strengthText = d.strengthText;
  }
  if (d.zones.isNotEmpty) base.zones = [...d.zones];
  if (d.whereText.trim().isNotEmpty) base.whereText = d.whereText.trim();
  if (d.tried.trim().isNotEmpty) base.tried = d.tried.trim();
  if (d.when.trim().isNotEmpty) base.when = d.when.trim();
  if (d.impacts.isNotEmpty) {
    base.impacts = [...d.impacts];
    // Unanswered stays null; "Nothing today" / Not sure / It varies are answers but not impacts.
    base.stopped = realImpacts(base).isNotEmpty
        ? true
        : (d.impacts.contains('Nothing today') ? false : null);
  }
  if (tag != null && tag.isNotEmpty) base.tag = tag;
  // When it was written (same-day notes only) — Timeline shows "· 15:10", the GP page sorts by it (N12).
  final stamp = noteStamp(d.date);
  if (stamp != null) base.createdAt = stamp;
  return base;
}
