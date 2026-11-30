# Notes, design agent C (13 Nov 2026)

Sources live in `mockups/_src-C/` (`NN-name.src.html` + shared `kit.css`, `kit.js`); `python3 _src-C/build.py NN-name`
inlines them into the self-contained `mockups/NN-name.html`. `_src-C/shot.sh NN-name` builds and renders.
The body figure outline is agent D's shared drawing (`shared/body-figure.svg.html`), restyled per direction.
Assumption used in all three: the "stopped her on 7 days" are shown as the 7 days at 7/10 or worse (the seed gives the
count, not the dates). The 3-month sentence ("18 days since 26 June, 10 at 7/10 or worse") is counted from spec section 9.

## 07-wren-guides.html
- References opened: refs/finch/sheet-1.jpg, sheet-2.jpg, sheet-3.jpg (= 01 to 08); refs/duolingo/sheet-1.jpg, sheet-2.jpg;
  refs/noom/sheet-1.jpg, sheet-2.jpg; refs/headspace/sheet-1.jpg, sheet-2.jpg; assets/wren-icon.svg; photo record-phone-on-bed-braids.
- Three decisions: (1) Wren asks every question in a speech bubble and only responds ("Got it. Save when you're ready.");
  (2) chunky pressable buttons with a thick bottom edge, pain as an 11-key number pad; (3) progress is a forward path
  ("28 days on your record", 7, 14, 21, 28, next 35), no streak; the doctor side drops Wren, photos and raspberry.
- Fixed after looking: hidden "saved" line was showing; content showed under the tab bar; block-robot body figure replaced
  by the shared natural outline; anchors cut to the two ends (clinical 10.2); action bar that cut the section rows moved
  inline under Record strength; sections put in GP order (clinical 10.4); welcome photo zoomed so she reads at phone size.
- Still to improve: a "Same places as usual" quick answer on phone 4; show the saved state of Today as an eighth frame;
  the Evidence first screenful shows only one chart; dark mode and a large-type frame are not drawn.

## 08-japan-gentle.html
- References opened: refs/lunaluna/sheet-1.jpg, sheet-3.jpg; refs/sofy-be/sheet-1.jpg, sheet-2.jpg; refs/zutool/sheet-2.jpg;
  refs/sofy-girl/sheet-1.jpg; refs/paircare/sheet-2.jpg; refs/epark-okusuri/sheet-1.jpg; refs/asken/sheet-1.jpg;
  refs/utokyo-endo-clinic/01.jpg; research/04 sections B and C; photo rest-sofa-shawl-tea.
- Three decisions: (1) Today is the month calendar with today's cell open beneath it, and one-tap moon tokens for bleeding;
  (2) Wren is small and at the edge (welcome corner, "why we ask" strip), one short line, never on data;
  (3) For my doctor is a "notebook": fixed header, the Tokyo-clinic month grid filled from September, a medicines notebook list.
- Fixed after looking: week strip replaced by the month (lead); 0 to 10 changed from small dots on a wedge to two rows of
  44 px cells (lead); month grid enlarged to two rows of 15 days with pain digits on teal cells (lead); floating Record
  button removed; tab bar made opaque; natural body outline.
- Still to improve: the grid's "Painkillers" row is empty because the seed has no daily doses; legs pain has no dates in the
  seed so it is a footnote, not a row; phone 4 pills crowd the bottom; no saved-state frame.

## 09-warm-companion.html
- References opened: refs/nuanyue/sheet-1.jpg, sheet-3.jpg; refs/meiyou/03.jpg, 08.jpg (01 from the research notes);
  refs/xiyou/sheet-1.jpg; refs/dayima/sheet-2.jpg; refs/dxy-doctor/sheet-1.jpg; refs/haodf/sheet-1.jpg; refs/maya/sheet-1.jpg;
  refs/pink-diary/sheet-1.jpg; photos joy-mother-daughter-coffee, rest-tea-in-bed-hand.
- Three decisions: (1) a photograph band with one large daily card over it; pain is a ring with big minus and plus buttons
  and a rising bar track; (2) the doctor tab is a four-step "Prepare for my visit" flow ending on a consultation card in her
  words; blood tests sit inside step 3 with "keep a photo of the slip"; (3) big pastel choice cards and warm apricot tiles
  on her side, lilac-grey and ink only on the doctor side.
