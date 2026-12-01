// Symptom entry detail — /timeline/entry/:id?from=<screen title>.
// Port of rn_legacy/app/(tabs)/timeline/entry/[id].tsx.
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/entry_bloc.dart';
import '../../../utils/locator.dart';
import '../../components/timeline/entry_detail.dart';
import '../../components/timeline/timeline_nav.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    key: ValueKey(id),
    create: (_) => locator<EntryBloc>(param1: id),
    child: EntryDetail(from: fromLabelOf(context)),
  );
}
