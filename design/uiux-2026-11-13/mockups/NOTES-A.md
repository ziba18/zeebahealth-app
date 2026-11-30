# Notes from design agent A (13 Nov 2026)

Files: `01-apple-native.html`, `02-records-trust.html`, `03-report-first.html`. Renders in `shots/`.
Sources are in `_src-A/` (one `.src.html` per direction, plus `common.js` for the sample data, charts and taps,
`symbols.html` for the line icons, and `build.sh`, which joins them, pulls the figure from
`shared/body-figure-v2.svg.html` and renders). The built HTML files are self-contained. Edit the source, not the built
file, or the next build overwrites the change. `build.sh` now uses paths relative to itself: run `_src-A/build.sh <stem>` for the whole row, or
`_src-A/build.sh <stem> 3,5 [side=back|q=b]` for single phones (saved in `shots/A-close/`).

All three were tested in headless Chrome: tapping a pain number sets it and enables Save, Save shows the saved state,
the range switch swaps the charts, and tapping a body region or its chip selects both.

## 01-apple-native.html · "Apple Health native"

References opened: `refs/apple-health/sheet-1.jpg`, `01.jpg`, `02.jpg`, `04.jpg`; `refs/nhs-app/sheet-1.jpg`, `02.jpg`;
`refs/oura/sheet-1.jpg`, `03.jpg`; `current-app/today.png`, `doctor.png`.

Three decisions that define it
1. Apple Health's card anatomy on every screen: small coloured title with an icon, a sentence that states the finding,
   then the chart, on white cards over #F2F2F7.
2. Raspberry only on things she taps. Pain is indigo in three steps with the digit always shown; period days are coral
   drops. The doctor page has no raspberry in its content (black Save PDF, green switches).
3. One pain control: a slider with the digits 0 to 10 under it as the tap alternative, and a large rounded numeral.

Fixed after looking at renders and after reviews
- Lead: block figure replaced twice, now the shared v2 drawing with the pelvis close-up as the main tappable picture
  and a Front / Back switch; content no longer shows through the tab bar (fade); pain-and-period bars moved first on
  Evidence with two small chart tiles under them; Record strength ring shows 7 segments and names the two empty parts.
- Benchmark: removed the "?" stepper and the two spare controls; "Say this first" moved into the summary card so no
  card sits under the Save PDF bar; black chips replaced by a quiet list; mini chart added to the "Your record" tile;
  the glossy Wren replaced by the flat glyph on Today (full Wren stays on welcome and onboarding).
- Legal: all section A wording (7 out of 10 or above, No or not yet, why-we-ask, privacy line, report label, reading
  link line, stand-in photo and consent notes in the captions).
- Scorecard: second onboarding question moved to its own screen; 13 px notes raised to 14; chart labels to 12; range
  switch 44 high; larger hit areas on switches and Edit; Samaritans and Shout line on the Today footer.
- Sample data: "3 of your 10 symptom days were also period days" (my earlier "4 of 6" was a miscount) and "18 days with
  nothing recorded".

Still to improve
- The 0 to 10 digits are 30 wide by 44 high. A real slider drag would carry it, but the mockup has no drag.
- No plain-words meaning under the number except at 0 and 10. The judge asked for one; the clinical notes say the
  mild / moderate / severe bands are study cut-offs, so I left the middle unlabelled. Needs a decision.
- Phone 7: the second result still runs under the Add a result bar.
- No error state, no dark version, no large-type version, one photograph only.

## 02-records-trust.html · "Records you can trust"

References opened: `refs/nhs-app/sheet-1.jpg`, `sheet-2.jpg`, `sheet-3.jpg`, `02.jpg`, `04.jpg`; `refs/guava/sheet-1.jpg`,
`sheet-2.jpg`, `04-large.jpg`; `refs/ada/sheet-1.jpg`; `refs/pocket-pharmacy/sheet-1.jpg`; `refs/epark-okusuri/sheet-1.jpg`.

