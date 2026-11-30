# Clinical check of the flagship mockups (13 Nov 2026)

## After fixes (final)

Re-checked at about 21:55 on 13 Nov 2026, from the visible text of the final `13-zeeba-flagship.html`, `13c-flagship-first-run.html`, `13d-flagship-check-in.html`, `13e-flagship-doctor-report.html` and `13f-flagship-evidence.html`. This pass read the HTML text only. **No render was re-opened**, so layout, drawings and any screen that exists only as an image are unchecked. Seven of the ten items are fixed, three are partly fixed, none is untouched.

| # | Item | Status | Exact text now shown | What is left |
|---|---|---|---|---|
| 1 | Help card | **Partly** | "Emergency · Call 999 or go to A&E. Also if you do not feel you can keep yourself or someone else safe." · "When to call 999 · The NHS list for pelvic pain: severe or getting worse, feeling faint, shoulder-tip pain and more" · "NHS 111 · Urgent advice. For mental health, select the mental health option." · "When to use 111 · The NHS list for pelvic pain: blood in pee or poo, a very high temperature and more" | The two "When to..." rows are teasers. The screens they open, with the full NHS lists, are not in the text I read. Until those exist and quote the NHS in full, the fix is incomplete. |
| 2 | Overstated "why we ask" lines | **Fixed** | "The worst point of the day is easier to remember than an average." · "Doctors often ask how symptoms affect daily life." | — |
| 3 | PCOS reading page | **Fixed** | "Feeling very tired." · "...or a raised AMH blood test (one or the other, not both). A doctor also has to rule out other causes. If the first two are both present, a scan or AMH test is not needed." · "A GP may arrange tests with a specialist: blood tests for hormone levels, and sometimes an ultrasound scan of the ovaries, only if you are over 18." | Insulin wording has gone, which removes the conflict. Dark skin patches still not in the symptom list (was a suggestion, not a must-fix). |
| 4 | Endometriosis reading page | **Fixed** | "A normal scan does not rule out endometriosis. There is no blood test for it." | — |
| 5 | "Deep inside or bottom" | **Fixed** | "Deep inside (vagina) on 1. Bottom (back passage) on 1." in the flagship, the evidence file and the printed page ("22 August" for each) | — |
| 6 | Reassurance after a saved entry | **Partly** | "Thank you for recording today." followed by "Need help now?" on both Saved screens and on Today | The free-text screen (the "dizzy, lightheaded" note) and the pee and poo screen ("I saw blood") show no help link in the text I read. |
| 7 | 3-monthly hair check | **Fixed** | "Chin", "Upper lip", "Tummy", "Chest", each None · A little · Some · A lot. Up next: "Do you remove hair from your face or body?" · "Darker, thicker patches of skin?" · "Has any of this changed quickly?" · "Shown to everyone: tell your GP if hair growth changes quickly." · "Your own view counts. The 2023 PCOS guideline says so." | Four areas is a reasonable start; the published area list has still not been opened. "How much does it bother you" is no longer visible. |
| 8 | Printed report order | **Fixed** | Page 1 now runs: 1 What I'd like from today (with "My main priority: pain" and "My questions") · 2 In one line · "3 Treatments I have tried, and whether they helped" · 4 Symptoms I have recorded · 5 Pain and periods · 6 Effect on daily life | — |
| 9 | Consistency | **Partly** | "0 = no pain · 10 = worst pain you can imagine" in every file · "On hormonal contraception" on all blood rows | "Pain relievers" is still the chip label and question in 13d ("Pain relievers: did it help?"), and "Birth control pills" still appears. Fine as her typed words; not fine as words the app supplies. |
| 10 | Unsupported sleep and tiredness lines | **Fixed** | "Doctors often ask about sleep." · "Doctors often ask about tiredness." | — |

### Are the new one-line summaries faithful to the NHS page?

