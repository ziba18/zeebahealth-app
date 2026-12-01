// format.dart / dates.dart / counts.dart parity with the RN code (fixtures/format_golden.json), including legacy
// record shapes (score-only strength, "Since Tuesday" stored in `when`, bleeding days without `status`).
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'support.dart';

YearMode _y(String s) => YearMode.values.byName(s);

void main() {
  setUp(pinPreviewToday);
  final g = fixture('format_golden.json') as Map;

  test('symptom strength / where / when / impacts (legacy and new shapes)', () {
    for (final c in (g['formatSym'] as List).cast<Map>()) {
      final s = SymptomData.fromJson((c['s'] as Map).cast());
      final why = '${c['s']}';
      expect(formatStrength(s), c['strength'], reason: why);
      expect(symptomFacts(s), c['facts'], reason: why);
      expect(formatWhere(s), c['where'], reason: why);
      expect(formatWhen(s), c['when'], reason: why);
      expect(formatDuration(s), c['duration'], reason: why);
      expect(worstOf(s), c['worst'], reason: why);
      expect(peakOf(s), c['peak'], reason: why);
      expect(gotInTheWay(s), c['inTheWay'], reason: why);
      expect(realImpacts(s), c['impacts'], reason: why);
    }
  });

  test('bleeding status tolerates old records without status', () {
    for (final c in (g['formatBleed'] as List).cast<Map>()) {
      final d = PeriodDayData.fromJson((c['d'] as Map).cast());
      expect(bleedingStatus(d), c['status'], reason: '${c['d']}');
      expect(bleedingFacts(d), c['facts'], reason: '${c['d']}');
    }
  });

  test('ranges', () {
    for (final c in (g['formatRanges'] as List).cast<Map>()) {
      expect(
        formatRange(c['a'] as String, c['z'] as String, _y(c['y'] as String)),
        c['out'],
        reason: '$c',
      );
    }
    for (final c in (g['recRanges'] as List).cast<Map>()) {
      expect(
        formatRecordRange(
          c['a'] as String,
          startPrecision: c['ap'] as String,
          end: c['z'] as String,
          endPrecision: c['zp'] as String,
          openEnd: c['open'] as String,
        ),
        c['record'],
        reason: '$c',
      );
      final open = c['open'] as String;
      expect(
        open.isEmpty
            ? docRange(
                c['a'] as String,
                c['ap'] as String,
                c['z'] as String,
                c['zp'] as String,
              )
            : docRange(
                c['a'] as String,
                c['ap'] as String,
                c['z'] as String,
                c['zp'] as String,
                open,
              ),
        c['doc'],
        reason: '$c',
      );
    }
  });

  test('single dates, week labels, monthsBefore', () {
    for (final c in (g['formatDays'] as List).cast<Map>()) {
      final k = c['k'] as String;
      expect(formatDay(k), c['day'], reason: k);
      expect(formatDay(k, YearMode.always), c['dayAlways'], reason: k);
      expect(formatShortDate(k), c['short'], reason: k);
      expect(formatRelativeDay(k), c['rel'], reason: k);
      expect(formatRecordDate(k), c['rec'], reason: k);
      expect(formatRecordDate(k, 'month'), c['recMonth'], reason: k);
      expect(formatRecordDateInline(k, 'year'), c['recYearInline'], reason: k);
      expect(k.isEmpty ? '' : weekLabel(mondayOf(k)), c['week'], reason: k);
      expect(docDate(k), c['doc'], reason: k);
      expect(k.isEmpty ? '' : monthsBefore(k, 1), c['mb1'], reason: k);
      expect(k.isEmpty ? '' : monthsBefore(k, 7), c['mb7'], reason: k);
    }
  });

  test('word mentions (negation aware)', () {
    final m = g['mentions'] as Map;
    final notes = sampleBuckets().symptom.map((r) => r.data).toList();
    final t = wordMentions(notes, WordCue.tired);
    expect(
      [t.notes, t.total],
      [(m['tired'] as Map)['notes'], (m['tired'] as Map)['total']],
    );
    final d = wordMentions(notes, WordCue.dizzy);
    expect(
      [d.notes, d.total],
      [(m['dizzy'] as Map)['notes'], (m['dizzy'] as Map)['total']],
    );
    expect(untaggedLine(notes, WordCue.tired), m['lineTired']);
    final n = wordMentions([
      SymptomData(
        date: 'x',
        words: 'not really tired today but worn out',
        source: 'typed',
      ),
      SymptomData(date: 'x', words: "wasn't tired", source: 'typed'),
    ], WordCue.tired);
    expect(
      [n.notes, n.total],
      [(m['notTired'] as Map)['notes'], (m['notTired'] as Map)['total']],
    );
  });

  test('agenda split, onset, curly, sinceNote', () {
    for (final c in (g['agenda'] as List).cast<Map>()) {
      final out = agendaBlockOf(c['n'] as String, 'T');
      final want = c['out'] as Map?;
      if (want == null) {
        expect(out, isNull);
      } else {
        expect(
          [out!.title, out.priority, out.questions],
          [want['title'], want['priority'], want['questions']],
          reason: '${c['n']}',
        );
      }
    }
    for (final c in (g['onset'] as List).cast<Map>()) {
      final o = c['o'] as Map?;
      expect(
        onsetText(
          o == null
              ? null
              : Onset(
                  month: o['month'] as int?,
                  year: o['year'] as int?,
                  notSure: o['notSure'] as bool?,
                ),
        ),
        c['out'],
      );
    }
    for (final c in (g['curly'] as List).cast<Map>()) {
      expect(docCurly(c['t'] as String), c['out']);
    }
    for (final c in (g['since'] as List).cast<Map>()) {
      expect(
        sinceNote(c['d'] as String, c['p'] as String, c['c'] as bool),
        c['out'],
      );
    }
  });

  group('dates', () {
    test('key arithmetic is calendar-exact across DST and leap years', () {
      expect(addDays('2026-03-28', 2), '2026-03-30');
      expect(addDays('2026-10-24', 3), '2026-10-27');
      expect(addDays('2024-02-28', 1), '2024-02-29');
      expect(addDays('2026-01-01', -1), '2025-12-31');
      expect(diffDays('2026-03-01', '2026-04-01'), 31);
      expect(inclusiveDays('2026-09-18', '2026-09-23'), 6);
      expect(daysInMonth(2024, 1), 29);
      expect(daysInMonth(2026, 1), 28);
      expect(firstWeekdayOffset(2026, 8), 1); // 1 Sep 2026 is a Tuesday
      expect(mondayOf('2026-09-24'), '2026-09-21');
      expect(mondayOf('2026-09-21'), '2026-09-21');
      expect(mondayOf('2026-09-27'), '2026-09-21');
    });
    test('parseKey tolerates partial keys like the RN code', () {
      expect(parseKey('2026'), (y: 2026, m0: 0, d: 1));
      expect(parseKey('2026-09'), (y: 2026, m0: 8, d: 1));
      expect(formatDate('2026-09-24'), '24 September 2026');
      expect(formatDate('2026-09-24', short: true), '24 Sep 2026');
      expect(formatRecordDateLong('', 'exact'), 'Not entered');
    });
    test('preview pins today; real mode uses the clock', () {
      expect(todayKey(), '2026-09-24');
      expect(headerDate(), '24 Sep');
      expect(isFuture('2026-09-25'), isTrue);
      SharedEnv.isPreview = false;
      final n = DateTime.now();
      expect(todayKey(), toKey(n.year, n.month - 1, n.day));
    });
  });

  test('noteCount and stable newest-first order', () {
    final s = sampleBuckets().symptom;
    expect(noteCount(s), 18);
    expect(noteCount(s, from: '2026-09-01', to: '2026-09-30'), 10);
    final sorted = stableSorted(s, compareNotesNewestFirst);
    expect(sorted.first.data.date, '2026-09-24');
    expect(notesLabel(1), '1 note');
    expect(notesLabel(12), '12 notes');
  });
}
