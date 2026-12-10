// Port of the state in rn_legacy/components/zeeba/LogBleedingSheet.tsx (shared "Add bleeding" sheet, opened from
// Today, the Evidence month view + day sheet, and the period tracker). Status is required and nothing is
// pre-selected for a new day; flow is optional with no default. Spotting is its own status (never inferred from
// flow). Saves one period_day per date.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

const bleedingFlows = <String>['None', 'Light', 'Medium', 'Heavy'];

class LogBleedingBloc extends BaseBloc {
  LogBleedingBloc(super.dataManager, this._records);

  final RecordsBloc _records;

  String date = todayKey();
  bool choosingDate = false;
  String? status;
  String? flow;
  String note = '';
  bool saving = false;
  String error = '';

  /// The last save is on this phone and still waiting to be sent (no connection, or a slow one).
  bool savedPending = false;

  bool get isToday => date == todayKey();
  bool get canSave => status != null;

  /// Fresh state each time the sheet opens; an already-logged day opens with its saved values.
  void open([String? initialDate]) {
    date = initialDate ?? todayKey();
    choosingDate = false;
    error = '';
    _loadDay(date);
    notify();
  }

  void _loadDay(String key) {
    final existing = _records.records.periodDay
        .where((r) => r.data.date == key)
        .firstOrNull
        ?.data;
    final st = existing != null ? bleedingStatus(existing) : null;
    status = st;
    // Spotting never carries a flow (review 2, N10): an old "Spotting · Medium" opens without it.
    flow = st == 'spotting' ? null : existing?.flow;
    note = existing?.note ?? '';
  }

  void toggleChoosingDate() {
    choosingDate = !choosingDate;
    notify();
  }

  void chooseDate(String key) {
    date = key;
    _loadDay(key);
    choosingDate = false;
    notify();
  }

  void setStatus(String? next) {
    status = next;
    // Spotting is not a flow level: drop any flow chosen for another status (N10).
    if (next == 'spotting') flow = null;
    notify();
  }

  void setFlow(String? next) {
    flow = next;
    notify();
  }

  void setNote(String v) {
    note = v;
    notify();
  }

  /// Saves the day. Returns it on success; on failure sets [error] (the RN copy) and returns null.
  Future<PeriodDayData?> save({required String failedMessage}) async {
    final st = status;
    if (st == null) return null;
    final day = PeriodDayData(
      date: date,
      status: st,
      isStart: st == 'started',
      isEnd: st == 'ended',
      flow: flow != null && st != 'spotting' ? flow : null,
      note: note.trim(),
    );
    saving = true;
    error = '';
    notify();
    try {
      await run(_records.savePeriodDays([day]));
      savedPending = _records.records.periodDay.any(
        (r) => r.data.date == day.date && r.pending,
      );
      return day;
    } catch (_) {
      error = failedMessage;
      return null;
    } finally {
      saving = false;
      notify();
    }
  }
}
