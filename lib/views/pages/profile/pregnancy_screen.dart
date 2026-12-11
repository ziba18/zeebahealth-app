// The pregnancy tool (11 Dec 2026): Profile → Tools → Pregnancy, and a pill on Today while it is on.
// Set-up: "I know my due date" or "Work it out from my last period" (40 weeks from its first day: estimated,
// and worded so). Then: which week she is in, how far through, the due date, and the two things the app is
// for: note a symptom, add an appointment. State: PregnancyBloc (this phone only).
// No advice and nothing about the baby: Zeeba Health keeps her record, it is not a pregnancy guide.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/about_bloc.dart';
import '../../../blocs/capture_bloc.dart';
import '../../../blocs/pregnancy_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../components/kit/kit.dart';

/// "5 weeks, 1 day" / "12 weeks".
String gestationWords(Gestation g) {
  final w = (g.weeks == 1 ? 'pregnancy.week_one' : 'pregnancy.week_other').tr(
    namedArgs: {'n': '${g.weeks}'},
  );
  if (g.days == 0) return w;
  final d = (g.days == 1 ? 'pregnancy.day_one' : 'pregnancy.day_other').tr(
    namedArgs: {'n': '${g.days}'},
  );
  return '$w, $d';
}

/// "Due around 17 Aug 2027" (estimated) / "Due 17 Aug 2027" (her own date).
String dueWords(String due, {required bool estimated}) =>
    (estimated ? 'pregnancy.due_around' : 'pregnancy.due_on').tr(
      namedArgs: {'day': formatDay(due, YearMode.always)},
    );

enum _Setup { none, due, lastPeriod }

class PregnancyScreen extends StatefulWidget {
  const PregnancyScreen({super.key});

  @override
  State<PregnancyScreen> createState() => _PregnancyScreenState();
}

class _PregnancyScreenState extends State<PregnancyScreen> {
  _Setup _setup = _Setup.none;
  String _picked = '';
  bool _confirmOff = false;

  /// She said the pregnancy ended in a loss: the page shows a few kind words and nothing to set up.
  bool _loss = false;

  // The count goes, and so does "Pregnancy" as her life stage, so Today never offers to count weeks again.
  // Her notes and appointments are untouched.
  void _endedInLoss(PregnancyBloc bloc) {
    bloc.clear();
    final about = context.read<AboutBloc>();
    if (about.lifeStage == 'Pregnancy') {
      about.set(gender: about.gender, ageGroup: about.ageGroup);
    }
    setState(() {
      _confirmOff = false;
      _setup = _Setup.none;
      _picked = '';
      _loss = true;
    });
  }

  void _choose(_Setup s) => setState(() {
    _setup = _setup == s ? _Setup.none : s;
    _picked = '';
  });

