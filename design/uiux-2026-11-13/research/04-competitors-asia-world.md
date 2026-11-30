# 04 · Competitors and references: Asia and rest of world

Status: COMPLETE (13 Nov 2026). Sections A to E below.

Method: App Store search and lookup API per country store (cn, jp, kr, in, ...), store screenshots downloaded to
`design/uiux-2026-11-13/refs/<app>/NN.jpg` and opened one by one or as three-up contact sheets (`sheet-N.jpg`, made
from the same files). Reviews from the App Store customer-review RSS feed per country. Articles and papers fetched
from the web. Nothing below is from memory; where something could not be checked it says so.

Caveat on screenshots: these are the publisher's own marketing screenshots from the store listing, so they show the
screens each company is proudest of, usually with a headline added above the phone frame. They are real product UI
but not a full walkthrough.

All paths below are relative to `/Users/ziba/projects/zeebahealth-app/design/uiux-2026-11-13/refs/`.

---

## A. App by app

### CHINA

#### 1. 美柚 Meiyou ("Meet You") — the market leader
- Store (cn): id 634896669, Xiamen Meet You Co., rating 4.84 from 3,101,167 ratings, free, first released 2013, v9.13.10. Title: "Period · trying to conceive · pregnancy · parenting & family edition".
- Audience: every Chinese woman from first period to motherhood; four life-stage "modes".
- Screens:
  - `meiyou/01.jpg` "Four modes: record every bit of growth". Four huge pastel cards (pink period, lilac conceive, blue pregnant, cream parenting), each with one soft 3D icon and a two-phrase subtitle. Nothing else on the screen.
  - `meiyou/03.jpg` Period mode. Month calendar with period days as solid hot-pink (#FF4D88) rounded squares, predicted days in green/purple numerals. Below: a log panel where each row is one question answered by tapping icons: "Period finished? [Yes|No]", "Flow" = 5 droplets, "Period pain" = 5 lightning bolts (2 lit). No sliders, no numbers.
  - `meiyou/04.jpg` Conceive mode. Pink hero card "Today is predicted ovulation day" with a ring showing "chance 72.2%"; smooth area curve of chance across the cycle with today's value in a callout.
  - `meiyou/05.jpg` Pregnancy mode. Hero card with week/day, baby length and weight, and two plain sentences "Baby's changes / Mum's changes". "Can I eat it?" lookup (lychee: "eat less in pregnancy").
  - `meiyou/07.jpg` Home. Pink hero "4 days until your period · next expected 11 June" + content feed below (doctor-bylined articles), a gold-ingot "check-in" (签到) reward button in the header.
  - `meiyou/08.jpg` "Health analysis". Last cycle "29 days [Normal]", "7 days fewer than the previous", "last six months 32 ± 2 days [Regular]", then horizontal bars per cycle (29, 36, 34 days) drawn against a shaded "normal range 21–35 days" band, with "5 days late / 3 days late / 1 day early" at the right of each bar.
  - `meiyou/09.jpg` "Her circle" community: sub-forums, user level badge (LV.4), a highlighted "warm comment" with "23 sisters sent warmth".
  - `meiyou/02.jpg`, `06.jpg` family baby album (not relevant).
- Does best: (1) one question per row answered with tappable icons; (2) the cycle bar chart with the normal band drawn behind the bars, the single clearest "is this normal?" chart seen in this study; (3) status chips in plain words (正常 Normal, 规律 Regular) next to every number.
- Tab bar: Home · Record · Her circle · Pomelo Street (shop) · Me. Commerce and community are two of five tabs.
- Pattern worth borrowing: icon-scale rows for pain and flow; bars-against-a-normal-band; one-line verdict-free status chips ("3 days later than last time").

#### 2. 大姨妈 Dayima ("Auntie Flo")
- Store (cn): id 527809600, Chengdu Guiyi Technology, 4.57 from 42,523, free, 2012, v9.3.1. Title: "period assistant, women's health guide community". Badge on every screenshot: "App Store editors' choice 9 times".
- Screens (`dayima/sheet-1.jpg`, `sheet-2.jpg`; originals `dayima/01.jpg`–`05.jpg`):
  - 01 Home: lilac hero card "13 days until period · ovulation phase · chance 87% · [+ Record now]" then a Xiaohongshu-style two-column photo feed (dating, relationships). Mascot (red-hooded girl face) sits in the centre tab.
  - 02 "Cycle statistics": a two-line chart, cycle length (purple, 61/34/49/52/17) above period length (pink, 6/6/6/6/7), with a Normal / Late / Early label per point, and a table for the selected cycle.
  - 03 "Live health report": the mascot's avatar announces "Today's health report is updated!". The report then lists "pain level: moderate", "colour: dark red (suggests possible stagnation)", and under "common cause guesses": "endometriosis, adenomyosis, fibroids, endocrine abnormality...".
  - 04 Community "hundreds of millions of women companions": all-female groups, hot topics.
  - 05 "Fast consultation and prescriptions": a three-step bar (describe symptoms > assign doctor > consult), a doctor card "top-tier hospital doctor · replies in 3 minutes · 1,000,000+ consultations · 98% positive", and a **"consultation card" (问诊卡): "Patient: female | 22 | phone · Complaint: irregular periods, period pain"** that is sent to the doctor before the chat starts. Service "provided by JD Health".
- Does best: the consultation card, a tiny structured summary handed to the clinician first. The two-line cycle chart.
- Warning for Zeeba: screen 03 names likely conditions from logged symptoms. That is exactly the "verdict" Zeeba must never give; it is shown here only as what the Chinese market tolerates.
- Pattern worth borrowing: the consultation card (who, age, main complaint in the patient's words, how long) as the first block of the doctor summary.

#### 3. 暖悦 Nuanyue ("Warm Joy") — 2025 newcomer, mascot + AI led
- Store (cn): id 6743145369, Beijing Gameley, 4.84 from 4,381, free, released March 2025, v2.5.2.
- Screens (`nuanyue/sheet-1.jpg`–`sheet-3.jpg`; originals `01.jpg`–`08.jpg`):
  - 01 Home: week strip, a big ring "5 days until period ends [Record period]", and below it the mascot (a glossy 3D pink bunny, "暖小悦") in a speech-bubble card: "Today is day 1 of your period, dear; lie down more and keep your tummy warm~", next to a pink "+ Record symptoms" tile. Tab bar has a centre "Ai" button.
  - 04 "AI daily analysis": "Period 3 days late"; the same bunny now looks worried inside the cycle ring; "body changes" text, icon chips (temperature up, tired), "late-period analysis" with habit chips (late nights ×6, mood swings ×5, greasy food ×2).
  - 05 "AI cycle analysis": phase bar (period/follicular/ovulation/luteal), gauge "29/30 Normal", a radar chart scoring cycle length, regularity, pain, flow, symptoms, and "health index ★★★★".
  - 06 Calendar with pastel dots per phase; mood row of 3D emoji faces (excited, in love, content, confident, angry).
  - 07 AI assistant: "Hi, I'm Nuan Xiaoyue. Today is day 1 of your period, please check today's to-dos": a **three-item checklist "Today's to-do: record period symptoms / record body symptoms / record skin"** beside "Do: carry supplies, sleep an hour earlier / Avoid: late nights, alcohol, hard exercise" (宜/忌, the almanac format every Chinese reader knows). Suggested questions. Hold-to-talk voice input.
  - 08 "AI friends": five photoreal personas (warm doctor, fitness coach, health adviser, psychologist, confidante).
- Does best: mascot changes expression with the state of the data (happy / worried); a short daily to-do instead of an empty form.
- Pattern worth borrowing: "Today's to-do" checklist of 3 recordings, ticked off as she goes. (Note Zeeba rule: Wren must not react to the pain number, so the worried-bunny pattern does NOT transfer.)
- Reviews (cn, most recent 40): loved for calm and plain words: "Clean, generous, good-looking page, no mess, and it doesn't manufacture anxiety"; "Period is called period (月经)! Refusing period shame" (two separate reviewers praise it for not using the "auntie" euphemism); "No weird community feed, only my own records and some health handbooks, love it"; "this kind of app really feels warm". Hated: ads creeping in ("lots of pop-up ads, and it vibrates"), crashes after update, lost data, "the newly added shop is unnecessary, please remove it".

**Reviews for Meiyou and Dayima (cn, most recent 40 each).** The pattern is overwhelming and is the single most useful finding from China:
- Meiyou loves: "Recording every month is so convenient"; "Predicts accurately, it comes on the day it says"; "I can never remember, with Meiyou I don't have to worry".
- Meiyou hates: ads and anxiety-selling. "The experience gets worse and worse... after every record a pop-up sells anxiety, e.g. I record [withdrawal] and immediately it pops up '80% of people get pregnant'"; "It deliberately marks you 'seriously abnormal' to create anxiety, just to make you buy membership! My period was two days late and it says seriously abnormal, disgusting"; "Used since 2014, always free, now the cycle reports need VIP... will this leak women's privacy?"; "Splash ad opens Taobao if the phone shakes" (a mother: "the baby cries, I rock her, and the shake sends me into an advert"); men posing as women harassing in the community. One request worth noting: "please add a place to store health-check reports (9 photos, editable title)... the diary only allows 3 photos".
- Dayima hates: 20+ of the latest 40 reviews are one-star about adverts ("the splash ad holds me for 10 seconds", "the X is tiny", "it has become an advertising platform"), and the community: "This is a period assistant, not an app for discussing affairs"; "explicit topics... I used it for nearly 5,000 days, I couldn't bear it and deleted my account"; "Let me export my data and I'll delete you".
- Lesson: the Chinese giants won on a 3-second daily log and lost their users' affection through ads, community sleaze, paywalled reports and alarm words like "abnormal". Zeeba's promise (no ads, no feed, her data exportable, never "abnormal") is exactly what these reviewers ask for.

#### 4. 姨妈来咯 Yima Laile ("Auntie's here") — the minimalist one-person app
- Store (cn): id 1209759365, an individual developer (韩重赞), 4.82 from 69,011, free, 2017.
- Screens (`yimalaile/sheet-1.jpg`, `sheet-2.jpg`; originals `01.jpg`–`07.jpg`):
  - 01 Home: salmon background (#FF7A85), one white card. A ring made of small dots, one dot per day of the cycle (pink = period, green = "safe", yellow = ovulation), with a giant numeral "Day 7" in the centre and three small date flags on the ring (next period, period ends, ovulation ends). One full-width green button: "Period has gone". Nothing else.
  - 02 Statistics: paired thin bars per cycle (green cycle length, pink period length) with the numbers in a row above; two big numbers below: "6-month average cycle 31 days · average period 7 days"; one grey line of explanation.
  - 03 Calendar: dots under dates; four quick marks at the bottom (intimacy, pain, happy, sad).
  - 05 "Choose quick marks": a single list with a coloured round icon per item (pain, soreness, heavy, light, odd colour, bleeding, insomnia, sleepy, took medicine) and a tick at the left. 06 lock-screen and home-screen ring widgets. 04 colour themes.
- Reviews: "No ads, very clean, used it for years"; "Simple, only the functions I need"; complaints: cannot back-fill old cycles; "'Safe period' is not a medical term, change it"; "why say 'auntie' and not 'period'?".
- Pattern worth borrowing: the one-card home with one number and one button; lock-screen widget; user-chosen quick marks (she picks which 4 symptoms sit on her Today).

#### 5. 西柚 Xiyou ("Grapefruit")
- Store (cn): id 1334613010, Beijing Ark Inspiration, 3.81 from 334 (small on iOS), 2018. "Simple edition".
- Screens (`xiyou/sheet-1.jpg`; `01.jpg`–`06.jpg`): 01 one screen holds the month calendar and, directly under it, the day's log as icon rows: period started (toggle), flow (5 drops), pain (5 bolts), intimacy, mood (5 little chick faces), good habits (5 icons). 02 "Cycle analysis, clear at a glance": three counts (6 cycles recorded · 2 abnormal cycle lengths · 1 abnormal period length), an "abnormal 25% / normal" split bar, then one horizontal bar per cycle with a dot row beneath for period days and a dashed "expected 30" line. 03 flow analysis: one row of small squares per period, darker = heavier.
- Pattern worth borrowing: the flow "heat strip" (one row per period, colour depth = heaviness), a compact way to show heavy bleeding to a doctor. The calendar-plus-log-on-one-screen layout.

#### 6. 丁香医生 DXY Doctor — how Chinese patients reach a doctor online
- Store (cn): id 911261462, Hangzhou Dingxiang, 4.85 from 108,470, Medical, 2014.
- Screens (`dxy-doctor/sheet-1.jpg`, `sheet-2.jpg`; `01.jpg`–`04.jpg`): calm lilac-grey (#F3F2F8) with one violet accent (#6C5CE7-ish), thin line icons, big bold black headings, lots of white space: the least "Chinese-dense" of the Chinese apps and visibly the most trusted. Home = search bar + three round actions (Ask a doctor · Look up a disease · Look up a medicine). "Ask a doctor": "Not sure which department?" search, then trust chips in one row ("top-tier hospital doctors, real-name verified · platform double quality review · doctors respond 24/7"). Disease and medicine encyclopaedias labelled "Health encyclopaedia · official DXY".
- Reviews: loved: "trustworthy for years"; "AI answers were all over the place and made me more anxious; here a real doctor gave a careful analysis and removed my anxiety"; an 88-year-old thanks the doctors. Hated: price and question caps ("39.9 yuan for two sentences", "only three questions, and asking 'are you there?' counts as one"), and privacy: "asked a question at night, got a sales call next day that knew what I'd asked".
- Pattern worth borrowing: trust chips directly under the title; restrained single-accent palette for the doctor-facing side; the question cap is a reason patients need a prepared summary (see section B).

#### 7. 春雨医生 Chunyu Doctor
- Store (cn): id 478834039, Beijing Spring Rain, 4.79 from 14,845, Medical, 2011.
- Screens (`chunyu/sheet-1.jpg`, `sheet-2.jpg`): dense super-app home (search, 10-icon grid, banners, doctor cards with hospital badges "三甲" and "top-100 hospital"), a chat with a doctor (patient's long first message, doctor's follow-up question, voice notes), "Find a doctor" by department / by disease chips / by hospital with rank ("ranked no. 1 nationally · 2,199 doctors").
- Pattern worth borrowing: doctor card anatomy (photo, title, hospital, two green credential chips: "15 years in practice", "replies fast"). For Zeeba's "find a specialist" pillar.

### JAPAN

#### 8. ルナルナ Luna Luna — Japan's default period app
- Store (jp): id 368724832, MTI Ltd., 4.58 from 58,454, free with paid plan, first released 2010, v13.6.1. Listing headline: "The period app everyone knows", gold seal "23 million downloads", and a Good Design "Long Life Design" award mark.
- Screens (`lunaluna/sheet-1.jpg`–`sheet-4.jpg`; originals `01.jpg`–`10.jpg`):
  - 02 Home: top card with three facts side by side (next period 05/15 "12 days to go", ovulation 05/27, pregnancy chance ring "slightly high"), then averages (cycle 27 days, period 6 days), then "Today's you": four rows (Body, Heart, Beauty, Diet) each with a 5-star rating and one line of advice. Navy (#1B1F5E) text on white with blush pink (#F7A8B8); dark navy round "Enter" (入力する) pencil button floating bottom-right. Tabs: Home · Period · Condition · **Consultation (受診)** · Menu.
  - 03 Calendar: big cells, crescent-moon icons for period days, soft yellow fill for the fertile window, an "icon guide" button.
  - 04 "Advice for body and heart, changes all 365 days": the stars plus a paragraph: "Don't be chased or pushed around; spend the day at your own pace. In the evening switch off the TV and read quietly...".
  - 05 Columns: search plus bordered-pill topics (PMS, skin, pre-period symptoms, "illnesses particular to women").
  - 06 Basal temperature graph: line graph over coloured phase bands, with tick boxes for confounders (fever, short sleep, alcohol, measured at a different time).
  - 07 Pill (OC/LEP) mode: "day 2 · 22 days until the break · next clinic visit 10/21 15:00 [Edit]" and a pill-sheet calendar of pink dots ticked off as taken.
  - 08 **Clinic search and booking, "Medico-compatible"**: filter chips for treatment (pill prescription...), facility type (gynaecology), and preferences: "female doctor available", "web booking", "open weekends", "online consultation", "kids' room".
  - 09 Privacy: passcode screen where the four dots are rabbit silhouettes.
  - 10 Paid plan: four tick-list cards ("period pain / PMS / cycle self-check", "alerts for when you tend to feel unwell", "doctor Q&A for worries") with the five felt rabbit characters lined up along the bottom.
- Does best: status in three facts; the pill-sheet metaphor; a dedicated Consultation tab; character restraint (rabbits appear on the passcode and paywall, never on the data).
- Reviews (jp, latest 40): loved: "came back from another app, this is easier"; "arrives exactly on the day". Hated: "Don't trust it if you're irregular... my cycle is about 50 days and I record that, can't it take that into account? It's an app only normal people can use"; pill mode "sends 'you forgot' notifications every day even though I record"; "feels like a browser, back button sometimes there, sometimes not"; "'Input complete!' pops up every time I save; I want to keep entering and it stops me each time"; "I can enter condition and mood but can't tell where to see them"; sync bugs; requests to add specific prescription drugs.
- Pattern worth borrowing: the Consultation tab; clinic filters written as what she cares about ("female doctor available"); confounder tick boxes next to a measurement. Avoid: confirmation pop-ups after every save; predictions that break for irregular cycles (Zeeba's audience IS the irregular cycle).

#### 9. ソフィBe Sofy Be — 2026 Good Design Award winner (Unicharm)
- Store (jp): id 6480158120, Unicharm (Japan's largest sanitary-product maker), 4.43 from 18,944, free, April 2024, v5.2.0. Listing claims: "Good Design Award 2026", "2 million installs", "No in-app purchases · no third-party banner ads".
- Screens (`sofy-be/sheet-1.jpg`–`sheet-3.jpg`; `01.jpg`–`08.jpg`):
  - 01/08 Home: a week strip, then a soft hormone curve drawn as two pale filled waves (blush #F6D6D3 and pale blue #D5E8EE) with **her own daily condition plotted on it as little face tokens** (a smiling sun, a neutral moon, a grey cloud). Below: "Period expected Today [Record period]" card with a deep teal-black (#1E3A40) pill button. Tabs: Home · Chat · Content · Calendar · Report. Floating dark "Record" pencil button.
  - 03 Record sheet: tabs along the top (Condition · Heart · Body · Period · Bowel · Leaks · Spotting); each section is a row of **small textured illustrations with one word under each** (Great / OK / Normal / Not great; Excited, Energetic, Refreshed, Calm, Irritable, Unstable, Gloomy, Anxious, Can't concentrate). Calm = a little island; Irritable = a spiky burst. Tapping enlarges the token in a white circle.
  - 02 Period "look-back" (振り返り): after a period ends, a full-screen card with a rainbow and confetti says "First, let's look back on how you were this period: the second half seems to have been very hard. Lots of bloating, bigger appetite, and irritability", then the tokens she logged.
  - 04 Forecast: "Your heart and body forecast for this period" in weather-forecast language: "You may feel irritable or tired. When it's hard, don't push, rest slowly."
  - 05 **Report: "Let's look back on your changes"**: a sentence first ("Compared with last week you seem to have been in tired mode; tiredness was recorded a lot"), then a two-colour blob/area chart of good days (mint) vs bad days (pale blue) over two weeks, then "this week's recording tendency" as four tokens (anxious, irritable, tired, fatigue) and one line "seems to be the luteal phase effect", then steps (3,500, −245 vs last week).
  - 06 Care and products matched to cycle phase (Sofy products listed plainly, own brand only).
  - 07 AI chat with care cards.
- Illustration style: flat with grain/noise texture, a faceless-ish woman with blue hair in a bun, orange skin tone, mustard top; muted palette (cream #FDF3F1, mustard, teal, coral). Adult, editorial, not cute-childish.
- Reviews: loved: "The icons are cute, and it's amazing this much is free"; "AI 'Bee' stays with me, a real emotional support"; one user says the product listing "at first seemed like annoying ads, but I learned an iron-deficiency test kit exists and I'm curious". Hated: "the AI chat level is too low, at least let me hide it"; "AI not needed"; "too few negative mental-state icons... I want deeper sadness, despair, apathy"; predictions off by days; requests for an anaemia item and a "tell my partner my period came" setting.
- Pattern worth borrowing: (1) the sentence-first report; (2) face tokens on a curve; (3) illustrated one-word chips for feelings; (4) the end-of-period look-back as the moment of reward (it celebrates finishing a record, not the symptoms: compatible with Zeeba's "no confetti on a symptom entry" if tied to completing a month of evidence).

#### 10. ソフィガール Sofy Girl — for teenagers (Unicharm)
- Store (jp): id 1310268776, 4.53 from 30,827, free, no ads, 2018. "For teens · safe even for first-timers · 1.3 million downloads".
- Screens (`sofy-girl/sheet-1.jpg`–`sheet-3.jpg`): cycle ring with the felt-textured white rabbit mascot pinned on today's position; "TODAY 05/11 MON period phase"; one pink pill "Record condition"; a pale-blue hint strip ("When your period starts your tummy may hurt or you may feel bloated. Try warming up and stretching."). Tapping the ring opens four speech-bubble buttons (Started · Ended · Edit · Look back). Manga lessons supervised by a named gynaecologist with photo; "challenges" that unlock new ring designs; 500+ theme combinations.
- Reviews: loved by schoolgirls ("My period started in junior high and every day was full of worry; Sofy Girl supported me... the passcode lock stops parents seeing by accident"; "learned from the manga, the illustrations are so cute"). Hated: server errors, "hard to read, hard to understand" from adults.
- Pattern worth borrowing: mascot as the "you are here" pin on the chart; named clinician with photo under educational content; rewards that are cosmetic (new look), not points.

#### 11. 頭痛ーる Zutool — pain + weather tracker with beloved mascots
- Store (jp): id 602991338, Pocke Inc., 4.33 from 71,164, Weather category, 2013. "Used by over 1 million people a month".
- Screens (`zutool/sheet-1.jpg`, `sheet-2.jpg`; `01.jpg`–`06.jpg`):
  - 01 Pressure graph: the hours where pressure drops are hatched red and stamped with a little **bomb icon "warning"**; the marketing circle says "when this mark appears, watch out for headache!!".
  - 02 Empathy screen: line drawing of a woman holding her head surrounded by the words "headache, dizziness, heaviness, stiff shoulders, back pain, swelling, low mood", and the line: "On bad-weather days you feel bad too... **that may be the pressure's fault**."
  - 05 **Record screen** (the best quick pain entry in this study): three questions on one white sheet, each a turquoise-barred heading: "Pain?" = four round faces on a grey arrow that widens from left to right (none → a bit → hurts → very bad), selected one turns pink; "Took medicine?" = none / over-the-counter / prescription icons; "Period?" = today / N days / end date.
  - 06 **"Pain Note" (痛みノート)** with three tabs: List · Calendar · **Report**. Each entry line: time, weather icon, temperature, pressure and change, the pain face, a pill icon, and her note ("ugh, head hurts, taking medicine and carrying on").
  - 04 Home-screen widget; mascots (an owl doctor "Hakase" and a cat "Maro") stand at the bottom of the graph.
- Reviews: "Easier than filling in the paper chart the headache clinic gives me, and since I'm diagnosed with migraine it's great to check whether weather is the cause; I can record medicine taken"; "When I feel ill, **I'm relieved to see it's the pressure**. Simple and easy"; "the cuteness of the characters when I open it soothes me, a favourite app"; "I use it to check my answer: 'I knew it'". Complaints: after long recording "it only ever says 'let's wait and see'... I was just recording, so I cancelled the monthly plan"; widget needs manual refresh; ads you must wait out.
- Pattern worth borrowing: faces-on-a-widening-arrow pain scale; "medicine taken?" as a first-class question (doctors ask it); the List · Calendar · Report trio; the validating sentence "it may not be you, it may be X". Warning from the reviews: recording must lead somewhere, or she stops.

#### 12. ケアミー Care.me — period and PMS sharing with a partner over LINE
- Store (jp): id 1505033077, Health & Rights Inc., 4.61 from 15,317, 2020. "No. 1 for partner sharing · 1 million users".
- Screens (`careme/sheet-1.jpg`–`sheet-4.jpg`): mint green (#3DE0B4) header on white. Home: next period "2/5 (Thu), 3 days to go"; **"Today's condition · 3 days before period": horizontal likelihood bars "83%: headache, sleepiness, irritability" and "33%: back pain, stomach ache"** built from her past logs; a pressure-change strip by hour. Partner side: LINE messages written for him: "3 days before her period. At this time irritability or sadness come easily. This is caused by big hormone shifts, it's hard to control, and she is often troubled by it herself."
- Reviews: loved: simple, no ads, "when I stopped the pill it kept my history and didn't force a prediction, I was moved". Hated: features moved behind payment ("partner notification was free, now both options are paid"); "past records are hard to see: I have to open each day one by one, and opening risks overwriting".
- Pattern worth borrowing: the message that explains her symptoms to someone else in plain, kind words (Zeeba's reader is the doctor, but the "explain me to another person" job is the same); "X% of your past cycles had headache on this day" bars, which are frequency facts, not predictions of illness.

#### 13. ペアケア Pair Care
- Store (jp): id 6502973731, Entale Inc., 4.23 from 1,566, 2024. "No. 1 by LINE friends (1 million)".
- Screens (`paircare/sheet-1.jpg`–`sheet-4.jpg`): teal (#6CC0BC) with a watercolour white bear mascot wearing a bow tie. Home ring "next period 11/13, 13 days to go"; round shortcut icons; "YUKA's condition" with yesterday/today/tomorrow tabs and star, diamond and heart ratings for body, skin, mood. **Symptom entry (05): seven labelled rows, each a coloured round icon + a horizontal scroll of line-art face chips**: Period (none/light/normal/heavy), Mood (7 faces), Symptoms (headache, chills, stiff shoulders, acne, joint pain...), Fertility treatment, Medication (painkiller, Kampo, SSRI...), Custom, Pill (not taken / taken / break). Widgets with the bear asking "Have you taken today's?" and a "Taken" button.
- Reviews: mostly about ads: "ads at every step... **checking it at the gynaecologist takes too long, so I'm switching apps**"; one long review prefers the LINE mini-app version.
- Pattern worth borrowing: row-per-category chips with "Custom" as a row; a widget that asks one question with one button. Note the review: women open these apps in front of the gynaecologist; speed there matters.

#### 14. harema — "AI condition forecast for women" (PMS, weather pain, headache, period pain)
- Store (jp): id 6447233878, SEREAL Inc., 3.67 from 97 (small), 2023.
- Screens (`harema/sheet-1.jpg`, `sheet-2.jpg`; `01.jpg`–`08.jpg`): cream (#FBF5E9) background, dusty blue (#B5D5DD) header dome, brown rounded type. **A cloud-shaped mascot sits in the header and changes with the forecast** (grey slumped cloud on a "watch out" day, yellow fluffy one on a good day) with a one-line bubble: "Today, watch out for feeling off. It's OK to rest a little~". "Today's condition forecast" = 4 sparkle marks + two reason rows ("late luteal phase: 2 days to period [caution]", "big pressure drop: 17 hPa [caution]"). Progress line: "14 more days of records until your own 'my forecast' starts". Record sheet: "How are you today?" four round faces; "Feelings?" word chips (happy, excited, calm, unstable, gloomy, irritable...); "What's off?" chips (headache, tired, heavy, stomach ache, back pain, joint pain). Look-back calendar: one face per day coloured orange/blue/grey. Report: a three-part bar "20% / 30% / 50%" of good/ok/bad days and bubbles sized by count ("you were most often unwell when pressure was rising: 7").
- Pattern worth borrowing: "N more days of records until X unlocks" as an honest progress promise; face-per-day calendar; bubbles sized by count for "when does it happen". The mascot here mirrors the forecast, not the user's pain entry.

#### 15. EPARK お薬手帳 (medication notebook) and お薬手帳プラス — the Japanese "bring your record to the clinician" habit
- Store (jp): EPARK id 952969231, Kusuri no Madoguchi Inc., 4.48 from **215,427** ratings, Medical, 2015; listing claims 7 million users. お薬手帳プラス id 947740067, Nihon Chouzai (pharmacy chain), 4.49 from 27,810; claims 2.7 million registered.
- What it is: the phone version of the paper booklet every Japanese patient carries, in which each pharmacy sticks a label for every medicine dispensed, and which the patient hands over at every clinic and pharmacy.
- Screens (`epark-okusuri/sheet-1.jpg`–`sheet-3.jpg`, `pocket-pharmacy/sheet-1.jpg`–`sheet-3.jpg`):
  - `pocket-pharmacy/04.jpg` The notebook page itself: "Basic information" (dispensing date, pharmacy, medical institution, department, doctor's name) then "Prescribed medicines", each with a photo of the box, name and dose, "once a day after breakfast · 10 days' supply", and an alarm toggle. This is a **fixed header + itemised list** record a clinician can read in seconds.
  - `pocket-pharmacy/01.jpg` list view with colour labels for where each item came from (inpatient / in-hospital dispensing / pharmacy / from the government Myna Portal).
  - `pocket-pharmacy/05.jpg` calendar with small icons per day (medicine taken, clinic visit, as-needed medicine, memo). `06.jpg` health graphs.
  - `epark-okusuri/02.jpg` import two years of medicines, health-check results and vaccinations from Myna Portal (national ID); `04.jpg` drug-interaction check in "60 seconds"; `07.jpg` whole family on one phone; `08.jpg` morning/evening blood-pressure lines auto-graphed; `03.jpg` loyalty points for registering medicines, linking, logging blood pressure, walking.
- Visual style: loud, dense, yellow starbursts and big black type on the marketing frames, but the actual in-app screens are plain blue/white tables. Trust comes from pharmacy-chain logos and the government rabbit mascot (Myna-chan).
- Pattern worth borrowing: the notebook page layout for Zeeba's doctor summary (who/when header, then itemised facts, each with a unit and frequency); "medicines tried" as a section; family-proof wording "can replace the paper notebook".

### KOREA

#### 16. 핑크다이어리 Pink Diary
- Store (kr): id 516498899, NHN Edu, 4.81 from 206,787, 2012. First screenshot is nothing but a gold seal: **"Official all-in-one period calendar of the Korean Association of Obstetricians and Gynecologists"**.
- Screens (`pink-diary/sheet-1.jpg`–`sheet-3.jpg`): blue hero "Today is day 6 of your fertile window" with a flower emblem and three date chips; magazine "everything about my body and periods, told directly by doctors"; a whole screenshot devoted to four security certifications (ISMS, ISO/DNV) stamped "APPROVED"; anonymous women-only community; paid "Couple Connect" that sends the partner a KakaoTalk alert.
- Pattern worth borrowing: lead with the professional body's endorsement and with data-security proof as marketing screens in their own right.

#### 17. 해피문데이 Happy Moonday ("Heymoon")
- Store (kr): id 1477295943, Happy Moonday Inc. (an organic-pad brand), 4.79 from 63,282, 2020. Headline: "1 in 3 Korean women aged 15–24 has joined".
- Screens (`happy-moonday/sheet-1.jpg`–`sheet-3.jpg`): the calmest palette in the study: warm off-white (#FAF8F5), clay brown (#B5745A to #C89C8C gradient), dark brown text, no pink. Home: week strip, a clay card "Expected period day 1 · it looks like your period starts today [Edit dates] [Period started]", then gentle prompts ("Before your period, let's prepare together"; "Did you take your supplements?"). Day log (02): "How are your body and mood?" one row summarising what she chose ("dizziness, appetite change, libido change") + "Add record"; "Sex life" + add; and **"Hospital visit" (병원 진료): "Heymoon OB-GYN clinic · irregular periods, vaginitis symptoms"**: a clinic visit is a first-class record type on the daily log.
  - Report (04): two tiles (average period 6 days, average cycle 33 days), then a bottom card whose **title is the finding in a sentence: "Your recent cycles are on the regular side"** and the subtitle "Once or twice they may differ from usual, so keep an eye on it", then a line-over-bars chart (33, 30, 70, 32, 36, 30) with the outlier bar in grey.
  - "Worry solver" (05): search with suggested terms (vaginitis prevention, period pain, pill side-effects, PCOS) and "1-minute quick tests".
  - Shop (03, 07, 08): half-price organic pads, subscription timed to her cycle.
- Pattern worth borrowing: sentence-as-chart-title with a reassuring second line; "hospital visit" as a log type (what was discussed, where); adult neutral palette that still feels warm.

#### 18. 봄 캘린더 Bom Calendar ("Spring calendar")
- Store (kr): id 1190438906, bomcomes Corp., 4.43 from 81,269, 2017; "2.4 million downloads".
- Screens (`bom-calendar/sheet-1.jpg`, `sheet-2.jpg`): violet (#5B3FD6) brand, a round pink blob mascot with rosy cheeks and a pencil that appears in the corner, on a "help" button and on **home-screen widgets** ("Period · day 1 · expected to end 7/9"). Calendar with coloured underlines for phases and a day panel listing medicine taken, body state (mood faces, "slightly tired, temp 36.5"), and timed to-dos. Health tab: cycle-length line chart with the average drawn as a line, period-length chart, weight chart with a shaded "healthy range" band. Pill settings with plain-language explanation under each switch.
- Pattern worth borrowing: mascot lives on the widget and help button, not on the data; shaded healthy-range band behind a line chart; explanatory sentence under every setting.

### INDIA

#### 19. Maya
- Store (in): id 492534636, Plackal Techno Systems, 4.70 from 2,104 (India iOS store), 2012; "over 10 million women trust Maya".
- Screens (`maya/sheet-1.jpg`, `sheet-2.jpg`): hand-made scrapbook style: paper texture, dotted stitched borders, handwriting-font titles, watercolour backgrounds, illustrated diverse women (sari, kimono, hijab-less mix). Home: dashed-circle date in the middle, "Progress 4/30 · next cycle 05 Dec", then colour-banded rows: symptoms (Achy, Bloated) on yellow, moods (Anxious, Sleepy) on peach, each with a tiny doodle icon; "Today's tip". Cycle graph: bars on a chalkboard.
- Pattern worth borrowing: colour-banded diary rows (one band per category) are instantly scannable; little else, the craft style has dated.
- Reviews (in): 10-year loyalists ("this app has seen the teenager in me, the youngster in me and now the adult in me"), then fury at a paywall on old data: "I've used this since 2014 and now you're asking me to pay to access my own data? Should've used a damn book"; "Every touch pops up a new ad".

#### 20. HealthifyMe (India's largest health app)
- Store (in): id 943712366, 4.55 from 66,644; "40M+ users trust Healthify · Editors' Choice".
- Screens (`healthifyme/sheet-1.jpg`): white cards on photography of a real woman; one green accent (#1FA67A); "You scored 8 on 10 [Know more]"; "Ria's take" (named AI coach) gives one paragraph then a per-item score ring (Banana 9, Granola 7). Five square shortcut tiles (Weight, Workout, Walk, Sleep, Hydrate).
- Pattern worth borrowing: a named guide's short "take" above the detail ("Ria's take:") is the same job Wren can do on Evidence: one human sentence before the numbers.

Not found on the iOS stores searched (in): Gynoveda, Veera Health, Proactive For Her. These are clinic/commerce services run mainly from websites and WhatsApp; no screenshots could be collected, so they are not assessed here. OZiva (id 1579866575) is a supplements shop app and was downloaded but not reviewed.

### MORE FROM CHINA

#### 21. 蚂蚁阿福 Ant Afu — Ant Group's AI health assistant (launched July 2025, already 57,651 ratings, 4.24)
- Screens (`ant-afu/sheet-1.jpg`, `sheet-2.jpg`): lilac glass UI, a 3D boy-doctor mascot in glasses ("Hi, I'm Afu"). Four starting buttons (read my report · AI consulting room · skin check · hospital services). **Screen 02: after the AI's answer, a real doctor reviews it: a progress line "invite doctor > doctor confirms > result returned" and a card with the doctor's photo, hospital grade and a green round stamp "Doctor approved": "I agree with Afu's analysis"**, plus a 29-second voice note. Screen 03 "Understand your report, less anxiety · red/amber/green at a glance". Screen 05: daily check-in grid (photograph a meal, weigh in, 6,000 steps), cash "red packet" rewards for 21-day check-ins, a national counter "6.69 million jin lost together".
- Pattern worth borrowing: the visible "a clinician has looked at this" stamp is the strongest trust device seen anywhere in this study. For Zeeba the honest equivalent is "format reviewed by Dr X, gynaecologist" on the report. Do not borrow: cash rewards, streak calendars.

#### 22. 好大夫在线 Haodf ("Good Doctor Online") — id 919502358, 4.12 from 5,474
- Screens (`haodf/sheet-1.jpg`): cobalt blue and white; a 3D cow in a white coat as mascot (the name puns on "good doctor"); doctor profile page with badges ("9-time Good Doctor of the Year"), patient recommendation heat 4.5, tabs: online consult · specialist service · book appointment. Hospital list with rank and "appointments issued: 133,576".
- Pattern: a professional-context mascot wears the uniform of the setting (white coat) and stands beside, never over, the doctor's information.

#### 23. 京东健康 JD Health — id 1498018017, 3.29 from 15,561
- Screens (`jd-health/sheet-1.jpg`): mint green; home shows a **blood-glucose card: "7.2 mmol/L [Normal] · TIR 70%" with a line that turns red where it leaves the range, and one sentence above it "Today's glucose fluctuated more, watch diet and rest"**; small tiles for blood pressure, lipids, uric acid. AI helper is the JD dog mascot in white; "Daily myth-buster: true or false?" voting card.
- Pattern worth borrowing: line that changes colour only where it crosses the reference band; a true/false myth card as light daily engagement that is educational, not a streak.

#### 24. 华为运动健康 Huawei Health (id 1325481372, 4.86 from 719,759) and 小米运动健康 Mi Fitness (id 1493500777, 4.84 from 1,891,458)
- Screens (`huawei-health/sheet-1.jpg`, `xiaomi-health/sheet-1.jpg`): both are airy, Apple-like, nearly monochrome with one orange accent, big numerals, rounded white cards. Huawei: an insight card whose **headline is a sentence and a comparison: "Best sleep recently: score 94, better than 99% of people"**, then two lines of explanation, a small chart, and two buttons (details · share). "Health interpretation: your readiness today is good, 87; affected by sleep and heart, down 4 from yesterday". Xiaomi: "Health summary: 11 items to watch · 11 items fine".
- Note: the cycle-tracking screens of these apps are not shown in their store listings, so they could not be assessed.
- Pattern worth borrowing: "N things to look at · N fine" as a two-chip summary; insight card = sentence, short why, small chart, action.

#### 25. MIA经期 (id 6743086984, 3.98 from 904) and three new PCOS apps on the China store
- `mia-cn/sheet-1.jpg`: full-screen storybook illustration of a pink rabbit drinking bubble tea at a window; the data ("10 days until period, expected 10 Dec") is written on the sky, with a speech bubble "before auntie arrives, order a milk tea". Cute to the point of hiding the information: a clear example of mascot overuse.
- `cyra-pcos/sheet-1.jpg` (Cyra, id 6763020313, new, no ratings): headline **"Designed for irregular PCOS cycles: does not assume 28 days, uses your real cycle lengths"**. Home ring of pearls (one per logged day) with "Day 3"; "Today's record ✓ 3 symptoms · medium"; "Weekly pattern" paragraph. Record page: flow as five beads of growing size and depth (none, spotting, light, medium, heavy); symptom chips (acne, bloating, fatigue, cramps, headache, hair loss, mood swings, brain fog, pelvic pain); mood faces; **medicines and supplements as named toggles (Metformin 500mg, Inositol 2g, Vitamin D3)**; sleep slider.
- `peach-pcos/sheet-1.jpg` (Peach, id 6774243902): a glossy 3D peach mascot as "your PCOS coach", food scanner with A–D grades.
- `pcos-ally/sheet-1.jpg` (PCOS Ally, id 6806417696): sage green, an illustrated young woman giving thumbs-up, "11-day streak, you've got this", week row of mood faces, "Today's routine" checklist, Insights tiles (Mood 3/5, Energy 3.7/5, Fatigue 3 d, Acne 1 d).
- `endo-tracker-jp/sheet-1.jpg` (Endo Tracker, id 6759827829, Japanese listing of a Western indie app): "Make your pain properly visible" · "Today's record in just 30 seconds" · a giant "7" pain score with slider, a saved-confirmation card showing "28 seconds", body map front/back with numbered pins (left lower abdomen 8, pelvis 6), pain-type chips (cramping, stabbing, pressure, burning), "Doctor report PDF · last 30 days", "No account needed · the data is yours alone". The lifestyle photo shows a woman holding a hot-water bottle.
- These four are tiny (0–2 ratings) and were all released in 2026: the condition-specific space in Asia is new and unowned.

### MORE FROM JAPAN

#### 26. あすけん Asken — character-led coaching, Japan's no. 1 diet app
- Store (jp): id 687287242, asken inc., 4.43 from 148,807, 2013; "used by over 14 million".
- Screens (`asken/sheet-1.jpg`–`sheet-3.jpg`): bright green (#12B312) marketing frames with huge white type. In-app: the dietitian character "Miki-san" (未来さん), a drawn woman in a cardigan holding a green clipboard, points at a speech card: **"Your nutritional balance was spot on! 84 points"**, with a paragraph of advice beneath ("to cut fat, choose tofu-based dishes..."). Nutrient chart: one horizontal bar per nutrient with a status tag at its left (適正 "right", 不足 "short", 過剰 "over") and a shaded target zone the bar should end inside. Lock-screen and home widgets.
- Reviews: "Encouraged by the Asken lady, I keep going every day"; "My girlfriend gets jealous, please add a male teacher too"; but also "**I hate Miki-san so much. If I could hide her it would be five stars**... honestly stressful". Others praise seeing "objectively what I ate".
- Lesson for Wren: a character who scores you is loved by some and resented by others. A judging mascot must be hideable; a mascot that only encourages and explains (never grades) avoids the resentment.
- Pattern worth borrowing: status tag + bar + shaded target zone per row.

#### 27. ラルーン Lalune (Medley Inc.) — id 479838529, 4.37 from 45,995; "9 million users"
- Screens (`lalune/sheet-1.jpg`–`sheet-3.jpg`): hot pink (#FF5C82) on white. Home: three facts (fertile day, ovulation, next period, each with "N days to go"), one full-width pink button "Period came", four square tiles (period · temperature · weight · **monthly report**), "Today's condition" mini-bars. Notification settings with one grey sentence under each switch. History table: start date ~ end date, cycle length, six rows.
- Reviews: prediction praised; hated: "too many icons I don't need (hair salon, yoga)"; "cluttered, full of promotions"; columns with titles like "4 moments men want to cheat" ("I don't open the app to learn that"); and a notification "No period entry yet 🥲" that a woman with irregular cycles found "frankly unpleasant when I'm already anxious".
- Lesson: never nag about a missing period; Zeeba's users are exactly the irregular ones.

#### 28. ルミノ Lumino — peri-menopause tracker supervised by menopause specialists (id 6753783350, 4.06 from 221, Nov 2025)
- Screens (`lumino/sheet-1.jpg`–`sheet-3.jpg`): cream with coral (#F08A6E), lime and teal; rounded word chips only, no icons: "How was your mood?" (cheerful, happy, calm, **"don't know"**, flat, irritable, gloomy, hard...) then **"What caused it?" chips (work, day off, weather, partner, children, money, sleep, cycle)**. Body: "light, fine, **don't know**, normal, tough, sluggish, heavy" then symptom chips grouped under "Body". Validated questionnaires offered by their real names (Simplified Menopausal Index, Menopause Rating Scale, Athens Insomnia Scale) with a result card "9 / 24 points". Report: pie of good/normal/bad days, "Top 3 factors that affected mood" as stacked bars, "Top 3 symptoms felt". Stage explainer card "Stage 2: early menopausal transition".
- Pattern worth borrowing: "don't know" as a legitimate answer; clinical questionnaires by name with a plain score; word chips that an older, non-technical user can read without decoding icons.

#### 29. JoyHer — menopause self-care, "joint research with Kyoto University gynaecology" (id 1640877684, 4.08 from 864)
- Screens (`joyher/sheet-1.jpg`): warm grey-pink (#F2E8E4), one giant white circle with "+ Record" in the middle of an otherwise empty home; record page "How are you feeling today?" with grey round line icons, the first option in every group being **"Nothing in particular" (特にない)**; a small brown teddy bear peeks from the screen edge. Tips grouped by the symptom she logged.
- Pattern worth borrowing: a "nothing in particular" first option makes a symptom-free day a one-tap, positive record; the mascot peeking from the edge, not centre stage.

#### 30. ルナルナ おくすり便 (Luna Luna pill telehealth) and curon — how Japanese patients are prepared for the doctor
- Store (jp): おくすり便 id 1582394472, MTI, 4.68 from 4,773; curon id 1101684249, MICIN, 4.52 from 10,236 ("6,000+ registered medical institutions").
- Screens (`lunaluna-okusuribin/sheet-1.jpg`, `sheet-2.jpg`; `curon/sheet-1.jpg`): a four-step progress line across the top of the home screen: **問診 Questionnaire > Chat > Video consultation > Payment**. The questionnaire (問診) is one question per screen with a thin progress bar and big tick rows ("contraception · relief of period pain · relief of heavy bleeding"), and it is completed **before** the doctor appears. The doctor's first chat message then only confirms identity. Felt rabbit in glasses appears on the FAQ bot only. Envelope photo: "discreet packaging".
- Reviews: convenience loved; the consultation itself criticised: "from the second visit it was conveyor-belt, under 20 seconds"; "the doctor seemed to want to finish quickly".
- Lesson: Japanese (and Chinese) remote care assumes a structured pre-visit questionnaire. Even there, patients feel rushed: 20–30 seconds of doctor attention. A summary has to land in that window.

#### 31. CureApp HT (prescription digital therapeutic for blood pressure) — id 1621255973
- `cureapp-ht/sheet-1.jpg`: "Developed by a medical-device maker" · "links with your medical institution" · Good Design Award 2024. The blood-pressure chart: one line over three horizontal coloured bands (blue normal, yellow elevated, orange high) + a small table "under 125: 1 time · 125–134: 13 times · 135+: 16 times" split morning/evening + two stacked bars with a red tick marking the treatment target.
- Pattern worth borrowing: **the count table under the chart** ("how many days fell in each band") is what a clinician reads fastest; the doctor-facing chart to copy for pain days per month.

#### 32. University of Tokyo Hospital endometriosis clinic: the paper "period notebook" (not an app; the clinical gold standard these apps replace)
- Source: hospital PDF "For those attending the endometriosis clinic for the first time", saved at `utokyo-endo-clinic/a_monshin_josei.pdf`, rendered `utokyo-endo-clinic/01.jpg`.
- What it says (translated): the clinic asks every new patient to print and bring a period-pain questionnaire and a "period notebook (pain diary)". "If you bring these two, we can grasp your everyday symptoms properly in a short time from the first visit." The notebook is **one page per month, a grid with days 1–31 across and one row per item**: menstrual bleeding (+ to ++++), bleeding outside the period, back pain (1–4), lower abdominal pain right / left / centre (1–4), "other pain (write in)", pain during sex, pain on bowel movement, pain on urination, frequent urination, bloating, diarrhoea, headache, breast tenderness, "other symptoms (write in)", and at the bottom **painkillers used: drug name, number taken each day**. "The degree can be the patient's own subjective sense." It is a **duplicate form: one copy goes to the doctor, one stays with the patient**. "It also helps judge whether treatment is working... please bring it at every later visit."
- The pain key printed for the doctor: 1 = mild, occasional; 2 = moderate, daily life possible; 3 = strong, daily life disrupted; 4 = severe, mostly lying down.
- Pattern worth borrowing: this is the most important single reference for Zeeba's doctor PDF. A specialist endometriosis clinic has already said what it wants to see: a month-at-a-glance grid, pain by location on a 4-step functional scale, bleeding by amount, painkiller counts by name, her own write-in rows, and a copy she keeps.

### ELSEWHERE

#### 33. Nabta (UAE; "no. 1 holistic health tracking app for women in the Middle East and Africa") — id 1508198107, tiny on iOS (4 ratings)
- `nabta/sheet-1.jpg`: teal gradient, a numbered cycle ring ("22 · Cycle Day") with phases written around the arc, an illustrated assistant "Aya, your care coordinator" (a woman's portrait in a circle) with speech bubbles ("Did you know your menstrual cycle is your fifth vital sign?"), illustrated cards including a woman in hijab logging on her phone, a lab-result bar "Vitamin D 30.6 ng/ml · borderline".
- Pattern: representation in illustration (hijab) done casually; a human-portrait guide rather than an animal.
- Grace Health (Africa) was not found on the iOS stores searched (ng, ke); it is Android/WhatsApp-first. MeetYou's international edition (`meetyou-intl/sheet-1.jpg`, `sheet-2.jpg`, id 1608870986, 4.84 from 28,063 on the Indonesian store, "more than 300 million downloads worldwide") is the Chinese app with English labels: same icon-scale rows ("Cramps" = 5 bolts, "End period Yes/No") and a cycle-length bar chart; proof that the tap-an-icon row travels across languages unchanged.

Downloaded but not opened (not counted as viewed): flo-jp, clue-jp, wedoctor, pingan-doctor, calomeal, mederi-pill, oziva.

---

## B. What is different about East Asian health-app design, why, and what would travel to the UK

What the evidence above shows (observed in the screenshots, not assumed):

1. **Density is in the marketing and the hubs, not in the daily log.** Chunyu, EPARK and Meiyou's home are packed (10-icon grids, banners, badges). But the screens women actually use daily are sparse everywhere: Meiyou's icon rows, Yima Laile's one card and one button, Zutool's three questions, Sofy Be's token rows, JoyHer's single "+". The winners in Asia already do "one glance, one tap" for the log. Travels: yes, completely.
2. **Characters are normal in serious contexts.** A cow in a white coat on a hospital-booking app (Haodf), felt rabbits on a pill-prescription service (Luna Luna), a government rabbit on the national ID health link (Myna Portal in EPARK), an owl professor on a pain tracker (Zutool), a bear on a menopause app (JoyHer). Adapty's review of Japanese onboarding says "many apps incorporate manga-style illustrations or mascots to soften the information-heavy approach" and names apps that use characters as onboarding guides. Mitsue-Links (a Japanese UX agency) notes such characters "convey a sense of friendliness and approachability" but may be "perceived as childish" elsewhere. Travels: partly; see section C for the rules that keep it adult.
3. **Trust is shown with seals, numbers and named professionals, on the first screen.** "Official app of the Korean Association of Obstetricians and Gynecologists" (Pink Diary), "23 million downloads" gold rosette (Luna Luna), Good Design Award marks (Sofy Be, CureApp), "supervised by Dr Nishiyama, JSOG specialist" with her photo (Sofy Girl), "joint research with Kyoto University" (JoyHer), four security certificates as a whole screenshot (Pink Diary). Adapty: Japanese onboarding screens "often include company credentials, security assurances, and links to privacy policies" because users are "more detail-oriented and cautious when adopting new digital services". Travels: yes, in a quieter British register: one named clinician, one privacy line, real numbers only.
4. **The medication notebook habit.** Japan has a 215,000-rating app category whose whole job is "carry your record to the clinician", and a specialist hospital that tells patients to bring a monthly symptom grid (A32). In China the equivalent is the consultation card (A2) and the pre-chat symptom description on DXY/Chunyu, where questions are rationed ("only three questions"). Travels: this is Zeeba's core idea, and the UK has no consumer habit for it yet. Borrow the form (fixed header, itemised rows, counts, a copy she keeps), and borrow the language: "your period notebook for the doctor".
5. **Hospital linkage inside the tracker.** Luna Luna has a Consultation tab with clinic search filtered by "female doctor available / web booking / open weekends", and a clinic-side viewer ("Luna Luna Medico") that lets the gynaecologist see her app records on a PC or tablet in the appointment (per vendor descriptions found in search; installed-site numbers not confirmed). Happy Moonday logs a clinic visit as a diary entry. Travels: the filters and the visit log, yes. A clinic-side viewer depends on NHS integration and is not a v1 idea.
6. **Community and commerce inside the health app.** Two of Meiyou's five tabs are forum and shop; Happy Moonday opens on its shop; Dayima's feed is dating gossip. This is also precisely what users hate most (reviews in A1–A3, A17: "it turned into an app for ads and shopping", "this is a period assistant, not an app for discussing affairs", "I record a symptom and a modal pushes shopping"). Does not travel, and is failing at home.
7. **Warm, second-person, slightly parental copy.** "Lie down more and keep your tummy warm" (Nuanyue), "Spend the day at your own pace; switch off the TV and read" (Luna Luna), "When it's hard, don't push, rest slowly" (Sofy Be), "It's OK to rest a little" (harema), "that may be the pressure's fault" (Zutool). A Bom Calendar reviewer: "add more of those lines, I feel peace reading it every day". Travels: yes, but British women will hear "keep your tummy warm" as patronising; keep the permission-giving ("it's OK to rest") and the validation ("it may not be you"), drop the instruction.
8. **Forecast framing.** Japanese apps borrow the weather forecast ("heart and body forecast", sparkle ratings, "caution" tags). Travels poorly for Zeeba: forecasting symptoms is prediction, which Zeeba's fixed purpose excludes; and reviews show predictions failing irregular users ("an app only normal people can use").
9. **Gamification by points and cash.** EPARK loyalty points, Ant Afu red packets, Sofy Girl unlockable skins, check-in (签到) buttons. Travels: only the cosmetic kind (Sofy Girl's new look after a challenge). Points and cash do not fit a medical-evidence tool, and streak mechanics are already ruled out.

Why (what the sources say, and their limits). The practitioner literature attributes East Asian density to script (dense characters carry more per line), to a habit of scanning information-rich pages, and to uncertainty avoidance: users "prefer to be assured rather than challenged", so more explanation = more trust (Adapty; and, as summarised in search results rather than read in full, UXmatters 2023, a Fujitsu 2025 article on "ponchi-e" explanatory diagrams, a Ferpection deck citing Hofstede, and SplitMetrics on App Store pages). None of these is a controlled study; UXmatters itself warns against over-generalising. Treat "why" as informed opinion and the screenshots and reviews as the evidence.

For the "McDonald's for women" brief (instantly comfortable for millions of ordinary women), the transferable core is: **icon-scale rows + one sentence that says what the chart means + a friendly character at the edges + visible proof of who stands behind it + a paper-like page for the doctor.** The non-transferable part is everything that monetises attention.

Sources for this section:
- Adapty, "How Japanese apps onboard users and how it differs from the West": https://adapty.io/blog/how-japanese-apps-onboard-users/ (fetched and read)
- UXmatters, "Innovating or imitating: the interplay of Western and Asian digital product design" (Dec 2023): https://www.uxmatters.com/mt/archives/2023/12/innovating-or-imitating-the-interplay-of-western-and-asian-digital-product-design.php (search summary only)
- Mitsue-Links, "Cross-Cultural Design in Japan & Colombia": https://www.mitsue.co.jp/english/global_ux/blog/201805/16_1800.html (search summary only)
- Fujitsu, "When clutter got purpose" (2025): https://global.fujitsu/en-benelux/local/blog/2025/when-clutter-got-purpose-understanding-the-role-of-cultural-context-in-ux-ui (search summary only; direct fetch was rate-limited)
- SplitMetrics, ASO design guide to Japan: https://splitmetrics.com/blog/aso-design-guide-to-japan-localization-seasonality/ (search summary only)
- University of Tokyo Hospital, endometriosis clinic first-visit instructions: https://www.h.u-tokyo.ac.jp/patient/depts/jyoseigeka/pdf/a_monshin_josei.pdf (downloaded and read)
- Luna Luna Medico descriptions: https://www.aspicjapan.org/asu/service/15078 and https://2ndlabo.com/ps1409/ (search summary only)
- South China Morning Post on Dayima's scale: https://www.scmp.com/news/china/article/1349366/app-helps-women-chart-menstrual-cycles-has-65-million-downloads (search summary only)
- No peer-reviewed interview study of Meiyou/Dayima users was found in one search; that remains a gap.

---

## C. Mascots and characters done well: 10 examples and the rules behind them

| # | App | Character | Where it appears | File |
|---|---|---|---|---|
| 1 | Sofy Girl | Felt-textured white rabbit | Pinned on "today" on the cycle ring; in corners of marketing frames | `sofy-girl/01.jpg`, `sofy-girl/04.jpg` |
| 2 | Luna Luna | Five felt rabbits (photographed puppets) | Passcode dots, paywall footer, FAQ bot; never on the data | `lunaluna/09.jpg`, `lunaluna/10.jpg`, `lunaluna-okusuribin/06.jpg` |
| 3 | Zutool | Owl professor and cat | Standing at the foot of the pressure graph; column icon | `zutool/03.jpg`, `zutool/04.jpg` |
| 4 | harema | Cloud creature | Header dome, with a one-line bubble; mood follows the forecast | `harema/01.jpg`, `harema/04.jpg` |
| 5 | Nuanyue | Glossy 3D pink bunny | Speech-bubble card under the ring; AI assistant header; worried face on late period | `nuanyue/01.jpg`, `nuanyue/04.jpg`, `nuanyue/07.jpg` |
| 6 | Pair Care | Watercolour white bear with bow tie | Marketing, LINE messages, home-screen widgets ("Have you taken today's?") | `paircare/01.jpg`, `paircare/06.jpg` |
| 7 | Bom Calendar | Pink blob with rosy cheeks | Help button, widgets, corner of marketing | `bom-calendar/01.jpg`, `bom-calendar/03.jpg` |
| 8 | Asken | "Miki-san", drawn dietitian with clipboard | Delivers the daily score and advice | `asken/01.jpg`, `asken/07.jpg` |
| 9 | Haodf | 3D cow in a doctor's coat | Beside doctor profiles and booking lists | `haodf/01.jpg`, `haodf/02.jpg` |
| 10 | JoyHer | Small brown teddy bear | Peeks in from the screen edge on the record page | `joyher/02.jpg` |
| (counter-example) | MIA | Storybook pink rabbit | Fills the entire home screen; data is secondary | `mia-cn/01.jpg`, `mia-cn/02.jpg` |

Rules that these examples (and their reviews) support:
1. **Edge, not centre.** In the trusted apps the character sits at a corner, on a pin, in a header, or peeking in (1, 2, 3, 7, 10). When it fills the screen (MIA) the app reads as a toy.
2. **It speaks in one short line, in a bubble, and the line gives permission or explains.** "It's OK to rest a little" (harema); "that may be the pressure's fault" (Zutool). Never a paragraph.
3. **It does not grade her.** The only mascot with hate mail is the one that scores the user ("If I could hide Miki-san it would be five stars"). Encourage and explain; never mark.
4. **It is absent where clinical authority is needed.** Luna Luna's rabbits are not on the temperature graph, the clinic search or the doctor chat. Haodf's cow stands beside, not on, the doctor's card. (Matches Zeeba's rule: Wren never on the Doctor tab or PDF.)
5. **Tactile, slightly imperfect rendering reads as adult.** Felt, watercolour, grainy flat illustration (Sofy, Luna Luna, Pair Care, Sofy Be) feel warm and grown-up; glossy 3D with huge eyes (Nuanyue, Peach) skews teenage. A knitted or felt Wren is on the right side of this line.
6. **Muted palette around it.** Sofy Be, harema, JoyHer and Happy Moonday pair characters with cream, clay, dusty blue. Saturated pink plus a cute character doubles the childishness.
7. **It has a job in the system UI.** Widgets (Pair Care, Bom), passcode dots (Luna Luna), the "you are here" pin (Sofy Girl), the help button (Bom). A mascot with jobs is a guide; a mascot without jobs is decoration.
8. **Its mood may follow the weather or the calendar, not her pain.** harema's cloud follows the forecast. Nuanyue's bunny looks worried at her late period, which is the version to avoid (and Zeeba's rule already forbids Wren reacting to the pain number).
9. **Let her turn it down.** The Asken reviews and Sofy Be's "let me hide the AI chat" both ask for an off switch. Offer "less Wren" in settings.
10. **Reviews show the pay-off is real.** "The cuteness of the characters when I open it soothes me, a favourite app" (Zutool); "AI Bee stays with me, a real emotional support" (Sofy Be); "add more lines, I feel peace reading them" (Bom).

---

## D. Strongest reference screens

Each list is ordered best first. Store screenshots rarely show sign-up flows, so "onboarding" here means first-impression and first-run explanation screens.

**Onboarding / first impression**
1. `meiyou/01.jpg` Four big cards, one choice: the simplest possible "what are you here for?".
2. `lunaluna-okusuribin/01.jpg` + `02.jpg` Four-step progress line (questionnaire > chat > video > payment) so she always knows where she is.
3. `lunaluna-okusuribin/03.jpg` One question per screen, thin progress bar, large tick rows.
4. `pink-diary/01.jpg` Nothing but the professional body's seal: trust before features.
5. `endo-tracker-jp/01.jpg` Promise in her words ("make your pain properly visible"), the doctor PDF and "no account needed" visible on screen one.
6. `cyra-pcos/01.jpg` "Designed for irregular cycles: does not assume 28 days". Says who it is for.
7. `harema/02.jpg` "14 more days of records until your own forecast starts": honest progress toward value.
8. `sofy-girl/02.jpg` "Safe even for first-timers" + maker's credential + mascot pair.
9. `joyher/01.jpg` University partner named above an almost empty home with one "+".
10. `nuanyue/07.jpg` Guide introduces itself and hands her a three-item to-do.

**Daily check-in**
1. `zutool/05.jpg` Three questions, four faces on a widening arrow, medicine taken, period. Fastest pain entry seen.
2. `meiyou/03.jpg` Icon-scale rows (5 drops, 5 bolts, Yes/No).
3. `sofy-be/03.jpg` Illustrated one-word tokens with category tabs.
4. `paircare/05.jpg` One row per category incl. medication and "Custom".
5. `cyra-pcos/02.jpg` + `03.jpg` Flow beads, symptom chips, named medicine toggles on one page.
6. `lumino/01.jpg` + `04.jpg` Word-only chips with "don't know", then "what caused it?".
7. `joyher/02.jpg` "Nothing in particular" as the first option in each group.
8. `xiyou/01.jpg` Calendar and the day's log on a single screen.
9. `yimalaile/01.jpg` + `05.jpg` One card, one number, one button; she chooses her own quick marks.
10. `happy-moonday/02.jpg` Day log with "hospital visit" as a record type.

**Charts / insights**
1. `meiyou/08.jpg` Bars per cycle against a shaded normal band, plain status chips.
2. `happy-moonday/04.jpg` Chart titled with the finding as a sentence plus a reassuring second line.
3. `sofy-be/05.jpg` Sentence first, then good-day/bad-day area chart, then top tokens.
4. `cureapp-ht/02.jpg` Line over coloured bands + count table per band.
5. `careme/03.jpg` "83%: headache, sleepiness" frequency bars from her own history.
6. `xiyou/03.jpg` Flow heat strip per period.
7. `harema/06.jpg` Good/ok/bad split bar and bubbles sized by count.
8. `lumino/07.jpg` Pie of days + "top 3 factors" + "top 3 symptoms".
9. `huawei-health/02.jpg` Insight card: sentence, why, small chart, action.
10. `bom-calendar/04.jpg` + `05.jpg` Line chart with average line / shaded healthy band.
(also: `dayima/02.jpg` two-line cycle chart; `asken/05.jpg` status tag + target zone bars; `jd-health/01.jpg` line that reddens outside range.)

**Doctor-facing summary**
1. `utokyo-endo-clinic/01.jpg` The endometriosis clinic's own monthly grid (rows: bleeding, pain by site 1–4, other symptoms, painkillers by name and count). The benchmark.
2. `pocket-pharmacy/04.jpg` Medication notebook page: who/when header, then itemised entries with dose and frequency.
3. `dayima/05.jpg` Consultation card: patient line + complaint in two lines, sent before the chat.
4. `zutool/06.jpg` "Pain Note" List · Calendar · Report, each line with time, context, pain face, medicine, her words.
5. `cureapp-ht/02.jpg` Count table by band, morning vs evening: numbers a clinician can quote.
6. `ant-afu/02.jpg` "Doctor approved" stamp and three-step review line.
7. `lunaluna/08.jpg` Clinic search filtered by what she cares about (female doctor, weekend, web booking).
8. `lunaluna/07.jpg` Pill-sheet calendar + "next clinic visit 10/21 15:00" on the home card.
9. `endo-tracker-jp/03.jpg` Body map with numbered pins and pain-type chips (and `01.jpg` "Doctor report PDF · last 30 days").
10. `lalune/07.jpg` Plain history table (start ~ end, cycle length): the fallback any clinician can read.
(also `chunyu/04.jpg` and `haodf/02.jpg` for doctor-card anatomy in "find a specialist".)

---

## E. Gaps and opportunities

1. **Nobody in Asia owns "evidence for the doctor" for PCOS/endometriosis.** The giants are cycle predictors funded by ads and shops; the condition-specific apps on the Chinese and Japanese stores are 2026 indie releases with 0–7 ratings. Japan's pharma companies were not found to have a consumer symptom app in the searches run (not exhaustive).
2. **The clinic has already specified the output.** The Tokyo endometriosis clinic's paper grid is filled in by hand, monthly, and physically carried in. An app that produces that page automatically, plus the count table (A31) and a two-line consultation card (A2), is a clear product no large app offers.
3. **Irregular cycles are failed by every big app.** Luna Luna ("an app only normal people can use"), Lalune (nagging "no period entry yet 🥲"), Meiyou ("two days late and it says seriously abnormal"). Cyra's headline "does not assume 28 days" is the only direct answer, from an app with no users yet. Zeeba should say this on its first screen.
4. **"Abnormal" labels and anxiety-selling are the most hated thing after ads.** Opportunity: show her numbers against a reference band with neutral words ("longer than your usual", "outside the 21–35 day range many guidelines use") and never a red verdict.
5. **Paywalling her own history destroys a decade of loyalty overnight** (Maya, Meiyou, Care.me, Happy Moonday reviews). Whatever Zeeba charges for, viewing and exporting her own records should stay free; reviewers literally ask "let me export my data".
6. **Recording must lead somewhere.** Zutool: "it only ever says 'wait and see'... I was just recording, so I cancelled". The pay-off moment should be explicit: an end-of-month "your page for the doctor is ready" (Sofy Be's look-back is the model for the moment, without confetti on symptoms).
7. **Medicines tried is a first-class field in Asia** (Zutool, Pair Care, Cyra, the Tokyo grid) and usually an afterthought in Western trackers. Doctors ask "what have you taken?"; capture name and count.
8. **"Nothing today" and "don't know" are missing from most Western logs.** JoyHer and Lumino show how to make a symptom-free or unsure day a valid one-tap record, which also makes the evidence more credible (absence recorded, not assumed).
9. **Speed in the consulting room.** A Pair Care user left because the app was slow to check "at the gynaecologist". The Doctor tab needs an instant, offline, one-screen "show the doctor" view.
10. **Widgets and lock screen** are standard in Asia (Yima Laile, Asken, Pair Care, Bom, Zutool) and are where the mascot earns its keep with a one-tap question.
11. **Trust proof is under-used in UK femtech compared with Korea/Japan.** A named clinical reviewer with photo, a plain privacy line, and one real number would do the job of the gold rosettes without the noise.
12. **Things deliberately not to import:** community feeds, shops, splash ads, check-in points and cash rewards, streak calendars (PCOS Ally, Ant Afu), mascots that react to her symptoms (Nuanyue), cause-guessing health reports (Dayima screen 03), symptom forecasts.

Limits of this study: store marketing screenshots only (no live walkthroughs, no sign-up flows); reviews are the 40 most recent per app per store, so they over-represent current complaints; several named targets could not be found on iOS stores (Gynoveda, Veera Health, Proactive For Her, Grace Health, LINE Doctor, Luna Luna Medico's clinic-side tool, pharma-company apps, WeChat mini-programs); the "why" literature is practitioner opinion, mostly seen as search summaries.

Counts: 49 apps downloaded and catalogued, of which 41 had screenshots opened and described here, plus 1 hospital document; about 220 screenshots viewed (9 one by one, the rest as three-up contact sheets made from the originals); reviews read for 19 apps.

