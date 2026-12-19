// Port of rn_legacy/components/zeeba/records/RecordsList.tsx (state in blocs/records_list_bloc.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/records_list_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../dashboards/treatment_row.dart';
import '../kit/kit.dart';
import 'grouped_rows.dart';

/// "3 saved" / "1 saved" / "None yet" — the count line on Profile and on the list.
String savedLabel(int n) => n == 0
    ? 'records.none_yet'.tr()
    : 'records.n_saved'.tr(namedArgs: {'n': '$n'});

/// Profile → Records list (its own screen, no Profile header): BackChevron "Profile", large title, a plain "+"
/// (hidden while the empty state shows its own Add button), and ONE inset-grouped card (as on Profile, N17): a
/// row per record, newest first, title + date facts.
class RecordsList extends StatelessWidget {
  const RecordsList({
    super.key,
    required this.kind,
    required this.onBack,
    required this.onOpen,
    required this.onAdd,
  });

  final RecordKind kind;
  final VoidCallback onBack;
  final ValueChanged<String> onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    // A list for each kind. In a browser, an address changed by hand from one list to another kept the
    // first list's rows under the second's address, and a row then opened as "This entry isn't here any
    // more" (seen in the preview, 19 Dec 2026).
    key: ValueKey(kind),
    create: (_) => locator<RecordsListBloc>(param1: kind),
    child: _RecordsListView(onBack: onBack, onOpen: onOpen, onAdd: onAdd),
  );
}

class _RecordsListView extends StatelessWidget {
  const _RecordsListView({
    required this.onBack,
    required this.onOpen,
    required this.onAdd,
  });
  final VoidCallback onBack;
  final ValueChanged<String> onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final kind = context.read<RecordsListBloc>().kind;
    final info = kindInfo[kind]!;
    final sorted = context.select((RecordsListBloc b) => b.sorted);
    final loadedFor = context.select((RecordsListBloc b) => b.loadedFor);
    final loadError = context.select((RecordsListBloc b) => b.loadError);
    final n = sorted.length;
    return ScreenLarge(
      grouped: true,
      title: info.listTitle,
      subtitle: n > 0 ? savedLabel(n) : null,
      back: ScreenBack('profile.title'.tr(), onPressed: onBack),
      // The small grey "+" pill of Today's list and of Medicine & appointments (it was a tinted pill of its
      // own here).
      right: n > 0
          ? GreyPill(
              label: 'kit.add'.tr(),
              spoken: info.addLabel,
              onPressed: onAdd,
            )
          : null,
      slivers: [
        if (n > 0 && kind == RecordKind.medicine) ...[
          // Treatments (owner, 14 Dec 2026): each one a row of the "Treatments" dashboard: name, kind, the month
          // she started it, and her own answer to "did it help?" as a plain pill. The same record, no new fields.
          SliverList.separated(
            itemCount: n,
            separatorBuilder: (_, _) => const SizedBox(height: 9),
            itemBuilder: (context, i) => TreatmentRow(
              medicine: sorted[i].data as MedicineData,
              index: i,
              onPressed: () => onOpen(sorted[i].id),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: ZSpace.md,
                left: ZSpace.md,
                right: ZSpace.md,
              ),
              child: Txt(
                'dashboards.treat_note'.tr(),
                variant: TxtVariant.caption,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ] else if (n > 0)
          // One card, built lazily: the card is drawn behind the rows and each row is clipped to its share of
          // the rounded corners.
          DecoratedSliver(
            decoration: groupDecoration,
            sliver: SliverList.builder(
              itemCount: n,
              itemBuilder: (context, i) {
                final r = sorted[i];
                final title = recordTitle(kind, r.data);
                final facts = recordFacts(kind, r.data);
                return ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(i == 0 ? ZRadii.card : 0),
                    bottom: Radius.circular(i == n - 1 ? ZRadii.card : 0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (i > 0) const GroupDivider(),
                      GroupRow(
                        label: title,
                        detail: facts.isEmpty ? null : facts,
                        semanticsLabel: [
                          title,
                          facts,
                        ].where((s) => s.isNotEmpty).join('. '),
                        onPressed: () => onOpen(r.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
      children: [
        if (loadError.isNotEmpty && loadedFor == null)
          InlineError(message: loadError),
        if (n == 0 && loadedFor != null)
          EmptyState(
            illustration: const Wren(
              mood: WrenMood.sleepy,
              size: 96,
              decorative: true,
            ),
            message: info.empty,
            action: EmptyAction(info.addLabel, onAdd),
          ),
      ],
    );
  }
}
