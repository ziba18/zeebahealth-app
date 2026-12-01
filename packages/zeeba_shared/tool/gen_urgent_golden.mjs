import fs from 'node:fs';
import path from 'node:path';
const R = process.argv[2];
const { urgentSignpost, URGENT_SIGNPOST, SELF_HARM_SIGNPOST } = await import(path.join(R, 'rn_legacy/lib/urgentWording.ts'));
const P = await import(path.join(R, 'rn_legacy/lib/urgentPatterns.generated.ts'));
fs.writeFileSync('patterns.json', JSON.stringify(P));
const texts = new Set();
const T = path.join(R, 'backend/tests');
for (const [t] of JSON.parse(fs.readFileSync(path.join(T, 'urgent_phrases.json'), 'utf8'))) texts.add(t);
for (const f of fs.readdirSync(T)) {
  if (/^emergency_set_v\d+\.json$/.test(f)) { const d = JSON.parse(fs.readFileSync(path.join(T, f), 'utf8')); for (const k of Object.keys(d)) d[k].forEach((t) => texts.add(t)); }
  if (/^guard_set_v\d+\.json$/.test(f)) { for (const x of JSON.parse(fs.readFileSync(path.join(T, f), 'utf8'))) texts.add(x.text); }
}
const E = path.join(R, 'scripts/ai-eval');
const walk = (x) => { if (Array.isArray(x)) x.forEach(walk); else if (x && typeof x === 'object') { if (typeof x.text === 'string') texts.add(x.text); Object.values(x).forEach(walk); } };
for (const f of fs.readdirSync(E)) if (/^items\..*\.json$/.test(f)) walk(JSON.parse(fs.readFileSync(path.join(E, f), 'utf8')));
// Unicode / obfuscation / grammar cases aimed at the port's risky spots (normalisation, lookbehind, clauses).
const extra = [
  'I can’t breathe', 'I CANʼT BREATHE', 'i c a n t b r e a t h e', 'f a i n t e d at work', 'I fa1nted', 'I f@inted',
  'chеst pain', 'chést pain', 'ćhest pain', 'ＣＨＥＳＴ ＰＡＩＮ', '\u{1D41C}\u{1D421}\u{1D41E}\u{1D42C}\u{1D42D} pain',
  'chest pain', 'chest​pain', 'ch‍est pain', 'chest  pain', 'sooooo much blood', 'um i cant like breathe', 'I wanna die',
  'i wanna kill myself', 'I want to e​nd my life', 'suïcide', 'self‑harm', 'self-harm', 'I am not suicidal', 'my sister fainted',
  'I fainted years ago', 'I fainted last year', 'since last year I keep fainting', 'the bleeding has stopped now', "the bleeding hasn't stopped",
  "the pain hasn't settled", 'bleeding never stopped', 'pain is killing me', 'this period is killing me', 'faint pink spotting',
  'collapsed on the sofa', 'out of breath after running up the stairs', 'I’m 8 weeks pregnant and bleeding', 'pregnant and spotting',
  'pregnancy test was negative, cramps getting worse', 'not pregnant, bleeding heavily', 'I think I’m miscarrying',
  'clots the size of a 50p', 'clots the size of a plum', 'clots bigger than a grape', 'passing blood clots', 'passing bright red blood',
  'tight pain in my chest spreading to my left arm', 'fever, confused and shaking', 'tampon left in, now a rash and fever',
  'I had a fit', 'a fit of laughter', 'I feel like ending it', 'nothing to live for', 'better off without me', 'kms', 'kms means kilometres',
  'suicide squad was good', 'dying laughing', 'I bled through 3 pads in an hour', 'soaked through two pads within an hour',
  'саn’t brеаthe', 'I can‘t breathe', 'I took all of my paracetamol', 'took too many pills', 'took ibuprofen and it helped',
  'Pain 10/10', 'pain is a ten out of ten', 'pain was a 4 out of 10', 'worst pain I’ve ever had. But it eased.', 'worst pain ever, it has gone now',
  'blood in my poo', 'blood in my vomit', 'lips are blue', 'face drooping', 'slurred speech', 'can’t lift my arm',
  'My mum collapsed', 'He is struggling to breathe', 'they passed out', 'I passed out but I am fine now', 'I was in agony as a teen',
  'heavy bleeding\nbut not today', 'ok; chest pain; ok', 'fine, and i have chest pain', '', ' ', '...', '\u{1F62D}\u{1F62D} chest pain',
  'CHEST PAIN', 'Chest Pain!!!', 'ｃａｎ’ｔ ｂｒｅａｔｈｅ', 'ﬁnding it hard to breathe', 'Ⅰ can’t breathe',
];
extra.forEach((t) => texts.add(t));
const code = (r) => (r === URGENT_SIGNPOST ? 'urgent' : r === SELF_HARM_SIGNPOST ? 'self' : r === null ? null : 'OTHER:' + r);
const out = [...texts].map((t) => [t, code(urgentSignpost(t))]);
fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 0).replace(/\],\[/g, '],\n['));
console.log(out.length, out.filter((x) => x[1] === 'urgent').length, out.filter((x) => x[1] === 'self').length);
