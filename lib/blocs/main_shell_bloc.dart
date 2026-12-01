// Page bloc of the tab shell (GetIt factory, provided by MainShell). Port of the side effects in
// rn_legacy/app/(tabs)/_layout.tsx:
//  - keep her records in step with whoever is signed in (load on sign-in, reset on sign-out / account switch);
//  - offline: the screen shows the copy kept on this phone. Say so once (the view shows the toast when
//    `staleNoticeSeq` bumps), then keep trying the server quietly: when the app comes forward and every 30 s
//    while it is in front;
//  - send notes saved offline when the app returns to the foreground.
// RN also listened for the browser's `online` event on web; Flutter has no such event without a web-only
// package, so on web the 30 s quiet refresh (and coming back to the tab) covers it.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';
import 'user_bloc.dart';

class MainShellBloc extends BaseBloc with WidgetsBindingObserver {
  MainShellBloc(super.dataManager, this._records, this._user) {
    WidgetsBinding.instance.addObserver(this);
    _user.addListener(_onUser);
    _records.addListener(_onRecords);
    // First sync after the current frame: the shell creates this bloc while building, and resetting or loading
    // records notifies listeners, which must not happen mid-build.
    scheduleMicrotask(() {
      if (!disposed) _onUser();
    });
  }

  final RecordsBloc _records;
  final UserBloc _user;

  /// Bumps each time the "No connection" toast should be shown (once per offline spell / account).
  int staleNoticeSeq = 0;

  bool _synced = false;
  String? _userId;
  bool _staleActive = false;
  String? _staleFor;
  Timer? _staleTimer;

  String? get _currentUserId {
    final id = _user.user?.id;
    return id == null || id.isEmpty ? null : id;
  }

  // Keep the user's records in step with whoever is signed in.
  void _onUser() {
    final id = _currentUserId;
    if (_synced && id == _userId) return;
    _synced = true;
    _userId = id;
    if (id == null) {
      _records.reset();
    } else {
      final loadedFor = _records.loadedFor;
      if (loadedFor != null && loadedFor != id) _records.reset();
      if (_records.loadedFor != id) unawaited(_records.load(id));
    }
    _syncStale();
  }

  void _onRecords() => _syncStale();

  void _syncStale() {
    final id = _userId;
    final active = _records.stale && id != null;
    if (active && (!_staleActive || _staleFor != id)) {
      _staleActive = true;
      _staleFor = id;
      _staleTimer?.cancel();
      staleNoticeSeq++;
      notify();
      _staleTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          _quietRefresh();
        }
      });
    } else if (!active && _staleActive) {
      _stopStale();
    }
  }

  void _stopStale() {
    _staleActive = false;
    _staleFor = null;
    _staleTimer?.cancel();
    _staleTimer = null;
  }

  void _quietRefresh() {
    final id = _userId;
    if (id != null) unawaited(_records.load(id, quiet: true));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_staleActive) _quietRefresh();
    // Send notes saved offline when the app returns to the foreground.
    unawaited(_records.flushOutbox());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _user.removeListener(_onUser);
    _records.removeListener(_onRecords);
    _stopStale();
    super.dispose();
  }
}