- Fixed after looking: ring showed a stray dot before any number was chosen; bar track too faint; band text overflow.
- Still to improve: the welcome photo shows faces, so the shipped app needs a released photo; the bar track targets are
  29 px wide (the plus and minus buttons are the 60 px route); periods chart is three equal bars because the data is 28, 28, 28.

## Changes made from the reviews (round 1)
LEGAL-CHECK.md section A and the 07 / 08 tables, applied to 07, 08 and 09:
- A3: "at 7/10 or worse" is now "at 7 out of 10 or above"; "Worst was 9" is "Your highest number was 9"; "worst 6/7/9" is
  "highest"; tile "How bad" is "Highest pain number · 9 out of 10".
- 07/08 phone 5: "5 pain days fell in or next to it" replaced by a plain count. NOTE: counted from spec section 9 the
  figure is "pain on 3 of your 6 period days (19, 21, 23 September), and on 7 other days", not the "4 of 6" in the
  suggested sentence. I used 3 and 7. The lead should settle one sentence for all directions.
- 07/08 phone 6: "none helped a lot" replaced by her own three phrases.
- A1: why-we-ask is now "It decides which check-in questions come first. It does not change what Zeeba tells you."
- A9: welcome promise is "Your record is private to your account. No adverts." (08 tile: "Private to your account").
- A6: "What doctors look for" carries "It does not use your results."; 07 and 09 Evidence gained "Questions to ask your
  GP" under a "Reading, the same for everyone" heading.
- A10: doctor-page label is the full "Recorded by the patient in Zeeba Health, 26 June to 24 September 2026. Not a
  clinical record. Not checked by a clinician."
- A7: welcome captions say "photo: stand-in, not for release".
- 08 grid: "Filled in by the patient." under it; "worst that day" is "highest pain that day".
Not done: the consent screen position is not drawn (it sits before phone 2 in the flow).

BENCHMARK.md:
- 07 fix 1: Wren now uses the pose files (wave, wink, happy, calm) at 84 to 128 px; 08 and 09 use them small at the edge.
- 07 fix 2 and shared figure fix: natural outline; chip list ends above the button. 07 fix 3: dates no longer wrap.
- 07 fix 5: Save PDF widened; empty days are solid dots, not dashed rings; the dash before a number is chosen is gone.
- 08 fix 1: key line above the grid, 12 px labels with padding, no hatching, actions moved inline so nothing covers it.
- 08 fix 2 (part): calendar rows taller with 14 px dates, moons moved to the cell corner. Bleeding tokens stay on Today
  because the lead asked for one-tap tokens there; this is the open density question for 08.
- 08 fix 3: the "worst pain" pseudo-key is gone (10 is a wide key). 08 fix 5: Wren sits inside the welcome sheet.
- Not done: 07 fix 4 (livelier palette), a Wren "world" or scene.

TEST-REPORT.md common faults: chart digits raised to 12 px; "Need to talk to someone now? Samaritans 116 123 · Shout,
text 85258" added to every Today footer. Not done: error-state frame, dark and large-type frames, second photograph.
My three directions had no scored section in TEST-REPORT.md when I finished.

## Round 2 (lead's decisions, TEST-REPORT 07 and 08, LEGAL-CHECK 09, body figure v2)
Source of the month grid in 08: University of Tokyo Hospital endometriosis clinic first-visit sheet,
`refs/utokyo-endo-clinic/01.jpg` (named here only; the mockup says "a university hospital endometriosis clinic").
Build note: `_src-C/build.py` now inlines the judge's `shared/body-figure-v2.svg.html` wherever a source file has
`<!--FIG kind id on=... counts=...-->`; `r2*.py` are the one-off round-2 edit scripts.

All three
- One set of counts (spec, last bullet): "3 of your 10 symptom days were also period days (19, 21 and 23 September)";
  "18 days with nothing recorded"; no "in or next to"; medicines in her own words.
- "Days it stopped you" and the 08 grid row are labelled "sample placement".
- Phone 4 uses body figure v2: the labelled close-up is the main tappable drawing, the whole figure sits small beside it,
  a Front / Back switch swaps both, and every zone is also a 44 px chip, plus "Same as usual" and "Nowhere in particular".
  Skip and the main button share one row so the list ends above them. Evidence "Where it hurts" uses the same figure.
- Tester: ranges written "115 to 165", "4 to 6", "0 to 10"; help button in the same corner on every screen of 07 and 09
  (08 had it); include switches have a 44 px hit area; after a save Wren says one fixed line, "Saved. Thank you for
  recording today." (it answers the save, never the number).

