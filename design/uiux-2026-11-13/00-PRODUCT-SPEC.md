# Zeeba Health · product and flow spec (13 Nov 2026, draft for the owner)

Written by the lead from the five research files in `research/` (clinical, UK law, competitors West, competitors Asia
and world, UX evidence). Every rule below points at the file that supports it. Nothing here is approved yet.

## 1. Who it is for
Women living with **endometriosis** or **PCOS** (the NHS now also calls PCOS "PMOS, polyendocrine metabolic ovarian
syndrome"; show both names), diagnosed or still waiting for answers. The app assumes from the first screen that she has
been dealing with this for a long time and has not always been believed (84% of 97,307 women in England said they were
not listened to; endometriosis takes 9 years 4 months to diagnose in the UK on the newest Endometriosis UK figures: `01-clinical.md` §1.3).

She may be in pain, exhausted or foggy when she opens the app, and she may not be confident with phones. So: one thing
per screen, a bad-day entry in 3 taps, big targets, everyday NHS words (tummy, womb, pee, poo).

Three personas the designs are tested against (`05-ux-evidence.md` §1): **Maya, 19**, heavy painful periods, suspects
endometriosis; **Priya, 28**, PCOS, irregular cycles, hair and skin distress; **Farah, 41**, years of dismissal, low
digital confidence, English as a second language.

## 2. What the app does, in one line per tab
| Tab | Her question | What the app does |
|---|---|---|
| **Today** | "How am I today?" | Checks in on her and asks the right questions, one at a time. 3 taps on a bad day. |
| **Evidence** | "What does it add up to?" | Puts everything together in charts she can read at a glance, plus what to add and what to ask. |
| **For my doctor** | "What do I show them?" | One summary of everything: pain, where, bleeding, medicines, blood tests, history, her questions. PDF, print, share. |

## 3. The PCOS score: what the law says and what we do instead
The owner asked for "a score of how likely it is for them to be having PCOS". The law agent read the MHRA guidance in
full (`02-legal-uk.md` §1). A personal likelihood or risk score for a condition makes the app a **medical device**
(likely Class IIa: an approved body, clinical evidence, a quality system). Offering it unregistered is an offence
(Consumer Protection Act 1987 s12: up to 6 months' imprisonment and/or a fine; directors personally liable). "Not a
medical device" small print does not rescue it. "You match 2 of 3 criteria" is treated the same way.

What is lawful without registration, and gives her most of what the score was for:
1. **Record strength** (a ring that fills): how complete HER RECORD is for an appointment: pain days recorded, where it
   hurts, periods, medicines tried, blood tests added, history, her questions. It measures the record, never her body.
   This is the gamified number. It goes up when she adds things; it never goes down.
2. **"What doctors look for"**: a plain reading page, the same for every user, with the published criteria for
   PCOS/PMOS (2023 international guideline, NHS) and the symptoms NICE says should make a GP suspect endometriosis.
   Kept on its own screen, never ticked or counted against her entries.
3. **"Questions to ask your GP"**: general, the same for everyone with that concern (e.g. "NICE says a normal scan does
   not rule out endometriosis. Could I be referred?"). Referral advice is on the safe side of the line.
4. **Counts of her own entries**: "Pain 7 or above on 7 of the last 28 days." Every number taps through to the entries.

Never: scores or percentages for a condition, ticks against criteria, automatic red flags, "abnormal", "worsening",
trend arrows with meaning, app-supplied blood ranges.

## 4. First run (8 answers or fewer before Today)
Order respects the standing rule "no health data without explicit consent".
1. **Welcome.** Real photograph, Wren waving. "Your symptoms, on the record." Two buttons: Get started · I have an account.
2. **Three short intro cards** (swipe or tap): Record in a minute a day · See it add up · Hand your doctor one clear page
   (shows a sample report so she sees the value before signing up).
3. **Sign up** (Apple first, Google, email).
4. **Consent** on its own screen: plain statement naming what is stored (symptoms, bleeding, medicines, blood and
   hormone results, appointment notes), who sees it (only her), how to delete.
5. **Wren asks, one question per screen, progress dots, each with "why we ask" and "Skip":**
   1. What should we call you?
   2. What brings you here? `Endometriosis` `PCOS (PMOS)` `Both` `I don't have a name for it yet`, then
      `Diagnosed by a doctor` / `I think so, waiting for answers`. (Her own words. It only sets which questions come first.)
   3. What bothers you most? (pick up to 3: pain, heavy bleeding, irregular or missing periods, tiredness, hair or skin
      changes, mood, bowel or bladder, trying for a baby)
   4. How long has this been going on? (less than a year · 1–2 · 3–5 · 6–10 · more than 10 years)
   5. When did your last period start? (date · I don't have periods · not sure) No predictions follow from this.
   6. Do you have a doctor's appointment coming up? (date · not yet) Sets "ready by" on Today.
6. **First entry now**: "How's your body today?" 0–10. Saved, and she sees it land in her report: the early win.
7. **Reminder ask** only after that first save ("Shall I nudge you in the evening?").

## 5. Today (tab 1): check in, ask the right questions
Top to bottom:
- Greeting with Wren (one line, reacts to recording, never to the number).
- **The check-in card**: "How's your body today?" and one large control for pain, 0–10 with word anchors
  (0 none · 5 moderate · 10 worst). Save is enabled at once. A "Good day, nothing to add" one-tap sits beside it.
- After saving, **optional follow-ups, one per screen**, skippable, chosen by what she said bothers her:
  - Where? A simple front/back body map of our own drawing (lower tummy left/centre/right, deep inside, lower back,
    legs, bottom, chest/shoulder), tap zones.
  - What is it like? chips (cramping, sharp, stabbing, aching, squeezing; plus "in my own words").
  - Bleeding today? none · spotting · light · medium · heavy; then the NHS heavy-period signs as ticks: changing every 1–2 hours ·
    two products together · clots bigger than a 10p coin · bleeding through.
  - Endometriosis set: pain when you pee · pain when you poo · pain during or after sex · tiredness 0–10 · feeling sick.
  - PCOS set: skin (spots, oily) · mood · sleep · tiredness 0–10. (Hair changes over months, so hair is asked in the
    3-monthly check, not daily. Tiredness always runs 0 = none to 10 = worst, the same direction as pain.)
  - Did it stop you doing something? (work, school, sleep, moving about, seeing people)
  - Medicine today and did it help? (not at all · a little · a lot)
  - Anything else, in your own words (type or speak).
- **Once a week**, one extra short question set (2 minutes): sleep, mood (PHQ-4, free to use), impact on work.
  **Every 3 months** for PCOS: hair and skin self-check. (Licensed questionnaires EHP-5, PCOSQ, Bristol chart are not
  used: `01-clinical.md` §4.)
- Below the card: **Your record** ("28 days on your record", only goes up, no streaks) · **Next appointment**
  ("Specialist clinic · today", opens For my doctor) · **Add to your record** (blood test, medicine, appointment, period).
- Footer safety line: "Zeeba can't diagnose. If you feel very unwell, contact your GP, NHS 111 or 999."

## 6. Evidence (tab 2): everything put together
- One sentence first, above every chart: "Symptoms on **10 of the last 28 days**. 7 of those at 7/10 or worse."
- Range switch: 4 weeks · 3 months · 1 year.
- Charts (bars, dot calendars, body map; no pies, no lines with implied trend):
  1. **Calendar of dots**: each day coloured by her number, with the digit; bleeding days marked with a different shape.
  2. **Pain and your period**: pain bars with bleeding days underneath, so she and the doctor see whether pain follows the cycle.
  3. **Where it hurts**: body map shaded by number of days each zone was chosen.
  4. **What you noted most**: ranked bars (tiredness, bowel pain, dizziness...).
  5. **Days it stopped you**: icon grid, "7 of 28 days".
  6. **Your periods**: list of start dates and the days between them (a count; no "irregular" label).
  7. **What you've tried**: medicines and whether she said they helped.
  8. **Good days**: counted and shown too, so the record is not only bad days.
- **What would make your record stronger** (the "suggestions"): "Add your last blood test" · "Mark where it hurts" ·
  "Add what the doctor told you in 2018". These raise Record strength.
- **Questions to ask your GP** and **What doctors look for** (reading pages, same for everyone).
- Every number taps through to the entries behind it.

## 7. For my doctor (tab 3): the summary of everything
The page must work in 30 seconds: a GP consultation in England averages 9.24 minutes (`05-ux-evidence.md` §3).
- **Top third answers: what, how long, how bad, what impact.** "Pelvic pain and heavy periods for about 12 years.
  Last 28 days: symptoms on 10 days, 7 at 7/10 or worse, stopped me on 7 days."
- **Record strength** ring with what is still missing.
- Sections, each a card that can be switched off for this appointment:
  1. **Pain levels**: monthly bars, 0–10, worst and number of days.
  2. **Where in my body**: body map front/back.
  3. **Bleeding and cycle**: period dates, heavy days, days between.
  4. **Medicines and treatments**: now, tried before, helped or not.
  5. **Blood tests and hormones**: test name as on the slip, her number and unit, the lab's range she copied, date,
     and "on the pill at the time?" (the pill hides the hormones: guideline 1.2.6). A tick "my lab marked this outside
     its range". The app never colours or judges a result.
  6. **What I've been told before**: appointments, scans, what was said (2015: "Maybe it could be in your mind.").
  7. **What I'd like from today**: her priority and her questions, printed first.
- **Say this first**: a two-line opening she can read out.
- Actions: Save PDF · Print · Show on my phone · Share a link. PDF is black on white, labelled "Recorded by the patient.
  Not a clinical record."
- No Wren, no photographs, no confetti on this tab. It should feel as dependable as the NHS App.

## 8. Design rules every direction must obey
From `05-ux-evidence.md` §11 (30 rules) and `02-legal-uk.md` §8.1 (25 rules). The ones most often broken:
- Light mode. White or near-white surfaces. Raspberry `#C81E55` stays, on interactive things only (about 10% of a
  screen); not for the pain scale, not for errors. Bleeding uses a colour and a shape that cannot be confused with pain.
- Never colour alone: always a digit, word or shape as well. Text contrast 4.5:1. Body text 17 pt. Targets 44 pt.
- Photographs: real, varied, believable women on welcome, intro, milestones and quiet moments. None on task screens or
  the doctor page. For the shipped app, faces from free stock cannot sit near condition names (Pexels terms); the
  mockups use Pexels photos as stand-ins and say so.
- No streaks, no guilt, no celebration beside a pain number, no pastel-pink-and-flowers.
- Same tabs, same components, same words, same save pattern everywhere (the "McDonald's" rule).
- Audience wording: "made for women living with endometriosis or PCOS". The law agent advises describing the audience
  by need and not blocking sign-up by sex (Equality Act); a solicitor question.

## 9. Sample data used in every mockup
The app's own sample record "Sam" (`lib/preview/seed.ts`), today = Thursday 24 September 2026:
- Last 28 days (28 Aug–24 Sep): symptoms on 10 days; 7 at 7/10 or worse; worst 9 (17 and 24 Sep); stopped her on 7 days.
  Numbers by day: 2 Sep 8 · 7 Sep 6 · 11 Sep 6 · 13 Sep 8 · 15 Sep 6 · 17 Sep 9 · 19 Sep 7 · 21 Sep 8 · 23 Sep 8 · 24 Sep 9.
- Earlier: 8 Jul 4 · 19 Jul 6 · 25 Jul 5 · 31 Jul 5 · 9 Aug 7 · 16 Aug 7 · 22 Aug 7 · 24 Aug 5. By month: Jul 4 days
  (average 5.0), Aug 4 days (6.5), Sep 10 days (7.5).
- Bleeding: 26 Jun–2 Jul, 24–29 Jul, 21–26 Aug, 18–23 Sep (heavy on days 2–3). Days between starts: 28, 28, 28.
- Where: lower tummy on 10 of 10 days, legs on 4, lower back on 1 (Jul), deep inside/bottom on 1 (Aug).
- Words: "Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired." (24 Sep)
- Medicines: birth control pills Jun 2015–Jun 2016, did not help; pain relievers since 2015, help a little; cortisone
  injection Apr 2019, helped a little.
- Told before: 2015 GP "The ultrasound showed nothing. Maybe it could be in your mind." · 2018 "We didn't find anything
  on the scan." · 2020 "There are fibroids, and another problem with my bowel."
- Appointment: Specialist clinic, today. "I have had pain like this for about 12 years."
- Blood tests: the seed has none. Mockups show two clearly labelled SAMPLE rows so the layout can be judged:
  "Haemoglobin (FBC) · 108 g/L · lab range 115–165 · 3 Sep 2026 · lab marked it outside its range" and
  "Ferritin · 9 µg/L · lab range 13–150 · 3 Sep 2026 · lab marked it outside its range". For the PCOS variant of the
  page: "Testosterone · 2.1 nmol/L · lab range 0.3–1.7 · on the pill: no" and "SHBG · 24 nmol/L · lab range 32–128".
  These four are invented layout samples, not from the seed.
- 18 notes since 26 June; 28 days on her record in total.

## 10. Added after the second research pass (21:00)
- **Name on screen:** "PCOS (now also called PMOS)". The NHS page title changed in June 2026; most women still say PCOS.
- **Age:** the law agent recommends **18+ at launch** (the Children's code applies in full at 16–17; the privacy page
  and DPIA currently say 16). Owner decision.
- **Wren never nags.** Flo added an animated character this autumn and November 2026 UK reviews attack it for
  "begging me to check in". Finch (4.93) and Bearable show a character is loved when it only responds. Wren speaks
  when she opens the app or saves something; no pleading notifications, no sad faces (`03-competitors-west.md`).
- **Most-hated patterns in 5,334 reviews:** a paywall at the end of onboarding, a forced account before seeing
  anything, features later moved behind payment, data lost in an update. So: the intro shows a real sample report
  before sign-up, and nothing she has recorded is ever locked.
- **Colour evidence:** the apps that read as evidence (Visible, Guava, Balance, NHS App, Migraine Buddy) use navy, teal,
  green or blue with one warm accent; women's health is crowded with pink, lilac and red. Raspberry stays as the one
  warm accent in the house direction; other directions may test a cooler main colour.
- **The UK proof of the model is Balance** (menopause): 4.75 from 27,540 ratings, praised for its GP Health Report.
  Nobody has done the same for endometriosis or PCOS. The nearest UK endometriosis apps have 16–31 ratings.
- **Gaps nobody fills** (our opening): a pelvis-level pain map, days missed from work on the report, a stated bad-day
  mode, a "diagnosed / suspected / not sure" first question, Apple-grade design for this user.
- **Photographs in the shipped app:** faceless photography, Wren or a commissioned shoot with releases. Free-stock
  faces near condition names breach the Pexels and Adobe terms. The mockups use Pexels photos as stand-ins.
- **Lab results:** display only; no chart of her values against the range in version 1 (amber).
- **Record strength:** counts her entries per section, taps through, no percentage, no condition-linked target
  (solicitor to confirm).
- **From Asia (`04-competitors-asia-world.md`):** the best doctor-summary reference found anywhere is the University of
  Tokyo Hospital endometriosis clinic's own form: one page per month, a day-by-day grid of bleeding, pain by site and
  painkillers by name and count (`refs/utokyo-endo-clinic/01.jpg`). A real clinic asks patients for exactly this, so
  the PDF gets a month-grid page. Also: "Nothing in particular" and "I don't know" are valid answers on every
  question; medicines taken are a first-class daily field; add a "Less Wren" setting (Asken's scoring character draws
  hate mail); a character never looks worried at her data; no feeds, shops, points or forecasts.
- **Clinical corrections (second pass, `01-clinical.md` §10):** "flooding", "dragging" and "burning" are not NHS words
  and were removed; hair moved to the 3-monthly check; tiredness runs the same direction as pain. Three things were
  missing and now sit under "Add to your record": current hormonal contraception (the pill hides cycle pattern and
  hormone levels), family history (mother, sister or daughter with endometriosis: NICE 1.3.2), treatments already tried.
  The urgent-help card is one fixed page shown to everyone, never triggered by her answers; a clinician must sign off
  its wording. Exact question wording for every screen is in `01-clinical.md` §10.2; body map zones in §10.3; the
  GP and gynaecologist heading orders in §10.4.
- **One set of counts for every mockup (last 28 days, 28 Aug–24 Sep):** 10 days with symptoms recorded; 18 days with
  nothing recorded (never "days without symptoms"); 7 days at 7 out of 10 or above; highest 9; period 18–23 Sep (6
  days); **3 of the 10 symptom days were also period days (19, 21, 23 Sep)**. No "in or next to", no "none helped a
  lot": the app counts, it does not conclude. Medicines read exactly as she recorded: "did not help", "helps a little".
