# Legal wording check of the mockups

Checked 13 Nov 2026 against `../research/02-legal-uk.md` rules 8.1 (numbered R1 to R25 below) and 9.2(e). I am not a lawyer. This is a wording check for the designers, for a solicitor to confirm. I read the visible text of each HTML file and looked at the whole-row render.

Status: COMPLETE for all twelve directions (01 to 12). Order below is the order checked: 01, 02, 04, 05, 07, 08, 10, 11, 06, 12, 03, 09. The "Common faults" list is at the end. Several files were still being edited while I read them, so re-check any direction changed after this pass.

Key: **RED** = change before anyone outside sees it. **AMBER** = change, or get a solicitor's yes. Things that are fine are not listed.

## Companion sheets (final)

Checked 13 Nov 2026 against research `02-legal-uk.md` rules 8.1 and 9.2 to 9.4. Files as saved 21:40 to 21:45: `13c-flagship-first-run`, `13d-flagship-check-in`, `13e-flagship-doctor-report`, `13g-flagship-store-frames`, and phones 8, 13 and 14 of `13-zeeba-flagship`. I read the visible text of each file and looked at each render. `13f-flagship-evidence` was added afterwards and has its own table below. `13b` was not in the request and is not checked. I am not a lawyer.

**Two things the lead asked me to confirm**
- **Sign-up asks nothing about health before consent: yes.** 13c phone 5 asks only how to make the account and says "Next, we ask before storing any health information." The three intro cards before it show labelled EXAMPLE and SAMPLE data, not hers. Consent is phone 6. Her name and every health question come after it. "Not now: you can look around, but nothing you enter is saved" tells her what refusing means.
- **"Share from my phone" describes no hosted link: yes.** 13e phone 5 reads "Share from my phone · You choose who. Zeeba sends nothing itself." No link wording anywhere in 13e. (Direction 02 was the only file with "Share a link"; not re-checked here.)

**Per file**

| File | Result |
|---|---|
| 13c first run | Clear, apart from two light-amber "why we ask" lines below. Faceless photos only |
| 13d check-in | **Five amber rows.** The question sets are fine; several "why we ask" lines name a condition's signs beside her answer |
| 13e doctor report | Clear on wording. One point for the solicitor (the PMOS sample page) and two light-amber lines |
| 13g store frames | Headlines clear. One light-amber line on frame 6 |
| 13 flagship, phone 8 consent | Clear as a design. Two conditions before release |
| 13 flagship, phone 13 help and profile | **Clear** |
| 13 flagship, phone 14 reading pages (both) | Clear as a design. Clinician and source checks still needed |

**Everything amber or red**

