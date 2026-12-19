// Page bloc for a medicine / appointment / health-history detail + editor (port of the state in
// rn_legacy/components/zeeba/records/RecordDetail.tsx). Used by Profile → Records and by records opened from the
// Evidence tab. `id == 'new'` adds a record. Text the view shows is returned as keys into
// assets/locale/en-uk.json (`records`).
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

/// Route values for [RecordDetailBloc] (registerFactoryParam).
typedef RecordRef = ({RecordKind kind, String id});

/// Is an appointment still ahead (after today, compared at the date's own precision)?
bool isUpcoming(AppointmentData a) =>
    a.date.isNotEmpty &&
    isBeforeAtPrecision(todayKey(), 'exact', a.date, a.datePrecision);

/// A new, empty record of [kind]. Nothing is pre-selected: a history draft has no type yet (''). With [day]
/// (she came from a day: its page in Records, or the log page) that day is already filled in as the date, so
/// what she adds from a day lands on that day; she can still change it. A day that is not a past or present
/// date key is ignored.
RecordData blankRecord(RecordKind kind, {String? day}) {
  final d = _dayOrEmpty(day);
  return switch (kind) {
    RecordKind.medicine => MedicineData(name: '', dose: '', started: d),
    RecordKind.appointment => AppointmentData(date: d),
    _ => HistoryData(type: '', date: d),
  };
}

final _dateKey = RegExp(r'^\d{4}-\d{2}-\d{2}$');

String _dayOrEmpty(String? day) =>
    day != null && _dateKey.hasMatch(day) && day.compareTo(todayKey()) <= 0
    ? day
    : '';

/// A copy of a saved record with the fields older records may lack filled in, so every input is controlled.
RecordData normaliseRecord(RecordKind kind, RecordData data) {
  final copy = recordDataFromJson(
    kind,
    jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>,
  );
  if (copy is MedicineData) copy.dose ??= '';
  return copy;
}

/// Trim free text before saving; Sam's words are otherwise kept exactly as written.
RecordData cleanedRecord(RecordKind kind, RecordData d) {
  final c = normaliseRecord(kind, d);
  if (c is MedicineData) {
    c
      ..name = c.name.trim()
      ..dose = c.dose?.trim() ?? ''
      ..happened = c.happened.trim()
      ..sideEffects = c.sideEffects?.trim() ?? '';
  } else if (c is AppointmentData) {
    c
      ..who = c.who.trim()
      ..why = c.why.trim()
      ..said = c.said?.trim() ?? ''
      ..told = c.told.trim()
      ..tests = c.tests.trim()
      ..next = c.next.trim()
      ..notes = c.notes.trim();
  } else if (c is HistoryData) {
    c
      ..told = c.told.trim()
      ..done = c.done.trim()
      ..result = c.result.trim();
  }
  return c;
}

/// What counts as a change for the "Discard changes?" guard: trimmed text, and a date's precision only when a
/// date is actually set (tapping "Around" before picking a year isn't an edit).
String recordSignature(RecordKind kind, RecordData d) {
  final out = Map<String, dynamic>.of(cleanedRecord(kind, d).toJson());
  for (final (date, prec) in const [
    ('started', 'startedPrecision'),
    ('stopped', 'stoppedPrecision'),
    ('date', 'datePrecision'),
  ]) {
    if (out.containsKey(date) && (out[date] == null || out[date] == '')) {
      out.remove(prec);
    }
  }
  final keys = out.keys.toList()..sort();
  return jsonEncode({for (final k in keys) k: out[k]});
}

/// The kind of health history that is her own account of what she was told (a stored value, one of the
/// shared `historyTypes`).
const _toldByDoctor = 'Told to me by a doctor';

/// What's still needed before Save is enabled, as records.json keys ([] = ready). Joined by the view:
/// "Add a name and when you started to save."
List<String> missingFor(RecordKind kind, RecordData d) {
  if (d is MedicineData) {
    return [
      if (d.name.trim().isEmpty) 'records.need_name',
      if (d.started.isEmpty) 'records.need_started',
    ];
  }
  if (d is AppointmentData) {
    return [
      if (d.who.trim().isEmpty && d.seenBy == null) 'records.need_who',
      if (d.date.isEmpty) 'records.need_date',
    ];
  }
  final h = d as HistoryData;
  return [
    if (h.type.isEmpty) 'records.need_what',
    if (h.date.isEmpty) 'records.need_when',
    // "Told to me by a doctor" with nothing written down says nothing: its row in Records would be those
    // five words and its line in the report would be empty (19 Dec 2026, a tester saved one). A test, a
    // procedure or an emergency visit is a fact by itself, on its date.
    if (h.type == _toldByDoctor &&
        h.told.trim().isEmpty &&
        h.done.trim().isEmpty &&
        h.result.trim().isEmpty)
      'records.need_told',
  ];
}

