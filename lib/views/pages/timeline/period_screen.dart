// A run of consecutive bleeding days — /timeline/period/:start?from=<screen title>.
// Port of rn_legacy/app/(tabs)/timeline/period/[start].tsx.
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/period_run_bloc.dart';
import '../../../utils/locator.dart';
import '../../components/timeline/period_run.dart';
import '../../components/timeline/timeline_nav.dart';

class PeriodScreen extends StatelessWidget {
  const PeriodScreen({super.key, required this.start});
  final String start;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    key: ValueKey(start),
    create: (_) => locator<PeriodRunBloc>(param1: start),
    child: PeriodRunView(from: fromLabelOf(context)),
  );
}
