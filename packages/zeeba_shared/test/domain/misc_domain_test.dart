// Small pure modules: milestones, tour, auth routing, human names, focus topics, chat payload, learn pages,
// doctor builder, onboarding flow.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

void main() {
  setUp(pinPreviewToday);

  group('milestones', () {
    const now = '2026-09-24T10:00:00.000Z';
    test(
      'first entry celebrates; a hard day holds it until a later easier day',
      () {
        var s = evaluate(
          emptySaved(),
          const RecordFacts(days: 0, entries: 0),
          const RecordFacts(days: 1, entries: 1),
          [const AddedEntry('2026-09-20', 5)],
          now,
        );
        expect(s.queue, [MilestoneId.first]);
        s = evaluate(
          emptySaved(),
          const RecordFacts(days: 0, entries: 0),
          const RecordFacts(days: 1, entries: 1),
          [const AddedEntry('2026-09-20', 9)],
          now,
        );
        expect(s.queue, isEmpty);
        expect(s.held.single.id, MilestoneId.first);
        // same-day easier entry does not release; a later day does
        final same = evaluate(
          s,
          const RecordFacts(days: 1, entries: 1),
          const RecordFacts(days: 1, entries: 2),
          [const AddedEntry('2026-09-20', 2)],
          now,
        );
        expect(same.queue, isEmpty);
        final later = evaluate(
          s,
          const RecordFacts(days: 1, entries: 1),
          const RecordFacts(days: 2, entries: 2),
          [const AddedEntry('2026-09-21', null)],
          now,
        );
        expect(later.queue, [MilestoneId.first]);
        expect(later.held, isEmpty);
      },
    );
    test(
      'several thresholds at once: highest celebrated, rest marked; big jumps only baseline',
      () {
        final s = evaluate(
          const Saved(done: {MilestoneId.first: now}),
          const RecordFacts(days: 2, entries: 2),
          const RecordFacts(days: 7, entries: 3),
          [const AddedEntry('2026-09-24', 3)],
          now,
        );
        expect(s.queue, [MilestoneId.days7]);
        expect(s.done.containsKey(MilestoneId.days3), isTrue);
        expect(s.done.containsKey(MilestoneId.days5), isTrue);
        final r = recordChanged(
          emptySaved(),
          const RecordFacts(days: 0, entries: 0),
          const RecordFacts(days: 30, entries: 40),
          List.filled(3, const AddedEntry('2026-09-24', 1)),
          now,
        );
        expect(r.queue, isEmpty);
        expect(r.done.keys.toSet(), {
          MilestoneId.first,
          MilestoneId.days3,
          MilestoneId.days5,
          MilestoneId.days7,
          MilestoneId.days14,
          MilestoneId.days28,
        });
      },
    );
    test('pref round trip drops junk; copy', () {
      final disk = readMilestonesDisk(
        '{"u1":{"done":{"first":"t","bogus":"x"},"held":[{"id":"days3","date":"2026-09-01"},{"id":"zz"}],"queue":["shared","nope"]}}',
      );
      final s = disk['u1']!;
      expect(s.done.keys, [MilestoneId.first]);
      expect(s.held.single.id, MilestoneId.days3);
      expect(s.queue, [MilestoneId.shared]);
      expect(readMilestonesDisk(writeMilestonesDisk(disk))['u1']!.queue, [
        MilestoneId.shared,
      ]);
      expect(readMilestonesDisk('not json'), isEmpty);
      expect(reportShared(s), isNull);
      expect(milestoneSeen(s, MilestoneId.shared, now).queue, isEmpty);
      expect(
        milestoneCopy(MilestoneId.days7, 7).line,
        'Your record now holds 7 dated days.',
      );
      expect(milestoneCopy(MilestoneId.first, 1).openReport, isTrue);
    });
    test('facts count days with anything on the record', () {
      final b = sampleBuckets();
      final f = factsOf(b.symptom, b.periodDay);
      expect(f.entries, 18 + 25);
      expect(daysOnRecord(b.symptom, b.periodDay).first.date, '2026-06-26');
    });
  });

  test('tour transitions', () {
    var s = const TourState(seen: false);
    expect(tourWanted(s), isTrue);
    final started = startTour(s);
    expect(started.remember, isTrue);
    s = started.state;
    expect([s.step, s.seen, tourWanted(s)], [0, true, false]);
    for (var i = 0; i < tourSteps.length; i++) {
      s = nextTourStep(s);
    }
    expect(s.step, isNull);
    s = replayTour(s);
    expect(tourWanted(s), isTrue);
    expect(endTour(s).state.requested, isFalse);
  });

  test('auth routing order', () {
    const consent = '2026-12';
    const verify = AuthUser({'verification_required': true});
    const noConsent = AuthUser({'health_consent_version': '2026-01'});
    const ok = AuthUser({'health_consent_version': consent});
    expect(
      routeAfterSignIn(null, verify, consentVersion: consent),
      SignInStep.verifyEmail,
    );
    expect(
      routeAfterSignIn(null, noConsent, consentVersion: consent),
      SignInStep.consent,
    );
    expect(
      routeAfterSignIn(
        const Profile({'onboarding_complete': true}),
        ok,
        consentVersion: consent,
      ),
      SignInStep.today,
    );
    expect(
      routeAfterSignIn(
        const Profile({'display_name': 'zjj7zv89nt'}),
        ok,
        consentVersion: consent,
      ),
      SignInStep.onboardingName,
    );
    expect(
      routeAfterSignIn(
        const Profile({'display_name': 'Sam'}),
        ok,
        consentVersion: consent,
      ),
      SignInStep.onboardingBasics,
    );
    expect(
      routeAfterSignIn(
        const Profile({'display_name': 'Sam'}),
        null,
        consentVersion: consent,
      ),
      SignInStep.onboardingBasics,
    );
  });

  test('human names', () {
    expect(isHumanName('Sam'), isTrue);
    expect(isHumanName('Mary Jane'), isTrue);
    expect(isHumanName(null), isFalse);
    expect(isHumanName('   '), isFalse);
    expect(isHumanName('sam.smith'), isFalse);
    expect(isHumanName('zjj7zv89nt'), isFalse);
    expect(isHumanName('bcdfgh'), isFalse);
    expect(isHumanName('Bcdfgh'), isTrue);
    expect(isHumanName('0123456789abcdef'), isFalse);
  });

  test('focus topics, chat payload, reminder times', () {
    expect(
      topicsFor(
        // A goal about one topic puts it first; the others, and a value the list no longer has, add nothing.
        ['serious', 'bleeding', 'mood'],
        ['Pain', 'Bleeding', 'Tired', 'Mood'],
      ),
      ['Bleeding', 'Pain', 'Tired', 'Mood'],
    );
    expect(
      contentOf('  hi ', attachments: ['image', 'file']),
      'hi\n[Attached a photo]\n[Attached a file]',
    );
    expect(contentOf('x' * 2100).length, maxContent);
    expect(reminderTimes.map((r) => r.value), ['09:00', '14:00', '20:00']);
  });

  test('learn pages are the RN data', () {
    final rn = fixture('learn_rn.json') as Map;
    expect(learnNotice, rn['notice']);
    expect(commonQuestions, rn['questions']);
    final pages = (rn['pages'] as List).cast<Map>();
    expect(learnPages.length, pages.length);
    for (var i = 0; i < pages.length; i++) {
      final p = learnPages[i];
      final w = pages[i];
      expect(p.id.wire, w['id']);
      expect(p.title, w['title']);
      expect(p.blurb, w['blurb']);
      expect([
        for (final b in p.blocks)
          {
            'heading': b.heading,
            'lead': b.lead,
            'bullets': b.bullets,
            'text': b.text,
          }..removeWhere((_, v) => v == null),
      ], w['blocks']);
      expect(
        p.links?.map((l) => {'label': l.label, 'url': l.url}).toList(),
        w['links'],
      );
      expect(
        p.sources.map((l) => {'label': l.label, 'url': l.url}).toList(),
        w['sources'],
      );
    }
    expect(learnPage('next-steps')?.id, LearnId.nextSteps);
    expect(learnPage('nope'), isNull);
  });

  test(
    'doctor builder defaults: since the last appointment only when it is recent',
    () {
      final r = buildDoctorDoc(
        sampleBuckets(),
        'Sam',
        const DoctorBuilderState(),
        '2026-09-24',
      );
      // The seed's last past appointment is 2020, so the default is 3 months; today's is upcoming.
      expect(r.range, RangeChoice.threeMonths);
      expect(r.hasLast, isTrue);
      expect(r.upcoming?.data.date, '2026-09-24');
      expect(r.doc.agendaTitle, 'What I’d like from today');
      expect(r.doc.title, 'Evidence pack — Sam');
      final since = buildDoctorDoc(
        sampleBuckets(),
        'zjj7zv89nt',
        const DoctorBuilderState().setRange(RangeChoice.since),
        '2026-09-24',
      );
      expect(since.range, RangeChoice.since);
      expect(since.doc.from, '2026-03-24');
      expect(
        since.rangeNote,
        'Since your last appointment (around March 2020) · showing the last 6 months',
      );
      expect(since.doc.title, 'Evidence pack');
      expect(
        const DoctorBuilderState().setAgenda('a').loadAgenda('b').agenda,
        'a',
      );
      expect(
        const DoctorBuilderState().hideQuote('k').hideQuote('k').hiddenQuotes,
        ['k'],
      );
    },
  );

  test('onboarding flow counts the name step only when asked', () {
    resetOnboardingFlow();
    expect(questionStep(QuestionKey.focus), (step: 1, total: 4, first: true));
    markNameAsked();
    expect(questionStep(QuestionKey.focus), (step: 2, total: 5, first: false));
    expect(questionTotal(), 5);
    resetOnboardingFlow();
  });

  test('body map lookups', () {
    expect(bodyRegions.length, 49);
    expect(bodyGrid.length, gridH);
    expect(bodyMapNames.first, 'Head or neck');
    expect(bodyMapNames, contains('Lower tummy'));
    expect(bodyRegionNameAt(0.0, 0.0), isNull);
    final lower = bodyRegions.firstWhere((r) => r.name == 'Lower tummy');
    expect(
      bodyRegionNameAt(lower.x + lower.w / 2, lower.y + lower.h / 2),
      'Lower tummy',
    );
  });
}