/// The "Discard changes?" card. [held]: a back swipe / system back was held (pop it on Discard); otherwise our
/// own Back was pressed (call onDone on Discard).
class DiscardAsk {
  const DiscardAsk({required this.held});
  final bool held;
}

class RecordDetailBloc extends BaseBloc {
  RecordDetailBloc(
    super.dataManager,
    this._records,
    RecordRef ref, {
    String? day,
  }) : kind = ref.kind,
       id = ref.id {
    if (isNew) {
      _fill(blankRecord(kind, day: day));
    } else {
      final existing = _existing();
      if (existing != null) _fill(normaliseRecord(kind, existing.data));
    }
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;
  final RecordKind kind;
  final String id;

  bool get isNew => id == 'new';

  /// The form. Null until the record is found (opened before records finished loading).
  RecordData? draft;

  /// Signature of the form as it opened — anything different is an unsaved edit.
  String? _baseline;
  String? _current;

  /// Bumped on every edit, for widgets that read the whole draft.
  int revision = 0;
  bool busy = false;

  /// records.json key, '' when none.
  String error = '';
  bool confirming = false;
  DiscardAsk? discardAsk;

  /// Set once she has chosen to leave (Save, Delete, Discard, or Back with nothing changed).
  bool leaving = false;

  /// Records have loaded at least once, so a missing record really is gone.
  bool get loaded => _records.loadedFor != null;

  Rec<RecordData>? _existing() {
    final now = _records.idNow(id);
    for (final r in _records.records.of(kind)) {
      if (r.id == now) return r;
    }
    return null;
  }

  void _fill(RecordData d) {
    draft = d;
    _baseline = _current = recordSignature(kind, d);
  }

  // Opened before records finished loading (deep link): fill the form once the record arrives.
  void _onRecords() {
    if (draft == null) {
      final existing = _existing();
      if (existing != null) _fill(normaliseRecord(kind, existing.data));
    }
    notify();
  }

  bool get dirty => draft != null && _baseline != null && _current != _baseline;

  /// records.json key for the stop-before-start check, '' when fine.
  String get rangeError {
    final d = draft;
    if (d is MedicineData &&
        isBeforeAtPrecision(
          d.stopped,
          d.stoppedPrecision,
          d.started,
          d.startedPrecision,
        )) {
      return 'records.stop_before_start';
    }
    return '';
  }

  List<String> get missing =>
      draft == null ? const [] : missingFor(kind, draft!);

  // An existing entry saves only once something changed (N18, same as Bleeding detail).
  bool get canSave =>
      missing.isEmpty && rangeError.isEmpty && !busy && (isNew || dirty);

  /// Change the draft in place (the view casts to the kind's data class).
  void edit(void Function(RecordData d) change) {
    final d = draft;
    if (d == null) return;
    change(d);
    error = '';
    _current = recordSignature(kind, d);
    revision++;
    notify();
  }

  /// Our own Back. True: leave now. False: "Discard changes?" is showing.
  bool requestBack() {
    if (!dirty) {
      leaving = true;
      return true;
    }
    discardAsk = const DiscardAsk(held: false);
    notify();
    return false;
  }

  /// A back swipe / system back while there are unsaved edits.
  void holdPop() {
    discardAsk = const DiscardAsk(held: true);
    notify();
  }

  /// Returns the ask that was showing (null if none).
  DiscardAsk? discard() {
    final ask = discardAsk;
    leaving = true;
    discardAsk = null;
    notify();
    return ask;
  }

  void keepEditing() {
    discardAsk = null;
    notify();
  }

  void askDelete() {
    confirming = true;
    notify();
  }

  void cancelDelete() {
    confirming = false;
    notify();
  }

  /// The last save is on this phone and still waiting to be sent (no connection, or a slow one).
  bool savedPending = false;

  /// True when saved (the view toasts `kindInfo[kind].saved` and leaves).
  Future<bool> save() async {
    if (!canSave) return false;
    busy = true;
    error = '';
    notify();
    try {
      final data = cleanedRecord(kind, draft!);
      if (isNew) {
        savedPending = (await _records.create(kind, data)).pending;
      } else {
        await _records.update(kind, id, data);
      }
      leaving = true;
      return true;
    } catch (_) {
      error = 'records.save_failed';
      return false;
    } finally {
      busy = false;
      notify();
    }
  }

  /// True when deleted (the view toasts `kindInfo[kind].deleted` and leaves).
  Future<bool> delete() async {
    if (busy) return false;
    busy = true;
    error = '';
    notify();
    try {
      await _records.remove(kind, id);
      leaving = true;
      return true;
    } catch (_) {
      confirming = false;
      error = 'records.delete_failed';
      return false;
    } finally {
      busy = false;
      notify();
    }
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
