// App-wide. Her path (22 Dec 2026): what she said in the first conversation, the path worked out from it, what she
// tracks each day, and her daily answers. The logic is in shared domain/path/.
//
// EVERYTHING HERE STAYS ON THIS PHONE (the encrypted `cache` box): it is not sent to the server. The report, which
// is made on the phone too, prints the daily answers (DoctorBloc), and she can export them as a file. Coffee, working hours, mood and sleep are new kinds of health information; sending any of it first needs
// the consent wording, privacy page, DPIA and CONSENT_VERSION changed in the same change (CLAUDE.md). Signing out or
// deleting the account empties the box; another account on this phone never sees it. The price: it does not come
// back on a new phone.
import 'dart:async';
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';
import 'user_bloc.dart';

class PathBloc extends BaseBloc {
  PathBloc(super.dataManager, this._user, this._records) {
    // What "My goals" and "About you" kept on the phone before the conversation took their place.
    for (final old in const [PrefKeys.focus, PrefKeys.about]) {
      if (dataManager.pref(old) != null) {
        unawaited(dataManager.setPref(old, null));
      }
    }
    _load();
    _user.addListener(_onUser);
    _records.addListener(_onRecords);
  }

  final UserBloc _user;
  final RecordsBloc _records;
  String _owner = '';

  PathAnswers _answers = const {};
  PathAnswers get answers => _answers;

  /// Tracker ids, in her order. Starts as the path's own, then hers to change.
  List<String> _tracks = const [];
  List<String> get tracks => _tracks;

  DayChecks _checks = const {};
  DayChecks get checks => _checks;

  /// She has had the first conversation.
  bool get has => _answers.isNotEmpty;

  PathPlan? _plan;
  PathPlan get plan => _plan ??= buildPathPlan(_answers);

  NextPeriod? _next;
  NextPeriod get next {
    if (_next?.today != todayKey()) _next = null; // past midnight
    return _next ??= _estimate();
  }

  NextPeriod _estimate() => nextPeriodFrom(
    _records.records.periodDay,
    today: todayKey(),
    usual: _answers[PathQ.cycle]?.picks.firstOrNull,
  );

  /// The estimate is for people who said they have periods, or whose record shows them.
  bool get showsNextPeriod =>
      has ? plan.hasPeriods : _records.records.periodDay.isNotEmpty;

  List<PathPattern>? _patterns;
  List<PathPattern> get patterns => _patterns ??= buildPathPatterns(
    hasPeriods: showsNextPeriod,
    tracks: _tracks,
    withPain:
        plan.focuses.contains(PathFocus.pain) ||
        _records.records.symptom.any((r) => worstOf(r.data) != null),
    checks: _checks,
    symptoms: _records.records.symptom,
    periodDays: _records.records.periodDay,
  );

  /// The medicines to tick today, and those with a tick on any day (shared domain/path/medicines_taken.dart).
  List<Rec<MedicineData>> get medicinesToday =>
      medicinesToTick(_records.records.medicine, todayKey());
  List<({String id, String name})> get medicinesTicked =>
      tickedMedicines(_checks, _records.records.medicine);

  List<Rec<MedicineData>> medicinesOn(String date) =>
      medicinesToTick(_records.records.medicine, date);

  bool taken(String name, String date) =>
      _checks[date]?[medicineTrackId(name)] != null;

  /// Ticks a medicine as taken on [date], or takes the tick off.
  void setTaken(String name, String date, bool on) =>
      setDay(date, {medicineTrackId(name): on ? 1 : null});

  Map<String, int> day(String date) => _checks[date] ?? const {};

  /// Her newest answer for a tracker: the day and the level. Null when she has not answered it yet.
  ({String date, int level})? latest(String id) {
    String? best;
    for (final e in _checks.entries) {
      if (e.value[id] != null && (best == null || e.key.compareTo(best) > 0)) {
        best = e.key;
      }
    }
    return best == null ? null : (date: best, level: _checks[best]![id]!);
  }

  // ---- changes --------------------------------------------------------------------------------

  /// The conversation is finished. What the new path tracks is added; nothing she already tracks is taken off.
  void setAnswers(PathAnswers next) {
    _answers = Map.unmodifiable(next);
    _plan = null;
    _tracks = List.unmodifiable({..._tracks, ...plan.tracks});
    _changed();
    _savePath();
  }

