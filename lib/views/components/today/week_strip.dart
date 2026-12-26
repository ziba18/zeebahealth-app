// The last seven days, under the greeting on Today (26 Dec 2026): a way back to any day of the week, and a look at
// what is on it.
//
// Copied from: Flo's Home (a row of seven days at the top, the weekday over the number, a filled circle for a
// period day) and Juno's and Medisafe's week rows (the same row, today ringed). Not copied: Flo's predicted and
// fertile days, and Medisafe's marks for a missed dose. An empty day is only a number: nothing here says she
// missed anything.
//
// Filled = bleeding logged, an outline in the same colour = spotting. The dot under a day is her highest pain
// number in the pain colours; a grey dot is a day with something else on it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.onDay});
  final List<StripDay> days;
  final ValueChanged<StripDay> onDay;

  @override
  Widget build(BuildContext context) => Row(
    key: const ValueKey('week-strip'),
    children: [
      for (final d in days)
        Expanded(
          child: _Day(day: d, today: d == days.last, onPressed: () => onDay(d)),
        ),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.today, required this.onPressed});
  final StripDay day;
  final bool today;
  final VoidCallback onPressed;

  String get _spoken => [
    today ? 'today.strip_today'.tr() : formatDay(day.date),
    if (day.pain != null)
      'today.strip_pain'.tr(namedArgs: {'n': '${day.pain}'}),
    if (day.bleed == DayBleed.bleeding) 'log.bleeding'.tr(),
    if (day.bleed == DayBleed.spotting) 'log.bleeding_spotting'.tr(),
    if (day.empty) 'today.strip_empty'.tr(),
  ].join('. ');

  @override
  Widget build(BuildContext context) {
    final p = parseKey(day.date);
    final weekday = DateTime.utc(p.y, p.m0 + 1, p.d).weekday % 7;
    final bleeding = day.bleed == DayBleed.bleeding;
    final ring = today
        ? ZColors.ink
        : day.bleed == DayBleed.spotting
        ? ZColors.clay
        : null;
    final pain = day.pain;
    return PressSpring(
      key: ValueKey('strip-${day.date}'),
      onPressed: () {
        KitHaptics.selection();
        onPressed();
      },
      semanticsLabel: _spoken,
      semanticsHint: day.empty ? 'today.strip_log'.tr() : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt(
              'today.strip_d$weekday'.tr(),
              maxLines: 1,
              maxScale: 1.2,
              style: (today ? ZFont.semibold : ZFont.regular).copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: today ? ZColors.ink : ZColors.ink2,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bleeding ? ZColors.clay : null,
                border: ring == null
                    ? null
                    : Border.all(color: ring, width: 1.6),
              ),
              child: Txt(
                '${p.d}',
                maxLines: 1,
                maxScale: 1.2,
                style: ZFont.rounded.copyWith(
                  fontSize: 17,
                  height: 22 / 17,
                  color: bleeding ? ZColors.onClay : ZColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pain != null
                    ? severityRamp[severityStep(pain)]
                    : day.note || day.answered
                    ? ZColors.borderStrong
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
