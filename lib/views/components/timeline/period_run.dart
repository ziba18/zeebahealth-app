// One row of Records stands for consecutive bleeding days ("Period · 21–26 Aug"); this page lists those days,
// each opening the log pages for that day. Logged facts only: no cycle maths. State in PeriodRunBloc.
//
// IT IS A PAGE OF THE LOG, as a saved entry's page is (timeline/entry_detail.dart): the log's title row, ONE grey
// card (log/log_parts.dart: a white tile with the drop, the days as its name, how many at its end) holding the
// white block of rows, one row a day ending in how heavy she said it was ("Add" where she did not say, "No
// bleeding" for a day she took off while the page was open: the page keeps its days), and the pinned "Done"
// pill. It covers the tab bar. Until 19 Dec 2026 it kept the older frame (a large title under the
// back arrow, a card with a coloured stripe down its edge, the tab bar showing): a tester met it one tap from
// the new rows and read it as another app's page. Nothing about what it shows changed.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/period_run_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../log/log_parts.dart';
import 'entry_card.dart' show runSummary;
import 'timeline_nav.dart';

class PeriodRunView extends StatefulWidget {
  const PeriodRunView({super.key, required this.from});
  final String from;

  @override
  State<PeriodRunView> createState() => _PeriodRunViewState();
}

class _PeriodRunViewState extends State<PeriodRunView> {
  late final PeriodRunBloc _bloc = context.read<PeriodRunBloc>();
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_onBloc);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onBloc());
  }

  @override
  void dispose() {
    _bloc.removeListener(_onBloc);
    super.dispose();
  }

  void _onBloc() {
    if (_bloc.gone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _back());
    }
  }

  void _back() {
    if (_left || !mounted) return;
    _left = true;
    goBack(context, widget.from);
  }

  @override
  Widget build(BuildContext context) {
    final shown = context.select((PeriodRunBloc b) => b.shown);
    // The days that have bleeding on her record, oldest first.
    final run = [
      for (final d in shown)
        if (d.rec != null) d.rec!,
    ];
    final back = ScreenBack(widget.from, onPressed: _back);
    if (run.isEmpty) {
      return ScreenLarge(
        title: 'timeline.period'.tr(),
        logHead: true,
        back: back,
        children: [EmptyState(message: 'timeline.run_gone'.tr())],
      );
    }
    final r = runSummary(run);
    final n = run.length;
    // How many days have bleeding. Once a day of the page has had its bleeding taken off, out of how many
    // rows: "6 days" over seven rows read as a miscount (a tester, 19 Dec 2026).
    final days = shown.length != n
        ? 'timeline.n_of_days'.tr(
            namedArgs: {'n': '$n', 'all': '${shown.length}'},
          )
        : n == 1
        ? 'timeline.n_day'.tr(namedArgs: {'n': '$n'})
        : 'timeline.n_days'.tr(namedArgs: {'n': '$n'});
    return ScreenLarge(
      // "Period", or "Spotting" when every day of it is spotting.
      title: r.title,
      logHead: true,
      back: back,
      footer: BigPill(
        key: const ValueKey('period-done'),
        label: 'timeline.done'.tr(),
        onPressed: _back,
      ),
      children: [
        LogCard(
          key: const ValueKey('period-card'),
          picture: ClayIconName.drop,
          // Its days, as the row in Records names it ("18–23 Sep"), and how many at the end.
          name: r.range,
          trailing: Txt(
            days,
            maxScale: 1.3,
            style: ZFont.regular.copyWith(
              fontSize: 16,
              height: 21 / 16,
              color: ZColors.ink2,
            ),
          ),
          child: LogRows(
            children: [
              for (final d in shown)
                if (d.rec == null)
                  _NoBleedingRow(d.date)
                else
                  _DayRow(d.rec!.data),
            ],
          ),
        ),
      ],
    );
  }
}

/// A day of the page that has no bleeding on her record any more (she took it off from here): it stays in
/// its place and says so, and a tap opens the log pages for that day, where it can be put back.
class _NoBleedingRow extends StatelessWidget {
  const _NoBleedingRow(this.date);
  final String date;

  @override
  Widget build(BuildContext context) => LogAskRow(
    key: ValueKey('period-day-$date'),
    icon: 'droplet',
    label: formatDay(date),
    value: 'timeline.day_no_bleeding'.tr(),
    onPressed: () => openLogDay(context, date),
  );
}

/// One day of the period: the day, and at the end how heavy she said it was ("Spotting" for a spotting day,
/// "Add" where she did not say). A tap opens the log pages for that day, the one place it is changed or
/// taken off. Words the older "Bleeding" form saved with the day are under the row, as she wrote them.
class _DayRow extends StatelessWidget {
  const _DayRow(this.d);
  final PeriodDayData d;

  @override
  Widget build(BuildContext context) {
    final note = d.note.trim();
    final row = LogAskRow(
      key: ValueKey('period-day-${d.date}'),
      icon: 'droplet',
      label: formatDay(d.date),
      value: dayBleedOf(d) == DayBleed.spotting
          ? 'log.bleeding_spotting'.tr()
          : (dayFlowOf(d) ?? ''),
      onPressed: () => openLogDay(context, d.date),
    );
    if (note.isEmpty) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        row,
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 56,
            end: 16,
            bottom: 14,
          ),
          child: Txt(
            '“${curly(note)}”',
            maxScale: 1.4,
            style: ZFont.regular.copyWith(
              fontSize: 15,
              height: 20 / 15,
              color: ZColors.ink2,
            ),
          ),
        ),
      ],
    );
  }
}
