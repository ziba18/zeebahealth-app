# Benchmark: our 12 directions against the real apps

Judge: the competitor-research agent (46 real apps, 339 store screenshots opened, see `../research/03-competitors-west.md`).
Method: each direction's row render (`shots/NN-name.png`) was opened in two halves (`shots/judge/NN-name-A.jpg`, `-B.jpg`) and compared with the real screenshots it names in `../refs/<app>/`. Marks are for how it would sit between real App Store screenshots, not for effort.

Status: FINAL. All 12 directions plus the flagship judged over three rounds. Rounds 2 and 3 are at the end of this file. A shared replacement body figure is at `shared/body-figure-v2.svg.html` (render `shots/judge/body-v2.png`).


---

## Flagship companion sheets (judged 21:50, 13 Nov)

Looked at: each sheet's row render in halves, plus full-size single phones for flagship 3, 4 and 17, first-run 10, check-in 3 and doctor 1 (`shots/judge/13-p3-4-17.jpg`, `13cde-singles.jpg`), the three printed pages, and the four real report crops side by side (`shots/judge/real-reports.jpg`). `13b-flagship-colourways` was not judged (not asked).

### For the owner, in one paragraph

**At the level of the best real apps now:** the doctor side. The printed three-page record and the "For my doctor" tab are better organised than Balance's Health Report, easier to read than Manage My Pain's, and as honest about their source as Visible's; I found nothing as good for gynaecology in 46 apps. The daily check-in (one number, then optional one-tap questions that say why they ask) is as good as Flo's logging and kinder than Bearable's. The first run is shorter and more respectful than Flo's or Noom's and shows the report before asking for an account. The close-up "where does it hurt" screen has no equal in the apps I looked at. **Not yet at that level:** anything that depends on drawing, photographs or movement. Wren is still one glossy picture in one pose; icons are plain line icons where Flo has an illustrated set; every photograph is a stock stand-in; the store frames are tidy but would not stop a thumb; and nothing here moves, so "fun" is still a promise. The pain number also still has no plain-words meaning beside it, which is the one thing Endolog does better than us on the main screen.