- **"When to call 999 ... severe or getting worse, feeling faint, shoulder-tip pain and more."** Faithful as far as it goes. The NHS items are "it's severe, getting worse, or hurts when you move or touch the area", "you feel faint, dizzy or lightheaded, or pass out" and "you have pain in the tip of your shoulder". The "and more" hides three: "difficulty breathing", "heavy bleeding from your vagina" and "you suddenly feel confused". Heavy bleeding is the one most relevant to this app's users, so it should be named in the summary line.
- **"When to use 111 ... blood in pee or poo, a very high temperature and more."** Faithful. NHS: "there's blood in your pee or poo", "you have a very high temperature (or you feel hot, cold or shivery)". Hidden behind "and more": difficulty peeing or pooing, unusual discharge or bleeding, pain when peeing, vomiting and diarrhoea, and "you are pregnant or may be pregnant". The pregnancy item should be named too.
- Both NHS lists begin "You have pelvic pain and:". The summaries say "for pelvic pain", which keeps that meaning.
- **"Also if you do not feel you can keep yourself or someone else safe."** Matches the NHS urgent mental health page.
- Source: https://www.nhs.uk/conditions/pelvic-pain/ and https://www.nhs.uk/mental-health/get-urgent-help-for-mental-health/ (both read through the web reader; re-check against the live pages).

### The pain scale anchors

