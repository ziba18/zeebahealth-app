// Port of rn_legacy/components/zeeba/kit-parts/DayChooser.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import 'controls.dart';
import 'kit_dates.dart';
import 'kit_haptics.dart';
import 'press_spring.dart';
import 'txt.dart';

/// Inline en-GB day picker (Monday-first month grid) for the "Today ▾" DatePill. Days after `max` (default
/// today) are disabled — symptoms and bleeding can't be logged in the future. Selected = accentTint + 2px
/// accent ring. Today has a 1.5px ink ring. No predictions, no colour coding.
class DayChooser extends StatefulWidget {
  const DayChooser({
    super.key,
    required this.value,
    required this.onChanged,
    this.max,
    this.min,
    this.month,
  });

  /// Date key ('2026-09-24'); may be empty.
  final String value;
  final ValueChanged<String> onChanged;

  /// Default: today.
  final String? max;
  final String? min;

  /// Month shown first when `value` is empty (any date key in it). Default: `max`'s month.
  final String? month;

  @override
  State<DayChooser> createState() => _DayChooserState();
}

class _DayChooserState extends State<DayChooser> {
  late int _y, _m0;

  String get _max => widget.max ?? kitTodayKey();

  @override
  void initState() {
    super.initState();
    final start = kitParseKey(
      widget.value.isNotEmpty ? widget.value : widget.month ?? _max,
    );
    _y = start.y;
    _m0 = start.m0;
  }

  void _shift(int n) => setState(() {
    final t = _m0 + n;
    _y = _y + (t / 12).floor();
    _m0 = ((t % 12) + 12) % 12;
  });

  @override
  Widget build(BuildContext context) {
    final max = _max;
    final today = kitTodayKey();
    final offset = kitFirstWeekdayOffset(_y, _m0);
    final days = kitDaysInMonth(_y, _m0);
    final maxYm = kitParseKey(max);
    final canNext = _y < maxYm.y || (_y == maxYm.y && _m0 < maxYm.m0);

    final cells = <int?>[
      ...List.filled(offset, null),
      for (var i = 1; i <= days; i++) i,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.xxs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ZIconButton(
                icon: 'chevron-left',
                label: 'kit.prev_month'.tr(),
                onPressed: () => _shift(-1),
              ),
              // Flexible: a long month name with large text must shrink (ellipsis), not overflow the row.
              Flexible(
                child: Txt(
                  '${kitMonthNames[_m0]} $_y',
                  variant: TxtVariant.headline,
                  header: true,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              if (canNext)
                ZIconButton(
                  icon: 'chevron-right',
                  label: 'kit.next_month'.tr(),
                  onPressed: () => _shift(1),
                )
              else
                const SizedBox(width: 44),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in kitWeekdayLetters)
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: Center(child: Txt(w, variant: TxtVariant.caption)),
                  ),
                ),
            ],
          ),
        ),
        for (var r = 0; r < cells.length ~/ 7; r++)
          Row(
            children: [
              for (final d in cells.sublist(r * 7, r * 7 + 7))
                Expanded(
                  child: d == null
                      ? const SizedBox(height: 44)
                      : _DayCell(
                          day: d,
                          dateKey: kitToKey(_y, _m0, d),
                          today: today,
                          selected: kitToKey(_y, _m0, d) == widget.value,
                          disabled:
                              kitToKey(_y, _m0, d).compareTo(max) > 0 ||
                              (widget.min != null &&
                                  kitToKey(_y, _m0, d).compareTo(widget.min!) <
                                      0),
                          onPressed: () {
                            KitHaptics.selection();
                            widget.onChanged(kitToKey(_y, _m0, d));
                          },
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.dateKey,
    required this.today,
    required this.selected,
    required this.disabled,
    required this.onPressed,
  });
  final int day;
  final String dateKey, today;
  final bool selected, disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isToday = dateKey == today;
    return PressSpring(
      scale: false,
      disabled: disabled,
      onPressed: onPressed,
      selected: selected,
      semanticsLabel: kitFormatDay(dateKey, alwaysYear: true),
      child: SizedBox(
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? ZColors.accentTint : null,
              border: selected
                  ? Border.all(color: ZColors.accent, width: 2)
                  : isToday
                  ? Border.all(color: ZColors.ink, width: 1.5)
                  : null,
            ),
            child: Opacity(
              opacity: disabled ? 0.5 : 1,
              child: Txt(
                '$day',
                style: (selected ? ZFont.semibold : ZFont.regular).copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: selected
                      ? ZColors.accent
                      : disabled
                      ? ZColors.ink3
                      : ZColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
