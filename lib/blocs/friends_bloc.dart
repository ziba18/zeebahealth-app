// Page bloc for Profile → Friends (port of the state in rn_legacy/app/(tabs)/profile/friends.tsx). Friends is OFF
// for launch (`friendsEnabled` in utils/config.dart, the server's FRIENDS_ENABLED and the privacy page move
// together); the screen redirects to Profile while it is off, so this only runs when it is switched on.
// Friends see only her cycle phase — never her symptoms, notes or other records.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';
import 'user_bloc.dart';

class PendingInvite {
  const PendingInvite(
    this.id,
    this.status,
    this.inviteEmail,
    this.otherDisplayName,
  );
  final String id;
  final String status;
  final String? inviteEmail;
  final String? otherDisplayName;

  factory PendingInvite.fromJson(Map<String, dynamic> j) => PendingInvite(
    j['id'] as String? ?? '',
    j['status'] as String? ?? '',
    j['invite_email'] as String?,
    j['other_display_name'] as String?,
  );
}

class FriendSummary {
  const FriendSummary({
    required this.connectionId,
    required this.friendId,
    required this.displayName,
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.cycleLogs,
  });
  final String connectionId;
  final String friendId;
  final String? displayName;
  final int averageCycleLength;
  final int averagePeriodLength;
  final List<CyclePhaseLog> cycleLogs;

  factory FriendSummary.fromJson(Map<String, dynamic> j) => FriendSummary(
    connectionId: j['connection_id'] as String? ?? '',
    friendId: j['friend_id'] as String? ?? '',
    displayName: j['display_name'] as String?,
    averageCycleLength: (j['average_cycle_length'] as num?)?.toInt() ?? 28,
    averagePeriodLength: (j['average_period_length'] as num?)?.toInt() ?? 5,
    cycleLogs: [
      for (final l in (j['cycle_logs'] as List? ?? const []))
        if (l is Map) CyclePhaseLog.fromJson(l.cast<String, dynamic>()),
    ],
  );

  CycleMath get math => computeCycleMath(
    cycleLogs: cycleLogs,
    defaultCycleLength: averageCycleLength,
    defaultPeriodLength: averagePeriodLength,
    userId: friendId,
  );
}

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

class FriendsBloc extends BaseBloc {
  FriendsBloc(super.dataManager, this._user, this._records);

  final UserBloc _user;
  final RecordsBloc _records;

  List<PendingInvite> pending = const [];
  List<FriendSummary> friends = const [];
  RingPhase? myPhase;
  bool isLoading = true;

  /// profile.json keys, '' when none.
  String loadError = '';
  String inviteEmail = '';
  bool inviting = false;
  String inviteError = '';

  /// The invite-sent line, already worded (it names the email).
  String inviteSentTo = '';

  /// connection_id whose "Remove?" card is showing.
  String? removing;

  Future<void> load() async {
    final user = _user.user;
    if (user == null) return;
    // Design preview has no backend: show the empty state, not a network error.
    if (SharedEnv.isPreview) {
      isLoading = false;
      notify();
      return;
    }
    try {
      final res = await run(
        Future.wait([
          dataManager.get('/connections/pending'),
          dataManager.get('/connections/friends'),
        ]),
      );
      if (res == null) return;
      // Her period starts come from her own period-day records (the old /cycles endpoint was removed from the
      // server in Sept 2026 and made this whole page fail to load).
      final starts = [
        for (final r in _records.records.periodDay)
          if (r.data.isStart) r.data.date,
      ]..sort();
      final myLogs = [
        for (final d in starts.reversed.take(12)) CyclePhaseLog(periodStart: d),
      ];
      pending = [
        for (final p in (res[0] as List? ?? const []))
          if (p is Map) PendingInvite.fromJson(p.cast<String, dynamic>()),
      ];
      friends = [
        for (final f in (res[1] as List? ?? const []))
          if (f is Map) FriendSummary.fromJson(f.cast<String, dynamic>()),
      ];
      final mine = computeCycleMath(
        cycleLogs: myLogs,
        defaultCycleLength: _user.profile?.averageCycleLength,
        defaultPeriodLength: _user.profile?.averagePeriodLength,
        userId: user.id,
      );
      myPhase = mine.hasData ? mine.phase : null;
      loadError = '';
    } catch (_) {
      loadError = 'profile.load_failed';
    } finally {
      isLoading = false;
      notify();
    }
  }

  void setInviteEmail(String v) {
    inviteEmail = v;
    inviteError = '';
    inviteSentTo = '';
    notify();
  }

  Future<void> sendInvite() async {
    final email = inviteEmail.trim().toLowerCase();
    inviteSentTo = '';
    if (!_emailRe.hasMatch(email)) {
      inviteError = 'profile.invite_bad_email';
      notify();
      return;
    }
    inviting = true;
    inviteError = '';
    notify();
    try {
      await run(
        dataManager.post('/connections/invite', {'invite_email': email}),
      );
      inviteEmail = '';
      inviteSentTo = email;
    } catch (_) {
      inviteError = 'profile.invite_failed';
    } finally {
      inviting = false;
      notify();
    }
  }

  Future<void> _act(Future<dynamic> Function() fn) async {
    try {
      await run(fn());
    } catch (_) {
      loadError = 'profile.act_failed';
      notify();
    }
    await load();
  }

  Future<void> accept(String id) =>
      _act(() => dataManager.post('/connections/$id/accept'));
  Future<void> decline(String id) =>
      _act(() => dataManager.post('/connections/$id/decline'));

  void askRemove(String? connectionId) {
    removing = connectionId;
    notify();
  }

  Future<void> remove(String connectionId) {
    removing = null;
    notify();
    return _act(() => dataManager.delete('/connections/$connectionId'));
  }
}
