// Port of rn_legacy/app/(tabs)/profile/records/[kind]/[id].tsx — /profile/records/:kind/:id (id or `new`).
// Back label = `from`, else the list name.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../components/records/record_detail.dart';
import '../../components/records/record_routes.dart';
import '../../components/records/redirect_to.dart';

class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.kind, required this.id});
  final String kind;
  final String id;

  @override
  Widget build(BuildContext context) {
    final k = toDataKind(kind);
    if (k == null) return const RedirectTo(RouteNames.profile);
    final info = kindInfo[k]!;
    String? from;
    // A new record opened from a day (its page in Records, or the log page) starts on that day.
    String? day;
    try {
      final q = GoRouterState.of(context).uri.queryParameters;
      from = q['from'];
      day = q['date'];
    } catch (_) {}
    final backLabel = safeBackLabel(from, info.listTitle);

    void done() => context.canPop()
        ? context.pop()
        : context.pushNamed(
            RouteNames.records,
            pathParameters: {'kind': info.slug},
          );

    return RecordDetail(
      kind: k,
      id: id,
      backLabel: backLabel,
      onDone: done,
      day: day,
    );
  }
}