### 13c · First run (12 phones) — 8.5
Against the real apps: Flo runs to about 55 steps before a paywall and Noom up to 113 screens (third-party teardowns, see research B1); Duolingo asks about 7 questions and delays sign-up until after the first lesson. I have no first-run evidence for Headspace beyond its store screenshots. Ours is 3 intro cards, sign-up, consent, 6 questions, first entry: about 14 screens, no paywall, every question skippable with a "why we ask". That is the right side of the evidence. The three intro cards are the best part: each shows the real thing (the arc, a real chart, the sample report: "You can see this before you sign up"), where Flo and Noom show promises. Consent on its own screen with two empty boxes and a real "Not now" is better than anything in the reference set. Question skeleton is faithful to Duolingo (back, progress bar, one question, big answers, one button).
Fixes:
1. Account comes before she has recorded anything, which is the opposite of Duolingo's tested order and of the 1-star pattern in frendo and CareClinic reviews. If the consent rule allows, let her answer and make the first entry, then ask for the account to "keep what you just recorded". If it does not, keep "See a sample report first" as prominent as it is now and say "takes 20 seconds" on the sign-up screen.
2. Phones 7 and 9: decorative stock photographs (daisies, tea in bed) under the question. They add nothing and break the "no photos on task screens" rule; remove or replace with Wren.
3. Phone 10 "What bothers you most?": tiles are right (Flo's grid) but the icons are generic line icons in grey boxes; this is the screen that most needs a drawn icon set.
4. Phone 6 consent: about 150 words at 13 px with a "[legal company name]" placeholder. Lead with the two tick boxes and a three-line summary; put the rest behind "Read more".

### 13d · Daily check-in (12 phones) — 9
Against Flo's symptom picker, Bearable, Manage My Pain and Endolog: this takes the right thing from each. One number first and a visible stop ("That's enough for today") is Manage My Pain's "under 60 seconds"; the list of optional follow-ups with a tick on the ones done is its collapsed-question pattern, better laid out; bleeding as five drop tiles with the NHS heavy-period signs appearing only after "Heavy" is cleaner than Flo's or Balance's; "Did it help? Didn't help / Helped a little / Helped a lot" is Phendo's and Manage My Pain's best question; "Anything else? … Speak · Kept exactly as you wrote it" is Juno's text logging without the gushing. The good-day screen thanks her in the same words as a hard day. The PCOS set (skin, tiredness, hair in her own judgement, never a score) fills the gap I recorded: no PCOS app does this. Bearable's weakness ("takes a while to record a full day") is avoided because everything after the number is optional and labelled so.
Fixes:
1. The saved number still has no meaning in words. Endolog's functional anchors (`refs/endolog/07.jpg`: "6 · can't be ignored for any length of time") are what make a 7 mean the same to her and to the GP. Add one short line under the numeral once chosen; it needs clinical sign-off on wording.
2. Phone 7: "I saw blood in my pee" sits in the same chip row as No / A little / A lot, mixing a severity scale with a separate fact. Make it its own tick row.
3. Phones 7 to 10: an "Up next" list under each question makes every screen long and busy; the progress bar already says how much is left. Drop it or collapse to one line.
4. Phone 8: tiredness uses a 6 + 5 pad while pain uses the arc. Two different controls for two 0 to 10 scales; use one.

### 13e · For my doctor: six phones and three printed pages — 9 (pages), 8.5 (phones)
Against the real reports, opened again side by side. **Balance** leads with identity and medicines in a mint block: ours has the "for whom, covers, recorded by me" header but less identity. **Visible** is the best single page for trends (severity strips, periods and treatments on one time axis, "self-reported" under each heading): our page 1 chart (one bar per recorded day with its number, period blocks under the axis, three cycles) is plainer and prints in black, and the "self-reported" honesty is stronger in ours (footer on every page: "Not a clinical record. Not checked by a clinician."). **Manage My Pain** has more tables but at a size nobody can read, 32 pages long; ours is three pages and page 1 stands alone. **Guava** leads with her questions and keeps her own note beside each medicine: ours does both ("helps a little", "No relief from the pain") and adds "What I've been told before" in her words, which none of the four has and which is the heart of this product. The day grid on page 2 is the Tokyo clinic format. Verdict: on paper this is the best patient-made report I have seen for this purpose. The PCOS sample (phone 6: days between periods "41, 67, 38 days later", testosterone as typed) shows the same page works for PCOS.
Fixes:
1. Page 2: the "Painkillers" row is empty on all three months and "Stopped me" is empty for July and August (the footnote explains why). Empty ruled rows look like missing data to a clinician. Print a row only for months where it was recorded.
2. Page 1 header: add an optional line for date of birth and NHS number (she chooses), as Balance does; a receptionist cannot file "Sam".
3. Phone 1: four figures across with labels breaking over three lines ("days it stopped me", "days, nothing recorded"); use a 2 x 2 block as on the printed page. The page also still opens with an empty "What I'd like from today".
4. Page 1 chart: the date labels collide at the left ("1 July" over "26 June"); period blocks under the axis are small and need the word "Period" beside the first one.

### 13g · Store frames (six frames, raspberry and teal) — 7.5
Against the real frames of Flo, Clue, Balance and Visible. What ours get right: Flo's two-line headline (heavy line, light line), one screen per frame, a solid brand colour on the first and last frame as Clue does, and the order (promise, record, where, evidence, doctor, privacy). The designer's own verdict is half right. Cropping in is the right fix for frames 4 and 5: the Evidence and doctor screens are dense, and at store thumbnail size their text is dust. Visible, Guava and Manage My Pain all pull the paper report out of the phone and show it large; ours should do the same with page 1 of the printed record. It is not needed on frames 2 and 3, where the big "9" on the arc and the close-up body map already read at a glance. The larger problems are elsewhere.
Fixes:
1. Frame 1 is a phone showing the welcome screen, so "Your symptoms, on the record." appears twice, and the most valuable frame shows a sign-up page. Balance opens with a user quote, Natural Cycles with its regulatory status, Clue and Visible with a photograph of a woman. We have no quotes or awards yet, so open with the product's proof: the printed page large and tilted, or a full-bleed photograph with the headline.
2. Frames 4 and 5: float one enlarged element (the sentence and bar chart; the printed page) over a cropped phone, as the designer proposes.
3. Frame 6 shows the help page with 999 and Samaritans under "Private to your account". Emergency numbers in a store frame send the wrong signal; show the privacy rows (what we store, download, delete) or the lock.
4. No frame has a person in it. Clue, Visible, Hormona and Natural Cycles all do. One real photograph (from a shoot, not stock) on frame 1 or 5 would do more than any layout change. On colour: teal separates us from the pink and red field and matches the apps that read as evidence (research B9), but the app itself is raspberry; that is the owner's call, not a design fault.

### 13 · Flagship, final render (18 phones) — 9, unchanged
Earlier fixes are in: the Evidence tiles read cleanly, the "Stopped you" squares are filled rather than crossed, and the doctor page opens with her identity block. Phone 4 (one large pelvis close-up, the whole body as a small locator, "Lower tummy, middle · 9 out of 10 · Change", then chips for elsewhere) is now the best "where does it hurt" screen I have seen in any app. Largest-text and dark-mode samples (15, 16) are sound: at 200% the arc correctly becomes a plain list.
**Which pain control to ship: the arc (phone 3), with the list as its large-text form.** Reasons: once a number is chosen the arc puts a very large numeral in the middle with the chosen key filled, which is the confident hero moment every reference has (Endolog, Manage My Pain, Apple) and the pad does not; it is the one control in the set that looks like ours and nobody else's; and all eleven numbers are still plain 42 px buttons in order, so nothing has to be learned. The pad (phone 17) is the safer shape for a hesitant user and its 6 + 5 rows are what six other directions drew, which is exactly what read as "basic". I have not tested either with users: put both in front of five non-technical women before building, as the designer's caption says, and ship the pad only if the arc loses.
Fixes:
1. Phone 3 at rest: "Tap your number" in the middle of the arc is the weakest moment of the best screen. Show a faint large dash or yesterday's number in grey so the centre is never just a caption.
2. Phone 4: nine chips below the map in three ragged rows; group as on phone 18 (Tummy and pelvis / Back and bottom / Elsewhere) or cut to "Elsewhere" plus "Same places as usual".
3. The arc's keys are about 42 px; make them 44.

---

## FINAL ranked table (round 3, renders timed 21:25 to 21:30 on 13 Nov)

| Rank | Direction | R1 | R2 | **R3 final** | What it is built on | Strongest screen |
|---|---|---|---|---|---|---|
| 1 | 13 · Zeeba flagship (with its journey row) | – | – | **9** | Apple Health house look + the best parts of the twelve | 6 Doctor page, 10 Bad-day entry |
| 2 | 03 · Report first | 8.5 | – | **9** | Balance's GP report, teal + serif | 6 Doctor, 4 Where |
| 3 | 10 · Calm and premium | 7.5 | 8.5 | **8.5** | Oura / Visible restraint | 3 Today (number arc) |
| 4 | 12 · The body tells it | 8 | – | **8.5** | Migraine Buddy / Endo-App maps | 6 Doctor ("10 days with pain") |
| 5 | 08 · Gentle and tidy | 8 | 8 | **8.5** | Luna Luna + Tokyo clinic month grid | 6 Doctor notebook |
| 6 | 05 · Real women, bold type | 8 | broken | **8.5** | Clue / Hormona editorial | 1 Welcome, 6 Doctor |
| 7 | 01 · Apple Health native | 7.5 | 8 | **8** | Apple Health | 5 Evidence |
| 8 | 11 · Soft and reassuring | 7.5 | – | **8** | Headspace colour field | 3 Today (big keys on peach) |
| 9 | 07 · Wren guides you | 7 | 7.5 | **8** | Duolingo / Finch | 2 Question (Wren in a scene) |
| 10 | 06 · Friendly data | 7.5 | – | **8** | Bearable | 5 Evidence |
| 11 | 02 · Records you can trust | 7 | 7.5 | **8** | NHS App | 6 Doctor |
| 12 | 09 · Warm companion | 7.5 | – | **8** | Nuanyue / Meiyou (toned down) | 6 Visit steps + card |
| 13 | 04 · Already familiar | 6.5 | broken | **7.5** | Flo | 3 Today (symptom icons) |

Marks 3 to 6 are within half a point of each other and the order among them is a judgement call. Round 3 marks for ranks 1 to 7 used full-size single-phone renders of phones 3, 4 and 6 (`shots/judge/NN-name-p346.jpg`); the rest and the flagship were judged from the row render. `14-flagship-journey.html` does not exist as a separate file: the journey screens are row 2 of `13-zeeba-flagship.html` and were judged there.

## The three to put in front of the owner first

1. **13 · Zeeba flagship.** It is the only one that shows the whole experience (consent, the saved moment, bad-day entry, coming back, an error, help, the reading page) and it keeps the house look she already knows. Every strong idea from the round is in it: the number arc, the pelvis close-up, the paper doctor page with the clinic month grid, sentence above each chart. It is the safest "this is the app" answer.
2. **03 · Report first.** A genuinely different look (teal, serif, paper) built on the UK app women already praise for getting them heard by a GP. The report is the hero of Today. If she wants the app to feel grown-up and medical rather than Apple-neutral, this is it.
3. **05 · Real women, bold type.** The only one with a brand voice and photography doing real work; it answers her "use real images" most directly. It needs a photo shoot to be real (see below).

Why not 12: its best idea, the pelvis-level map, is now in every direction through the shared figure, so as a separate look it has less to add; keep it as the reference for the map itself. Why not 10: it is the most refined, and the flagship has already taken its arc.

## How far the best is from Apple's or Flo's own work

Honestly: the flagship and 03 would now sit between real App Store screenshots without embarrassment, which was not true three rounds ago, and their doctor pages are better than any I found in 46 real apps. But they are a 9 as mock-ups, not as products, and four things separate them from Apple Health or Flo. First, drawing: Apple and Flo have a commissioned illustration and icon system; ours has one body figure I drew in an hour (hands and feet are simplified, it has no character) and Wren as a single glossy render in one pose, which is why Wren still looks pasted on in the calmer directions. A commissioned Wren in five or six poses, in a flat and a 3D version, plus a properly drawn figure and 20 to 30 symptom icons, is the single biggest gain. Second, photography: every photo is a Pexels stand-in, several repeat across directions, and none was shot for these crops; a one-day shoot with real UK women (consented, varied in age, body and skin) would lift welcome, milestones and the reading pages more than any layout change. Third, motion and feel: these are still images. Apple's State of Mind and Flo's logging are loved for how they respond: the arc should fill, the number should grow, the report card should visibly gain a line when she saves, with haptics; none of that can be judged here and it is where "fun, interactive" will be won or lost. Fourth, the last 5% of finish that only real devices expose: Dynamic Type at the largest sizes, VoiceOver order on the body map, dark mode, long names and three-digit results, empty and first-day states for every chart, and tests with real patients and a GP on whether the one-page report is read the way we intend. None of that is a redesign; it is four to six weeks of illustration, one shoot, a motion pass and device testing.

## Faults shared by nearly every direction (fix once, lift all)

1. **The body figure.** (Replacement now available: `shared/body-figure-v2.svg.html`.) Mannequin outlines with dashed ovals in every file. Phendo and Endo-App, two small teams, both ship a better drawing. This is the most visible "made up" signal in the set.
2. **Content under fixed bars.** In 8 of 9 directions at least one phone has a card or heading sliced by the tab bar or action bar, often with fragments of text showing. Real store screenshots end the screen on a whole element.
3. **The pain control is never the best-looking thing on Today.** It is a number pad in a 6 + 5 grid (02, 04, 05, 07, 08, 11) or three redundant controls (01, 10), with a dash or "?" as the empty value. Endolog's full-screen number with a plain-words meaning (`refs/endolog/03.jpg`, `07.jpg`) and Apple's State of Mind (`refs/apple-health/05.jpg`) show what this moment can be. None of ours gives the number a meaning in words.
4. **Wren is one glossy 3D icon dropped into nine different styles.** It suits 07 and 11, clashes with 01, 02, 05 and 10. Each direction needs Wren redrawn in its own manner, or used only on welcome.
5. **The same two or three Pexels photos recur** (woman on sofa with phone in 04 and 07; portrait with macramé in 01 and 10). On the shelf that reads as stock.
6. **Doctor action row**: four small bordered boxes (10, 11, 12) or cramped pills (02, 07). One wide Save PDF plus small secondary actions is what Balance, Clue and Juno do.
7. **Small grey captions** at 11 to 13 px on tinted backgrounds in most files; below the brief's own contrast and size rules.
8. **Only one chart visible on Evidence** in the first screenful of most directions; the brief asks for four, and the references (ENdi `refs/endi/03.jpg`, Apple Health `02.jpg`) show two or three tiles at once.

---

# Direction by direction

## 01 · Apple Health native — store-shelf 7.5/10
Compared with: `refs/apple-health/01.jpg` to `05.jpg`, `refs/nhs-app/02.jpg`, `refs/oura/grid.jpg`.

**1. Faithful?** Mostly yes. The card anatomy is Apple's: coloured small title with icon, chevron, one big number, sentence above the chart ("You recorded pain on 4 of your 6 period days"), segmented range switch, floating glass tab bar, round back button. Phones 5 and 7 could sit beside `apple-health/02.jpg`. Missing signatures: (a) Apple's Summary cards carry a tiny chart on the right of every card (`01.jpg`); our "Your record 28 days" and "Next visit" tiles are text only; (b) Apple's check-in is one living shape and one slider (`05.jpg`); ours is three controls for one number; (c) the soft colour wash behind the large title on Summary (`01.jpg`) is absent, so Today reads flatter than the real thing.

**2. Where it is weaker than the real app**
- Phone 3, pain control: a grey "?" between minus and plus buttons, plus a track, plus a 0 to 10 digit row. Three ways to set one value, and the hero of the whole app is a grey question mark. Apple Health and Endolog (`refs/endolog/03.jpg`) make this moment the most beautiful screen in the app.
- Phone 4, body figure: a grey mannequin with brown hair, dashed circles and solid blue thigh blobs. Next to Endo-App's region-fill figure (`refs/endo-app/05.jpg`) or Phendo's outline (`refs/phendo/07.jpg`) it looks like a placeholder. This is the single weakest drawing in the row.
- Wren: a glossy 3D pink character on a flat SF system layout. Apple Health has no character at all; here the two styles fight. At 44 px it also loses its face.
- Phone 1: the "See a sample report" row is cut off by the Get started button. Phone 5: the Day by day calendar is cut by the tab bar. Phone 6: "Say this first" sits under the Save PDF bar. Real apps never show a half-covered card in the first screenful.
- Phone 6, Record strength: black filled chips with ticks are heavy and off-system; Apple would use a quiet list with green ticks or a single ring.
- Type: large titles are right (34 bold). Body copy in cards drops to about 13 px grey in several places (chart footnote, "Last 28 days…"), below the brief's 17 px and below Apple's own footnote contrast.

**3. Would it pass on the shelf?** Phones 2, 5 and 7 yes. Phones 3 and 4 would be spotted at once. Overall 7.5.

**4. Five most valuable fixes**
1. Phone 3: replace the "?" stepper with one control. Either Apple's slider with a large numeral and a functional sentence under it ("7 · Hard to concentrate"), or the digit row alone at 44 px targets. Remove the other two.
2. Phone 4: redraw the figure as a clean single-weight outline with filled regions (Endo-App style), neutral skin, no hair colour, and enlarge the pelvis area as an inset. No dashed circles.
3. Phones 1, 5, 6: stop content sliding under fixed bars. End the first screenful on a whole card.
4. Phone 3: give the two bottom tiles Apple's mini chart at the right (28-day pain sparkline; a small calendar mark for the visit).
5. Wren: use a flat one-colour Wren mark on this direction (or drop Wren to the welcome only) so it matches the system look.

---

## 02 · Records you can trust — store-shelf 7/10
Compared with: `refs/nhs-app/01.jpg` to `07.jpg`, `refs/guava/01.jpg`, `04-report-crop.jpg`, `refs/ada/02.jpg`.

**1. Faithful?** Yes, the most faithful copy of its reference in the first eight. NHS App's real signatures are all here: pale grey page, white rows with a bold coloured label and chevron, heavier bottom edge on cards and buttons, a "Help" box top right, underlined text links, solid coloured tab bar, key and value lines. Phone 6 ("Summary for your visit", key/value rows, "Say this first") is the best doctor page so far and would sit comfortably beside `nhs-app/06.jpg` and Guava's visit summary. Green instead of NHS blue is the right call. Missing: NHS status tags (the amber/green chips in `nhs-app/06.jpg`) could carry "Sample", "Saved", "Optional"; Guava's symptom strips over time are named in the band but do not appear.

**2. Where it is weaker**
- It is correct and joyless. The owner asked for "fun, interactive"; this has no moment of delight anywhere. NHS App itself scores 3.17 in the GB store. As a whole-app look it risks "basic" again; as the look of the Doctor side it is right.
- Phone 3: eleven outlined boxes in a 6 + 5 grid with "out of 10" squeezed into the twelfth cell. Looks like a form, and the orphan label is an obvious fudge. Guava's dot row (`guava/01.jpg`) is lighter and one line.
- Phone 4: same weak mannequin as 01, with navy thigh blobs. On this plain layout it stands out even more.
- Wren: glossy 3D pink icon in a dark-green NHS-style header on phones 3 and 5. Wrong register; reads as a different app's icon pasted in.
- Phone 3: "Add to your record" heading is cut by the tab bar. Phone 6: "Record strength" is cut by the action bar. Phone 6 action bar: four bordered buttons in one row, labels touching the borders (Save PDF, Print, Show, Share).
- Phone 1: the photo is a plain rectangle butted against a green rule; the page below it is mostly white space with a lone outlined row. Reads as a web page, not an app's welcome.

**3. Shelf?** It would pass as a real UK health-service app; nobody would stop scrolling for it. 7.

**4. Five fixes**
1. Phone 3: one row of 11 round or square digits (0 to 10) at full width with the anchors under it; delete the "out of 10" cell. Show the chosen number large above with a plain-words meaning.
2. Phone 4: new figure (see 01, fix 2). A plain black outline suits this direction best.
3. Phone 6: make Save PDF full width, and put Print, Show, Share as three text-and-icon links under it. Stop cards hiding under the bar on phones 3 and 6.
4. Header: replace the glossy Wren with a one-colour white line mark, or leave the header text only.
5. Phone 1: let the photograph run to the top edge behind the status bar with a rounded bottom, tighten the gap above the buttons, and add one line of proof ("One page your doctor can read in 30 seconds") so the screen is not half empty.

---

## 04 · Already familiar (Flo) — store-shelf 6.5/10
Compared with: `refs/flo/01.jpg`, `04.jpg`, `07.jpg`, `09.jpg`, `refs/natural-cycles/02.jpg`, `03.jpg`.

**1. Faithful?** Half. Taken well: the arc-shaped hero with a week strip (`flo/01.jpg`), the notification chip from the mascot, tinted insight tiles, the round-day calendar with drop marks, the pill button. Missing the two things that make Flo Flo: (a) the giant confident fact in the hero ("Period / Day 2" in 60 px black). Ours has a white disc with a dash and a grey Save button inside it, which is the opposite of confident; (b) the illustrated round icon tiles of the symptom picker (`flo/04.jpg`). We have plain numbered circles and no drawn icons anywhere, so the screens feel like Flo's wireframe in lilac.

**2. Where it is weaker**
- Colour: everything is lilac on lilac. Flo alternates pink, lilac, cream and sage panels with black type; here text greys on a lilac canvas look washed and several captions ("The worst your pain got…", "Pick a number below") are low contrast.
- Phone 3 bottom: the tab bar sits on top of the "My record · today" tiles and a second heading "Anything else today?" peeks out below it. Three layers collide. This is the messiest screenful in the first eight.
- Phone 3 hero: a Save button inside the circle before a number is chosen is dead weight at the focal point.
- Phone 4: lilac gingerbread figure with dashed ovals. More consistent with the palette than 01's mannequin but still crude, and the dashed targets look unfinished; a tick badge floats over the tummy.
- Phone 5: the day-dot calendar is the best idea here, but the drop marks hang off the circles' corners and collide with the numbers on 19 to 24; the legend wraps untidily ("heavy" alone on a line).
- Phone 6: four stat boxes in one row at about 11 px labels ("days it stopped me" wraps to three lines). "What goes in this report" disappears under the tab bar.
- Phone 7: a card ("What doctors look for") is sliced by the tab bar and footer text shows beneath it.

**3. Shelf?** Next to real Flo it looks like a quieter clone with no illustration budget. 6.5.

**4. Five fixes**
1. Phone 3: put the number itself in the hero disc at 72 px with a word under it; move Save out of the disc to the bottom; fix the bottom stack so nothing sits under the tab bar.
2. Draw a set of 12 round illustrated symptom icons (cramps, bloating, bowel, bladder, fatigue…) in the Flo manner and use them on Today and the check-in. Without them this direction has no reason to exist.
3. Break the lilac: white or cream cards with black type, lilac only for the hero arc, one mint and one peach panel as Flo does.
4. Phone 5: put the bleed mark as a small bar or dot centred under each day, not a drop on the corner; legend on one line.
5. Phone 4: solid filled regions on tap, no dashed outlines at rest; show zone names on first tap.

---

## 05 · Real women, bold type (Clue / Hormona) — store-shelf 8/10
Compared with: `refs/clue/01.jpg` to `05.jpg`, `refs/hormona/01.jpg`, `03.jpg`, `06.jpg`, `refs/moody-month/grid.jpg`.

**1. Faithful?** Yes, and it is the first direction with a point of view. The serif headline with one italic phrase in deep red is Clue's actual signature (`clue/01.jpg` "Know your *next period*"); cream paper, hairline rules, letter-spaced capital labels and black rectangular buttons are Hormona and Moody's. Phone 1 (full-bleed portrait, type over the dark lower third) is the only welcome so far that looks like a real brand. Phones 6 and 7 are handsome: the serif 108 g/L and "Say this first" in italic read like a well-set printed page. Missing: Clue's cycle ring or any single graphic emblem; and Hormona's range-line chart for a result (`hormona/03.jpg`), though the legal line may rule that out.

**2. Where it is weaker**
- Phone 3 is the weak screen. The header photo (hands on a mug) is a 150 px strip with the date over it, then a second photo ("Your record", two women laughing in the street) is jammed under the buttons and cut by the tab bar. Two unrelated stock photos on the main task screen; the second breaks the brief (no photos on task controls) and looks like an advert.
- Phone 3 pain control: a 6 + 5 hairline table with a double-width "10" cell. It is elegant but reads as a spreadsheet, and a dash sits alone at the left of the headline as the empty value. Old-style serif numerals (the 3, 4, 5, 9 drop below the line) hurt legibility on a 0 to 10 scale and on the calendar squares.
- Phone 4: beige gingerbread figure with dashed teal ovals, the same crude drawing as 04. An editorial brand would use a fine line drawing.
- Phone 1: the Wren icon (glossy 3D, pink) beside small caps "ZEEBA HEALTH" on a moody photograph is the one false note; the headline also sits across the top of her hair bun on the right.
- Phone 5: drop marks hang off the corners of the squares and overlap numbers on 19 to 24, as in 04. Only one chart is visible in the first screenful where the brief asks for four.
- Tab bar: flat cream strip with spaced capitals and a red top tick. Fine, but the content behind it is not masked cleanly on phones 3 and 5 (a card edge shows through).

**3. Shelf?** Phones 1, 2, 6, 7 would pass between Clue and Hormona. Phone 3 would not. 8.

**4. Five fixes**
1. Phone 3: remove the "Your record" photo card entirely; replace with two typographic tiles (28 days · Next visit today). Give the header photo real height (about 220 px) or drop it for a cream header with the serif date.
2. Use lining, tabular figures everywhere a number is data (scale, calendar, stats, results). Keep old-style figures for nothing.
3. Phone 3: show the chosen number as a very large serif numeral (96 px) with a one-line meaning in italic; make the 0 to 10 row a single line of 11 cells.
4. Phone 4: redraw the figure as a thin ink line drawing on cream with solid deep-red or teal fills when chosen.
5. Phone 1: swap Wren's glossy icon for a one-colour mark (cream on the photo), and shift the headline or the crop so no words cross her head.

---

## 07 · Wren guides you (Finch / Duolingo) — store-shelf 7/10
Compared with: `refs/finch/01.jpg` to `08.jpg`, `refs/duolingo/grid.jpg`, `refs/noom/grid.jpg`, `refs/headspace/grid.jpg`.

**1. Faithful?** To Duolingo's mechanics, yes: close X, fat progress bar, character with a speech bubble asking the question, big answer cards with a thick bottom edge, button pinned low (`duolingo/grid.jpg` screens 2 and 4). The forward-only path "7, 14, 21, 28 … 35" with "This number only goes up" is a good, honest take on Noom's course path and Finch's progress without a streak. The plain, Wren-free doctor side is the right decision. What is missing is the thing that makes Finch 4.93 and Duolingo loved: **the character has a world and many poses.** Finch's bird stands in a scene, hugs, waters a plant, cheers (`finch/01.jpg`, `06.jpg`, `07.jpg`). Here Wren is the same small round icon on every phone, never reacting. So we have Duolingo's chrome without its charm. A companion-led direction with a static avatar is a contradiction.

**2. Where it is weaker**
- Colour and energy: Finch is sky blue and grass green; Duolingo is white with saturated green. Ours is cream on cream with beige shadows. It reads sleepy, not fun.
- Phone 3: the 0 to 10 keys are chunky and good, but the big dash and "Tap the worst it got…" sit awkwardly side by side; the path card is cut by the tab bar (node 35 half hidden).
- Phone 4: the worst body figure of the set: tan gingerbread outline with white dashed blobs and two solid blue thigh ovals, plus a cramped two-column tick list that runs under the Save button ("Legs" and "Chest or shoulder" sliced).
- Phone 5: the dotted empty days (small dashed circles) look like loading spinners; drop marks are detached below the row.
- Phone 6: "Save PDF" label is squeezed against the button edges; section list is cut by the tab bar mid-toggle.
- Phone 7: the date wraps to two lines ("3 September / 2026") in both cards. A real app would never ship that.
- Phone 1: the cream panel's curved top cuts across the sitter's knees and Wren's bubble covers her lap; the photo is the same Pexels image as 04.

**3. Shelf?** Looks like a competent indie app using Duolingo's kit. Next to real Finch it has a tenth of the personality. 7.

**4. Five fixes**
1. Give Wren at least four full-body poses and use them large: waving on welcome (120 px+), listening on questions, a quiet "noted" pose after a save, resting on a bad day. If poses cannot be drawn to Finch's standard, this direction should not go to the owner.
2. Phone 4: replace the figure (shared fix) and make the list one column, or chips, ending above the button.
3. Phone 7: keep label and value on one line (shorten to "3 Sep 2026" or stack label above value).
4. Lift the palette: white cards on the cream, a clearer secondary colour (the green or indigo) used for the progress bar and path, so it feels lively.
5. Phones 3, 5, 6: finish the first screenful on a whole card; fix the Save PDF padding.

---

## 08 · Gentle and tidy (Luna Luna / Japanese clinic notebook) — store-shelf 8/10
Compared with: `refs/lunaluna/sheet-1.jpg` (home with three facts, big-cell calendar with moons), `refs/utokyo-endo-clinic/01.jpg` (the real paper month grid a Tokyo endometriosis clinic asks patients to bring).

**1. Faithful?** Yes, and it brings the one genuinely new idea in the first eight. Phone 6's "September 2026, day by day" grid (rows: Bleeding, Tummy pain, Stopped me, Painkillers; columns: days 1 to 30; + and ++ for bleeding, the pain digit in a filled cell, ticks) is a faithful, cleaner redraw of the University of Tokyo clinic sheet. That is a format a real endometriosis clinic already asks for, which is the strongest possible answer to "made up". The calendar-first Today (phone 3) with today's cell opening into the check-in below is true to Luna Luna's calendar habit, and crescent moons for period days are taken straight from `lunaluna/03.jpg`. The navy-on-white tidy type is right. Missing from Luna Luna: its home leads with three big facts side by side before the calendar; ours has them only as trust tiles on welcome. The pale-pink wash of the reference is reduced to a faint tint, which is fine for the UK.

**2. Where it is weaker**
- Density is at the limit for the brief's "least confident user". Phone 3 puts a month calendar, a 0 to 10 pad, a five-step bleeding picker, Save and a link in one screenful, with 12 px digits in the calendar. Luna Luna's real cells are roughly twice as large.
- Phone 3: the pain pad's twelfth key says "worst pain" as if it were a button; the "— of 10" read-out floats small at the right of the title. The moon marks beside dates 18 to 23 are tiny and collide with the numerals.
- Phone 4: tan mannequin with teal thigh ovals and dashed blobs; same shared weakness. Chips are good ("Nowhere in particular" is a thoughtful option).
- Phone 6: the grid's row labels are 10 px bold and "Painkillers" touches the first column; the hatched "future" cells and grey Painkillers row look like rendering errors without a key. The action bar covers the bottom of the grid.
- Phone 1: the white sheet rises over the photo and Wren's icon is clipped onto its corner at an odd position; three trust tiles + two buttons + a link make the lower half busy. Photo is good but the status bar sits on a busy wall.
- Phone 7: left navy bars on cards plus a capital date line plus SAMPLE tag: three kinds of emphasis on one card header.

**3. Shelf?** It reads as a real, tidy, slightly dense health app, and phone 6 is better than most real doctor exports. 8.

**4. Five fixes**
1. Phone 6: make the month grid the hero. 12 px regular row labels with 8 px left padding, a one-line key directly above ("+ lighter, ++ heavy · number = worst pain · ✓ stopped me"), remove hatching, and keep the action bar from covering it.
2. Phone 3: calendar cells at least 44 px tall with 15 px numerals; move bleeding to a second step so the first screenful is calendar + pain only.
3. Phone 3: remove the "worst pain" pseudo-key; show the chosen number large (48 px) at the left of the card title.
4. Phone 4: new figure (shared fix).
5. Phone 1: seat Wren fully inside the sheet (or on the photo), and cut the trust tiles to one line of text.

---

## 10 · Calm and premium (Oura / Visible) — store-shelf 7.5/10
Compared with: `refs/oura/grid.jpg`, `refs/visible/01.jpg` to `08.jpg`, `07-report-crop.jpg`, `refs/whoop/grid.jpg`, `refs/zoe/grid.jpg`.

**1. Faithful?** In palette and restraint, yes: warm off-white, one deep ink, serif headline over a light grotesque, thin arc gauge, floating pill tab bar with a dark selected pill. Phone 5's dot calendar in ink with terracotta diamonds is the most refined chart in the first eight, and phone 7 (thin 108 g/L, quiet rules) is the best blood-test screen. But two signatures are missed. (a) Oura's hero is a landscape with the number in a luminous arc; ours puts a dark gradient and three statistics across a stock portrait's shoulders and chin (phone 3). That is neither Oura nor good photo handling. (b) Visible's defining asset is the severity strip chart and treatments timeline of its PDF (`visible/07-report-crop.jpg`), named in the band and absent from phones 5 and 6. The doctor page is boxes of text.

**2. Where it is weaker**
- Phone 3: the worst collision in the set. Tab bar over the "Your record / Next appointment" tiles, their text cut mid-line ("Today · your report is"), and "Add to your record" poking out below the bar. Also three inputs for one number again (minus, plus, arc, digit row), with the arc showing only a dash.
- Phone 3 photo: a woman's face with "28 days on your record / 10 symptom days" set over her; the brief says keep text off faces and no photos on task screens.
- Phone 4: the figure is a thin grey outline, the most elegant of the set, but far too small (about 150 px tall) with tiny dashed ovals: targets well under 44 px. The chip list then runs under the Next button.
- Phone 6: action row of four equal boxes with icons above 11 px labels; toggles list cut by the tab bar with broken text visible ("What I'd like from today" sliced).
- Phone 5: second card hidden behind the tab bar with letter fragments showing.
- Phone 2: the selected radio is a thick raspberry ring, heavier than anything else on a deliberately thin screen; "Yes, a doctor has / Not yet, I'm waiting" are truncated labels.
- Contrast: several captions are light grey on off-white at about 12 px.

**3. Shelf?** Phones 5 and 7 are premium. Phone 3, the screen she sees every day, would not pass. 7.5, with 8.5 within reach.

**4. Five fixes**
1. Phone 3: remove the portrait. Use a quiet still-life or sky as a short band with no text on it, or no photo; put the three totals in a plain row below. Then one input only: the arc with the numeral inside and the digit row beneath.
2. Phones 3, 5, 6: add bottom padding so the floating tab bar never covers text.
3. Phone 6: add Visible's strips: four thin rows over the 28 days (pain level, bleeding, stopped me, painkillers) under the summary. It is the reference's best idea and suits this style exactly.
4. Phone 4: figure at twice the size, front and back side by side filling the card; filled ink regions on tap.
5. Phone 2: finish the labels ("Yes, a doctor has told me"), thin the selected ring to 2 px with a filled dot.

---

## 11 · Soft and reassuring (Headspace / Daylio / Juno) — store-shelf 7.5/10
Compared with: `refs/headspace/grid.jpg`, `refs/calm/grid.jpg`, `refs/daylio/02.jpg`, `06.jpg`, `refs/juno/02.jpg`, `03.jpg`.

**1. Faithful?** Partly. The curved colour horizon behind the header (sage on phone 2, yellow on 4, lilac on 5) is Headspace's real device, and the fat pill buttons, heavy rounded headings and soft highlighted tab are right. Phone 1 is the best welcome for the brief's privacy rule: a faceless still-life (hands, tea, blanket) with a clean curved sheet and Wren seated on the join. It is also the screen where glossy Wren fits best. Missing: Headspace's colour courage. Its screens are orange and yellow edge to edge; ours are cream with a pale tint on top, so it reads as "beige with a curve". Daylio's signature (five faces, one tap, `daylio/02.jpg`) is named but not used: the check-in is the same 6 + 5 number pad as every other direction. Juno's type-a-sentence logging is not used either. So the direction "for the worst pain day" has no easier input than the others.

**2. Where it is weaker**
- Phone 3: an apple-and-mug photo strip as the header with the date in a white pill: decoration, and the brief bars photos from task screens. The pad's twelfth cell holds the four-line caption "10 is the worst pain" squeezed into a circle's space.
- Phone 4: peach mannequin with white ovals outlined in dark; the tiny targets on the tummy are about 12 px. Long single-column chip list runs off the bottom and under nothing (no pinned button visible in the row render), so the screen has no clear end.
- Phone 2: "Yes, a doctor has" wraps to two lines inside its pill beside "Not yet, I'm waiting"; the selected answer's ring is very thick.
- Phone 6: same four-box action row with 11 px labels as direction 10 (shared code); "In one line · Specialist clinic, 24 September 2026" wraps mid-date.
- Phone 7: the page ends mid-card with no Add a result button in view, unlike every other direction.
- Phone 5: squares for pain days with diamonds beneath: clear, but the purple squares on cream with a lilac header look like a third palette; this direction uses peach, sage, yellow, lilac, aubergine, raspberry, green and teal. Too many.

**3. Shelf?** Pleasant and kind; phone 1 is strong. It would pass as a gentle wellness app, less so as evidence. 7.5.

**4. Five fixes**
1. Give this direction a truly easier check-in, since that is its reason to exist: five large labelled steps (None, Mild, Moderate, Severe, Worst) that map to 0, 3, 5, 8, 10 with "choose an exact number" beneath, or one large slider. One tap, thumb-sized.
2. Commit to colour as Headspace does: full peach field on Today and the check-in, white cards on it; cut the palette to peach, aubergine, raspberry and one green.
3. Phone 3: remove the photo strip; let the curved peach header carry "Hello, Sam" and Wren at 72 px.
4. Phone 4: new figure (shared fix) at full card width, and pin Next / Skip at the bottom.
5. Phones 2, 6, 7: fix the wrapped pill label, make Save PDF one wide button with three small actions, and pin Add a result.

---

## 12 · The body tells it (Migraine Buddy / Manage My Pain / Endo-App) — store-shelf 8/10
Compared with: `refs/migraine-buddy/01.jpg`, `03.jpg`, `05.jpg`, `refs/manage-my-pain/01.jpg`, `06-report-crop.jpg`, `refs/endo-app/05.jpg`, `refs/phendo/05.jpg`, `07.jpg`, `refs/utokyo-endo-clinic/01.jpg`.

**1. Faithful?** Yes, and it answers a gap I recorded in the research: no app in 46 has a pelvis-level map. Phone 4's close-up (Upper tummy, Right / Middle / Left, Bladder, "Vagina or deep inside", with a small locator figure and the 0 to 10 strip for the chosen place) is better than Migraine Buddy's head map for this user and better than Endo-App's whole-body regions. Phone 5 "Where it hurts" (figure with day counts on the regions beside a table "Lower tummy 10 days, Thighs or legs 4 days") is Endo-App's pain-map-over-time done with digits, and phone 6 puts the same figure plus the Tokyo-style month grid on the doctor page. That is one idea carried through all three tabs, which no other direction manages. Navy on warm sand is Migraine Buddy's seriousness without its darkness. Missing: Migraine Buddy's headline count on the report ("12 days · June") as one big number; ours leads with a sentence.

**2. Where it is weaker**
- The figure drawing is still not good enough for a direction where "the body map is the whole app". Phone 3's two full figures are thin, small (about 230 px) and covered in dashed ovals; the phone 5 and 6 figures are tiny (about 150 px) with 9 px digits in the regions. The close-up on phone 4 is the only place the drawing has quality (single-phone render `shots/12-body-map-p4.png`; the row render shows an older state with "Middle" overprinting "Left").
- Phone 3 asks "Where did it hurt today?" before "How bad?", then shows a full-body map that needs a second, closer screen to be usable. Two maps for one answer; and the pain number, the key datum, is pushed below the fold line of attention.
- Phone 1: weakest welcome of the nine. A rounded-corner photo card with a small white inset ("Show where. Show how often.") overlapping it, Wren's icon overlapping the corner, then a lot of blank sand at the bottom. Looks like a web card.
- Phone 6: the month grid is cut by the tab bar after four rows; row labels are 10 px bold; "×" is used for "Stopped me" where a tick reads better. The four-box action row again.
- Phone 5: table text wraps into four lines per row ("Lower back (July)") beside the figures; the Day by day card is cut at its header.
- Tab bar: flat with a top rule, plain; fine but the least finished of the set.

**3. Shelf?** The concept is the most distinctive and most defensible; the drawing and the welcome hold it back. 8, with 9 possible.

**4. Five fixes**
1. Commission one proper figure: clean, consistent line weight, neutral, front and back, with regions as filled shapes (not ovals). Use it at 300 px+ on phones 3 and 5. This fix lifts 01, 02, 04, 05, 07, 08, 10 and 11 too: every direction is dragged down by its mannequin.
2. Phone 3: make the pelvis close-up the first thing on Today (most pain for this user is there), with "Elsewhere" opening the full body; put the 0 to 10 strip directly under it.
3. Phone 1: full-bleed photograph to the top edge, type on the lower third, no inset card; fill the screen.
4. Phone 6: lead with "10 days with pain in the last 28" as one large figure, then map + table, then the month grid fully visible above the action bar.
5. Phone 5: put the two figures above and the table full-width below, one line per row.

---

## 03 · Report first (Balance / Health & Her) — store-shelf 8.5/10
Compared with: `refs/balance/01.jpg` to `09.jpg`, `06-report-crop.jpg`, `refs/health-and-her/03.jpg`, `05.jpg`, `refs/peppy/`.

**1. Faithful?** Yes. This is the best-judged use of a reference in the set, and Balance is the right reference (4.75 from 27,540 UK ratings, loved for its GP report). Taken correctly: dark teal header band with a serif title, warm off-white page, the report as a paper sheet with a mint header block, small-caps labels in two columns, pill Save with outlined secondaries. Phone 6 is the best doctor page of all twelve: "Zeeba Health · 24 September 2026 / Sam / Recorded by the patient. Not a clinical record." is exactly the honest source line Visible and Guava use, and the sheet reads like `balance/06-report-crop.jpg` with better hierarchy. Phone 3 makes the report the hero of Today ("28 days on record · 18 notes · 5 of 7 parts filled") so every check-in visibly builds the page: a real idea, true to the product's purpose. The pain control as rising bars 0 to 10 is the first input in the set that looks designed. Phone 5's dot-column chart echoes Balance's dot grid. Missing from Balance: its one-item-per-screen questionnaire with four full-width answers, and the small hand-drawn illustration that warms its screens; ours has no illustration, and Wren (glossy pink) clashes with the teal serif world.

**2. Where it is weaker**
- Phone 4: the old mannequin with purple thigh blobs on a mint panel. Swap for `shared/body-figure-v2.svg.html`.
- Phone 3: empty state of the bars is eleven grey blocks with no number shown; "Tap a bar" in purple at the top right is easy to miss. "Good day, nothing to add" wraps to two lines in its pill beside a grey Save.
- Phone 1: strong photograph, but the top 60 px is a black band and the face is cropped at the hair; three buttons in two rows at the bottom is one too many.
- Phone 5: "Days it stopped you" row of circles with crosses reads as errors or deletions; pale pink panel suggests alarm. Only two charts in view.
- Phone 7: two-column label/value grid breaks labels over two lines ("LAB'S RANGE, AS I COPIED IT", "ON THE PILL AT THE TIME"); the result number (108 g/L) is smaller than on any other direction.
- Phone 2: italic "Why we ask" at the bottom is fine but long; "Yes, a doctor has told me" wraps.
- Capital-letter tab labels at 10 px are thin.

**3. Shelf?** Yes: between Balance and Clue this would pass, and phone 6 would beat both. 8.5, the top mark.

**4. Five fixes**
1. Phone 4: use the v2 figure, line colour teal, zones mint, chosen plum.
2. Phone 3: show a large numeral above the bars once tapped with a plain-words meaning; make "Good day, nothing to add" a full-width text link under Save.
3. Phone 7: single-column rows (label left, value right) as on the other directions; result number at 34 px serif.
4. Phone 5: replace the crossed circles with filled squares or ticks on a neutral panel; add a third small chart (where it hurt, by days).
5. Wren: a one-colour line version in teal or cream for this direction; and crop phone 1 so the photo runs under the status bar.

---

## 06 · Friendly data (Bearable / Daylio / Symptom Tracker) — store-shelf 7.5/10
Compared with: `refs/bearable/01.jpg` to `10.jpg`, `refs/daylio/02.jpg`, `06.jpg`, `refs/symptom-tracker-cziko/grid.jpg`, `refs/wave/grid.jpg`.

**1. Faithful?** Largely. Bearable's signatures are present: blue-violet gradient header carrying a strip of day tiles with that day's number (`bearable/02.jpg`), white category rows with a round coloured icon, title and grey detail and a "+" (`02.jpg`, `05.jpg`), raised number keys, teal action button. Phone 5's stacked bar "18 / 3 / 7" with four count tiles under it is Bearable's severity count (`08.jpg`) done cleanly and legally (counts of days, no judgement). This is the only direction where the mascot at large size on welcome looks at home, as Bearable's bear does on its first screenshot. Missing: Bearable's "what you also tend to have" association bars, and Daylio's year-in-pixels, both named in the band but not shown.

**2. Where it is weaker**
- Colour count: blue, violet, teal, red, purple, green text, navy doctor header. Bearable gets away with it through consistent icon colours; here teal buttons on a blue app with green links ("Good day, nothing to add") and a purple chip look unplanned.
- Phone 3: number keys change colour (black 0 to 3, blue 4 to 6, navy 7 to 10) before anything is chosen, which reads as severity colour-coding of an unanswered question; the row "What was it like?" is cut by the tab bar.
- Phone 4: thin lilac mannequin with outlined ovals; the chip list is cut mid-word behind the Next button.
- Phone 1: photograph in a rounded frame with a glowing border and Wren overlapping its corner on solid blue. It looks like a 2019 onboarding card; the woman's portrait is good but boxed in.
- Phone 6: four stat tiles at 11 px; the "What I'd like from today" row is greyed and cut by the tab bar.
- Phone 7: fine, the standard card; a ghost card shows under the tab bar.
- Type is all one weight of heavy rounded sans; little hierarchy between card titles and page titles.

**3. Shelf?** It would pass beside Bearable and Symptom Tracker as one of that family. 7.5.

**4. Five fixes**
1. Cut the palette: blue header, white cards, one action colour (teal), one data ramp (blue). Remove purple and green text.
2. Phone 3: neutral keys until one is chosen, then the ramp colour on the chosen key only; end the screen on a whole row.
3. Phone 4: v2 figure in blue; chips end above the button.
4. Phone 1: photograph full-bleed in the top 60% with the blue rising as a curve, Wren large on the join.
5. Phone 5: add the Daylio-style year (or 3-month) grid of day squares as the second card; it is this reference's best-loved chart.

---

## 09 · Warm companion (Nuanyue / Meiyou / Dayima; consultation card) — store-shelf 7.5/10
Compared with: the band's Asian references were judged by the Asia agent; I compared structure against what I have seen (Flo `refs/flo/01.jpg`, Finch, Juno `refs/juno/03.jpg`, Endo-App) and did not open the Chinese reference files in this pass.

**1. Faithful?** I cannot vouch for fidelity to Nuanyue or Meiyou without opening them; on its own terms it has two real ideas. (a) Phone 6: "Prepare for my visit" as four steps (Main problem, History, Tests and letters, Check and share) ending on a bordered consultation card "In one line · in my words · 30 seconds". That is the closest thing in the set to the gap I recorded (nobody helps with the appointment itself beyond a PDF). (b) Phone 2: four large pastel answer cards in a 2 x 2 grid, a genuinely different and friendly question screen. Phone 3's Wren line "One number is plenty. It's OK to rest today." is the best piece of mascot copy in the twelve and reacts to nothing she entered, which respects the rule.

**2. Where it is weaker**
- Phone 3: a ring that says "tap + or a bar", minus and plus buttons, and a bar row: three inputs again, with the instruction printed inside the hero ring in 11 px. The header photo (hands and mug) has "Hello, Sam" in dark text over a busy image with weak contrast. Three tiles are cut by the tab bar.
- Phone 4: the largest mannequin in the set, peach with dashed white blobs and purple thighs, shoulders like a coat hanger. Most in need of the v2 figure.
- Phone 1: two women with faces, mother-and-daughter stock; pleasant, but the white sheet cuts them at the waist and Wren covers the join; three green trust chips wrap onto two lines.
- Phone 2: the pastel cards put the label at the bottom-left and the radio at the top-right with empty space between; "Endometriosis" and "Both" look stranded.
- Phone 5: the day strip breaks into two unequal rows with date labels floating above ("28 Aug", "1 Sep", "4 Sep"), which looks like a layout accident; drops beneath are detached.
- Phone 6: "Save PDF" touches its pill edges; Record strength is drawn as seven tiny battery-like ticks; section list cut by the tab bar.
- Phone 7: the densest and most useful blood-test card (result at the right of the title, range and date on two lines, photo of the slip), but text is tight at about 13 px.

**3. Shelf?** Friendly and credible as a mass-market women's app. 7.5.

**4. Five fixes**
1. Phone 4: v2 figure.
2. Phone 3: one input (the bars with the numeral in the ring), plain cream header without the photograph, no cut tiles.
3. Phone 5: a proper 7-column, 4-row calendar of squares with weekday headings.
4. Phone 6: make the four-step header the page's organising idea (each step a section she can open), enlarge Record strength to a readable 7-segment bar, fix Save PDF padding.
5. Phone 2: centre label and tick within each pastel card, or add a small drawn icon per card to use the space.

---

# Round 2: second look at re-rendered files (renders timed 21:16 to 21:19)

Looked at reduced whole-row images (`shots/judge/NN-name-r2.jpg`), so fine print was not re-checked.

**BROKEN, needs a re-render before anyone sees it: 04 and 05.** In both, phone 4 shows a Front / Back switch and then the usage note from `shared/body-figure-v2.svg.html` printed as plain text where the figure should be, and phones 5, 6 and 7 are missing from the row. The shared file was pasted in whole (its HTML comment is being shown as text, and something in it stops the rest of the page). Paste only the `<style>` block and the `<figure>` blocks, not the comment, `<body>` tag or script. No round 2 mark until fixed. From the three phones that do render: 05's Today is better (one bed-linen photo band, typographic "28 days / Today" tiles, no second photo); 04's Today hero now says "How's your body today? Tap a number below" instead of an empty dash, but the welcome photo now has Wren's speech card across the sitter's chest.

**01 · Apple Health native: 7.5 → 8.** Fixed: one control (a slider with "Slide or tap your number" and the digit row) replaces the "?" stepper; "Your record" has a mini bar chart; Evidence shows two extra tiles (Stopped you 7 of 28, Lower tummy 10 of 10 days) so three charts are in view; doctor action bar is one wide Save PDF plus three small actions. Still open: old mannequin on phone 4; "Day by day" on phone 5 and a row on phone 6 are still cut by the bars; the empty slider shows no number at all (show a large "–" or the numeral above the thumb).

**02 · Records you can trust: 7 → 7.5.** Fixed: single row of 11 number cells; Save PDF full width with Print / Show on my phone / Share as links; Wren removed from the header for a plain document mark; "Recorded by the patient. Not a clinical record." added; figure simplified to a plain outline with navy fills (better, still the old shape). New problem: Evidence "It stopped you on 7 of 28 days" uses black boxes with white crosses, which read as errors. Welcome is unchanged and still the weakest screen.

**07 · Wren guides you: 7 → 7.5.** Fixed: Wren is now large (about 90 px) on welcome, question, Today and the check-in, which finally makes it companion-led; path card fits; list on phone 4 no longer runs under the button. Still open: it is one pose everywhere; the old tan mannequin; dates on phone 7 still wrap ("3 September / 2026").

**08 · Gentle and tidy: 8 → 8.** Small gains: the month grid now has its key above it and a plain footnote; Evidence repeats the calendar cleanly. Today is unchanged in density and the figure is the old one. No change in mark.

**10 · Calm and premium: 7.5 → 8.5.** The biggest improvement. Today now has a still-life photograph with no text on it, and the pain control is one object: the numbers 0 to 10 set around an arc with the chosen value in the middle. That is the first pain control in the set I would call designed, and it is true to Oura and Visible. Totals moved to a plain three-figure row. Save PDF is one wide button; a "last 28 days at a glance" block has been added to the doctor page. Still open: on phone 3 the greeting line is half hidden behind the card's top edge; the figure on phone 4 is larger but still dashed ovals (use v2); the second card on phone 5 is still cut by the tab bar.

Not re-rendered since round 1 (no second look): 03, 06, 09, 11, 12.

---

# Round 3: final marks and at most three remaining fixes each

**13 · Zeeba flagship: 9.** Compared with `refs/apple-health/01.jpg` to `05.jpg`, `refs/flo/01.jpg`, `04.jpg`, `09.jpg`, `refs/visible/03.jpg`, `07-report-crop.jpg`. Faithful to Apple Health where it matters: soft colour wash behind the large title, grouped white cards, sentence above the chart, two-up tiles, glass tab bar; and to Visible in the doctor page's "Recorded by the patient. Not a clinical record." The doctor page (identity block, numbered sections, three counts, the Tokyo-style day grid, one black Save PDF with three plain actions) is the best screen produced in this whole exercise. Row 2 is what no other direction has: consent with two separate empty boxes; a saved screen that thanks her for recording and never reacts to the number; a three-tap bad-day entry; a no-guilt return after six days ("Good to see you, Sam. Pick up from today."); an error that says what happened, where the entry is and what to do; a help page with fixed numbers; a reading page that says it has not looked at her record. Where it is still weaker than Apple or Flo: the welcome (dark panel under a hands-and-notebook photo with glossy Wren straddling the join; competent, not memorable); "Tap your number" in indigo is the visual centre of Today before she taps; and it has no illustration of its own. Fixes: (1) phone 5 "Where it hurts" tile: text wraps to five short lines beside the inset ("10 of / 10 / symptom / days, / lower tummy"); set "10 of 10 days" on one line with the picture under it; (2) "Stopped you" boxes with white crosses on black read as errors; use filled squares; (3) doctor page opens with "1 · What I'd like from today: Not added yet", an empty item at the top of the page a GP reads first; hide it until filled or move it below the one-line summary.

**03 · Report first: 9.** Full-size check: phone 4 with the shared figure (plum on mint, pelvis close-up beside the small whole body) is now as good as phone 6; the sheet on phone 6 reads cleanly at full size ("Sam's own record · recorded by the patient · not a clinical record", "Page 1 of 3"). Fixes: (1) Today still has two inputs (bars plus minus/plus with "Tap + or a bar") and shows no numeral until tapped; keep the bars, drop the stepper, show the number large; (2) Evidence "Days it stopped you": black crossed squares; (3) Wren is still the glossy pink icon in a teal serif world.

**10 · Calm and premium: 8.5.** Full-size: Today is clean (still-life band, greeting visible, arc, three totals). Fixes: (1) phone 4: a dark chip is half hidden behind the Next button; (2) phone 6: the page leads with "1 · What I'd like from today: Not added yet" and the "glance" card is cut by the tab bar; (3) "Tap a number" and the dash inside the arc are faint; give the empty state more presence.

**12 · The body tells it: 8.5.** Full-size: the doctor page now leads with a large "10 days with pain in the last 28", then the figures with day counts and a table: strong. Fixes: (1) Today's close-up is small with 10 px labels and white regions on sand that are hard to see at rest; give it the card's full width and a tinted rest colour; (2) phone 4 "Anywhere else?": the number strip is cut by the Next button, and whole-body rest zones are near-white on cream; (3) welcome is still the weakest of the leading group.

**08 · Gentle and tidy: 8.5.** Today now asks the question first with the month beneath, which fixes the density complaint; phone 4 has the close-up and tidy chips; the month grid is fully visible with its key. Fixes: (1) the pain keys are a 6 + 5 pad with a double-width 10; (2) moons beside dates 18 to 23 still collide with the numerals; (3) the "Stopped me*" asterisk needs its footnote nearer.

**05 · Real women, bold type: 8.5.** Repaired. Lining figures now; Today has one photograph band and typographic tiles; phone 4 uses the shared figure in teal; phone 6 is handsome at full size. Fixes: (1) the pain control is still a ruled table, the plainest in the top six; (2) phone 6 "Say this first" fades under the tab bar mid-sentence; (3) the welcome photo is now a different stand-in (hands writing) and has lost the portrait's force: this direction lives or dies on the photograph.

**01 · Apple Health native: 8.** Fixes: (1) the slider shows no numeral, only "Slide, or tap + or –"; (2) a stock photo thumbnail of two women has appeared on Today's "Your record" card: remove (faces on a task screen); (3) tiles still slide under the tab bar on phones 3, 5 and 6. The flagship supersedes this direction.

**11 · Soft and reassuring: 8.** Much improved: a full peach field, the question in large type, 44 px round keys, chips in two tidy columns, wide Save PDF. It now does what it says. Fixes: (1) the twelfth key says "Tap a number"; (2) rest zones on the whole-body figure are white on cream and nearly invisible; (3) the last chip is cut at the bottom of phone 4.

**07 · Wren guides you: 8.** Wren now stands in a small sky-and-grass scene behind each question and is large on welcome; pain and period chart added; chips fit. Fixes: (1) still one pose; (2) Evidence "Days it stopped you" crossed boxes; (3) dates on phone 7 still take two lines.

**06 · Friendly data: 8.** Cleaner: neutral keys, shared figure, day grid added to Evidence, photograph full-bleed on welcome with Wren large. Fixes: (1) teal buttons on a blue app still look like two brands; (2) welcome headline sits on the sitter's clothing with thin contrast; (3) doctor page tiles at 11 px.

**02 · Records you can trust: 8.** Shared figure in navy; "Recorded by the patient" line; wide Save PDF. Fixes: (1) number cells in two ruled rows; (2) crossed black boxes on Evidence; (3) welcome still reads as a web page.

**09 · Warm companion: 8.** Faithfulness, now checked against `refs/nuanyue/sheet-1.jpg` and `refs/meiyou/01.jpg`, `03.jpg`, `08.jpg`: partly. Taken: Nuanyue's mascot speaking in a card under the day's main control, and the warm pastel canvas; Meiyou's large pastel choice cards and one-question-per-row logging. Not taken: what actually defines those apps on the shelf, which is glossy 3D illustration everywhere, a large ring as the hero of home (ours is a small ring in the corner of the card), and Meiyou's cycle bars with the day count printed on the bar (our Evidence uses a calendar and columns instead). That restraint is right for a UK evidence app, but it means 09 is "inspired by", not "modelled on". Now has a proper 7-column calendar and the shared figure. Fixes: (1) the pain bars are two rows of grey-lilac blocks with no number shown; (2) calendar cells put the date and the pain digit in one small square, cramped on 19 to 24; (3) Save PDF still tight in its pill.

**04 · Already familiar: 7.5.** Repaired, cream page instead of lilac-on-lilac, and four illustrated symptom icons have appeared on Today, which is the Flo signature it lacked. Fixes: (1) Wren's speech card lies across the sitter's chest on welcome; (2) the hero disc still holds a question, not a confident fact or number; (3) "Days it stopped you" row of circles is cut by the tab bar.
