// One line of the Records list (and of a day opened from the calendar): the title of what was recorded, and
// nothing else.
//
// THIS ROW IS A COPY OF CHATGPT'S OWN LIST OF CHATS, NOT A DESIGN. The owner, 18 Dec 2026, of the version before
// it (her words at the start of a row; a time, the word "pain" and a coloured number at its end; a label every
// few rows): "Do you understand the meaning of copy? When I say copied like ChatGPT, I mean copied exactly like
// ChatGPT's UI for showing the text. It looks so scattered and overwhelming. When I say copy from something, I
// mean exactly copy paste." So the sizes below were measured that evening in her own browser, on the list of
// chats at the side of chatgpt.com (the list under "Recents"):
//   - ONE small grey label over the whole list: 14 / 18, medium weight, in a box 36 high, 4 under it. No label
//     for each stretch of time;
//   - then one row per chat, 36 high and 1 apart: the title alone, 14 / 20, regular weight, at 80% of the text
//     colour, on ONE line that is cut at the end of the row. Nothing at the end of the row: no date, no time,
//     no number, no arrow, no line under it;
//   - the row under a finger has a light fill with corners of 8 that reaches 10 past the words at the start
//     and 8 at the end, and its words go to the full text colour.
// Do not add to a row. What is ours, because a list of chats does not have it:
//   - the title. A chat has a short name; a note is a sentence or three. The row shows the first sentence of
//     her words, and at most 60 characters of it, cut between words: a little more than a line of ChatGPT's
//     list holds.
//     A pain number saved without words is "Pain 6/10" and where it was; a period is "Period" and its days.
//   - the day, the pain number and "not sent yet" are still read out by a screen reader, and a small clock
//     stays at the end of a row that is waiting to be sent. The day and the number are on the entry's own
//     page, in the search box ("24 Sep", "Thursday") and on the calendar.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'entry_card.dart' show runSummary;

// ChatGPT's list of chats, as measured (see the top comment).
const double _rowHeight = 36;
const double _rowGap = 1;
const double _labelHeight = 36;
const double _labelGap = 4;
const double _fillStart = 10;
const double _fillEnd = 8;
const double _fillRadius = 8;
const int _titleMax = 60;

final _sentenceEnd = RegExp(r'[.!?…](\s|$)|\n');
final _looseEnd = RegExp(r'[\s,;:–-]+$');

/// Her words as the title of a row: the first sentence, and no more than [max] characters of it, cut between
/// words (with "…" where a sentence was cut short). The whole note is on its own page.
String titleFromWords(String words, {int max = _titleMax}) {
  final text = words.trim();
  final end = _sentenceEnd.firstMatch(text);
  var title = (end == null ? text : text.substring(0, end.start)).trim();
  // Words that begin with a full stop ("...ow") have no first sentence: keep them as they are.
  if (title.isEmpty) title = text;
  if (title.length <= max) return title;
  final space = title.lastIndexOf(' ', max);
  final head = title.substring(0, space > max ~/ 2 ? space : max);
  return '${head.replaceFirst(_looseEnd, '')}…';
}

/// What one row says. `title` is all that is drawn. `kind` is the word a screen reader starts with, `when` the
/// day (for a period, how many days) and `pain` the number she gave: those are read out, not drawn.
typedef HistoryLine = ({
  String kind,
  String title,
  String when,
  num? pain,
  bool pending,
  String hint,
});

