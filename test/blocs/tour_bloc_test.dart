import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;

  setUp(() async {
    SharedEnv.init(apiUrl: 'http://test');
    dm = await testDataManager();
  });
  tearDown(() async {
    await disposeTestStorage();
    SharedEnv.init(apiUrl: 'http://test');
  });

  test('first visit: wanted; starting remembers it at once; steps advance; the last one ends it', () async {
    final b = TourBloc(dm);
    expect(b.seen, isFalse);
    expect(b.wanted, isTrue);
    b.start();
    expect(b.step, 0);
    expect(b.wanted, isFalse);
    await Future<void>.delayed(Duration.zero);
    expect(
      dm.pref(tourPrefKey),
      isNotNull,
      reason: 'a tour closed half-way must not ambush her next time',
    );
    b.start(); // already running: no restart
    expect(b.step, 0);
    for (var i = 1; i < tourSteps.length; i++) {
      b.next();
      expect(b.step, i);
    }
    b.next();
    expect(b.step, isNull);
    expect(b.wanted, isFalse);
    b.dispose();
  });

  test('skip ends at once and is remembered across launches', () async {
    final b = TourBloc(dm)..start();
    b.next();
    b.end();
    expect(b.step, isNull);
    expect(b.seen, isTrue);
    await Future<void>.delayed(Duration.zero);
    final again = TourBloc(dm);
    expect(again.seen, isTrue);
    expect(again.wanted, isFalse);
    b.dispose();
    again.dispose();
  });

  test(
    'replay asks for it again; starting it then plays from the first step',
    () async {
      await dm.setPref(tourPrefKey, 'earlier');
      final b = TourBloc(dm);
      expect(b.wanted, isFalse);
      b.replay();
      expect(b.requested, isTrue);
      expect(b.wanted, isTrue);
      b.start();
      expect(b.step, 0);
      expect(b.requested, isFalse);
      b.dispose();
    },
  );

  test('design preview: never starts by itself and writes nothing', () async {
    SharedEnv.init(apiUrl: 'http://test', isPreview: true);
    final b = TourBloc(dm);
    expect(b.seen, isTrue);
    expect(b.wanted, isFalse);
    b.replay();
    b.start();
    b.end();
    await Future<void>.delayed(Duration.zero);
    expect(dm.pref(tourPrefKey), isNull);
    b.dispose();
  });
}
