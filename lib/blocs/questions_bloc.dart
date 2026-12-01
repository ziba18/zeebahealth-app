// "Questions to ask your GP" (port of the state in rn_legacy/app/(tabs)/doctor/questions.tsx): a fixed list, the
// same for everyone and in the same order (shared domain/learn/pages.dart). She taps the ones she wants; they join
// her own questions word for word and print on the report. Nothing is pre-ticked or suggested from her records.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'doctor_bloc.dart';
import 'records_bloc.dart';

/// Same limit as the editor on the For my doctor tab.
const maxQuestions = 8;

enum QuestionsError { none, full, save }

class QuestionsBloc extends BaseBloc {
  QuestionsBloc(super.dataManager, this.doctor, this._records);

  final DoctorBloc doctor;
  final RecordsBloc _records;

  QuestionsError error = QuestionsError.none;

  AgendaBlock? get _block => agendaBlockOf(doctor.agenda, '');
  String get priority => _block?.priority ?? '';
  List<String> get questions => _block?.questions ?? const [];
  bool get full => questions.length >= maxQuestions;

  /// Adds or removes [q]. Returns false when nothing changed (the list is full).
  Future<bool> toggle(String q) async {
    final qs = questions;
    final has = qs.contains(q);
    if (!has && qs.length >= maxQuestions) {
      error = QuestionsError.full;
      notify();
      return false;
    }
    error = QuestionsError.none;
    final next = [
      priority,
      ...(has ? qs.where((x) => x != q) : [...qs, q]),
    ].where((s) => s.isNotEmpty).join('\n');
    doctor.setAgenda(next);
    notify();
    try {
      await _records.saveDoctorNote(next);
    } catch (_) {
      error = QuestionsError.save;
      notify();
    }
    return true;
  }
}