| File | Phone or frame | Exact text | Light | Why | Replacement |
|---|---|---|---|---|---|
| 13d | 7 (endometriosis set) | "Why we ask. Pain when you pee around your period is **one of the signs NICE lists**." and the same line for "poo" | **AMBER** | This puts a diagnostic sign and her own answer on the same screen, in a set shown only because she chose endometriosis. That is the join the reading page was built to avoid (research 9.2 rule 3; MHRA: "ticks against criteria") | "Why we ask. Doctors often ask about this." Keep the NICE wording on the reading page only |
| 13d | 8 (PMOS set) | "Why we ask. Spots and oily skin **can be part of PCOS (PMOS)**." | **AMBER** | Same: a feature of the condition named beside her answer | "Why we ask. Doctors often ask about skin." |
| 13d | 3 | After she taps Heavy: four tick rows, then "**These are the signs the NHS uses for a heavy period.**" | **AMBER** | She is ticking her day against published criteria for heavy periods. The questions are fine as diary facts; the label turns them into a checklist | Drop the sentence. Heading: "Did any of these happen?" is enough. Never show a count of ticks or say "this counts as heavy" |
| 13d | 4 | "Why we ask. When symptoms get in the way of daily life, **doctors are told to refer you**." | **AMBER** | A statement of what her doctor must do, shown beside her answer. It reads as advice about her case, and it overstates the guidance (not verified at source) | "Why we ask. Doctors ask how symptoms affect daily life." |
| 13d | 9 | "Mood check: 4 short questions · PHQ-4 official wording goes here. A doctor reads your answers, the app doesn't." | **AMBER** | PHQ-4 is a scored screening questionnaire. Storing her four answers is storage. Adding them up, showing a total, a band or a cut-off is the scored-questionnaire case MHRA treats as needing user studies or device status. Licence to reuse the wording not checked | Store and print the four answers only. No total, no band, no colour, no message that depends on the answers. Keep the fixed "Need to talk to someone now?" row. Confirm reuse terms. Solicitor and clinician to confirm |
| 13d | 1 | "Why we ask. The worst point of the day is easier to remember, **and doctors trust it more than an average**." | AMBER (light) | Unsupported factual claim | "Why we ask. The worst point of the day is easier to remember than an average." |
| 13d | 3 | "Why we ask. So your report can show **if pain follows your period**." | AMBER (light) | Promises an interpretation; the report only shows the two side by side | "So your report can show pain days and period days side by side." |
| 13d | 10 | "Why we ask. You are the best judge of this. **The guideline says your own view counts.**" | AMBER (light) | Unsourced claim about a guideline, in the PMOS set | "Why we ask. You are the best judge of this." The caption "never added into a score" is right and must stay true |
| 13d | 7, 9, 10, 12 | Questions on pain during sex, mood, body hair, "trying for a baby", family history | AMBER (consent scope) | These are further sensitive kinds of data (sex life, mental health, relatives' health). The consent list says "symptoms" | Add one bullet to the consent list: "mood, skin and hair, sex and fertility, and family history, if you choose to answer". Add relatives' health to the DPIA. The "You can turn this question off" line on the sex question is good |
| 13d | 8 | "Because you told us PCOS, these come first. It does not change what Zeeba tells you." | OK | Honest and limited to question order. This is the wording that keeps tailoring safe | Use the same line on the endometriosis set |
| 13c | 10 | "Why we ask. **Doctors are told to ask** what matters most to you." (also 13e phone 3) | AMBER (light) | Unsourced claim about guidance | "Doctors often ask what matters most to you." |
| 13c | 10 | Tile "Trying for a baby" | OK, with a rule | Fine as her priority. The app must never go on to fertile days, ovulation or timing: that is "control of conception", a device purpose | Keep "Period dates · We don't predict anything." (13d phone 12) |
| 13e | 6 | Sample PMOS page: period gaps (41, 67, 38 days), skin days, testosterone and SHBG with the lab's range and her tick, body hair check, mood days, on one page | **AMBER (solicitor)** | Every item is her own entry, unchanged, and nothing is scored or commented on. But the page gathers the features doctors use for PMOS on to one sheet because she said PCOS. MHRA warns that "features that enhance the data presented" can cross the line | Keep section titles neutral (they are). Same section order for every user, with empty sections left out. Never title the page or a group "PCOS features". Ask the solicitor (question 14 in research 9.5 covers this) |
| 13e | 6 | Phone footer "Recorded by the patient. Not a clinical record. Zeeba shows what you typed and never judges a result." | OK | The short form is fine on the phone; the PDF footer has the full line | none |
| 13e | 2 | "Family history · **Doctors are told to ask** about close relatives" | AMBER (light) | Unsourced at source (NICE page blocked) | "Doctors often ask about close relatives." |
| 13e | PDF pages 1 to 3 | Title "My symptom record", "recorded by me, day by day", "counts of my own entries", "Filled in by me", "as I remember it", "It does not compare, colour or comment on them", full footer on every page | **Clear** | Reads as her record throughout. No letterhead, no Zeeba branding that could look like a clinic | Black cells for "7 or above" shade her own number and are explained in the key: fine |
| 13e | PDF page 3 | "What I've been told before · Who: GP / not recorded" | OK | Role only | Keep the "Who" column to a role picker, not a name |
| 13g | 6 | "Made for women **living with** endometriosis or PCOS." | AMBER (light) | Leaves out the woman with no diagnosis, who is in the fixed purpose and is an onboarding choice. Naming two diseases is acceptable for a diary but is the phrase a regulator would read first | "For women recording period pain, pelvic pain, endometriosis or PCOS symptoms, with or without a diagnosis." Then the same safe sentence |
| 13g | 2 | "One number a day. Two taps." | OK if true | Apple 2.3.7 bars unverifiable claims; this one is checkable | The shipped check-in must save in two taps |
| 13g | 1, 3, 4, 5, 6 | "Your symptoms, on the record." "Show exactly where it hurts." "See what it adds up to." "One clear page for your appointment." "Private to your account. No adverts." | **Clear** | No medical claim, no claim about the doctor, no "diagnose, detect, track your condition" (CAP 12.1; research 9.2(e)) | In the store **description**, add Google's required sentence and "Talk to a doctor before making medical decisions." |
| 13g | all | Frames show sample data and a stand-in photo | Note | Store screenshots must match the shipped app (Apple 2.3) | Re-shoot from the real build; replace the stand-in photo |
| 13 | 8 | "Zeeba Health is run by **[legal company name]**, the data controller." | AMBER until filled | Placeholder is in the right place. Cannot ship as a placeholder | Owner supplies the legal name |
| 13 | 8 | "I confirm I am 18 or over." | Policy change | Privacy page and DPIA say 16 | Change both; bump `CONSENT_VERSION` |
| 13 | 14, page 1 | "NICE tells doctors to suspect endometriosis when someone has one or more of a list of symptoms, such as ..." | AMBER until checked | My paraphrase from a search result; NG73 not opened at source | Check against NG73 1.2.1; clinician approves |
| 13 | 14, page 2 | PMOS page: NHS symptoms, "at least two of these three", tests, "only if you are over 18" | Clear as a design | Matches research 9.2(a). Two sentences from the draft were dropped | Restore "These symptoms are common and have many causes." and "one or the other, not both" after the scan or AMH line. Clinician approves |
| 13 | 14 | Two tabs "Endometriosis · PCOS (PMOS)" | Rule | Same tab must open first for every user, whatever she chose in onboarding | State this in the build notes |

**Clear without conditions:** 13c phones 1 to 9, 11 and 12; 13d phones 2, 5, 6, 11 and 12; 13e phones 1, 3 (apart from the one line), 4 and 5 and the three PDF pages; 13g headlines; flagship phone 13.

### 13f-flagship-evidence.html (the whole Evidence tab, 12 phones): added at the lead's request

Search for the never-use phrases: clean. Render: one hue for her numbers, rust for period drops, teal bars for tiredness on the sample page; no colour that grades, no arrows, no faces.

| Phone | Exact text or device | Light | Why | Replacement or rule |
|---|---|---|---|---|
| 1, 4, 5, 6, 8, 12 | Statement "Symptoms recorded on 10 of the last 28 days", entries behind each number, one entry with edit and delete, body figure with day counts, "This counts what is in your record. It says nothing about your health.", day one with "no rush" | **Clear** | Counts, tap-through, her words unchanged | These are the model for research rules R4 and R5 |
| 2 | "**What you noted most** · Days each word is in your notes, of 10." Bars: Sharp 5, Squeezing 5, Legs 4, Tired 3, Dizzy 3 | **AMBER** | Ranking by her own count is fine. The risk is how the words are found. Pulling words out of her free text means the app decides which words matter and reads meaning into her notes ("tired" from "very tired", "legs" from "down my legs"). If that is done with a language model it is processing "using AI", which MHRA's test treats as high functionality. Even with plain matching, a fixed list of symptom words chosen by the app is a quiet selection step, and it can miscount | Safest: count the chips she tapped under "What was it like?" (Cramping, Sharp or stabbing, Dull ache, Bloated) and call the card "What you chose most". If free-text counting stays: exact whole-word matching only, no AI, the word list published in Help, every bar opens the notes with the word highlighted, and the sub-line "Counted from the exact words in your notes." Never rank by anything but her count |
| 3 | "July 4 days, August 4, September 10. Highest number each month is underneath." Three bars, with "highest 6 / highest 7 / highest 9" | OK, with a rule | A count by month with no trend word, arrow or comparison. The eye sees a rise, and that is hers to see. Two cautions: more entries can mean more recording, not more symptoms; and her record began on 26 June, so the months are not equal | Keep the header as "Symptoms **recorded** on 18 days". Add under the chart: "Days you recorded. Your record began on 26 June." Never add "up", "more than last month", a line of best fit or a percentage change |
| 7 | "**Nothing recorded is not the same as a good day.** Zeeba only knows what you record, and your report says so." Rows: Symptoms recorded 10 days, "Good day" recorded 0 days, Nothing recorded 18 days | **Clear. Best wording of this point in the whole set** | It stops an empty day being read as a well day by her or her doctor | Use this sentence wherever the 18 days appear |
| 9 | "Questions you could ask your GP · The same list for everyone. Tick any you want on your report." Seven questions, seven empty boxes | **Clear** | Fixed list, referral advice, nothing pre-ticked (research 9.2(b)) | The boxes must start empty for every user and never be suggested from her record |
| 10 | "That is everything from your record." then a rule, then "Reading · The same for everyone. It does not use your results." | **Clear** | The plainest separation of her data from the reading in any file | Copy this divider and sentence to every direction |
| 11 | SAMPLE Priya, 28: headline "4 periods recorded since 2 April. 41, 67 and 38 days between starts."; tiredness bars "Recorded on 28 of 28 days. Highest 9."; "Spots: July 12 days, August 9, September 14."; "Hair check, 1 Sep: 'a little' thinner."; "Low mood: 6 of 28 days. Slept badly: 9 nights. Woke still tired: 11." | **AMBER (solicitor), same point as 13e phone 6** | Every line is a count or her own answer, and the page never says "irregular", "long", "raised" or anything about PMOS. That is right. But the headline and the cards are chosen because she said PCOS, and together they show the features doctors use for it | Keep exactly this neutral wording. The card set for each onboarding answer must be fixed and documented, never picked from what she records. Never use "irregular", "missed", "late", "long cycle", "excess" or "thinning" as the app's own words (her quoted answer "a little" is fine). No average cycle length and no "usual range" |
| 11 | Sample label "SAMPLE · PRIYA, 28" and the caption "every number here is invented" | OK | Clear that it is not a real record | none |

Result for 13f: **clear apart from "What you noted most" (phone 2)**, plus the standing solicitor question on the PMOS page (phone 11).

### Updated verdict for the owner (three lines)

1. **Clear:** the flagship and its sheets keep to the safe side of the medical-device line as I read the MHRA guidance: no score, likelihood or condition match, blood results shown as typed with no judgement, a reading page that is the same for everyone, nothing health-related asked before consent, sharing only from her own phone, and a printed report that reads as her own record on every page.
2. **Still to fix, by the team:** take the condition "signs" out of the check-in's "why we ask" lines (13d), keep the mood questionnaire unscored, count tapped chips rather than words mined from her notes (13f), widen the consent list to cover mood, sex, fertility and family history, fill in the legal controller name, move the age to 18 in the privacy page and DPIA, soften frame 6 of the store listing, and replace every stand-in photograph before release.
3. **For a solicitor and a clinician:** a solicitor confirms the design is outside the Medical Devices Regulations (including Northern Ireland, the tailored question sets, the PMOS report page and the unscored mood questions) and signs off the consent wording, 18+ and photo releases; a clinician approves both reading pages, the check-in questions and the help numbers.

---

## Final check (round 3)

Checked 13 Nov 2026, after the designers' three rounds. Files as saved at 21:25 to 21:28. Method: the visible text of every file was searched for the common-faults and never-use phrases ("or worse", "worst 9", "worst was", "how bad", "abnormal", "risk", "detect", "diagnos" outside the "can't diagnose" line, "predict", "score", "match", "normal", "in seconds", "Only you", "ever", "Share link", "without symptoms", "had symptoms", "none helped", "fell in or next", "her number", "clinic's", "%"), and each whole-row render was looked at for faces beside condition names and for colour on results. I am not a lawyer.

**Search result: none of the never-use phrases is left in any of the thirteen files**, apart from the two rows marked below. All twelve directions now use one pain-and-period count ("3 of your 10 symptom days were also period days"), "7 out of 10 or above", "highest", "days with nothing recorded", "in my words", "Add to your record", the full report label with dates and "Not checked by a clinician", "It does not use your results" beside the reading link, and "Your record is private to your account. No adverts." No render shows a condition name on or beside a face. No render shows colour, a box or a flag on a blood result.

| File | Still amber or red | Replacement |
|---|---|---|
| 01 Apple Health native | Phone 1: full-face portrait, captioned "stand-in, not for release". AMBER only as a reminder: cannot ship. Phone 3: small photo of two people beside "Your record · 28 days on your record". AMBER (light): recognisable people next to "your record" | Faceless or commissioned photo before release. On phone 3 use a still life |
| 02 Records you can trust | Phone 6: "**Share a link**". AMBER: a hosted link is new processing, not in the DPIA or privacy page. Phone 1: face, captioned stand-in | "Share" (the PDF from her phone). Faceless or commissioned photo before release |
| 03 Report first | **Clear.** Welcome is now faceless | |
| 04 Already familiar | Phone 1: full-face portrait, captioned "stand-in" (the caption lacks "not for release"). Cannot ship | Add "not for release"; faceless or commissioned before release |
| 05 Real women, bold type | **Clear** as drawn (welcome is now hands and a notebook). Note: the direction's name and idea promise portraits of real women; that needs the commissioned shoot with releases | |
| 06 Friendly data | Phone 1: full-face portrait, captioned "stand-in" (lacks "not for release"). The symptom icons around the face are gone. Cannot ship | As 04 |
| 07 Wren guides you | Phone 1: face, captioned stand-in, not for release. Phone 3: "28 days on your record" printed over a photo with a woman in it. AMBER (light) | Put the text on a plain card or use a still life |
| 08 Gentle and tidy | Phone 1: face, captioned stand-in, not for release. Phone 6 footnote "* Sample placement" on the month grid is fine for a mockup; the real grid must show only her entries | Faceless or commissioned before release |
| 09 Warm companion | Phone 1: two faces, captioned stand-in, not for release; chip still says "Private to you". AMBER (light). Phone 7: new row "Who ordered it and when · for example: GP, 3 September 2026". AMBER (light): keep it to a role, not a clinician's name | "Private to your account". Hint text: "for example: GP" and no free-text name prompt |
| 10 Calm and premium | Phone 1: full-face portrait, captioned stand-in. Cannot ship. The totals are now off the photo: fixed | Faceless or commissioned before release |
| 11 Soft and reassuring | **Clear.** Faceless throughout | |
| 12 The body tells it | **Clear.** Welcome is now faceless. "How bad was it at its worst?" is a question to her and is fine | |

Still true of every direction: these are mockups, and the photographs are free-stock stand-ins. Nothing with a recognisable person may be released until the photo question (research 9.4) is settled.

### Flagship: 13-zeeba-flagship.html (14 phones)

`14-flagship-journey.html` did not exist when this pass ran. The consent screen, reading page, help page, reminder ask and profile list are all in file 13 (phones 8 to 14), so they are checked here. If a separate file 14 appears, it needs its own check.

Search: clean. Render: faceless photo on welcome; still life on the reading page; no colour on results; no face anywhere.

| Phone | Finding | Light | Replacement or action |
|---|---|---|---|
| 1 to 7 | Welcome, onboarding, Today, Where, Evidence, Doctor, Blood tests | **Clear** | "Symptoms recorded on 10 of the last 28 days" is the most accurate form of the statement; use it in every direction |
| 3 | Footer adds "Need to talk to someone now? Samaritans 116 123 · text SHOUT to 85258" | OK | Same for everyone, so it is signposting. A clinician should approve the numbers card (the caption already says so) |
| 8 Consent | Wording follows research 9.3: five kinds of data named, a clear "I agree" statement, two separate empty boxes, withdrawal explained, privacy link, 18 or over | **Good, with three gaps** | see next three rows |
| 8 | **The controller is not named.** The caption says the legal name "sits in the policy until the owner confirms". ICO guidance says a consent request must name the organisation relying on it | AMBER (RED to ship) | Add a line now with a placeholder: "[Legal name] is responsible for your information." This is an owner-only item already on the launch list |
| 8 | "Who sees it. It is private to your account." | AMBER (light) | Add: "The companies that store it for us may not use it for anything else." Say where it is kept only when the hosting and agreements are confirmed |
| 8 | "Not now" has no explanation | AMBER (light) | Add under the boxes: "Zeeba cannot keep a record for you without this." |
| 8, 13 | "Delete my record" (consent text and profile list). The live app and privacy page say "Delete account". Apple 5.1.1(v) requires **account** deletion in the app | AMBER | One label everywhere: "Delete my account and record" |
| 8 | "I confirm I am 18 or over." | OK, but it changes policy | The privacy page and DPIA currently say 16. If the owner accepts 18, change both, and bump `CONSENT_VERSION` |
| 9 Saved | "Thank you for recording today. That is all you need to do." Same whatever the number; no confetti | **Clear** | |
| 10 Bad day | "Only the number. Everything else can wait." A "Bad day" button on the lock screen | OK | The lock-screen label is visible to others. Offer it as a choice she switches on |
| 11 Reminder | "A reminder never says anything about your health." Lock-screen text "Your evening check-in is ready." Asked once, after the first save | **Clear** | A reminder she sets herself is not marketing. Never use this channel for promotions without separate consent (PECR) |
| 12 Error | "Your entry is safe ... Kept on this phone. Nothing is lost." | OK | True only while the offline outbox works as described; keep it true |
| 13 Help and profile | "The same for everyone. Zeeba does not read your entries to show this." Rows: What we store, Download my record, Delete my record, Less Wren, Make a complaint | **Good** | Add a "Privacy policy" row. Rename the delete row (above). "Make a complaint" meets the 2025 Act duty; the page behind it needs the 30-day acknowledgement line from research 9.3 |
| 14 Reading page | "Reading · 1 of 2 · the same for everyone". "General information. It is not about you, and the app has not looked at your records." Sources and review date named. No ticks, no counts, nothing from her record. "Open my record" is one plain button at the end | **Clear as a design.** This is the green pattern from research 9.2(a) | Four conditions before release, next rows |
| 14 | The NICE sentence is my paraphrase from a search result; nice.org.uk could not be opened | AMBER | Check NG73 recommendation 1.2.1 at source and have a clinician approve the page (the caption says so) |
| 14 | Page order "1 of 2" | Rule | The order must be the same for every user. It must not open on the page that matches her onboarding answer, and Zeeba must not send her to it because of what she recorded |
| 14 | Source names are text only | Minor | Make "NHS" and "NICE NG73" tappable links |
| 14 | Page 2 of 2 (PMOS, previously PCOS) is not drawn | Not checked | Needs the same check when it exists |

### Verdict for the owner (three lines)

1. **Clear:** every design now stays on the safe side of the medical-device line as I read the MHRA guidance: no score, no likelihood, no match to a condition, no judging of blood results, only counts of what she recorded, a separate reading page that is the same for everyone, and a report clearly marked as her own record.
2. **Must be fixed before release, not a legal question:** no photograph of a recognisable woman may ship until photos are faceless or commissioned with signed releases; the consent screen must name the legal controller; "Share a link" (02) must go or be built with safeguards; the age (18) and the delete wording must match the privacy page.
3. **A solicitor must still confirm:** that this diary-and-counts design is outside the Medical Devices Regulations (including the Northern Ireland position, which I could not read at source), that "Record strength" and the reading page with its "Open my record" button stay outside too, the consent and 18+ wording, and the photo release; and a clinician must approve the reading pages and the help numbers.

---

*(The first-pass check from earlier in the evening follows. It describes the files before the designers' fixes and is kept for the record.)*

## A. Answers to the lead's special questions (apply to every direction)

**A1. Onboarding choice "Endometriosis / PCOS / Both / I don't have a name for it yet": safe, with conditions.**
Asking her what she wants to keep a record about is her own statement, stored without change (MHRA [C] task A). Using it to choose which diary questions come first is "processes user instruction to show fixed content" (task C) as long as each answer leads to a fixed set of questions that is the same for everyone who picks it. It stays safe only if:
- The app never tells her anything back because of the answer (no "women with endometriosis often...", no tailored education page pushed at her, no different charts or statements).
- The question is about her words, not a finding. Good: "What brings you here?" with "Use your own words for it" (04 has this). 
- "Has a doctor told you that you have it?" is fine as a fact she reports. But the second option "Not yet, I'm waiting for answers" presumes she has the condition ("not yet"). **AMBER.** Replace with: "No, or not yet".
- "Why we ask. So we ask the questions that fit you first." is fine. Safer and clearer: "Why we ask. It decides which check-in questions come first. It does not change what Zeeba tells you. You can change it any time."
- This answer is health data. The consent screen must come **before** this question (project rule: consent, then onboarding; ICO explicit consent, R14). None of the mockups shows consent, so the flow note should say where it sits.
- Never reuse the answer in marketing, analytics or the store (Apple 5.1.3, R17).
- Naming: the NHS now titles it "Polyendocrine metabolic ovarian syndrome (PMOS)", "used to be called PCOS". Suggested label: "PMOS (used to be called PCOS)". "PCOS, now also called PMOS" is acceptable.

**A2. Record strength.** Safe as drawn where it says "5 of 7 parts of your record filled" and lists the parts by the app's own section names. It must stay: a count of parts, no percentage, no colour that grades (a single-colour ring is fine), no condition anywhere near it, and every part tappable (R4, R5, 9.2(c)). The word "strength" is the weak point: next to a condition name it would read as strength of evidence for that condition. Keep the sub-line "parts of your record filled" always visible with it. "Make your record stronger" is acceptable for the same reason; "Add to your record" is safer.

**A3. Evidence statements.** "7 of those at 7/10 or worse" appears in every direction. **AMBER (light).** "Worse" is a judgement word (R6, 9.2(e) phrase 8) even though here it only means a higher number on her own scale. Replace everywhere with "**at 7 out of 10 or above**" (tile label: "Days at 7 or above"). "Highest number" is good. "Worst 6 / worst 9" in summaries: replace with "highest 6 / highest 9". The 0 to 10 scale label "10 = worst pain" is her own rating scale and is fine.

**A4. Pain colour bands (1 to 3, 4 to 6, 7 to 10 in one hue, light to dark).** Fine. It shades her own number, is labelled in a legend, and is not red/amber/green. Do not use this banding on anything the app works out, and never on blood results.

**A5. Blood test screen.** The pattern used (her number, "Lab's range, as you copied it", her own tick "My lab marked this outside its range", SAMPLE label, "never judges it") is the green pattern from 9.2(d). Keep results in plain ink. See per-file notes for any colour.

**A6. "What doctors look for" link.** Safe as a plain link labelled "A reading page, the same for everyone". Keep it in its own "Reading" group, below her data, never inside a result card or beside a count. On the blood test screen add: "It does not use your results." Do not place it inside the "my record" row of tiles (see 04).

**A7. Faces.** A recognisable woman on the welcome screen of an app that is only about endometriosis and PMOS is read as "a woman with this". No condition name sits beside a face in 01, 02 or 04, which is right. But the photos are free-stock stand-ins (04 says Pexels). Pexels terms forbid portraying a recognisable person "as suffering from ... a physical or mental ailment" and Unsplash gives no model release. **AMBER for the mockups, RED for shipping**: the shipped app needs faceless images or a commissioned shoot with a release (research 9.4). Every mockup should carry a note "Photo is a stand-in. Not for release."

**A8. Headline claims.** "A record your doctor can read in seconds" is an objective claim about what a doctor will do. **AMBER.** Apple 2.3.7 bars "unverifiable product claims" in store text and CAP 12.1 wants evidence for objective claims. Replace with a claim about the record, not the doctor: "A minute a day builds a clear, dated record to take to your doctor." "One clear page to hand your doctor" is fine.

**A9. Privacy promise on the welcome screen.** "Only you see your record." **AMBER.** Not literally true: service providers store and carry it (privacy page). Replace with "Your record is private to your account." "No adverts, ever" is fine only if the owner is content to be held to "ever"; "No adverts." is safer.

**A10. The report label.** All three have "Recorded by the patient. Not a clinical record. Zeeba can't diagnose." Good. On the PDF itself use the full line on every page: "Recorded by the patient in Zeeba Health, [date] to [date]. Not a clinical record. Not checked by a clinician." (R13)

**A11. Footer.** "Zeeba can't diagnose." is present on Today, Evidence, Doctor and Blood tests in all three. Good. Fuller line for at least one place per screen group: "Zeeba keeps your own record. It can't diagnose and it is not medical advice. Talk to a doctor before making medical decisions." (R12, Apple 1.4.1). 01 and 02 have this on the blood test screen; 04 does not.

---

## 01 Apple Health native

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: woman looking at the camera, full face | AMBER (RED to ship) | Recognisable face in a condition-specific app; stand-in stock | R20, R21, A7 | Faceless crop or commissioned photo; add "stand-in" note to the caption |
| 1 | "Only you see your record. No adverts, ever." | AMBER | Not literally true; "ever" is a binding promise | R18, A9 | "Your record is private to your account. No adverts." |
| 2 | "Not yet, I'm waiting for answers" | AMBER | Presumes she has the condition | R1, A1 | "No, or not yet" |
| 2 | "Why we ask. So we ask the questions that fit you first." | OK, could be safer | Should say the answer changes question order only | A1 | "It decides which check-in questions come first. It does not change what Zeeba tells you." |
| 5, 6 | "7 of those at 7/10 or worse"; tile "days at 7/10 or worse" | AMBER (light) | Judgement word | R6, A3 | "at 7 out of 10 or above"; "days at 7 or above" |
| 5 | "Make your record stronger" + "Add your last blood test" | AMBER (light) | Could read as advice to have a test | R9, A2 | "Add to your record" + "Add a blood test result, if you have one" |
| 5 | "What doctors look for · From NHS and NICE guidance" in a Reading group at the bottom | OK | Separate group, labelled | R3, A6 | Add the sub-line "The same for everyone" here too (only the GP questions row has it) |
| 6 | Record strength ring "5", ticks on "Pain, Where, Periods, Medicines, History" | OK | Counts parts of the record; ticks are on the app's sections, not on criteria | R2, A2 | Keep ticks only here. Never reuse this tick style on the reading page |
| 6 | "Recorded by the patient. Not a clinical record. Zeeba can't diagnose." | OK, add | Missing dates and "not checked by a clinician" on the printed page | R13, A10 | See A10 |
| 7 | Result numbers, ranges, tick | OK | Plain ink, her own tick, SAMPLE label, "never judges it" | R7 | Add under the reading link: "It does not use your results." |

Missing: consent screen position (A1); "stand-in photo" note; nothing else.

## 02 Records you can trust

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| All | NHS-app-like layout in green, "Help" top right, lozenge-shaped buttons | AMBER (light) | The band says NHS blue and logo were avoided, which is right. Keep clear of any NHS look-alike mark or "NHS" in the header | R19 | No change if no lozenge logo is added. Do not describe it in the store as "NHS style" |
| 1 | Photo: woman on a sofa, face visible | AMBER (RED to ship) | As A7 | R20, R21 | Faceless or commissioned; stand-in note |
| 1 | "Only you see your record. No adverts, ever." | AMBER | As A9 | R18 | "Your record is private to your account. No adverts." |
| 2 | "Not yet, I'm waiting for answers" | AMBER | As A1 | R1 | "No, or not yet" |
| 5, 6 | "7 of those at 7/10 or worse"; row "Days at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above"; "Days at 7 or above" |
| 5 | "Make your record stronger" + "Add your last blood test" | AMBER (light) | As 01 | R9 | As 01 |
| 6 | "SUMMARY FOR YOUR VISIT" header in a green panel | OK | Reads as her summary, not a clinic letter | R13 | Keep "Recorded by the patient" visible without scrolling if possible; it is the line that stops this page looking like an official record |
| 6 | "Record strength · 5 of 7 parts of your record filled. Still to add: blood tests, your questions for today." | OK | Counts parts only | A2 | none |
| 7 | "Haemoglobin (FBC)" and "Ferritin" titles in green, with a chevron | OK | Green is this direction's "things you tap" colour on both rows, not a grade | R6, R7 | Make sure the title colour never differs between rows |
| 7 | Checkbox ticked on Haemoglobin, shown in green outline | OK | Her own tick | R7 | none |

Missing: consent position; stand-in photo note; "It does not use your results." under the reading link.

## 04 Already familiar

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | "A minute a day builds a record your doctor can read in seconds." | AMBER | Unverifiable claim about the doctor | A8; Apple 2.3.7; CAP 12.1 | "A minute a day builds a clear, dated record to take to your doctor." |
| 1 | Photo: smiling woman on a bed, face visible (Pexels stand-in) | AMBER (RED to ship) | Pexels terms forbid this context for a recognisable person | R20, A7 | Faceless or commissioned |
| 1 | "Private to you. No adverts, ever." | OK / AMBER (light) | "Private to you" is better than 01's line; "ever" as A9 | R18 | "Private to your account. No adverts." |
| 3 | Tile row "My record · today": "Your record 28 days", "Next visit", "Add A blood test", **"Reading · What doctors look for"** | AMBER | The reading link sits inside her record tiles, so it reads as part of her record | R3, A6 | Move the reading tile out of this row into a separate "Reading, the same for everyone" group at the bottom |
| 3 | "Anything else today?" chips: Cramping, Tiredness, Bloated, Feeling sick, Pain when you pee, Pain when you poo, Heavy bleeding | OK, with a rule | Fine as diary chips. Must be a fixed list per onboarding answer and never described as "symptoms of endometriosis" | R2, A1 | none |
| 5, 6 | "7 of those at 7/10 or worse"; "7 at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above". The tile "7 days at 7+" is good |
| 5 | Calendar dots shaded by pain band, numbers inside | OK | Her own numbers, labelled legend | A4 | none |
| 5 | "What you've tried ... Did not help / Help a little / Helped a little" | OK | Her words about her own treatments. Must be labelled as hers | R8 | Keep the sub-line "in your words"; never let the app summarise it as "treatments failed" |
| 5 | "Make your record stronger · Add your last blood test · Mark where it hurts · Add what the doctor told you in 2018" | AMBER (light) | As 01 | R9 | "Add to your record"; "Add a blood test result, if you have one" |
| 6 | "Pain levels July 4 days, worst 6 · August 4 days, worst 7 · September 10 days, worst 9" | AMBER (light) | "worst"; three rising numbers in a row is fine as fact but must not gain an arrow or the word "rising" | R6, A3 | "highest 6 ... highest 7 ... highest 9" |
| 6 | "What I've been told before · 2015 GP: 'Maybe it could be in your mind.'" | AMBER (light) | Her account of what a clinician said. Fine as her record; risky if a named clinician or practice is printed (third-party personal data, possible defamation: not researched) | section 3; solicitor | Label "What I was told, in my words". Do not offer a field for the clinician's name on this line |
| 6 | Record strength ring "5 of 7" in teal | OK | One colour, count only | A2 | none |
| 7 | Both sample rows show the tick already on | OK in a sample | In the real app the tick must start off and only she can set it | R7 | Caption: "tick shown on for the sample" |
| 7 | Footer "Zeeba shows your results. It never judges them. Your doctor does that. Zeeba can't diagnose." | OK | Good wording | R12 | Add "Talk to a doctor before making medical decisions." once on this screen |

Missing: consent position; the "Has a doctor told you" follow-up is absent here, which is fine.

## 05 Real women, bold type

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Full-bleed close portrait of a woman with a serious, tired look, under "Your symptoms, on the record." | **AMBER, the highest photo risk of the set (RED to ship)** | A recognisable face, in a pained mood, in a condition-specific app says "this woman is unwell". Pexels terms forbid portraying a recognisable person "as suffering from ... a physical or mental ailment"; Adobe forbids "implying mental or physical impairment" | R20, R21, A7; research 9.4 | This direction depends on portraits, so it needs a commissioned shoot with releases that name the health context. Until then: "Photo is a stand-in. Not for release." |
| 1 | "A minute a day builds a record your doctor can read in seconds." | AMBER | Unverifiable claim about the doctor | A8 | "A minute a day builds a clear, dated record to take to your doctor." |
| 1 | "Private to you. No adverts, ever." | AMBER (light) | As A9 | R18 | "Private to your account. No adverts." |
| 3 | Photo of two women's faces with the label "YOUR RECORD" on it | AMBER | Text on recognisable faces; implies these women are users with records | R20; brief ("keep text off faces") | Move the label off the photo, or use the faceless tea photo style here too |
| 3 | "It only goes up. Nothing you record is ever locked." | AMBER (light) | "Ever" is a promise about the paid plan. Only say it if the owner has decided records are never behind a paywall | R18; consumer law (not researched) | Owner to confirm, or cut the second sentence |
| 5, 6 | "7 of those at 7/10 or worse"; "worst 6 ... worst 7 ... worst 9" | AMBER (light) | As A3 | R6 | "or above"; "highest". The tile "7 days at 7 or more" is good |
| 5 | "Make your record stronger ..." | AMBER (light) | As 01 | R9 | As 01 |
| 6 | "2015 GP: 'Maybe it could be in your mind.'" | AMBER (light) | As 04 | section 3 | "What I was told, in my words"; no clinician name field |
| 6 | Serif magazine styling on the doctor page | OK | Clearly not a clinical letter | R13 | none |
| 7 | Results in plain ink; sample ticks on | OK | As A5 | R7 | Add "Talk to a doctor before making medical decisions." and "It does not use your results." |

Missing: stand-in note is in the band ("Pexels stand-in"), good; consent position.

## 07 Wren guides you

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: smiling woman on a daybed, face visible. Band says "Pexels stand-ins ... not cleared for the shipped app" | AMBER (RED to ship) | As A7. The note is exactly right | R20 | Faceless or commissioned for release |
| 1 | "Private to you. No adverts, ever." | AMBER (light) | As A9 | R18 | "Private to your account. No adverts." |
| 5 | "Pain and your period · Your period ran 18 to 23 September. **5 pain days fell in or next to it.**" | AMBER | "In or next to" is a window the app chose. It is the app linking pain to the cycle, which is the pattern doctors look for in endometriosis. That moves from counting to interpreting | R4, R6; MHRA [A p21] "features that enhance the data" | Use 01's sentence: "You recorded pain on 4 of your 6 period days, and on 6 other days." |
| 5 | "Worst was 9, on 17 and 24 September." | AMBER (light) | As A3 | R6 | "Your highest number was 9, on 17 and 24 September." |
| 5, 6 | "7 of those at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above" |
| 6 | Tile label "HOW BAD · Worst 9 out of 10" | AMBER (light) | "How bad" is a severity judgement label | R6 | "HIGHEST PAIN NUMBER · 9 out of 10" |
| 6 | "What I've tried · 3 tried since 2015 · **none helped a lot**" | AMBER | The app is summing up whether treatments worked. That is the app's conclusion, not her words | R4, R8 | "3 tried since 2015 · in my words: did not help, help a little, helped a little" |
| 6 | "Pain levels Jul 4 days, worst 6 · Aug 4, worst 7 · Sep 10, worst 9" | AMBER (light) | As A3 | R6 | "highest" |
| 6 | Record strength ring in green segments | OK | Green is this direction's "saved" colour; segments are parts filled | A2 | Keep one colour. No red for the empty parts |
| 3 | "28 days on your record · This number only goes up." with a 7, 14, 21, 28, 35 path | OK | Counts days recorded; no streak; nothing about health | project rule (no streaks) | none |
| 7 | Plain results; "never judges a result"; full footer | OK | As A5 | R7 | Add "It does not use your results." |

Missing: "Questions to ask your GP" link is absent on Evidence (only "What doctors look for"). Add it and put both under a "Reading, the same for everyone" heading. Consent position.

## 08 Gentle and tidy

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: woman in a shawl with tea, face visible (Pexels stand-in, noted in the band) | AMBER (RED to ship) | As A7 | R20 | Faceless or commissioned |
| 1 | "Private to you · No adverts, no shop · Yours to keep or delete" | OK | Concrete and true to the build (export, delete). Best welcome promise of the set | R15, R18 | "Private to your account" if space allows |
| 5 | "5 pain days fell in or next to it." | AMBER | As 07 | R4, R6 | "You recorded pain on 4 of your 6 period days, and on 6 other days." |
| 5 | "Worst was 9" | AMBER (light) | As A3 | R6 | "Your highest number was 9" |
| 5, 6 | "7 of those at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above" |
| 6 | "Medicines and treatments · 3 tried since 2015 · **none helped a lot**" | AMBER | As 07 | R4, R8 | Her three phrases, in her words |
| 6 | Clinic-style month grid: rows "Bleeding, Tummy pain, Stopped me, Painkillers", legend "Bleeding: + lighter, ++ heavy. Pain: worst that day, 0-10." | AMBER (light) | It copies the look of a hospital chart, so it is the page most likely to be mistaken for a clinical document. The header "Notebook of Sam · Covers 26 June to 24 Sept 2026" is the right fix and must stay on the PDF | R13, A10 | Add directly under the grid: "Filled in by the patient." Replace "worst that day" with "highest that day". Do not name any hospital or clinic as the source of the layout in the app, store or marketing |
| 6 | "Painkillers" row in the grid | OK | Her own entries | R4 | none |
| 3 | "5 of 7 parts of your record filled" on Today | OK | Count only | A2 | none |
| 7 | "My number 108 g/L", "Lab's range, as on my slip", "from my lab slip" | OK | First-person labels make it clearest that she typed it. Good pattern for all directions | R7 | Add "It does not use your results." |

Missing: nothing beyond consent position. The reference band names a real hospital clinic as a source: fine as an internal note, never in anything public (implied endorsement).

## 10 Calm and premium

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: woman facing the camera, full face (caption says "Pexels stand-in") | AMBER (RED to ship) | As A7 | R20 | Faceless or commissioned |
| 1 | "Only you can see your record. No adverts, ever." | AMBER | As A9 | R18 | "Your record is private to your account. No adverts." |
| 2 | "Not yet, I'm waiting" | AMBER | As A1 | R1 | "No, or not yet" |
| 3 | Photo hero of a woman's face in profile with **"10 symptom days of the last 28"** and "28 days on your record" printed across it | **AMBER (strong)** | A health statistic laid over a recognisable face. It reads as that woman's symptoms. Also breaks the brief ("keep text off faces") | R20, A7 | Put the three totals on a plain card below the photo, or use a faceless still life here (as 11 does) |
| 4 | "Why we ask. Where pain is helps your doctor decide what to check." | AMBER (light) | A small medical statement by the app | R8, R9 | "Why we ask. Doctors often ask where it hurts. This saves you remembering." |
| 5 | "Day by day · Each circle is a day you had symptoms." | AMBER (light) | It is a day she **recorded** symptoms | accuracy (Apple 2.3; R18) | "Each circle is a day you recorded symptoms." |
| 5 | "**Days without symptoms** · Nothing noted on 18 of the last 28 days." | AMBER | A day with no entry is not a day without symptoms. The heading tells the doctor something the record does not show, and it can undercut her | R4 (count only what she entered); accuracy | Heading: "Days with nothing recorded". Body: "No entry on 18 of the last 28 days." Only say "good day" for days she tapped "Good day, nothing to add" |
| 5 | "3 of your 10 symptom days were on bleeding days, 18 to 23 September." | OK as a count, but **check the number** | 01 and 02 say "pain on 4 of your 6 period days"; 07 and 08 say "5 pain days fell in or next to it". Three different figures from the same sample data | accuracy; R5 | One sentence for all directions, counted once from spec §9 |
| 5 | "Symptom days by month. Darker means a higher number." | OK | Shades her own number | A4 | none |
| 5, 6 | "7 of those at 7/10 or worse"; "10 days, 7 at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above" |
| 5 | "Make your record stronger ..." | AMBER (light) | As 01 | R9 | As 01 |
| 5 | "What doctors look for · A reading page. NICE and NHS, 2023 to 2026" | OK | Names sources and dates, as R3 asks | R3 | Add "The same for everyone" |
| 6 | "How bad · Worst 9 out of 10"; "Worst 9 out of 10" in Pain levels | AMBER (light) | As 07 | R6 | "Highest pain number · 9 out of 10" |
| 6 | Button "**Share link**" | AMBER | A hosted link to her report is new processing with its own risks (who can open it, expiry). Not in the DPIA or privacy page | research section 3; R18 | "Share" (the phone's share sheet sending the PDF from her phone). A link needs expiry, revoke, passcode and a DPIA update first |
| 6 | "Blood tests and hormones · 2 sample results · **Her** number and the lab's range, as copied" | AMBER (light) | Third person slip; reads as someone else's record | R13 | "My number and the lab's range, as I copied them" |
| 6 | "What I've been told before · '...Maybe it could be in your mind.' GP, 2015 · '...fibroids, and another problem with my bowel.' 2020" | AMBER (light) | Her account of what clinicians said, including a finding. Fine as her record if labelled as hers; role only, no names | section 3; solicitor | Sub-heading "In my words". No name field |
| 6 | Record strength ring, teal, "5 of 7" | OK | A2 | | none |
| 7 | Plain results, "as on my slip", "never judges a result", full footer | OK | A5 | R7 | Add "It does not use your results." |

Missing: consent position. Stand-in note present.

## 11 Soft and reassuring

Same text as 10 on phones 2 and 4 to 7, so every row for 10 on those phones applies here too (onboarding "Not yet, I'm waiting"; "Days without symptoms"; "a day you had symptoms"; "or worse"; "How bad / Worst"; "Share link"; "Her number"; the bleeding-days figure; "Where pain is helps your doctor decide what to check"). Differences:

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: hands holding a mug under a blanket, no face (caption "Pexels stand-in, no face") | **OK. The model for every direction** | No identifiable person, so nothing says a real woman has a condition | R20, R21; research 9.4 option 1 | Check no tattoo, ring or other identifying mark is visible in the final image |
| 3 | Photo: mug and apples on a windowsill | OK | Still life | R21 | none |
| 1 | "Only you can see your record. No adverts, ever." | AMBER | As A9 | R18 | "Your record is private to your account. No adverts." |
| 4 | Body map: chosen zones filled in red and pink | AMBER (light) | Red here means "selected", but on a body it can read as "problem area" or severity. Never colour alone | R6, R24 | Use the direction's ink or accent for "selected", with a tick or outline as well |
| 6 | Record strength ring in green | OK | One colour, parts filled | A2 | No red for empty parts |

Missing: consent position.

## 06 Friendly data

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo of a woman's full face with floating symptom icons around her (bleeding drop, medicine, pain chart) | **AMBER (strong; RED to ship)** | The icons pin bleeding and medicine to a recognisable person. That is the "portrayed as suffering from an ailment" case in the Pexels terms | R20, A7 | Take the icons off the portrait, or use a faceless image. Commissioned photo with release for shipping |
| 1 | "A minute a day builds a record your doctor can read in seconds." | AMBER | As A8 | Apple 2.3.7; CAP 12.1 | "A minute a day builds a clear, dated record to take to your doctor." |
| 1 | "Private to you. No adverts, ever." | AMBER (light) | As A9 | R18 | "Private to your account. No adverts." |
| 5 | Stacked bar "18 / 3 / 7" with tiles "18 days, nothing recorded · 0 days at 1 to 3 · 3 days at 4 to 6 · 7 days at 7 to 10" | OK | A count of her own numbers by band. "Nothing recorded" is the accurate wording (better than "days without symptoms" in 10 to 12) | R4, A4 | Keep the bands in one hue. Do not call it a "severity" bar in the app |
| 5, 6 | "7 of those at 7/10 or worse"; "worst 6 ... worst 9" | AMBER (light) | As A3 | R6 | "or above"; "highest". "7 days at 7 or more" is good |
| 5 | Category colours (blue, teal, red, purple, orange) on rows and icons | OK | They name kinds of entry, not good or bad | R6 | Keep red for bleeding only; never on a result or a count |
| 5 | "Make your record stronger ..." | AMBER (light) | As 01 | R9 | As 01 |
| 6 | "2015 GP: 'Maybe it could be in your mind.'" | AMBER (light) | As 04 | section 3 | "In my words"; no name field |
| 7 | Result numbers "108 g/L" and "9 µg/L" inside an outlined box | AMBER (light) | A box around a number can look like a highlight or a flag. Both rows have it, so it is not grading, but it draws the eye to the value as if it mattered | R6, R7 | Plain number, same weight as other directions; or keep the box and make sure it never changes colour or style between results |
| 7 | Footer "Zeeba shows your results. It never judges them. Your doctor does that." | OK | | R12 | Add "Talk to a doctor before making medical decisions." and "It does not use your results." |

Missing: consent position; stand-in photo note should be visible in the caption.

## 12 The body tells it

Shares its text with 10 and 11 on phones 2, 5 (lower part), 6 (sections) and 7. Those rows apply: "Not yet, I'm waiting"; "Only you can see your record"; "a day you had symptoms"; "Days without symptoms"; "or worse"; "Share link"; "Her number"; the bleeding-days figure; "Where pain is helps your doctor decide what to check". Differences:

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: smiling woman on a bed, face visible (Pexels stand-in), with a small card "Show where. Show how often." | AMBER (RED to ship) | As A7. The card text is fine | R20 | Faceless or commissioned |
| 1 | "Tap where it hurts. Hand your doctor one clear page." | OK | Says what she does, not what the app finds | R9 | none |
| 3, 4 | "How bad was it at its worst?" | OK | A question to her about her own rating | | none |
| 4 | Close-up drawing of the pelvis with zones "Upper tummy, Right, Middle, Left, Bladder, Vagina or deep inside" | OK | A picture to point at. Keep everyday words; never label a zone with an organ a condition is named for (no "ovary", "womb lining") | R2, R8 | none |
| 5 | Body figure with the count of days printed on each zone ("10" on lower tummy) and a list "Lower tummy 10 days" | OK | Counts of her entries, shown where she tapped | R4, R5 | Zone shading must follow the count only and carry its digit; add "Number of days you chose this place" under the figure |
| 6 | "Laid out like **a clinic's** monthly diary. A number is **her** worst pain that day, out of 10. H = heavy bleeding." | AMBER | "Like a clinic's" borrows clinical authority and makes the page look like a clinical chart; "her" is a third-person slip | R13, A10 | "A month of my entries, one column a day. A number is my highest pain that day, out of 10. H = heavy bleeding. Filled in by me." |
| 6 | Grid rows "Bleeding, Worst pain, Lower tummy" | AMBER (light) | As A3 | R6 | "Highest pain" |
| 6 | "Pain on 10 days, worst 9 out of 10." "18 symptom days since 26 June. Worst 9 out of 10." | AMBER (light) | As A3 | R6 | "highest 9 out of 10" |
| 6 | "Where in my body · Lower tummy on every symptom day in the last 28 days." | OK | A count stated in words; checkable | R4 | none |

Missing: consent position. The reference band names a hospital clinic and other apps as sources: internal only.

## 03 Report first

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Full-bleed close-up of a woman lying down with her eyes closed, under "Your symptoms, on the record." | **AMBER (strong; RED to ship)** | With 05, the highest photo risk: a recognisable face shown resting or in pain, in a condition-specific app | R20, A7 | Faceless image (this direction already uses daffodils and a fountain pen well) or a commissioned photo with a release |
| 1 | "Only you see your record. No adverts, ever." | AMBER | As A9 | R18 | "Your record is private to your account. No adverts." |
| 1 | "Build one clear report, a minute a day. Hand it to your doctor." | OK | About what she does | R9 | none |
| 2 | "Not yet, I'm waiting for answers" | AMBER | As A1 | R1 | "No, or not yet" |
| 3, 6 | The report shown as a paper page with a letterhead: "Zeeba Health · 24 September 2026 · Sam · For: Specialist clinic" | AMBER (light) | The more it looks like an official letter, the more it can be taken for a clinical document or for Zeeba vouching for the content | R13, A10 | Put "Recorded by the patient" in the header block itself, next to her name: "Sam's own record · recorded by the patient" |
| 5, 6 | "7 of those at 7/10 or worse"; "days at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above" |
| 5 | "Make your **report** stronger · Add your last blood test" | AMBER (light) | "Stronger report" leans further towards "stronger case" than "record" does | A2, R9 | "Add to your report" + "Add a blood test result, if you have one" |
| 5 | Reading group with a still-life photo (pen and daisies) and the two links | OK | Clearly separate from her data; no face | R3, R21 | Add "The same for everyone" |
| 5 | Dot-grid chart in purple bands | OK | A4 | | none |
| 6 | "Record strength · 5 of 7 parts filled" as a segmented bar | OK | A2. Clearest version of the device: no ring, no number that looks like a score | | Good model for the others |
| 7 | "My result", "Lab's range, as I copied it", "Part 6 of your report · sample" | OK | First person, plain ink | R7 | Add "It does not use your results." under the reading link |

Missing: consent position; stand-in photo note.

## 09 Warm companion

| Phone | Exact text or device | Light | Why | Rule | Replacement |
|---|---|---|---|---|---|
| 1 | Photo: two women (older and younger) with faces visible | AMBER (RED to ship) | As A7; two recognisable people | R20 | Faceless or commissioned with releases from both |
| 1 | Chips "Private to you · No adverts, ever · Delete any time" with green ticks | OK | "Delete any time" is true to the build | R15, R18 | "Private to your account"; "No adverts" |
| 2 | Four large tiles, each condition in its own colour | OK | Colours name the choice, they do not grade | R6 | Do not carry a "condition colour" through the app afterwards (it would tailor the look by condition) |
| 3 | Wren: "One number is plenty. **It's OK to rest today.**" | AMBER | If this line appears because she entered a high number, Wren is reacting to the pain number (project rule: never) and giving personal advice from her data | project rule; R10; MHRA [C] task E (personalised output) | Fixed line shown after every save: "One number is plenty. Thank you for recording today." |
| 3 | "Prepare for my visit · 3 of 4 steps done"; on phone 6 ticks on "Main problem, History, Tests and letters" | OK, check the logic | Step ticks are about her preparation, not criteria. But "Tests and letters" is ticked while Record strength says blood tests are empty | accuracy; R2 | Make the step tick mean "step visited", or leave it unticked |
| 5 | "5 pain days fell in or next to it." | AMBER | As 07 | R4, R6 | "You recorded pain on 4 of your 6 period days, and on 6 other days." |
| 5 | "Worst was 9" | AMBER (light) | As A3 | R6 | "Your highest number was 9" |
| 5, 6 | "7 of those at 7/10 or worse" | AMBER (light) | As A3 | R6 | "or above" |
| 5 | Only "What doctors look for" is linked | Missing | | R3 | Add "Questions to ask your GP" and a "Reading, the same for everyone" heading |
| 6 | "HOW BAD · Worst 9 out of 10"; "Jul worst 6 · Aug worst 7 · Sep worst 9" | AMBER (light) | As 07 | R6 | "Highest pain number"; "highest" |
| 6 | "Medicines and treatments · Since 2015 · **none helped a lot**" | AMBER | As 07 | R4, R8 | Her own three phrases |
| 6 | "IN ONE LINE · IN MY WORDS" | OK | Good label; says whose words they are | R13 | Use this label in every direction |
| 6 | Record strength as a row of seven ticked and empty pills | OK | A2 | | none |
| 7 | "**Keep a photo of the slip or letter** · Stored with this result, only for you" | AMBER | A new kind of data. A lab letter carries her name, date of birth, NHS number and the clinician's name. It is not in the privacy page, the DPIA or the consent wording, and "only for you" must be literally true (phone only, or server?) | R14, R18; research 2.2 | Leave out of v1, or add to consent, privacy page and DPIA first and say where it is kept: "Kept on this phone only" |
| 7 | "Step 3 of 4 · Tests and letters" | OK | | | none |
| 7 | The band notes that "normal / abnormal" chips and the normal-range band were left out on purpose | OK | Exactly right | R6, R7 | none |

Missing: consent position; stand-in photo note should be visible.

---

## Common faults (one screen, for all designers)

1. **"or worse", "worst", "how bad".** Say "at 7 out of 10 or above", "highest", "highest pain number". The app counts; it does not judge. (The scale end label "10 = worst pain" stays.)
2. **"Days without symptoms" / "a day you had symptoms".** The app only knows what she recorded. Say "days with nothing recorded" and "a day you recorded symptoms".
3. **App-made conclusions slipped into summaries.** "None helped a lot" and "5 pain days fell in or next to it" are the app's own reading. Use her words for treatments, and one plain count for pain and periods: "You recorded pain on 4 of your 6 period days, and on 6 other days."
4. **One set of numbers.** The pain-and-period sentence gives three different figures across directions (4 of 6; 3 of 10; 5 "in or next to"). Count once from the spec and use it everywhere.
5. **Faces.** A recognisable woman on the welcome screen reads as "a woman with endometriosis". All portrait photos are free-stock stand-ins that cannot ship. Never put symptom icons, totals or labels on or around a face (06, 10, 05 phone 3). Faceless still lifes (11, 03's inner screens) are the safe pattern. Show "Photo is a stand-in" in the caption.
6. **"A record your doctor can read in seconds."** Unverifiable claim about the doctor. Use "a clear, dated record to take to your doctor".
7. **"Only you see your record" and "ever".** Say "Private to your account. No adverts." Only promise "nothing is ever locked" if the owner has decided it.
8. **Onboarding.** "Not yet, I'm waiting" assumes she has it: use "No, or not yet". "Why we ask" should say the answer only changes which questions come first. Consent comes before this screen.
9. **Record strength.** Keep "5 of 7 parts filled" beside it always. One colour, no percentage, no red for empty parts, never near a condition name. "Add to your record" beats "make it stronger".
10. **Blood results.** Plain ink, same style on every row, no box or colour on the number, her own tick, "as on my slip". First-person labels ("My number") are best. Sample ticks start on only in the sample.
11. **"What doctors look for".** Keep it in a "Reading, the same for everyone" group at the bottom with "Questions to ask your GP". Never in the row of her record tiles (04). Add "It does not use your results" on the blood test screen.
12. **The report must look like hers.** "Recorded by the patient, [dates]. Not a clinical record. Not checked by a clinician." in the header, not only the footer. Avoid "like a clinic's diary" and third-person "her number". Label quotes from past appointments "in my words" and never ask for a clinician's name.
13. **"Share link".** Use "Share" (the PDF from her phone). A hosted link needs expiry, revoke, a passcode and a privacy update first.
14. **New data kinds need consent first.** Photos of lab letters (09) are not covered by the consent wording or the privacy page.
15. **Wren never reacts to the pain number.** Lines like "It's OK to rest today" must be the same whatever she entered.
16. **Red.** Keep red and rust for bleeding only. Do not use it for "selected" on the body map or anywhere near a result.

What every direction already gets right: no score, no percentage, no match to a condition, no ticks against criteria, no app-supplied ranges, no red/amber/green on results, "Zeeba can't diagnose" on every data screen, "Recorded by the patient. Not a clinical record." on the doctor page, SAMPLE labels on the blood results.
