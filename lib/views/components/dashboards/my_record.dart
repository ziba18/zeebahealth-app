// The "My record" block of the Charts page (15 Dec 2026): the second dashboard the owner approved on 14 Dec
// (Miro frame 7, design/dashboards "My record"), under the "Last 12 weeks" block:
//   how long her record is and the highest pain number she entered,
//   days with pain one column a month, stacked by the pain number entered (this month paler: not finished),
//   pain days that stopped her beside pain days that did not,
//   her appointments, each with the outcome she ticked.
// Counted by the shared `buildDashRecord`. Counts of her own entries only: no prediction, score or percentage,
// and a part with nothing in it is not drawn.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/record_detail_bloc.dart' show isUpcoming;
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../timeline/timeline_nav.dart' show openRecord;
import 'dash_tiles.dart';

TextStyle _s(double size, {TextStyle base = ZFont.regular, Color? color}) =>
    base.copyWith(fontSize: size, height: 1.25, color: color ?? ZColors.ink);

String _month(String key, {bool year = false}) {
  final p = parseKey(key.length == 7 ? '$key-01' : key);
  final m = monthNames[p.m0].substring(0, 3);
  return year ? '$m ${p.y}' : m;
}

class MyRecord extends StatelessWidget {
  const MyRecord({super.key, required this.r, required this.appointments});
  final DashRecord r;

  /// Her appointments, any order; the four newest are shown.
  final List<Rec<AppointmentData>> appointments;

  @override
  Widget build(BuildContext context) {
    final appts = [...appointments]
      ..sort((a, b) => b.data.date.compareTo(a.data.date));
    if (r.months.isEmpty && appts.isEmpty) return const SizedBox.shrink();
    const gap = SizedBox(height: ZSpace.xs);
    final top = r.highest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Txt(
          'dashboards.record_title'.tr(),
          variant: TxtVariant.title,
          header: true,
        ),
        if (r.first.isNotEmpty)
          Txt(
            'dashboards.record_since'.tr(
              namedArgs: {'date': formatDay(r.first)},
            ),
            variant: TxtVariant.secondary,
          ),
        const SizedBox(height: ZSpace.sm),
        if (r.daysOnRecord > 0)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Hero(days: r.daysOnRecord)),
                if (top != null) ...[
                  const SizedBox(width: ZSpace.xs),
                  Expanded(
                    child: _Highest(top: top, days: r.highestDays),
                  ),
                ],
              ],
            ),
          ),
        if (r.months.isNotEmpty) ...[gap, MonthColumnsTile(months: r.months)],
        if (r.painDays > 0) ...[
          gap,
          SplitBarTile(total: r.painDays, stopped: r.stoppedDays),
        ],
        if (appts.isNotEmpty) ...[
          gap,
          AppointmentsTile(appointments: appts.take(4).toList()),
        ],
      ],
    );
  }
}

/// "On record for 171 days": white words on the burgundy-to-raspberry tile of the Highlights dashboard.
class _Hero extends StatelessWidget {
  const _Hero({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'dashboards.on_record_a11y'.tr(namedArgs: {'days': dashDays(days)}),
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ZRadii.row),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: DashColors.hero,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt(
              'dashboards.on_record'.tr(),
              maxScale: 1.2,
              style: _s(13.5, base: ZFont.medium, color: ZColors.white),
            ),
            const SizedBox(height: 6),
            Txt(
              dashDays(days),
              maxScale: 1.2,
              style: ZFont.roundedBold.copyWith(
                fontSize: 30,
                height: 34 / 30,
                color: ZColors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "9/10, highest pain entered, on 8 days".
class _Highest extends StatelessWidget {
  const _Highest({required this.top, required this.days});
  final num top;
  final int days;

  @override
  Widget build(BuildContext context) => DashTile(
    title: 'dashboards.highest_title'.tr(),
    a11y: 'dashboards.highest_a11y'.tr(
      namedArgs: {'n': jsNum(top), 'days': dashDays(days)},
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Txt(
          '${jsNum(top)}/10',
          maxScale: 1.2,
          style: ZFont.roundedBold.copyWith(
            fontSize: 30,
            height: 34 / 30,
            color: ZColors.ink,
          ),
        ),
        Txt(
          'dashboards.highest_on'.tr(namedArgs: {'days': dashDays(days)}),
          maxScale: 1.2,
          style: _s(12, color: ZColors.ink2),
        ),
      ],
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label, {this.pale = false});
  final Color color;
  final String label;
  final bool pale;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Opacity(
        opacity: pale ? 0.45 : 1,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(width: 6),
      Txt(label, maxScale: 1.2, style: _s(11.5, color: ZColors.ink2)),
    ],
  );
}

/// Days with pain, one column a month, stacked by the pain number entered (1 to 3 at the bottom, 7 to 10 on
/// top), the month's count of days over each column. The month in progress is paler.
class MonthColumnsTile extends StatelessWidget {
  const MonthColumnsTile({super.key, required this.months, this.height = 170});
  final List<DashMonth> months;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) return const SizedBox.shrink();
    final most = months.fold(1, (a, m) => m.total > a ? m.total : a);
    final colours = DashColors.bands;
    String band(int i) => 'dashboards.band'.tr(
      namedArgs: {
        'lo': '${dashBandRanges[i].$1}',
        'hi': '${dashBandRanges[i].$2}',
      },
    );
    Widget column(DashMonth m) {
      final tall = (height * m.total / most).clamp(6.0, height);
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Txt('${m.total}', maxScale: 1, style: _s(12, base: ZFont.medium)),
          const SizedBox(height: 3),
          Opacity(
            opacity: m.inProgress ? 0.45 : 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                height: tall,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 2; i >= 0; i--)
                      if (m.bands[i] > 0)
                        Expanded(
                          flex: m.bands[i],
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 1.5),
                            color: colours[i],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Txt(
            _month(m.month),
            maxScale: 1,
            style: _s(11, base: ZFont.medium, color: ZColors.ink2),
          ),
        ],
      );
    }

