// Page bloc for one run of consecutive bleeding days (rn_legacy/components/zeeba/timeline/PeriodRun.tsx).
// Logged facts only — no cycle maths.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

class PeriodRunBloc extends BaseBloc {
  PeriodRunBloc(super.dataManager, this._records, this.start) {
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;
  final String start;

  List<Rec<PeriodDayData>>? _src;
  List<Rec<PeriodDayData>>? _run;

  /// The run that holds `start` (days may have been edited since the card was tapped). Null when gone.
  List<Rec<PeriodDayData>>? get days {
    final days = _records.records.periodDay;
    if (!identical(days, _src)) {
      _src = days;
      _run = bleedingRuns(days)
          .where((r) => r.any((d) => d.data.date == start))
          .firstOrNull;
    }
    return _run;
  }

  bool get gone =>
      days == null && _records.loadedFor != null && !_records.loading;

  void _onRecords() => notify();

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
