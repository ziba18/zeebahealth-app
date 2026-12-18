// The log page's logic: one page for a day, one Save. What it writes must be what the older screens wrote (the
// quick number, the note, one period day per date), so her charts and report read old and new entries alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/log_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/save_moment_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;
  late RecordsBloc records;
  late CaptureBloc capture;
  late SaveMomentBloc moment;
  var online = true;
  final posted = <Map<String, dynamic>>[];
  var onServer = <Map<String, dynamic>>[];

  /// Starts the app's record with [onServer] already on it.
  Future<void> start() async {
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      if (o.method == 'POST' && o.path == '/records') {
        if (!online) return const Reply.offline();
        final body = (o.data as Map).cast<String, dynamic>();
        posted.add(body);
        return Reply(201, {
          'id': 'n${posted.length}',
          'kind': body['kind'],
          'data': body['data'],
          'created_at': 'now',
        });
      }
      return Reply(200, {'records': onServer, 'next_cursor': null});
    });
    records = RecordsBloc(dm);
    await records.load('u1');
    capture = CaptureBloc(dm)..openCapture();
    moment = SaveMomentBloc(dm);
  }

  setUp(() {
    online = true;
    posted.clear();
    onServer = [];
  });
  tearDown(() async {
    records.dispose();
    capture.dispose();
    moment.dispose();
    await disposeTestStorage();
  });

  LogBloc bloc([CaptureOptions o = const CaptureOptions()]) =>
      LogBloc(dm, records, capture, moment, o);

  Map<String, dynamic> dataOf(Map<String, dynamic> body) =>
      (body['data'] as Map).cast<String, dynamic>();

  test('nothing entered: nothing to save, and closing does not ask', () async {
    await start();
    final b = bloc();
    expect(b.date, todayKey());
    expect(b.dirty, isFalse);
    expect(b.canSave, isFalse);
    expect(await b.save(failedMessage: 'x'), isNull);
    b.requestClose();
    expect(b.confirmClose, isFalse);
    expect(capture.open, isFalse);
    expect(posted, isEmpty);
    b.dispose();
  });

  test('one number is a complete entry, written as the quick entry', () async {
    await start();
    final b = bloc()..setPain(6);
    expect(b.canSave, isTrue);
    final r = await b.save(failedMessage: 'x');
    expect(r, isNotNull);
    expect(r!.entry, isTrue);
    expect(r.pain, 6);
    expect(r.hard, isFalse);
    expect(r.bleeding, isNull);
    expect(r.pending, isFalse);
    expect(r.date, todayKey());
    expect(posted, hasLength(1));
    expect(posted.single['kind'], 'symptom');
    final data = dataOf(posted.single);
    expect(data['source'], 'quick');
    expect(data['worst'], 6);
    expect(data['score'], 6);
    expect(data['date'], todayKey());
    expect(data['words'] ?? '', '');
    // The page closes itself.
    expect(capture.open, isFalse);
    b.dispose();
  });

  test('a number of 8 or more is a hard day', () async {
    await start();
    final b = bloc()..setPain(9);
    final r = await b.save(failedMessage: 'x');
    expect(r!.hard, isTrue);
    b.dispose();
  });

  test(
    'a number with where, what it stopped and her words is one note',
    () async {
      await start();
      final b = bloc()
        ..setPain(7)
        ..setZones(['Lower back'])
        ..setImpacts(['Cancelled plans'])
        ..setWords('Could not stand up straight');
      final r = await b.save(failedMessage: 'x');
      expect(r!.pain, 7);
      expect(posted, hasLength(1));
      final data = dataOf(posted.single);
      expect(data['source'], 'typed');
      expect(data['worst'], 7);
      expect(data['zones'], ['Lower back']);
      expect(data['impacts'], ['Cancelled plans']);
      expect(data['words'], 'Could not stand up straight');
      b.dispose();
    },
  );

  test(
    'her words alone are a note, and a number she wrote in them is read',
    () async {
      await start();
      final b = bloc()..setWords('Pelvic pain, 7 out of 10');
      expect(b.pain, isNull);
      final r = await b.save(failedMessage: 'x');
      final data = dataOf(posted.single);
      expect(data['words'], 'Pelvic pain, 7 out of 10');
      expect(data['worst'], 7);
      expect(r!.pain, 7);
      b.dispose();
    },
  );

  test('the number she chose wins over a number in her words', () async {
    await start();
    final b = bloc()
      ..setPain(4)
      ..setWords('It was 9 out of 10 last night');
    await b.save(failedMessage: 'x');
    expect(dataOf(posted.single)['worst'], 4);
    b.dispose();
  });

  test('bleeding alone is one period day, started, with how heavy', () async {
    await start();
    final b = bloc();
    expect(b.bleed, DayBleed.none);
    b.setBleed(logBleedBleeding);
    b.setFlow('Heavy');
    expect(b.hasEntry, isFalse);
    expect(b.canSave, isTrue);
    final r = await b.save(failedMessage: 'x');
    expect(r!.entry, isFalse);
    expect(r.pain, isNull);
    expect(r.bleeding, DayBleed.bleeding);
    expect(posted, hasLength(1));
    expect(posted.single['kind'], 'period_day');
    final data = dataOf(posted.single);
    expect(data['date'], todayKey());
    expect(data['status'], 'started');
    expect(data['flow'], 'Heavy');
    b.dispose();
  });

  test('spotting has no flow, even when one was chosen first', () async {
    await start();
    final b = bloc()
      ..setBleed(logBleedBleeding)
      ..setFlow('Light')
      ..setBleed(logBleedSpotting);
    expect(b.flow, isNull);
    await b.save(failedMessage: 'x');
    final data = dataOf(posted.single);
    expect(data['status'], 'spotting');
    expect(data['flow'], isNull);
    b.dispose();
  });

  test('pain and bleeding in one save: one period day and one entry', () async {
    await start();
    final b = bloc()
      ..setPain(5)
      ..setBleed(logBleedBleeding);
    final r = await b.save(failedMessage: 'x');
    expect(r!.pain, 5);
    expect(r.bleeding, DayBleed.bleeding);
    expect(posted.map((p) => p['kind']), ['period_day', 'symptom']);
    b.dispose();
  });

  test(
    '0 is "no pain": where and what it stopped are not asked, and not '
    'written, though her answers are kept if she goes back to a number',
    () async {
      await start();
      final b = bloc()
        ..setPain(5)
        ..setZones(['Lower back'])
        ..setImpacts(['Cancelled plans'])
        ..setPain(0);
      expect(b.asksAboutPain, isFalse);
      b.setPain(4);
      expect(b.asksAboutPain, isTrue);
      expect(b.zones, ['Lower back']);
      b.setPain(0);
      await b.save(failedMessage: 'x');
      final data = dataOf(posted.single);
      expect(data['source'], 'quick');
      expect(data['worst'], 0);
      expect(data['zones'], isNull);
      expect(data['impacts'], isNull);
      b.dispose();
    },
  );

  test('taking bleeding off a day is said before it is saved', () async {
    onServer = [
      {
        'id': 'p1',
        'kind': 'period_day',
        'data': {
          'date': todayKey(),
          'status': 'started',
          'flow': 'Light',
          'note': 'Clots in the morning',
        },
        'created_at': 'now',
      },
    ];
    await start();
    final b = bloc();
    // Words the older form saved with the bleeding go when the bleeding goes: the page can say so.
    expect(b.savedBleedingNote, 'Clots in the morning');
    expect(b.removesBleeding, isFalse);
    b.setBleed(null);
    expect(b.removesBleeding, isTrue);
    expect(b.dirty, isTrue);
    b.setBleed(logBleedSpotting);
    expect(b.removesBleeding, isFalse);
    b.dispose();
  });

  test(
    'tapping the same bleeding answer twice leaves nothing to save',
    () async {
      await start();
      final b = bloc()..setBleed(logBleedSpotting);
      expect(b.dirty, isTrue);
      b.setBleed(null);
      expect(b.bleed, DayBleed.none);
      expect(b.dirty, isFalse);
      b.dispose();
    },
  );

  test(
    'the page opens with what her record already holds for the day',
    () async {
      onServer = [
        {
          'id': 'p1',
          'kind': 'period_day',
          'data': {'date': todayKey(), 'status': 'started', 'flow': 'Medium'},
          'created_at': 'now',
        },
      ];
      await start();
      final b = bloc();
      expect(b.bleed, DayBleed.bleeding);
      expect(b.flow, 'Medium');
      expect(b.hadBleeding, isTrue);
      // Already on her record: opening the page is not a change.
      expect(b.bleedingChanged, isFalse);
      expect(b.dirty, isFalse);
      b.setFlow('Heavy');
      expect(b.bleedingChanged, isTrue);
      b.setFlow('Medium');
      expect(b.bleedingChanged, isFalse);
      b.setBleed(null);
      expect(b.bleedingChanged, isTrue);
      b.dispose();
    },
  );

  test('another day: the entry is for that day and carries no time', () async {
    await start();
    final yesterday = addDays(todayKey(), -1);
    final b = bloc(CaptureOptions(date: yesterday));
    expect(b.isToday, isFalse);
    b.setPain(3);
    final r = await b.save(failedMessage: 'x');
    expect(r!.date, yesterday);
    final data = dataOf(posted.single);
    expect(data['date'], yesterday);
    expect(data.containsKey('createdAt') && data['createdAt'] != null, isFalse);
    b.dispose();
  });

  test('choosing another day keeps what she entered', () async {
    await start();
    final yesterday = addDays(todayKey(), -1);
    final b = bloc()
      ..setPain(2)
      ..setBleed(logBleedSpotting)
      ..toggleChoosingDate();
    expect(b.choosingDate, isTrue);
    b.chooseDate(yesterday);
    expect(b.choosingDate, isFalse);
    expect(b.date, yesterday);
    expect(b.pain, 2);
    expect(b.bleed, DayBleed.spotting);
    b.dispose();
  });

  test(
    'with something entered, closing asks first; discarding closes',
    () async {
      await start();
      final b = bloc()..setPain(4);
      b.requestClose();
      expect(b.confirmClose, isTrue);
      expect(capture.open, isTrue);
      // The X on that card means "keep editing".
      b.requestClose();
      expect(b.confirmClose, isFalse);
      expect(capture.open, isTrue);
      b.requestClose();
      b.close();
      expect(capture.open, isFalse);
      expect(posted, isEmpty);
      b.dispose();
    },
  );

  test(
    'offline: it is saved on this phone, and the page still closes',
    () async {
      await start();
      online = false;
      final b = bloc()..setPain(6);
      final r = await b.save(failedMessage: 'x');
      expect(r, isNotNull);
      expect(r!.pending, isTrue);
      expect(capture.open, isFalse);
      expect(records.records.symptom, hasLength(1));
      b.dispose();
    },
  );

  test('the starter words and tag she came in with are kept', () async {
    await start();
    final b = bloc(const CaptureOptions(words: 'Woke at 3am', tag: 'Tired'));
    expect(b.words, 'Woke at 3am');
    expect(b.dirty, isTrue);
    await b.save(failedMessage: 'x');
    final data = dataOf(posted.single);
    expect(data['words'], 'Woke at 3am');
    expect(data['tag'], 'Tired');
    b.dispose();
  });
}