"0 = no pain" and "10 = worst pain you can imagine" are acceptable. No source I opened gives either "worst pain" or "worst pain you can imagine"; the one paper that prints its anchors used "no pain or cramps" and "extreme pain or cramps" (Guan 2022, https://europepmc.org/article/PMC/PMC8761214). So neither wording is better supported than the other. What mattered was having one anchor everywhere, and that is now done. It should not change after launch, because a different top anchor makes old and new numbers hard to compare. A clinician should confirm the phrase.

### New things the fixes introduced

| File | Text | Comment |
|---|---|---|
| 13d, several screens | "Why we ask. Doctors often ask about this." | Safe, and no longer overstates. It is now the reason given for pee, poo and sex-pain questions, where the earlier NICE line was accurate and more useful to her. Suggest "This is one of the symptoms NICE tells GPs to ask about" for those three (NICE NG73 1.3.1, verified earlier). |
| 13d phone 3 | "Doctors often ask about these." (heavy-period signs) | Fine. The NHS is the real source; "The NHS lists these as signs of heavy periods" would be truer. Cup users are still not covered. |
| Flagship 14 p2 | "These symptoms are common and have many causes." | Not from a source I opened. Sensible and cautious; needs a clinician's eye. |
| Flagship 14 p2 | "(one or the other, not both)" | Verified earlier (2023 guideline 1.5.5). |
| 13d phone 9 | "Your answers are kept as you gave them. Zeeba does not add them up." | Good. Consistent with not showing a PHQ-4 total. |
| 13d phone 9 | Sleep options still include "Nothing in particular" | Not an answer to the question. Minor. |
| 13d phone 9 | Help line: "Samaritans, Shout, NHS 111" | Still no 999. Minor, since the card it opens has it. |
| 13e print | "Date of birth: · NHS number (optional): · By hand. The app does not store them." | Sensible for a GP. No clinical issue. |
| 13e print p1 | "5 Pain and periods ... three cycles" | Still beside four period blocks. Minor. |
| Flagship and 13f vs 13e | "Legs on 5" (since 26 June) but the printed "Where in my body" table for the same dates says "Legs 4" | Sample-data mismatch. A doctor comparing phone and paper would notice. |
| 13f phone 9 | "Could this be endometriosis or PMOS (PCOS)?" | Fine as a fixed question for everyone. Elsewhere the app writes "PCOS (PMOS)"; use one order. |
| 13f | Counts only: "4 periods recorded since 2 April. 41, 67 and 38 days between starts." | No label such as "irregular". Correct. |
| 13c phone 11 | "How long you have had symptoms is one of the first things a doctor asks." | Unchanged. Not from a source; low risk. |

### Still needs a clinician

1. The two full "When to call 999" and "When to use 111" screens, once written, and the summary lines above them.
2. Both reading pages in full, including "Only a doctor can diagnose..." and "These symptoms are common and have many causes."
3. That the app stays silent, apart from a fixed help link, when she records blood in pee or poo, shoulder-tip pain, or dizziness with severe pain; and which screens carry the link.
4. "Shown to everyone: tell your GP if hair growth changes quickly." and the four hair areas.
5. The PHQ-4 block: official wording pasted in, the support line beside it, and no total.
6. The pain anchors and the pain-quality chips.
7. The gynaecologist order of the report, which is still not drawn.

---

*The original check, written before the fixes, follows unchanged.*

Checked by the clinical research agent. I am not a clinician; this compares the visible wording with the sources opened for `research/01-clinical.md`. A registered clinician still has to sign off.

**What was checked:** the full visible text of `13-zeeba-flagship.html`, `13c-flagship-first-run.html`, `13d-flagship-check-in.html` and `13e-flagship-doctor-report.html`, read from the HTML. **Renders looked at:** only three (`13-zeeba-flagship-p4.png`, `-p13.png`, `13e-flagship-doctor-report-page1.png`). The other renders were not opened, so anything that exists only as a drawing (icons, chart shapes, other body maps) is unchecked. No designer file was edited.

**Labels used:** "verified now" = re-opened in this check. "Verified earlier" = opened in the first or second research pass. "Not verified" = no opened source supports it.

**New pages opened for this check:** NHS urgent mental health help (https://www.nhs.uk/mental-health/get-urgent-help-for-mental-health/, reviewed 23 October 2026); Samaritans contact page (https://www.samaritans.org/how-we-can-help/contact-samaritan/); Shout (https://giveusashout.org/get-help/); NHS PMOS/PCOS overview again (https://www.nhs.uk/conditions/polycystic-ovary-syndrome-pcos/).

Overall: nothing here names a condition for her or scores her. The units and test names are right. The problems are a handful of overstated "why we ask" lines (two of them are my own wording from section 10.2, which I am correcting here), gaps on the two reading pages, a thin help card, and one sample entry that happens to match the NHS 999 list.

---

## 1. `13-zeeba-flagship.html`

### 1.1 Issues

| Phone | Exact text | What is wrong | Better wording | Source |
|---|---|---|---|---|
| 3, 10, 15–17 | "10 = worst pain you can imagine" | Different from the check-in file ("10 = worst pain"). Neither phrase is from an opened source; the diary paper used "extreme pain or cramps". Two anchors for the same scale would make records differ. | Pick one everywhere. Simplest: "0 = no pain · 10 = worst pain". | Guan 2022, https://europepmc.org/article/PMC/PMC8761214 |
| 5, 6 (Evidence, doctor rows) | "Deep inside or bottom on 1" | Merges two places that doctors treat as different symptoms: deep (vaginal) pain and pain at the back passage. NICE lists pain with sex and painful bowel movements separately, and bowel involvement changes where she is referred. The list on phone 18 keeps them apart; the summary must too. | "Deep inside (vagina) on 1 day" and "Bottom or back passage on 0 days" as separate rows. | NICE NG73 1.3.1, 1.5.6 |
| 5 | "Birth control pills", "Pain relievers", "Cortisone injection" | US words in a UK sample. Fine if these are her typed words, but "Pain relievers" also appears as a pick-list chip in 13d. | UK words for anything the app supplies: "painkillers", "the pill", "steroid injection". | NHS endometriosis treatment page |
| 7 | "on the pill: no" (on Haemoglobin and Ferritin rows) | The guideline point is about the combined pill and hormone tests. Other hormonal methods also change periods, and for a blood count the label is beside the point. | "Hormonal contraception at the time: none / which". | 2023 guideline 1.2.6 |
| 7 | Blood rows have no cycle day or "fasting" field | Hormone and sugar results depend on these (oestradiol, LH, FSH, glucose, lipids). Not needed for the two sample rows, but the form should allow them. | Optional fields: "Day of my cycle", "Fasting: yes / no". | Exeter lab pages for LH, oestradiol, glucose, cholesterol (research §5) |
| 9 | "Thank you for recording today. That is all you need to do." after a 9 out of 10 | Read literally, this tells a woman who has just recorded severe pain that nothing else is needed. The NHS says severe or worsening pelvic pain is a reason to call 999. The app rightly does not react to her number, but it should not reassure either. | "Thank you for recording today." plus the same small "Need help now?" link that sits on Today. | NHS pelvic pain page (research §10.4) |
| 13 | "Emergency · Call 999 or go to A&E" with no "when" | The card gives numbers but none of the NHS wording about when to use them. A woman in pain cannot tell from this whether her situation counts. | Add a tap-through, the same for everyone, quoting the NHS lists in research §10.4 (999 list and 111 list for pelvic pain). | https://www.nhs.uk/conditions/pelvic-pain/ |
| 13 | "NHS 111 · Urgent advice, day or night" | "Day or night" was not on a page I opened. For mental health the NHS says "call 111 and select the mental health option"; the card does not say this. | "NHS 111 · Urgent advice. For mental health, choose the mental health option." Confirm hours on an NHS page. | NHS urgent mental health page (verified now) |
| 13 | "Your GP surgery · Something new or different for you" | Sensible, but the wording is ours and decides who she contacts. | Keep; clinician to confirm. | — |
| 13 | No line for someone at risk of harming herself | The NHS says call 999 or go to A&E if "you do not feel you can keep yourself or someone else safe". | Add that sentence under Emergency. | NHS urgent mental health page (verified now) |
| 14 p1 | Diagnosis paragraph stops at the list of tests | Leaves out the point most useful to this user: a normal scan does not rule endometriosis out, and there is no blood test. | Add: "A normal scan does not rule out endometriosis. There is no blood test for it." | NICE NG73 1.5.4, 1.5.8; RCOG leaflet |
| 14 p2 | "A doctor looks for at least two of these three." | Leaves out that other causes must be ruled out first, and that the scan or AMH is not needed when the first two are both present. Without this it reads as a self-check. | Add: "A doctor also has to rule out other causes. If the first two are both present, a scan or AMH test is not needed." | 2023 guideline 1.4.9, 1.5.2 and summary text |
| 14 p2 | "Persistent tiredness." | Not the NHS wording. | "Feeling very tired." | NHS page (verified now) |
| 14 p2 | "Blood tests for hormone levels and insulin resistance." under "Tests a GP may arrange" | The NHS says the GP "may arrange tests with a reproduction or hormone specialist". The 2023 guideline says insulin tests are "not recommended in routine care". The two sources differ. | "A GP may arrange tests with a specialist: blood tests for hormone levels, and sometimes a scan." Clinician to settle the insulin wording. | NHS diagnosis page; guideline 1.9.12 |
| 14 p2 | NHS symptom list | Omits "thick, dark patches of skin on the neck or armpits", which the 3-monthly check asks about. | Add it, so the question has a visible reason. | NHS page (verified earlier) |

### 1.2 Reading pages, sentence by sentence (phone 14)

**Endometriosis page**

| Sentence | Status |
|---|---|
| "Sources: NHS, reviewed August 2024. NICE guideline NG73." | Verified earlier (NHS page reviewed 27 August 2024; NG73 updated 11 November 2024) |
| Symptoms the NHS lists (all eight) | Verified earlier. Shortened fairly. NHS also lists pain or bleeding in other places such as the chest; omitted. |
| "NICE tells doctors to suspect endometriosis when someone has one or more of a list of symptoms, such as long-lasting pelvic pain, or period pain that affects daily activities." | Verified earlier (NICE 1.3.1). "Long-lasting" for "chronic" is a fair gloss. |
| "Doctors are also told to ask whether a close relative has it." | Verified earlier (NICE 1.3.2, "first-degree relatives") |
| "A GP asks about symptoms and family history and may examine you." | Verified earlier (NHS; NICE 1.3.5) |
| "Tests can include an ultrasound scan, an MRI scan, or a laparoscopy (keyhole surgery with a camera)." | Verified earlier (NHS). "With a camera" is our gloss: not verified. |
| "Only a doctor can diagnose endometriosis." | Not verified as a quoted statement. Reasonable; clinician to confirm. |
| "If your symptoms affect your daily life, the NHS says to see a GP." | Verified earlier (NHS endometriosis page) |

**PCOS (PMOS) page**

| Sentence | Status |
|---|---|
| "PCOS, now also called PMOS" | Verified earlier (NHS page title; Verity; Endocrine Society release) |
| "Sources: NHS, reviewed June 2026. International PCOS guideline 2023." | Verified earlier (30 June 2026) |
| Symptoms list | Verified earlier, except "Persistent tiredness" (NHS says "feeling very tired", verified now) |
| "Symptoms can be mild or severe. Some people have none." | Verified earlier |
| "A doctor looks for at least two of these three." and the three items | Verified earlier (guideline; WHO; RCOG), but incomplete: see 1.1 |
| "or a raised AMH blood test" | Verified earlier (guideline 1.5.1, adults only; the heading says adults) |
| "Blood tests for hormone levels and insulin resistance." | Verified earlier as NHS wording, but conflicts with guideline 1.9.12: see 1.1 |
| "An ultrasound scan of the ovaries, only if you are over 18." | Verified now (NHS: "An ultrasound scan will only be done if you are over 18 years old.") |
| "Only a doctor can diagnose PMOS." | Not verified as a quoted statement |
| "If your symptoms affect your daily life, the NHS says to see a GP." | Verified now (NHS: "your symptoms are affecting your everyday life, work and relationships") |

### 1.3 Help card numbers (phones 3 and 13)

| Text | Status |
|---|---|
| 999, "go to A&E" | Verified earlier (NHS pelvic pain page) and now (NHS mental health page) |
| 111 | Verified earlier and now. "Day or night": not verified. |
| "Samaritans · To talk to someone, any time, free · 116 123" | Verified now. NHS: "call 116 123 to talk to Samaritans". Samaritans: "free to call from both landlines and mobiles"; "Open 24 hours a day". |
| "Shout · Text SHOUT, any time, free · 85258" | Verified now on Shout's own page: "text the word 'Shout' to 85258"; "free, confidential and 24/7". The NHS page I opened does not mention Shout, so NHS backing for it is not verified. |

### 1.4 Checked and fine
Test names and units on phone 7: "Haemoglobin (FBC)" in g/L and "Ferritin" in µg/L match NHS lab pages (labs print "ug/L"; accept both). "Lab's range, as I copied it" and "It never judges a result" are right. Body map on phone 4 labels "your right / your left" the correct way round. The zone list on phone 18 matches research §10.3. Period list gives counts with no "regular" label.

---

## 2. `13c-flagship-first-run.html`

| Phone | Exact text | What is wrong | Better wording | Source |
|---|---|---|---|---|
| 2 | "0 = no pain 10 = worst pain you can imagine" | Same anchor mismatch as above. | One anchor everywhere. | — |
| 6 | "I confirm I am 18 or over." | Not an error. Note for the owner: most women say symptoms began at 17 or under, and NICE covers under-17s. An adults-only app misses them; that is a legal choice, not a clinical one. | — | Endometriosis UK 2026 report; NICE NG73 1.3.1 |
| 10 | "Why we ask. Doctors are told to ask what matters most to you." | True for PCOS (guideline 2.1.2). For endometriosis NICE says to take account of her "priorities". Acceptable. | Keep. | Guideline 2.1.2; NICE NG73 1.2.2, 1.9.1 |
| 11 | "How long you have had symptoms is one of the first things a doctor asks." | Not from a source; it is a reasonable gloss of NICE's "persistent or recurrent symptoms". | "How long symptoms have lasted matters to a doctor." | NICE NG73 1.5.5 |

Everything else matches section 10.2: question order, options, "PCOS now also called PMOS", the added "Something else" and "I'm not sure" options (good additions), and the reminder line.

---

## 3. `13d-flagship-check-in.html`

| Phone | Exact text | What is wrong | Better wording | Source |
|---|---|---|---|---|
| 1 | "...doctors trust it more than an average." | My wording in 10.2, and it overstates. The source says worst-pain reports "tend to be more reliable than average pain reports". It says nothing about doctors' trust. | "The worst point of the day is easier to remember than an average." | Guan 2022 |
| 3 | "These are the signs the NHS uses for a heavy period." | The NHS says "You may have heavy periods if you...". "Uses" sounds like a test she passes or fails. | "The NHS lists these as signs of heavy periods." | https://www.nhs.uk/conditions/heavy-periods/ |
| 3 | Four signs shown | Wording matches the NHS. Missing for cup users: "or empty your menstrual cup more often than is recommended". | Add "or emptied my cup more often than recommended" to the first option. | Same page |
| 4 | "When symptoms get in the way of daily life, doctors are told to refer you." | My wording in 10.2, and it is too strong. It reads as a promise of referral and as advice. NICE lists this as one of several reasons to refer. | "How symptoms affect daily life is one of the things NICE tells GPs to look at when deciding about a referral." | NICE NG73 1.5.5 |
| 5 | "Pain relievers" chip; "Pain relievers: did it help?" | US word; grammar. | "Painkillers: did they help?" | — |
| 6 | Sample note: "Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired." saved after 9 out of 10 | With pelvic pain, "feel faint, dizzy or lightheaded" and pain that is "severe" are both on the NHS 999 list. The sample shows the app accepting this and moving on. The app must not triage, but the mockup should show the fixed "Need help now?" link on this screen. Reviewers will notice. | Keep the note (it is the persona's), and add the always-there help link to this screen and the Saved screen. | https://www.nhs.uk/conditions/pelvic-pain/ |
| 7 | "I saw blood in my pee" / "I saw blood" as answer options, with nothing else on screen | Blood in pee or poo with pelvic pain is on the NHS 111 list. Recording it silently is the legally safe design, but the same help link should be on this screen for everyone. | Add the fixed link. Clinician to decide wording. | Same page |
| 7 | "Pain when you pee around your period is one of the signs NICE lists." and the poo line | Verified earlier. NICE: "period-related or cyclical urinary symptoms, in particular, blood in the urine or pain passing urine" and "painful bowel movements". | Keep. | NICE NG73 1.3.1 |
| 8 | PCOS tiredness: "Tiredness is a real symptom. It often gets missed." | That line rests on an endometriosis study. For PCOS the support is the NHS symptom list. | "'Feeling very tired' is on the NHS list of symptoms." | NHS page; Ramin-Wright 2018 is endometriosis only |
| 8 | Tiredness "0 = not tired · 10 = worn out" in both sets | Correct. Same direction as pain; the energy scale has gone. | Keep. | — |
| 8 | "Spots and oily skin can be part of PCOS (PMOS)." | Verified earlier. | Keep. | NHS page |
| 9 | "Why we ask. Sleep and pain affect each other." | Not supported as cause and effect. The review found sleep quality was linked with mood in endometriosis. | "Doctors often ask about sleep." For the PCOS set: "Poor sleep is more common with PCOS (PMOS)." | van Barneveld 2022; guideline 1.10.1 |
| 9 | Sleep options include "Nothing in particular" | Not an answer to "how did you sleep?". | Remove, or "I'd rather not say". | — |
| 9 | "PHQ-4 official wording goes here. A doctor reads your answers, the app doesn't." | Correct placeholder. I did not open the item wording; it must be pasted from the official site. | Keep. | https://www.phqscreeners.com/terms |
| 9 | "Need to talk to someone now? Help now: Samaritans, Shout, NHS 111" | Good. Add 999 for immediate danger. | "...NHS 111. In an emergency, 999." | NHS urgent mental health page |
| 9 | Snoring question (W1a) not visible | Guideline asks clinicians to check this in PCOS. May be off-screen. | Confirm it is in the PCOS weekly set. | Guideline 1.10.2 |
| 10 | "Do you have dark, thick hair in any of these places?" with only "Face" and "Body" | Too coarse to be useful, and it does not match the sample report, which shows "chin" and "tummy". The guideline's method scores named areas. | Named areas with our own drawings (for example upper lip, chin, chest, tummy, back, thighs), pending the published area list. | Guideline 1.3.5, 1.3.7 |
| 10 | Hair removal question not visible ("then: how much it bothers you") | This is the most important item in the set: the guideline says self-treatment "is common and can limit clinical assessment". The sample report quotes "I remove hair every week", so it may exist off-screen. | Confirm it is asked, straight after the hair question. | Guideline 1.3.5 |
| 10 | Dark skin patches and "changed quickly" questions not visible | Both are in section 10.2 (H5, H7). | Confirm they exist. H7 needs clinician-approved wording. | NHS page; guideline 1.3.7 |
| 10 | "The guideline says your own view counts." | Verified earlier ("self-assessment ... has a high degree of validity"). | Keep; name it once as "the 2023 PCOS guideline". | Guideline 1.3.7 |
| 12 | "Family history · Mum, sister or daughter with endometriosis or PCOS (PMOS)" | NICE supports asking for endometriosis. For PCOS I did not verify a family-history recommendation. | Keep the field; do not cite NICE for the PCOS half. | NICE NG73 1.3.2 |
| 12 | "Contraception I'm on · It can change your periods and some blood test results" | Verified earlier. | Keep. | Guideline 1.2.6 |

Hair is no longer a daily question, "flooding" has gone, and the pain-quality chips are the sourced ones. All good.

---

## 4. `13e-flagship-doctor-report.html`

| Phone / page | Exact text | What is wrong | Better wording | Source |
|---|---|---|---|---|
| Print p1–p3 | Headings run 1–5 on page 1; "Day by day", 7, 8 on page 2; 6, 9, 10, then "1 My questions" on page 3 | Two things differ from the GP order in 10.4 in a way that matters. (a) "Medicines and treatments" (6) is on page 3. Failed first treatment is a NICE referral reason, and a GP may read only page 1. (b) Her questions print last, though heading 1 says they print first. | Put a short "What I've tried" block on page 1 (three lines are enough), and her priority and questions under heading 1. Keep the numbers in reading order. | NICE NG73 1.4.2, 1.5.5 |
| Print p1 §3 | "Symptoms I have recorded" lists only tummy pain, leg pain, heavy bleeding | Fine for Sam. But the layout has no place for the other NICE symptoms when she has recorded them. | Show a row for each recorded: pain when peeing, pain when pooing, pain with sex, with day counts. Never show a row she has not recorded. | NICE NG73 1.3.1 |
| Print p1 | "Deep inside or bottom · 1 · August" | Same merge as in the flagship file. | Two separate rows. | NICE NG73 1.3.1, 1.5.6 |
| Print p1 | Body map shows "4" on each leg, front and back | Reads as if both the front and the back of the legs were chosen, or as 8 or 16 days. The lower back day is not drawn on the back figure. | One number per chosen zone, on the side she chose; draw the lower back entry. | — |
| Print p1 §4 | "three cycles" beside a chart with four period blocks | Minor mismatch. | "four periods" or drop the label. | — |
| Print p2 §8 | "Close relatives with endometriosis or PCOS (PMOS): not added." | Fine. | Keep. | NICE NG73 1.3.2 |
| Print p3 §9; phone 6 | "On the pill" column | As above: say hormonal contraception. | "Hormonal contraception at the time". | Guideline 1.2.6 |
| Phone 1 | "3 of the 10 symptom days were also period days (19, 21 and 23 September)." | A count of her entries, so allowed. A doctor could read it as "pain is mostly not with periods", which matters clinically. With 18 unrecorded days it may mislead. | Keep, and print "18 days with nothing recorded" beside it, as page 1 already does. | — |
| Phone 2 | "Family history · Doctors are told to ask about close relatives" | True for endometriosis only. | "NICE tells doctors to ask about close relatives with endometriosis." | NICE NG73 1.3.2 |
| Phone 5 | GP / Gynaecologist switch | Not shown what the gynaecologist order is. 10.4 asks for scans and operations, bowel and bladder, and fertility blocks. | Show the second order in a mockup before build. | NICE NG73 1.5.6, 1.6.2, 1.9.1 |
| Phone 6 | "Testosterone · 2.1 nmol/L · lab's range 0.3 to 1.7 nmol/L" | Name and unit are right. The sample range is close to one real lab's female range (Exeter 0.3–1.68). Acceptable as a labelled sample. | Keep, with SAMPLE visible. | https://www.exeterlaboratory.com/test/testosterone/ |
| Phone 6 | "SHBG · 24 nmol/L · lab's range 32 to 128 nmol/L" | Name and unit are right. This range is not from a lab page I opened (Gloucestershire prints different figures). Fine as an invented sample; must never ship as a default. | Keep, with SAMPLE visible. | Gloucestershire SHBG page |
| Phone 6 | Hair: "chin 'a little', tummy 'some'. I remove hair every week." | Good content, but the check-in only asks "Face" and "Body". | Make the question match (see section 3). | Guideline 1.3.5 |
| Phone 6 | Whole sample page: long gaps between periods, testosterone marked outside range, hair, spots, low mood | Each item is her own record, and nothing is labelled or added up, so it is on the right side of the line. Put side by side they are the three things the reading page lists. Worth a legal glance, since the page must not look like a criteria checklist. | Keep the order by GP heading, not by diagnostic criterion. | Spec §3 |
| Phone 6 | "Mood · 'Low' on 8 days. 'Worried or on edge' on 5 days." | Counts of her words; fine. No PHQ-4 total is shown, which is right until the legal view is in. | Keep. | — |
| All | "Recorded by the patient ... Not a clinical record. Not checked by a clinician." | Right. | Keep. | — |

Print page 1 otherwise follows the 10.4 GP order for headings 1 to 5. The chart shows single days with bleeding underneath and marks unrecorded days, which is what section 7.1 of the research asks for.

---

## Must fix before any real user sees it

1. **Help card (flagship 13):** add the NHS "when to call 999 / 111" wording as a fixed tap-through, the self-harm safety sentence, and the 111 mental health option. Numbers alone are not enough.
2. **Two overstated "why we ask" lines (13d phones 1 and 4):** "doctors trust it more" and "doctors are told to refer you". The second reads as a promise of referral.
3. **PCOS reading page:** add that other causes must be ruled out and that a scan or AMH is not always needed; change "Persistent tiredness" to the NHS words; settle the insulin wording.
4. **Endometriosis reading page:** add "A normal scan does not rule out endometriosis. There is no blood test for it."
5. **"Deep inside or bottom":** split into two places everywhere it is summarised.
6. **"That is all you need to do."** after a saved entry: remove the reassurance; show the fixed help link on the Saved, free-text and pee/poo screens.
7. **3-monthly hair check:** named body areas, and confirm the hair-removal, dark-patches and rapid-change questions exist.
8. **Printed report:** treatments tried and her questions belong on page 1.
9. **One pain anchor** across all files; **"hormonal contraception"** in place of "on the pill"; UK medicine words in anything the app supplies.
10. **"Sleep and pain affect each other"** and the PCOS tiredness line: replace with the sourced wording.

## Needs a clinician's sign-off

1. Both reading pages in full, including "Only a doctor can diagnose..." and the laparoscopy gloss.
2. The whole "Need help now?" card and its tap-through: which NHS lists to quote, how to word "new or different for you", and whether Shout sits beside NHS numbers.
3. That the app stays silent when she records blood in pee or poo, shoulder-tip pain, or dizziness with severe pain, relying on a fixed help link. This is a safety decision as well as a legal one.
4. The rapid-change hair line ("Tell your GP about this") and the list of body areas for the hair check.
5. The support message beside the PHQ-4 questions, and whether any total is shown (also for the legal agent).
6. The pain-quality chips and the two ends of the 0–10 scale.
7. The gynaecologist page order, once drawn.
8. The age-18 limit, given how many women say symptoms began before 18 (owner and legal).
