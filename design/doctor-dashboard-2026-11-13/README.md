# "For my doctor" dashboard exploration — 12–13 Nov 2026

Status: **not approved, nothing built into the app.** The owner ended the session unhappy with the work. Start the
next session by asking what they want, not by continuing this.

Canvas with everything: https://claude.ai/artifact/XicbCJLAzeZXthJWNvMsK5 (private; press Shift+1 to fit).
Source of every board is in `canvas-project/` (`canvas.json` is the index). `frag/` holds the shared base and the
small assembler used for the UX prototypes (`python3 frag/build.py 05 06 …`).

## What is on the canvas (top to bottom)

| Round | Boards | Owner's reaction |
|---|---|---|
| 6 · what she gets out of it | `W1` — doctor's questions answered from her notes, what she was told before, "say this first", questions to ask | Not reviewed; session ended |
| 5 · works like Apple Health | `H1` — Summary of pinned cards, tap opens a detail page with W/M/3M, tappable chart, Highlights, About, Show All Data | "It's better, but I expect better" |
| 4 · twenty ways to navigate | `U01`–`U20` interactive prototypes | "I don't like this UX and UI combo"; asked for Apple Health's behaviour |
| 3 · your mix | `E1` — C's page + B's photo header + A's rings | Asked for rings below the face and no repeated "10 days" (both done) |
| 2 · favourites combined | `C1`–`C4` | Liked: B's photo header with numbers and serif type on the image; A's rings on the image; "everything about C" |
| 1 · twenty themes | `Main`, `T02`–`T20`, each modelled on a real product | Liked 1 Apple Health, 2 Apple Fitness rings, 3 Oura, 4 WHOOP, 5 Flo, 13 Strava |

Earlier rounds that were deleted from the canvas after being rejected: 20 text-and-chart variations (twice), 5
Geckoboard-style dark dashboards (0/100), 2 photo-led pages in the app's own style ("basic").

## What the owner has said they want

- Bright mode. Fun, interactive, understandable for non-technical women.
- Do not reinvent the wheel: research what leading apps do and adapt it; name the source; offer many options.
- Real photographs rather than icons or coloured dots (chose Unsplash, free licence).
- Apple Health's way of navigating.
- The last open question, unanswered: **what does the user get out of this feature for herself?**

## Data used

All numbers and quotes come from the app's own sample record, `lib/preview/seed.ts` (Sam). Last 28 days (28 Aug –
24 Sep 2026): 10 symptom days (5 in the 28 days before), 7 at 7/10 or worse, average 7.5 (6.2 before), worst 9,
7 days it stopped her, 6 bleeding days (18–23 Sep), lower tummy 10, legs 4. By month: Jul 4 days avg 5.0, Aug 4
days avg 6.5, Sep 10 days avg 7.5. 18 notes since 26 Jun.

The seed also holds things no dashboard used until round 6: what each doctor told her (2015 "Maybe it could be in
your mind"), what she tried and whether it helped, "about 12 years", heavy-flow days, bowel and urine pain notes.

## Research gathered (reports are in the session transcript; key points)

- **Dismissal** (Endometriosis UK 2024, n=4,371): 78% told they were making a fuss or similar; 63% sent away with
  over-the-counter painkillers; 74% had 5+ GP appointments, 47% had 10+; 8 years 10 months to diagnosis. Full
  report texts: `euk2024.txt`, `appg2020.txt`.
- **What clinicians ask** (NICE NG73/NG88, RCOG GTG 41): onset and pattern, relation to periods, impact and time
  off work, bowel/urinary/sex pain, heaviness of bleeding, treatments tried and whether they helped. NICE wording
  was read from snippets only (site blocked).
- **Diaries**: no firm evidence they shorten diagnosis; harm reported when clinicians ignore the data.
- **MHRA**: a diary replacement is unlikely to be a device; features that "enhance the data" or flag automatically
  may be. Get regulatory advice before adding interpretation.
- **UX**: leading apps open a dedicated page on tap with range buttons; NN/g says two disclosure levels at most;
  trends hidden behind extra tabs draw the most complaints.
- **Charts for Expo SDK 58**: `react-native-gifted-charts` recommended (svg only; inferred to work in Expo Go, not
  installed or tested).
- Bleeding in the brand orange is too close to the raspberry pain colour to tell apart in charts (validator
  result); blue passes.

## Assets

`photos/` — six Unsplash photos (stand-ins, free licence; `doctor.jpg` is the wrong one, `doctor2.jpg` replaced it).
`clay-icons/` — the twelve clay icons exported as SVG from `/art-lab`.
