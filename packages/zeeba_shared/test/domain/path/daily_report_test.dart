// Her daily answers in the doctor's report: counts of what she answered, mood behind its own switch, and nothing at
// all for someone who tracks nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  const today = '2026-09-24';
  final records = sampleBuckets();
  final checks = previewDayChecks(records.periodDay, today);

  DailyTrack track(String id, String name, List<String> words) => DailyTrack(
    id: id,
    name: name,
    answers: words,
    days: {
      for (final e in checks.entries)
        if (e.value[id] != null) e.key: e.value[id]!,
    },
  );
  final tired = track('tired', 'Tiredness', [
    'Not tired',
    'A bit',
    'Tired',
    'Worn out',
  ]);
  const mood = DailyTrack(
    id: 'mood',
    name: 'Mood',
    answers: ['Good', 'OK', 'Low', 'Very low'],
    days: {'2026-09-20': 3, '2026-09-21': 0, '2020-01-01': 3},
  );
  const knees = DailyTrack(
    id: 'own:Knees <b>',
    name: 'Knees <b>',
    answers: ['None', 'A little', 'Quite a bit', 'A lot'],
    days: {'2026-09-20': 1},
  );

  DoctorDoc doc(List<DailyTrack> daily, [DoctorBuilderState? b]) =>
      buildDoctorDoc(
        records,
        'Sam',
        b ?? const DoctorBuilderState(),
        today,
        daily: daily,
      ).doc;

  test('the days of each answer add up to the days she answered', () {
    final d = doc([tired]);
    final row = d.section<DailySection>()!.rows.single;
    final sum = dailyCounts(
      tired,
      d.from,
      d.to,
    ).fold(0, (n, c) => n + c.days);
    expect(sum, row.days);
    expect(row.counts, startsWith('Worn out: '));
    expect(row.beforePeriod, startsWith('“Tired” or “Worn out” on '));
    expect(row.beforePeriod, contains('in the week before a period'));
    final fatigue = d.domains.firstWhere((x) => x.id == DomainId.fatigue);
    expect(fatigue.text, contains('tiredness answered on'));
  });

  test('the PDF, the plain text and the page say the same', () {
    final d = doc([tired, knees]);
    final row = d.section<DailySection>()!.rows.first;
    expect(summaryToHtml(d), contains('What I track each day'));
    expect(summaryToHtml(d), contains(row.counts));
    expect(summaryToHtml(d), isNot(contains('Knees <b>')));
    expect(summaryToText(d), contains(row.counts));
  });

  test('mood is private: in the report only when she switches it on', () {
    final off = doc([tired, mood]);
    expect(off.available.any((m) => m.id == SectionId.mood), isTrue);
    expect(off.sections.any((s) => s.id == SectionId.mood), isFalse);
    expect(summaryToHtml(off), isNot(contains('Very low')));
    expect(summaryToText(off), isNot(contains('Very low')));
    final on = doc([
      tired,
      mood,
    ], const DoctorBuilderState().setInclude(SectionId.mood, true));
    final s = on.sections.firstWhere((s) => s.id == SectionId.mood);
    // Two answers in the time span; the one from 2020 is not counted.
    expect((s as CountSection).items.map((c) => (c.label, c.days)), [
      ('Very low', 1),
      ('Good', 1),
    ]);
  });

  test('nothing tracked, nothing printed', () {
    expect(doc(const []).section<DailySection>(), isNull);
    expect(summaryToHtml(doc(const [])), isNot(contains('What I track')));
  });

  test('the file has one row for each answer, oldest first', () {
    expect(
      dailyToCsv(const [mood, knees]),
      'date,what,my_answer\r\n2020-01-01,Mood,Very low\r\n'
      '2026-09-20,Mood,Very low\r\n2026-09-20,Knees <b>,A little\r\n'
      '2026-09-21,Mood,Good\r\n',
    );
  });
}
