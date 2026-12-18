// Page bloc for the period tracker tool. It reads the bleeding days she logged and writes nothing itself: to add
// or change a day it asks for the log page (18 Dec 2026; before, taps on its calendar made a draft that a Save
// button wrote, and one button saved today). Logged facts only: no estimate of the next period or of ovulation,
// no fertile window and no "regular / irregular" (owner, 12 Dec 2026: predictions rejected).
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

  /// The day the log page was asked for, or null. The page opens it and clears this at once.
  String? sheetFor;

  // ---- derived (cached until the records change) ---------------------------------------------

  List<Rec<PeriodDayData>>? _days;
  List<Rec<SymptomData>>? _symptoms;
  Map<String, PeriodDayData>? _logged;
  List<LoggedPeriod>? _periods;
  List<LoggedCycle>? _cycles;
  String? _cyclesDay;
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
      _marks = null;
    }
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

  /// What the calendar draws: her bleeding days, and a tick for anything else she recorded on a day.
  Map<String, DayMark> get marks {
    _sync();
    final today = todayKey();
    final logs = this.logs;
    final logged = this.logged;
    return _marks ??= {
      for (final d in {
        ...logged.keys,
        for (final e in logs.entries)
          if (e.key.compareTo(today) <= 0 && e.value.params.isNotEmpty) e.key,
      })
        d: DayMark(
          hasEntries: true,
          bleeding: !logged.containsKey(d)
              ? null
              : bleedingStatus(logged[d]!) == 'spotting'
              ? DayBleeding.spotting
              : DayBleeding.bleeding,
          flow: logged.containsKey(d) ? logs[d]?.flow : null,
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

  void setOn(bool v) => _tool.set(v);

  void shiftMonth(int n) {
    final t = month0 + n;
    monthYear += (t / 12).floor();
    month0 = ((t % 12) + 12) % 12;
    notify();
  }

  /// Asks for the log page for [day].
  void openSheet(String day) {
    sheetFor = day;
    notify();
  }

  /// A tap on a calendar day. False when it does nothing: a day that has not come yet cannot be on her record.
  bool openDay(String day) {
    if (day.compareTo(todayKey()) > 0) return false;
    openSheet(day);
    return true;
  }

  void closeSheet() {
    sheetFor = null;
    notify();
  }

  @override
  void dispose() {
    _records.removeListener(_onChange);
    _tool.removeListener(_onChange);
    super.dispose();
  }
}
