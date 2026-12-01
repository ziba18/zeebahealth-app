// Session state for the For my doctor builder and the one document built from it. Port of the zustand store +
// useDoctorDoc() hook in rn_legacy/components/zeeba/doctor/useDoctorDoc.ts (pure part: shared
// domain/doctor/doctor_doc.dart). A GetIt lazy singleton (locator/doctor_blocs.dart): the RN store lived until the
// app was closed, so the tab, Questions and Show on screen all read and change the same choices. Each doctor page
// provides it with ChangeNotifierProvider.value.
//
// One model feeds the dashboard, the page preview, Show on screen, the plain-text share and the PDF, so they can
// never say different things. buildDoctorDoc runs only when records, her name, the builder choices or the day
// change (RN useMemo), never on every build.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';
import 'user_bloc.dart';

class DoctorBloc extends BaseBloc {
  DoctorBloc(super.dataManager, this._records, this._user) {
    _records.addListener(_onRecords);
    _user.addListener(_onUser);
    _userId = _user.user?.id;
    _loadSaved();
  }

  final RecordsBloc _records;
  final UserBloc _user;

  DoctorBuilderState _state = const DoctorBuilderState();
  DoctorBuilderState get builder => _state;

  String? _userId;
  String _savedNote = '';

  // ---- the cached document ----------------------------------------------------------------
  DoctorDocResult? _result;
  Buckets? _forRecords;
  String? _forName;
  DoctorBuilderState? _forState;
  String? _forToday;

  /// Today's key (pinned in design preview).
  String get today => todayKey();

  DoctorDocResult get result {
    final records = _records.records;
    final name = _user.profile?.displayName;
    final day = today;
    final cached = _result;
    if (cached != null &&
        identical(records, _forRecords) &&
        name == _forName &&
        identical(_state, _forState) &&
        day == _forToday) {
      return cached;
    }
    _forRecords = records;
    _forName = name;
    _forState = _state;
    _forToday = day;
    final r = buildDoctorDoc(records, name, _state, day);
    final from = r.doc.from;
    _olderData =
        records.symptom.any((x) => x.data.date.compareTo(from) < 0) ||
        records.periodDay.any((x) => x.data.date.compareTo(from) < 0);
    return _result = r;
  }

  bool _olderData = false;

  /// She has notes or bleeding days from before the chosen time span (the empty state suggests a longer one).
  bool get olderData {
    result;
    return _olderData;
  }

  DoctorDoc get doc => result.doc;

  /// The appointment note saved on the server ('' when none).
  String get savedNote => _savedNote;

  // ---- builder fields ---------------------------------------------------------------------
  VisitType? get visitType => _state.visitType;
  String get agenda => _state.agenda;
  Map<SectionId, bool> get include => _state.include;
  Audience get audience => _state.audience;

  // ---- actions ----------------------------------------------------------------------------
  void _set(DoctorBuilderState next) {
    if (identical(next, _state)) return;
    _state = next;
    notify();
  }

  void setAudience(Audience a) => _set(_state.setAudience(a));
  void hideQuote(String key) => _set(_state.hideQuote(key));
  void showAllQuotes() => _set(_state.showAllQuotes());
  void setVisitType(VisitType? v) => _set(_state.setVisitType(v));
  void setRange(RangeChoice r) => _set(_state.setRange(r));
  void setAgenda(String t) => _set(_state.setAgenda(t));

  /// Show the saved agenda once loaded, unless she already typed this session.
  void loadAgenda(String t) => _set(_state.loadAgenda(t));
  void setInclude(SectionId id, bool on) => _set(_state.setInclude(id, on));

  // ---- listeners --------------------------------------------------------------------------
  /// RN: the tab and Questions call loadAgenda(savedNote) whenever the saved note changes.
  bool _loadSaved() {
    final next = _records.records.doctorNote.firstOrNull?.data.text ?? '';
    if (next == _savedNote) return false;
    _savedNote = next;
    _state = _state.loadAgenda(next);
    return true;
  }

  void _onRecords() {
    _loadSaved();
    // The document is rebuilt lazily on the next read; listeners re-select what they show.
    notify();
  }

  void _onUser() {
    final id = _user.user?.id;
    if (id != _userId) {
      // A different account (or sign-out): her choices and typed questions never carry over to someone else.
      // (RN kept the store until the app closed; on a shared phone that could show the last person's agenda.)
      _userId = id;
      _state = const DoctorBuilderState();
      _savedNote = '';
      _loadSaved();
    }
    notify();
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    _user.removeListener(_onUser);
    super.dispose();
  }
}
