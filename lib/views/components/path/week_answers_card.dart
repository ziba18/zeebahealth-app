// "Your week" (owner, 23 Dec 2026: a weekly chart of the daily answers, so they give something back within days).
// It shows from the first answer: one row for each thing she tracks, a bar a day for the last seven days, and the
// count beside the week before. Counts of her own answers only: no average, no cause, nothing about missed days.
// Look: the rows of "Your patterns" under it (Lovable's C3 page in C5's colours, kit/marble.dart): same words,
// same count at the end, same blue and track.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'path_words.dart';

class WeekAnswersBlock extends StatelessWidget {
  const WeekAnswersBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final path = context.watch<PathBloc>();
    final today = todayKey();
    final rows = buildWeekAnswers(path.tracks, path.checks, today);
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: const ValueKey('week-answers'),
      padding: const EdgeInsets.only(bottom: ZSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt('path.week_title'.tr(), variant: TxtVariant.title, header: true),
          Txt(
            'path.week_dates'.tr(
              namedArgs: {
                'from': formatShortDate(addDays(today, -6), YearMode.never),
                'to': formatShortDate(today, YearMode.never),
              },
            ),
            variant: TxtVariant.secondary,
          ),
          const SizedBox(height: ZSpace.xs),
          for (final r in rows) _Row(r, today),
          const SizedBox(height: ZSpace.sm),
          Txt('path.week_note'.tr(), variant: TxtVariant.caption),
        ],
      ),
    );
  }
}

String _count(int n, int days) => days == 1
    ? 'path.n_of_day'.tr(namedArgs: {'n': '$n'})
    : 'path.n_of_days'.tr(namedArgs: {'n': '$n', 'days': '$days'});

class _Row extends StatelessWidget {
  const _Row(this.r, this.today);
  final WeekAnswers r;
  final String today;

  static const _height = 44.0;

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
    final name = ownTrackerName(r.id) ?? 'path.p_${r.id}'.tr();
    final before = r.daysBefore == 0
        ? null
        : 'path.week_before'.tr(
            namedArgs: {'count': _count(r.highBefore, r.daysBefore)},
          );
    return Semantics(
      container: true,
      label: [
        '$name: ${_count(r.high, r.days)}',
        ?before,
        for (final (i, d) in days.indexed)
          if (r.levels[i] != null)
            '${formatDay(d)}: ${trackLevel(r.id, r.levels[i]!)}',
      ].join('. '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: ZColors.hairline)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Txt(
                    name,
                    style: ZFont.semibold.copyWith(
                      fontSize: 16,
                      height: 21 / 16,
                      color: ZColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
                Txt(
                  _count(r.high, r.days),
                  style: ZFont.semibold.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    color: ZColors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (before != null) Txt(before, variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, d) in days.indexed)
                  Expanded(
                    child: _Day(date: d, level: r.levels[i], id: r.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One day: a bar as tall as her answer (the lowest answer is a low bar, not nothing). A day without an answer has
/// its letter alone.
class _Day extends StatelessWidget {
  const _Day({required this.date, required this.level, required this.id});
  final String date;
  final int? level;
  final String id;

  @override
  Widget build(BuildContext context) {
    final p = date.split('-').map(int.parse).toList();
    final l = level;
    return Column(
      children: [
        SizedBox(
          height: _Row._height,
          child: l == null
              ? null
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 22,
                    height: _Row._height * (l.clamp(0, 3) + 1) / 4,
                    decoration: BoxDecoration(
                      color: l >= highFrom(id)
                          ? ZColors.hero
                          : Color.lerp(ZColors.surface, ZColors.hero, 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 5),
        Txt(
          weekdayLetters[DateTime.utc(p[0], p[1], p[2]).weekday - 1],
          variant: TxtVariant.caption,
          maxScale: 1.3,
        ),
      ],
    );
  }
}
