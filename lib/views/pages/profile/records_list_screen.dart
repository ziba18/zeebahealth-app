// Port of rn_legacy/app/(tabs)/profile/records/[kind]/index.tsx — kind = medicines | appointments | history.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../components/records/records_list.dart';
import '../../components/records/redirect_to.dart';

class RecordsListScreen extends StatelessWidget {
  const RecordsListScreen({super.key, required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context) {
    final k = toDataKind(kind);
    if (k == null) return const RedirectTo(RouteNames.profile);
    final info = kindInfo[k]!;

    void open(String id) => context.pushNamed(
      RouteNames.recordDetail,
      pathParameters: {'kind': info.slug, 'id': id},
      queryParameters: {'from': info.listTitle},
    );

    return RecordsList(
      kind: k,
      onBack: () => context.canPop()
          ? context.pop()
          : context.pushNamed(RouteNames.profile),
      onOpen: open,
      onAdd: () => open('new'),
    );
  }
}
