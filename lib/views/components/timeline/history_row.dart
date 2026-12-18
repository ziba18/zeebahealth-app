// One line of the Records list (and of a day opened from the calendar): what was recorded at the start, its
// day and its pain number at the end.
//
// Copied from the Records page ChatGPT and Lovable each designed on 18 Dec 2026 after the owner said of the old
// list of cards "it's too many scattered long list. I want to have a feel, like a chat history from ChatGPT":
// her words on one line that cuts off, then quiet grey text and the number in the data colour. No box, no line
// and no arrow, as in a chat history (Lovable `.history-row`). Under "Today" and "Yesterday" the day is the
// label over the rows, so the row gives the time instead.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'entry_card.dart' show runSummary, timeOfNote;

/// What one row says. `kind` is the word a screen reader starts with; `when` is the day (or, with `dated`
/// false, the time of a note); `pain` is the number she gave, if any.
typedef HistoryLine = ({
  String kind,
  String title,
  String when,
  num? pain,
  bool pending,
  String hint,
});

HistoryLine historyLine(ListItem item, {required bool dated}) {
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
        // Her own words first (apostrophes curled for display only). A number saved without words says where
        // it was, or what it is.
        title: words.isNotEmpty
            ? curly(words)
            : zones.isNotEmpty
            ? zones
            : kind,
        when: dated ? formatDay(s.date) : timeOfNote(rec, s.date),
        pain: pain,
        pending: rec.pending,
        hint: 'timeline.opens_note'.tr(),
      );
    case BleedingItem(:final rec):
      return (
        kind: 'timeline.bleeding'.tr(),
        title: bleedingFacts(rec.data),
        when: dated ? formatDay(rec.data.date) : '',
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_bleeding_day'.tr(),
      );
    case BleedingRunItem(:final days):
      final r = runSummary(days);
      return (
        kind: 'timeline.bleeding'.tr(),
        title: r.title,
        // A run of days always names its days: "18–23 Sep · 6 days".
        when: 'timeline.run_top'.tr(
          namedArgs: {'range': r.range, 'n': '${days.length}'},
        ),
        pain: null,
        pending: false,
        hint: 'timeline.shows_these_days'.tr(),
      );
    case AppointmentItem(:final rec):
      return (
        kind: 'timeline.appointment'.tr(),
        title: recordTitle(RecordKind.appointment, rec.data),
        when: dated ? formatRecordDate(rec.data.date, item.precision) : '',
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
        when: dated ? formatRecordDate(m.started, item.precision) : '',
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
        when: dated ? formatRecordDate(rec.data.date, item.precision) : '',
        pain: null,
        pending: rec.pending,
        hint: 'timeline.opens_history'.tr(),
      );
  }
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({
    super.key,
    required this.item,
    required this.onPressed,
    this.dated = true,
    this.last = false,
  });

  final ListItem item;
  final VoidCallback onPressed;

  /// False where the day is already over the rows ("Today", "Yesterday", a day opened from the calendar).
  final bool dated;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = historyLine(item, dated: dated);
    final pain = l.pain;
    final hasEnd = l.when.isNotEmpty || pain != null || l.pending;
    return PlainRow(
      title: l.title,
      last: last,
      divider: false,
      chevron: false,
      onPressed: onPressed,
      semanticsLabel: [
        if (l.kind != l.title) l.kind,
        l.title,
        l.when,
        if (pain != null)
          'timeline.out_of_10'.tr(namedArgs: {'n': jsNum(pain)}),
        if (l.pending) 'timeline.pending_a11y'.tr(),
      ].where((t) => t.isNotEmpty).join('. '),
      semanticsHint: l.hint,
      trailing: !hasEnd
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Saved on this phone, not sent yet: a small clock, and the words for a screen reader.
                if (l.pending) ...[
                  ZIcon('clock', size: 14, color: ZColors.ink2),
                  const SizedBox(width: ZSpace.xxs),
                ],
                Flexible(
                  child: Txt.rich(
                    TextSpan(
                      children: [
                        if (l.when.isNotEmpty) TextSpan(text: l.when),
                        if (l.when.isNotEmpty && pain != null)
                          const TextSpan(text: ' · '),
                        if (pain != null) ...[
                          TextSpan(text: '${'timeline.pain_word'.tr()} '),
                          TextSpan(
                            text: '${jsNum(pain)}/10',
                            style: TextStyle(
                              color: ZColors.data,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    variant: TxtVariant.caption,
                    color: ZColors.ink2,
                    maxLines: 1,
                    maxScale: 1.4,
                  ),
                ),
              ],
            ),
    );
  }
}
