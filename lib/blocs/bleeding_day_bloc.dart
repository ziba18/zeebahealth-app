// Page bloc for a bleeding day's detail (rn_legacy/components/zeeba/timeline/BleedingDetail.tsx): status,
// optional flow, optional note (her words — printed on the GP page, so she must be able to see and edit them),
// date, Save, Delete. Same rules as the Log bleeding sheet: status required, Spotting is its own status, flow
// optional.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

class BleedingDayBloc extends BaseBloc {
  BleedingDayBloc(super.dataManager, this._records, this.routeDate)
    : date = routeDate {
    _seed();
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;

  /// The day the screen was opened for.
  final String routeDate;

  /// The day she may move it to.
  String date;
  bool choosingDate = false;
  String? status;
  String? flow;
  String note = '';
  bool busy = false;

  /// '' | 'save_failed' | 'delete_failed'.
  String error = '';
  bool confirming = false;

  /// Saved or deleted: the record may vanish, which must not read as "removed elsewhere".
  bool done = false;
  bool _seeded = false;

  Rec<PeriodDayData>? get rec => _records.records.periodDay
      .where((r) => r.data.date == routeDate)
      .firstOrNull;
  bool get _loaded => _records.loadedFor != null && !_records.loading;

  /// Removed elsewhere (e.g. sample data cleared) while open: the view goes back rather than strand her here.
  bool get gone => rec == null && _loaded && !done;

  // The record can arrive after the screen opened (records still loading); take its values once.
  void _seed() {
    final r = rec;
    if (r == null || _seeded) return;
    _seeded = true;
    status = bleedingStatus(r.data);
    flow = r.data.flow;
    note = r.data.note;
  }

  void _onRecords() {
    _seed();
    notify();
  }

  /// Moving the day onto a date that already has bleeding logged: saving replaces it.
  bool get clash =>
      date != routeDate &&
      _records.records.periodDay.any((r) => r.data.date == date);

  bool get changed {
    final r = rec;
    if (r == null) return false;
    return date != routeDate ||
        status != bleedingStatus(r.data) ||
        flow != r.data.flow ||
        note.trim() != r.data.note.trim();
  }

  void toggleChoosingDate() {
    choosingDate = !choosingDate;
    notify();
  }

  void chooseDate(String key) {
    date = key;
    choosingDate = false;
    notify();
  }

  void setStatus(String? next) {
    status = next;
    // Spotting carries no flow (N10): "Spotting · Medium" contradicts itself.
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

  /// True when saved (the view goes back and says so).
  Future<bool> save() async {
    final st = status;
    if (st == null || rec == null) return false;
    final day = PeriodDayData(
      date: date,
      status: st,
      isStart: st == 'started',
      isEnd: st == 'ended',
      flow: flow != null && st != 'spotting' ? flow : null,
      note: note.trim(),
    );
    busy = true;
    error = '';
    notify();
    try {
      await _records.savePeriodDays([day]);
      done = true;
      if (date != routeDate) await _records.deletePeriodDay(routeDate);
      return true;
    } catch (_) {
      error = 'save_failed';
      busy = false;
      notify();
      return false;
    }
  }

  void askDelete() {
    confirming = true;
    notify();
  }

  void cancelDelete() {
    confirming = false;
    notify();
  }

  /// True when deleted.
  Future<bool> delete() async {
    busy = true;
    error = '';
    done = true;
    notify();
    try {
      await _records.deletePeriodDay(routeDate);
      return true;
    } catch (_) {
      done = false;
      error = 'delete_failed';
      busy = false;
      notify();
      return false;
    }
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
