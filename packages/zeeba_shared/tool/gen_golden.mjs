// Records the RN domain outputs (design-preview "today" = 2026-09-24) for the Dart parity tests.
import fs from 'node:fs';
import path from 'node:path';
process.env.EXPO_PUBLIC_DESIGN_PREVIEW = '1';
globalThis.__DEV__ = true;
const R = process.argv[2];
const OUT = process.argv[3];
const imp = (p) => import(path.join(R, 'rn_legacy', p));
const seed = await imp('lib/preview/seed.ts');
const S = await imp('lib/records/summary.ts');
const Pt = await imp('lib/records/patterns.ts');
const F = await imp('lib/records/format.ts');
const C = await imp('lib/records/counts.ts');
const infer = await imp('components/zeeba/capture/infer.ts');
const hol = await imp('components/zeeba/capture/holistic.ts');
const feed = await imp('components/zeeba/timeline/feed.ts');
const per = await imp('components/zeeba/period/periods.ts');
const pred = await imp('algorithms/cyclePrediction.ts');
const D = await imp('lib/records/dates.ts');
const today = D.todayKey();
if (today !== '2026-09-24') throw new Error('preview today not pinned: ' + today);

// ---- summary ----
const b = seed.sampleBuckets();
const input = { symptoms: b.symptom, periodDays: b.period_day, medicines: b.medicine, history: b.history, appointments: b.appointment, name: 'Sam' };
// Extra synthetic records exercising legacy shapes, quick logs, escapes, holistic fields, spotting.
const extraSym = [
  { date: '2026-09-10', words: '', where: '', worst: 7, score: 7, source: 'quick', duration: '', stopped: null, stoppedWords: '' },
  { date: '2026-09-09', words: 'Bloated and sore, tried a hot bath.', where: 'Lower back', score: 5, duration: '', stopped: true, stoppedWords: 'Missed the gym' },
  { date: '2026-09-08', words: 'Heavy day, flooding through my jeans.', where: '', typical: 4, worst: 6, score: 6, strengthText: undefined, zones: ['Lower tummy', 'Left hip'], whereText: 'It varies', impacts: ['Broken sleep', 'Sex', 'Not sure'], when: 'Since Monday', duration: '', tried: 'Paracetamol', source: 'typed', stopped: true, stoppedWords: '', products: '6+', flooding: true, clots: true, bowelPain: true, fatigue: 8, skinHair: ['Acne'], eating: 'Not hungry', bleedingAfterSex: true, createdAt: '2026-09-08T10:00:00.000Z' },
  { date: '2026-09-08', words: 'Second note same day, it varies.', where: '', strengthText: 'It varies', zones: [], impacts: ['Missed work or study', 'Cancelled plans'], when: 'Only around my period', duration: 'For 3 days', source: 'voice', stopped: true, stoppedWords: '', products: '3-5', bleedingBetween: true, urinePain: true, fatigue: 3, createdAt: '2026-09-08T18:00:00.000Z' },
  { date: '2026-09-05', words: "It's my mum's birthday and I couldn't go.", where: '', typical: 3, source: 'typed', duration: '', stopped: null, stoppedWords: '', impacts: ['Nothing today'] },
];
const extraPeriod = [
  { date: '2026-09-01', status: 'spotting', isStart: false, isEnd: false, flow: 'Light', note: 'Brown spotting' },
  { date: '2026-09-02', isStart: true, isEnd: false, flow: 'None', note: '' },
  { date: '2026-09-03', isStart: false, isEnd: true, note: '' },
  { date: '2026-09-21', status: 'spotting', isStart: false, isEnd: false, note: '' },
];
const rich = {
  ...input,
  symptoms: [...input.symptoms, ...extraSym.map((data, i) => ({ id: `x-${i}`, data, createdAt: `${data.date}T09:0${i}:00.000Z` }))],
  periodDays: [...input.periodDays, ...extraPeriod.map((data, i) => ({ id: `xp-${i}`, data, createdAt: `${data.date}T09:00:00.000Z` }))],
  onset: { pain: { month: 6, year: 2014 }, bleeding: { notSure: true }, fatigue: { year: 2020 } },
  fertility: 'Not now',
  familyHistory: "My mum's sister had endometriosis.",
};
const cases = [
  ['seed-3m', input, { from: S.monthsBefore(today, 3), to: today, today }],
  ['seed-6m-gynae', input, { from: S.monthsBefore(today, 6), to: today, today, audience: 'gynae', visitType: 'Follow-up', agenda: 'My main priority is pain. Could I have a scan? What next?\nCan I be referred', appointmentToday: true }],
  ['seed-since-hidden', input, { from: '2026-08-01', to: today, today, hiddenQuotes: [S.quoteKey({ date: '2026-09-24', text: b.symptom[17].data.words })], include: { sex: true, mood: true, impacts: false } }],
  ['seed-short', input, { from: '2026-09-15', to: today, today }],
  ['rich-3m', rich, { from: S.monthsBefore(today, 3), to: today, today, include: { sex: true, mood: true, eating: true } }],
  ['rich-gynae', rich, { from: S.monthsBefore(today, 6), to: today, today, audience: 'gynae', agenda: 'Just questions? Yes! ok.' }],
  ['rich-nosens', rich, { from: '2026-09-01', to: '2026-09-15', today }],
  ['empty', { symptoms: [], periodDays: [], medicines: [], history: [], appointments: [] }, { from: '2026-06-24', to: today, today, agenda: 'Only an agenda' }],
];
const summary = cases.map(([id, inp, opt]) => {
  const doc = S.buildDoctorSummary(inp, opt);
  return { id, rich: inp === rich, empty: inp.symptoms.length === 0, options: opt, doc, text: S.summaryToText(doc), html: S.summaryToHtml(doc), coverage: S.coverageLine(doc) };
});
const patterns = [['seed', input], ['rich', rich]].flatMap(([id, inp]) => ['4w', '12w'].map((r) => ({ id, range: r, model: Pt.buildPatterns(inp, today, r) })));

