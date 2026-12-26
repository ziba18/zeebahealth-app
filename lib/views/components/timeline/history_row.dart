// One line of the Records list: the title of what was recorded, and nothing else. (A day opened from the
// calendar lists the same titles in the app's grey list card: day_sheet.dart.)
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
//   - the title. A chat has a short name; an entry has none, so its title is made here, in plain words, and it
//     says what the entry is (two test agents, 19 Dec 2026: a row did not say what kind of thing it was, and a
//     pain number was missing from a row that had words):
//       a pain number      "Pain 6/10 · Cramps all evening" (her first sentence, at most 60 characters of it,
//                          cut between words), or "Pain 6/10 · Lower tummy" when she wrote nothing
//       a note             her first sentence
//       a period           "Period · 18–23 Sep"; one day of bleeding "Bleeding, medium · Wed 23 Sep" or
//                          "Spotting · Sat 12 Sep" (a day by itself is never "Period started" or "Period
//                          ended": a tester met "Period ended · Medium" on a lone day, 19 Dec 2026). In a
//                          day's own sheet, under that day as its title, it is "Bleeding, medium" alone
//       an appointment     "Appointment · GP surgery"
//       a treatment        "Treatment · Naproxen 500 mg"
//       a test or result   "Test or scan · Ultrasound"; "Told to me by a doctor · " and the first words
//                          she wrote down, so two of them can be told apart
//     A period and a bleeding day are named by their days because the days are what they are.
//   - in the results of a search, a row whose title does not hold the word she typed has her own words
//     from that word on after the title ("Appointment · Hospital clinic · bleeding since March…"), on the
//     same one line. (19 Dec 2026, a tester: "bleeding" found an appointment and the row did not say why.)
//     A period is found as a whole, and its row says which day held the word ("Period · 18–23 Sep · heavy
//     on Sun 20 Sep"): it is never shown as a piece of itself.
//   - WHEN the rest happened is not in a row. The small bar at the top of the page names the stretch of time
//     of the row under it as the list scrolls ("Previous 7 days", "August": pages/timeline/timeline_screen.dart),
//     the day is on the entry's own page, in the search box ("24 Sep", "Thursday") and on the calendar.
//   - the day, the pain number and "not sent yet" are read out by a screen reader, and a small clock stays at
//     the end of a row that is waiting to be sent.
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