07: Wren stands in a small scene (sky, hill, cloud) behind the bubble, one pose per screen; leaf green and sky blue
added as the second colour for progress and the scene; Evidence opens on two charts (pain and period, days it stopped
you); the blood-test rows no longer wrap; the "28 days" path is clear of the tab bar.
08: bleeding tokens moved off Today to step 1 of the follow-ups, so Today is the calendar plus one question; calendar
rows and digits larger; month grid text larger, bleeding marks darker; "Sep" throughout.
09: the bar track is two rows with 44 px targets; "Prepare for my visit" is labelled and step 3 is no longer ticked
while blood tests are empty (Today says 2 of 4 steps); all zones are chips; Wren's line is "Hello, Sam. One number is
plenty."; the slip photo tile says "Kept on this phone only"; the welcome photo carries a visible "stand-in" tag.

Still open
- 07: an after-save frame and a second photograph (tester fix 5) are not drawn. The whole-body figure beside the
  close-up is 72 px wide, below the 150 px its author recommends, so legs, chest and shoulder rely on the chips.
- 08: Today still shows the whole month above the question (the lead's choice; the tester wanted the question first).
- 09: keeping a photo of a lab slip is a new kind of data: it needs the consent wording, privacy page and DPIA before
  it could ship (legal check). 09 has no TEST-REPORT or BENCHMARK section yet.
- None: consent screen, error state, dark mode and large-type frames.

## Round 3
- 09 phone 7: "Keep a photo of the slip" removed (new kind of data, out of version 1); "Who ordered it and when" is there instead.
- 07: an "after Save" inset sits at the right of the reference band (Wren happy, "Saved. Thank you for recording today.",
  same line whatever the number, no streak); the live page does the same when Save is tapped. Today's record card now
  carries a second photograph (portrait-mature-outdoor-sun, a different woman, on the "28 days on your record" card,
  away from the pain control).
- All three, phone 4: the whole-body figure is 122 px wide beside the 192 px close-up. To fit it is cropped from the
  shoulders to the thighs (the v2 drawing with a tighter viewBox), so head and lower legs are not shown.
- 08 Today: both orders were rendered. Kept: the question card first, the month beneath. It reads calmer: the one thing
  to do is at the top in the thumb's reach of the title, and the calendar becomes the record she looks at after. The
  calendar-first version is saved as `_src-C/08-japan-gentle.calendar-first.bak.html` (the "today's cell opens beneath"
  idea is lost in the kept version).
- 09, from TEST-REPORT round 1 and BENCHMARK: one pain input (the two-row bar track, 44 px targets) with the numeral
  in the ring, plus and minus removed; greeting on plain cream, the photograph is a still-life strip behind the top of the
  daily card with no text on it; choice tiles are white with one selected style (no colour tied to a condition);
  Evidence "Day by day" is a 7-column, 4-row calendar of squares with weekday headings; Record strength is a full-width
  7-segment bar; Save PDF widened; trust chips on one line.
Still open: 09's four steps are a header, not yet sections she can open (benchmark fix 4); on 09's calendar the period
drop sits close to the digit on 19, 21 and 23 September; the 09 photo strip shows only about 50 px of the image;
07's photo card text wraps to two lines. Round-2 scores for 07, 08, 09 were not in TEST-REPORT.md when I finished.

## Final round
- Text sizes, set in CSS in all three: explanatory lines (`.sm`) 17 px; other supporting text raised to 15 or 16 px;
  nothing under 13 px; chart digits and axis labels 14 units (about 13 px on screen); date labels 12 px or more.
  Controls were already 44 px; 08's pain pad is now eleven equal keys (no double-width 10).
- Legal: 09 welcome says "Private to your account" (chips stacked, one per line); 09 "Who ordered it and when" asks for
  a role ("GP, hospital clinic, private test"), not a name; 07 Today's record card uses a still-life
  (still-daffodils-tea), no person.
- Judge: "Days it stopped you" is plain filled squares with the sentence naming them (no crosses); 08 moons sit under the
  date, not beside it, and the "* sample placement" note is in the key above the grid; 09 calendar cells are taller with
  the period drop moved to the top corner, bar digits darker, Save PDF given more room.
- Close-ups opened after the last build: 07 phones 3 and 4, 08 phones 4 and 6, 09 phones 3 and 7, plus all three full rows.
Still open: 07's Wren poses differ only in face and arm (judge: "still one pose"); 08 on the phone still shows the full
month grid, not a week (tester's suggestion); in the 08 grid the day numbers 16 to 30 touch; 09's four steps are a
header, not openable sections; 09's hero ring is small beside the title, not the centre of the card.

## 13e-flagship-doctor-report.html (the complete "For my doctor", flagship look)
- Built from `_src-C/13e-flagship-doctor-report.src.html`; `build.py` copies designer E's styles and icon sprite out of
  `13-zeeba-flagship.html` at build time (that file is not edited) and inlines the shared figure v2.
- Report references opened and what was taken: refs/balance/06-report-crop.jpg (identity block first, one row per
  month); refs/visible/07-report-crop.jpg (header band with title, date range and name; "self-reported" under headings;
  periods on the same time axis as symptoms); refs/manage-my-pain/06-report-crop.jpg (title + date range header, rule,
  "page x of y", places as a counted list); refs/guava/04-report-crop.jpg (her questions first, medicines with her own
  note, "put together by the patient"); refs/utokyo-endo-clinic/01.jpg (one grid per month, a column a day).
  Not taken: severity colours, trend arrows, percentages, scores.
- Row 1, six phones (`?only=1..6`); row 2, three A4 pages (`?page=1..3`). GP / Gynaecologist switch on phone 5 re-orders
  the list from clinical 10.4; toggles, chips and ticks work.
- Assumptions to check: "stopped me" ticks placed on the 7 September days at 7 or above (sample placement); July and
  August "stopped me" left blank; heavy days = days 2 and 3 of each period; June's period days (26 to 30) are on the
  chart but have no grid; "Pain" is shown picked as her priority as an example state; Priya's dates, counts and
  wording are invented layout samples; blood rows on PDF page 3 are the spec's SAMPLE rows although Sam's section
  list says "None added yet".
- Not drawn: the gynaecologist version of the PDF, "Show on my phone" large-type view, contraception and family
  history editors.
- 13e last fixes (lead): PDF body map regions are mid-grey with the day count in black on them; phone 1 "Add my priority
  and questions" is a quiet row with a plus; phone 6 ends its first screenful on a whole Testosterone row with the
  SAMPLE tag on the card (hair and mood moved below). Sizes: phone explanatory text 17 px, labels 14 px, targets 44 px;
  A4 pages nothing under 12 px (9 pt at print size).
- 13e paper fixes (judge): month grids show a row only where something was recorded, said once in the key; page 1 has handwritten blanks for date of birth and NHS number (not stored). Legal: "doctors are told to ask" is now "doctors often ask" (2 places).
- 13e clinical fixes (CLINICAL-CHECK.md): PDF page 1 now carries "Treatments I have tried, and whether they helped" (3)
  and "My questions" (under 1); page 1 order is 1 what I'd like, 2 one line, 3 treatments, 4 symptoms, 5 chart, 6 daily
  life. To make room the body map moved to page 2 under the month grids, and periods plus contraception/family history
  moved to page 3 with blood tests, what I was told and notes. "Deep inside or bottom" is two rows: "Deep inside
  (vagina)" 1 day (sample placement: the seed gives one combined day) and "Bottom (back passage)" 0. "On the pill" is
  "On hormonal contraception". No "are told to" lines remain.
- 13e: Deep inside (vagina) and Bottom (back passage) are each 1 day, 22 August (seed entry lists both); sample-placement label removed.
- 13e row 3 (added last): phone 7 "Show on my phone" (large type, black on white: her one line, four counts, her
  priority, "Swipe for the chart"), phone 8 the same pain-and-period chart sideways, and PDF page 1 in the
  gynaecologist's order (`?page=4`): what I'd like, one line, where it hurts, pain and periods, treatments (hormone
  treatment first), scans and operations so far. Pages 2 and 3 of the gynaecologist version are not drawn.
- 13e consistency (clinical re-check): chart headings say "four periods"; whole-record body maps and place tables show legs 5 days (16 August + 4 in the last 28); page 1's 28-day table keeps 4. Lower tummy stays 10 'in the last 28 days': its whole-record count was not given.
- 13e consistency (clinical re-check): chart headings say "four periods"; whole-record body maps, place tables and phone 2 show legs 5 days (16 August + 4 in the last 28); page 1's 28-day table keeps 4. Lower tummy stays 10 'in the last 28 days': its whole-record count was not given.
- 13e whole-record places (lead, from the seed): lower tummy 18 days (10 in the last 28), legs 5, lower back 1 (19 July), deep inside 1 and bottom 1 (22 August) on GP page 2, the gynaecologist page and phone 2.
