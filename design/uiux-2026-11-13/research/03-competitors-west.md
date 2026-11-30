# 03 · Competitors and reference designs (UK, USA, Europe, Australia)

Status: COMPLETE (13 Nov 2026). 46 apps, 339 store screenshots opened, 5,334 reviews fetched. Sections: A apps, B pattern library, C strongest reference screens, D gaps.

## How this was collected (nothing from memory)

- Store facts: Apple's public lookup service (`itunes.apple.com/lookup?id=…&country=gb`), fetched 13 Nov 2026. Ratings and counts are for the GB store unless marked.
- Screenshots: the app's own App Store screenshots, downloaded at 600 px wide into `design/uiux-2026-11-13/refs/<app>/01.jpg, 02.jpg…`. Every one was opened and looked at on contact sheets made from the same files: three at a time (`sheet-1.jpg` = 01 to 03, `sheet-2.jpg` = 04 to 06, and so on) for 30 apps, and eight at a time (`grid.jpg`, smaller, so fine print is less certain) for 16 apps: Duolingo, Moody Month, Endolog, Symptom Tracker, Wave, Oura, WHOOP, Headspace, Calm, ZOE, Noom, MyFitnessPal, Lively, PCOS Polly, Allara and Elektra. Four doctor-report screenshots were also fetched at full size and cropped (`NN-report-crop.jpg`). At most 8 to 10 screenshots per app were downloaded.
- Reviews: Apple's public review feed (GB most helpful, GB most recent, US most helpful; up to 150 per app), saved as `reviews.json` beside the screenshots. Quotes are word for word, trimmed to under 15 words.
- Limits: store screenshots are marketing pictures chosen by the developer. They show real screens but only the flattering ones, and rarely the sign-up or full question flow. Where onboarding is described, the source is named. Colour hex values are my estimates by eye from the screenshots, not measured.

---

## A. One block per app

### A1. Condition-specific: endometriosis