// ---- format ----
const sym = [
  { date: '2026-09-01', words: 'old', where: 'Left side', score: 7, duration: 'Since Tuesday', stopped: true, stoppedWords: '' },
  { date: '2026-09-01', words: 'q', where: '', worst: 8, typical: 3, source: 'quick', duration: '', stopped: null, stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: '', typical: 6, worst: 9, zones: ['Lower tummy left'], duration: '', stopped: null, stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: 'x', strengthText: 'Not sure', zones: [], whereText: 'It varies', when: 'Since Tuesday', duration: '', stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: 'x', strengthText: 'It varies', worst: 4, whereText: 'rash on my arms', zones: ['Legs'], when: 'Only around my period', duration: 'For a week', stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: '  spaced  ', when: 'for ages', duration: 'since Monday', impacts: [], stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: '', when: 'Not sure', duration: '', impacts: ['Not sure', 'Nothing today'], stopped: true, stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: '', when: 'Forever and ever', duration: '', impacts: ['Sleep'], stoppedWords: '' },
  { date: '2026-09-01', words: 'n', where: '', typical: 0, worst: 0, stoppedWords: '', duration: '' },
  { date: '2026-09-01', words: 'n', where: '', typical: 7.5, worst: 10, stoppedWords: '', duration: '' },
];
const formatSym = sym.map((s) => ({
  s, strength: F.formatStrength(s), facts: F.symptomFacts(s), where: F.formatWhere(s), when: F.formatWhen(s), duration: F.formatDuration(s),
  worst: F.worstOf(s), peak: F.peakOf(s), inTheWay: F.gotInTheWay(s), impacts: F.realImpacts(s),
}));
const pdays = [
  { date: '2026-09-01', isStart: true, isEnd: false, flow: 'Heavy', note: '' },
  { date: '2026-09-01', isStart: false, isEnd: true, note: '' },
  { date: '2026-09-01', isStart: false, isEnd: false, flow: 'None', note: '' },
  { date: '2026-09-01', status: 'spotting', isStart: true, isEnd: false, flow: 'Light', note: '' },
  { date: '2026-09-01', status: 'ended', isStart: true, isEnd: false, note: '' },
  { date: '2026-09-01', isStart: true, isEnd: true, flow: 'Medium', note: '' },
];
const formatBleed = pdays.map((d) => ({ d, status: F.bleedingStatus(d), facts: F.bleedingFacts(d) }));
const ranges = [['2026-09-11', '2026-09-24'], ['2026-07-27', '2026-08-02'], ['2025-12-28', '2026-01-03'], ['2026-09-24', '2026-09-24'], ['', '2026-09-01'], ['2026-09-01', ''], ['2026-09-24', '2026-09-11'], ['2025-03-01', '2025-04-05']];
const formatRanges = ranges.flatMap(([a, z]) => ['auto', 'always', 'never'].map((y) => ({ a, z, y, out: F.formatRange(a, z, y) })));
const recRanges = [
  ['2015-06-01', 'month', '2016-06-01', 'month', ''], ['2015-06-01', 'month', '', 'exact', 'still taking'], ['2026-06-24', 'exact', '2026-09-24', 'exact', ''],
  ['2019-04-01', 'month', '2019-04-01', 'month', ''], ['2019-01-01', 'year', '2019-05-01', 'month', ''], ['2026-01-05', 'exact', '2026-02-01', 'month', ''], ['', 'exact', '', 'exact', ''],
].map(([a, ap, z, zp, open]) => ({ a, ap, z, zp, open, record: F.formatRecordRange(a, ap, z, zp, open), doc: S.docRange(a, ap, z, zp, open || undefined) }));
const days = ['2026-09-24', '2026-09-23', '2026-09-21', '2026-09-14', '2026-09-13', '2025-09-24', '2026-01-01', ''];
const formatDays = days.map((k) => ({ k, day: F.formatDay(k), dayAlways: F.formatDay(k, 'always'), short: F.formatShortDate(k), rel: F.formatRelativeDay(k), rec: F.formatRecordDate(k), recMonth: F.formatRecordDate(k, 'month'), recYearInline: F.formatRecordDateInline(k, 'year'), week: k ? F.weekLabel(D.mondayOf(k)) : '', doc: S.docDate(k), mb1: k ? S.monthsBefore(k, 1) : '', mb7: k ? S.monthsBefore(k, 7) : '' }));
const mentions = { tired: C.wordMentions(input.symptoms.map((r) => r.data), 'tired'), dizzy: C.wordMentions(input.symptoms.map((r) => r.data), 'dizzy'), lineTired: C.untaggedLine(input.symptoms.map((r) => r.data), 'tired'), notTired: C.wordMentions([{ date: 'x', words: 'not really tired today but worn out', source: 'typed' }, { date: 'x', words: "wasn't tired", source: 'typed' }], 'tired') };
const agenda = ['My main priority is pain. Could I have a scan? What next?\nCan I be referred', 'my main priority is bleeding', 'Q1? Q2! Q3. Q4', '   '].map((n) => ({ n, out: S.agendaBlockOf(n, 'T') }));
const onset = [undefined, { notSure: true }, { year: 2015 }, { month: 6, year: 2015 }, { month: 13, year: 2015 }, { notSure: true, year: 2010 }, {}].map((o) => ({ o: o ?? null, out: S.onsetText(o) }));
const curly = ["Sam's note 'quoted'", "can't", "'start"].map((t) => ({ t, out: S.curly(t) }));
const since = [['2026-09-01', 'exact', false], ['2020-03-01', 'month', true], ['2019-01-01', 'year', true]].map(([d, p, c]) => ({ d, p, c, out: S.sinceNote(d, p, c) }));

