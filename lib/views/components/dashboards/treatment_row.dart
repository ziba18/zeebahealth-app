// One treatment, as a row of the "Treatments" dashboard the owner approved on 14 Dec 2026
// (design/dashboards/build_page.py, picture 3): a round badge with the first letter, the name over the kind of
// treatment, and on the right the month she started it over her own answer to "did it help?" as a plain pill.
// The answer is hers, in ink: never green or red, and nothing here recommends a treatment.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';

/// "Jun 2015" (or "2015" when she only gave the year); '' when she gave no start.
String treatmentStarted(MedicineData m) {
  if (m.started.isEmpty) return '';
  final p = parseKey(m.started);
  return m.startedPrecision == 'year'
      ? '${p.y}'
      : '${monthNames[p.m0].substring(0, 3)} ${p.y}';
}

/// Her answer, as the pill reads: "Helped", or "Helped: a little" / "Helped: no" / "Helped: not sure".
String treatmentHelped(MedicineData m) {
  final answer = (m.helped ?? '').trim();
  if (answer.isEmpty) return '';
  if (answer == 'Helped') return answer;
  return 'dashboards.treat_helped'.tr(
    namedArgs: {'answer': answer.toLowerCase()},
  );
}

class TreatmentRow extends StatelessWidget {
  const TreatmentRow({
    super.key,
    required this.medicine,
    required this.index,
    required this.onPressed,
  });

  final MedicineData medicine;

  /// Place in the list (the badges take turns through three colours).
  final int index;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final m = medicine;
    final name = m.name.trim().isEmpty
        ? 'dashboards.treat_unnamed'.tr()
        : m.name.trim();
    // The kind of treatment, and the dose when she gave one (the list showed it before this row did).
    final kind = joinFacts([(m.category ?? '').trim(), (m.dose ?? '').trim()]);
    final started = treatmentStarted(m);
    final helped = treatmentHelped(m);
    // Data colours (burgundy, raspberry), not the button colour.
    final badge = [
      ZColors.dataDeep,
      ZTheme.dark ? ZColors.accent2 : ZColors.data,
      ZColors.ink,
    ][index % 3];
    final small = ZFont.regular.copyWith(
      fontSize: 13,
      height: 17 / 13,
      color: ZColors.ink2,
    );
    return Semantics(
      button: true,
      label: [
        name,
        kind,
        if (started.isNotEmpty)
          'dashboards.treat_started'.tr(namedArgs: {'date': started}),
        helped,
      ].where((s) => s.isNotEmpty).join('. '),
      onTap: onPressed,
      child: ExcludeSemantics(
        child: PressScale(
          onPressed: onPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ZColors.surface,
              borderRadius: BorderRadius.circular(ZRadii.row),
              border: Border.all(color: ZColors.hairline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ZSpace.sm),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badge,
                      shape: BoxShape.circle,
                    ),
                    child: Txt(
                      name.substring(0, 1).toUpperCase(),
                      maxScale: 1,
                      style: ZFont.bold.copyWith(
                        fontSize: 17,
                        height: 1.1,
                        // All three badge colours are pale in dark mode.
                        color: ZTheme.dark ? ZColors.onAccent : ZColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: ZSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Txt(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: ZFont.medium.copyWith(
                            fontSize: 15,
                            height: 19 / 15,
                            color: ZColors.ink,
                          ),
                        ),
                        if (kind.isNotEmpty)
                          Txt(
                            kind,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                      ],
                    ),
                  ),
                  if (started.isNotEmpty || helped.isNotEmpty) ...[
                    const SizedBox(width: ZSpace.xs),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (started.isNotEmpty)
                          Txt(
                            started,
                            maxLines: 1,
                            style: ZFont.medium.copyWith(
                              fontSize: 15,
                              height: 19 / 15,
                              color: ZColors.ink,
                            ),
                          ),
                        if (helped.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 3),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: ZColors.sunken,
                              borderRadius: BorderRadius.circular(ZRadii.pill),
                            ),
                            child: Txt(
                              helped,
                              maxLines: 1,
                              style: small.copyWith(
                                fontSize: 12,
                                height: 16 / 12,
                                color: ZColors.ink,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
