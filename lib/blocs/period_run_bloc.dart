// Page bloc for one run of consecutive bleeding days (rn_legacy/components/zeeba/timeline/PeriodRun.tsx).
// Logged facts only — no cycle maths.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

/// One day on a period's page: the day, and that day's bleeding record (null = no bleeding on her record).
typedef PeriodRunDay = ({String date, Rec<PeriodDayData>? rec});

class PeriodRunBloc extends BaseBloc {
  PeriodRunBloc(super.dataManager, this._records, this.start) {
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;
  final String start;

  List<Rec<PeriodDayData>>? _src;
  List<Rec<PeriodDayData>>? _run;
  String? _first, _last;
  List<PeriodRunDay> _shown = const [];

  void _refresh() {
    final days = _records.records.periodDay;
    if (identical(days, _src)) return;
    _src = days;
    _run = bleedingRuns(days)
        .where((r) => r.any((d) => d.data.date == start))
        .firstOrNull;
    final run = _run;
    if (run != null && run.isNotEmpty) {
      final a = run.first.data.date, b = run.last.data.date;
      if (_first == null || a.compareTo(_first!) < 0) _first = a;
      if (_last == null || b.compareTo(_last!) > 0) _last = b;
    }
    final first = _first, last = _last;
    if (first == null || last == null) {
      _shown = const [];
      return;
    }
    final byDay = <String, Rec<PeriodDayData>>{};
    for (final d in days) {
      byDay.putIfAbsent(d.data.date, () => d);
    }
    _shown = [
      for (var d = first; d.compareTo(last) <= 0; d = addDays(d, 1))
        (date: d, rec: byDay[d]),
    ];
  }

  /// The run that holds `start` (days may have been edited since the card was tapped). Null when gone.
  List<Rec<PeriodDayData>>? get days {
    _refresh();
    return _run;
  }

  /// Every day the page lists: the days of the period as it was when the page opened (wider, if she has
  /// since logged the day before or after it), each with its bleeding record or none. **The days stay when
  /// she takes the bleeding off one of them from here**: that day then reads "No bleeding" and the rest are
  /// still under it. Until 19 Dec 2026 the page followed the run that held its first day, so taking the
  /// second day off an 18–23 Sep period left a page of one day ("18 Sep · 1 day") and her other four days
  /// looked lost (a tester's report).
  List<PeriodRunDay> get shown {
    _refresh();
    return _shown;
  }

  /// No bleeding is left on any of the page's days (or there never was a period here): the page closes.
  bool get gone =>
      shown.every((d) => d.rec == null) &&
      _records.loadedFor != null &&
      !_records.loading;

  void _onRecords() => notify();

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
