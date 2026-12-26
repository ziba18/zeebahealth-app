// "Your year" on Charts (26 Dec 2026): twelve months, a dot a day, in the colour of her highest pain number, or her
// bleeding days, or her answers for anything she tracks, with the row of names over it.
//
// Copied from: Daylio's "Year in Pixels" (one square a day, a row of letters for the months, the colour of the
// day's mood, a key under it). Not copied: its months run across and its days down (thirty-one rows would be the
// height of the phone), its mood faces, and its averages. A day with nothing logged is a pale dot, a day still to
// come is not drawn.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../path/path_words.dart' show trackLevel, trackName;

class YearCard extends StatefulWidget {
  const YearCard({super.key, required this.year});
  final YearDots year;

  @override
  State<YearCard> createState() => _YearCardState();
}

class _YearCardState extends State<YearCard> {
  static const _pain = 'pain', _bleed = 'bleeding';

  /// What the dots show: pain, bleeding, or something she tracks. Null until she chooses: the first that has days.
  String? _chosen;

  /// What there is to choose from: a tracker is here once it has an answer.
  List<String> get _all => [
    _pain,
    _bleed,
    for (final id in {
      for (final m in widget.year.months.reversed) ...m.answers.keys,
    })
      id,
  ];

  static String _days(int n) => (n == 1 ? 'dashboards.day' : 'dashboards.days')
      .tr(namedArgs: {'n': '$n'});

  @override
  Widget build(BuildContext context) {
    final y = widget.year;
    final all = _all;
    final what = all.contains(_chosen)
        ? _chosen!
        : y.painDays > 0 || all.length == 2 && y.bleedingDays == 0
        ? _pain
        : y.bleedingDays > 0
        ? _bleed
        : all.last;
    final bleeding = what == _bleed;
    final track = what == _pain || bleeding ? null : what;
    final sentence = track == null
        ? (bleeding ? 'year.sum_bleeding' : 'year.sum_pain').tr(
            namedArgs: {'days': _days(bleeding ? y.bleedingDays : y.painDays)},
          )
        : yearAnswersSentence(y, track);
    final spoken = [
      for (final m in y.months)
        if ((track != null
                ? m.answers[track]?.length ?? 0
                : bleeding
                ? m.bleeding.length
                : m.painDays)
            case final n when n > 0)
          '${monthNames[m.month0]}: ${_days(n)}',
    ].join('. ');
    return ZCard(
      key: const ValueKey('year-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt('year.title'.tr(), variant: TxtVariant.groupLabel),
          const SizedBox(height: ZSpace.xxs),
          Txt(sentence, variant: TxtVariant.body),
          const SizedBox(height: ZSpace.sm),
          if (all.length == 2)
            SegmentedControl<String>(
              semanticsLabel: 'year.switch'.tr(),
              options: [
                SegmentOption(_pain, 'log.pain'.tr()),
                SegmentOption(_bleed, 'log.bleeding'.tr()),
              ],
              value: what,
              onChanged: (v) => setState(() => _chosen = v),
            )
          else
            // Wraps: every name is in sight, none is off the card's edge.
            ChipGroup.single(
              key: const ValueKey('year-what'),
              semanticsLabel: 'year.switch'.tr(),
              options: [
                ChipOption(_pain, label: 'log.pain'.tr()),
                ChipOption(_bleed, label: 'log.bleeding'.tr()),
                for (final id in all.skip(2))
                  ChipOption(id, label: trackName(id)),
              ],
              value: what,
              onChanged: (v) => setState(() => _chosen = v ?? _chosen),
            ),
          const SizedBox(height: ZSpace.md),
          Semantics(
            label: '$sentence $spoken.',
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: YearRows(year: y, bleeding: bleeding, track: track),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          Wrap(
            spacing: ZSpace.md,
            runSpacing: 6,
            children: track != null
                ? yearAnswersKey(track)
                : bleeding
                ? [
                    _Key(ZColors.clay, 'log.bleeding'.tr()),
                    _Key(
                      ZColors.clay,
                      'log.bleeding_spotting'.tr(),
                      ring: true,
                    ),
                    _Key(ZColors.chartTrack, 'year.nothing'.tr()),
                  ]
                : [
                    for (var s = 0; s < 5; s++)
                      _Key(
                        severityRamp[s],
                        '${painMixRanges[s].$1}–${painMixRanges[s].$2}',
                      ),
                    _Key(ZColors.chartTrack, 'year.nothing'.tr()),
                  ],
          ),
        ],
      ),
    );
  }
}

