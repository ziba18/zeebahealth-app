// NOT ON A PAGE since 18 Dec 2026: the Records list and the calendar's day sheet use `HistoryRow`
// (history_row.dart), one line per entry. The helpers below (`timeOfNote`, `runSummary`) are still used.
//
// One Timeline entry (symptom note, bleeding day or run of days, appointment, medicine, health history). Every card opens
// something: its own detail screen. Hierarchy (review 1, V11): a quiet caption top line (glyph + date), then the
// content (Sam's words in the serif, or a title), then facts led by the worst score as a SeverityTag (ramp colour
// + digit, never colour alone). Port of rn_legacy/components/zeeba/timeline/EntryCard.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../records/urgent_note.dart';

final _hhmm = RegExp(r'^\d{1,2}:\d{2}$');

/// "14:10" when the note was written on the day it's about (a back-dated note has no real time, N12). Reads the
/// capture's own stamp first (`data.time` "HH:MM" or `data.createdAt` ISO, written by the capture lane), then the
/// record's server `createdAt`. A note about today that was created today counts too, which also covers the
/// design preview's pinned "today".
String timeOfNote(Rec<SymptomData> rec, String date) {
  final own = rec.data.extra['time'];
  if (own is String && _hhmm.hasMatch(own)) return own.padLeft(5, '0');
  final iso = (rec.data.createdAt?.isNotEmpty ?? false)
      ? rec.data.createdAt!
      : rec.createdAt;
  if (iso.isEmpty) return '';
  final t = DateTime.tryParse(iso)?.toLocal();
  if (t == null) return '';
  final made = toKey(t.year, t.month - 1, t.day);
  final now = DateTime.now();
  final madeToday = made == toKey(now.year, now.month - 1, now.day);
  if (made != date && !(date == todayKey() && madeToday)) return '';
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

IconName _symptomGlyph(SymptomData s) =>
    s.source == 'voice' ? 'mic' : 'pen-line';

/// "Pain number" for a number saved with no words; a note with no words otherwise reads "Note". Never a quote.
/// (Until 18 Dec 2026 a number alone was titled "Rough day", words she never chose, even for a 2.)
String _wordlessTitle(SymptomData s) =>
    s.source == 'quick' ? 'timeline.rough_day'.tr() : 'timeline.note'.tr();

/// Keeps a short fact on one line ("9/10 at worst" never breaks as "9/10 at / worst").
String _keep(String t) => t.replaceAll(' ', ' ');

String _n(num n) => jsNum(n);

/// Card facts for a note. The leading number (worst, else usually) goes in the SeverityTag; `tagWord` says which
/// one it is. Where / strength escape answers carry their field name via `labelEscape` ("Where: it varies · How
/// strong: not sure", UX #12); "Skip" shows nothing.
({num? tag, String tagWord, String facts}) symptomCardFacts(SymptomData s) {
  final worst = worstOf(s);
  final typical = typicalOf(s);
  final quick = s.source == 'quick';
  num? tag;
  var tagWord = '';
  final strength = <String>[];
  if (worst != null) {
    tag = worst;
    tagWord = quick ? '' : 'at worst';
    if (typical != null && !quick) strength.add('${_n(typical)}/10 usually');
  } else if (typical != null) {
    tag = typical;
    tagWord = 'usually';
  }
  if (s.strengthText != null && s.strengthText!.isNotEmpty) {
    strength.add(labelEscape('How strong', s.strengthText!));
  }

  final whereRaw = formatWhere(s);
  final where = whereRaw.isEmpty || whereRaw == 'Skip'
      ? ''
      : labelEscape('Where', whereRaw);

  final facts = [
    where,
    ...strength.map(_keep),
  ].where((x) => x.isNotEmpty).join(' · ');
  return (tag: tag, tagWord: tagWord, facts: facts);
}

/// Medicine dates: "Started around April 2019 · Stopped around June 2016" (stop only when it differs).
String medicineDates(
  String started,
  DatePrecision sp,
  String stopped,
  DatePrecision stp,
) {
  final start = formatRecordDateInline(started, sp);
  if (start.isEmpty) return '';
  final stop = stopped.isNotEmpty ? formatRecordDateInline(stopped, stp) : '';
  if (stop.isEmpty) return 'timeline.started'.tr(namedArgs: {'when': start});
  if (stop == start) {
    return 'timeline.started_and_stopped'.tr(namedArgs: {'when': start});
  }
  return 'timeline.started_stopped'.tr(
    namedArgs: {'start': start, 'stop': stop},
  );
}

/// "Period · 21–26 Aug" title + "Medium, Heavy" (distinct flows in order, None skipped).
({String title, String range, String flows}) runSummary(
  List<Rec<PeriodDayData>> days,
) {
  final allSpotting = days.every((d) => bleedingStatus(d.data) == 'spotting');
  final flows = <String>[];
  for (final d in days) {
    final f = d.data.flow;
    if (f != null && f.isNotEmpty && f != 'None' && !flows.contains(f)) {
      flows.add(f);
    }
  }
  return (
    title: allSpotting ? bleedingStatusLabel['spotting']! : 'Period',
    range: formatRange(days.first.data.date, days.last.data.date),
    flows: flows.join(', '),
  );
}

String _join(List<String> parts, [String sep = '. ']) =>
    parts.where((p) => p.isNotEmpty).join(sep);

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.item,
    required this.onPressed,
    this.hideDate = false,
  });

  final ListItem item;
  final VoidCallback onPressed;

  /// Inside the DaySheet the sheet title already names the day — don't repeat it on every card.
  final bool hideDate;

  @override
  Widget build(BuildContext context) {
    final it = item;
    return switch (it) {
      SymptomItem() => _symptom(it),
      BleedingItem() => _bleeding(it),
      BleedingRunItem() => _run(it),
      AppointmentItem() => _appointment(it),
      MedicineItem() => _medicine(it),
      HistoryItem() => _history(it),
    };
  }

  Widget _symptom(SymptomItem item) {
    final s = item.rec.data;
    final words = firstLine(s);
    final f = symptomCardFacts(s);
    final urgent = urgentSignpost(textOf(s));
    final kindWord = s.source == 'voice'
        ? 'timeline.voice_note'.tr()
        : s.source == 'quick'
        ? 'timeline.rough_day'.tr()
        : 'timeline.note'.tr();
    final time = timeOfNote(item.rec, s.date);
    final top = hideDate
        ? (time.isNotEmpty ? time : kindWord)
        : _join([formatDay(s.date), time], ' · ');
    final strengthA11y = f.tag != null
        ? 'timeline.out_of_10'.tr(namedArgs: {'n': _n(f.tag!)}) +
              (f.tagWord.isNotEmpty ? ' ${f.tagWord}' : '')
        : '';
    return PressableCard(
      onPressed: onPressed,
      semanticsLabel: _join([
        kindWord,
        hideDate ? '' : top,
        item.rec.pending ? 'timeline.pending_a11y'.tr() : '',
        words,
        strengthA11y,
        f.facts,
        urgent ?? '',
      ]),
      semanticsHint: 'timeline.opens_note'.tr(),
      child: _Stack([
        GlyphLine(icon: _symptomGlyph(s), text: top),
        if (item.rec.pending)
          GlyphLine(icon: 'clock', text: 'timeline.pending'.tr()),
        if (words.isNotEmpty)
          Quote(words, maxLines: 3)
        // The line above already says what it is when the date is hidden and there is no time.
        else if (top != _wordlessTitle(s))
          Txt(_wordlessTitle(s), variant: TxtVariant.headline),
        // The severity words sit INSIDE the pill ("9/10 at worst", N7); long facts wrap below it.
        if (f.tag != null || f.facts.isNotEmpty)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [
              if (f.tag != null)
                SeverityTag(
                  value: f.tag!.round(),
                  suffix: _keep(
                    '/10${f.tagWord.isNotEmpty ? ' ${f.tagWord}' : ''}',
                  ),
                ),
              if (f.facts.isNotEmpty)
                Txt(f.facts, variant: TxtVariant.secondary, maxLines: 3),
            ],
          ),
        if (urgent != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpace.sm,
              vertical: ZSpace.xs,
            ),
            decoration: BoxDecoration(
              color: ZColors.sunken,
              borderRadius: BorderRadius.circular(ZRadii.input - 4),
            ),
            child: Semantics(
              liveRegion: true,
              child: Txt(
                urgent,
                variant: TxtVariant.secondary,
                color: ZColors.ink,
              ),
            ),
          ),
      ]),
    );
  }

  Widget _bleeding(BleedingItem item) {
    final d = item.rec.data;
    final title = bleedingFacts(d);
    final day = formatDay(d.date);
    final note = d.note.trim(); // Sam's own words for the day → a Quote
    return PressableCard(
      clayEdge: true,
      onPressed: onPressed,
      semanticsLabel: _join([hideDate ? title : '$title. $day', note]),
      semanticsHint: 'timeline.opens_bleeding_day'.tr(),
      child: _Stack([
        GlyphLine(
          icon: 'droplet',
          clay: true,
          text: hideDate ? 'timeline.bleeding'.tr() : day,
        ),
        Txt(title, variant: TxtVariant.headline),
        if (note.isNotEmpty) Quote(note, maxLines: 2),
      ]),
    );
  }

  Widget _run(BleedingRunItem item) {
    final r = runSummary(item.days);
    final n = item.days.length;
    return PressableCard(
      clayEdge: true,
      onPressed: onPressed,
      semanticsLabel: _join([
        '${r.title}, ${r.range}',
        'timeline.days_logged'.tr(namedArgs: {'n': '$n'}),
        r.flows,
      ]),
      semanticsHint: 'timeline.shows_these_days'.tr(),
      child: _Stack([
        GlyphLine(
          icon: 'droplet',
          clay: true,
          text: 'timeline.run_top'.tr(namedArgs: {'range': r.range, 'n': '$n'}),
        ),
        Txt(r.title, variant: TxtVariant.headline),
        FactLine(parts: [r.flows]),
      ]),
    );
  }

  Widget _appointment(AppointmentItem item) {
    final a = item.rec.data;
    final when = formatRecordDate(a.date, item.precision);
    // The same title as in Profile, Charts and the report: the name she typed, else who she saw.
    final who = recordTitle(RecordKind.appointment, a);
    final told = a.told.trim();
    final toldLine = told.isNotEmpty
        ? 'timeline.i_was_told'.tr(namedArgs: {'told': told})
        : '';
    return PressableCard(
      onPressed: onPressed,
      semanticsLabel: _join([
        'timeline.appointment_a11y'.tr(namedArgs: {'who': who}),
        hideDate ? '' : when,
        toldLine,
      ]),
      semanticsHint: 'timeline.opens_appointment'.tr(),
      child: _Stack([
        GlyphLine(
          icon: 'calendar-days',
          text: hideDate ? 'timeline.appointment'.tr() : when,
        ),
        Txt(who, variant: TxtVariant.headline),
        if (toldLine.isNotEmpty)
          Txt(toldLine, variant: TxtVariant.secondary, maxLines: 2),
      ]),
    );
  }

  Widget _medicine(MedicineItem item) {
    final m = item.rec.data;
    final when = formatRecordDate(m.started, item.precision);
    final dates = medicineDates(
      m.started,
      item.precision,
      m.stopped,
      m.stoppedPrecision,
    );
    final name = _join([
      m.name.trim().isNotEmpty ? m.name.trim() : 'timeline.medicine'.tr(),
      m.dose?.trim() ?? '',
    ], ' ');
    final helped = (m.helped ?? '').isNotEmpty
        ? 'timeline.did_it_help'.tr(namedArgs: {'answer': m.helped!})
        : '';
    return PressableCard(
      onPressed: onPressed,
      semanticsLabel: _join([
        'timeline.medicine_a11y'.tr(namedArgs: {'name': name}),
        dates,
        helped,
      ]),
      semanticsHint: 'timeline.opens_medicine'.tr(),
      child: _Stack([
        GlyphLine(
          icon: 'pill',
          text: hideDate ? 'timeline.medicine'.tr() : when,
        ),
        Txt(name, variant: TxtVariant.headline),
        FactLine(parts: [dates, helped]),
      ]),
    );
  }

  // Health history: the kind she chose is the title ("Test or scan"), then what was done and what she was told
  // (the first two things she wrote, in her words).
  Widget _history(HistoryItem item) {
    final h = item.rec.data;
    final when = formatRecordDate(h.date, item.precision);
    final title = recordTitle(RecordKind.history, h);
    final said = [h.done, h.told, h.result]
        .map((t) => t.trim().split('\n').first)
        .where((t) => t.isNotEmpty)
        .take(2)
        .join(' · ');
    return PressableCard(
      onPressed: onPressed,
      semanticsLabel: _join([
        'timeline.history_a11y'.tr(namedArgs: {'what': title}),
        hideDate ? '' : when,
        said,
      ]),
      semanticsHint: 'timeline.opens_history'.tr(),
      child: _Stack([
        GlyphLine(
          icon: 'file-text',
          text: hideDate ? 'timeline.history'.tr() : when,
        ),
        Txt(title, variant: TxtVariant.headline),
        if (said.isNotEmpty)
          Txt(said, variant: TxtVariant.secondary, maxLines: 2),
      ]),
    );
  }
}

/// The card's column: 8 between lines.
class _Stack extends StatelessWidget {
  const _Stack(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(height: ZSpace.xs),
        children[i],
      ],
    ],
  );
}