#### frendo (Your Friendo Ltd, Ireland/UK)
- Store: 3.38 from 16 ratings (GB). Free download; reviews report a later move to paid ("suddenly have to pay"). Updated Sep 2026.
- For: women with diagnosed or suspected endometriosis.
- Screenshots (`refs/frendo/01.jpg` to `04.jpg`):
  - `01.jpg` Symptom questionnaire, **one question per screen with a 1/20 progress bar**. Big Yes / No buttons, then two 0 to 10 number rows ("usual pain", "pain at its worst"). Navy (#1E1F5C) on white with coral (#E8604C) for the key word.
  - `02.jpg` Home: "hey Emma," in coral lower case, a navy banner "You haven't tracked anything today", then a feed of cards (illustrated cherry-blossom card, insight text "During your last cycle you experienced high levels of **stabbing pain** around 2 days before ovulation"). Navy 5-icon tab bar, no labels.
  - `03.jpg` Daily log: date as a big headline, Period switch, **0 to 10 pain row**, **pain type as round icon buttons** (Sharp, Cramping, Pulling, Stabbing, Blunt, Aching, Pulsating), **pain area as word chips** (Rectal, Upper back, Lower back, Neck, Pelvic, Vulva, Ovaries, Abdomen).
  - `04.jpg` Article page with a stock photo of women in a sunflower field.
- Does best: (1) pain described in the words endo patients use (type + area), (2) the 20-question screener at the start, (3) plain-language insight sentences tied to the cycle.
- Complaints: forced account ("I do NOT FEEL SAFE being forced to create an account"); bugs ("the app crashes right at the end"); paywall added later ("suddenly asked for monthly or yearly payment"); "The calendar is off by a day".
- Praise: "made it easier to communicate with my doctors"; "I am guilty of playing down the pain when not in pain".
- Borrow: pain type + pain area chips in her own words; one-question-per-screen screener with a visible count. Avoid: unlabelled tab icons, a forced account before she has seen anything.

#### Phendo (Columbia University, Noémie Elhadad)
- Store: 3.67 from 3 ratings (GB). Free, research app. Updated Oct 2026.
- For: people with endometriosis who agree to give data to research.
- Screenshots (`refs/phendo/01.jpg` to `07.jpg`):
  - `01.jpg` Home is just two buttons: **"Track this day"** and **"Track this moment"**, over a line-art wave. Dark red (#A01C2C) bars, white body.
  - `02.jpg` "Track this day": a grid of 10+ boxes (Day, Self management, Sleep, Foods, Daily activities, Supplements, Sex, Exercises, Menstruation, Journal) with a tick on the ones done.
  - `03.jpg` Self-management: "What did you do to self manage?" (Heat pack, Rest, Breathing, Stretching…) then **"Did it change how you feel today?" Helped / Hurt / No effect / Can't tell**.
  - `04.jpg` Custom exercises with a 1 to 5 intensity slider and the same Helped/Hurt question.
  - `05.jpg` Pain moment: "Where is the pain?" (Left pelvis, Right pelvis, Left ovary, Right ovary, Uterus…), "Describe the pain" (Dull, Pressure, Pulling, Radiating, Sharp…), "How severe?" Mild / Moderate / Severe. All as two-letter circles ("Lp", "Ra", "Mo").
  - `06.jpg` Review: month calendar with ticks and blood drops; "Most tracked self management: Rest 5 days, Heat pack 3 days".
  - `07.jpg` Insights: **front/back outline body with soft red heat spots** where pain was logged.
- Does best: (1) splits "my day" from "this moment" (a flare), (2) asks whether each thing she tried helped or hurt, (3) body heat map of where pain was recorded.
- Complaints: login and loading failures ("it just spins and won't load"; "wont send me the verification code").
- Praise: "asks the questions that I don't seem to be asked by anyone".
- Borrow: day vs moment split; "did it help?" follow-up; left/right pelvic locations. Avoid: cryptic two-letter circles, dated look.

#### ENdi (ENdi Ltd, UK)
- Store: 4.55 from 31 ratings (GB). Free with subscription. Updated 12 Nov 2026 (very active).
- For: "complex women's health" (endometriosis first).
- Screenshots (`refs/endi/01.jpg` to `06.jpg`):
  - `01.jpg` Home: cycle-day strip ("Cycle Day 16/29, 14 days until next period"), "Care Tip" card, month calendar with a red period band and dots on logged days. 4 tabs: Home, Insights, Wellness, Shop. Red (#D93A2B) on blush pink (#FDECEC).
  - `02.jpg` Cycle ring "DAY 14 follicular"; headline "Forget the *textbook 28 days*".
  - `03.jpg` **Insights**: filter chips Overview / Pain / Impact / Wellness; period tabs This month / Last 6 months / Last 12 months / Lifetime; **"Days spent in pain" donut (with bleeding 5, without bleeding 5, no pain 20)**; three stat tiles (Average pain 6, Highest pain 8, Severe pain days 2); **"Top pain locations" bars with "3 of 25 days"**.
  - `04.jpg` Medical records: four tiles **Bloods (12 results), Scans (4 images), Letters (8 notes), Scripts (3 active)**; "Never dig through a paper file again"; "Private by design".
  - `05.jpg` Appointment card: "Gynae · Dr ENdi", numbered questions "01 What are my realistic next steps? 02 Which symptoms need urgent flagging? 03 Are there options beyond medication?", tags #pelvic pain #fatigue. Headline **"Ten minutes with a GP. Make them count"**. Store caption: **"Walk in prepared. Leave feeling heard"**.
  - `06.jpg` Care team list with call buttons.
- Does best: (1) "days spent in pain" split by with/without bleeding, which is the endo argument in one chart, (2) appointment prep with numbered questions, (3) records filed as Bloods / Scans / Letters / Scripts.
- Complaints: "Super clunky, needs a lot of work"; "App keeps crashing and doesn't save notes and body scans".
- Praise: "helpful in how it collects and presents my data so i can share with my doctor".
- Borrow: the pain-days donut split by bleeding; "X of 25 days" wording; the four records tiles; question list per appointment. This is the closest UK competitor to Zeeba's three tabs. Its weak point is build quality and a "Shop" tab that undercuts trust.

#### Endo45 (ENDO45 Ltd, UK)
- Store: 4.48 from 25 ratings (GB). Free download, paywall over the tools. Updated Oct 2026.
- For: women with endometriosis who want a lifestyle programme.
- Screenshots (`refs/endo45/01.jpg` to `08.jpg`):
  - `01.jpg` Welcome: flat illustration of four women marching with a "LET'S BEAT ENDO!" banner; serif headline "Take back control from endo."; coral "Let's Go!" button. Cream (#FFF6DC) and pink (#F9CFDD).
  - `02.jpg`, `03.jpg` Intro cards: "Go beyond what doctors offer", "Guidance to feel better effortlessly", "Your EndoFit Score is 25".
  - `04.jpg` Five colour-coded pillars (Reduce your pain, Get your energy back, Beat your endo belly, Balance your hormones, Restock your life force).
  - `05.jpg` Today: week strip, one big card **"Juliet, How do you feel?" with a single round arrow button**, cycle row, habit rows with photos and tick circles.
  - `06.jpg` Article "Do you need surgery?" with a surgeon stock photo and a named-doctor quote card.
  - `07.jpg` "Quick Hits: instant help to reduce symptoms fast" (Breathe, Zinc, Serrapeptase).
  - `08.jpg` Pelvic Pain: "EndoFit Score 29" ring, a band **Off-track / Struggling / Managing / Best self**, "+20% total improvement", tiles "Days logged 52", "Best days 15 (29%)".
- Does best: (1) one single call to action on Today, (2) warm editorial look (serif + cream), (3) "best days" counted as well as bad days.
- Complaints: paywall ("Profiting Off Pain"; "paywall blocking ALL the tools"); set-up bug ("won't let me scroll to get to the continue button"); excluded users ("more reasons than menopause to no longer get your period").
- Borrow: single big "How do you feel?" entry; counting good days. Avoid: cure language ("Beat endo", "close to a cure"), a made-up score that grades her, supplements advice. All of that is the opposite of "evidence, not verdict".

#### SORA (Syrona Health, UK)
- Store: 4.58 from 33 ratings (GB). Free (employer-funded model). Updated Oct 2026.
- For: women with endometriosis, PCOS and other chronic conditions; sold to employers.
- Screenshots (`refs/sora-syrona/01.jpg` to `04.jpg`):
  - `01.jpg` Home: coin count "250" and flame streak "21" at top, "Chat with a health practitioner" photo banner, Steps / Sleep tiles, daily goals with "+3" coin rewards. Plum (#7A2E55) and teal (#2F6F73), serif headings.
  - `02.jpg` **Log as a grid**: symptom rows (Skeletal, Muscle, Back, Leg, Pelvic pain, Pain during defecation, Pain in intercourse, Pain during urination, Vaginal…) against four columns **NONE / LOW / MED / HIGH**, one tap per row. Tabs Symptoms / Lifestyle / Cycle / Notes; "+ Custom symptom".
  - `03.jpg` Care Plan > Analytics: "Share your datapoints" button; two-line chart None/Low/Med/High over a week; "Compare" chips.
  - `04.jpg` Resources with stock photos.
- Does best: (1) the symptom grid is the fastest way seen to log many symptoms at one severity scale, (2) names the embarrassing endo symptoms plainly (bowel, sex, urination), (3) "share your datapoints".
- Complaints: "it will not let me select my symptoms and severity"; weight field excluded larger women ("clearly an app for skinny people").
- Borrow: the None/Low/Med/High grid for a "quick log"; plain naming of bowel/bladder/sex pain. Avoid: coins and streak flames on a health record.

### A2. General symptom trackers

#### Bearable (Bearable Ltd, UK)
- Store: 4.68 from 916 ratings (GB); 4.77 from 6,706 (US). Free with subscription. Updated 9 Nov 2026.
- For: anyone with a chronic illness, mood or pain condition. Claims "900k+ users".
- Screenshots (`refs/bearable/01.jpg` to `10.jpg`):
  - `01.jpg` Social proof first: user quote "Transformed my life with a chronic illness.", press logos, "900k+ users, 85% 5-stars", polar-bear mascot in a blue shirt waving. Blue-violet gradient (#4A55D6 to #B9ECF6).
  - `02.jpg` Today: week strip with a face per day; stacked summary cards **Mood 3.8, Symptom score 6, Factors 3, Sleep 7h 30, Meds/Supplements 2, Food diary**, each with a one-line plain summary ("Severe Fatigue, Mild Headache").
  - `03.jpg` **Impacts**: sentence builder "How [Factors] impact [Symptoms] on the [Same day]" then ranked bars: "Under 6 hours sleep +15%", "Alcohol +12%", "Luteal Phase +7%", "Magnesium -10%". Red = worse, teal = better.
  - `04.jpg` Mood: number tiles 1 to 10 with five faces, then **word chips** (Angry, Anxious, Exhausted, Frustrated… "+" to add), note box, big Done.
  - `05.jpg` Symptoms: one row per symptom, tap a **severity pill (Mild / Moderate / Severe)**, with **am / mid / pm / night boxes** so a day can hold several readings.
  - `06.jpg` Cycle card: "Period Day 15, due in 13 days", bleeding level drops, chips (Spotting, Missed Pill, Pill Taken), month calendar coloured by phase.
  - `07.jpg` Factors as chips grouped Routines / Lifestyle / Sleep / Active / Nutrition, each group with "+".
  - `08.jpg` Symptoms chart: 30-day **stacked bar by severity**, little ghost characters None / Mild / Moderate / Severe / Unbearable with counts, then **"Associated symptoms: when you have Anxiety, you also tend to have… Headache 76%, Nausea 29%"**.
  - `09.jpg` Apple Health sync rows (sleep, steps, heart rate, weight).
  - `10.jpg` Medication with dose tiles and reminder times.
- Bearable does best: (1) one Today page of stacked summary cards that each open to log, (2) severity pills with am/mid/pm/night slots, (3) "what makes it worse / what helps" ranked bars in plain words.
- Complaints: "Time consuming for little data feedback"; "too many glitches that make me not trust the results"; wants finer timing than "6 hour blocks".
- Praise: "without being patronising"; "I'm sick. I don't have the time or energy to write reviews" (then wrote a long 5-star one); "Privacy is a cornerstone".
- Borrow: Today as a stack of cards with a one-line summary on each; severity pills; the worse/helps bars (reworded for us as "recorded together", never cause); the friendly mascot kept to the edges, not on the data. Bearable is the clearest proof that a mascot (a bear) and serious chronic-illness data can share one app.

#### CareClinic (CareClinic Software Inc., Canada)
- Store: 4.3 from 358 ratings (GB); 4.24 from 2,314 (US). Free with subscription (reviews cite "$60/year"). Updated May 2026.
- For: anyone managing several conditions and medicines.
- Screenshots (`refs/careclinic/01.jpg` to `08.jpg`):
  - `01.jpg` "Check-In": a plain list of 9 rows (Diary entry, Medications, Symptoms, Measurements, Nutrition, Fluids, Activity, Factors, Sleep), each with a coloured square icon and a count badge. Blue (#2D7FD3) frame, white cards.
  - `02.jpg` Reports with tabs **Logs / Charts / Correlations**; "Longest streak 27"; overlapping area charts; a cartoon woman pointing.
  - `03.jpg` Care plan: medicines with "18 doses left", "17 effects, 5 interactions".
  - `04.jpg` Dark-mode log timeline grouped by type with coloured value pills.
  - `05.jpg` Correlations: "Caffeine with Memory: High", bars from Negative to Positive.
  - `06.jpg` Medicine reminder set-up, days of week, Morning/Afternoon/Evening/Night.
  - `07.jpg` Factors as chips (Weather, Environmental, Digestion); `08.jpg` measurement cards with a slider "9/10" and feeling chips.
- Does best: (1) refill countdown per medicine, (2) Logs / Charts / Correlations as three views of the same data, (3) breadth.
- Complaints (64 of 144 fetched reviews are 3 stars or lower): "Too buggy to be helpful"; forced set-up ("no way… to actually explore the app before"); account deletion ignored ("HOW MANY TIMES DO I HAVE TO ASK YOU TO DELETE MY ACCOUNT").
- Borrow: Logs / Charts / Correlations split. Avoid: nine equal rows with no priority; cartoon doctors; anything that blocks looking around before set-up.

#### Manage My Pain (ManagingLife, Canada)
- Store: 4.65 from 195 ratings (GB). Free core, paid reports. Updated Oct 2026. Only 2 of 150 fetched reviews are 3 stars or lower.
- For: chronic pain patients; built with pain clinics.
- Screenshots (`refs/manage-my-pain/01.jpg` to `08.jpg`):
  - `01.jpg` Home asks one question: **"How is your pain right now?"** with a **green-to-red slider (No pain … Worst ever)**, value in a flag above the thumb, then "+ Add pain record" and "+ Add daily reflection". Royal blue (#0B5BE0) frame, white, green save buttons.
  - `02.jpg` Add pain record: after the slider, **collapsed questions in plain words**: "Where does it hurt?", "What besides pain are you feeling?", "What words best describe your pain?", "What made your pain worse?", "What medication did you take for your pain?". Caption: "Easily describe your pain in less than 60 seconds".
  - `03.jpg` Daily reflection: **"What did you do that mattered to you today?"** slider Nothing … Everything I wanted, with a star; activity checklist.
  - `04.jpg` Results with tabs Timeline / Charts / Calendar / Records; calendar cells hold coloured pain dots and stars.
  - `05.jpg` Medicine row expands to dose and **"How is your pain after taking this medication? Better / No change / Worse"**.
  - `06.jpg` **The doctor report**: white A4 pages headed "Pain Report for [name], date range", a Summary page with two trend line charts, small tables (Duration, Type of pain, Location, Other associated symptoms, Characteristics, Aggravating factors, Alleviating factors, Ineffective factors) each with percentages, then chart pages (horizontal bars of pain locations). Caption: **"reports that your doctor will actually read"**.
  - `07.jpg` Pain Guide content; `08.jpg` compliance badges (SOC, HIPAA, PIPEDA, GDPR).
- Does best: (1) the home screen IS the pain question, (2) question wording is a person's words with the clinical term in small grey under it, (3) a dense one-page clinical summary.
- Praise: "I'm really bad at explaining my symptoms"; "Reports are incr[edible]"; "a more complete view to my doctors".
- Complaints: medicine picking ("Hard to Enter Medications"); wants "a .5 option to the pain scale".
- Borrow: home = one question; plain question with clinical label beneath ("Where does it hurt? · Locations"); "after this medicine: better / no change / worse"; report summary page of small percentage tables. Avoid: dated Android-style look, tiny text in the report.

#### Curable (Curable Inc., USA)
- Store: 4.37 from 317 ratings (GB). Free start, subscription (review: "$60/year"). Updated Oct 2026.
- For: chronic pain, including pelvic pain (listed on screenshot 3).
- Screenshots (`refs/curable/01.jpg` to `08.jpg`): deep teal (#0E5A68) with aqua (#00B3B0) wave; nature photo audio cards ("Pain Is More Than Just Tissue Damage"); `02.jpg` annotated home "Today's Guidance" chat from a guide named Clara with a lightning "Support for flare-ups" button; `03.jpg` condition chips including **Pelvic Pain**; `04.jpg` 17 expert headshots "trusted by more than 23,000 clinicians"; `05.jpg` a bar chart from a named 2024 randomised trial; `07.jpg` "Take back control during flare-ups"; `08.jpg` practitioner video.
- Does best: (1) a permanent flare-up button, (2) cites a real trial with the reference under the chart, (3) calm photographic audio cards.
- Complaints: the "pain is in the brain" message angers people with structural disease ("your pain is real, but it's in your head"; "Silencing those who disagree").
- Borrow: flare-up shortcut always in reach; a source line under every claim. Avoid at all costs: any hint that pain is psychological. This is the exact dismissal our users have had.

### A3. PCOS and hormones

#### Aavia (Aam Care, USA)
- Store: 4.46 from 791 ratings (GB). Free with subscription. Updated Aug 2026.
- For: Gen Z cycle tracking, hormone conditions, pill users.
- Screenshots (`refs/aavia/01.jpg` to `08.jpg`): violet (#5B4BE0) with midnight navy cards (#0F1A45) and lime (#B6F5A0); puffy 3D lettering "MAKE YOUR BAD DAYS BETTER" and 3D emoji stickers; mono capitals for labels beside a thin serif for sentences.
  - `02.jpg` Log: "60/60 LOGS" flame pill, hormone curve with a mood face per day, a **swipe card "Any bleeding today? NO ← → YES"**, and an icon row (Mood, Period, Body, Skin, Sex, Sleep, Appetite).
  - `03.jpg` "Hormonoscope of the day", next period / next ovulation tiles, 7-day forecast of mood faces.
  - `04.jpg` Daily to-do list by phase ("Goal: have a better period").
  - `06.jpg` **Trends for the doctor**: a table of "the average percent of days you logged each type of mood", columns by cycle phase, cells shaded by value. Caption: "Take your cycle trends to your doctor for better care & focused conversations. *Designed with doctors".
  - `07.jpg` Sign-up screen with **"Continue anonymously"** above Google and Apple, and "E-mail (never shared)".
- Does best: (1) yes/no swipe cards, one question at a time, (2) anonymous start, (3) percent-of-days table by cycle phase.
- Complaints: bugs; tone of cycle-syncing advice ("begging for a cycle syncing app with nor[mal advice]").
- Praise: "makes tracking actually FUN"; "so much more aesthetically pleasing".
- Borrow: one-question swipe card for the daily check-in; "Continue anonymously"; phase-by-symptom heat table. Avoid: horoscope framing and stickers on anything a doctor will see.

#### Cysterhood (Tallene Hacatoryan Inc, USA)
- Store: 3.37 from 78 ratings (GB). Paid only, no trial. Updated Aug 2026.
- Screenshots (`refs/cysterhood/01.jpg` to `06.jpg`): white with blush and lilac curves, yellow highlighter on headline words; meal plan grid of food photos; "PCOS Habit Tracker" with a week of tick circles per habit and "Weekly score 61%"; before/after weight photos; founder couple photos.
- Complaints: "Why not offer a trial at the very least?"; "Great resource, but very buggy".
- Borrow: nothing for the record itself. Lesson: PCOS apps in the store are diet and weight-loss products; not one screenshot shows a symptom record or anything for a doctor.

#### PCOS Pal (Slayyy Inc.)
- Store: 4.0 from 222 ratings (GB). Paywall after set-up (review: "lifetime £200, yearly £70, weekly £14"). Updated Nov 2026.
- Screenshots (`refs/pcos-pal/01.jpg` to `07.jpg`): hot pink (#F0245F) and pale pink; brush-script plus heavy rounded sans; **a tomato mascot in a lab coat pointing at a uterus diagram**, "Take your PCOS seriously"; food photo scanner graded A to F "Safe for PCOS"; "31 lbs total lost" with before/after photos; community posts tagged "Small win"; a "+" fan menu (Log Weight, Meal, Workout, Water, Cycle).
- Complaints (36 of 100 fetched are 3 stars or lower): "after going through the entire setup process, i am greeted with a subscription page"; "full of false information"; "scam".
- Borrow: "Small win" tag as a gentle reward idea; the "+" fan menu. Avoid: paywall at the end of onboarding (the single most hated pattern in this whole set), weight-loss before/after imagery, food grading.

#### Hormona (Wlness Science Ltd, UK)
- Store: 4.65 from 237 ratings (GB). Free with subscription; sells hormone test kits. Updated 10 Nov 2026.
- Screenshots (`refs/hormona/01.jpg` to `08.jpg`): the most "premium" look in the condition set. Warm close-up **photography** of skin and shoulders behind the phone, thin serif headlines, off-white app (#FAF8F5) with near-black pill buttons (#1E2230) and soft lilac/coral curves.
  - `01.jpg` Home: "Cycle day 12", layered hormone wave across the cycle, "Hormone testing: next test 26th Aug".
  - `03.jpg` Result screen: **"FSH today", a "NORMAL" tick chip, a small line chart with the typical range as dotted lines and today's value highlighted, then two short paragraphs in plain English with the key words in bold**.
  - `04.jpg` Story-style daily insight ("What to expect today") with thumbs up/down.
  - `05.jpg` "Symptoms next 7 days" dots per day, list (Happy, Hot flashes, Hard to concentrate, Cramps) with likely days.
  - `06.jpg` Symptom analysis: stat tiles with trend arrows ("Sleep quality: lower than previous"), hormone curves over phase bands, small sparkline rows per symptom.
- Complaints: paywall moved ("Making you pay for basic features"); pregnancy assumptions ("Celibate women? Queer women? Infertile w[omen]?").
- Praise: "It's incredibly validating to know".
- Borrow: the lab-result screen (value, typical range band, plain-English sentence); sparkline rows per symptom; restrained palette with photography only outside the app frame. Avoid: assuming she is trying to conceive or sexually active.

#### Balance (Balance App Ltd, UK, Dr Louise Newson)
- Store: **4.75 from 27,540 ratings (GB)**. Free core, balance+ subscription. Updated 12 Nov 2026. ORCHA-certified badge and "Editors' Choice" on the first screenshot.
- For: perimenopause and menopause. The closest UK model for "get a dismissed woman taken seriously by her GP".
- Screenshots (`refs/balance/01.jpg` to `09.jpg`): dark teal (#0F5564) headings in a high-contrast serif on warm off-white (#F5F1EF), indigo (#3F3FBF) buttons, pale mint and blush panels, small hand-drawn illustration of a woman.
  - `01.jpg` Opens with a user quote: "Balance **empowered** me… and gave me confidence to **ask for treatment!**".
  - `02.jpg` Journal: rows Symptoms / Mood / Periods / Sleep / Activity / Meditation each with "Last check-in 5 hours ago"; a **validated questionnaire, one item per screen**: "Recently, how much have you been affected by: Memory problems" with four big full-width answers **Not at all / A little / Quite a bit / Extremely**, each with a coloured dot.
  - `03.jpg` Log period: week strip, five full-width flow bars from Spotting to Extra heavy bleeding with 1 to 4 drops, notes box.
  - `06.jpg` **Health Report**: "Your report is ready! We've also saved it to your profile". The page: name, date of birth and age, GENERAL INFO (BMI, alcohol, procedures, health conditions) beside MEDICATION (contraception, HRT, other), then CYCLE HISTORY as a dot grid per month. Caption: "to inform your healthcare professional of your symptoms and medical history at a glance".
  - `09.jpg` **"Watch consultation examples to be empowered at your next healthcare appointment"**: a filmed mock GP consultation with a transcript.
- Does best: (1) a clinically recognised symptom questionnaire turned into four big buttons, (2) the report starts with who she is and what she takes before any chart, (3) shows her what a good appointment looks like.
- Complaints: report generation ("No report will generate"; "Needs better reporting"); features moved behind payment ("Not as good as it used to be").
- Praise: "not getting the information or support we desperately need from our GP's" (why they came); doctor reviewer: "training in perimenopause and menopause is dismal".
- Borrow: the four-answer full-width scale; report header block (identity, conditions, medicines) before charts; "consultation example" as Reach content; trust marks (ORCHA) on the first screen.

#### Health & Her (Health & Her Ltd, UK)
- Store: 4.68 from 3,412 ratings (GB). Free; sells its own supplements ("Shop" tab). "Ranked No.1 app by ORCHA" on the first screenshot.
- Screenshots (`refs/health-and-her/01.jpg` to `08.jpg`): bright teal (#16B0B8) with a loose wave; white phone, coloured log groups **Wellbeing (green), Triggers (orange), Period (coral), Vaginal Health (purple)**. `03.jpg` Log page: month calendar with small numbered rings on logged days, then **rows of round icon buttons per group** (Low energy, Low motivation, Skin changes, Emotional; Alcohol, Caffeine, Hot weather, Sugar; flow; Thrush, BV, UTI, Vaginal dryness). `05.jpg` "Which stage are you?" as six big coloured pills (Natural menstrual cycles, Taking contraception, Taking HRT, Perimenopause, Menopause, Postmenopause). `06.jpg` Insights: bubble cluster of most-logged items sized by frequency, Year/Month/Week area chart. `07.jpg` Pelvic floor exercise: one pulsing circle "Squeeze, slow".
- Complaints: left out endo and hysterectomy users ("No period, No uterus, No option for me"; "I have endometriosis… The app doesn't let you track spotting"); wants "custom entries for each category".
- Borrow: colour per log group, kept the same in the log and the charts; "which stage are you?" one-screen fork at onboarding (ours: diagnosed / suspected / not sure, and "I don't have periods" as a first-class answer). Avoid: a shop inside a health record.

#### Peppy (Peppy Health, UK, employer-paid)
- Store: 4.85 from 1,929 ratings (GB). Free to the user through an employer.
- Screenshots (`refs/peppy/01.jpg` to `07.jpg`): aubergine (#3B2A55), sunflower yellow (#FFCB05) and pink (#F7769B); heavy rounded sans; paper-cut collage tiles (Menopause, Fertility, Men's Health, Women's Health, Baby). `03.jpg` a named practitioner on video: "Connect to real, human health experts". `05.jpg` one-to-one chat. `06.jpg` Discover list includes "6 signs of PCOS to talk to your doctor about".
- Complaints: sign-up crashes; the name ("Might as well tell women to smile"); "a lot of the advice is not evidence-based".
- Praise is all about named humans ("Kelly… feels like my new guardian angel").
- Borrow: bold, confident, non-pink palette for women's health; article titles phrased as "…to talk to your doctor about". Note the naming warning: a cute name on a hormone app drew a 1-star review by itself.

### A4. Mass-market cycle leaders

#### Flo (Flo Health UK Ltd)
- Store: **4.68 from 301,841 ratings (GB)**. Free with heavy subscription push. Updated 5 Nov 2026.
- Screenshots (`refs/flo/01.jpg` to `09.jpg`): soft pink (#FFC2CF), lilac (#E4D3EC), cream and sage panels, black heavy sans headline with a lighter second line ("**Live in sync** / with your cycle").
  - `01.jpg` Home: week strip, huge "Period / Day 2", "Edit period dates" pill; below, **"My daily insights · Today" as a row of small story cards**, the first being "Log your symptoms +".
  - `04.jpg` **Symptom picker**: sections Mood / Symptoms / Vaginal discharge, each a grid of four **round illustrated icons with a label below** (Calm, Mood swings, Happy, Energetic; "Everything is fine", Cramps, Tender breasts, Fatigue, Acne, Backache, Headache, Craving); selected = coloured ring + tick; one big pink "Apply".
  - `06.jpg` Community thread; `07.jpg` content library mixing photos and flat illustration; `08.jpg` Apple Watch; `09.jpg` **Anonymous Mode**: "Enjoy Flo without email, name or technical identifiers being linked to your account".
- Does best: (1) the icon-grid symptom picker with "Everything is fine" as the first choice, (2) one giant fact on home, (3) Anonymous Mode stated as a headline feature.
- Complaints (89 of 150 fetched are 3 stars or lower): paywall ("If you don't subscribe, the things you are able to do are minimal"); **the new mascot**: "I hate the new battery character… Kill it with fire"; "i dont like the new animated characters"; "this irritating little character on my lock screen, just begging me to 'check in'".
- Borrow: icon-grid picker; "Everything is fine" one-tap; Anonymous Mode wording. **Warning for Wren:** Flo added an animated character in autumn 2026 and the newest GB reviews turn on it, above all when it nags from the lock screen. A guide character must never beg, and must be easy to quieten.

#### Clue (BioWink GmbH, Germany)
- Store: 4.71 from 110,921 ratings (GB). Free with Clue Plus. Updated 12 Nov 2026.
- Screenshots (`refs/clue/01.jpg` to `09.jpg`): Clue red (#C1121F to #8E0A14) with off-white (#FAF7F4) cards and teal-blue (#127C99) as the second colour; serif italic mixed with a clean sans ("Know your *next period*"); real photography (a woman in red swimwear, a runner).
  - `01.jpg` Cycle ring: "Today, May 6 / **2 weeks until your next period** / Potential fertile day".
  - `03.jpg` "What do you want to track?" list with a round coloured icon per category (Period, Feelings, Cramps and pain, Sex life, PMS, Skin) and two trust pills **"Strict data privacy"** and "Chosen by 100M".
  - `04.jpg` **Analysis**: cycle length rows with a status chip, **"28 days ✓ Typical" and "11 days ⚠ Atypical"**; a full-width button **"Report for doctor"**; cycle history as horizontal bars per cycle with period and fertile spans.
  - `05.jpg` Reminder wording: "Your period is due to start in 2 days"; pills "Women-led", "Science-backed".
  - `08.jpg` "Select your birth control. This helps us tailor the app, so it's more useful to you."
- Does best: (1) the calmest, most scientific voice of the big three, (2) "Typical / Atypical" labels on her own data, (3) "Report for doctor" one tap from the analysis page.
- Complaints: features moved behind payment ("Most of the useful features have now bee[n removed]"); data loss after an update ("can't give the doctor a clear picture"); "Too buggy".
- Praise: "I used the app to show the doctor days from past months"; "From here I was tested and diagnosed with having PCOS".
- Borrow: "Report for doctor" button sitting on top of the charts; per-cycle horizontal history bars; one-line reason under every onboarding question ("This helps us tailor the app…").

#### Natural Cycles (NaturalCycles Nordic AB, Sweden)
- Store: 4.78 from 15,161 ratings (GB). Paid subscription. First screenshot: "The first MHRA registered and CE-marked digital contraceptive", "93% effective with typical use".
- Screenshots (`refs/natural-cycles/01.jpg` to `08.jpg`): lilac-pink wash (#F6DDF7), plum (#6B0F5A), a single green/red status. `01.jpg` real photo of a woman holding the phone. `02.jpg` Today is **one verdict in a big circle: "Not fertile"** with a plain-language card under it ("The algorithm has predicted that your next period will start in two days"). `04.jpg` "Track 100+ unique experiences": tag chips with tiny icons (Cramps, Backache, Sore breasts, Ovulation pain, Headache, Nausea, Diarrhea, Constipation) and a 5-wide grid of feeling faces.
- Complaints: unintended pregnancy reviews; billing.
- Borrow: regulatory status as the headline of screenshot 1; one status per day in one circle; sentence explanations beginning "The algorithm has…" (honest about where a statement comes from).

#### Stardust (Stardust App LLC, USA)
- Store: 4.76 from 13,546 ratings (GB). Free with subscription. "2 million monthly users", press logos (Elle, Glamour, NYT).
- Screenshots (`refs/stardust/01.jpg` to `08.jpg`): deep space purple (#1A0B3B) with neon gradients, 3D planets; display serif headline; mono capitals for labels. `02.jpg` ring of coloured moon-phase dots "Period in 11 days", layered hormone wave. `03.jpg` "Track all the fun symptoms": glossy 3D icons (drops, an eye with a tear, a ghost for Anxiety, pizza). `04.jpg` friends' cycles with joke status chips ("Tired but Inspired").
- Complaints: "Pretty... but a little disappointed"; login loss; "Offensive pregnancy advice".
- Borrow: proof that glossy 3D icons make logging feel like play for a young audience. Avoid for us: astrology, jokes about symptoms ("fun symptoms") on something that must read as evidence.

### A5. Best-in-class neighbours (pain, chronic illness, records, mood, mascot)

#### Migraine Buddy (Healint / Voluntis)
- Store: 4.76 from 4,409 ratings (GB). Free with premium. First screenshots claim "Trusted by 4 million users", "Voted BEST… for over 10 years", press logos. Only 9 of 150 fetched reviews are 3 stars or lower.
- Screenshots (`refs/migraine-buddy/01.jpg` to `09.jpg`): slate indigo (#454C7A) with crimson (#D4265C) action colour, dark navy app (#22253A), flat illustrated people with lilac hair.
  - `01.jpg`, `03.jpg` **Pain map on a drawn head split into dotted regions; tap a region to shade it red**, then **a half-dial gauge from green to red** to rate intensity. Caption "Highlight and rate your pain".
  - `04.jpg` Triggers: wizard step "11/13" with a progress line, question "Can you select every potential trigger coming to your mind?", round icon buttons, **"No idea" as the first option**, "+ Add trigger".
  - `05.jpg` **"Share Reports with Doctors"**: header box "12 DAYS · Migraine attack in June" with the iOS share icon; calendar with crossed circles on attack days; legend Migraine attack / Missed days / Limited days / Medication days.
  - `06.jpg` lock-screen weather alert; `07.jpg` to `09.jpg` community, "compare you vs. community" radar, testimonial.
- Does best: (1) tap-the-body entry, (2) the report's first line is one number a doctor needs ("12 days… in June"), (3) "Missed days / Limited days": the cost to her life, not just pain.
- Praise: "My neurologist recommended it"; "keep such careful track".
- Complaints: freezes ("locks up on multiple different screens"); too long for occasional users; cycle tracker behind payment.
- Borrow: one headline number per month at the top of the report (for us: "14 days with pain in October, 6 of them 7/10 or worse, 3 days off work"); days missed and days limited; "No idea" as a respectable answer; step counter "11/13".

#### Guava (Guava Health, USA)
- Store: 4.62 from 47 ratings (GB). Free with premium. 3 of 70 fetched reviews are 3 stars or lower.
- Screenshots (`refs/guava/01.jpg` to `08.jpg`): emerald green (#0A9670) marketing frame, white app with colour-coded section headers (Mood purple, Symptoms sage, Medication blue, Cycle rose).
  - `01.jpg` Symptoms: each symptom is a chip with a **1 to 10 dot row "mild … severe"**, plus **a simple grey body figure with coloured dots where it hurts**; medication steppers with "Taken at 10:48 PM".
  - `02.jpg` Insights: sentence cards **"Anxiety ↓35% with Sertraline", "Headaches ↑19% with Air Pressure"**, and "Run my own correlation: pick any two metrics".
  - `03.jpg` **Lab result card: "Total Cholesterol, Dec 16 2022 (4 months ago), 228 mg/dL, Borderline High"**, a three-zone bar Normal / Borderline High / High with a marker, then a line chart over shaded green/amber/red bands "3 years ago … today".
  - `04.jpg` **Visit summary** ("Prepare a summary for your visits. Easily print or share with your provider"): her numbered questions first ("1. What are some non-medication treatment options? 2. Should I see a specialist?"), then "Supplemental Information. Note: information has been curated by the patient and may not be comprehensive", small bar strips per symptom over months, then boxed sections **Active Meds & Supplements (with her own note per medicine), Allergies, Active Conditions**.
  - `05.jpg` Cycle: "Headache frequency **61.5% while on period, 22.2% otherwise**".
  - `07.jpg` "HIPAA Compliant. We do NOT sell your data". `08.jpg` Profile with icon row Labs / Meds / Conditions / Allergies / Vaccines / Events.
- Does best: (1) lab values on a colour-zoned range with history, (2) "X% while on period vs otherwise", the single most persuasive statistic format seen, (3) a visit summary that leads with her questions.
- Complaints: "Font size too small and not adjustable".
- Borrow: all three of the above; the honest line "curated by the patient and may not be comprehensive". Guava is the best reference found for labs and for the visit summary.

#### Ada (Ada Health, Germany)
- Store: 4.78 from 5,668 ratings (GB). Free.
- Screenshots (`refs/ada/01.jpg` to `04.jpg`): white and pale blue wash, serif headings (navy #1F2A4A) with one word in sky blue, one dark pill button "Start symptom assessment".
  - `02.jpg`, `03.jpg` **Chat-style assessment, one question per screen**: "Hi, I'm Ada. Let's take a few minutes to answer questions about your symptoms. Then I'll help you decide what to do next." Answers are outlined pills at the right; "↑ Previous" at top.
  - `04.jpg` Assessment report: "People with symptoms similar to yours can usually manage their symptoms safely at home…", then "Possible causes: 1. Acute throat infection… **5 out of 10 people with these symptoms had this condition**".
- Complaints: can't enter existing conditions; edits her wording ("Changes your symptom details").
- Borrow: the calm one-question conversational pacing with "Previous"; saying how long it will take up front. Do NOT borrow "possible causes": that is the diagnosis line Zeeba must not cross.

#### Visible (Visible Health, UK/USA; long Covid, ME/CFS, fibro, EDS, POTS)
- Store: 4.77 from 3,732 ratings (US store). Free; paid armband plan. "Trusted by 250k+", Guardian / NYT logos.
- Screenshots (`refs/visible/01.jpg` to `08.jpg`): the strongest overall visual reference in this set for "serious but humane". Sky-blue to cream gradient with a real photo of a woman outdoors, then deep navy app (#151B4A) with mint (#A8DEC5) and peach (#F2A28B) accents, light grotesque type.
  - `01.jpg` Headline **"Invisible illness, made visible."** Sub-line "Activity tracking for illness, not fitness." Condition chips.
  - `03.jpg` "Morning stability: 4, Looking stable. You're at a stable baseline…" with **expandable summary rows in sentences**: "Your HRV is trending down slightly but is within its typical range" above a small range bar.
  - `05.jpg` lock-screen notice "Take it easy. You are exerting yourself. Take a moment to rest if possible."
  - `06.jpg` Trends: 2W / 1M / 6M tabs; stacked charts sharing one time axis; **chips to switch symptom (Headaches, Fatigue, Brain fog)**.
  - `07.jpg` (+ `07-report-crop.jpg`) **Health Summary PDF**, the best doctor report found: header "Health Summary, 29 Nov 2022 to 14 Aug 2023 (9 months)", name and year of birth; "Symptoms. *Self-reported daily via the Visible app.*" grouped by body system; **"Most prevalent symptoms": five horizontal strips, one per symptom, coloured None / Mild / Moderate / Severe across nine months**; "Overall symptom burden" line with crash days as vertical bands; "Other factors": a **Periods strip** and **Treatments strips showing when each medicine was taken on the same time axis**. Two versions offered: "30 day health summary" and "Long term health summary".
- Does best: (1) the name and promise, (2) the severity strips: a GP sees nine months in two seconds, (3) medicines and periods lined up under symptoms on one time axis.
- Complaints: only four severity levels ("everything is on a scale of one to four"); redesign removed things.
- Praise: "I finally feel in control of my life aga[in]".
- Borrow: severity strip chart; "Self-reported daily via the app" source line; 30-day and long-term versions; treatments timeline; the kind, non-nagging notice wording.

#### Finch (Finch Care PBC, USA) — mascot done well
- Store: **4.93 from 79,399 ratings (GB)**, the highest rating in this whole set. Free with Plus. 8 of 150 fetched reviews are 3 stars or lower.
- Screenshots (`refs/finch/01.jpg` to `08.jpg`): sky blue (#A5DDFB) and grass green, navy rounded heavy type, flat round birds with blush cheeks and closed happy eyes.
  - `04.jpg` Today: bird scene on top, "Adventuring, back in 7:36" energy bar, "3 goals left today!", goals as big rows with a tick box and "+5 ⚡"; **the first goals are "Get out of bed", "Brush teeth", "Wash my face"**.
  - `05.jpg` confetti and pom-poms when two friends pair up; `06.jpg` "My Self-Care Progress" small bar sparklines per area; bird says "Nourish what matters to you, cheep!".
  - `07.jpg` **"Celebrate your progress, not perfection"**: 30 day streak screen where one missed day in the week row shows a **mended patch icon instead of a break**.
- Praise: "The default daily goals recognise that for som[e]…"; "truly got me through some difficult times".
- Complaints: growing push to pay; monthly reward tied to never missing a day ("I've missed two days… considering I pay plus").
- Borrow: reward the smallest act ("you opened the app on a bad day"); the pet's wellbeing never drops when she misses a day; mascot speaks in one short line in a speech bubble; confetti only for milestones about showing up, never about a symptom. Note that even Finch draws complaints the moment a reward depends on an unbroken run.

#### Daylio (Relaxio, Slovakia)
- Store: 4.69 from 14,311 ratings (GB). Free with premium. "App of the Day, Apple".
- Screenshots (`refs/daylio/01.jpg` to `08.jpg`): flat green / blue / coral / amber full-bleed panels, white rounded cards.
  - `02.jpg` **The two-tap entry: "How are you?" with five coloured faces (rad, good, meh, bad, awful)** and the date/time as an editable link; nothing else on screen.
  - `03.jpg` "What have you been up to?" grouped round icon chips (Sleep, Social, Hobbies, Food) with "+" per group and collapse arrows; Save at top right.
  - `04.jpg` Entries timeline cards: face, word, time, tag chips, photos.
  - `05.jpg` Mood chart with faces on the y-axis, "Mood count" half-donut.
  - `06.jpg` **Year in Pixels**: 12 columns by 31 rows of coloured dots.
  - `07.jpg` PIN lock.
- Complaints: "Missing PDF reports… so you can share with dr's".
- Borrow: face-first, two-tap entry with everything else optional; Year in Pixels (for us a pain-days year grid is instantly legible to a consultant); PIN/Face ID lock shown as a feature.

#### Juno (SharedGenes Inc., USA) — chronic illness "companion"
- Store: 4.76 from 4,959 ratings (GB). Subscription after a free week (review: "takes over $100"). Updated 8 Nov 2026. "Trusted by 250,000+ happy users", Forbes.
- Screenshots (`refs/juno/01.jpg` to `08.jpg`): **real sky photography** (blue to peach sunset clouds) behind everything, a real photo of a woman with eyes closed, white rounded cards, maroon pill buttons (#5C1F1F), a small **ginger-haired cartoon girl mascot** who peeks over the top of message cards.
  - `02.jpg` **"Track symptoms just by texting"**: she types "I have an awful migraine." and the mascot replies **"That sounds awful - I've logged that for you."** Below, "Symptoms day by day": stacked Mild / Moderate / Severe bars for 7 days, Last 7 / 30 / 90 tabs, the day's symptom chips.
  - `03.jpg` **"Come ready for your appointment"**: choose date range 7 days / 30 days / Custom; "Your symptom report. Built from 32 logs across 7 days." Then **"What this report tracks": ✓ Five-sentence summary ✓ Daily trend and severity charts ✓ Tables for symptoms, meds, triggers, and notes**.
  - `04.jpg` "Make flare days more manageable": a battery "My energy 88% left", spoons used / left, today's plan.
  - `05.jpg` Meds: "Meds taken 2/3", grouped Afternoon / Evening, tick circles with "Taken at 12:32 PM".
  - `06.jpg` Trigger card: a chain Sleep → Morning coffee → Headache, then "**Possible trigger.** Headaches often followed morning coffee. 4 times this week".
  - `07.jpg` community groups including **"Undiagnosed & Seeking Answers" (7,498 members)**.
- Does best: (1) free-text or voice logging with a human-sounding acknowledgement, (2) the report promise shown as a 3-line checklist before she exports, (3) "spoons" language from the chronic illness community.
- Complaints: billing ("Rip off"); the AI is "slightly sycophantic after a while".
- Praise: "an appointment where I'd struggled to speak up for myself… Juno helped me get through".
- Borrow: the mascot's acknowledgement line when she records on a bad day (it reacts to the act of recording, which matches our rule that Wren never reacts to the pain number); "What this report contains" checklist; date-range chips 7 / 30 / custom; "X times this week" counts under any pattern. Avoid: over-sweet replies.

#### Apple Health (Apple)
- Store: 2.93 from 1,260 ratings (GB; system app, few people rate it).
- Screenshots (`refs/apple-health/01.jpg` to `05.jpg`): white cards on light grey (#F2F2F7), one colour per data type (Activity orange-red, Sleep indigo/teal, Heart pink-red #FF2D55, Cycle purple with coral dots), SF type, a floating glass tab bar with three tabs Summary / Sharing / Browse.
  - `01.jpg` Summary: "Pinned" cards, each = coloured label + time + one big number + a tiny chart at the right.
  - `02.jpg`, `03.jpg` **Highlights**: every chart sits under a one-sentence finding in plain English: "Last night, you went to bed 31 minutes earlier than your average bedtime."; "Your heart rate ranged from 49 to 74 beats per minute while you were asleep." Vitals tile says just **"Typical"**.
  - `04.jpg` **Cycle Tracking**: horizontal day strip of tall rounded pills with a coral dot for flow and a small purple dot for other data; Log list: Period "Had Flow", Symptoms +, Spotting +; "Cycle Factors"; "Menopause Stages"; **"Export PDF"** link beside "Your Cycles".
  - `05.jpg` State of Mind: "Choose how you're feeling right now", a soft animated flower shape that changes with **one slider (Very unpleasant … Very pleasant)**, the label "Slightly Pleasant" above it, one "Next" button.
- Borrow: sentence-first highlights (finding in words, then the chart); one colour per data type everywhere; the single-slider-with-living-shape entry; "Typical" as a calm label; three-tab glass bar (matches our Today · Evidence · Doctor). This is the "Apple-like" bar the owner asked for, seen in Apple's own screenshots.

#### NHS App (NHS England)
- Store: 3.17 from 18,906 ratings (GB). Free.
- Screenshots (`refs/nhs-app/01.jpg` to `07.jpg`): NHS blue (#005EB8) and white, pale grey page (#F0F4F5), near-black Frutiger-style type, blue link-coloured row titles with chevrons, no illustration and no photos at all.
  - `02.jpg` Home is a plain list: Prescriptions, Appointments, Test results, Vaccinations, Health conditions, Documents.
  - `05.jpg` Appointments list includes "Referrals", "Waiting lists", "Patient-initiated follow-up (PIFU)".
  - `06.jpg` Medicines with **status chips "Waiting GP approval" (amber) and "Approved by GP" (green)** and the request date.
  - `07.jpg` "GP-ordered test results": grouped by month, each card = test name, date, and the GP's comment **"Normal - Take no action"**.
- Borrow: this is what "official" looks like to a UK patient and to her GP: plain list, status chips, dates, no decoration. Our doctor PDF and the Doctor tab should sit closer to this register than to any consumer app. Also the vocabulary she will meet: "Referrals", "Waiting lists", "Test results".

#### Duolingo (Duolingo Inc.) — onboarding and gamification benchmark
- Store: 4.7 from **1,003,851 ratings** (GB). Free with subscription.
- Screenshots (`refs/duolingo/01.jpg` to `08.jpg`): white, feather green (#58CC02), chunky rounded sans, thick bottom-shadow "pressable" buttons and cards, flat characters.
  - `02.jpg`, `04.jpg` Every task screen has the same skeleton: **X to quit, a fat progress bar across the top, one instruction line, 2 to 4 big tappable cards, nothing else.** Characters speak in speech bubbles.
  - `06.jpg` Streak: owl with a flame, "3 day streak", a week row of ticks, bubble "Keep it up! I'm off to brag about your streak."
- Borrow: the task skeleton (quit, progress bar, one instruction, big cards) for our first-run questions; pressable 3D button feel; character talks in one-line bubbles. Do NOT borrow the streak (see B11). Onboarding detail from published teardowns is in B1.

#### Moody Month (We Are Moody Ltd, UK)
- Store: 4.63 from 670 ratings (GB). Free with membership. "Apple Top Health Picks", Vogue, Elle.
- Screenshots (`refs/moody-month/01.jpg` to `08.jpg`): aqua-to-sage gradient (#9ADBD0 to #B7D7B4), white cards with thin black outlined rectangular buttons in spaced capitals, photo of grasses.
  - `02.jpg` Daily check-in in three steps **Forecast → Log → Support**, and a forecast card that asks **"Does this sound like you today? NOT REALLY / PRETTY MUCH"**.
  - `03.jpg` Today's log: three thin **sliders** (Energy, Mood, Stress), a tick toggle "Difficulty falling asleep", buttons "MORE TO LOG?", BACK, DONE; a prompt "This time last cycle, you experienced low energy and low mood."
  - `05.jpg` Calendar with phases named **Bleed / Rise / Shift / Reflect**.
  - `07.jpg` "Your body, your data, your choice."
- Borrow: "Does this sound like you today? Not really / Pretty much" (she confirms or corrects, so she is the authority); "This time last cycle you recorded…" reminder; "More to log?" as an optional second layer.

#### Endolog (Hyung-Shik Jung, indie; GB store)
- Store: 4.14 from 22 ratings (GB). Free with subscription. Updated Oct 2026. A small app, but the closest in positioning to Zeeba of anything found.
- Screenshots (`refs/endolog/01.jpg` to `08.jpg`): raspberry red gradient (#E0345A), dark silhouette photo of a woman, white cards, lime-to-red pain colours.
  - `01.jpg` Headline **"We know what "painful periods" means."** with a user quote "…developers actually understand the unique challenges of endometriosis. They absolutely get it."
  - `02.jpg` Calendar where **each day number sits in a ring whose arc length and colour (green → amber → red) show that day's pain**.
  - `03.jpg` **"How painful is it?" full-screen: a huge number in a circle, the whole screen tinted the pain colour (lime at 3), labels Mild / Moderate / High / Severe over a gradient bar, and a functional description under it: "Annoying enough to be distracting"**; one slider Normal … Very painful; Next.
  - `04.jpg` Bowel log by **Bristol stool type** with a small drawing for each of the 7 types.
  - `06.jpg` **"Medical evidence for your doctor"**: PDF "Report Preview" with Patient Summary (name, "82/93 days logged", status tag "Investigating symptoms", diagnosis route, treatments list), Pain Scores (two averages: 7.0 during period, 2.8 outside), "Clinical Insights Snapshot: Key observations" in sentences ("Increased pain in the 3 days before menstruation"), and a "Symptom Frequency Overview" table (symptom, days present, average severity, peak, average during period).
  - `07.jpg` **"The Pain Scale" explained 0 to 10 in functional terms**: "3 Annoying enough to be distracting. Mild painkillers are effective", "6 Can't be ignored for any length of time… Stronger painkillers (codeine) reduce pain for 3-4 hours", "8 Physical activity severely limited".
  - `08.jpg` "Did you have flow?" with **"No Flow" as the first, pre-selected answer**.
- Borrow: functional anchors for every pain number (this is what makes a 7 mean the same thing to her and to the GP); pain-coloured day rings; "82/93 days logged" completeness line on the report; average pain during period vs outside; Bristol scale for bowel symptoms. Its weakness is polish and reach (22 ratings), and "Clinical Insights" wording edges toward interpretation.

#### Symptom Tracker゜ (Adam Cziko, indie)
- Store: 4.62 from 168 ratings (GB). Free with premium.
- Screenshots (`refs/symptom-tracker-cziko/01.jpg` to `08.jpg`): purple-to-teal gradient, plain white cards. `01.jpg` **Daily entry = one row per symptom with four segments None / Mild / Moderate / Severe; one tap each.** `02.jpg` Insights tabs Charts / Calendar / Comparison, 7D / 30D / 90D / 1Y. `03.jpg` printable reports and a CSV table. `06.jpg` Face ID lock. `07.jpg` Achievements: trophies for "2, 3, 5, 7, 10 … 365 days in a row" **and a second row "Sum of entries: 5, 10, 30, 60, 90, 365 entries"**.
- Borrow: the "sum of entries" badge row is exactly a total that only goes up (our no-streak rule); segmented severity row.

#### Wave Health (Treatment Technologies & Insights, USA)
- Store: 4.08 from 13 ratings (GB). Free. "Rated #1 symptom tracking app by Cedars Sinai, 2020".
- Screenshots (`refs/wave/01.jpg` to `07.jpg`): cornflower blue (#4B7BF0), white cards. `02.jpg` **Severity as five dots per symptom, growing from pale pink to deep red, with a label chip "4 - Very Severe"**; "Tap the circles to select the severity from 0 (None) to 4 (Very Severe), then hit Save"; camera and note buttons under "Add details". `04.jpg` Insights "Connections": "+175% More physical activity ⇄ Positive mood". `05.jpg` Medications: Active / Past, each dose "Not logged / Upcoming / Taken at 9:05 PM". `06.jpg` "Keep your doctor up to date on your progress".
- Complaints (29 of 50 fetched are 3 stars or lower): custom symptoms broken; hard to back-date ("easier back-dating").
- Borrow: five-dot severity row with a word label; Active / Past medicines; photo attach on a symptom. Make back-dating easy.

### A6. More condition-specific and clinic apps

#### Endo-App (Endo Health GmbH, Germany) — prescription app (DiGA)
- Store: 4.6 from 729 ratings (DE store; not in GB). Free on prescription. Updated 13 Nov 2026. "CE" mark on the first screenshot. Only 5 of 100 fetched reviews are 3 stars or lower.
- Screenshots (`refs/endo-app/01.jpg` to `08.jpg`): solid raspberry-crimson (#B8004C), white phone, burgundy headers (#93304F), flat illustration tiles.
  - `01.jpg` "Symptome dokumentieren": **a 2-column grid of big illustrated tiles: Bleeding, Pain map, Stomach/bowel, "Endo Belly", Pain during sex, Mood**. Each tile is a small drawing of a woman's body with the area highlighted.
  - `02.jpg` Who it is for, as a checklist, including **"Endometriosis / adenomyosis diagnosis *or suspicion*"**, with a drawing of the pink German prescription form.
  - `05.jpg` **Pain map ("Schmerzkarte")**: front and back female figures side by side, labelled left/right, **body regions filled yellow → orange → red**; tabs 7 days / 14 days / 1 month / 3 months; caption "The maximum pain value is shown for each body part".
  - `07.jpg` Diary with tabs Journal / Analyse / Log, month calendar, day summary split bar "0 Activity | 1 Symptom".
  - `08.jpg` "Positive motivation": confetti over the words "Breathe in. Breathe out. Keep breathing. It will be all right."
- Praise (translated): stands by me "on good and bad days and at doctor's appointments"; "my gynaecologist had no knowledge of the app".
- Complaints: content "not deep enough", wants links to the studies; English missing.
- Borrow: the symptom tile grid with endo-specific tiles ("Endo belly", pain during sex, bowel); the region-fill pain map with a period switch and "maximum value per body part"; "diagnosis or suspicion" stated as an entry condition. This is the only reimbursed endometriosis app found, so its screens show what a regulator accepted.

#### Allara (Astrid Health, USA) — PCOS telehealth clinic
- Store: 4.71 from 1,886 ratings (US store). App is free; care is paid. 47 of 100 fetched reviews are 3 stars or lower (the written reviews are far more negative than the star average).
- Screenshots (`refs/allara/01.jpg` to `05.jpg`): pale sky-blue gradient (#DCEBFB to #9DB8F5), navy pill buttons (#2B2F6B), blue italic serif for the key phrase ("*Personalized dashboard*"), cream cards. Dashboard = next visit card, "Are you experiencing any of these symptoms? Select a symptom, and we'll match with a provider" with tabs Period & Cycle Issues / Weight & Metabolism; messages list; visits list.
- Complaints: "The NP I saw was dismissive and condescending. All she really asked me… was my weight"; login failures; no-show appointments.
- Praise: "the first medical provider that has taken my hormonal health seriously in… 31 years".
- Borrow: calm clinical-blue look for the Reach pillar; "select a symptom and we'll match…" as the door to finding a specialist. Lesson: even a PCOS-specialist clinic gets reviews about dismissal and weight focus. Being believed is the product.

#### Elektra Health (My Elektra Inc., USA) — menopause
- Store: 3.8 from 10 ratings (US). Screenshots (`refs/elektra/01.jpg` to `05.jpg`): lavender wash, violet serif headlines, an old-looking app UI of course lists, coach chat and a "Menopause Mindset score" progress report. Nothing to borrow visually; noted for completeness.

#### Lively (Lively Cycle LLC) and PCOS Polly (indie)
- Lively: 4.71 from 2,769 ratings (GB). Screenshots (`refs/lively/01.jpg` to `08.jpg`): olive (#3D4130), taupe and orange with a thin display serif, cream gradient cards, film-style photos of young women ("Made by girls for girls"), a vertical "My phase" path. A good example of an editorial, fashion-magazine look; content is cycle-syncing lifestyle tips.
- PCOS Polly: 4.25 from 71 ratings (GB). Screenshots (`refs/pcos-polly/01.jpg` to `05.jpg`): mint and pink, **a kawaii flower-in-a-pot mascot that "levels up" ("Level: Twin Leaves")** as habits are logged, calorie/protein/fibre rings, "4/11 habits logged", meal photo scanner, onboarding step "16 of 17: Your personalized routine is ready!" recommending a supplement. Timeline day sheet lists symptoms as chips ("Chronic fatigue", "Hirsutism").
- Borrow: Polly's growing plant is a streak-free "total that only goes up" mascot mechanic. Avoid: supplement and diet prescriptions.

### A7. Mass-market wellness leaders (the "trusted by tens of millions" bar)

#### Oura (Oura Health, Finland) — 4.83 from 18,317 (GB)
- `refs/oura/01.jpg` to `08.jpg` (`grid.jpg`): near-black (#101214) with landscape **photography** behind the hero score (snowy peak, green hills), thin light grotesque plus a serif for the daily sentence ("Go get 'em!"). Home: four small scores across the top, one hero number in an arc, a two-line plain message, one "Learn more" pill. Vitals as a 2-column tile grid, each tile = name, one word ("Optimal", "Good", "Aligned", "No signs"), a number. "My Health" scale from "NEEDS CARE" to "THRIVING" with a serif headline "Rising heart health, with a dip in stress management". Charts are thin white lines on dark with word-labelled axes ("Stressed / Engaged / Relaxed / Restored").
- Borrow: one word per tile; y-axes labelled in words; a serif sentence as the day's headline. Avoid the dark-only look for a daytime GP conversation.

#### WHOOP (Whoop Inc., USA) — 4.76 from 13,466 (GB)
- `refs/whoop/01.jpg` to `08.jpg`: charcoal-navy, capitals in a condensed sans, three rings (Sleep, Recovery, Strain). Each detail screen: one big ring, four metric rows with a small bar and trend arrow "Today vs. prior 30 days", then a boxed plain-English paragraph and a link "DIVE INTO MY SLEEP →". `08.jpg` **Journal Insights "Recovery Impact Analysis"**: behaviours ranked on a centre-zero bar, **HURTS ← % impact → HELPS** (Hydration +24%, Caffeine -9%, Work late -6%).
- Borrow: the hurts/helps centre-zero bar; "today vs prior 30 days" arrows. For us the wording must be "recorded more often on days with…", not impact.

#### Headspace (Headspace Inc., USA) — 4.79 from 355,440 (GB)
- `refs/headspace/01.jpg` to `08.jpg`: orange (#F47D31), yellow (#FFCE45), indigo for sleep, flat rounded shapes with a simple smiling face; friendly geometric sans. Home "Good Morning, Katie / Start your day" as a vertical timeline of three cards with durations ("3-7 min", "1 min"). "Choose your teacher" (two named voices). A topic card titled "Navigating injustice".
- Borrow: every action labelled with how long it takes; a face made of two curved lines as the whole mascot; warm non-pink palette that still reads as kind.

#### Calm (Calm.com Inc., USA) — 4.72 from 326,840 (GB)
- `refs/calm/01.jpg` to `06.jpg`: blue-to-violet gradient (#4AA8F0 to #6A5AE0) over real mountain-lake photography, script logo, award laurels ("Most Trusted Brand U.S. 2026, Newsweek", "Editor's Choice"), celebrity and teacher portraits on cards.
- Borrow: nature photography as atmosphere; laurels for genuine third-party awards only.

#### ZOE (Zoe Ltd, UK) — 4.76 from 27,419 (GB)
- `refs/zoe/01.jpg` to `08.jpg`: sunflower yellow (#FFD000) frame, warm cream app (#F5F1E8), black grotesque, **real food photography**, green/amber score dots; a tiny yellow blob mascot "Ziggie" with two dot eyes sits in the corner of advice cards ("Ask Ziggie"). "Diet quality: Good 60" on a coloured arc. "Unique plants this week 10/30". A named scientist on video: "Welcome to my lab". Tagline "Support your gut with science, not spin."
- Borrow: UK science-brand tone ("science, not spin"); the mascot as a small corner companion on advice cards rather than a full-screen character; a three-segment progress bar on multi-step explainers.

#### Noom (Noom Inc., USA) — 4.65 from 63,605 (GB)
- `refs/noom/01.jpg` to `08.jpg`: salmon (#F2B8A8), cream cards, teal accents, an old-style serif for headlines; a winding "course map" path; "Today's lessons" with ticks and a "1 day streak" chip; coach chat: "Hey, don't worry about it. Remember: it's all about progress, not perfection."
- Borrow: the reassuring coach line pattern after a slip. Onboarding length is covered in B1 (and is a warning).

#### MyFitnessPal (MyFitnessPal Inc., USA) — 4.7 from 476,375 (GB)
- `refs/myfitnesspal/01.jpg` to `08.jpg`: royal blue (#1F6BF0), white cards on pale grey, week row of ticks, "+" floating button. **Voice logging**: one big round button, "Go for it! Talk when you're ready to log your meal." with an example sentence in grey. Progress cards headed by a sentence: "Excellent! Trending up this week".
- Borrow: voice entry screen with an example sentence; log by photo. Both are low-effort modes for bad days.

### A8. Asked for but not collected (and why)
- **Flaredown** (id 982963596): Apple's lookup returns nothing in GB or US; it appears to have left the store. **Ekvi** (id 6447644926, endometriosis, found by web search) and **PCOS Tracker** (id 1462891293): lookup returned nothing in the stores tried.
- **Endometrix, Lyv, Flutter Health, Human Health, Bezzy, Evernow, Pollie, Veri / Levels, Ovia (cycle app), Curable's rival Pathways**: Apple's search service stopped answering after the first 50 or so queries (rate limit), and web search did not surface a store id in the time available. Not covered; nothing is claimed about them here.
- Syrona Health is covered as its app **SORA**. Extra apps added that were not on the list: ENdi, Endo45, Endolog, Health & Her, Visible, Juno, Moody Month, Symptom Tracker゜, Lively, PCOS Polly, PCOS Pal.
- Totals: **46 apps, 339 store screenshots opened, 5,334 reviews fetched** (digests read for every app; full text searched for "doctor", "report", "character", "streak").

---

## B. Pattern library

Each pattern names the apps and the file that shows it. "Recommended for Zeeba" lines are my reading of the evidence, marked as such.

### B1. First-run and onboarding question flows
What the screenshots show:
- **One question per screen + visible progress**: frendo "1/20" bar (`refs/frendo/01.jpg`); Migraine Buddy "11/13" (`refs/migraine-buddy/04.jpg`); Balance questionnaire (`refs/balance/02.jpg`); Ada chat with "↑ Previous" (`refs/ada/02.jpg`, `03.jpg`); Duolingo fat green bar + X (`refs/duolingo/02.jpg`); PCOS Polly "16 of 17" (`refs/pcos-polly/04.jpg`); ZOE three-segment bar (`refs/zoe/06.jpg`).
- **A fork question that tailors everything**: Health & Her "Which stage are you?" six pills (`refs/health-and-her/05.jpg`); Natural Cycles "Choose your mode. Switch at any time" (`refs/natural-cycles/07.jpg`); Clue "What do you want to track?" (`refs/clue/03.jpg`) and "Select your birth control. This helps us tailor the app" (`refs/clue/08.jpg`).
- **Sign-up placement**: Aavia puts **"Continue anonymously"** first, above Google and Apple (`refs/aavia/07.jpg`); Flo sells **Anonymous Mode** (`refs/flo/09.jpg`). The opposite draws 1-star reviews: frendo ("forced to create an account to simply view the app"), CareClinic ("no way… to actually explore the app before"), Cysterhood (account then paywall), PCOS Pal ("after going through the entire setup process, i am greeted with a subscription page").
- **Welcome cards**: Endo45 three illustrated cards then "Let's Go!" (`refs/endo45/01.jpg` to `03.jpg`).
From published teardowns (secondary sources, not verified by me in the live apps):
- Flo: about **55 steps**, "dozens of questions", "constant micro-reinforcements that validate the user's input", then a soft paywall with a 14-day trial at about 4 min 22 s (screensdesign.com/showcase/flo-period-pregnancy-tracker). Another gallery counts 57 screens (gallery.reteno.com/flows/app-screens-flo).
- Duolingo: "Just 7 quick questions before we start your first lesson!", and the account request comes **after the first lesson**, framed as saving progress; Duolingo's own executive is quoted saying that moving sign-up later lifted daily users by about 20% (taplytics.com/blog/duolingo-ab-test-onboarding; screensdesign.com/articles/duolingo-onboarding-design).
- Noom: up to **113 screens**, 10 to 15 minutes, roughly 40 to 50 questions, with statistic and testimonial screens between them (revenuecat.com/blog/growth/web-to-app-onboarding-funnel). A benchmark of 119 apps puts the typical quiz at about 4 question screens (lazyweb.com/research/how-many-quiz-questions-onboarding).
- Finch: she names the bird in a short chat before anything else (screensdesign.com/apps/finch-self-care-pet).
Recommended for Zeeba: 6 to 8 questions, one per screen, Duolingo skeleton (close, progress bar, one line, big cards), each with a one-line "why we ask" (Clue). Let her record her first entry before the account request ("save what you just recorded"). Offer a no-email start. Never end the flow on a paywall. Every question needs "Not sure" / "No idea" (Migraine Buddy) and must work for no periods, hysterectomy, not sexually active (reviews of Health & Her, Hormona, Endo45).

### B2. Daily check-in entry
- **One question fills the screen**: Manage My Pain "How is your pain right now?" (`refs/manage-my-pain/01.jpg`); Endo45 "How do you feel?" single button (`refs/endo45/05.jpg`); Daylio five faces (`refs/daylio/02.jpg`); Apple State of Mind slider with a living shape (`refs/apple-health/05.jpg`); Endolog full-screen pain number tinted by colour (`refs/endolog/03.jpg`).
- **Icon grid, multi-select, one Apply**: Flo (`refs/flo/04.jpg`); Health & Her (`refs/health-and-her/03.jpg`); Endo-App tiles (`refs/endo-app/01.jpg`); Stardust 3D icons (`refs/stardust/03.jpg`); Daylio activities (`refs/daylio/03.jpg`).
- **Severity in one tap per symptom**: SORA None/Low/Med/High grid (`refs/sora-syrona/02.jpg`); Symptom Tracker four segments (`refs/symptom-tracker-cziko/01.jpg`); Wave five dots (`refs/wave/02.jpg`); Bearable pills with am/mid/pm/night (`refs/bearable/05.jpg`); Balance four full-width answers (`refs/balance/02.jpg`); Guava 1 to 10 dot row (`refs/guava/01.jpg`).
- **0 to 10 number row**: frendo (`refs/frendo/03.jpg`). **Slider**: Manage My Pain, Moody Month (`refs/moody-month/03.jpg`). **Dial**: Migraine Buddy (`refs/migraine-buddy/03.jpg`).
- **Yes/No swipe card**: Aavia "Any bleeding today?" (`refs/aavia/02.jpg`). **Confirm-or-correct**: Moody "Does this sound like you today?" (`refs/moody-month/02.jpg`).
- **Type or talk**: Juno "I have an awful migraine." (`refs/juno/02.jpg`); MyFitnessPal voice (`refs/myfitnesspal/03.jpg`).
- **"Nothing to report" as a first-class answer**: Flo "Everything is fine"; Endolog "No Flow" pre-selected (`refs/endolog/08.jpg`); Migraine Buddy "No idea".
- **Day vs moment**: Phendo (`refs/phendo/01.jpg`).
Recommended: Today opens on one pain question with functional anchors (Endolog `07.jpg`), then an optional icon grid, then "More to log?" (Moody). Always offer "No pain today" and "Same as yesterday" in one tap.

### B3. Pain location and body maps
- Region-fill map, front and back, with left/right labels and a 7 d / 14 d / 1 m / 3 m switch: Endo-App (`refs/endo-app/05.jpg`). Best found.
- Heat-spot outline body, front/back toggle: Phendo (`refs/phendo/07.jpg`).
- Tap-to-shade regions on a drawn head: Migraine Buddy (`refs/migraine-buddy/01.jpg`, `03.jpg`).
- Simple figure with dots: Guava (`refs/guava/01.jpg`).
- Word chips instead of a map: frendo (Pelvic, Vulva, Ovaries, Rectal…) (`refs/frendo/03.jpg`); Phendo left/right pelvis and ovary circles (`refs/phendo/05.jpg`); Manage My Pain location percentages in the report (`refs/manage-my-pain/06-report-crop.jpg`).
Gap seen: no app shows a pelvis-level map (uterus, left/right ovary, bladder, bowel, lower back, thighs). Whole-body figures make endo pain a small dot.

### B4. Home / Today layouts
- **One hero fact + one action**: Flo "Period Day 2" (`refs/flo/01.jpg`); Clue ring sentence (`refs/clue/01.jpg`); Natural Cycles verdict circle (`refs/natural-cycles/02.jpg`); Oura (`refs/oura/grid.jpg`); Manage My Pain (`01.jpg`); Endo45 (`05.jpg`).
- **Stack of summary cards, each opens a logger**: Bearable (`refs/bearable/02.jpg`); Apple Health Summary (`refs/apple-health/01.jpg`); CareClinic check-in list (`refs/careclinic/01.jpg`).
- **Week strip across the top**: Bearable, Endo45, Flo, Apple Cycle Tracking (`refs/apple-health/04.jpg`), MyFitnessPal.
- **Timeline of short tasks with durations**: Headspace (`refs/headspace/grid.jpg`); Finch goals (`refs/finch/04.jpg`).
- **Greeting by name**: frendo "hey Emma,", Headspace "Good Morning, Katie", Endo45 "Juliet, How do you feel?".
- **"You haven't tracked anything today" banner**: frendo (`02.jpg`). Reads as a telling-off; avoid.

### B5. Charts and insights
- **Sentence first, chart second**: Apple Health Highlights (`refs/apple-health/02.jpg`, `03.jpg`); Oura; WHOOP boxed paragraph; Visible summary rows (`refs/visible/03.jpg`); frendo insight card.
- **Days-in-pain donut split by with / without bleeding** + "X of 25 days" bars: ENdi (`refs/endi/03.jpg`).
- **"X% while on period vs otherwise"**: Guava (`refs/guava/05.jpg`); Endolog averages in / outside period (`refs/endolog/06.jpg`).
- **Severity strips over months**: Visible PDF (`refs/visible/07-report-crop.jpg`); Juno stacked severity bars (`refs/juno/02.jpg`); Bearable stacked bars + "also tend to have" (`refs/bearable/08.jpg`).
- **Calendar as chart**: Endolog pain rings (`refs/endolog/02.jpg`); Daylio Year in Pixels (`refs/daylio/06.jpg`); Migraine Buddy crossed days (`05.jpg`); Manage My Pain calendar (`04.jpg`); Clue per-cycle bars (`refs/clue/04.jpg`); Balance dot grid (`refs/balance/06-report-crop.jpg`).
- **Hurts / helps ranked bars**: Bearable (`03.jpg`); WHOOP (`refs/whoop/grid.jpg`); CareClinic correlations (`05.jpg`); Guava sentence cards (`02.jpg`); Juno "Possible trigger… 4 times this week" (`06.jpg`).
- **Status words on her own data**: Clue "Typical / Atypical"; Apple "Typical"; Hormona "NORMAL" chip.
- **Range and period chips**: 7D / 30D / 90D / 1Y (Symptom Tracker), 2W / 1M / 6M (Visible), This month / 6 / 12 months / Lifetime (ENdi).
- **Phase-by-symptom percent table**: Aavia (`refs/aavia/06.jpg`).
Recommended: lead Evidence with three counted facts in sentences, then the ENdi donut, the Visible strips, and a year grid. Counts and percentages of days, never causes.

### B6. Doctor report / export / share
- **Visible Health Summary** (`refs/visible/07-report-crop.jpg`): best layout. Date span and months in the header; "Self-reported daily via the Visible app"; severity strips; burden line; periods strip; treatments timeline; 30-day and long-term versions.
- **Manage My Pain** (`refs/manage-my-pain/06-report-crop.jpg`): densest. Trend charts with averages and counts ("39 pain records"), then percentage tables: location, associated symptoms, characteristics, aggravating, alleviating, ineffective. Footnote on how the figures were worked out. Page "3 / 32" is too long for a GP.
- **Balance Health Report** (`refs/balance/06-report-crop.jpg`): identity, age, conditions, procedures and medicines first; then cycle history.
- **Guava visit summary** (`refs/guava/04-report-crop.jpg`): her questions first; "curated by the patient and may not be comprehensive"; meds with her notes; allergies; conditions.
- **Endolog PDF** (`refs/endolog/06.jpg`): "82/93 days logged"; pain during vs outside period; symptom frequency table.
- **Migraine Buddy** (`05.jpg`): one headline number, share icon.
- **Clue** "Report for doctor" button on the analysis page (`refs/clue/04.jpg`); **Apple** "Export PDF" in Cycle Tracking (`refs/apple-health/04.jpg`); **Juno** report builder with range chips and a contents checklist (`refs/juno/03.jpg`); **ENdi** appointment card with numbered questions (`refs/endi/05.jpg`); **SORA** "Share your datapoints"; **Aavia** "Designed with doctors".
- What users say: Balance "reports can be emailed direct to GP: an absolute godsend"; Endolog "download a PDF to give to my specialist"; Bearable "collect proof of my symptoms to show doctors to push for diagnosis"; Daylio 2-star "Missing PDF reports… to share with dr's". Failures: Balance "No report will generate", "the report… doesn't reflect al[l] the data".
Recommended one-page order: who she is and what she takes (Balance) → one headline line of counted days (Migraine Buddy) → severity strips with periods and medicines beneath (Visible) → small percentage tables (Manage My Pain) → her questions (Guava, ENdi) → source and completeness line (Visible, Endolog, Guava).

### B7. Lab results and medication
- **Labs**: Guava value on a three-zone bar + history over shaded bands (`refs/guava/03.jpg`); Hormona value, "NORMAL" chip, range lines, plain paragraph (`refs/hormona/03.jpg`); NHS App list by month with the GP comment "Normal - Take no action" (`refs/nhs-app/07.jpg`); ENdi tiles Bloods / Scans / Letters / Scripts (`refs/endi/04.jpg`); Guava profile icon row Labs / Meds / Conditions / Allergies (`refs/guava/08.jpg`).
- **Medicines**: Juno "Meds taken 2/3", grouped by time of day, "Taken at 12:32 PM" (`refs/juno/05.jpg`); Bearable dose tiles and reminders (`refs/bearable/10.jpg`); CareClinic "18 doses left" (`03.jpg`); Wave Active / Past + Not logged / Upcoming / Taken (`refs/wave/05.jpg`); NHS App status chips (`refs/nhs-app/06.jpg`); **"Did it help?"**: Manage My Pain Better / No change / Worse (`05.jpg`), Phendo Helped / Hurt / No effect / Can't tell (`03.jpg`); Visible treatments timeline in the PDF.

### B8. Photography vs illustration vs mascot
- **Real photography as atmosphere (outside the app UI)**: Hormona (skin, shoulders), Visible (woman outdoors, sky), Juno (sky, face), Clue (red swimwear, runner), Natural Cycles (woman holding phone), Calm and Oura (landscapes), Lively (film-style portraits), ZOE (food, scientist), Endolog (silhouette).
- **Flat illustration of women**: Endo45, Migraine Buddy, Balance, Flo, Endo-App tiles.
- **Mascot**: Bearable bear (`refs/bearable/01.jpg`), Finch bird, Duolingo owl, ZOE "Ziggie" corner blob, Juno ginger girl peeking over cards, Headspace face, PCOS Pal tomato in a lab coat, PCOS Polly pot plant, Flo's new "battery character" (reviews only).
- **No imagery at all**: NHS App, Apple Health, Manage My Pain.
- Evidence on mascots: loved when it is the app's heart from day one and never nags (Finch 4.93, Bearable "I saw a little bear… and immediately downloaded"). Hated when bolted on and pushy (Flo, Nov 2026: "I hate the new battery character", "irritating little character on my lock screen, just begging me to 'check in'"). Juno's is called "slightly sycophantic". No export or doctor report seen in these screenshots carries a mascot (Juno's report builder and ZOE's score screens are the nearest, and both keep the character off the data).

### B9. Colour palettes of the top 15 (hex by eye) and what they signal
| App | Main colours | Signals |
|---|---|---|
| Flo | pink #FFC2CF, lilac #E4D3EC, coral button #FF5C7A | soft, feminine, mass-market |
| Clue | red #C1121F, off-white #FAF7F4, teal #127C99 | bold, scientific, unembarrassed about blood |
| Natural Cycles | lilac wash #F6DDF7, plum #6B0F5A, status green | regulated product, one verdict |
| Stardust | space purple #1A0B3B + neon | play, Gen Z |
| Balance | dark teal #0F5564, indigo #3F3FBF, warm off-white #F5F1EF | grown-up, medical, calm |
| Hormona | off-white #FAF8F5, near-black #1E2230, lilac/coral curves | premium, clinical-lifestyle |
| Bearable | blue-violet #4A55D6 to sky #B9ECF6, teal #2DB5A3, coral | friendly, gender-neutral |
| Visible | navy #151B4A, mint #A8DEC5, peach #F2A28B, sky photo | serious, humane |
| Migraine Buddy | slate indigo #454C7A, crimson #D4265C | steady, clinical with one alarm colour |
| Guava | emerald #0A9670, white | records, trustworthy |
| Apple Health | white on grey #F2F2F7, one colour per data type | neutral system |
| NHS App | NHS blue #005EB8, grey #F0F4F5 | official |
| Oura / WHOOP | near-black, white line charts, one accent | performance, premium |
| Headspace / ZOE | orange #F47D31 / yellow #FFD000, cream | warm, optimistic |
| Finch / Duolingo | sky #A5DDFB / green #58CC02, chunky shapes | play |
Reading: the women's-health field is crowded with pink, lilac and red. The apps that read as "evidence" (Visible, Guava, Balance, NHS, Manage My Pain, Migraine Buddy) use navy, teal, green or blue with at most one warm accent. Pain scales are green → amber → red everywhere (Manage My Pain, Endolog, Migraine Buddy, Visible strips).

### B10. Tone of voice (exact words from screenshots)
- Believing her: Endolog "We know what "painful periods" means."; Visible "Invisible illness, made visible."; ENdi "Walk in prepared. Leave feeling heard" and "Ten minutes with a GP. Make them count"; Balance user quote "gave me confidence to ask for treatment!".
- Plain science: ZOE "science, not spin"; Clue "Strict data privacy"; Natural Cycles "The algorithm has predicted…"; Guava "We do NOT sell your data".
- Kind, not pushy: Visible "Take it easy… Take a moment to rest if possible."; Finch "Celebrate your progress, not perfection"; Noom coach "it's all about progress, not perfection"; Juno "That sounds awful - I've logged that for you."
- Plain questions: Manage My Pain "Where does it hurt?", "What made your pain worse?", "What did you do that mattered to you today?"; Moody "Does this sound like you today?".
- To avoid: Endo45 "Let's Beat Endo!", "Go beyond what doctors offer"; Stardust "Track all the fun symptoms", "Estrogen is THE party drug"; Curable's framing (review: "your pain is real, but it's in your head"); Aavia "Hormonoscope".

### B11. Gentle gamification without streak guilt
- **Totals that only go up**: Symptom Tracker "Sum of entries" badges 5 / 10 / 30 / 60 / 90 / 365 (`refs/symptom-tracker-cziko/07.jpg`); Endo45 "Days logged 52" and "Best days 15" (`08.jpg`); Endolog "82/93 days logged"; PCOS Polly plant "Level: Twin Leaves" (`refs/pcos-polly/01.jpg`); ZOE "10/30 plants this week".
- **Forgiving a gap**: Finch streak row with a mended-patch icon for a missed day (`refs/finch/07.jpg`).
- **Tiny goals count**: Finch "Get out of bed" (`04.jpg`); PCOS Pal "Small win" tag (`refs/pcos-pal/05.jpg`).
- **Celebration for showing up**: Finch confetti; Endo-App confetti with "Breathe in. Breathe out… It will be all right." (`refs/endo-app/08.jpg`).
- **Streaks as used by others**: Duolingo flame (`refs/duolingo/grid.jpg`), SORA coins + flame (`refs/sora-syrona/01.jpg`), Aavia "60/60 logs", CareClinic "Longest streak", Noom "1 day streak", Symptom Tracker "days in a row" trophies. Reviews show the cost: Finch "I've missed two days on last two monthly rewards"; Flo's nagging character; Bearable user "takes a while to record a full day so it resulted in me not using it".
Recommended: keep the existing no-streak rule. Evidence supports a growing total ("47 days of evidence"), completeness for the report ("28 of 30 days recorded"), and a mascot that grows or collects, never loses.

### B12. Accessibility and low-effort modes for bad pain days
- One-tap "nothing changed": Flo "Everything is fine"; Endolog "No Flow".
- Talk or type a sentence: Juno; MyFitnessPal voice.
- One big control per screen: Daylio faces; Apple slider; Endolog pain screen; Manage My Pain slider ("in less than 60 seconds").
- Flare shortcut always visible: Curable lightning button (`refs/curable/02.jpg`); Phendo "Track this moment".
- Energy language: Juno battery and spoons (`refs/juno/04.jpg`); Visible PacePoints.
- Back-dating: asked for in Wave reviews ("easier back-dating").
- Text size: Guava 1-star "Font size too small and not adjustable". Dark mode shown by CareClinic, Visible, Oura, Migraine Buddy.
- Privacy lock shown as a feature: Daylio PIN (`07.jpg`), Symptom Tracker Face ID (`06.jpg`).
Not seen anywhere in 339 screenshots: a stated "bad day mode", large-type mode, or a way for someone else to record for her.

---

## C. Strongest reference screens

### C1. Today tab (record)
1. `refs/manage-my-pain/01.jpg` — home is the pain question; nothing competes with it.
2. `refs/endolog/03.jpg` — full-screen pain number with a functional description and colour.
3. `refs/endolog/07.jpg` — 0 to 10 scale explained by what she can and cannot do.
4. `refs/flo/04.jpg` — icon-grid symptom picker with "Everything is fine".
5. `refs/bearable/02.jpg` — stack of summary cards with one-line plain summaries.
6. `refs/bearable/05.jpg` — severity pills with time-of-day slots.
7. `refs/sora-syrona/02.jpg` — None/Low/Med/High grid naming bowel, bladder and sex pain.
8. `refs/endo-app/01.jpg` — endo-specific symptom tiles.
9. `refs/apple-health/05.jpg` — single slider with a living shape; the Apple bar for delight.
10. `refs/juno/02.jpg` — type a sentence, mascot acknowledges, chart updates.
Also: `refs/apple-health/04.jpg` (day strip + log list), `refs/endo-app/05.jpg` (pain map), `refs/manage-my-pain/02.jpg` (plain-word follow-ups).

### C2. Evidence tab (charts and patterns)
1. `refs/endi/03.jpg` — days in pain, with and without bleeding; "3 of 25 days".
2. `refs/visible/07-report-crop.jpg` — severity strips over nine months.
3. `refs/apple-health/02.jpg` and `03.jpg` — sentence finding above each chart.
4. `refs/guava/05.jpg` — "61.5% while on period, 22.2% otherwise".
5. `refs/endolog/02.jpg` — calendar with pain rings.
6. `refs/daylio/06.jpg` — year in pixels.
7. `refs/bearable/08.jpg` — stacked severity bars and "you also tend to have…".
8. `refs/clue/04.jpg` — per-cycle bars, Typical / Atypical, "Report for doctor".
9. `refs/visible/06.jpg` — stacked charts on one time axis with symptom chips.
10. `refs/whoop/grid.jpg` (bottom right) and `refs/bearable/03.jpg` — hurts / helps bars.
Also: `refs/hormona/06.jpg` (sparkline rows), `refs/aavia/06.jpg` (phase table), `refs/endo-app/05.jpg` (pain map over time).

### C3. For my doctor tab (summary, PDF, reach)
1. `refs/visible/07-report-crop.jpg` — the one-page summary to beat.
2. `refs/manage-my-pain/06-report-crop.jpg` — percentage tables a clinician can scan.
3. `refs/balance/06-report-crop.jpg` — identity, conditions, medicines first.
4. `refs/guava/04-report-crop.jpg` — her questions, meds with notes, honest caveat.
5. `refs/endi/05.jpg` — appointment card with numbered questions.
6. `refs/juno/03.jpg` — report builder: range chips + "what this report tracks".
7. `refs/migraine-buddy/05.jpg` — one headline number and share.
8. `refs/endolog/06.jpg` — "Medical evidence for your doctor", days logged, in/out of period averages.
9. `refs/guava/03.jpg` — lab value on a zoned range with history.
10. `refs/nhs-app/07.jpg` and `06.jpg` — the register a UK GP recognises.
Also: `refs/endi/04.jpg` (Bloods / Scans / Letters / Scripts), `refs/balance/09.jpg` (consultation example video), `refs/hormona/03.jpg` (result explained), `refs/allara/grid.jpg` (clinic-blue reach screens).

### C4. Onboarding
1. `refs/duolingo/grid.jpg` (screens 2 and 4) — the question-screen skeleton.
2. `refs/frendo/01.jpg` — condition screener, 1/20, Yes / No.
3. `refs/balance/02.jpg` — validated questionnaire as four big answers.
4. `refs/aavia/07.jpg` — "Continue anonymously" first.
5. `refs/flo/09.jpg` — Anonymous Mode explained in one sentence.
6. `refs/health-and-her/05.jpg` — "Which stage are you?" fork.
7. `refs/clue/03.jpg` and `08.jpg` — "What do you want to track?" + why we ask.
8. `refs/ada/02.jpg` — guide introduces itself and says how long it takes.
9. `refs/migraine-buddy/04.jpg` — step counter and "No idea".
10. `refs/endo-app/02.jpg` — "diagnosis or suspicion" stated up front.
Also: `refs/finch/04.jpg` (first tasks are tiny), `refs/natural-cycles/01.jpg` and `refs/balance/01.jpg` (regulatory or ORCHA trust mark on screen one), `refs/visible/01.jpg` (the promise in five words).

---

## D. Gaps: what none of them does well for a dismissed woman with endometriosis or PCOS

1. **Nobody owns "be believed".** Endo apps are small, buggy and low-rated (frendo 3.38 from 16; Phendo 3.67 from 3; ENdi 31 ratings; Endolog 22; Endo45 25). The polished apps (Flo, Clue, Hormona) are about cycles and fertility. Balance proves the model works in the UK for menopause (27,540 ratings at 4.75, praised for the GP report) but nobody has done it for endo/PCOS.
2. **PCOS has no evidence tool at all.** Every PCOS app found (Cysterhood, PCOS Pal, PCOS Polly, Allara) is diet, weight loss, supplements or a US clinic. None records irregular cycles, hair, skin, fatigue and mood as dated evidence for a GP. Reviews even of the specialist clinic say "All she really asked me… was my weight".
3. **The doctor report is an afterthought nearly everywhere.** Visible and Manage My Pain have real ones; neither is for gynaecology. No report found shows pain against bleeding days, bowel/bladder/sex pain, days off work, and what she has already tried, on one page, in NHS-plain layout. No report states completeness and method prominently except Endolog and Visible in small print.
4. **Impact on life is barely recorded.** Only Migraine Buddy ("Missed days / Limited days") and Manage My Pain ("what mattered to you today") capture it. Missed work, cancelled plans and A&E visits are what move a GP; no endo app counts them.
5. **Apps slip into diagnosis, cure or lifestyle advice.** Endo45 ("Beat endo", "close to a cure"), Curable (pain is in the brain), Ada ("possible causes"), PCOS apps (supplements). "Evidence, not verdict" is an open position, and the safest one for UK rules.
6. **No pelvis-level pain map.** Body maps are whole-body; endo pain becomes a dot.
7. **Onboarding excludes real patients.** Reviews: no periods, hysterectomy, hormonal coil, not sexually active, larger bodies, trans users. Nobody asks "diagnosed, suspected, or not sure yet?" as the first fork except Endo-App's eligibility list.
8. **Trust is broken by money and accounts.** The most repeated complaints across the condition apps: paywall after set-up, features moved behind payment, forced account, data lost in an update. A clear "free to record and export, your data stays yours" promise would stand out.
9. **Nothing for the appointment itself beyond a PDF.** ENdi has question cards and Balance has consultation videos; nobody combines a 60-second "say this first" summary, her questions, and what to ask for next (referral, scan) in UK terms such as those the NHS App uses ("Referrals", "Waiting lists").
10. **No bad-day mode.** 339 screenshots, not one shows a stated low-effort mode. Juno's text logging and Flo's "Everything is fine" are the nearest.
11. **Mascots and evidence have not been combined well in women's health.** Bearable and Finch show it can be loved; Flo shows how fast it is hated when it nags; PCOS Pal's tomato in a lab coat undercuts seriousness. A warm guide on the recording side with a mascot-free, NHS-plain doctor side is not something any app here does.
12. **Design quality gap.** The best-looking apps (Hormona, Visible, Apple Health, Oura) are not for this user; the apps for this user look dated or generic. An Apple-grade endo/PCOS evidence app does not exist in the GB store today.