/// "Tired or worn out on 6 of 41 days": her answers to one thing over the twelve months.
String yearAnswersSentence(YearDots y, String track) {
  final given = y.answersFor(track).toList();
  return 'year.sum_answers'.tr(
    namedArgs: {
      'what': ownTrackerName(track) ?? 'path.p_$track'.tr(),
      'count': given.length == 1
          ? 'path.n_of_day'.tr(
              namedArgs: {'n': given.first >= highFrom(track) ? '1' : '0'},
            )
          : 'path.n_of_days'.tr(
              namedArgs: {
                'n': '${given.where((l) => l >= highFrom(track)).length}',
                'days': '${given.length}',
              },
            ),
    },
  );
}

/// For a screen reader: how many days of each month have an answer.
String yearAnswersSpoken(YearDots y, String track) => [
  for (final m in y.months)
    if (m.answers[track]?.length case final n?)
      '${monthNames[m.month0]}: '
          '${(n == 1 ? 'dashboards.day' : 'dashboards.days').tr(namedArgs: {'n': '$n'})}',
].join('. ');

/// What the dots of one tracked thing mean.
List<Widget> yearAnswersKey(String track) => [
  for (var l = 0; l < 4; l++) _Key(_levelColor(l), trackLevel(track, l)),
  _Key(ZColors.chartTrack, 'year.no_answer'.tr()),
];

/// The months, a row each. On Charts' "Your year" and in the sheet of one thing she tracks.
class YearRows extends StatelessWidget {
  const YearRows({
    super.key,
    required this.year,
    this.bleeding = false,
    this.track,
  });
  final YearDots year;
  final bool bleeding;
  final String? track;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, m) in year.shown.indexed)
        _MonthRow(
          month: m,
          bleeding: bleeding,
          track: track,
          upTo: i == year.shown.length - 1 ? parseKey(todayKey()).d : m.days,
        ),
    ],
  );
}

/// Her answer, 0 to 3, pale to strong. Blue, as her daily answers are in "Your week"; the lowest is an answer too, so
/// it is darker than a day without one.
Color _levelColor(int level) => Color.lerp(
  ZColors.surface,
  ZColors.hero,
  const [0.28, 0.5, 0.75, 1.0][level.clamp(0, 3)],
)!;

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.month,
    required this.bleeding,
    required this.track,
    required this.upTo,
  });
  final YearMonth month;
  final bool bleeding;

  /// Something she tracks, in place of pain and bleeding.
  final String? track;

  /// The last day drawn: today in the month that holds it.
  final int upTo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 17,
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: Txt(
            monthNames[month.month0].substring(0, 3),
            maxLines: 1,
            maxScale: 1.1,
            style: ZFont.regular.copyWith(
              fontSize: 13,
              height: 16 / 13,
              color: ZColors.ink2,
            ),
          ),
        ),
        Expanded(
          child: CustomPaint(
            size: const Size(double.infinity, 17),
            painter: _Dots(month, bleeding, track, upTo),
          ),
        ),
      ],
    ),
  );
}

class _Dots extends CustomPainter {
  const _Dots(this.month, this.bleeding, this.track, this.upTo);
  final YearMonth month;
  final bool bleeding;
  final String? track;
  final int upTo;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 31;
    final r = math.min(step * 0.42, 6.5);
    final fill = Paint();
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = ZColors.clay;
    for (var d = 1; d <= upTo; d++) {
      final c = Offset((d - 0.5) * step, size.height / 2);
      if (track != null) {
        final level = month.answers[track]?[d];
        fill.color = level == null ? ZColors.chartTrack : _levelColor(level);
        canvas.drawCircle(c, level == null ? r * 0.62 : r, fill);
        continue;
      }
      if (bleeding && month.bleeding[d] == false) {
        canvas.drawCircle(c, r - 0.7, ring);
        continue;
      }
      final pain = month.pain[d];
      final on = bleeding ? month.bleeding[d] == true : pain != null;
      fill.color = !on
          ? ZColors.chartTrack
          : bleeding
          ? ZColors.clay
          : severityRamp[severityStep(pain!)];
      canvas.drawCircle(c, on ? r : r * 0.62, fill);
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      old.month != month ||
      old.bleeding != bleeding ||
      old.track != track ||
      old.upTo != upTo;
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label, {this.ring = false});
  final Color color;
  final String label;
  final bool ring;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ring ? null : color,
          border: ring ? Border.all(color: color, width: 1.4) : null,
        ),
      ),
      const SizedBox(width: 6),
      Txt(label, variant: TxtVariant.caption),
    ],
  );
}
