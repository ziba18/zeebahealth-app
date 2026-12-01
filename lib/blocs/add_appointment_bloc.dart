// Page bloc of the small "Add appointment" sheet (GetIt factory). Port of the state in AddAppointmentSheet,
// rn_legacy/components/zeeba/capture/AppointmentCard.tsx: who/where + a date that may be in the future.
// Nothing pre-selected.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

/// The soonest appointment on or after today (exact dates only; "Around …" ones are history).
Rec<AppointmentData>? nextAppointment(List<Rec<AppointmentData>> appts) {
  final today = todayKey();
  final list =
      appts
          .where(
            (a) =>
                a.data.date.isNotEmpty &&
                a.data.date.compareTo(today) >= 0 &&
                a.data.datePrecision == 'exact',
          )
          .toList()
        ..sort((a, b) => a.data.date.compareTo(b.data.date));
  return list.firstOrNull;
}

class AddAppointmentBloc extends BaseBloc {
  AddAppointmentBloc(super.dataManager, this._records);

  final RecordsBloc _records;

  String who = '';
  String date = '';
  bool saving = false;
  String error = '';

  bool get canSave => who.trim().isNotEmpty && date.isNotEmpty;

  /// Fresh fields each time the sheet opens.
  void reset() {
    who = '';
    date = '';
    error = '';
    notify();
  }

  void setWho(String v) {
    who = v;
    notify();
  }

  void setDate(String v) {
    date = v;
    notify();
  }

  /// True when saved. On failure [error] holds [failedMessage].
  Future<bool> save({required String failedMessage}) async {
    if (!canSave || saving) return false;
    saving = true;
    error = '';
    notify();
    try {
      await _records.create(
        RecordKind.appointment,
        AppointmentData(
          date: date,
          datePrecision: 'exact',
          who: who.trim(),
          why: '',
          told: '',
          tests: '',
          next: '',
          notes: '',
        ),
      );
      return true;
    } catch (_) {
      error = failedMessage;
      return false;
    } finally {
      saving = false;
      notify();
    }
  }
}
