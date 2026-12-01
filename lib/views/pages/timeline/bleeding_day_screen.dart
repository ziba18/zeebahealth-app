// Bleeding day detail — /timeline/bleeding/:date?from=<screen title>.
// Port of rn_legacy/app/(tabs)/timeline/bleeding/[date].tsx.
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/bleeding_day_bloc.dart';
import '../../../utils/locator.dart';
import '../../components/timeline/bleeding_detail.dart';
import '../../components/timeline/timeline_nav.dart';

class BleedingDayScreen extends StatelessWidget {
  const BleedingDayScreen({super.key, required this.date});
  final String date;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    key: ValueKey(date),
    create: (_) => locator<BleedingDayBloc>(param1: date),
    child: BleedingDetail(from: fromLabelOf(context)),
  );
}
