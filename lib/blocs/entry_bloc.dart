// Page bloc for a symptom entry's detail (rn_legacy/components/zeeba/timeline/EntryDetail.tsx): every row
// editable in place, the date via DatePill + DayChooser, delete confirmed in-page.
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

enum EntryField { date, words, where, strength, when, duration, impacts, tried }

/// Impacts that mean "it didn't get in the way" — not counted as a real impact.
const _noImpact = {'Nothing today'};

List<String> _realGotInWay(List<String> impacts) =>
    realImpacts(SymptomData(date: '', impacts: impacts))
        .where((i) => !_noImpact.contains(i))
        .toList();

/// Keep the derived/legacy fields in step before saving: score = worst, stopped from impacts.
SymptomData normaliseEntry(SymptomData d) {
  final out = d.copy();
  final worst = worstOf(d);
  out
    ..worst = worst
    ..score = worst;
  if (d.impacts != null) out.stopped = _realGotInWay(d.impacts!).isNotEmpty;
  return out;
}

/// What it stopped, for an older note that kept it as yes or no ('Nothing' for "Nothing today").
String gotInWayValue(SymptomData s) {
  if (s.impacts != null) {
    return realImpacts(s)
        .map((i) => i == 'Nothing today' ? 'Nothing' : i)
        .join(', ');
  }
  if (s.stopped == false && s.stoppedWords.trim().isEmpty) return 'Nothing';
  return '';
}

class EntryBloc extends BaseBloc {
  EntryBloc(super.dataManager, this._records, this.id) {
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;
  final String id;

  Rec<SymptomData>? get rec => _records.records.symptom
      .where((r) => r.id == _records.idNow(id))
      .firstOrNull;

  bool get _loaded => _records.loadedFor != null && !_records.loading;

  EntryField? editing;
  SymptomData? draft;
  bool saving = false;

  /// '' | 'save_failed' | 'delete_failed': the view shows the matching timeline.json string.
  String error = '';
  bool confirming = false;

  /// Set while deleting, so the "removed elsewhere" check never fires for her own delete.
  bool deleting = false;

  /// Bumped on every change to the draft (it is edited in place), so views can select on it.
  int draftRev = 0;

  /// What the open sheet started from. Its Save stays grey ("No changes to save") until the draft differs,
  /// as a form's does (a tester, 19 Dec 2026: the sheet had a black Save before anything was changed).
  String _opened = '';

  /// The open sheet holds something other than what it opened with. It stays as it was while the sheet
  /// closes, so the button's words do not flip on the way out.
  bool changed = false;

  /// A picture of [d] to compare. A tick taken off and put back is not a change, and neither is a box
  /// typed in and emptied again: ticks are put in order, and what is empty is left out.
  static String _picture(SymptomData d) {
    final out = <String, dynamic>{};
    for (final e in d.toJson().entries) {
      final v = e.value;
      if (v == null || v == '') continue;
      if (v is List) {
        if (v.isEmpty) continue;
        out[e.key] = v.map((x) => '$x').toList()..sort();
      } else {
        out[e.key] = v;
      }
    }
    return jsonEncode(out);
  }

  /// Bumped each time an editor opens: the view brings it into view once per opening.
  int opening = 0;

  /// The note was removed elsewhere (e.g. sample data cleared) while this screen was open: the view goes back
  /// rather than strand her on a dead page.
  bool get gone => rec == null && _loaded && !deleting;

  void _onRecords() => notify();

  /// What the rows show: the draft while an editor is open, else the saved note.
  SymptomData? get shown =>
      editing != null && draft != null ? draft : rec?.data;

  void start(EntryField field) {
    final s = rec?.data;
    if (s == null) return;
    error = '';
    confirming = false;
    // Legacy notes kept "Since Tuesday" in `when`: move it to `duration` before editing, so choosing a When
    // chip can never overwrite How long (UX #4).
    final t = splitTiming(when: s.when, duration: s.duration);
    draft = s.copy()
      ..when = t.when.isEmpty ? null : t.when
      ..duration = t.duration;
    _opened = _picture(draft!);
    changed = false;
    editing = field;
    opening++;
    notify();
  }

  void toggle(EntryField field) => editing == field ? cancel() : start(field);

  void cancel() {
    editing = null;
    draft = null;
    error = '';
    notify();
  }

  /// Change the open draft in place.
  void set(void Function(SymptomData d) patch) {
    final d = draft;
    if (d == null) return;
    patch(d);
    changed = _picture(d) != _opened;
    draftRev++;
    notify();
  }

  /// Saves [next] (default: the draft). True when it saved.
  Future<bool> save([SymptomData? next]) async {
    final r = rec;
    final d = next ?? draft;
    if (r == null || d == null) return false;
    saving = true;
    error = '';
    notify();
    try {
      await _records.update(RecordKind.symptom, r.id, normaliseEntry(d));
      editing = null;
      draft = null;
      return true;
    } catch (_) {
      error = 'save_failed';
      return false;
    } finally {
      saving = false;
      notify();
    }
  }

  void askDelete() {
    editing = null;
    draft = null;
    error = '';
    confirming = true;
    notify();
  }

  void cancelDelete() {
    confirming = false;
    notify();
  }

  /// True when it was deleted (the view goes back and says so).
  Future<bool> delete() async {
    final r = rec;
    if (r == null) return false;
    saving = true;
    error = '';
    deleting = true;
    notify();
    try {
      await _records.remove(RecordKind.symptom, r.id);
      return true;
    } catch (_) {
      deleting = false;
      error = 'delete_failed';
      saving = false;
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
