// Page bloc for Profile (port of the state in rn_legacy/app/(tabs)/profile/index.tsx). Who she is and her record
// counts are read straight from UserBloc / RecordsBloc by the view; this holds the page's own state: app lock,
// the in-page sign-out / delete confirmations, and (design preview only) the sample-data switch.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'doctor_bloc.dart' show dailyTracksOf;
import 'path_bloc.dart';
import 'period_tool_bloc.dart';
import 'profile_platform.dart';
import 'records_bloc.dart';
import 'tour_bloc.dart';
import 'user_bloc.dart';

/// Preview mode only: whether Sam's sample data has been cleared this session. Module-level (as in RN) so it
/// survives the screen being rebuilt; adding a record after clearing must not hide "Restore".
bool _previewCleared = false;

enum CsvExport { shared, copied }

/// The four files she can export (shared records_csv.dart).
enum CsvFile {
  notes('records'),
  periods('periods'),
  care('care'),
  daily('daily');

  const CsvFile(this.slug);

  /// In the file name: `zeeba-health-<slug>-<date>.csv`.
  final String slug;
}

class ProfileBloc extends BaseBloc {
  ProfileBloc(
    super.dataManager,
    this._user,
    this._records,
    this._periodTool,
    this._tour,
    this._platform,
    this._path,
  ) {
    unawaited(_loadLock());
  }

  final UserBloc _user;
  final RecordsBloc _records;
  final PeriodToolBloc _periodTool;
  final TourBloc _tour;
  final ProfilePlatform _platform;
  final PathBloc _path;

  bool confirmingSignOut = false;
  bool confirmingDelete = false;
  bool deleting = false;
  bool lockAvailable = false;
  bool lockOn = false;
  bool sampleCleared = _previewCleared;

  bool get periodToolOn => _periodTool.isOn;

  Future<void> _loadLock() async {
    final available = await run(_platform.canAppLock());
    final on = await run(_platform.isAppLockOn());
    lockAvailable = available ?? false;
    lockOn = on ?? false;
    notify();
  }

  Future<void> setAppLock(bool on) async {
    final now = await run(_platform.setAppLock(on));
    if (now == null) return;
    lockOn = now;
    notify();
  }

  void askSignOut() {
    confirmingDelete = false;
    confirmingSignOut = true;
    notify();
  }

  void askDelete() {
    confirmingSignOut = false;
    confirmingDelete = true;
    notify();
  }

  void cancelSignOut() {
    confirmingSignOut = false;
    notify();
  }

  void cancelDelete() {
    confirmingDelete = false;
    notify();
  }

  /// Clears what the phone keeps of hers (outbox, offline copy, tokens, chats, period tool choice, last PDF)
  /// through UserBloc. The view then goes to Welcome.
  Future<void> signOut() => _user.signOut();

  /// DELETE /me, then everything local, then every scheduled reminder. True when done (the view goes to
  /// Welcome); false when it failed (the view shows the RN toast).
  Future<bool> deleteAccount() async {
    if (deleting) return false;
    deleting = true;
    notify();
    try {
      await _user.deleteAccount();
      await _platform.cancelAllScheduledNotifications();
      return true;
    } catch (_) {
      deleting = false;
      notify();
      return false;
    }
  }

  /// "Show me around again": Wren's tour starts by itself on Today (the view goes there).
  void replayTour() => _tour.replay();

  Future<void> openLegal(String url) => _platform.openUrl(url);

  /// The file being made, if any (its row shows "Making…").
  CsvFile? exporting;

  List<DailyTrack> get _daily => dailyTracksOf(_path);

  /// How many rows each file would hold: 0 = nothing to export, the row says so.
  int exportRows(CsvFile f) {
    final r = _records.records;
    return switch (f) {
      CsvFile.notes => r.symptom.length + r.periodDay.length,
      CsvFile.periods => loggedPeriods(r.periodDay, r.symptom).length,
      CsvFile.care =>
        r.medicine.length + r.appointment.length + r.history.length,
      CsvFile.daily => _daily.fold(0, (n, t) => n + t.days.length),
    };
  }

  /// One of her files, through the share sheet. It is made on the phone from the records already here: nothing
  /// is asked of the server and nothing is sent unless she picks where. Resolves `copied` when it went to the
  /// clipboard (a browser that would not download), `shared` otherwise; null when it failed or one is under way.
  Future<CsvExport?> exportCsv(CsvFile file, String title) async {
    if (exporting != null) return null;
    exporting = file;
    notify();
    try {
      final r = _records.records;
      final copied = await _platform.shareCsv(
        switch (file) {
          CsvFile.notes => recordsToCsv(r),
          CsvFile.periods => periodsToCsv(r),
          CsvFile.care => careToCsv(r),
          CsvFile.daily => dailyToCsv(_daily),
        },
        'zeeba-health-${file.slug}-${todayKey()}.csv',
        title,
      );
      return copied ? CsvExport.copied : CsvExport.shared;
    } catch (_) {
      return null;
    } finally {
      exporting = null;
      notify();
    }
  }

  /// Preview only. Returns true when the sample data was restored, false when it was cleared.
  bool toggleSampleData() {
    final restoring = sampleCleared;
    if (restoring) {
      _records.restoreSampleData();
    } else {
      _records.clearSampleData();
    }
    sampleCleared = _previewCleared = !restoring;
    notify();
    return restoring;
  }
}
