// "Next period": when it might come, as a range, over a strip of days (owner, 22 Dec 2026: "I want to be able to
// predict when my period might be coming").
//
// Copied from: Flo's Home (the days to go as the one large line) and Clue's cycle history (one strip of days,
// bleeding as filled cells), in the grey card of the log pages. The strip is the one of period/cycle_strips.dart.
// Not copied: their fertile days and ovulation (never here), and a single date (this is always a range).
// Filled = days she logged. Outlined = estimated.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../log/log_parts.dart';
import '../timeline/timeline_nav.dart' show openLogDay, openPeriodTracker;
import 'path_words.dart';

class NextPeriodCard extends StatelessWidget {
  const NextPeriodCard({
    super.key,
    required this.next,
    this.before = const [],
    this.onMore,
    this.from = 'Today',
    this.actions = true,
  });
  final NextPeriod next;

  /// What she said comes in the run-up to a period: the row "Look out for …".
  final List<PathFocus> before;

  /// Opens her path. Null on the path itself.
  final VoidCallback? onMore;

  /// The page this card is on: what the period tracker's back button goes to.
  final String from;

  /// False straight after the first conversation: the only way on from there is into the app.
  final bool actions;

  String get _headline {
    final n = next;
    if (n.lastStart == null) return 'path.next_none'.tr();
    if (!n.hasEstimate) {
      return 'path.next_day'.tr(namedArgs: {'n': '${n.cycleDay}'});
    }
    if (n.later) return 'path.next_later'.tr();
    if (n.daysToEarliest <= 0) return 'path.next_now'.tr();
    return 'path.next_in'.tr(
      namedArgs: {
        'from': '${n.daysToEarliest}',
        'to': '${diffDays(n.today, n.latest!)}',
      },
    );
  }

  String get _detail {
    final n = next;
    if (n.lastStart == null) return 'path.next_none_d'.tr();
    if (!n.hasEstimate) {
      return (n.morePeriods == 1 ? 'path.next_more_one' : 'path.next_more').tr(
        namedArgs: {'n': '${n.morePeriods}'},
      );
    }
    final range = formatRange(n.earliest!, n.latest!);
    return n.from == NextPeriodFrom.told
        ? 'path.next_told'.tr(namedArgs: {'range': range})
        : 'path.next_logged'.tr(
            namedArgs: {'range': range, 'n': '${n.gaps.length}'},
          );
  }

