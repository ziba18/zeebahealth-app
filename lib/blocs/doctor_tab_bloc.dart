// Page state for the For my doctor tab (port of the local state and actions in rn_legacy/app/(tabs)/doctor/index.tsx):
// Share PDF / Print in progress, their errors, the agenda save and the "Change" options fold. The document itself
// lives in DoctorBloc (shared with Questions and Show on screen).
import 'dart:ui' show Rect, VoidCallback;

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/doctor_pdf.dart';
import '../utils/platform/shared_pdf.dart' show TextShareResult;
import 'doctor_bloc.dart';
import 'milestones_bloc.dart';
import 'records_bloc.dart';

enum DoctorBusy { share, print }

/// What went wrong with the last Share PDF / Print (the view shows the RN copy for each).
enum DoctorActionError { none, pdf, print }

/// RN isCancel: a cancelled share or print dialog is not an error.
bool isCancelError(Object e) => RegExp(
  'cancel|did not complete|dismiss',
  caseSensitive: false,
).hasMatch('$e');

class DoctorTabBloc extends BaseBloc {
  DoctorTabBloc(
    super.dataManager,
    this.doctor,
    this._records,
    this._milestones,
    this._pdf,
  ) {
    _lastSaved = doctor.savedNote;
    _records.addListener(_onRecords);
  }

  final DoctorBloc doctor;
  final RecordsBloc _records;
  final MilestonesBloc _milestones;
  final DoctorPdf _pdf;

  DoctorBusy? busy;
  DoctorActionError actionError = DoctorActionError.none;

  /// True when her questions couldn't be saved just now.
  bool noteError = false;
  bool showOptions = false;

  String _lastSaved = '';

  void _onRecords() {
    // RN: lastSaved follows the saved note whenever it changes.
    if (doctor.savedNote != _lastSaved) _lastSaved = doctor.savedNote;
  }

  void toggleOptions() {
    showOptions = !showOptions;
    notify();
  }

  /// Saves the agenda when it differs from what was last saved (blur, chip, row removed).
  Future<void> saveAgenda() async {
    final text = doctor.agenda.trim();
    if (text == _lastSaved.trim()) return;
    noteError = false;
    notify();
    try {
      await _records.saveDoctorNote(text);
      _lastSaved = text;
    } catch (_) {
      noteError = true;
      notify();
    }
  }

  /// Share PDF. [onReady] fires once the PDF exists (haptic + toast in the view), before the share sheet.
  Future<void> share(
    String title,
    VoidCallback onReady, {
    Rect? sharePositionOrigin,
  }) async {
    if (busy != null) return;
    busy = DoctorBusy.share;
    actionError = DoctorActionError.none;
    notify();
    try {
      await _pdf.share(
        doctor.doc,
        title,
        onReady,
        sharePositionOrigin: sharePositionOrigin,
      );
      // The first report to leave the app is a milestone of the record. It is celebrated later, away from this
      // tab: nothing here ever shows the mascot.
      _milestones.reportShared();
    } catch (e) {
      if (!isCancelError(e)) actionError = DoctorActionError.pdf;
    } finally {
      busy = null;
      notify();
    }
  }

  Future<void> print() async {
    if (busy != null) return;
    busy = DoctorBusy.print;
    actionError = DoctorActionError.none;
    notify();
    try {
      await _pdf.print(doctor.doc);
    } catch (e) {
      if (!isCancelError(e)) actionError = DoctorActionError.print;
    } finally {
      busy = null;
      notify();
    }
  }

  /// "Share as text" (the full-page sheet): the same document as plain text.
  Future<TextShareResult> shareText({Rect? sharePositionOrigin}) =>
      _pdf.shareText(doctor.doc, sharePositionOrigin: sharePositionOrigin);

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
