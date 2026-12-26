// Calendar → tap a day: that day's entries (the sheet title is the day), then one button, "Log this day". The
// parent closes this sheet before navigating or opening another sheet (one sheet at a time).
// The entries are the app's own grey list (records/grouped_rows.dart: a grey card, a row for each entry
// with the Records title of that entry and an arrow at its end), as Profile's lists and the questions for
// the GP are. Until 19 Dec 2026 they were the Records list's bare lines of small text: in a sheet, with
// nothing around them, a tester did not read them as something to press. Records' own list is not touched
// by this: it stays ChatGPT's list of chats (history_row.dart).
// Port of rn_legacy/components/zeeba/timeline/DaySheet.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../path/path_words.dart' show trackLevel, trackName;
import '../records/grouped_rows.dart';
import '../today/medicines_today.dart' show MedicineTicks;
import 'history_row.dart';

class DaySheet extends StatefulWidget {
  const DaySheet({
    super.key,
    required this.day,
    required this.items,
    required this.onClose,
    required this.onOpenItem,
    required this.onLog,
    required this.onAnswers,
  });

  /// Date key, or null when closed.
  final String? day;
  final List<FeedItem> items;
  final VoidCallback onClose;
  final ValueChanged<FeedItem> onOpenItem;

  /// Opens the log page for the day (pain, bleeding, a note).
  final ValueChanged<String> onLog;

  /// Opens the log pages on that day's daily answers.
  final ValueChanged<String> onAnswers;

  @override
  State<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<DaySheet> {
  // Keep the last day (and its items) while the sheet animates closed.
  late String? _shown = widget.day;
  late List<FeedItem> _items = widget.items;

  @override
  void didUpdateWidget(DaySheet old) {
    super.didUpdateWidget(old);
    if (widget.day != null) {
      _shown = widget.day;
      _items = widget.items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = widget.day ?? _shown;
    final future = key != null && key.compareTo(todayKey()) > 0;
    // Her daily answers and the medicines she ticks are on this phone, not in her records: this sheet is where a
    // past day's are seen and put right (26 Dec 2026).
    final path = context.watch<PathBloc>();
    final given = key == null ? const <String, int>{} : path.day(key);
    final answers = [
      for (final id in path.tracks)
        if (given[id] != null)
          '${trackName(id)}: ${trackLevel(id, given[id]!)}',
    ];
    final medicines = key == null || future
        ? const <Rec<MedicineData>>[]
        : path.medicinesOn(key);
    return ZSheet(
      visible: widget.day != null,
      onClose: widget.onClose,
      // The round close and the one black button: Juno's small sheets, as on the log pages.
      roundClose: true,
      title: key != null ? formatDay(key) : '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_items.isEmpty && answers.isEmpty)
            Txt('timeline.day_nothing'.tr(), variant: TxtVariant.secondary)
          else
            Group(
              children: [
                for (final item in _items)
                  GroupRow(
                    key: ValueKey('day-row-${item.key}'),
                    // The sheet's title is the day: a row does not say it again.
                    label: dayRowTitle(item),
                    detail: historyLine(item).pending
                        ? 'timeline.pending'.tr()
                        : null,
                    onPressed: () => widget.onOpenItem(item),
                  ),
                if (answers.isNotEmpty && key != null)
                  GroupRow(
                    key: const ValueKey('day-row-answers'),
                    label: 'timeline.day_answers'.tr(),
                    detail: answers.join(' · '),
                    onPressed: () => widget.onAnswers(key),
                  ),
              ],
            ),
          if (medicines.isNotEmpty) ...[
            const SizedBox(height: ZSpace.md),
            Txt(
              'timeline.day_medicines'.tr(),
              variant: TxtVariant.groupLabel,
              header: true,
            ),
            const SizedBox(height: ZSpace.xs),
            MedicineTicks(medicines: medicines, date: key!),
          ],
          if (key != null && !future) ...[
            const SizedBox(height: ZSpace.sm + ZSpace.xs),
            // One button (18 Dec 2026): the log page for this day holds pain, bleeding and a note. It used to be
            // two buttons here, a note and bleeding, each opening a sheet of its own.
            BigPill(
              label: 'timeline.day_log'.tr(),
              onPressed: () => widget.onLog(key),
            ),
          ],
        ],
      ),
    );
  }
}