    return DashTile(
      title: 'dashboards.months_title'.tr(),
      a11y: [
        for (final m in months)
          'dashboards.months_a11y'.tr(
            namedArgs: {
              'month': monthNames[parseKey('${m.month}-01').m0],
              'days': dashDays(m.total),
            },
          ),
      ].join(' '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (var i = 0; i < 3; i++) _Key(colours[i], band(i)),
              if (months.any((m) => m.inProgress))
                _Key(colours[1], 'dashboards.month_open'.tr(), pale: true),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: height + 44,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final m in months)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: column(m),
                    ),
                  ),
                // Fewer than six months: the columns keep their width and stand at the start.
                for (var i = months.length; i < 6; i++) const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Pain that stopped me": of her days with pain, how many she said got in the way of something, and how many
/// did not. One bar in two parts, a count at each end.
class SplitBarTile extends StatelessWidget {
  const SplitBarTile({super.key, required this.total, required this.stopped});
  final int total;
  final int stopped;

  @override
  Widget build(BuildContext context) {
    if (total <= 0) return const SizedBox.shrink();
    final not = total - stopped;
    Widget part(int n, Color c) => Expanded(
      flex: n,
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
    return DashTile(
      title: 'dashboards.split_title'.tr(),
      trailing: 'dashboards.split_range'.tr(),
      a11y: 'dashboards.split_a11y'.tr(
        namedArgs: {
          'total': dashDays(total),
          'stopped': '$stopped',
          'not': '$not',
        },
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Txt(
                  'dashboards.split_stopped'.tr(),
                  maxScale: 1.2,
                  style: _s(
                    12,
                    base: ZFont.medium,
                    color: DashColors.raspberry,
                  ),
                ),
              ),
              Txt(
                dashDays(total),
                maxScale: 1.2,
                style: _s(16, base: ZFont.semibold),
              ),
              Expanded(
                child: Txt(
                  'dashboards.split_not'.tr(),
                  maxScale: 1.2,
                  textAlign: TextAlign.end,
                  style: _s(12, color: ZColors.ink2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (stopped > 0) part(stopped, DashColors.raspberry),
              if (stopped > 0 && not > 0) const SizedBox(width: 3),
              if (not > 0) part(not, DashColors.beforeBar),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Txt(
                '$stopped',
                maxScale: 1.2,
                style: _s(12, base: ZFont.medium, color: DashColors.raspberry),
              ),
              Txt('$not', maxScale: 1.2, style: _s(12, color: ZColors.ink2)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Her appointments, newest first: who she saw, the month, and the outcome she ticked as a pill ("No outcome
/// entered" when she ticked none). Her own answers, listed; never judged.
class AppointmentsTile extends StatelessWidget {
  const AppointmentsTile({super.key, required this.appointments});
  final List<Rec<AppointmentData>> appointments;

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: ZColors.surface,
            borderRadius: BorderRadius.circular(ZRadii.row),
            border: Border.all(color: ZColors.hairline),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'dashboards.appts_title'.tr(),
                  maxScale: 1.2,
                  header: true,
                  style: _s(13.5, base: ZFont.medium),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < appointments.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _ApptRow(appointments[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ApptRow extends StatelessWidget {
  const _ApptRow(this.rec);
  final Rec<AppointmentData> rec;

  @override
  Widget build(BuildContext context) {
    final a = rec.data;
    final who = a.who.trim().isNotEmpty
        ? a.who.trim()
        : (a.seenBy ?? 'today.appt_fallback'.tr());
    final outcome = (a.outcomes ?? const <String>[]).firstOrNull;
    final when = a.date.isEmpty ? '' : _month(a.date, year: true);
    // A visit that has not happened yet has no outcome to enter: say it is coming up (18 Dec 2026).
    final pill =
        outcome ??
        (isUpcoming(a)
            ? 'dashboards.appt_upcoming'.tr()
            : 'dashboards.appt_no_outcome'.tr());
    return PressSpring(
      to: 0.98,
      onPressed: () =>
          openRecord(context, 'appointments', rec.id, from: 'Charts'),
      semanticsLabel: '$who. $when. $pill',
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.6 : 1, child: child),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: DashColors.tag,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            ZIcon('calendar', size: 18, color: DashColors.burgundy),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(
                    who,
                    maxScale: 1.2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _s(13, base: ZFont.medium),
                  ),
                  if (when.isNotEmpty)
                    Txt(
                      when,
                      maxScale: 1.2,
                      style: _s(11.5, color: ZColors.ink2),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: outcome == null ? ZColors.ink : DashColors.pill,
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                ),
                child: Txt(
                  pill,
                  maxScale: 1.2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _s(
                    11.5,
                    base: ZFont.medium,
                    color: outcome == null ? ZColors.surface : ZColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
