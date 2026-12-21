// TEMPORARY (21 Dec 2026): prints the feed groups so the golden can be updated. Delete after.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  setUp(pinPreviewToday);
  test('dump', () {
    final r = richInput();
    final b = sampleBuckets();
    final feed = buildFeed(
      Buckets(
        symptom: r.symptoms,
        periodDay: r.periodDays,
        appointment: b.appointment,
        medicine: b.medicine,
      ),
    );
    final groups = groupFeed(mergeBleedingRuns(feed));
    // ignore: avoid_print
    print('GROUPS_JSON ${jsonEncode([
      for (final gr in groups)
        {'key': gr.key, 'label': gr.label, 'items': gr.items.map((i) => i.key).toList()},
    ])}');
  });
}
