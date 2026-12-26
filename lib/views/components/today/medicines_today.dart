// "Medicines today" on Today (26 Dec 2026): the medicines in her treatments that she is taking, each with a circle
// to tick once it is taken.
//
// Copied from: Juno's Medication tab ("Today": the name, a quiet line with the dose, a circle to tick at the end)
// and Medisafe's day list. Not copied: Medisafe's "missed" and "skipped", its times of day (her reminders have
// those) and its streaks. An unticked circle says nothing.
// The ticks are one of her daily answers (PathBloc): on this phone, in the report and in the exported file.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

class MedicinesToday extends StatelessWidget {
  const MedicinesToday({super.key});

  @override
  Widget build(BuildContext context) {
    final b = context.watch<PathBloc>();
    final list = b.medicinesToday;
    if (list.isEmpty) return const SizedBox.shrink();
    final today = todayKey();
    return Padding(
      key: const ValueKey('medicines-today'),
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.xs),
            child: Txt(
              'meds.title'.tr(),
              variant: TxtVariant.title,
              header: true,
            ),
          ),
          for (final m in list)
            _Row(
              name: m.data.name.trim(),
              dose: (m.data.dose ?? '').trim(),
              on: b.taken(m.data.name, today),
              onChanged: (on) => b.setTaken(m.data.name, today, on),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.dose,
    required this.on,
    required this.onChanged,
  });
  final String name;
  final String dose;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final line = [
      if (dose.isNotEmpty) dose,
      (on ? 'meds.taken_today' : 'meds.tap').tr(),
    ].join(' · ');
    return PressSpring(
      key: ValueKey('med-$name'),
      onPressed: () {
        KitHaptics.selection();
        onChanged(!on);
      },
      scale: false,
      semanticsLabel: '$name. $line',
      checked: on,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ZColors.hairline)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Txt(
                    name,
                    maxLines: 2,
                    maxScale: 1.4,
                    style: ZFont.medium.copyWith(
                      fontSize: 16,
                      height: 22 / 16,
                      color: ZColors.ink,
                    ),
                  ),
                  Txt(
                    line,
                    maxScale: 1.4,
                    style: ZFont.regular.copyWith(
                      fontSize: 14,
                      height: 19 / 14,
                      color: ZColors.ink2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZSpace.sm),
            TickCircle(on: on),
          ],
        ),
      ),
    );
  }
}
