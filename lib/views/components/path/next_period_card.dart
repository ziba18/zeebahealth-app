// "Next period": when it might come, as a range, over a strip of days (owner, 22 Dec 2026: "I want to be able to
// predict when my period might be coming").
//
// Copied from: Flo's Home (the days to go as the one large line) and Clue's cycle history (one strip of days,
// bleeding as filled cells). Since 23 Dec 2026 in Lovable's arch on marble (kit/marble.dart). The strip is the one of period/cycle_strips.dart.
// Not copied: their fertile days and ovulation (never here), and a single date (this is always a range).
// Filled = days she logged. Outlined = estimated.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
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
    final split = n.hasEstimate && !n.later && n.daysToEarliest > 0;
    TextStyle words(double size) => ZFont.display.copyWith(
      fontSize: size,
      height: 1.2,
      letterSpacing: -0.4,
      color: ZColors.white,
    );
    return Column(
      key: const ValueKey('next-period'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: ZColors.surface,
            border: Border.all(color: ZColors.hairline),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Marble(
            opacity: 0.35,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 29, 18, 21),
                    decoration: BoxDecoration(
                      color: ZColors.hero,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(78),
                        bottom: Radius.circular(21),
                      ),
                    ),
                    child: Column(
                      children: [
                        Eyebrow(
                          'path.next'.tr(),
                          icon: 'calendar',
                          color: ZColors.white,
                        ),
                        const SizedBox(height: 12),
                        if (split)
                          Semantics(
                            label: _headline,
                            excludeSemantics: true,
                            child: Column(
                              children: [
                                Txt(
                                  'path.next_in_lead'.tr(),
                                  maxScale: 1.4,
                                  style: words(27),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Txt.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'path.next_in_range'.tr(
                                            namedArgs: {
                                              'from': '${n.daysToEarliest}',
                                              'to':
                                                  '${diffDays(n.today, n.latest!)}',
                                            },
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' ${'path.next_in_end'.tr()}',
                                          style: words(27),
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    maxScale: 1.4,
                                    style: words(42),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Txt(
                            _headline,
                            maxScale: 1.4,
                            textAlign: TextAlign.center,
                            style: words(30),
                          ),
                        const SizedBox(height: 8),
                        Txt(
                          _detail,
                          textAlign: TextAlign.center,
                          style: ZFont.regular.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            color: ZColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (n.lastStart != null && n.hasEstimate) ...[
                    const SizedBox(height: ZSpace.md),
                    _Strip(next: n),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ZSpace.sm),
        // Logging a period and the tracker are HERE, on Today: they were a row in Profile's tools, where nobody
        // looks for them (owner, 22 Dec 2026).
        if (actions) ...[
          if (watch && onMore != null)
            LineRow(
              label: 'path.watch_for'.tr(
                namedArgs: {'what': listWords(before.map(focusWord).toList())},
              ),
              caption: inWeek
                  ? 'path.this_week'.tr()
                  : 'path.from_day'.tr(
                      namedArgs: {'day': formatShortDate(from, YearMode.never)},
                    ),
              onPressed: onMore!,
            ),
          LineRow(
            key: const ValueKey('next-log-period'),
            label: 'path.log_period'.tr(),
            add: 'log.add'.tr(),
            onPressed: () => openLogDay(context, n.today),
          ),
          LineRow(
            key: const ValueKey('next-period-tracker'),
            label: 'period.title'.tr(),
            onPressed: () => openPeriodTracker(context, from: this.from),
          ),
        ],
      ],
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
            height: 38,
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
              key('path.key_logged'.tr(), cell(ZColors.data)),
              key('path.key_week'.tr(), cell(_weekFill)),
              key(
                'path.key_estimated'.tr(),
                cell(ZColors.surface, edge: ZColors.data),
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

Color get _weekFill => Color.lerp(ZColors.surface, ZColors.hero, 0.3)!;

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
              ? ZColors.data
              : week
              ? _weekFill
              : estimated
              ? ZColors.surface
              : ZColors.chartTrack,
      );
      if (estimated) {
        canvas.drawRRect(
          r.deflate(0.75),
          Paint()
            ..color = ZColors.data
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
