// Calendar → tap a day: that day's entries (no per-card date — the sheet title is the day), then "Add a note for
// this day" and "Add bleeding" ("Edit bleeding" when the day is already logged). The parent closes this sheet
// before navigating or opening another sheet (one sheet at a time).
// Port of rn_legacy/components/zeeba/timeline/DaySheet.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'entry_card.dart';

class DaySheet extends StatefulWidget {
  const DaySheet({
    super.key,
    required this.day,
    required this.items,
    required this.onClose,
    required this.onOpenItem,
    required this.onLog,
  });

  /// Date key, or null when closed.
  final String? day;
  final List<FeedItem> items;
  final VoidCallback onClose;
  final ValueChanged<FeedItem> onOpenItem;

  /// Opens the log page for the day (pain, bleeding, a note).
  final ValueChanged<String> onLog;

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
    return ZSheet(
      visible: widget.day != null,
      onClose: widget.onClose,
      title: key != null ? formatDay(key) : '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_items.isEmpty)
            Txt('timeline.day_nothing'.tr(), variant: TxtVariant.secondary)
          else
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const SizedBox(height: ZSpace.sm),
              EntryCard(
                item: _items[i],
                hideDate: true,
                onPressed: () => widget.onOpenItem(_items[i]),
              ),
            ],
          if (key != null && !future) ...[
            const SizedBox(height: ZSpace.sm + ZSpace.xs),
            // One button (18 Dec 2026): the log page for this day holds pain, bleeding and a note. It used to be
            // two buttons here, a note and bleeding, each opening a sheet of its own.
            Button(
              variant: ButtonVariant.secondary,
              icon: 'plus',
              label: 'timeline.day_log'.tr(),
              onPressed: () => widget.onLog(key),
            ),
          ],
        ],
      ),
    );
  }
}
