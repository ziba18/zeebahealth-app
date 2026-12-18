// Page bloc for the period tracker tool (rn_legacy/components/zeeba/period/PeriodTracker.tsx). It reads and
// writes the same bleeding days as "Add bleeding" on Today and the Evidence calendar, so there is one record,
// not two. Logged facts only: no estimate of the next period or of ovulation, no fertile window and no
// "regular / irregular" (owner, 12 Dec 2026: predictions rejected).
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'period_tool_bloc.dart';
import 'records_bloc.dart';
import 'timeline_bloc.dart' show DayBleeding, DayMark;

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
  List<LoggedCycle>? _cycles;
  String? _cyclesDay;
  Set<String>? _wanted;
  Map<String, DayMark>? _marks;
  Buckets? _source;
  Map<String, DayLog>? _logs;

  void _sync() {
    if (!identical(_records.records, _source)) {
      _source = _records.records;
      _logs = null;
      _marks = null;
    }
    final days = _records.records.periodDay;
    final symptoms = _records.records.symptom;
    if (!identical(days, _days) || !identical(symptoms, _symptoms)) {
      _days = days;
      _symptoms = symptoms;
      _logged = null;
      _periods = null;
      _cycles = null;
      _wanted = null;
      _marks = null;
    }
  }

  void _draftChanged() {
    _wanted = null;
    _marks = null;
  }

  Map<String, PeriodDayData> get logged {
    _sync();
    return _logged ??= {for (final r in _days!) r.data.date: r.data};
  }

  /// Everything she entered, by date: the dots inside the wheel and the ticks on the calendar.
  Map<String, DayLog> get logs {
    _sync();
    return _logs ??= dayLogs(_source!);
  }

  /// Her periods, newest first.
  List<LoggedPeriod> get periods {
    _sync();
    return _periods ??= loggedPeriods(_days!, _symptoms!);
  }

  /// The same periods as whole cycles, day by day, newest first (the strips under "Cycle by cycle").
  List<LoggedCycle> get cycles {
    final today = todayKey();
    final list = periods; // also refreshes the caches above
    if (_cyclesDay != today) _cycles = null;
    _cyclesDay = today;
    return _cycles ??= loggedCycles(list, _days!, _symptoms!, today);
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
    final today = todayKey();
    final logs = this.logs;
    return _marks ??= {
      for (final d in {
        ...wanted,
        for (final e in logs.entries)
          if (e.key.compareTo(today) <= 0 && e.value.params.isNotEmpty) e.key,
      })
        d: DayMark(
          hasEntries: true,
          bleeding: !wanted.contains(d)
              ? null
              : logged[d] != null && bleedingStatus(logged[d]!) == 'spotting'
              ? DayBleeding.spotting
              : DayBleeding.bleeding,
          flow: wanted.contains(d) ? logs[d]?.flow : null,
          params: d.compareTo(today) <= 0
              ? logs[d]?.params ?? const []
              : const [],
        ),
    };
  }

  // ---- the guide (views/components/period/period_guide.dart) ------------------------------------

  /// The guide has not been shown on this phone yet. Never in the design preview (there it is opened by hand).
  bool get guideWanted {
    if (SharedEnv.isPreview) return false;
    try {
      return dataManager.pref(PrefKeys.periodGuide) == null;
    } catch (_) {
      return false; // if the phone's memory can't be read, never nag
    }
  }

  /// Remembered as soon as it starts, so a half-finished guide does not come back by itself.
  void guideShown() {
    if (SharedEnv.isPreview) return;
    unawaited(
      dataManager.setPref(
        PrefKeys.periodGuide,
        DateTime.now().toUtc().toIso8601String(),
      ),
    );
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
