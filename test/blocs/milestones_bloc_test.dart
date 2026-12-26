import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;
  late RecordsBloc records;
  late UserBloc user;
  late MilestonesBloc bloc;
  var serverNotes = <Map<String, dynamic>>[];

  Map<String, dynamic> row(String id, String date, {num? worst}) => {
    'id': id,
    'kind': 'symptom',
    'data': {'date': date, 'words': 'note', 'worst': ?worst},
    'created_at': 'now',
  };

  Future<void> boot({bool preview = false}) async {
    SharedEnv.init(apiUrl: 'http://test', isPreview: preview);
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    var seq = 0;
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      if (o.method == 'GET' && o.path == '/records') {
        return Reply(200, {'records': serverNotes, 'next_cursor': null});
      }
      if (o.method == 'POST' && o.path == '/records') {
        final body = o.data as Map;
        final r = {
          'id': 'n${++seq}',
          'kind': body['kind'],
          'data': body['data'],
          'created_at': 'now',
        };
        serverNotes.add(r);
        return Reply(201, r);
      }
      return const Reply(204);
    });
    records = RecordsBloc(dm);
    user = UserBloc(dm)
      ..setUser(const AuthUser({'id': 'u1', 'email': 'sam@example.com'}));
    bloc = MilestonesBloc(dm, records, user);
  }

  Future<void> note(String date, {num? worst}) async {
    await records.create(
      RecordKind.symptom,
      SymptomData(date: date, words: 'note', worst: worst),
    );
    await bloc.idle;
  }

  Future<void> load() async {
    await records.load('u1');
    await bloc.idle;
  }

  setUp(() => serverNotes = []);
  tearDown(() async {
    bloc.dispose();
    records.dispose();
    user.dispose();
    await disposeTestStorage();
    SharedEnv.init(apiUrl: 'http://test');
  });

  test('the first note fires `first`, once', () async {
    await boot();
    await load();
    expect(bloc.ready, isTrue);
    expect(bloc.next, isNull);
    await note('2026-11-01');
    expect(bloc.saved.queue, [MilestoneId.first]);
    expect(bloc.next, MilestoneId.first);
    await bloc.markSeen(MilestoneId.first);
    expect(bloc.next, isNull);
    await note('2026-11-01');
    expect(bloc.next, isNull);
    expect(bloc.saved.done.keys, contains(MilestoneId.first));
  });

  test('day thresholds fire once each; a second note on the same day is not a new day', () async {
    serverNotes = [row('a', '2026-11-01'), row('b', '2026-11-02')];
    await boot();
    await load();
    expect(
      bloc.next,
      isNull,
      reason: 'what was already on the record is marked quietly',
    );
    expect(bloc.saved.done.keys, contains(MilestoneId.first));
    expect(bloc.days, 2);

    await note('2026-11-03');
    expect(bloc.saved.queue, [MilestoneId.days3]);
    expect(bloc.days, 3);
    await bloc.markSeen(MilestoneId.days3);
    await note('2026-11-03');
    expect(bloc.next, isNull);
    await note('2026-11-04');
    expect(bloc.next, isNull);
    await note('2026-11-05');
    expect(bloc.saved.queue, [MilestoneId.days5]);
    await bloc.markSeen(MilestoneId.days5);
    await note('2026-11-06');
    expect(bloc.next, isNull);
    await note('2026-11-07');
    expect(bloc.saved.queue, [MilestoneId.days7]);
  });

  test(
    'a hard day holds the celebration until an easier entry on a later day',
    () async {
      serverNotes = [row('a', '2026-11-01'), row('b', '2026-11-02')];
      await boot();
      await load();
      await note('2026-11-03', worst: 9);
      expect(bloc.next, isNull);
      expect(bloc.saved.held.single.id, MilestoneId.days3);

      // Easier, but the same day: still held.
      await note('2026-11-03', worst: 2);
      expect(bloc.next, isNull);
      expect(bloc.saved.held, hasLength(1));

      await note('2026-11-04', worst: 3);
      expect(bloc.saved.held, isEmpty);
      expect(bloc.saved.queue, [MilestoneId.days3]);
    },
  );

  test('several days in one save: one celebration, the highest', () async {
    serverNotes = [row('a', '2026-10-01')];
    await boot();
    await load();
    await records.savePeriodDays([
      for (final d in ['01', '02', '03', '04'])
        PeriodDayData(date: '2026-11-$d', status: 'ongoing'),
    ]);
    await bloc.idle;
    expect(bloc.days, 5);
    expect(bloc.saved.queue, [MilestoneId.days5]);
    expect(bloc.saved.done.keys, contains(MilestoneId.days3));
  });

  test('the first shared report is queued once', () async {
    await boot();
    await load();
    bloc.reportShared();
    await bloc.idle;
    expect(bloc.saved.queue, [MilestoneId.shared]);
    bloc.reportShared();
    await bloc.idle;
    expect(bloc.saved.queue, [MilestoneId.shared]);
  });

  test('kept on the phone per user and read back by a new session', () async {
    await boot();
    await load();
    await note('2026-11-01');
    await bloc.markSeen(MilestoneId.first);
    bloc.reportShared();
    await bloc.idle;

    final disk = readMilestonesDisk(dm.pref(milestonesPrefKey));
    expect(disk.keys, ['u1']);
    expect(disk['u1']!.done.keys, contains(MilestoneId.first));
    expect(disk['u1']!.queue, [MilestoneId.shared]);

    // A fresh start on the same phone.
    final records2 = RecordsBloc(dm);
    final bloc2 = MilestonesBloc(dm, records2, user);
    await records2.load('u1');
    await bloc2.idle;
    expect(bloc2.saved.done.keys, contains(MilestoneId.first));
    expect(bloc2.saved.queue, [MilestoneId.shared]);
    bloc2.dispose();
    records2.dispose();
  });

  test('signing out forgets what is in memory', () async {
    await boot();
    await load();
    await note('2026-11-01');
    expect(bloc.next, MilestoneId.first);
    await user.signOut();
    await bloc.idle;
    expect(bloc.ready, isFalse);
    expect(bloc.userId, isNull);
    expect(bloc.next, isNull);
    // The records emptying too (the shell resets them) changes nothing more.
    await records.reset();
    await bloc.idle;
    expect(bloc.saved.done, isEmpty);
  });

  test('design preview: nothing is celebrated by itself and nothing is written to the phone', () async {
    await boot(preview: true);
    await records.load('u1');
    await bloc.idle;
    expect(bloc.ready, isTrue);
    expect(bloc.next, isNull);
    bloc.reportShared();
    await bloc.idle;
    expect(dm.pref(milestonesPrefKey), isNull);
  });
}
