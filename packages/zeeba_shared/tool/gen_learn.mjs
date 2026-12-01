// Emits the Dart data for lib/learn/pages.ts from the module itself (so no string is retyped by hand).
import fs from 'node:fs';
import path from 'node:path';
const R = process.argv[2];
const L = await import(path.join(R, 'rn_legacy/lib/learn/pages.ts'));
const q = (s) => "'" + s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$') + "'";
const src = (s) => `LearnSource(label: ${q(s.label)}, url: ${q(s.url)})`;
const list = (xs, f, ind) => `[\n${xs.map((x) => `${ind}  ${f(x)},`).join('\n')}\n${ind}]`;
const block = (b, ind) => {
  const parts = [];
  if (b.heading) parts.push(`heading: ${q(b.heading)}`);
  if (b.lead) parts.push(`lead: ${q(b.lead)}`);
  if (b.bullets) parts.push(`bullets: ${list(b.bullets, q, ind + '  ')}`);
  if (b.text) parts.push(`text: ${list(b.text, q, ind + '  ')}`);
  return `LearnBlock(\n${parts.map((p) => `${ind}  ${p},`).join('\n')}\n${ind})`;
};
const page = (p) => `LearnPage(
    id: LearnId.${p.id === 'next-steps' ? 'nextSteps' : p.id},
    title: ${q(p.title)},
    blurb: ${q(p.blurb)},
    blocks: ${list(p.blocks, (b) => block(b, '      '), '    ')},
    links: ${p.links ? list(p.links, src, '    ') : 'null'},
    sources: ${list(p.sources, src, '    ')},
  )`;
const out = `const learnNotice = ${q(L.LEARN_NOTICE)};

const learnPages = <LearnPage>[
${L.LEARN_PAGES.map((p) => `  ${page(p)},`).join('\n')}
];

/// Common questions to ask a GP: the same list, in the same order, for everyone. She picks the ones she wants; they
/// join her own questions on the report, word for word. Never pre-ticked, never suggested from her records.
/// Each is ONE sentence ending in "?": agendaBlockOf() splits a note into questions at sentence ends.
/// Based on design/uiux-2026-11-13/research/02-legal-uk.md §9.2(b) and NICE NG73 (scan, referral).
const commonQuestions = <String>[
${L.COMMON_QUESTIONS.map((x) => `  ${q(x)},`).join('\n')}
];
`;
fs.writeFileSync(process.argv[3], out);
fs.writeFileSync('learn.json', JSON.stringify({ notice: L.LEARN_NOTICE, pages: L.LEARN_PAGES, questions: L.COMMON_QUESTIONS }));
