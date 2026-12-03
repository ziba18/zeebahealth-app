// One Notes card stands for consecutive bleeding days ("Period · 21–26 Aug"); this screen lists those days in ONE
// grouped card (clay edge once, a row per day, N8), each opening its own bleeding detail. Logged facts only — no
// cycle maths. Port of rn_legacy/components/zeeba/timeline/PeriodRun.tsx; state in PeriodRunBloc.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/period_run_bloc.dart';
import '../kit/kit.dart';
import 'entry_card.dart' show runSummary;
import 'grouped_rows.dart';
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
    final run = context.select((PeriodRunBloc b) => b.days);
    final back = ScreenBack(widget.from, onPressed: _back);
    if (run == null) {
      return ScreenLarge(
        title: 'timeline.period'.tr(),
        back: back,
        children: [EmptyState(message: 'timeline.run_gone'.tr())],
      );
    }
    final r = runSummary(run);
    final n = run.length;
    final days = n == 1
        ? 'timeline.n_day'.tr(namedArgs: {'n': '$n'})
        : 'timeline.n_days'.tr(namedArgs: {'n': '$n'});
    return ScreenLarge(
      title: r.title,
      subtitleChild: GlyphLine(
        icon: 'droplet',
        clay: true,
        text: [
          '${r.range} · $days',
          r.flows,
        ].where((p) => p.isNotEmpty).join(' · '),
      ),
      back: back,
      children: [
        Group(
          clayEdge: true,
          children: [
            for (final d in run)
              () {
                final day = formatDay(d.data.date);
                final facts = bleedingFacts(d.data);
                final note = d.data.note.trim(); // her own words, so a Quote
                return GroupRow(
                  label: day,
                  detail: facts,
                  quote: note.isEmpty ? null : note,
                  semanticsLabel: [
                    day,
                    facts,
                    note,
                  ].where((p) => p.isNotEmpty).join('. '),
                  onPressed: () =>
                      context.push(bleedingHref(d.data.date, from: r.title)),
                );
              }(),
          ],
        ),
      ],
    );
  }
}
