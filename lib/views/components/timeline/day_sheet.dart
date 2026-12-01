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
    required this.onAddNote,
    required this.onLogBleeding,
  });

  /// Date key, or null when closed.
  final String? day;
  final List<FeedItem> items;
  final VoidCallback onClose;
  final ValueChanged<FeedItem> onOpenItem;
  final ValueChanged<String> onAddNote;
  final ValueChanged<String> onLogBleeding;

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
    final bleedingLogged = _items.any((i) => i is BleedingItem);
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
            Button(
              variant: ButtonVariant.secondary,
              icon: 'pencil',
              label: 'timeline.day_add_note'.tr(),
              onPressed: () => widget.onAddNote(key),
            ),
            const SizedBox(height: ZSpace.xs),
            Button(
              variant: ButtonVariant.secondary,
              icon: 'droplet',
              label: bleedingLogged
                  ? 'timeline.day_edit_bleeding'.tr()
                  : 'timeline.add_bleeding'.tr(),
              onPressed: () => widget.onLogBleeding(key),
            ),
          ],
        ],
      ),
    );
  }
}