HistoryLine historyLine(ListItem item) {
  switch (item) {
    case SymptomItem(:final rec):
      final s = rec.data;
      final words = firstLine(s);
      final pain = worstOf(s) ?? typicalOf(s);
      final zones = (s.zones ?? const <String>[]).join(', ');
      final kind = s.source == 'voice'
          ? 'timeline.voice_note'.tr()
          : s.source == 'quick' || (words.isEmpty && pain != null)
          ? 'timeline.rough_day'.tr()
          : 'timeline.note'.tr();
      return (
        kind: kind,
        // Her own words first (apostrophes curled for display only). A number saved without words is the
        // number and where it was.
        title: words.isNotEmpty
            ? titleFromWords(curly(words))
            : pain != null
            ? joinFacts(['${'log.pain'.tr()} ${jsNum(pain)}/10', zones])
            : zones.isNotEmpty
            ? zones
            : kind,
        when: formatDay(s.date),
        pain: pain,
        pending: rec.pending,
        hint: 'timeline.opens_note'.tr(),
      );
    case BleedingItem(:final rec):
      return (
        kind: 'timeline.bleeding'.tr(),
        title: bleedingFacts(rec.data),
        when: formatDay(rec.data.date),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_bleeding_day'.tr(),
      );
    case BleedingRunItem(:final days):
      final r = runSummary(days);
      return (
        kind: 'timeline.bleeding'.tr(),
        // A run of days is one row, named by its days: "Period · 18–23 Sep".
        title: joinFacts([r.title, r.range]),
        when: 'timeline.run_days'.tr(namedArgs: {'n': '${days.length}'}),
        pain: null,
        pending: false,
        hint: 'timeline.shows_these_days'.tr(),
      );
    case AppointmentItem(:final rec):
      return (
        kind: 'timeline.appointment'.tr(),
        title: recordTitle(RecordKind.appointment, rec.data),
        when: formatRecordDate(rec.data.date, item.precision),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_appointment'.tr(),
      );
    case MedicineItem(:final rec):
      final m = rec.data;
      final name = [
        m.name.trim().isNotEmpty ? m.name.trim() : 'timeline.medicine'.tr(),
        m.dose?.trim() ?? '',
      ].where((p) => p.isNotEmpty).join(' ');
      return (
        kind: 'timeline.medicine'.tr(),
        title: name,
        when: formatRecordDate(m.started, item.precision),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_medicine'.tr(),
      );
    case HistoryItem(:final rec):
      return (
        kind: 'timeline.history'.tr(),
        // "Test or scan · Ultrasound": the kind, then what she said was done, so two tests can be told apart.
        // What she was told and the result stay inside the entry, where they are framed as what she was told.
        title: joinFacts([
          recordTitle(RecordKind.history, rec.data),
          rec.data.done.trim().split('\n')[0],
        ]),
        when: formatRecordDate(rec.data.date, item.precision),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_history'.tr(),
      );
  }
}

/// The one label over the list ("Newest first"), as ChatGPT's "Recents" is over its chats.
class HistoryLabel extends StatelessWidget {
  const HistoryLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: _labelGap),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _labelHeight),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Txt(
          text,
          header: true,
          maxLines: 1,
          style: ZFont.medium.copyWith(
            fontSize: 14,
            height: 18 / 14,
            color: ZColors.ink2,
          ),
        ),
      ),
    ),
  );
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({super.key, required this.item, required this.onPressed});

  final ListItem item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = historyLine(item);
    final pain = l.pain;
    return Padding(
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: PressSpring(
        onPressed: onPressed,
        scale: false,
        semanticsLabel: [
          if (l.kind != l.title) l.kind,
          l.title,
          l.when,
          if (pain != null)
            'timeline.out_of_10'.tr(namedArgs: {'n': jsNum(pain)}),
          if (l.pending) 'timeline.pending_a11y'.tr(),
        ].where((t) => t.isNotEmpty).join('. '),
        semanticsHint: l.hint,
        builder: (context, pressed, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            // The fill reaches past the words on both sides, into the page's margin, as ChatGPT's does: the
            // words stay in line with the label and the page's title.
            Positioned(
              left: -_fillStart,
              right: -_fillEnd,
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pressed ? ZColors.sunken : null,
                  borderRadius: BorderRadius.circular(_fillRadius),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Txt(
                        l.title,
                        maxLines: 1,
                        style: ZFont.regular.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          color: pressed
                              ? ZColors.ink
                              : ZColors.ink.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                    // Saved on this phone, not sent yet: a small clock (and the words, for a screen reader).
                    if (l.pending) ...[
                      const SizedBox(width: ZSpace.xs),
                      ZIcon('clock', size: 14, color: ZColors.ink2),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
