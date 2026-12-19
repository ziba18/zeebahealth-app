import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/edit_profile_bloc.dart';
import 'package:zeebahealth/blocs/focus_bloc.dart';
import 'package:zeebahealth/blocs/record_detail_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/records_list_bloc.dart';

import '../support/fakes.dart';

void main() {
  group('edit profile rules', () {
    test(
      'birthDateKey: all empty is "", partial or impossible dates are invalid',
      () {
        expect(birthDateKey('', '', ''), '');
        expect(birthDateKey('', '', '1990'), isNull);
        expect(birthDateKey('31', '4', '1990'), isNull);
        expect(birthDateKey('29', '2', '1991'), isNull);
        expect(birthDateKey('29', '2', '1992'), '1992-02-29');
        expect(birthDateKey('1', '1', '1899'), isNull);
        expect(birthDateKey('5', '6', '1990'), '1990-06-05');
      },
    );

    test('numberInRange', () {
      expect(numberInRange('', 14, 60), isNull);
      expect(numberInRange('13', 14, 60), isNull);
      expect(numberInRange('60', 14, 60), 60);
    });
  });

  group('record detail rules', () {
    test('missing lists what Save still needs', () {
      expect(
        missingFor(RecordKind.medicine, blankRecord(RecordKind.medicine)),
        ['records.need_name', 'records.need_started'],
      );
      expect(
        missingFor(
          RecordKind.appointment,
          AppointmentData(date: '', seenBy: 'GP'),
        ),
        ['records.need_date'],
      );
      expect(missingFor(RecordKind.history, blankRecord(RecordKind.history)), [
        'records.need_what',
        'records.need_when',
      ]);
    });

    test('what a doctor told her needs her words; a test or a procedure is a fact on its date', () {
      const day = '2026-09-01';
      expect(
        missingFor(
          RecordKind.history,
          HistoryData(type: 'Told to me by a doctor', date: day),
        ),
        ['records.need_told'],
      );
      expect(
        missingFor(
          RecordKind.history,
          HistoryData(type: 'Told to me by a doctor', date: day, told: '  '),
        ),
        ['records.need_told'],
      );
      expect(
        missingFor(
          RecordKind.history,
          HistoryData(
            type: 'Told to me by a doctor',
            date: day,
            told: 'It is probably IBS',
          ),
        ),
        isEmpty,
      );
      // An older record that holds its words in another box can still be saved.
      expect(
        missingFor(
          RecordKind.history,
          HistoryData(
            type: 'Told to me by a doctor',
            date: day,
            result: 'Referred on',
          ),
        ),
        isEmpty,
      );
      for (final type in [
        'Test or scan',
        'Procedure or surgery',
        'Emergency visit',
      ]) {
        expect(
          missingFor(RecordKind.history, HistoryData(type: type, date: day)),
          isEmpty,
        );
      }
    });

    test('a new record opened from a day starts on that day', () {
      const day = '2026-09-21';
      expect(
        (blankRecord(RecordKind.medicine, day: day) as MedicineData).started,
        day,
      );
      expect(
        (blankRecord(RecordKind.appointment, day: day) as AppointmentData).date,
        day,
      );
      expect(
        (blankRecord(RecordKind.history, day: day) as HistoryData).date,
        day,
      );
      // Only the date is filled in: Save still waits for the rest.
      expect(
        missingFor(
          RecordKind.medicine,
          blankRecord(RecordKind.medicine, day: day),
        ),
        ['records.need_name'],
      );
      // Not a day, or a day that has not come yet: left for her to fill in.
      expect(
        (blankRecord(RecordKind.appointment, day: 'x') as AppointmentData).date,
        '',
      );
      expect(
        (blankRecord(
          RecordKind.appointment,
          day: '2999-01-01',
        ) as AppointmentData).date,
        '',
      );
    });

    test(
      'an appointment is titled by her own name for it, else who she saw',
      () {
        expect(
          recordTitle(
            RecordKind.appointment,
            AppointmentData(date: '2026-09-21', who: 'Dr Patel', seenBy: 'GP'),
          ),
          'Dr Patel',
        );
        expect(
          recordTitle(
            RecordKind.appointment,
            AppointmentData(date: '2026-09-21', seenBy: 'Gynaecology'),
          ),
          'Gynaecology',
        );
        expect(
          recordTitle(RecordKind.appointment, AppointmentData(date: '')),
          'Appointment',
        );
      },
    );

    test('signature ignores trailing spaces and a precision with no date', () {
      final a = MedicineData(name: 'Naproxen', dose: '');
      final b = MedicineData(
        name: 'Naproxen  ',
        dose: '',
        startedPrecision: 'month',
      );
      expect(
        recordSignature(RecordKind.medicine, a),
        recordSignature(RecordKind.medicine, b),
      );
      b.started = '2025-04-01';
      expect(
        recordSignature(RecordKind.medicine, a),
        isNot(recordSignature(RecordKind.medicine, b)),
      );
    });

    test('isUpcoming compares at the date precision', () {
      expect(isUpcoming(AppointmentData(date: '')), isFalse);
      expect(isUpcoming(AppointmentData(date: addDays(todayKey(), 3))), isTrue);
      expect(
        isUpcoming(
          AppointmentData(
            date: toKey(parseKey(todayKey()).y, 0, 1),
            datePrecision: 'year',
          ),
        ),
        isFalse,
      );
    });
  });

  group('blocs on a DataManager', () {
    late DataManager dm;
    setUp(() async {
      dm = await testDataManager(
        secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
      );
    });
    tearDown(disposeTestStorage);

    test('FocusBloc keeps her areas on the phone', () async {
      final bloc = FocusBloc(dm);
      expect(bloc.areas, isEmpty);
      bloc.set(['serious', 'bleeding']);
      await Future<void>.delayed(Duration.zero);
      expect(jsonDecode(dm.pref(focusPrefKey)!), ['serious', 'bleeding']);
      expect(FocusBloc(dm).areas, ['serious', 'bleeding']);
      // A goal about one topic puts it first on Today; the other goal adds nothing.
      expect(bloc.topics(['Pain', 'Bleeding', 'Tired', 'Mood']), [
        'Bleeding',
        'Pain',
        'Tired',
        'Mood',
      ]);
    });

    test('FocusBloc reads an unreadable value as none chosen', () async {
      await dm.setPref(focusPrefKey, '{oops');
      expect(FocusBloc(dm).areas, isEmpty);
    });

    test(
      'RecordsListBloc sorts newest first and follows RecordsBloc',
      () async {
        final rows = [
          {
            'id': 'a',
            'kind': 'medicine',
            'data': MedicineData(name: 'A', started: '2020-01-01').toJson(),
            'created_at': '',
          },
          {
            'id': 'b',
            'kind': 'medicine',
            'data': MedicineData(name: 'B', started: '2024-01-01').toJson(),
            'created_at': '',
          },
        ];
        dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
          if (o.method == 'GET') {
            return Reply(200, {'records': rows, 'next_cursor': null});
          }
          final body = (o.data as Map).cast<String, dynamic>();
          return Reply(201, {
            'id': 'c',
            'kind': body['kind'],
            'data': body['data'],
            'created_at': '',
          });
        });
        final records = RecordsBloc(dm);
        await records.load('u1');
        final list = RecordsListBloc(dm, records, RecordKind.medicine);
        expect(list.sorted.map((r) => r.id), ['b', 'a']);
        await records.create(
          RecordKind.medicine,
          MedicineData(name: 'C', started: '2022-05-01'),
        );
        expect(list.sorted.map((r) => r.id), ['b', 'c', 'a']);
        list.dispose();
        records.dispose();
      },
    );

    test('RecordDetailBloc: new record saves once ready; an existing one only after a change', () async {
      final saved = <Map>[];
      dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
        if (o.method == 'GET') {
          return Reply(200, {
            'records': [
              {
                'id': 'h1',
                'kind': 'history',
                'data': HistoryData(
                  type: 'Test or scan',
                  date: '2023-01-01',
                ).toJson(),
                'created_at': '',
              },
            ],
            'next_cursor': null,
          });
        }
        saved.add({'method': o.method, 'path': o.path, 'data': o.data});
        if (o.method == 'POST') {
          final body = (o.data as Map).cast<String, dynamic>();
          return Reply(201, {
            'id': 'n',
            'kind': body['kind'],
            'data': body['data'],
            'created_at': '',
          });
        }
        return const Reply(200, {});
      });
      final records = RecordsBloc(dm);
      await records.load('u1');

      final fresh = RecordDetailBloc(dm, records, (
        kind: RecordKind.history,
        id: 'new',
      ));
      expect(fresh.canSave, isFalse);
      fresh.edit(
        (d) => (d as HistoryData)
          ..type = 'Emergency visit'
          ..date = '2024-02-01'
          ..told = '  sent home  ',
      );
      expect(fresh.canSave, isTrue);
      expect(await fresh.save(), isTrue);
      expect(((saved.last['data'] as Map)['data'] as Map)['told'], 'sent home');

      final existing = RecordDetailBloc(dm, records, (
        kind: RecordKind.history,
        id: 'h1',
      ));
      expect(existing.dirty, isFalse);
      expect(existing.canSave, isFalse);
      expect(existing.requestBack(), isTrue);
      existing.leaving = false;
      existing.edit((d) => (d as HistoryData).result = 'clear');
      expect(existing.dirty, isTrue);
      expect(existing.requestBack(), isFalse);
      expect(existing.discardAsk?.held, isFalse);
      expect(await existing.save(), isTrue);
      expect(saved.last['path'], '/records/h1');
      fresh.dispose();
      existing.dispose();
      records.dispose();
    });
  });
}
