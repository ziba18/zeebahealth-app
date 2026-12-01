// Page bloc for Profile → a records list (port of the state in rn_legacy/components/zeeba/records/RecordsList.tsx).
// One kind (medicine / appointment / history), newest first by the record's own date (sortRecords), recomputed
// only when RecordsBloc changes.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

class RecordsListBloc extends BaseBloc {
  RecordsListBloc(super.dataManager, this._records, this.kind) {
    _sort();
    _records.addListener(_onRecords);
  }

  final RecordsBloc _records;
  final RecordKind kind;

  List<Rec<RecordData>> sorted = const [];
  Buckets? _from;

  String? get loadedFor => _records.loadedFor;
  String get loadError => _records.error;

  void _sort() {
    _from = _records.records;
    sorted = sortRecords<RecordData>(kind, _records.records.of(kind));
  }

  void _onRecords() {
    if (identical(_from, _records.records)) {
      notify(); // loadedFor / error may have changed
      return;
    }
    _sort();
    notify();
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
