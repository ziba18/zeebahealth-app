// The period tracker — /timeline/period-tracker?from=<screen title>. Opened from the "Next period" card on Today,
// the Period row of "What you track" and the calendar in Records; not from Profile (owner, 22 Dec 2026).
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
