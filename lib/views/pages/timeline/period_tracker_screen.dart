// The period tracker tool — /timeline/period-tracker?from=<screen title>. An optional tool: reached from
// Profile → Tools and from a button on Evidence → Calendar when it is on; never on Today or the tab bar.
// Port of rn_legacy/app/(tabs)/timeline/period-tracker.tsx.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/period_tracker_bloc.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart' as web;
import '../../components/period/period_tracker.dart';
import '../../components/timeline/timeline_nav.dart';

class PeriodTrackerScreen extends StatelessWidget {
  const PeriodTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<PeriodTrackerBloc>(),
    child: web.WebPageTitle(
      title: 'period.title'.tr(),
      child: PeriodTracker(from: fromLabelOf(context)),
    ),
  );
}
