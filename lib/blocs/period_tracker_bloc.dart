// Page bloc for the period tracker tool (rn_legacy/components/zeeba/period/PeriodTracker.tsx). It reads and
// writes the same bleeding days as "Add bleeding" on Today and the Evidence calendar, so there is one record,
// not two. Since 9 Dec 2026 (owner-approved) it also shows an ESTIMATE of the next period and of the ovulation
// window, from her own logged cycles only (shared cycle_estimate.dart). Still no fertile window and no
// "regular / irregular".
import 'package:zeeba_shared/zeeba_shared.dart';

import 'period_tool_bloc.dart';
import 'records_bloc.dart';
import 'timeline_bloc.dart' show DayBleeding, DayMark, addEstimateMarks;

class PeriodTrackerBloc extends BaseBloc {
  PeriodTrackerBloc(super.dataManager, this._records, this._tool) {
    final t = parseKey(todayKey());
    monthYear = t.y;
    month0 = t.m0;
    _records.addListener(_onChange);
    _tool.addListener(_onChange);
  }

  final RecordsBloc _records;
  final PeriodToolBloc _tool;

  bool get on => _tool.isOn;

  late int monthYear;
  late int month0;

  /// Taps not saved yet: date → marked or not. Days she has not touched are absent.
  final Map<String, bool> draft = {};
  bool saving = false;

  /// '' | 'save_failed'.
  String error = '';

  /// The "Add bleeding" sheet's day, or null when closed.
  String? sheetFor;

  // ---- derived (cached until the records or the draft change) --------------------------------

  List<Rec<PeriodDayData>>? _days;
  List<Rec<SymptomData>>? _symptoms;
  Map<String, PeriodDayData>? _logged;
  List<LoggedPeriod>? _periods;
  Set<String>? _wanted;
  Map<String, DayMark>? _marks;

  void _sync() {
    final days = _records.records.periodDay;
    final symptoms = _records.records.symptom;
    if (!identical(days, _days) || !identical(symptoms, _symptoms)) {
      _days = days;
      _symptoms = symptoms;
      _logged = null;
      _periods = null;
      _estimate = null;
      _wanted = null;
      _marks = null;
    }
  }

  CycleEstimateResult? _estimate;

  /// The estimate from what is SAVED (unsaved taps on the calendar do not move it).
  CycleEstimateResult get estimate {
    _sync();
    return _estimate ??= estimateCycle(periods);
  }

  void _draftChanged() {
    _wanted = null;
    _marks = null;
  }

  Map<String, PeriodDayData> get logged {
    _sync();
    return _logged ??= {for (final r in _days!) r.data.date: r.data};
  }

  /// Her periods, newest first.
  List<LoggedPeriod> get periods {
    _sync();
    return _periods ??= loggedPeriods(_days!, _symptoms!);
  }

  Set<String> get wanted {
    _sync();
    return _wanted ??= () {
      final set = logged.keys.toSet();
      draft.forEach((d, marked) => marked ? set.add(d) : set.remove(d));
      return set;
    }();
  }

  int get adding => wanted.where((d) => !logged.containsKey(d)).length;
  int get removing => logged.keys.where((d) => !wanted.contains(d)).length;
  bool get changed => adding + removing > 0;

  Map<String, DayMark> get marks {
    _sync();
    return _marks ??= () {
      final out = {
        for (final d in wanted)
          d: DayMark(
            notes: 0,
            hasEntries: true,
            bleeding:
                logged[d] != null && bleedingStatus(logged[d]!) == 'spotting'
                ? DayBleeding.spotting
                : DayBleeding.bleeding,
          ),
      };
      addEstimateMarks(out, estimate.estimate, todayKey());
      return out;
    }();
  }

  // ---- actions ---------------------------------------------------------------------------------

  void _onChange() => notify();

  void setOn(bool v) {
    if (!v) {
      draft.clear();
      _draftChanged();
    }
    _tool.set(v);
  }

  /// Marks or unmarks a day (not saved yet). False when the tap does nothing (a future day, or while saving).
  bool toggle(String key) {
    if (key.compareTo(todayKey()) > 0 || saving) return false;
    error = '';
    final marked = !wanted.contains(key);
    if (marked == logged.containsKey(key)) {
      draft.remove(key); // back to what is saved: no longer a change
    } else {
      draft[key] = marked;
    }
    _draftChanged();
    notify();
    return true;
  }

  void undo() {
    draft.clear();
    error = '';
    _draftChanged();
    notify();
  }

  void shiftMonth(int n) {
    final t = month0 + n;
    monthYear += (t / 12).floor();
    month0 = ((t % 12) + 12) % 12;
    notify();
  }

  void openSheet(String day) {
    sheetFor = day;
    notify();
  }

  void closeSheet() {
    sheetFor = null;
    notify();
  }

  /// "My period started today" / "Still bleeding today": every logged day plus today.
  Set<String> get withToday => {...logged.keys, todayKey()};

  /// Writes [target] as her period days. True when everything saved.
  Future<bool> save(Set<String> target) async {
    if (saving) return false;
    final plan = planPeriodEdit(_records.records.periodDay, target);
    saving = true;
    error = '';
    notify();
    try {
      if (plan.save.isNotEmpty) await _records.savePeriodDays(plan.save);
      var failed = false;
      await Future.wait(
        plan.remove.map((d) async {
          try {
            await _records.deletePeriodDay(d);
          } catch (_) {
            failed = true;
          }
        }),
      );
      if (failed) throw StateError('Some days could not be removed');
      draft.clear();
      _draftChanged();
      return true;
    } catch (_) {
      // What did save is already on her record; her other taps stay on the calendar to try again.
      error = 'save_failed';
      return false;
    } finally {
      saving = false;
      notify();
    }
  }

  @override
  void dispose() {
    _records.removeListener(_onChange);
    _tool.removeListener(_onChange);
    super.dispose();
  }
}
