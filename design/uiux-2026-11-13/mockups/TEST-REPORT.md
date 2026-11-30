# Test report · 12 design directions against the 100-point scorecard

Tester: UX-evidence agent. Scorecard: `../research/05-ux-evidence.md` section 10. Started 13 Nov 2026, 21:15. **Round 1 complete for all 12 (21:20). Round 2 starts when the lead says fixes are in.**

## Prototype check (22:06) · `13p-flagship-prototype.html` · not scored

Twelve screens measured at true phone size (390 × 844, inside a frame, because headless Chrome will not open a window narrower than 500 px): welcome, consent, brings, today, saved, hub, where, bleeding, evidence, doctor, help, reading. Eight of them measured again at 390 × 664, which is closer to what she gets in Safari with the address bar showing. I looked at four screens (consent, today, where, doctor) in the scaled desktop view; the rest were measured only.

**Real faults**
1. **"Where did it hurt?": the chosen places are filled raspberry** (the "Middle" area and the legs on the small figure). In 13 they are indigo. Raspberry is the tap colour and must not mark pain. Use the indigo from 13.
2. **Consent on a shorter screen (664 px high):** the last tick row, "I confirm I am 18 or over", ends a few pixels under the button bar when scrolled to the bottom (the bar is 126 px high, the page leaves 120 px). Add 20 px of space at the bottom of that screen. At 844 px it is clear.
3. **Consent shows "[legal company name]".** Fill it or hide the line before the owner shows it to anyone else.
4. **"Edit" is 42 × 44 px** on the saved screen and the hub (2 px short in width).
5. **Evidence: 115 characters at 11 to 12 px** (chart axis and legend labels). Raise to 13 px.

**Not faults**
- No text contrast failures (the grey "Save" and "Agree and continue" are disabled states).
- No other target under 44 px. The small zones on the body drawing all have a full-size chip or the list sheet.
- Nothing hidden behind the tab bar on today, saved, evidence or doctor at either height; nothing behind the button bar on brings, where or bleeding.
- The 12 px text on today, saved and doctor is the three tab labels only.

**One thing to check by hand on a real iPhone before the sessions:** opened in Safari, the page is shorter than 844 px and the address bar moves as she scrolls. Open consent, today and where on the owner's phone and confirm the bottom button is always visible. Adding it to the Home Screen (Share, then "Add to Home Screen") removes the Safari bars and is the better way to run the test.

---

## How to try the three open questions with five women

One afternoon, five women who live with endometriosis or PCOS, one at a time, about 25 minutes each, the prototype on a phone. Why five: Nielsen Norman Group's model is that five people find about 85% of the usability problems in a design, and that several small rounds beat one large one (https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/). Five is enough to see problems. It is not enough to prove a preference, so treat a 3 to 2 split as "no answer yet".

**Before she starts (say this, nothing more)**
"I'm testing the app, not you. Nothing you do is wrong. Please use the pretend person in the app, Sam: do not enter anything about your own health. Say what you are thinking out loud if you can. You can stop at any time. Is it all right if I make notes? I will not write your name." Wait for a spoken yes. No recording, no photographs, no names, no notes about her own health.