/// What one row says. `title` is all that is drawn in Records. `kind` is what the entry is ("Pain",
/// "Treatment") and `name` her own name or words for it, without the kind: Today's list draws those two on two
/// lines. `when` is the day (for a period, how many days) and `pain` the number she gave: read out, not drawn.
typedef HistoryLine = ({
  String kind,
  String title,
  String name,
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
      // "Pain" when it holds a number, "Note" when it is words: what Today and the entry's own page call it.
      final kind = (pain != null ? 'log.pain' : 'timeline.note').tr();
      // Her own words (apostrophes curled for display only), else where it was.
      final name = words.isNotEmpty ? titleFromWords(curly(words)) : zones;
      return (
        kind: kind,
        // The number first, then her words: "Pain 6/10 · Cramps all evening". A note is her words alone.
        title: pain != null
            ? joinFacts(['$kind ${jsNum(pain)}/10', name])
            : name.isNotEmpty
            ? name
            : kind,
        name: name,
        when: formatDay(s.date),
        pain: pain,
        pending: rec.pending,
        hint: 'timeline.opens_note'.tr(),
      );
    case BleedingItem(:final rec):
      // One day of bleeding by itself: what she logged about it ("Bleeding, medium", "Spotting"), never
      // "Period started" or "Period ended", which are about a run of days.
      final flow = dayFlowOf(rec.data);
      final what = dayBleedOf(rec.data) == DayBleed.spotting
          ? 'log.bleeding_spotting'.tr()
          : [
              'log.bleeding'.tr(),
              if (flow != null) flow.toLowerCase(),
            ].join(', ');
      return (
        kind: 'timeline.bleeding'.tr(),
        // Named by its day, as a period is by its days: "Bleeding, medium · Wed 23 Sep".
        title: joinFacts([what, formatDay(rec.data.date)]),
        name: what,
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
        name: r.range,
        when: 'timeline.run_days'.tr(namedArgs: {'n': '${days.length}'}),
        pain: null,
        pending: false,
        hint: 'timeline.shows_these_days'.tr(),
      );
    case AppointmentItem(:final rec):
      final kind = 'timeline.appointment'.tr();
      // Who she saw. (With nothing said the shared title is the kind itself.)
      final who = recordTitle(RecordKind.appointment, rec.data);
      return (
        kind: kind,
        title: joinFacts([kind, if (who != kind) who]),
        name: who == kind ? '' : who,
        when: formatRecordDate(rec.data.date, item.precision),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_appointment'.tr(),
      );
    case MedicineItem(:final rec):
      final m = rec.data;
      final kind = 'timeline.medicine'.tr();
      final name = [
        m.name.trim(),
        m.dose?.trim() ?? '',
      ].where((p) => p.isNotEmpty).join(' ');
      return (
        kind: kind,
        title: joinFacts([kind, name]),
        name: name,
        when: formatRecordDate(m.started, item.precision),
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_medicine'.tr(),
      );
    case HistoryItem(:final rec):
      // "Test or scan · Ultrasound": the kind, then what she said was done, so two tests can be told apart.
      // With nothing under "done" (as for "Told to me by a doctor"), the first words she wrote down: the
      // kind in front of them says whose words they are.
      final h = rec.data;
      final said = [
        h.done,
        h.told,
        h.result,
      ].map((t) => t.trim()).firstWhere((t) => t.isNotEmpty, orElse: () => '');
      final title = joinFacts([
        recordTitle(RecordKind.history, h),
        if (said.isNotEmpty) titleFromWords(curly(said)),
      ]);
      return (
        kind: 'timeline.history'.tr(),
        title: title,
        name: title,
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

/// What an entry is called in a day's own sheet (the calendar), under that day as the sheet's title: its
/// Records title, and for a day of bleeding "Bleeding, medium" without the day a second time.
String dayRowTitle(FeedItem item) {
  final line = historyLine(item);
  return item is BleedingItem ? line.name : line.title;
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({
    super.key,
    required this.item,
    required this.onPressed,
    this.search = '',
  });

  final ListItem item;
  final VoidCallback onPressed;

  /// What she typed in the search box, when this row is one of its results ('' otherwise). A row whose title
  /// does not hold the word has her own words from that word on after the title, on the same line.
  final String search;

  @override
  Widget build(BuildContext context) {
    final line = historyLine(item);
    final it = item;
    var found = '';
    if (search.trim().isNotEmpty) {
      if (it is FeedItem) {
        found = searchSnippet(it, search, line.title);
      } else if (it is BleedingRunItem) {
        // A period is found as a whole (shared `searchFeed`): the row says which of its days held the
        // word, "Period · 18–23 Sep · heavy on Sun 20 Sep".
        final why = searchRunReason(it, search, line.title);
        if (why != null) {
          found = why.words.isNotEmpty
              ? why.words
              : 'timeline.found_on'.tr(
                  namedArgs: {'what': why.what, 'day': formatDay(why.day)},
                );
        }
      }
    }
    // One line: a long title gives way, or the word she looked for is the part that is cut off.
    final long = found.isNotEmpty && line.title.length > 26;
    final cut = long ? line.title.lastIndexOf(' ', 24) : -1;
    final title = joinFacts([
      long && cut > 8 ? '${line.title.substring(0, cut)}…' : line.title,
      if (found.isNotEmpty) curly(found),
    ]);
    final HistoryLine l = title == line.title
        ? line
        : (
            kind: line.kind,
            title: title,
            name: line.name,
            when: line.when,
            pain: line.pain,
            pending: line.pending,
            hint: line.hint,
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: PressSpring(
        onPressed: onPressed,
        scale: false,
        // The title already says what it is and, for pain, the number; the day follows unless the title
        // ends with it.
        semanticsLabel: [
          l.title,
          if (!l.title.endsWith(l.when)) l.when,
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