  void _save(PregnancyBloc bloc) {
    if (_picked.isEmpty) return;
    if (_setup == _Setup.due) {
      bloc.setDue(_picked);
    } else {
      bloc.setFromLastPeriod(_picked);
    }
    setState(() {
      _setup = _Setup.none;
      _picked = '';
    });
    showToast('pregnancy.saved'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<PregnancyBloc>();
    final today = todayKey();
    final g = bloc.gestation;
    return ScreenLarge(
      grouped: true,
      title: 'pregnancy.title'.tr(),
      back: ScreenBack('profile.title'.tr()),
      children: [
        if (bloc.isOn && g != null) ...[
          _Count(g: g, due: bloc.due!, estimated: bloc.estimated),
          const SizedBox(height: ZSpace.md),
          Row(
            spacing: ZSpace.xs,
            children: [
              Expanded(
                child: Button(
                  label: 'pregnancy.add_symptom'.tr(),
                  icon: 'pencil',
                  variant: ButtonVariant.secondary,
                  onPressed: () => context.read<CaptureBloc>().openCapture(
                    const CaptureOptions(mode: CaptureMode.type),
                  ),
                ),
              ),
              Expanded(
                child: Button(
                  label: 'pregnancy.add_appointment'.tr(),
                  icon: 'calendar',
                  variant: ButtonVariant.secondary,
                  onPressed: () => context.pushNamed(
                    RouteNames.recordDetail,
                    pathParameters: {
                      'kind': kindInfo[RecordKind.appointment]!.slug,
                      'id': 'new',
                    },
                    queryParameters: {'from': 'Profile'},
                  ),
                ),
              ),
            ],
          ),
        ] else if (bloc.isOn) ...[
          // The date she gave is more than 40 weeks away or well past: say so, and let her fix it below.
          ZCard(tone: CardTone.sunken, child: Txt('pregnancy.date_off'.tr())),
        ] else if (_loss) ...[
          // Plain words, no picture, no celebration, nothing to tap that she has to deal with now.
          ZCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ZSpace.sm,
              children: [
                Txt(
                  'pregnancy.loss_title'.tr(),
                  variant: TxtVariant.title,
                  header: true,
                ),
                Txt('pregnancy.loss_body'.tr()),
                Txt('pregnancy.loss_support'.tr(), color: ZColors.ink2),
                Txt(
                  'pregnancy.loss_urgent'.tr(),
                  variant: TxtVariant.secondary,
                ),
              ],
            ),
          ),
        ] else ...[
          Txt('pregnancy.lede'.tr(), color: ZColors.ink2),
        ],
        if (!_loss || bloc.isOn) ...[
          const SizedBox(height: ZSpace.xl),
          Txt(
            (bloc.isOn ? 'pregnancy.change' : 'pregnancy.set_up').tr(),
            variant: TxtVariant.groupLabel,
            header: true,
          ),
          const SizedBox(height: ZSpace.xs),
          Wrap(
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [
              ZChip(
                label: 'pregnancy.know_due'.tr(),
                selected: _setup == _Setup.due,
                role: ChipRole.radio,
                onPressed: () => _choose(_Setup.due),
              ),
              ZChip(
                label: 'pregnancy.from_period'.tr(),
                selected: _setup == _Setup.lastPeriod,
                role: ChipRole.radio,
                onPressed: () => _choose(_Setup.lastPeriod),
              ),
            ],
          ),
          if (_setup != _Setup.none) ...[
            const SizedBox(height: ZSpace.sm),
            Txt(
              (_setup == _Setup.due
                      ? 'pregnancy.pick_due'
                      : 'pregnancy.pick_period')
                  .tr(),
              variant: TxtVariant.caption,
            ),
            const SizedBox(height: ZSpace.xs),
            ZCard(
              child: DayChooser(
                key: ValueKey(_setup),
                value: _picked,
                // A due date is ahead (up to 40 weeks, a little behind if she is overdue); a last period is
                // behind (up to 40 weeks and the same margin).
                min: _setup == _Setup.due
                    ? addDays(today, -pregnancyOverdueDays)
                    : addDays(today, -(pregnancyDays + pregnancyOverdueDays)),
                max: _setup == _Setup.due
                    ? addDays(today, pregnancyDays)
                    : today,
                onChanged: (k) => setState(() => _picked = k),
              ),
            ),
            if (_picked.isNotEmpty && _setup == _Setup.lastPeriod) ...[
              const SizedBox(height: ZSpace.sm),
              Txt(
                'pregnancy.estimate_line'.tr(
                  namedArgs: {
                    'day': formatDay(
                      dueFromLastPeriod(_picked),
                      YearMode.always,
                    ),
                  },
                ),
              ),
            ],
            const SizedBox(height: ZSpace.md),
            Button(
              label: 'pregnancy.save'.tr(),
              icon: 'check',
              disabled: _picked.isEmpty,
              onPressed: () => _save(bloc),
            ),
          ],
        ],
        if (bloc.isOn) ...[
          const SizedBox(height: ZSpace.xl),
          if (_confirmOff)
            ConfirmCard(
              title: 'pregnancy.off_title'.tr(),
              message: 'pregnancy.off_message'.tr(),
              actions: [
                ConfirmAction(
                  label: 'pregnancy.off_confirm'.tr(),
                  variant: ButtonVariant.destructive,
                  onPressed: () {
                    bloc.clear();
                    setState(() => _confirmOff = false);
                  },
                ),
                ConfirmAction(
                  label: 'records.cancel'.tr(),
                  variant: ButtonVariant.secondary,
                  onPressed: () => setState(() => _confirmOff = false),
                ),
                // A quiet third way out, so she never has to "turn off" a pregnancy she has lost.
                ConfirmAction(
                  label: 'pregnancy.loss_option'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: () => _endedInLoss(bloc),
                ),
              ],
            )
          else
            Button(
              label: 'pregnancy.turn_off'.tr(),
              variant: ButtonVariant.text,
              alignStart: true,
              onPressed: () => setState(() => _confirmOff = true),
            ),
        ],
        if (!_loss) ...[
          const SizedBox(height: ZSpace.xl),
          Txt(
            'pregnancy.footer'.tr(),
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.g, required this.due, required this.estimated});
  final Gestation g;
  final String due;
  final bool estimated;

  @override
  Widget build(BuildContext context) {
    final toGo = g.daysToGo > 0
        ? (g.daysToGo == 1 ? 'pregnancy.to_go_one' : 'pregnancy.to_go_other')
              .tr(namedArgs: {'n': '${g.daysToGo}'})
        : g.daysToGo == 0
        ? 'pregnancy.due_today'.tr()
        : 'pregnancy.past_due'.tr();
    return ZCard(
      tone: CardTone.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt(
            'pregnancy.trimester'.tr(namedArgs: {'n': '${g.trimester}'}),
            variant: TxtVariant.eyebrow,
            color: ZColors.accent,
          ),
          const SizedBox(height: ZSpace.xxs),
          Txt(gestationWords(g), variant: TxtVariant.hero, header: true),
          const SizedBox(height: ZSpace.sm),
          // How far through the 40 weeks: a plain bar, with the words under it so it is never the only signal.
          Semantics(
            label: 'pregnancy.progress_label'.tr(
              namedArgs: {'n': '${g.weeks}'},
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ZRadii.pill),
              child: SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    Positioned.fill(child: ColoredBox(color: ZColors.sunken)),
                    FractionallySizedBox(
                      widthFactor: g.progress,
                      child: ColoredBox(color: ZColors.accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          Txt(dueWords(due, estimated: estimated)),
          Txt(toGo, variant: TxtVariant.secondary),
          if (estimated) ...[
            const SizedBox(height: ZSpace.xs),
            Txt('pregnancy.estimated_note'.tr(), variant: TxtVariant.caption),
          ],
        ],
      ),
    );
  }
}