// ---- capture ----
const texts = new Set();
const E = path.join(R, 'scripts/ai-eval');
const walk = (x) => { if (Array.isArray(x)) x.forEach(walk); else if (x && typeof x === 'object') { if (typeof x.text === 'string') texts.add(x.text); Object.values(x).forEach(walk); } };
for (const f of fs.readdirSync(E)) if (/^items\..*\.json$/.test(f)) walk(JSON.parse(fs.readFileSync(path.join(E, f), 'utf8')));
for (const r of b.symptom) texts.add(r.data.words);
['', 'My mum had to leave work. I slept fine.', "It's a sex out of ten", 'Tried nothing yet', 'took the bus home', 'about a 4 most days, 7 on Tuesday', 'keep waking me up around 4', '5 or 6', 'been taking magnesium for a week', 'since tuesday it hurts',
 'I changed 3 pads today', 'two or three tampons', 'a pad every hour', 'pads, changed them twice', 'number one and two hurt', "need to wee all the time but it doesn't hurt", 'Bleeding after sex? No, not this time', 'tired of this pain', 'hair on my chin and acne', 'ibuprofen helped a little, the heat pad did nothing', 'I need help'].forEach((t) => texts.add(t));
const capture = [...texts].map((t) => ({ t, prefill: infer.prefillFrom(t), holistic: hol.holisticFrom(t), own: infer.ownWords(t) }));
const qs = [[{ strength: false, where: false, when: false, impact: false }], [{ strength: true, where: false, when: false, impact: false }, 'Something new'], [{ strength: false, where: false, when: false, impact: false }, 'Just a quick note'], [{ strength: false, where: true, when: false, impact: false }, 'Pain today']].map(([a, t]) => ({ a, t: t ?? null, out: infer.questionsFor(a, t) }));

