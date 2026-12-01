// "Questions to ask your GP" (port of rn_legacy/app/(tabs)/doctor/questions.tsx): a fixed list, the same for everyone
// and in the same order (shared learn/pages.dart). She taps the ones she wants; they join her own questions ("What
// I'd like from this appointment") word for word and print on the report. Nothing is pre-ticked or suggested from
// her records.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/doctor_bloc.dart';
import '../../../blocs/questions_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/kit/kit.dart';

class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<DoctorBloc>.value(value: locator<DoctorBloc>()),
      ChangeNotifierProvider<QuestionsBloc>(
        create: (_) => locator<QuestionsBloc>(),
      ),
    ],
    child: WebPageTitle(
      title: 'doctor.questions_title'.tr(),
      child: const _QuestionsView(),
    ),
  );
}

/// Back to the tab: pop when there is somewhere to go back to, else replace (a web link opened straight here).
void backToDoctor(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.doctor);
  }
}

class _QuestionsView extends StatelessWidget {
  const _QuestionsView();

  @override
  Widget build(BuildContext context) {
    // Re-read when her agenda changes (QuestionsBloc derives the list from DoctorBloc's agenda).
    final agenda = context.select((DoctorBloc b) => b.agenda);
    final error = context.select((QuestionsBloc b) => b.error);
    final bloc = context.read<QuestionsBloc>();
    final questions = agendaBlockOf(agenda, '')?.questions ?? const <String>[];

    return ScreenLarge(
      title: 'doctor.questions_title'.tr(),
      back: ScreenBack(
        'doctor.title'.tr(),
        onPressed: () => backToDoctor(context),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.xs),
          child: Txt(
            'doctor.questions_intro'.tr(),
            variant: TxtVariant.secondary,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.lg),
          child: ZCard(
            padding: const EdgeInsets.symmetric(vertical: ZSpace.xxs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, q) in commonQuestions.indexed)
                  _QuestionRow(
                    question: q,
                    on: questions.contains(q),
                    first: i == 0,
                    onPressed: () {
                      final has = questions.contains(q);
                      if (has || !bloc.full) Haptics.light();
                      bloc.toggle(q);
                    },
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: switch (error) {
              QuestionsError.full => InlineError(
                message: 'doctor.questions_full'.tr(
                  namedArgs: {'n': '$maxQuestions'},
                ),
              ),
              QuestionsError.save => InlineError(
                message: 'doctor.note_error'.tr(),
              ),
              QuestionsError.none => Txt(
                'doctor.questions_on_report'.tr(
                  namedArgs: {
                    'n': '${questions.length}',
                    'max': '$maxQuestions',
                  },
                ),
                variant: TxtVariant.caption,
              ),
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: ZSpace.xl),
          child: SafetyLine(),
        ),
      ],
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.question,
    required this.on,
    required this.first,
    required this.onPressed,
  });
  final String question;
  final bool on, first;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      checked: on,
      semanticsLabel: question,
      semanticsHint: on
          ? 'doctor.question_remove_hint'.tr()
          : 'doctor.question_add_hint'.tr(),
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(
          vertical: ZSpace.sm,
          horizontal: ZSpace.md,
        ),
        decoration: BoxDecoration(
          color: pressed ? ZColors.sunken : null,
          border: first
              ? null
              : const Border(top: BorderSide(color: ZColors.hairline)),
        ),
        child: child,
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? ZColors.accent : null,
              border: on
                  ? null
                  : Border.all(color: ZColors.borderStrong, width: 1.5),
            ),
            alignment: Alignment.center,
            child: on
                ? const ZIcon('check', size: 16, color: ZColors.onAccent)
                : null,
          ),
          const SizedBox(width: ZSpace.sm),
          Expanded(child: Txt(question)),
        ],
      ),
    );
  }
}