Three decisions that define it
1. Green (#00664F) as the trust colour. Guava and EPARK both lead with green; NHS blue belongs to the NHS. No logo,
   no lozenge. No raspberry anywhere.
2. Structure from the NHS App: coloured header band with Help in the same place, white row lists with a bold green
   label and chevron, heavier bottom edge, solid tab bar, results listed by month.
3. The doctor page is a "Summary for your visit" document card with label-and-value rows; parts are ticked in or out.

Fixed after reviews
- Lead: header band, month-grouped test results, shared figure v2.
- Benchmark: the 6 + 5 number pad became one joined row of 11 with the chosen number shown large; Save PDF full width
  with Print, Show, Share as links; Wren removed from the headers; welcome photo runs to the top edge with a sheet over
  it; cards no longer cut by the bars on phones 3, 5 and 6.
- Scorecard: dark digits on the mid-blue days (was 3.36:1); Profile button added beside Help; Help 44 high; second
  onboarding question split off; saved message says she can stop there.
- Legal: section A wording; "Recorded by the patient. Not a clinical record." now visible at the top of the summary.

Still to improve
- It reads as correct and plain, close to a website. The scorecard wants more iPhone convention and a moment of
  delight; I held back because the lead approved the register. It may be best as the look of the Doctor side only.
- Number cells are 30 wide. Phone 7: the last tick row of the second result meets the tab bar.

## 03-report-first.html · "Report first"

References opened: `refs/balance/06-large.jpg`, `06-report-crop.jpg`, `sheet-1.jpg`, `sheet-2.jpg`, `sheet-3.jpg`;
`refs/health-and-her/sheet-1.jpg`; `refs/peppy/sheet-1.jpg`; `refs/elektra/grid.jpg`.

Three decisions that define it
1. Today opens on the paper report she is building (mint header block, serif name, small-caps labels, 5 of 7 parts),
   with "Add today to your report" directly under it. The doctor tab is that same sheet in full.
2. Deep teal header band on every screen, serif headings, pill buttons, tinted panels. Pain is plum; the main chart is
   a dot grid like Balance's report chart, with period drops under it.
3. Photographs as editorial openers only: welcome, the milestone card on Today, the Reading section on Evidence.

Fixed after reviews
- Legal (strong amber): the welcome face lying down was replaced by a faceless photo (hands, notebook and phone).
  "Sam's own record · recorded by the patient · not a clinical record" is inside the report header; section A wording.
- Lead and judge: no "?" as the hero (prompt reads "Tap a bar"); two charts in the first Evidence screenful; photo no
  longer cut by the tab bar; figure v2; Save PDF wide with three small actions.
- Scorecard: Help and range pills 44 high; second onboarding question split off.

Still to improve
- Not yet scored by the test or benchmark reviewers when I stopped, so it has had one fewer round than 01 and 02.
- The rising-bar pain control is 26 wide per bar. Small-caps labels are 11 to 12 px.
- Phone 6 is one long sheet, so it always continues under the action bar; phone 4 shows a sliver of a third chip row.
- The milestone card sits below the first screenful, so the editorial photography is only seen on welcome at a glance.

## Round 3 (all three), after the lead's decisions

- Pain scale: anchors only at 0 ("no pain") and 10 ("worst pain you can imagine"); the chosen number shows large as
  "9 out of 10". No words for the middle numbers.
- 0 to 10 targets, measured in the browser: 01 is a real slider (drags) with 52 x 52 minus and plus keys; 02 is two
  rows of keys, 53 to 64 wide by 52 high; 03 keeps the rising bars (now outlined in plum, tappable, 26 wide) as the
  picture, with 44 x 56 minus and plus keys as the input that passes.
- Nothing runs under a fixed bar in the first screenful: 01 and 02 phone 7 have "Add a result" in the page, not in a
  fixed bar; 03 phone 6 ends on a whole sheet marked "Page 1 of 3" and page 2 starts below it; 03 phone 7 is one
  complete sheet.
- The second onboarding question is real: Continue on phone 2 opens "Has a doctor told you that you have it?" in the
  same phone (add `?only=2&q=b` to see it directly). An eighth phone does not fit the 3000 px row.
- Back view of phone 4 rendered and checked in all three (`shots/A-close/*-p4-side=back.png`): lower back, hips and
  bottom are large labelled regions; choosing one updates the list.
- 01: Help is a labelled button on every screen; a second photograph (two friends walking) on a "Your record" card
  on Today; "Good day, nothing to add" is a text button.
- 03, from its scorecard (85.5) and benchmark (8.5): small capitals 13 px minimum and the smallest ones turned into
  sentence case; "Why we ask" upright; blood tests as label-and-value rows with a 34 px result; "days it stopped you"
  as marked squares on a neutral card; mid-plum lightened so its digit passes contrast; Help 44 high; Profile button
  added; welcome has two buttons and a text link; a milestone photo card sits in the first Today screenful.

Still open after round 3
- 03: the bars themselves are 26 wide (the keys are the passing input). Wren is still the glossy icon on welcome and
  onboarding in all three; the judge wants a one-colour Wren for 02 and 03 and none exists in teal or cream.
- 01 phone 4, back view only: a sliver of the second chip row shows above the button.
- Not done: error state, dark version, large-type version; a third chart in the first Evidence screenful of 03.
- 03 has not been re-scored since these changes.

## Final round (all three), measured by script in headless Chrome

Result on the built files: no button or input under 44 x 44, and no text in a phone under 13 px.

- Text: every `.s` explanatory line is 17 px (was 15); row sub-lines 15 to 16; tab labels, figure captions, legend
  digits, tags 13; chart digits 12.
- Controls: include switches are 51 x 44 (01, 03) and tick boxes 44 x 44 (02); "Edit" and "10 entries" 44 high.
- Pain input, resolving the tester (44 px keys) against the judge (one input, a visible numeral):
  01 has two rows of round keys 49 x 49 and a large numeral, slider and stepper removed; 02 has two rows of separate
  square keys 49 x 52; 03 keeps the rising bars as a picture only (no longer buttons) with the 64 x 56 minus and plus
  keys as its one input and the number large between them. The empty state reads "0 to 10".
- Under fixed bars: 01 phone 4 (front and back) and 03 phone 4 no longer show part of a chip row; 01 phone 6 Record
  strength is one compact card above the action bar.
- Legal: 02 "Share a link" is "Share"; the people photo on 01 Today is replaced by a still-life (mug and apples on a
  windowsill); captions of every phone with a photograph say "stand-in, not for release".
- Tester and judge: "days it stopped you" squares are filled with a dot in the direction's dark colour, not black
  crosses; 02 mid-blue lightened to #8FAAD0 so its dark digit passes contrast.

Not changed, on purpose or for lack of an asset
- 03: the judge asked to drop the stepper and keep tappable bars; 11 bars cannot be 44 wide in one row, so the bars
  became the picture and the stepper the input. Wren is still the glossy icon (no one-colour teal or cream Wren exists).
- 02 welcome still reads as a web page; no second photograph or milestone was added to 02.
- 01 has one photograph of a person (welcome) and one still-life; the tester's "delight after saving" is only Wren's
  line changing.

## 13c-flagship-first-run.html · the complete first run in the flagship look (12 phones, two rows of six)

Built by `_src-A/make13c.py`, which copies the styles, arc control, parts bar, welcome phone and consent phone from
designer E's `13-zeeba-flagship.html` (that file is not edited) and takes the icons from `_src-A/symbols.html`.
Render: `shots/13c-flagship-first-run.png` (window 2600 x 2100); `?only=1` to `?only=12` shows one phone.

References opened: `refs/flo/sheet-1.jpg`, `sheet-2.jpg`; `refs/duolingo/sheet-1.jpg`; `refs/noom/sheet-1.jpg`;
`refs/headspace/sheet-1.jpg`; `refs/apple-health/sheet-1.jpg` (earlier); `shots/13-zeeba-flagship.png`.

Order: 1 welcome · 2 to 4 intro cards (the real check-in as an example, a real chart from Sam's record, the sample
report page) · 5 sign-up (Apple, Google, email) · 6 consent · 7 name · 8 what brings you here · 9 has a doctor told
you · 10 what bothers you most (tiles, up to 3) · 11 how long · 12 first entry on her record, then the reminder ask.
Questions 5 (last period) and 6 (appointment) are named in the band and caption, not drawn.

Measured by script: no control under 44 x 44, no text under 13 px, nothing under a fixed bar; a fourth tile cannot
be chosen on phone 10.

Still to improve: the arc's pick-a-number step for the first entry is not drawn (phone 12 shows it answered); the
email sign-up form and the sample-report page reached from welcome are not drawn; Wren's pose on phones 8 to 11 is
the same calm one; phone 12 shows Wren's happy pose on the report card, in the same view as the saved 9 out of 10,
which the tester may read against the "no celebration beside a pain number" rule.

## 13f-flagship-evidence.html · the complete Evidence tab in the flagship look (12 phones, two rows of six)

Built by `_src-A/make13f.py`: the head (styles, icons, figure templates) and the script are copied from designer E's
`13-zeeba-flagship.html`, which is not edited; phone 1 is E's Evidence screen unchanged. Re-run the script if E's
file changes. Render: `shots/13f-flagship-evidence.png`; close-ups of phones 2, 3, 6 and 11 in `shots/A-close/13f-p*.png`.

References opened: `refs/visible/sheet-1.jpg`, `refs/bearable/sheet-1.jpg`, `refs/endi/sheet-1.jpg`; from earlier
rounds `refs/apple-health/02.jpg`, `sheet-1.jpg`, `refs/guava/04-large.jpg`, `sheet-1.jpg`.

Word counts I derived from `lib/preview/seed.ts` (her words plus the "where" field, one count per day):

| Word | Last 28 days (10 entries) | Since 26 June (18 entries) |
|---|---|---|
| sharp | 5 | 7 |
| squeezing | 5 | 6 |
| legs | 4 | 5 |
| tired, or "worn out" | 3 | 5 |
| dizzy or lightheaded | 3 | 3 |
| bowels | 0 | 1 (22 August) |
| urine | 0 | 1 (25 July) |

Phone 2 charts the five that occur in the last 28 days. Bowels and urine are 0 in that range, so they are not drawn.
Legs since 26 June is 5 in the seed (16 August as well as the four September days); E's long Evidence page says
"Legs on 4" for that range, which matches the spec's 28-day figure, not the seed's all-time one.
Other counts taken from the seed: days it stopped her by month are 2 in July, 3 in August, 7 in September; the seed
has no "Good day" entries, so phone 7 shows 0.

Placement that differs from the brief: "What you've tried" is on phone 3 (3 months), because the calendar, the word
bars and the period list fill phone 2 exactly. Headings say "you / your" to match E's phone 1, where the brief wrote
"me / my". Phone 11 ("Priya, 28") is an invented layout sample: period starts 2 April, 13 May, 19 July, 26 August
give 41, 67 and 38 days; every other number on it is made up and labelled SAMPLE.

Measured by script: no control under 44 x 44; chart digits 12 px or more; no card cut by the tab bar. Text under
17 px that remains: row sub-lines at 16, captions at 14 to 15, and E's own phone 1.

Still to improve: the 1-year range, the PCOS skin and hair months as a chart, and the reading page itself are not
drawn; phone 10's reading rows and phone 9's ticks are the only interactive parts besides E's range switch.