  void addTrack(String id) {
    if (!isTracker(id) || _tracks.contains(id)) return;
    // "knees" and "Knees" are one thing.
    final name = ownTrackerName(id)?.toLowerCase();
    if (name != null &&
        _tracks.any((t) => ownTrackerName(t)?.toLowerCase() == name)) {
      return;
    }
    _tracks = List.unmodifiable([..._tracks, id]);
    _changed();
    _savePath();
  }

  /// Stops asking about it. Her past answers are kept: adding it again brings them back.
  void removeTrack(String id) {
    if (!_tracks.contains(id)) return;
    _tracks = List.unmodifiable(_tracks.where((t) => t != id));
    _changed();
    _savePath();
  }

  /// Her answers for one day; a null level takes that answer off.
  void setDay(String date, Map<String, int?> levels) {
    final next = {..._checks};
    final day = {...?next[date]};
    levels.forEach((id, v) => v == null ? day.remove(id) : day[id] = v);
    day.isEmpty ? next.remove(date) : next[date] = Map.unmodifiable(day);
    _checks = Map.unmodifiable(next);
    _changed();
    _write(CacheKeys.dayChecks, {'owner': _owner, 'days': _checks});
  }

  /// Sign-out and account deletion.
  Future<void> clear() async {
    _reset();
    notify();
    try {
      await dataManager.hive.cache.deleteAll([
        CacheKeys.path,
        CacheKeys.dayChecks,
      ]);
    } catch (_) {}
  }

  // ---- inside ---------------------------------------------------------------------------------

  void _changed() {
    _patterns = null;
    _next = null;
    notify();
  }

  void _onRecords() {
    _changed();
  }

  // Another person on this phone never sees the last one's answers.
  void _onUser() {
    if ((_user.user?.id ?? '') == _owner) return;
    _load();
    notify();
  }

  void _reset() {
    _answers = const {};
    _tracks = const [];
    _checks = const {};
    _plan = null;
    _next = null;
    _patterns = null;
  }

  void _load() {
    _owner = _user.user?.id ?? '';
    _reset();
    final path = _read(CacheKeys.path);
    final days = _read(CacheKeys.dayChecks);
    if (path == null) {
      if (SharedEnv.isPreview) _loadPreview();
      return;
    }
    final a = path['answers'];
    if (a is Map) {
      _answers = Map.unmodifiable({
        for (final q in PathQ.values) q: ?PathAnswer.fromJson(a[q.name]),
      });
    }
    final t = path['tracks'];
    if (t is List) {
      _tracks = List.unmodifiable(t.whereType<String>().where(isTracker));
    }
    final d = days?['days'];
    if (d is Map) {
      _checks = Map.unmodifiable({
        for (final e in d.entries)
          if (e.value is Map)
            '${e.key}': {
              for (final v in (e.value as Map).entries)
                if (v.value is int) '${v.key}': v.value as int,
            },
      });
    }
    if (SharedEnv.isPreview && _checks.isEmpty) _previewChecks();
  }

  /// Design preview: Sam's own conversation and made-up answers, until someone has the conversation themselves.
  void _loadPreview() {
    _answers = previewPathAnswers;
    _tracks = plan.tracks;
    _previewChecks();
  }

  void _previewChecks() {
    final sample = sampleBuckets();
    if (sample.symptom.isEmpty)
      return; // ?seed=empty: a first day, with nothing answered either
    _checks = withPreviewMedicines(
      previewDayChecks(sample.periodDay, todayKey()),
      todayKey(),
    );
  }

  /// The stored value, only when it belongs to the account signed in now.
  Map<String, dynamic>? _read(String key) {
    try {
      final raw = dataManager.hive.cache.get(key);
      if (raw == null) return null;
      final j = jsonDecode(raw);
      return j is Map && j['owner'] == _owner
          ? j.cast<String, dynamic>()
          : null;
    } catch (_) {
      return null;
    }
  }

  void _savePath() => _write(CacheKeys.path, {
    'owner': _owner,
    'answers': {for (final e in _answers.entries) e.key.name: e.value.toJson()},
    'tracks': _tracks,
  });

  void _write(String key, Object value) => unawaited(
    dataManager.hive.cache.put(key, jsonEncode(value)).catchError((_) {}),
  );

  @override
  void dispose() {
    _user.removeListener(_onUser);
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