// ---- timeline / period ----
const fd = feed.buildFeed({ symptom: rich.symptoms, period_day: rich.periodDays, appointment: b.appointment, medicine: b.medicine });
const groups = feed.groupFeed(feed.mergeBleedingRuns(fd)).map((g) => ({ key: g.key, label: g.label, items: g.items.map((i) => i.key) }));
const filters = ['All', 'Symptoms', 'Bleeding', 'Appointments', 'Treatments', 'Bowel or bladder', 'Tiredness'].map((f) => ({ f, keys: feed.filterFeed(fd, f).map((i) => i.key) }));
const periods = per.loggedPeriods(rich.periodDays, rich.symptoms);
const wanted = new Set(['2026-09-17', ...b.period_day.map((r) => r.data.date).filter((d) => d !== '2026-08-23' && d !== '2026-06-26'), '2026-10-01']);
const plan = per.planPeriodEdit(b.period_day, wanted);

// ---- cycle prediction ----
const logs = (starts, len) => starts.map((s) => ({ period_start: s, period_end: null, period_length: len }));
const predCases = [
  logs([], null), logs(['2026-09-01'], 5), logs(['2026-08-04', '2026-09-01'], 5), logs(['2026-07-07', '2026-08-04', '2026-09-01'], 6),
  logs(['2026-03-01', '2026-03-29', '2026-04-27', '2026-05-24', '2026-06-22', '2026-07-20', '2026-08-18'], 5),
  logs(['2026-01-01', '2026-02-15', '2026-03-10', '2026-05-20', '2026-06-14', '2026-08-01'], 7),
  logs(['2026-05-01', '2026-05-22', '2026-06-12', '2026-07-03'], 4),
  logs(['2025-01-01', '2025-03-15', '2025-05-30', '2025-07-01', '2025-08-01'], null),
].filter((l) => l.length).map((l) => ({ logs: l, out: pred.computeCyclePrediction({ cycleLogs: l, defaultCycleLength: 28, defaultPeriodLength: 5, userId: 'u' }) }));

fs.writeFileSync(path.join(OUT, 'summary_golden.json'), JSON.stringify({ today, summary, patterns }));
fs.writeFileSync(path.join(OUT, 'format_golden.json'), JSON.stringify({ formatSym, formatBleed, formatRanges, recRanges, formatDays, mentions, agenda, onset, curly, since }));
fs.writeFileSync(path.join(OUT, 'capture_golden.json'), JSON.stringify({ capture, qs }));
fs.writeFileSync(path.join(OUT, 'timeline_golden.json'), JSON.stringify({ groups, filters, periods, plan, extraSym, extraPeriod, rich: { onset: rich.onset, fertility: rich.fertility, familyHistory: rich.familyHistory } }));
fs.writeFileSync(path.join(OUT, 'seed_rn.json'), JSON.stringify({ buckets: seed.sampleBuckets(), profile: seed.PREVIEW_PROFILE, email: seed.PREVIEW_EMAIL }));
fs.writeFileSync(path.join(OUT, 'cycle_golden.json'), JSON.stringify({ predCases }));
console.log('ok', summary.length, patterns.length, capture.length);
