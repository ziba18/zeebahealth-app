// "Before and after" on Charts (26 Dec 2026): for a treatment with an exact start, her days with pain in the weeks
// before it beside the same number of days from the start.
//
// Copied from: Bearable's Experiments (the time before beside the time since, one bar under the other, the count at
// the end) in the rows of path/path_patterns_card.dart. Not copied: its percentage change, its "improved" and
// "worse", and its arrows. This page never says a treatment works, and says that other things change too.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../path/path_patterns_card.dart' show CountBar;

class BeforeAfterCard extends StatelessWidget {
  const BeforeAfterCard({super.key, required this.rows});

  /// Not empty. The three newest are drawn.
  final List<BeforeAfter> rows;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('before-after'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Txt('before_after.title'.tr(), variant: TxtVariant.title, header: true),
      const SizedBox(height: ZSpace.xxs),
      Txt('before_after.lead'.tr(), variant: TxtVariant.secondary),
      const SizedBox(height: ZSpace.sm),
      for (final r in rows.take(3)) _Treatment(r),
      const SizedBox(height: ZSpace.sm),
      Txt('before_after.note'.tr(), variant: TxtVariant.caption),
    ],
  );
}

class _Treatment extends StatelessWidget {
  const _Treatment(this.r);
  final BeforeAfter r;

  static String _days(int n) =>
      (n == 1 ? 'dashboards.day' : 'dashboards.days').tr(
        namedArgs: {'n': '$n'},
      );

  @override
  Widget build(BuildContext context) {
    // One side far better logged than the other: the two bars cannot be set against each other, and it says so.
    final a = r.before.recorded, b = r.after.recorded;
    final uneven = a * 2 <= b || b * 2 <= a;
    Widget side(String key, SideCount s, Color color) => CountBar(
      label: key.tr(namedArgs: {'range': formatRange(s.from, s.to)}),
      // Not "7 of 43 days": a day she did not log is not a day without pain.
      count: _days(s.painDays),
      share: s.painDays / r.days,
      color: color,
    );
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ZColors.hairline)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(
              r.medicine.data.name.trim(),
              style: ZFont.semibold.copyWith(
                fontSize: 16,
                height: 21 / 16,
                color: ZColors.ink,
              ),
            ),
            Txt(
              'before_after.started'.tr(
                namedArgs: {'day': formatDay(r.medicine.data.started)},
              ),
              variant: TxtVariant.secondary,
            ),
            const SizedBox(height: ZSpace.sm),
            side('before_after.before', r.before, ZColors.ink3),
            const SizedBox(height: ZSpace.sm),
            side('before_after.after', r.after, ZColors.hero),
            const SizedBox(height: ZSpace.sm),
            Txt(
              'before_after.strong'.tr(
                namedArgs: {
                  'a': '${r.before.strongDays}',
                  'b': '${r.after.strongDays}',
                },
              ),
              variant: TxtVariant.secondary,
            ),
            Txt(
              (uneven ? 'before_after.uneven' : 'before_after.recorded').tr(
                namedArgs: {'a': '$a', 'b': '$b'},
              ),
              variant: TxtVariant.caption,
            ),
          ],
        ),
      ),
    );
  }
}
