// The log pages' logic: one entry for a day, one Save. What it writes must be what the older screens wrote (the
// quick number, the note, one period day per date), so her charts and report read old and new entries alike.
// And the pages themselves: what to log, how strong, when, anything to add.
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

  test(
    '"When did it start?" adds the days since then, heaviness not said',
    () async {
      await start();
      final today = todayKey();
      final b = bloc()..toggleBleed();
      expect(b.asksSince, isTrue);
      expect(b.sinceDays, isEmpty);
      b
        ..setHeaviness('Heavy')
        ..setSince(addDays(today, -3));
      expect(b.sinceDays, [for (var i = 3; i > 0; i--) addDays(today, -i)]);
      expect(b.asksBeforeClosing, isTrue);
      await b.save(failedMessage: 'x');
      final days = {for (final p in posted) dataOf(p)['date']: dataOf(p)};
      expect(posted, hasLength(4));
      expect(days[addDays(today, -3)]!['status'], 'started');
      expect(days[addDays(today, -2)]!['status'], 'ongoing');
      expect(days[addDays(today, -1)]!['flow'], isNull);
      expect(days[today]!['status'], 'ongoing');
      expect(days[today]!['flow'], 'Heavy');
      b.dispose();
      // The day before is on her record now: the start is known, and not asked again.
      final again = bloc()..toggleBleed();
      expect(again.asksSince, isFalse);
      again.dispose();
    },
  );

  test('the start day is forgotten with another day, or an untick', () async {
    await start();
    final today = todayKey();
    final b = bloc()
      ..toggleBleed()
      ..setSince(today);
    expect(b.since, isNull); // it began today: nothing to add
    b
      ..setSince(addDays(today, -2))
      ..toggleBleed();
    expect(b.sinceDays, isEmpty);
    b
      ..toggleBleed()
      ..setSince(addDays(today, -2))
      ..chooseDate(addDays(today, -5));
    expect(b.sinceDays, isEmpty);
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

  // ---- the pages ------------------------------------------------------------------------------

  test('the pages: what to log, how strong, when, anything to add', () async {
    await start();
    final b = bloc();
    expect(b.step, LogStep.pick);
    // Nothing ticked yet: the count is the full four, and the button is off.
    expect(b.steps, LogStep.values);
    expect(b.anyPicked, isFalse);
    expect(b.canContinue, isFalse);
    b.next();
    expect(b.step, LogStep.pick);

    b.togglePain();
    expect(b.canContinue, isTrue);
    b.next();
    expect(b.step, LogStep.rate);
    expect(b.stepNumber, 2);
    expect(b.forward, isTrue);
    // She said she is logging pain: the page waits for a number.
    expect(b.canContinue, isFalse);
    b.next();
    expect(b.step, LogStep.rate);
    b.setPain(5);
    b.next();
    expect(b.step, LogStep.when);
    b.next();
    expect(b.step, LogStep.more);
    expect(b.isLastStep, isTrue);
    expect(b.stepNumber, 4);
    expect(b.canContinue, isTrue);

    expect(b.back(), isTrue);
    expect(b.step, LogStep.when);
    expect(b.forward, isFalse);
    b
      ..back()
      ..back();
    expect(b.step, LogStep.pick);
    // There is no page before the first.
    expect(b.back(), isFalse);
    // What she chose is still there.
    expect(b.pain, 5);
    b.dispose();
  });

  test(
    'a note alone is two pages: what to log, then her words, which it needs',
    () async {
      await start();
      final b = bloc()..toggleNote();
      // Nothing to rate, and nothing to ask about pain.
      expect(b.steps, [LogStep.pick, LogStep.more]);
      b.next();
      expect(b.step, LogStep.more);
      expect(b.stepNumber, 2);
      expect(b.isLastStep, isTrue);
      // "How long" is asked about pain. A note says it in her own words.
      expect(b.asksHowLong, isFalse);
      expect(b.dirty, isFalse);
      expect(b.canContinue, isFalse);
      b.setWords('Tired all day');
      expect(b.canContinue, isTrue);
      await b.save(failedMessage: 'x');
      final data = dataOf(posted.single);
      expect(data['words'], 'Tired all day');
      b.dispose();
    },
  );

  test(
    'bleeding alone is two pages: what to log, how heavy, and Save is there',
    () async {
      await start();
      final b = bloc()..toggleBleed();
      expect(b.steps, [LogStep.pick, LogStep.rate]);
      expect(b.canContinue, isTrue);
      b.next();
      expect(b.step, LogStep.rate);
      expect(b.stepNumber, 2);
      // The last page there is: its button saves. How heavy stays optional.
      expect(b.isLastStep, isTrue);
      expect(b.canContinue, isTrue);
      b.next();
      expect(b.step, LogStep.rate);
      final r = await b.save(failedMessage: 'x');
      expect(r!.bleeding, DayBleed.bleeding);
      expect(posted.single['kind'], 'period_day');
      expect(dataOf(posted.single)['flow'], isNull);
      b.dispose();
    },
  );

  test('bleeding and a note: how heavy, then her words', () async {
    await start();
    final b = bloc()
      ..toggleBleed()
      ..toggleNote();
    expect(b.steps, [LogStep.pick, LogStep.rate, LogStep.more]);
    b.next();
    expect(b.isLastStep, isFalse);
    expect(b.canContinue, isTrue);
    b.next();
    expect(b.step, LogStep.more);
    expect(b.isLastStep, isTrue);
    b.dispose();
  });

  test('0 is "no pain": the page about where it is and what it stopped is left out', () async {
    await start();
    final b = bloc()
      ..togglePain()
      ..next();
    // No number yet: the count is the full four.
    expect(b.steps, LogStep.values);
    b.setPain(0);
    expect(b.steps, [LogStep.pick, LogStep.rate, LogStep.more]);
    expect(b.asksHowLong, isFalse);
    b.next();
    expect(b.step, LogStep.more);
    expect(b.stepNumber, 3);
    expect(b.isLastStep, isTrue);
    // Back to a number above 0 and the page is there again.
    b
      ..back()
      ..setPain(3);
    expect(b.steps, LogStep.values);
    expect(b.asksHowLong, isTrue);
    b.next();
    expect(b.step, LogStep.when);
    b.dispose();
  });

  test('"Something else": the pages step aside with nothing saved, and come back as she left them', () async {
    await start();
    final b = bloc()
      ..togglePain()
      ..next()
      ..setPain(5)
      ..back();
    expect(b.asksBeforeClosing, isTrue);
    b.setAside();
    // Out of the way, and nothing has been written.
    expect(capture.open, isFalse);
    expect(capture.suspended, isTrue);
    expect(posted, isEmpty);
    expect(records.records.symptom, isEmpty);
    // Back from the form: the same pages.
    expect(capture.resumeCapture(), isTrue);
    expect(capture.open, isTrue);
    expect(capture.resuming, isTrue);
    expect(capture.suspended, isFalse);
    expect(b.pickPain, isTrue);
    expect(b.pain, 5);
    expect(b.step, LogStep.pick);
    // Nothing stepped aside: nothing to bring back. A new log is a new log.
    capture.closeCapture();
    expect(capture.resumeCapture(), isFalse);
    capture.openCapture();
    expect(capture.resuming, isFalse);
    b.dispose();
  });

  test(
    'the day is chosen first: a ticked Bleeding follows that day\'s own record',
    () async {
      final yesterday = addDays(todayKey(), -1);
      onServer = [
        {
          'id': 'p1',
          'kind': 'period_day',
          'data': {'date': yesterday, 'status': 'started', 'flow': 'Heavy'},
          'created_at': 'now',
        },
      ];
      await start();
      // Ticked today (no bleeding on record): bleeding, how heavy not said.
      final b = bloc()..toggleBleed();
      expect(b.bleed, DayBleed.bleeding);
      expect(b.flow, isNull);
      expect(b.dirty, isTrue);
      // Yesterday already has it: the tick now shows what that day's record holds, and nothing is new.
      b.chooseDate(yesterday);
      expect(b.pickBleed, isTrue);
      expect(b.flow, 'Heavy');
      expect(b.bleedingAsSaved, isTrue);
      expect(b.dirty, isFalse);
      // And back to a day with none: bleeding again, not "none".
      b.chooseDate(todayKey());
      expect(b.bleed, DayBleed.bleeding);
      expect(b.flow, isNull);
      expect(b.dirty, isTrue);
      // An answer she gave herself is kept across days.
      b
        ..setHeaviness('Light')
        ..chooseDate(yesterday);
      expect(b.flow, 'Light');
      expect(b.bleedingChanged, isTrue);
      b.dispose();
    },
  );

  test('"How long" is saved on the entry, in her words', () async {
    await start();
    final b = bloc()
      ..togglePain()
      ..setPain(4)
      ..setHowLong(' Three days ');
    await b.save(failedMessage: 'x');
    final data = dataOf(posted.single);
    expect(data['worst'], 4);
    expect(data['duration'], 'Three days');
    // More than a number alone, so it is written as a note, not as the quick entry.
    expect(data['source'], 'typed');
    b.dispose();
  });

  test('unticking pain or the note takes what she entered with it', () async {
    await start();
    final b = bloc()
      ..togglePain()
      ..next()
      ..setPain(7)
      ..back()
      ..togglePain();
    expect(b.pickPain, isFalse);
    expect(b.pain, isNull);
    expect(b.dirty, isFalse);

    b
      ..toggleNote()
      ..setWords('Something');
    expect(b.pickNote, isTrue);
    b.toggleNote();
    expect(b.pickNote, isFalse);
    expect(b.words, '');
    expect(b.dirty, isFalse);
    b.dispose();
  });

  test('the bleeding card has one answer: spotting, or how heavy', () async {
    await start();
    final b = bloc()..toggleBleed();
    expect(b.pickBleed, isTrue);
    expect(b.bleed, DayBleed.bleeding);
    // How heavy is optional.
    expect(b.heaviness, isNull);
    expect(b.dirty, isTrue);
    b.setHeaviness('Heavy');
    expect(b.flow, 'Heavy');
    expect(b.heaviness, 'Heavy');
    b.setHeaviness(logBleedSpotting);
    expect(b.bleed, DayBleed.spotting);
    expect(b.flow, isNull);
    // A tap on the chosen answer takes it off: bleeding, heaviness not said.
    b.setHeaviness(null);
    expect(b.bleed, DayBleed.bleeding);
    expect(b.flow, isNull);
    b.toggleBleed();
    expect(b.pickBleed, isFalse);
    expect(b.dirty, isFalse);
    b.dispose();
  });

  test(
    'a day with saved bleeding: not ticked when the pages open; ticked, it can '
    'be changed or taken off',
    () async {
      onServer = [
        {
          'id': 'p1',
          'kind': 'period_day',
          'data': {'date': todayKey(), 'status': 'started', 'flow': 'Light'},
          'created_at': 'now',
        },
      ];
      await start();
      final b = bloc();
      // On her record, so not ticked: a note logged now is asked nothing about bleeding.
      expect(b.pickBleed, isFalse);
      expect(b.savedHeaviness, 'Light');
      expect(b.bleedingAsSaved, isTrue);
      expect(b.canContinue, isFalse);
      expect(b.dirty, isFalse);
      b.toggleNote();
      expect(b.steps, [LogStep.pick, LogStep.more]);
      b.toggleNote();

      // Ticked: what her record holds is there to change.
      b.toggleBleed();
      expect(b.pickBleed, isTrue);
      expect(b.bleed, DayBleed.bleeding);
      expect(b.flow, 'Light');
      expect(b.canContinue, isTrue);
      expect(b.dirty, isFalse);
      b.next();
      expect(b.step, LogStep.rate);
      // Nothing changed yet: nothing to save, and nothing of hers to lose by closing.
      expect(b.isLastStep, isTrue);
      expect(b.canContinue, isFalse);
      expect(b.asksBeforeClosing, isFalse);

      // "No bleeding this day": this page's button saves it.
      b.setBleed(null);
      expect(b.pickBleed, isTrue);
      expect(b.removesBleeding, isTrue);
      expect(b.onlyRemovesBleeding, isTrue);
      expect(b.canContinue, isTrue);
      expect(b.asksBeforeClosing, isTrue);
      // With pain ticked as well there is more to ask: the pages go on.
      b.togglePain();
      expect(b.onlyRemovesBleeding, isFalse);
      expect(b.isLastStep, isFalse);
      b.togglePain();

      // Unticked again: what her record holds for the day is back.
      b.restoreBleeding();
      expect(b.removesBleeding, isFalse);
      expect(b.flow, 'Light');
      b
        ..setBleed(null)
        ..back()
        ..toggleBleed();
      expect(b.pickBleed, isFalse);
      expect(b.bleed, DayBleed.bleeding);
      expect(b.flow, 'Light');
      expect(b.dirty, isFalse);
      b.dispose();
    },
  );

  test(
    'closing asks about what she did herself, not what a button chose for her',
    () async {
      await start();
      // The tracker's "Log this day": Bleeding is ticked for her. Closing straight away just closes.
      var b = bloc(const CaptureOptions(start: LogStart.bleeding));
      expect(b.dirty, isTrue);
      expect(b.asksBeforeClosing, isFalse);
      b.setHeaviness('Heavy');
      expect(b.asksBeforeClosing, isTrue);
      b.dispose();

      // A tick alone is not asked about (one tap puts it back), but it is hers: a form opened from
      // "Something else" brings the pages back with it.
      b = bloc()..togglePain();
      expect(b.dirty, isFalse);
      expect(b.asksBeforeClosing, isFalse);
      expect(b.holdsHers, isTrue);
      // A number is something she entered.
      b
        ..next()
        ..setPain(4);
      expect(b.asksBeforeClosing, isTrue);
      b
        ..back()
        ..togglePain();
      expect(b.asksBeforeClosing, isFalse);
      expect(b.holdsHers, isFalse);
      b.dispose();

      // A tick on Note with nothing written: nothing to lose. Her words are.
      b = bloc()..toggleNote();
      expect(b.asksBeforeClosing, isFalse);
      expect(b.holdsHers, isTrue);
      b.setWords('Woke at 3am');
      expect(b.asksBeforeClosing, isTrue);
      b.dispose();

      // A tick on Bleeding for a day with none on record: not asked about until she says how heavy.
      b = bloc()..toggleBleed();
      expect(b.dirty, isTrue);
      expect(b.asksBeforeClosing, isFalse);
      expect(b.holdsHers, isTrue);
      b.setHeaviness('Light');
      expect(b.asksBeforeClosing, isTrue);
      b.dispose();

      // Words she came in with would be lost.
      b = bloc(const CaptureOptions(words: 'Woke at 3am'));
      expect(b.asksBeforeClosing, isTrue);
      b.dispose();
    },
  );

  test('a button that says what to log opens on that page', () async {
    await start();
    var b = bloc(const CaptureOptions(start: LogStart.pain));
    expect(b.step, LogStep.rate);
    expect(b.pickPain, isTrue);
    expect(b.stepNumber, 2);
    // Nothing is entered yet, so closing does not ask.
    expect(b.dirty, isFalse);
    expect(b.back(), isTrue);
    expect(b.step, LogStep.pick);
    b.dispose();

    b = bloc(const CaptureOptions(start: LogStart.bleeding));
    expect(b.step, LogStep.rate);
    expect(b.bleed, DayBleed.bleeding);
    expect(b.dirty, isTrue);
    b.dispose();

    b = bloc(const CaptureOptions(start: LogStart.note));
    expect(b.step, LogStep.more);
    expect(b.steps, [LogStep.pick, LogStep.more]);
    expect(b.pickNote, isTrue);
    b.dispose();

    // Words she came with: the note's page, with them in the box.
    b = bloc(const CaptureOptions(words: 'Woke at 3am'));
    expect(b.step, LogStep.more);
    expect(b.pickNote, isTrue);
    b.dispose();
  });

  test(
    'the small sheets are put away together, and by a move to another page',
    () async {
      await start();
      final b = bloc(const CaptureOptions(start: LogStart.pain))..setPain(6);
      b
        ..next()
        ..toggleStopped();
      expect(b.smallSheetOpen, isTrue);
      b.closeSmallSheets();
      expect(b.smallSheetOpen, isFalse);
      b.toggleHowLong();
      expect(b.howLongOpen, isTrue);
      b.next();
      expect(b.step, LogStep.more);
      expect(b.smallSheetOpen, isFalse);
      b.toggleWhere();
      b.back();
      expect(b.whereOpen, isFalse);
      b.dispose();
    },
  );

  group('same as last time, and Save now', () {
    Map<String, dynamic> saved(String date, num worst, List<String> zones) => {
      'id': 's$date$worst',
      'kind': 'symptom',
      'data': {'date': date, 'worst': worst, 'score': worst, 'zones': zones},
      'created_at': '${date}T10:00:00.000Z',
    };

    test('fills the number and the places, never what it stopped', () async {
      onServer = [
        saved(addDays(todayKey(), -3), 7, ['Lower back']),
        saved(addDays(todayKey(), -9), 4, ['Legs']),
        saved(addDays(todayKey(), -1), 0, const []),
      ];
      await start();
      final b = bloc()..togglePain();
      expect(b.lastPain!.pain, 7);
      expect(b.asLastPain, isFalse);
      b.useLastPain();
      expect((b.pain, b.asLastPain), (7, true));
      expect(b.zones, ['Lower back']);
      expect(b.impacts, isEmpty);
      // Another number is not "the same": the places she has not seen go with it.
      b.setPain(4);
      expect((b.zones.isEmpty, b.asLastPain), (true, false));
      b.useLastPain();
      b.useLastPain();
      expect((b.pain, b.zones.isEmpty), (null, true));
      b.dispose();
    });

    test('nothing to offer without an earlier pain number', () async {
      onServer = [saved(todayKey(), 0, const [])];
      await start();
      final b = bloc()..togglePain();
      expect(b.lastPain, isNull);
      b.useLastPain();
      expect(b.pain, isNull);
      b.dispose();
    });

    test(
      'Save now: once there is a number, and no ticked note is empty',
      () async {
        await start();
        final b = bloc()..togglePain();
        expect(b.canSaveNow, isFalse);
        b.next();
        expect(b.canSaveNow, isFalse);
        b.setPain(6);
        expect(b.canSaveNow, isTrue);
        b.toggleNote();
        expect(b.canSaveNow, isFalse);
        b.setWords('Sharp');
        expect(b.canSaveNow, isTrue);
        b.next();
        expect((b.step, b.canSaveNow), (LogStep.when, true));
        b.next();
        expect((b.isLastStep, b.canSaveNow), (true, false));
        b.dispose();
      },
    );
  });
}
