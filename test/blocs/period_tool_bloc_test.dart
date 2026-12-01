import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;
  setUp(() async => dm = await testDataManager());
  tearDown(disposeTestStorage);

  test('never asked: on only when she has logged period days', () async {
    final records = RecordsBloc(dm);
    final tool = PeriodToolBloc(dm, records);
    expect(tool.isOn, isFalse);
    records.records = const Buckets().withKind(RecordKind.periodDay, [
      Rec<PeriodDayData>(
        id: '1',
        data: PeriodDayData(date: '2026-09-01'),
        createdAt: 't',
      ),
    ]);
    expect(tool.isOn, isTrue);
  });

  test(
    'her choice wins, is kept on the phone, and is cleared on sign-out',
    () async {
      final records = RecordsBloc(dm);
      final tool = PeriodToolBloc(dm, records)..set(false);
      await Future<void>.delayed(Duration.zero);
      expect(PeriodToolBloc(dm, records).choice, 'off');
      await tool.clear();
      expect(PeriodToolBloc(dm, records).choice, isNull);
    },
  );
}