  @override
  Widget build(BuildContext context) {
    final n = next;
    final from = n.weekBeforeFrom;
    final watch =
        before.isNotEmpty && from != null && !n.later && n.daysToEarliest > 0;
    final inWeek = watch && n.today.compareTo(from) >= 0;
    return LogCard(
      key: const ValueKey('next-period'),
      picture: ClayIconName.calendar,
      name: 'path.next'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt(
            _headline,
            maxScale: 1.4,
            style: ZFont.bold.copyWith(
              fontSize: 28,
              height: 34 / 28,
              letterSpacing: -0.4,
              color: ZColors.ink,
            ),
          ),
          const SizedBox(height: ZSpace.xxs),
          Txt(_detail, variant: TxtVariant.secondary),
          if (n.lastStart != null && n.hasEstimate) ...[
            const SizedBox(height: ZSpace.md),
            _Strip(next: n),
          ],
          // Logging a period and the tracker are HERE, on Today: they were a row in Profile's tools, where nobody
          // looks for them (owner, 22 Dec 2026).
          if (actions) ...[
            const SizedBox(height: ZSpace.md),
            LogRows(
              children: [
                if (watch && onMore != null)
                  LogAskRow(
                    icon: 'eye',
                    label: 'path.watch_for'.tr(
                      namedArgs: {
                        'what': listWords(before.map(focusWord).toList()),
                      },
                    ),
                    value: inWeek
                        ? 'path.this_week'.tr()
                        : 'path.from_day'.tr(
                            namedArgs: {
                              'day': formatShortDate(from, YearMode.never),
                            },
                          ),
                    onPressed: onMore!,
                  ),
                LogAskRow(
                  key: const ValueKey('next-log-period'),
                  icon: 'droplet',
                  label: 'path.log_period'.tr(),
                  value: '',
                  onPressed: () => openLogDay(context, n.today),
                ),
                LogAskRow(
                  key: const ValueKey('next-period-tracker'),
                  icon: 'calendar-days',
                  label: 'period.title'.tr(),
                  value: 'today.row_open'.tr(),
                  onPressed: () => openPeriodTracker(context, from: this.from),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The days from her last period to the end of the range.
class _Strip extends StatelessWidget {
  const _Strip({required this.next});
  final NextPeriod next;

  @override
  Widget build(BuildContext context) {
    final n = next;
    final end = n.today.compareTo(n.latest!) > 0 ? n.today : n.latest!;
    final days = math.min(diffDays(n.lastStart!, end) + 1, 75);
    Widget key(String word, Widget mark) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Flexible(child: Txt(word, variant: TxtVariant.caption, maxScale: 1.4)),
      ],
    );
    Widget cell(Color fill, {Color? edge}) => Container(
      width: 10,
      height: 14,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3),
        border: edge == null ? null : Border.all(color: edge, width: 1.5),
      ),
    );
    return Semantics(
      label: 'path.strip'.tr(
        namedArgs: {
          'start': formatDay(n.lastStart!),
          'range': formatRange(n.earliest!, n.latest!),
        },
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: CustomPaint(painter: _StripPainter(n, days)),
          ),
          const SizedBox(height: ZSpace.xxs),
          Row(
            children: [
              Txt(
                formatShortDate(n.lastStart!, YearMode.never),
                variant: TxtVariant.caption,
                maxScale: 1.2,
              ),
              const Spacer(),
              Txt(
                formatShortDate(end, YearMode.never),
                variant: TxtVariant.caption,
                maxScale: 1.2,
              ),
            ],
          ),
          const SizedBox(height: ZSpace.xs),
          Wrap(
            spacing: ZSpace.md,
            runSpacing: ZSpace.xxs,
            children: [
              key('path.key_logged'.tr(), cell(ZColors.clay)),
              key('path.key_week'.tr(), cell(_weekFill)),
              key(
                'path.key_estimated'.tr(),
                cell(ZColors.surface, edge: ZColors.clay),
              ),
              key(
                'path.key_today'.tr(),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: ZColors.ink,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color get _weekFill => Color.lerp(ZColors.surface, ZColors.data, 0.32)!;

class _StripPainter extends CustomPainter {
  _StripPainter(this.n, this.days);
  final NextPeriod n;
  final int days;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / days;
    final gap = math.min(2.0, step * 0.22);
    final h = size.height - 12;
    for (var i = 0; i < days; i++) {
      final d = addDays(n.lastStart!, i);
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * step + gap / 2, 0, step - gap, h),
        Radius.circular(math.min(4, (step - gap) / 2)),
      );
      final logged = n.bleeding.contains(d);
      final estimated =
          !logged &&
          d.compareTo(n.earliest!) >= 0 &&
          d.compareTo(n.latest!) <= 0;
      final week =
          !logged &&
          d.compareTo(n.weekBeforeFrom!) >= 0 &&
          d.compareTo(n.weekBeforeTo!) <= 0;
      canvas.drawRRect(
        r,
        Paint()
          ..color = logged
              ? ZColors.clay
              : week
              ? _weekFill
              : ZColors.surface,
      );
      if (estimated) {
        canvas.drawRRect(
          r.deflate(0.75),
          Paint()
            ..color = ZColors.clay
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      if (d == n.today) {
        canvas.drawCircle(
          Offset((i + 0.5) * step, size.height - 4),
          3.5,
          Paint()..color = ZColors.ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.n != n || old.days != days;
}
