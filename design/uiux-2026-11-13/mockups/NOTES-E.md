# NOTES-E · direction 13, Zeeba flagship (13 Nov 2026)

File: `13-zeeba-flagship.html` · render `shots/13-zeeba-flagship.png` (window 3000 x 3080) · single phones `shots/13-zeeba-flagship-pN.png` (`?only=1` to `18` (17 = plain two-row number pad to compare with the arc; 18 = the list-of-places sheet); reading page 2 with `?only=14&page=2`).

## Where the shared parts live (for anyone copying the look)
- House tokens and components: the first `<style>` in the file (taken from 01): `.card .list .li .btn .seg .nav .circ .tabbar .dock .chip .check .kv`.
- Flagship additions: the `<style>` block headed "13 flagship additions": `.arc` (pain control), `.parts` (5 of 7 bar), `.paperpg` + `.four` (doctor paper page), `.mgo/.mgl/.mgw/.mg` (day grid: fixed labels, days slide sideways), `.sheet/.dim/.grab`, `.telrow` (help numbers), `.fs` (first-screenful wrapper, min-height 800 px, so no card is cut by the tab bar), `.wash` (colour wash behind the large title).
- Script at the bottom: `[data-arc]` draws the arc and enables `[data-save]`; `[data-fig="f|b|pf|pb"]` clones the shared figure v2 from the four `<template id="t-…">` blocks (`data-mode="pick"` or `"heat"` with `data-heat="zone:days"`); status bars and tab bars are injected from `data-tab`.

## References opened
refs/apple-health/sheet-1.jpg, 01.jpg, 02.jpg, 04.jpg, 05.jpg · refs/flo/sheet-1.jpg, 01.jpg, 03.jpg · refs/oura/sheet-1.jpg · refs/visible/07-report-crop.jpg · refs/endolog/03.jpg, 07.jpg · refs/utokyo-endo-clinic/01.jpg · refs/endo-app/05.jpg · shots of 01, 03, 05, 08, 10, 12 (and 10 phone 3, 03 phone 6, 12 phone 4 alone) · shots/judge/body-v2.png · photos: record-phone-and-notebook, record-phone-knit-sweater, rest-blanket-mug-grey-wall, rest-tea-in-bed-hand, still-daffodils-tea and nine others on a contact sheet.

## Decisions that define it
1. One pain control everywhere: eleven 44 px keys on an arc round one large numeral ("9 out of 10"), end anchors only (the lead's clinical correction: no words per number).
2. The body is one large pelvis close-up at a time (Front / Back switch, about 270 px wide, labelled zones of 44 px) with a small whole-body locator, a "Choose from a list instead" row that opens every place as a full-size chip (phone 18), Elsewhere chips, one number per place.
3. The doctor page is a paper page (identity block, one line in her words, three counts, a clinic-style day grid), ink only, one Save PDF.
4. Row 2 and row 3 draw what the other directions leave unseen: consent, saved moment, bad-day entry, return, reminder ask, error, help and profile, reading pages 1 and 2, largest text, dark mode.

## Fixed after looking at renders
Wren over the headline; dark welcome made light; white digits on the mid purple; month grid (twice: sticky labels failed, then a header loop bug); chips running under the dock; tiles wrapping; crosses that read as errors; consent overflow; doctor actions under the tab bar; photo crops that showed a chin or were blurred.

## Still to improve
- Save on Today sits mid-screen, lower on other entry screens.
- Welcome photo is an upscaled crop of a stand-in; needs a commissioned frame.
- The arc needs a test with low-confidence users against a plain grid (tester's note on Farah).
- "What I'd like from today" is not on the paper page until she adds it.
- Consent: legal company name is a visible placeholder; 18+ and the wording need the owner's decision and a CONSENT_VERSION bump.
- Reading pages and the help numbers card are drafts for a clinician.
