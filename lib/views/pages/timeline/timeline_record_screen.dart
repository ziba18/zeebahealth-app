// Port of rn_legacy/app/(tabs)/timeline/record/[kind]/[id].tsx.
// Appointment / medicine / health-history detail opened from Evidence (owned by Profile + Records; Evidence links
// here with Routes.timelineRecord). Back — and Save / Delete — return to Evidence.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../components/records/record_detail.dart';
import '../../components/records/record_routes.dart';
import '../../components/records/redirect_to.dart';

class TimelineRecordScreen extends StatelessWidget {
  const TimelineRecordScreen({super.key, required this.kind, required this.id});
  final String kind;
  final String id;

  @override
  Widget build(BuildContext context) {
    final k = toDataKind(kind);
    if (k == null) return const RedirectTo(RouteNames.timeline);
    String? from;
    try {
      from = GoRouterState.of(context).uri.queryParameters['from'];
    } catch (_) {}
    final backLabel = safeBackLabel(from);

    void done() => context.canPop()
        ? context.pop()
        : context.pushNamed(RouteNames.timeline);

    return RecordDetail(kind: k, id: id, backLabel: backLabel, onDone: done);
  }
}
