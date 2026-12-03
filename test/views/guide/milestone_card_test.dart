// The picture she can share at a milestone: it is a real PNG of the right size, made without a widget tree.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/utils/platform/milestone_card.dart';

const _words = MilestoneCardText(
  brand: 'Zeeba Health',
  days: 90,
  label: 'days on my record',
  tagline: 'Your symptoms,\non the record.',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'each level unlocks one more design, worked out from the count alone',
    () {
      expect(unlockedCardStyles(2), isEmpty);
      expect(newestCardStyle(2), isNull);
      expect(unlockedCardStyles(3), [MilestoneCardStyle.outline]);
      expect(newestCardStyle(5), MilestoneCardStyle.soft);
      expect(newestCardStyle(7), MilestoneCardStyle.neutral);
      expect(newestCardStyle(27), MilestoneCardStyle.ink);
      expect(newestCardStyle(28), MilestoneCardStyle.stamp);
      expect(newestCardStyle(60), MilestoneCardStyle.wren);
      expect(unlockedCardStyles(500), MilestoneCardStyle.values);
      // Every share level of the record has a design of its own.
      expect(
        milestoneCardLevels.map((l) => l.days),
        dayMilestones.where((m) => m.days >= shareFromDays).map((m) => m.days),
      );
    },
  );

  testWidgets('every design renders, full size and as a small preview', (
    tester,
  ) async {
    for (final style in MilestoneCardStyle.values) {
      for (final width in [1080, 432]) {
        final bytes = await tester.runAsync(
          () => renderMilestoneCard(_words, style: style, width: width),
        );
        final image = await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(bytes!);
          return (await codec.getNextFrame()).image;
        });
        expect((image!.width, image.height), (width, width * 5 ~/ 4));
      }
    }
  });

  testWidgets('renders a 1080 × 1350 PNG, also for a long number', (
    tester,
  ) async {
    for (final days in [7, 90, 1000]) {
      final bytes = await tester.runAsync(
        () => renderMilestoneCard(
          MilestoneCardText(
            brand: 'Zeeba Health',
            days: days,
            label: 'days on my record',
            tagline: 'Your symptoms,\non the record.',
          ),
        ),
      );
      expect(bytes!.sublist(1, 4), 'PNG'.codeUnits);
      final image = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        return (await codec.getNextFrame()).image;
      });
      expect((image!.width, image.height), (1080, 1350));
    }
  });

  test('Share is offered from 3 days on, and never for the first entry or the first report', () {
    expect(milestoneCopy(MilestoneId.days3, 3).share, isTrue);
    expect(milestoneCopy(MilestoneId.days5, 5).share, isTrue);
    expect(milestoneCopy(MilestoneId.days7, 7).share, isTrue);
    expect(milestoneCopy(MilestoneId.days90, 90).share, isTrue);
    expect(milestoneCopy(MilestoneId.first, 1).share, isFalse);
    expect(milestoneCopy(MilestoneId.shared, 30).share, isFalse);
  });

  test('60 and 90 days are milestones; an old saved block without them still reads', () {
    expect(dayMilestones.map((m) => m.days), [3, 5, 7, 14, 28, 60, 90]);
    final saved = Saved.fromJson({
      'done': {'days28': '2026-11-01T00:00:00Z'},
      'held': <Object>[],
      'queue': ['days7'],
    });
    expect(saved.done.keys, [MilestoneId.days28]);
    // Crossing 60 on an ordinary day queues its celebration.
    final next = evaluate(
      saved,
      const RecordFacts(days: 59, entries: 59),
      const RecordFacts(days: 60, entries: 60),
      const [AddedEntry('2026-12-02', 3)],
      'now',
    );
    expect(next.queue, contains(MilestoneId.days60));
  });
}
