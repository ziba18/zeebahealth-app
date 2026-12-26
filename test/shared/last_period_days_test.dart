// "How many days did it last?" (26 Dec 2026): what is offered, how a typed answer is read, and how many days go on
// the record.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  PathAnswers after(int soFar, [PathAnswer? days]) => {
    PathQ.periods: const PathAnswer(picks: ['yes']),
    PathQ.lastPeriod: pathLastPeriodDay(soFar),
    PathQ.lastDays: ?days,
  };
  List<String> options(int soFar) => pathOptions(PathQ.lastDays, after(soFar));
  List<String> read(String words, [int soFar = 20]) =>
      readTyped(PathQ.lastDays, words, after(soFar)).picks;
  int saved(int soFar, String pick) =>
      pathLastPeriodDays(after(soFar, PathAnswer(picks: [pick])));

  test(
    'asked only of a period she gave a day for, that began before today',
    () {
      expect(pathRoute(after(5), askSetUp: true), contains(PathQ.lastDays));
      expect(
        pathRoute(after(1), askSetUp: true),
        isNot(contains(PathQ.lastDays)),
      );
      expect(pathRoute(after(5)), isNot(contains(PathQ.lastDays)));
      final unsure = after(5)
        ..[PathQ.lastPeriod] = const PathAnswer(picks: ['not_sure']);
      expect(
        pathRoute(unsure, askSetUp: true),
        isNot(contains(PathQ.lastDays)),
      );
    },
  );

  test('"still going" is offered only while it could be', () {
    expect(options(23), ['4', '5', '6', '7', 'not_sure']);
    expect(options(8), ['still', '4', '5', '6', 'not_sure']);
    expect(options(4), ['still', '1', '2', '3', 'not_sure']);
    expect(options(2), ['still', '1', 'not_sure']);
  });

  test('typed answers', () {
    expect(read('5'), ['5']);
    expect(read('about five days'), ['5']);
    expect(read('4 or 5 days'), ['4']);
    expect(read('a week'), ['7']);
    expect(read('two weeks'), ['14']);
    expect(read('a couple of days'), ['2']);
    expect(read('9 days'), ['9']);
    expect(read('can’t remember'), ['not_sure']);
    expect(read('it hasn’t stopped', 4), ['still']);
    expect(read('a lot'), isEmpty);
    expect(read('60'), isEmpty);
  });

  test('never a day after today, and only the first when she is not sure', () {
    expect(saved(23, '5'), 5);
    expect(saved(3, '7'), 3);
    expect(saved(4, 'still'), 4);
    expect(saved(23, 'not_sure'), 1);
    expect(pathLastPeriodDays(after(23)), 1);
  });
}
