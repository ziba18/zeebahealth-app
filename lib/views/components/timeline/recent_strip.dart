// "Last 14 days" strip above the Notes list: one cell per day, shaded by that day's strongest "at worst" score
// (severity ramp, digit always shown so colour is never the only signal). Days with a note but no score show a
// dot; days with nothing stay empty. Descriptive only. Port of rn_legacy/components/zeeba/timeline/RecentStrip.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

const _maxDays = 14;
const _minDays = 7;

/// Narrowest a day cell may get before the strip drops to fewer days (digit stays legible).
const _minCell = 22.0;
const _letters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

typedef _Cell = ({String key, String letter, num? worst, bool noted});

List<_Cell> _cells(List<Rec<SymptomData>> symptoms, int days) {
  final today = todayKey();
  final byDay = <String, List<SymptomData>>{};
  for (final s in symptoms) {
    byDay.putIfAbsent(s.data.date, () => []).add(s.data);
  }
  return [
    for (var i = days - 1; i >= 0; i--)
      () {
        final key = addDays(today, -i);
        final p = parseKey(key);
        final mine = byDay[key] ?? const <SymptomData>[];
        final scores = mine.map(worstOf).whereType<num>().toList();
        return (
          key: key,
          letter: _letters[DateTime.utc(p.y, p.m0 + 1, p.d).weekday % 7],
          worst: scores.isEmpty ? null : scores.reduce((a, b) => a > b ? a : b),
          noted: mine.isNotEmpty,
        );
      }(),
  ];
}

class RecentStrip extends StatelessWidget {
  const RecentStrip({super.key, required this.symptoms, this.flush = false});
  final List<Rec<SymptomData>> symptoms;
  final bool flush;

  String _days(int n) => n == 1
      ? 'timeline.n_day'.tr(namedArgs: {'n': '$n'})
      : 'timeline.n_days'.tr(namedArgs: {'n': '$n'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: flush ? 0 : ZSpace.lg),
      child: ZCard(
        padding: const EdgeInsets.all(ZSpace.md),
        child: LayoutBuilder(
          builder: (context, box) {
            // Narrow screens / big text: show the last 7 days instead of squeezing 14 cells.
            final days = box.maxWidth > 0 && box.maxWidth < _maxDays * _minCell
                ? _minDays
                : _maxDays;
            final cells = _cells(symptoms, days);
            final noteDays = cells.where((c) => c.noted).length;
            final label = 'timeline.strip_a11y'.tr(
              namedArgs: {'days': '$days', 'notes': _days(noteDays)},
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Txt(
                      'timeline.strip_title'.tr(namedArgs: {'n': '$days'}),
                      variant: TxtVariant.groupLabel,
                    ),
                    const SizedBox(width: ZSpace.sm),
                    Expanded(
                      child: Txt(
                        noteDays == 0
                            ? 'timeline.strip_none'.tr()
                            : 'timeline.strip_with_notes'.tr(
                                namedArgs: {'days': _days(noteDays)},
                              ),
                        variant: TxtVariant.secondary,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpace.sm),
                Semantics(
                  image: true,
                  label: label,
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      for (var i = 0; i < cells.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(child: _StripCell(cells[i])),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StripCell extends StatelessWidget {
  const _StripCell(this.c);
  final _Cell c;

  @override
  Widget build(BuildContext context) {
    final sev = c.worst != null ? severityColor(c.worst!) : null;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.8,
          child: Container(
            decoration: BoxDecoration(
              color: sev?.bg ?? ZColors.canvas,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: sev?.bg ?? ZColors.hairline),
            ),
            alignment: Alignment.center,
            child: sev != null
                ? Txt(
                    jsNum(c.worst!),
                    variant: TxtVariant.caption,
                    color: sev.fg,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  )
                : c.noted
                ? Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: ZColors.ink2,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Txt(
          c.letter,
          variant: TxtVariant.caption,
          color: ZColors.ink3,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }
}