**Do not**
- Do not explain a screen before she tries it, and do not point.
- Do not ask leading questions. Not "Was that easy?" but "How was that?"; not "Did you like the bird?" but "What did you make of this screen?" (https://www.nngroup.com/articles/leading-questions/).
- Do not help until she has been stuck for 20 seconds; then ask "What would you try?" Count it as a help.
- Do not defend the design. Write down what she says in her words.

**Question 1 · Arc of numbers or plain number pad?**
- Set up: two versions of Today. Arc first for women 1, 3 and 5; pad first for women 2 and 4.
- Ask: "Sam's pain was 9 out of 10 at its worst today. Please record that." Then on the other version: "Now record a 3."
- Count for each version: wrong first taps; seconds from the screen appearing to tapping Save (count in your head); whether she hesitates before the first tap. Then ask: "Which would you rather use on a bad day? Why?"
- Changes the design: if 2 or more of 5 tap a wrong number or hesitate for more than 5 seconds on the arc and not on the pad, ship the pad. If both are clean, go with what 4 or more prefer; otherwise keep the pad, because it is the familiar one (people prefer things that work like what they already know: https://www.nngroup.com/articles/end-of-web-design/).

**Question 2 · Does the doctor page work in 30 seconds?**
- Ask: "Sam sees her specialist today. Find what she would show the doctor." (Count taps and helps.) When the page is open: "Take half a minute to look." After 30 seconds take the phone back and ask: "What did that page tell you about Sam?"
- Tick which of the four facts she says without prompting: what (pelvic pain and heavy periods), how long (about 12 years), how bad (9 out of 10; 7 days at 7 or above), what it stops (7 days of the last 28).
- Then: "If this were about you, would you hand it to your doctor? What would you change?"
- If you can, show the same page to one GP or practice nurse for 30 seconds and ask the same question. A GP appointment in England averages 9.24 minutes (https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5701995/fullTextXML), so 30 seconds is a fair test.
- Changes the design: any fact missed by 2 or more women, or by the GP, moves up or gets bigger. If 2 or more cannot find the page without help, the tab name or icon changes. If anyone reads the day-by-day grid wrongly, simplify it on the phone and keep the full grid for the PDF.

**Question 3 · Wren after saving, and "Less Wren"**
- Ask: "Record a 9 for Sam and save it." Say nothing when the saved screen appears. Watch her face. Then: "What do you make of this screen?" Wait. Then: "How would this feel on a day when your own pain was that bad?"
- Note her exact words. Listen for: kind, calm, fine; or childish, patronising, cute, annoying, "it's smiling".
- Then: "There is a setting called Less Wren. What do you think it does? Would you use it?"
- Changes the design: if 2 or more of 5 use a word like childish or patronising, or say the smile feels wrong after a 9, Wren comes off the saved screen (keep the words "Saved" and "Thank you for recording today"). If 3 or more say they would turn on Less Wren, make Less Wren the default and let women turn Wren up. Women in the research rejected period apps that felt condescending (Epstein and colleagues, CHI 2017: https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5432133/fullTextXML), so take one strong reaction seriously.

**Last question for everyone:** "Is there anything you expected to see and did not?"

**Afterwards**
Write one line per woman per question the same evening. Count, do not average. Fix what the rules above say, then test again with five different women: a second small round finds what the fix broke. If you want one number to track over time, the 10-question System Usability Scale can be given at the end; with five people report it as a range, not a score (https://measuringu.com/sus/).

What this afternoon cannot tell you: whether women will keep using the app for months, or whether real GPs act on the page. Those need the real app and real appointments.

---

## Final measurement (21:52)

**13 zeeba-flagship: 98 (unchanged).** 18 phones measured by script; phones 3, 4, 8, 9, 13, 14 and 18 looked at.

- **Nothing regressed.** No text or control sits under a fixed bar on phones 3, 8 or 13. No failing contrast. No text under 12 px apart from 2 characters. The only target under 44 px is "Edit" on phone 9 (42×44).
- **Gained 0.5:** ring and key outlines darkened (D2 now full).
- **Lost 0.5:** phone 8 (consent) now shows the placeholder "[legal company name]". The scorecard counts visible placeholder text as a fault (G5). It is an owner decision, not a design fault, and must be filled before anyone outside sees the screen.
- **Looked at and fine:** "Need help now?" on Today and the saved screen; help card with "When to call 999" and "When to use 111"; the list sheet (phone 18); the larger close-up with "Choose from a list instead" (phone 4); reading page with Endometriosis / PCOS (PMOS) switch and linked sources.
- **Worth knowing, not scored down:** the consent screen is now about 1,000 characters and tightly packed. It still answers what, who and how to withdraw, but it is no longer short; test whether women read it. The help card is also dense (five numbers plus two explainer rows before the privacy list).
- **Still open from before:** no woman in a photograph; Save mid-screen on Today; arc or plain pad to be settled by testing.

**Companion sheets (script only; real faults only):**
- **13c first run:** 12 px text on phones 3 and 4 (32 and 22 characters). Same "[legal company name]" placeholder on its consent phone.
- **13d check-in:** "Edit" and "No" are 42 px wide (phones 2, 7, 11). Phone 12: "We don't predict anything" should be "We do not". The narrow digit strip I reported earlier is fixed.
- **13e doctor report:** clean. The 14 px passages and the narrow "All" control are fixed.
- **13f evidence:** no contrast or target faults. Phone 1 has 113 characters at 12 px and 170 at 14 px; phone 2 has 87 characters at 12 px (chart labels). Acceptable for labels; raise any that are sentences.
- 13b and 13g are framed copies and were not measured.

---

## League table (final, 21:45)

| Rank | Direction | First score | Final score | Red-line fails | What still holds it back |
|---|---|---|---|---|---|
| 1 | 13 zeeba-flagship (17 phones) | 92.5 | **98** | none | Reached 95+. Left: no woman in a photograph; faint ring and key outlines; Save mid-screen on Today; arc or plain pad still to be chosen by testing |
| 2 | 01 apple-native | 88.5 | **92** | none | 13 px still carries 184 characters on Today; still-life thumbnail on Today; plain |
| 3 | 02 records-trust | 87 | **91.5** | none | Looks like a website in a phone; no warmth; 13 px on Today |
| 4 | 07 wren-guides | 89 | **91.5** | none | Milestone photograph with text on Today; 13 px on Evidence |
| 5 | 10 calm-premium | 86.5 | **91.5** | none | 13 px carries 594 characters on the doctor page; chart labels under 12 px; include switches 51×31 |
| 6 | 09 warm-companion | 87.5 | **91** | none | Photograph band on Today; calendar cells 42 px wide |
| 7 | 11 soft-shapes | 87.5 | **91** | none | No woman in a photograph; chart labels under 12 px; include switches 51×31 |
| 8 | 06 friendly-data | 86.5 | **90.5** | none | 13 px carries 231 characters on Evidence; saturated blue headers are heavy |
| 9 | 08 japan-gentle | 87.5 | **90** | none | 13 px carries 477 characters on the doctor page; month grid small on a phone |
| 10 | 03 report-first | 85.5 | **89.5** | none | Pain bars still look narrow; capitals on labels and tabs; photograph card on Today |
| 11 | 04 flo-familiar | 84.5 | **89.5** | none | Circle that only repeats the question; 14 px carries Today; icon row cut by the tab bar |
| 12 | 05 editorial-photo | 83.5 | **89** | none | Serif italics and thin table keys; statement link 20 px high; no women in photographs |
| 13 | 12 body-map | 86.5 | **89** | none | Map-first Today (deliberate); 13 px carries 904 characters on the doctor page; white "6" at 4.28:1; Front/Back 40 px high |

**One direction reaches 95+: 13 zeeba-flagship, at 98.** No direction has a red-line fail. The twelve standard directions finish between 89 and 92.

**The honest ceiling.** A seven-phone direction cannot score above about 94, because six scorecard points sit on screens it does not show (consent, reminder ask, lock-screen notification, return after a gap, error state, help and privacy, large text, reduced motion, dark). Direction 13 shows all of them, which is why it alone passes 95. The twelve also share real faults that kept them 2 to 5 points under their ceiling: 13 px text doing the work of body text on the doctor page, and photographs or cards on the Today task screen. Differences of a point or less between directions are inside my margin of judgement; choose between them on look and feel.

**What a score here does not prove.** This scorecard is an expert check against published rules. It was scored by one tester from mockups. It is not a test with women. A 98 means "no known rule is broken", not "women will love it".

**Test these three with real women first (5 to 8 per group, including low digital confidence):**
1. **Arc of numbers against the plain two-row pad** (13 phone 3 against phone 17). The arc puts 0 and 10 lowest and 5 highest. Measure wrong taps and time to save on a 9.
2. **The doctor page, with GPs as well as women:** can a GP repeat the four facts after 30 seconds, and can they read the day-by-day grid? Does she feel it says what she meant?
3. **Wren and the saved moment:** does a smiling character after saving a 9 feel kind or wrong? Ask Maya-type and Farah-type users, and check "childish" reactions. Offer "Less Wren" in the same session.
(Next after those: faceless photographs against photographs of women for trust.)

Earlier round-by-round tables are kept below in the direction sections.

Note on the pain scale: end anchors only (0 and 10), no words in between, is accepted and not marked down (lead's decision, for clinical validity).

Round 1 is complete for all 12. Scores are a snapshot of each file at the minute it was tested (files were still changing; 04 and 05 gained an "Urgent help" control after their test, which round 2 will pick up).

**Reading the table honestly.** All twelve sit between 83.5 and 89. None has a red-line fail: no streaks, no diagnosis wording, no celebration beside a pain number, readable body text. None is close to 95. The spread between them is small because they share the same content and the same faults; the differences are mostly taste, which the owner should judge. The scorecard gives only 4 points to imagery and delight, so a direction can score well here and still feel "basic" to the owner; I say so in each section.

**What would lift every direction by 4 to 6 points (do these first):**
1. Every tappable thing at least 44×44 px: 0–10 keys, pain bars, Edit, Help, urgent help, range switch, include switches.
2. One question per screen in onboarding (01, 02, 03, 10, 11, 12 put two on phone 2).
3. Body text 15–17 px; nothing under 12 px, including chart digits and axis labels.
4. Help and profile in the same two corners on every screen; "Need to talk to someone now?" with Samaritans 116 123 and Shout 85258 on the Today footer and in Help.
5. No photographs on Today (05, 09, 10, 11); nothing showing under or through the tab bar (04, 10).
6. Add the short "states" strip described under "The ceiling" so the 6 unseen points can be scored.

No direction is at 95 yet. See "The ceiling" below for what 95+ needs.

## How I scored (read once)

- Each direction: every phone rendered alone at full size and looked at; the page opened in headless Chrome and **measured** (every text node's size and contrast against its real background, every tappable element's size, wording scanned for banned terms); the script read to check that tapping a number enables Save and the range switch redraws.
- Half marks where something is partly met. **Not shown = half marks**, the same for every direction. I will not give full marks for something I cannot see.
- **The ceiling.** Seven scorecard lines cannot be fully seen in these 7 phones: D5 (text at 200%), D7 (reduced motion), D8 (dark mode; the brief says light only), E5 (coming back after a gap), E6 (lock-screen notification), F5 (notification permission), F6 (consent screen), G2 (delete my data). Together they hold back about **6 points**, so the best possible score today is about **94**. To get any direction to 95+, add one small extra strip to it (or one shared strip for all directions): consent screen, the notification primer, a lock-screen notification, a "welcome back" Today, Profile with "What we store / Delete my data", and one phone at large text. I will then score those lines properly.
- Tap-target rule used: 44×44 px is a pass; under 44 on either side is a fault; a tiny target is excused only when the same choice is offered by a full-size control on the same screen (for example body-map zones that also appear as a list).

## Common faults across all directions

1. **Body-map zones are tiny** (13–17 px across for lower tummy, bladder, deep inside). Acceptable only because a list or chips repeat them; the list must be fully visible without scrolling under the button, and every zone must be in it.
2. **13 px is doing the work of body text** on Today, Evidence and the doctor page. The scorecard asks for 17 px body, nothing under 11. Make explanatory lines 15–17 px and keep 13 px for captions only.
3. **Chart digits and axis labels at 9–11 px.** Farah cannot read them. Minimum 12 px, ideally 13.
4. **Small secondary controls:** "Edit" links (39×18), "Help" (59×40), range switch (40 high), include switches (51×31 or 32×32). Give each a 44×44 hit area, or make the whole row tappable.
5. **Urgent help is partial.** The Today footer names GP, NHS 111 and 999. Nothing shows "Need to talk to someone now?" with Samaritans 116 123 and Shout 85258 in a fixed place (scorecard E4).
6. **No error state is shown anywhere** (scorecard A9), so that line gets half marks everywhere.
7. **Only one photograph per direction**, so variety of women (age, skin tone, body size, hijab) cannot be judged (I1 gets half marks).
8. **Little delight.** The owner asked for "fun, interactive". Most directions are calm and correct but have no visible moment of delight tied to recording (I4).

---

## 13 zeeba-flagship · round 1 · 92.5 (tested 21:29, the 14-phone file; `14-flagship-journey.html` did not exist yet)

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 19.5 | 10 | 11.5 | 10.5 | 11 | 9.5 | 9 | 8 | 3.5 |

Red-line fails: none. This is the first direction where the unseen lines can be scored, and they score well:
- **Consent (phone 8):** what is stored, who sees it, how to withdraw, each short; tick boxes; "Not now" offered. Full marks. (One caution outside the scorecard: the project rule is that consent wording is fixed and versioned. This wording must be the approved text, or the version must be bumped.)
- **Bad-day mode (phone 10):** number, Save, "Everything else can wait." Two taps. Full marks.
- **Return after a gap (phone 11):** "Good to see you, Sam. Pick up from today." No count of days away. Full marks.
- **Error state (phone 12):** what happened, where the entry is, what to do, icon plus words. The best error message I could ask for. Full marks.
- **Help and profile (phone 13):** 999, 111, GP, Samaritans 116 123, Shout 85258, "the same for everyone"; What we store, Download, Delete, Less Wren. Full marks.
- **Reminder (phone 11, lower):** asked after the first save, preview shows no health word. Near full.

**Exactly what stops 95+ (in order of points):**
1. **Phone 1 (welcome), layout fault:** the headline "Your symptoms," runs underneath Wren, so the end of the line is hidden. Also the welcome is a black panel with a dark-grey "I have an account" button while every other screen is light. Move Wren clear of the text and use the light surface. **+1 to +1.5** (G5, A4).
2. **Phone 5 (and the grid on phone 6): white "6" on pale purple `#8E8CE6` is 2.98:1** (four places; needs 4.5:1). Use dark text on the pale fill, or one dark fill for every recorded day. **+1** (D1).
3. **Text size:** 13 px carries 196 characters on Today and 424 on the doctor page; some 11 px. Raise to 16–17 px, nothing under 12. **+1** (D5, C1).
4. **Phone 9 (saved moment):** a smiling Wren hugging a heart shares the screen with a very large "9". The words are right ("Thank you for recording today. That is all you need to do."), but a happy character beside a pain 9 is what the red line exists to prevent, and a strict reader would call it. Make the saved number small (it is already in the row below), or show Wren neutral, or put the thank-you on the next screen. I have scored it 2 of 3, not a fail. **+1** (E1).
5. **Photographs:** a hand writing and a still-life. No woman anywhere. One believable woman on welcome (away from any condition name) is the owner's own request. **+0.5** (I1).
6. **Three lines still not shown:** one phone at large text (200%), a note or frame for reduced motion, and a dark-mode sample (or the lead rules dark mode out of scope and I score that line as not applicable). **+1.5** (D5, D7, D8).
7. **Phone 11 reminder ask:** Apple's rule is one button on a pre-permission screen; here "Not now" sits beside "Continue". Acceptable as an in-app choice, but then say that the iPhone will ask next. **+0.5** (F5).
8. **Small things:** unselected radio rings and the arc keys' outlines are faint (aim for 3:1); "Good day, nothing to add" has no button shape; the main action sits at a different height on Today than on the other screens. **+0.5 to +1** (D2, B5).

Fix 1 to 4 and it reaches about 96. Fix all eight and it is about 98 to 99.

- **Maya:** two taps on a bad day and an honest thank-you; she will like that it does not fuss. The arc of numbers is new to her but readable.
- **Priya:** consent and "What we store / Delete my record" are exactly what she looks for after the Flo story; PCOS is named with PMOS.
- **Farah:** the error message and the "welcome back" screen will keep her from giving up; the arc is the one place she may hesitate (0 and 10 are the lowest keys, which looks like a dial, not a list). Worth a quick test against a plain two-row grid.

---

## 01 apple-native · round 1 · 88.5

| Group | A usability /20 | B bad day /10 | C plain language /12 | D access /14 | E emotional safety /12 | F onboarding /10 | G trust /10 | H doctor /8 | I imagery /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 19 | 9 | 12 | 10.5 | 9.5 | 8.5 | 9 | 8 | 3 |

Red-line fails: none. Measured: no failing text contrast (only the disabled Save and the "?" placeholder are faint, which is allowed). Check-in is 2 taps (number, Save). Save enables on tap; range switch redraws.

Top 5 fixes:
1. **Phone 3, the 0–10 row:** each number is 30×44. Make every number at least 44 wide (two rows, 0–5 and 6–10, or larger cells). +0.5 to +1.
2. **Phone 7 "Edit" (39×18), phone 5 range switch (40 high), phone 6 include switches (51×31):** give each a 44×44 hit area or make the whole row the switch. +0.5.
3. **Phone 2:** two questions share one screen ("What brings you here?" and "Has a doctor told you?"). Put the second on its own screen. +1.
4. **Phones 3, 5, 6:** raise the 13 px explanatory text to 15–17 px; chart labels to 12 px or more. +0.5.
5. **All phones:** put "Need to talk to someone now?" behind the "?" button and on the Today footer, with Samaritans and Shout; show one more photograph and one small moment of delight after the first save (not beside the number). +1.5 to +2.

- **Maya (19):** gets through fast; finds it clean but plain, nothing here she would show a friend.
- **Priya (28):** PCOS is offered with the PMOS name and nothing predicts a cycle; trusts the "never judges" blood test wording.
- **Farah (41):** manages the big buttons and one main action, but will mis-tap the narrow 0–10 numbers and cannot read the small grey notes.

## 02 records-trust · round 1 · 87

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18.5 | 9 | 12 | 11 | 9.5 | 8.5 | 8 | 8 | 2.5 |

Red-line fails: none. Strongest doctor page so far (plain label-and-value rows a GP can read in seconds) and the strongest borders and contrast. Large square 0–10 buttons pass the size rule.

Top 5 fixes:
1. **Whole app:** it looks like an NHS website inside a phone (square corners, underlined links, heavy green header on every screen). Use iPhone conventions for navigation and sheets so it feels like an app. +0.5 (G6), and it is the main reason it will feel "basic" to the owner.
2. **Phone 5, calendar and chart digits:** 10.9 px, and the white "5" on mid-blue is 3.36:1. Make digits 13 px and use the dark navy for every filled day or dark text on light fills. +1.
3. **Phone 2:** split the two questions onto two screens. +1.
4. **Phones 2–7 "Help" (59×40) and phone 6 include boxes (32×32):** 44×44. Add a profile entry point (there is none), with "What we store" and "Delete my data". +1.
5. **Phones 1 and 3:** add warmth: a second photograph, Wren's line reacting to the save, one quiet milestone ("You now have enough for a summary"). +1 to +1.5 (I1, I4).

- **Maya:** finds it serious and safe but "like a government form"; unlikely to love it.
- **Priya:** likes that nothing is pink and the report looks official enough to hand over.
- **Farah:** the best of the first three for her: big boxes, clear labels, strong outlines, one green button in the same place.

## 04 flo-familiar · round 1 · 84.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 16.5 | 9.5 | 11.5 | 10.5 | 9.5 | 8.5 | 8 | 8 | 2.5 |

Red-line fails: none. One question per onboarding screen (the only one of the first three to do this). Dot calendar with digits and a legend is the most readable chart so far. Doctor page puts the 30-second summary and four numbers first.

Top 5 fixes:
1. **Phone 3 (Today) is cluttered and broken at the bottom:** week strip, Wren bubble, circle, number grid, three cards, and "Anything else today?" showing underneath the floating tab bar; the "Add a blood test" card is cut off at the edge. Remove the week strip or the cards from the first screen, and stop content showing through under the tab bar. +1.5 (A8, G5).
2. **Phone 3, order of controls:** Save sits inside the circle above the numbers, so she reads Save before she can choose. Put the numbers first and Save under them, in the same bottom position as the other screens. +0.5 (B5).
3. **Whole app, lilac wash:** pastel lilac fills every screen. The research found women's health is crowded with pink and lilac and that this styling reads as "girly". Keep lilac to small tints on a white or near-white surface. +0.5 (I2).
4. **Phones 3 and 5 text size:** 13 px carries most of Today (about 500 characters) and weekday letters are 9.5–10.5 px. Raise to 15–17 and 12. +0.5 to +1.
5. **Phone 4:** the chip row runs off the right edge ("Lower tummy, middle" is clipped); wrap the chips. Add a help button in a fixed place on every screen. +1.5 (A10, G5).

- **Maya:** this is the look she knows from Flo, so she is at home at once; she may also file it under "period app".
- **Priya:** comfortable, but the lilac and the week strip feel like the cycle apps that upset her before.
- **Farah:** the circle with Save above the numbers confuses her; the busy Today screen is too much on a bad day.

## 05 editorial-photo · round 1 · 83.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 16.5 | 10 | 11.5 | 9.5 | 9.5 | 8.5 | 7 | 8 | 3 |

Red-line fails: none. The most handsome direction and the only one with three believable photographs of different women. One question per screen; large number grid; strong doctor page.

Top 5 fixes:
1. **Phone 3 (Today):** two photographs sit on the task screen (the header behind the date, and friends with coffee behind "Your record"). Photographs belong on welcome, intro and milestones only; on Today they push the check-in down and compete with it. Move them off. +1 to +1.5 (A8, G4).
2. **All phones, small capitals:** "WREN ASKS", "CHECK-IN", "SAY THIS FIRST", tab labels and "1 OF 4 · OPTIONAL" are 11–12 px spaced capitals; chart words are 9 px. Low-literacy readers read capitals and italics slowly. Use sentence case at 13 px or more; keep italics for one or two words at most. +1 (C1, D5).
3. **Phone 1:** white body text ("A minute a day…", "See a sample report first", "Private to you") sits straight on the photograph. Put a solid dark panel or a stronger gradient under it and check 4.5:1 at the lightest point. +0.5 to +1 (D1).
4. **Phone 4:** the chip row is cut off at the right edge ("Lower tummy, middle"). Wrap chips onto several lines so every place can be reached. Phone 5: the statement link is 20 px high; make it 44. +1 (G5, D4).
5. **All phones:** add a help button and a profile entry in a fixed place (neither exists), with "What we store / Delete my data". Use the dark wine colour only on things she can tap; at present the italic headline words use it too. +1.5 (A10, G2, I3).

- **Maya:** loves it; this is the one she would screenshot. Gets through quickly.
- **Priya:** trusts the grown-up, magazine feel; nothing here says "period app".
- **Farah:** the italic serif and spaced capitals are hard for her; the photographs on Today make her unsure where to start.

## 07 wren-guides · round 1 · 89

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 17.5 | 10 | 11.5 | 11 | 10 | 8.5 | 8.5 | 8 | 3.5 |

Red-line fails: none. The milestone track (7, 14, 21, 28 days, "This number only goes up") counts total days, not days in a row, so it is **not** a streak. One question per screen. Big number keys. Places offered as full-size tick boxes as well as on the drawing. Doctor page is neutral with the clearest four-box summary (how long, how bad, how often, impact). Samaritans and Shout are on the Today footer. This is the only direction so far with real delight.

Top 5 fixes:
1. **Phone 5 chart digits (10.7 px) and phone 4 "your right / your left" (9.6 px):** raise to 12–13 px. +0.5.
2. **Phone 4:** the list of places runs under the "Save and next" button, so "Legs" and "Chest or shoulder" are half hidden. Shrink the drawing or let the list scroll clear of the button. +0.5.
3. **All phones:** add a help button in the same corner on every screen (only the profile "S" exists). +1 (A10).
4. **Phone 7 and phone 5 legend:** ranges are written with a dash ("115–165 g/L", "4–6"). NHS style is "115 to 165". Dates on phone 7 wrap awkwardly ("3 September / 2026"). +0.5.
5. **Phone 6:** include switches are 52×32; make the whole row the switch. Phone 3: show the "after saving" state so Wren's reaction can be checked (it must respond to the save, not the number). Add one more photograph of a different woman at a milestone. +1.

- **Maya:** likes the game-like buttons and the milestone track; may find Wren on every screen a bit young.
- **Priya:** comfortable; the doctor page turning plain and serious reassures her.
- **Farah:** the best for her so far: big chunky keys that look pressable, Wren saying what to do, tick boxes with words.

## 08 japan-gentle · round 1 · 87.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18 | 9.5 | 11 | 10 | 10 | 8.5 | 9 | 8 | 3 |

Red-line fails: none. Best structure for a clinician: the day-by-day month grid a real endometriosis clinic asks for. Help and profile are in fixed corners on every screen. Chips for places are full size and include "Nowhere in particular". Three privacy tiles on welcome. Samaritans and Shout on the Today footer.

Top 5 fixes:
1. **Phone 3 (Today):** a whole month calendar, then pain, then bleeding, all before Save: 55 tappable things on one screen. Lead with the check-in; put the calendar below or on Evidence; ask bleeding after the save as its own step. +1 (A8, B2).
2. **Phones 3 and 6 text size:** 13 px carries most of Today; the month grid on the doctor page is about 12 px and cramped. Raise body text to 15–17; give the grid more height or show a week at a time on the phone (keep the full grid for the PDF). +0.5 to +1.
3. **Phone 6 bleeding marks "+" and "++":** red on white at 4.44:1 and 13 px, just under the rule; and plus signs for bleeding need the key right beside them. Darken the red and enlarge. +0.5.
4. **Phone 7 and legends:** "115–165 g/L", "0–10", "4–6" use dashes; write "115 to 165". "Sept" should be "September" or "Sep" consistently. +0.5.
5. **Phones 1 and 3:** add a moment of warmth after saving and a second photograph of a different woman. +0.5 to +1.

- **Maya:** finds Today busy; the calendar looks like every period app she has tried.
- **Priya:** likes the notebook idea and the calm navy; no predictions anywhere.
- **Farah:** overwhelmed by Today; cannot read the month grid; does well on the chips screen.

## 10 calm-premium · round 1 · 86.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18 | 9 | 12 | 9.5 | 10 | 8.5 | 8 | 8 | 3.5 |

Red-line fails: none. Calm, expensive-looking, very clear wording. Urgent help is in a fixed corner. Excellent doctor page (four labelled boxes, "Say this first", actions in one row).

Top 5 fixes:
1. **Phone 3, the 0–10 row:** eleven bare digits, 29 px wide, with no button shape. They do not look tappable and are too narrow. Give each a visible key at least 44×44 (two rows). The arc dial above adds nothing she can use; keep minus and plus or drop the dial. +1.5 (D2, D4).
2. **Phone 3 header:** a recognisable woman's face sits behind three numbers on the Today task screen, with white text on the photograph. No photographs on task screens, and no faces near record numbers. Use a plain header. +1 (A8, D1).
3. **Phones 3, 5, 6:** the floating tab bar covers text ("Add to your record", the next card's heading). Add bottom padding so nothing shows through or under it. +0.5 (G5).
4. **Phone 2:** two questions on one screen; split them. Phone 7 "Edit" links are 24 px wide; the urgent-help icon is 22 px wide: 44×44. +1.5.
5. **Phones 5 and 6:** some chart digits are 6–7 px. Nothing under 12 px. Add a profile entry with "What we store / Delete my data". +1.

- **Maya:** thinks it looks classy but a little grown-up and quiet.
- **Priya:** this is her favourite: calm, private, serious, nothing pink.
- **Farah:** stuck on Today: the numbers look like a ruler, not buttons.

## 11 soft-shapes · round 1 · 87.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18 | 9 | 12 | 11.5 | 10 | 8.5 | 8 | 8 | 2.5 |

Red-line fails: none. The largest text of any direction (16 px carries most screens) and big round number keys. Friendly without being pink. Urgent help in a fixed corner. Strong doctor page.

Top 5 fixes:
1. **Header colours:** mint on onboarding, yellow on the follow-up, lilac on Evidence, photograph on Today. The colours mean nothing, and the rule is one colour, one meaning. Pick one header tint for the whole app, or tie a colour to a tab and keep it. +1 (A4, I3).
2. **Phone 2:** two questions on one screen; split them. +1.
3. **Photographs:** both are still-lifes (tea in bed, apples). The owner asked for real women so it feels human. Keep the faceless tea photo if wanted, and add believable women on welcome and a milestone (not beside a condition name). Remove the apples photograph from the Today task screen. +1 (I1, A8).
4. **Phones 5 and 6:** chart digits of 6–7 px in the lower charts; raise to 12 px or more. Phone 7 "Edit" (27 px wide) and urgent help (22 px wide): 44×44. +1.
5. **Phone 4:** the list of places runs off the bottom under nothing visible ("Vagina or deep inside", "Lower back" are cut). Make the drawing smaller so the whole list shows, and add a profile entry with "What we store / Delete my data". +0.5 to +1.

- **Maya:** finds it friendly; the changing pastel headers feel a little childish.
- **Priya:** comfortable; likes the round keys and the plain doctor page.
- **Farah:** reads this one most easily because of the text size and the big keys; the second question hidden lower on the onboarding screen may be missed.

## 03 report-first · round 1 · 85.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18.5 | 9 | 11.5 | 9.5 | 9.5 | 8.5 | 8 | 8 | 3 |

Red-line fails: none. Clear idea: everything she does builds "Your report", shown first on Today. The doctor page looks like a real letterhead and reads fast. Plain wording ("7 out of 10 or above").

Top 5 fixes:
1. **Phone 3, pain bars:** eleven bars 27 px wide in pale grey on white (about 1.3:1). The main control of the app is the faintest thing on the screen, and too narrow. Give each a 44 px key with a visible outline and the digit inside. +1.5 (D2, D4).
2. **All phones, spaced capitals:** "ADD TODAY TO YOUR REPORT", "DAYS ON RECORD", "LAB'S RANGE, AS I COPIED IT", tab labels: 11–12 px capitals carry real information, and phone 7 is mostly 12 px. Use sentence case at 15 px or more. The "Why we ask" note is in italics; set it upright. +1 (C1, D5).
3. **Phone 2:** two questions on one screen; split them. +1.
4. **Phones 2–7 "Help" (63×36), phone 7 "Edit" (28×18), phone 5 range switch (40 high):** 44×44. Add a profile entry with "What we store / Delete my data". +1.
5. **Phone 5 calendar digit:** dark "5" on mid-purple is 3.96:1 at 11 px; chart digits are 10.9 px. Darker text or lighter fill, 13 px. Add "Need to talk to someone now?" to the footer. +1.

- **Maya:** understands the report idea at once; finds the dark teal and serif a bit formal.
- **Priya:** likes that it feels like building a document, not tracking a cycle.
- **Farah:** cannot see the pale pain bars as buttons; the small capitals are hard to read.

## 06 friendly-data · round 1 · 86.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 16.5 | 10 | 11.5 | 10.5 | 10 | 8.5 | 8.5 | 8 | 3 |

Red-line fails: none. Bright, confident, clearly not a "period app". The welcome photograph (a woman in a hijab, smiling, outdoors) is the best single piece of representation in the set. Big number keys. One question per screen. Evidence counts good days too ("18 days, nothing recorded"). Optional follow-ups are listed under the check-in, so she sees what else she could add without being asked.

Top 5 fixes:
1. **Phone 2:** the choices use square tick boxes, which mean "pick several", for a pick-one question. Use round radio marks. +0.5 to +1 (A4, A5).
2. **Button colours:** white (Get started), teal (Next, Add a result), navy (Save PDF), grey (Save), green text (Good day). One main-button colour everywhere; the doctor page may stay navy. +0.5 to +1 (A4, I3).
3. **Phone 3 number keys:** 4, 5 and 6 are printed in blue and the rest in black, with no key to say why. Either remove the colour or label the bands. +0.5 (D3).
4. **Phones 3, 5, 6, 7 text size:** 13–14 px carries most of Today, the doctor page and the blood tests page. Raise to 15–17. Chart words at 10 px to 12. +0.5 to +1.
5. **Phone 3:** the week strip with tiny "8" badges adds clutter above the check-in; remove it or move it to Evidence. Profile button is 38×38; include switches 51×31: 44×44. +1.

- **Maya:** likes the energy; this is the one she would call "an actual app".
- **Priya:** relieved it is blue, not pink; trusts the navy doctor page.
- **Farah:** does well with the big keys; the tick boxes make her wonder if she should choose more than one.

## 09 warm-companion · round 1 · 87.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 17 | 10 | 11.5 | 10 | 10.5 | 8.5 | 9 | 8 | 3 |

Red-line fails: none. The warmest direction. Wren's line "One number is plenty. It's OK to rest today." is exactly the right voice (it is shown before she enters anything, so it does not react to a number). Welcome shows two women of different ages and three privacy promises including "Delete any time". The doctor page as four steps ending in "Check and share" is the clearest guide to preparing for a visit. Samaritans and Shout on the Today footer.

Top 5 fixes:
1. **Phone 3, pain bars:** 27 px wide. Make each at least 44 px (two rows), or make plus and minus the main control with large digits. The ring that says "tap + or a bar" is an instruction inside a control; put the chosen number there. +1 (D4).
2. **Phone 2 tiles:** pink, lilac, peach and mint tiles for the four answers. The colours mean nothing, pink sits on "Endometriosis", and the radio rings are faint on the tints. Use white tiles with one selected style. +1 (A4, I2, I3, D2).
3. **Phone 3 header:** the date and "Hello, Sam" sit on a photograph. No photographs on the task screen; if the band stays, the text needs a solid backing. +0.5 to +1 (A8, D1).
4. **Phone 5:** date labels at 10 px, one on lilac at 2.93:1; legend ranges with dashes ("4–6", and "115–165" on phone 7). 12 px minimum, dark on light, and "4 to 6". +1.
5. **All phones:** add a help button in a fixed corner. Phone 6 include switches 50×30: make the row the switch. +1.

- **Maya:** feels looked after; the pastel tiles tip it towards "cute".
- **Priya:** likes the visit steps; would rather the pink tile were not there.
- **Farah:** the stepper on the doctor page tells her what to do next, which she needs; the thin pain bars are hard to hit.

## 12 body-map · round 1 · 86.5

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 18.5 | 8.5 | 12 | 9.5 | 10 | 8.5 | 8.5 | 8 | 2.5 |

Red-line fails: none. The only direction with a close-up of the pelvis ("Show me more closely": right, middle, left, bladder, deep inside as large labelled ovals). No other app in the research offers this, and it is the clearest way for her to show a doctor where. Evidence and the doctor page both lead with the body and a days table, which a GP reads at a glance.

Top 5 fixes:
1. **Phone 3 (Today):** it asks where (a full body with 13 px zones and no list) and then how bad, before Save. On a bad day she needs the number first. Put 0–10 and Save at the top; offer "Show where" as the next step, opening the close-up. +1.5 (B1, B2, D4).
2. **Phones 3 and 4, the 0–10 strip:** digits 31 px wide in a grey bar. Make each a 44 px key. Phone 4 asks a second 0–10 for each place: make that clearly optional or drop it for version 1. +1.
3. **Phones 5 and 6, numbers on the body drawing:** 6–8 px. The table beside it already carries the numbers; either enlarge to 12 px or remove them from the small drawing. White "6" on grey-blue is 4.28:1; darken the fill. +1 (D1, D5).
4. **Phone 4:** the chosen place is filled raspberry. Raspberry is the action colour and must not mark pain. Use the navy fill used elsewhere. +0.5 (I3).
5. **Phone 2:** two questions on one screen; split. "Edit" 24 px wide and urgent help 22 px wide: 44×44. Add a profile entry. +1.5.

- **Maya:** the close-up is the first time an app has let her say exactly where; she would use it.
- **Priya:** the map matters less for her (PCOS); she wants the number first and the skin and hair questions.
- **Farah:** pointing at a picture suits her better than reading lists, but Today's small zones and two questions will stop her.

---

# Round 2 (21:25)

## 07 wren-guides · round 2 · 90.5 (was 89)
A 18.5 · B 10 · C 11.5 · D 12 · E 10 · F 8.5 · G 8.5 · H 8 · I 3.5
**What moved:** help button now on every screen (+1); chart digits raised, nothing under 11 px except "of 7" in the ring (+0.5); places now offered as full-size chips that all fit above the button, with a pelvis close-up and a Front/Back switch (D4 now full). Measured: no tap target under 44 px apart from drawing zones that have a chip twin.
**Remaining top 3:**
1. Phones 3 and 6: 14 px carries most of the text (168 and 461 characters). Raise to 16–17. Ring label "of 7" to 12 px.
2. Show the state after Save (what Wren says, where "Saved" appears) and one error state. These lines are stuck on half marks until drawn.
3. Phone 4 pelvis pills: "Right / Middle / Left" text is squeezed inside small pills; give the close-up more width (hide the small whole-body figure or put it below).

## 08 japan-gentle · round 2 · 89 (was 87.5)
A 18 · B 10 · C 11 · D 11.5 · E 10 · F 8.5 · G 9 · H 8 · I 3
**What moved:** bleeding taken out of the Today card, so the card asks one thing (+0.5); the "+ / ++" marks now pass contrast (+0.5); chips and switches all 44 px (+0.5).
**Remaining top 3:**
1. Phone 3: the month calendar is still above the check-in, so the question starts halfway down the screen. Check-in first, calendar under it.
2. Phone 6: 13–14 px carries over 1,000 characters. Raise body to 16–17; keep the month grid for the PDF and show a simpler week on the phone.
3. Phone 5 chart digits 10.6 px to 12; write ranges as "0 to 10".

## 09 warm-companion · round 2 · 89.5 (was 87.5)
A 18 · B 10 · C 11.5 · D 11 · E 10.5 · F 8.5 · G 9 · H 8 · I 3
**What moved:** help button added on every screen (+1); pain bars rebuilt as two rows of wide bars that pass the size rule (+1); pelvis close-up and chips on phone 4.
**Remaining top 3:**
1. Phone 2: pink, lilac, peach and mint answer tiles. Make them white with one selected style (colour must mean something; pink on "Endometriosis" is the cliché the research warns about).
2. Phone 3: date and greeting still sit on a photograph; the ring still says "tap a bar" where the number should be. Plain header; number in the ring.
3. Phone 5: date labels 10 px, one at 2.93:1 on lilac. 12 px, dark on light.

## 10 calm-premium · round 2 · 89.5 (was 86.5)
A 18.5 · B 9 · C 12 · D 11.5 · E 10 · F 8.5 · G 8.5 · H 8 · I 3.5
**What moved:** the bare digit row is now eleven round keys on an arc, each a proper target (+1.5); the face photograph is gone from Today and the numbers no longer sit on a photo (+1); the tab bar no longer covers content (+0.5).
**Remaining top 3:**
1. Phone 2 still has two questions on one screen. Split. (+1)
2. Phone 3: a still-life photograph remains at the top of the task screen, and keys on an arc are unfamiliar (0 and 10 sit lowest, 5 highest, which reads like a gauge). A plain two-row grid is safer for Farah; if the arc stays, test it.
3. "Edit" 24 px wide, urgent-help icon 22 px wide, chart digits 9–10 px. 44 px and 12 px. Add a profile entry.

## 01 apple-native · round 2 · 91 (was 88.5)
A 19 · B 10 · C 12 · D 11 · E 10.5 · F 8.5 · G 9 · H 8 · I 3
**What moved:** onboarding now one question per screen (+1); Samaritans and Shout added (+1); pelvis close-up with Front/Back; "Edit" now 41×44 (+0.5).
**Remaining top 3:**
1. Phone 3: the digits under the slider are still 30 px wide with no key shape, and a slider is the hardest control for an unsteady hand. Make the digits real 44 px keys (two rows) and keep the slider as an extra, or drop it.
2. Phone 3: 13 px still carries 191 characters; phone 6 is mostly 14 px. Raise to 16–17.
3. Phone 6 include switches 51×31: make the whole row the switch. Then add delight: this is still the plainest of the leaders (one photograph, no moment after saving).

## 02 records-trust · round 2 · 90 (was 87)
A 19 · B 10 · C 12 · D 11 · E 10.5 · F 8.5 · G 8.5 · H 8 · I 2.5
**What moved:** one question per screen (+1); Profile and Help both in the header (+1); Samaritans and Shout (+1); pelvis close-up.
**Went backwards:** the 0–10 control changed from large squares to one strip of 29 px cells (−0.5). Put the large squares back.
**Remaining top 3:**
1. Phone 3: restore 44 px number keys.
2. Phone 5: calendar digit on mid-blue is 4.3:1 at 11 px; "10 entries" link is 18 px high; phone 6 tick boxes 32 px. Fix all three.
3. Still looks like a website in a phone and has no warmth (I 2.5 of 4): a second photograph and one quiet milestone would help the owner's "fun" test.

## 03 report-first · round 2 · 87.5 (was 85.5)
A 18.5 · B 10 · C 11.5 · D 9.5 · E 10.5 · F 8.5 · G 8 · H 8 · I 3
**What moved:** one question per screen (+1); Samaritans and Shout (+1); pelvis close-up.
**Not done from round 1:** pain bars (27 px, pale grey on white), "Edit" 28×18, spaced capitals, 12 px blood tests page, low-contrast calendar digit.
**Remaining top 3:** those same items, in that order. The pain bars are the single biggest fault left in any direction.

## 11 soft-shapes · round 2 · 90.5 (was 87.5)
A 19 · B 10 · C 12 · D 12 · E 10 · F 8.5 · G 8 · H 8 · I 3
**What moved:** one question per screen (+1); one peach tint throughout instead of four header colours (+1); photograph removed from Today (+0.5); the largest number keys of any direction, four to a row; places as big two-column buttons (+0.5).
**Remaining top 3:**
1. Phone 1: the welcome content is taller than the phone (990 px in an 844 px screen), so the privacy line is cut at the bottom edge. Shorten the photograph.
2. Photographs: still no women. One believable woman on welcome (not beside a condition name) answers the owner's "real images" request.
3. Phones 5 and 6: chart digits 10 px to 12; include switches 51×31, make the row the switch; add a profile entry.
Note: Today is now a full screen of saturated peach. It passes contrast, but test it for glare with Farah-type users.

## 06 friendly-data · round 2 · 89.5 (was 86.5)
A 18 · B 10 · C 11.5 · D 11.5 · E 10 · F 8.5 · G 8.5 · H 8 · I 3.5
**What moved:** round radio marks for the pick-one question (+1); one teal main button everywhere (+1); number keys all one colour (+0.5); help on every screen (+0.5).
**Remaining top 3:**
1. Text size: 13 px carries 306 characters on Today and 495 on Evidence. Raise to 16–17.
2. Phone 3: remove the week strip with its tiny badges (or move to Evidence).
3. Include switches 51×31; show the after-save and error states.

## 04 flo-familiar · round 2 · 88.5 (was 84.5)
A 18 · B 10 · C 11.5 · D 11 · E 10 · F 8.5 · G 8.5 · H 8 · I 3
**What moved:** lilac now only on Today's header, the rest near-white (+0.5); question, then numbers, then Save in the right order (+0.5); help and profile on every screen (+1); chips wrap; nothing clipped (+1); pelvis close-up.
**Remaining top 3:**
1. Phone 3 still stacks week strip, circle, eleven keys, Save, "Good day" and an icon row. Drop the week strip and the circle (it now only repeats the question).
2. 13–14 px carries most of Today; raise to 16–17.
3. "See a sample report first" and "Good day, nothing to add" are 40 px high: 44. "Good day" is raspberry text with no button shape: give it an outline like the other directions.

## 05 editorial-photo · round 2 · 87.5 (was 83.5)
A 18 · B 10 · C 11.5 · D 10 · E 10 · F 8.5 · G 8.5 · H 8 · I 2.5
**What moved:** spaced capitals replaced with sentence case (+0.5); help and profile added (+1.5); chips wrap (+0.5); the friends photograph is off Today (+0.5); the grid keys kept.
**Went backwards:** the three photographs of different women are now a hand writing and bed linen. The direction's whole point was believable women (−0.5).
**Remaining top 3:**
1. Text size: 13 px carries 240 characters on Today, 400 on Evidence and 303 on blood tests. Raise to 16–17.
2. Phone 3 still opens with a photograph on the task screen. Move it to welcome or a milestone, and bring back a woman's portrait on welcome.
3. Phone 5 statement link is 20 px high; profile button 40 px: 44.

## 12 body-map · round 2 · 87.5 (was 86.5)
A 18.5 · B 9 · C 12 · D 10 · E 10 · F 8.5 · G 8.5 · H 8 · I 2.5
**What moved:** one question per onboarding screen (+1); the pelvis close-up is now on Today with labelled areas.
**Not done from round 1:** Today still asks where and how bad together, map first; the 0–10 digits are still bare and 29 px wide; white "6" on grey-blue still 4.28:1.
**Remaining top 3:**
1. Phone 3: number and Save first; "Show where" second. Make the digits 44 px keys.
2. Phone 4: the captions under the drawing run into each other ("your right Front your left your left Back your right" at 10.5 px). One caption per side, 12 px. Make the per-place 0–10 clearly optional.
3. Urgent-help icon 22 px wide; include switches; add profile.

---

# Round 3 (21:31)

Measured again in full; changes only.

- **10 calm-premium · 91.5 (was 89.5).** Onboarding now one question per screen (+1). Help is a labelled button and a profile button exists (+0.5). "Edit" and urgent-help targets fixed (+0.5). Arc keys and still-life kept as the direction's character and scored as they are. Left: 13 px on the doctor page; 11 px chart labels.
- **11 soft-shapes · 91 (was 90.5).** Help and profile added (+0.5). Left: a woman in a photograph; chart labels; switches.
- **01 apple-native · 90.5 (was 91).** The tappable digits were removed; Today is now a slider with minus and plus. Reaching 9 takes nine taps or a drag, so the "3 taps on a bad day" line drops (−1). A small photograph now sits beside "Your record" on Today (−0.5 for a photo on the task screen, +0.5 for a second believable photograph). Small targets all fixed (+0.5). **Fix: bring back number keys, 44 px, two rows, as 02, 06 and 07 have.** That alone returns it to about 92.
- **02 records-trust · 90.5 (was 90).** Large keys in two rows restored (+0.5).
- **07 wren-guides · 90.5 (no change).** The new milestone card has text on a photograph on Today (−0.5) but adds a photograph (+0.5). Give that text a solid backing or move the photograph to a milestone screen.
- **09 warm-companion · 90.5 (was 89.5).** Answer tiles are now white with one selected style (+1); date labels fixed (+0.5). New fault: on Evidence the white digits on the palest lilac squares are hard to read and the period drops sit on top of the digits (−0.5). Dark digits on pale squares; drops below the square.
- **08 japan-gentle · 89.5 (was 89).** Check-in now comes first and the calendar sits below (+0.5).
- **03 report-first · 89 (was 87.5).** Pain bars now have outlines and plus/minus buttons (+1); blood tests page text raised to 16 px (+0.5); calendar digit contrast fixed (+0.5); a photograph card was added to Today (−0.5). Bars are still 26 px wide.
- **12 body-map · 89 (was 87.5).** Number keys now sit in a two-row grid of full-size cells (+1); Help and profile added (+0.5). Map-first Today scored as it is.
- **06, 04, 05:** no measurable change since round 2.

## 13 zeeba-flagship · re-test 21:31 · 92.5 (no change)
The file was re-rendered but the eight items listed under "## 13" are all still present (measured: white "6" on `#8E8CE6` still 2.98:1 in four places; 13 px still carries 196 characters on Today and 396 on the doctor page; no reduced-motion rule in the file). The onboarding question text went up to 17 px, which is good. Score stays 92.5 until the listed fixes land.

## 13 zeeba-flagship · round 3 (21:33) · 94 (was 92.5)

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 20 | 9.5 | 11.5 | 12 | 12 | 10 | 9 | 6.5 | 3.5 |

**Fixed since round 1 (measured and looked at):**
- Welcome is now light, and the headline is clear of Wren (+1.5).
- Chart and grid digits: no failing contrast anywhere in the file (+1).
- 13 px is gone from Today; body text is 15 to 17 px on most screens (+0.5).
- Saved moment: the pain number is now one small line; the thank-you and Wren sit below it. Full marks on the red-line item (+1).
- Reminder ask now says "Your iPhone will ask you next." (+0.5).
- Emotional safety and onboarding groups are now at full marks (12 of 12, 10 of 10).

**New fault, and it is the one that matters:**
1. **Phone 6 (For my doctor), "4 · Pain and periods, September, day by day": the grid is broken.** The row labels ("Septem", "Period", "Highest pain", "Stopped me") are printed on top of each other and the cells have collapsed into two short rows. In round 1 this table rendered correctly. This is the page a GP reads, so it costs 2 points (untidy render, and the monthly view cannot be read). **Fix it and the score is 96.**

**What is left after that, in order:**
2. **A woman in a photograph** (welcome is a hand writing; the reading page is a still-life). +0.5.
3. **Phone 6 text:** 14 px carries 566 characters. Raise to 16. With item 4 this completes the text-size line. +0.5.
4. **Show three small things:** one phone at large text (200%); a reduced-motion note (the file has no `prefers-reduced-motion` rule and no stated behaviour); a dark sample, or a ruling that dark mode is out of scope. +1.5.
5. **Phone 4:** the word "Middle" is clipped inside its pill, and the last row of chips ("Somewhere else", "Nowhere in particular") sits partly under the Skip / Next bar. +0.5 (part of the tidy-render point).
6. **Phone 3:** Save sits mid-screen on Today but at the bottom on every other entry screen. +0.5.
7. **Phone 11:** "8:00 pm" should be "8pm" (NHS style). Unselected radio rings and arc-key outlines are still faint; aim for 3:1. +0.5 to +1.

With items 1 to 4 done it is at about 98.5. I will not mark it 100: the photographs and the faint outlines are real, if small.

- **Maya:** two taps, a quiet "Saved", nothing patronising. She would keep this.
- **Priya:** consent, "What we store", "Delete my record" and "never judges a result" answer her worries in the order she has them.
- **Farah:** clear error message, friendly return, big Save. The arc of numbers is still the one place to test with her.

## 13 zeeba-flagship · round 4 (21:35) · 93.5 (was 94)

A 20 · B 9.5 · C 11.5 · D 12 · E 12 · F 10 · G 9 · H 6 · I 3.5

**The month grid on phone 6 is still broken, in a new way.** The row labels are now readable (September, Period, Highest pain, Stopped me), but the data sits one row too high and the first cells hide behind the label column:
- the "6" (a pain number) is printed in the **Period** row;
- a tick (which belongs to "Stopped me") is printed in the **Highest pain** row;
- the **Stopped me** row is empty;
- the **September** row has no dates in it;
- an "8" is half hidden behind the label column on the left.

So a doctor reading it would see wrong information, which is worse than an untidy table (−0.5 on H2 compared with round 3). What it needs: a header row of dates (11 to 24), then three rows whose cells line up under those dates (drops in Period, numbers in Highest pain, ticks in Stopped me), with the first data cell starting to the right of the label column. Round 1's version of this table was correct; restoring that layout is the quickest route.

**Fixed since round 3:** the last row of chips on phone 4 now clears the Skip / Next bar.

**Still open (unchanged list):** "Middle" is still slightly clipped in its pill on phone 4; no woman in a photograph; 14 px carries 516 characters on the doctor page; large-text, reduced-motion and dark samples not shown; Save mid-screen on Today; "8:00 pm". Also new and small: Print, Show and Share on phone 6 have lost their button outlines, so they read as plain text; give them back a shape.

**Score when the grid is right: 96.** With a photograph of a woman, 16 px on the doctor page and the three samples: about 98.5.

## 13 zeeba-flagship · round 5 (21:37) · 96

| Group | A /20 | B /10 | C /12 | D /14 | E /12 | F /10 | G /10 | H /8 | I /4 |
|---|---|---|---|---|---|---|---|---|---|
| Score | 20 | 9.5 | 11.5 | 12 | 12 | 10 | 9.5 | 8 | 3.5 |

**The month grid on the doctor page is fixed and I checked it against the sample data:** dates 17 to 24 across the top; period drops on 18 to 23 with 19 and 20 filled (heavy); pain 9, 7, 8, 8, 9 on 17, 19, 21, 23, 24; "Stopped me" ticks on those same five days. All correct. Doctor-usefulness is back to 8 of 8.

**Why 96 and not higher (each line is a real, visible gap):**
| Lost | Line | What I see |
|---|---|---|
| 1.5 | D5, D7, D8 | No phone shown at large text; no reduced-motion rule or note; no dark sample. Half marks each (half more on D5 for 14 px carrying 527 characters on the doctor page). |
| 0.5 | D2 | Unselected radio rings and the arc keys' outlines are faint (under 3:1). |
| 0.5 | B5 | Save is mid-screen on Today and at the bottom on the other entry screens. |
| 0.5 | C2 | "8:00 pm" (NHS style is "8pm"). |
| 0.5 | G5 | Small render faults: the first date in the grid is clipped behind the label column (shows "6" for 16); "Middle" slightly clipped in its pill on phone 4; Print, Show and Share have no button shape. |
| 0.5 | I1 | Three photographs, none shows a woman (hands holding a phone, a blanket and mug, daffodils). The owner asked for real images of women. |

Fix all of these and it is 99.5 to 100 on this scorecard. The photograph point depends on the licensing rule in the spec (no free-stock faces near condition names), so a faceless welcome may be the right call for release; if so I would accept half marks there as the honest ceiling.

**One thing the scorecard does not measure:** the arc of number keys. It passes every rule (size, contrast, tap alternative), but 0 and 10 are the lowest keys and 5 is the highest, which reads as a dial. Test it with five low-confidence users against a plain two-row grid before building it.

---

# Final pass (21:41 to 21:45)

## 13 zeeba-flagship · final · 98
A 20 · B 9.5 · C 12 · D 13.5 · E 12 · F 10 · G 10 · H 8 · I 3 (17 phones)

Confirmed fixed, by measurement and by eye: the day-by-day grid (dates 17 to 24, drops, numbers and ticks in the right cells, checked against the sample data); Print, Show and Share have button shapes; phone 4 is one large close-up with readable labels and a Front / Back switch; "8pm"; no text under 12 px apart from 2 characters; 14 px now a minor share; a large-text phone (15), a dark sample (16), a reduced-motion rule and note; a plain two-row number pad (17) for comparison.

The 2 points not given:
- **0.5 · B5:** Save is mid-screen on Today and at the bottom on other entry screens.
- **0.5 · D2:** unselected radio rings and number-key outlines are faint (under 3:1).
- **1 · I1 and I4:** three photographs, none of a woman (hands with a phone, blanket and mug, daffodils), which also limits the warmth the owner asked for. If faceless photography is the release rule, half of this is the honest ceiling.
- Small, not scored: in the dark sample Wren's picture touches the greeting text; on the large-text phone the number list needs a scroll to reach 6 to 10 before Save (acceptable at 200%, but show that Save stays pinned, as it does).

## 01 to 12 · final scores (script re-measure of every phone, plus a look at Today, Evidence and For my doctor in each)

| Direction | Round 3 | Final | What changed |
|---|---|---|---|
| 01 apple-native | 90.5 | 92 | Number keys are back (eleven round keys, two rows); every target 44 px; no failing contrast |
| 02 records-trust | 90.5 | 91.5 | Separate square keys; small link and contrast faults fixed |
| 03 report-first | 89 | 89.5 | Text raised; bars still drawn narrow (plus and minus help) |
| 04 flo-familiar | 88.5 | 89.5 | Week strip removed; 13 px down to 58 characters on Today |
| 05 editorial-photo | 87.5 | 89 | Photograph removed from Today; welcome text no longer fails contrast |
| 06 friendly-data | 89.5 | 90.5 | Week strip removed; Today text raised |
| 07 wren-guides | 90.5 | 91.5 | 14 px text raised to 15 and above throughout |
| 08 japan-gentle | 89.5 | 90 | 14 px removed; chart digits now 12 px or more |
| 09 warm-companion | 90.5 | 91 | Evidence calendar digits now dark and large, drops clear of the digits |
| 10 calm-premium | 91.5 | 91.5 | No net change (include switches measured at 51×31 again) |
| 11 soft-shapes | 91 | 91 | No measurable change |
| 12 body-map | 89 | 89 | No measurable change |

## Companion sheets (script run only; not scored)

- **13b colourways:** the script could not measure it (the phones sit in separate frames), so I looked at the first rows instead. It is copied from an older 13: the day-by-day grid still clips its first date (shows "6" for 16) and Print, Show and Share have no button shape. Re-copy from the current 13. The sheet prints its own contrast figures; I did not verify them.
- **13c first run (12 phones):** no failing contrast, no small targets. 12 px text on phones 3 and 4 (32 and 22 characters); 14 px carries 127 characters on phone 4. The chip "Irregular or missing periods" is fine as her own choice; make sure the app never applies "irregular" to her record.
- **13d check-in (12 phones):** phone 8 has a 0 to 10 strip of 31 px digits, unlike the 44 px keys elsewhere: use the same keys. "Edit" and "No" are 42 px wide. Phone 12 says "We don't predict anything": NHS style is "do not".
- **13e doctor report (6 phones):** "All" is 38 px wide. 14 px carries 161 and 177 characters on phones 1 and 6; raise to 16. No failing contrast.
