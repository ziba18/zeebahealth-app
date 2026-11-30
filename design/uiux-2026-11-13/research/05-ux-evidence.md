# 05 · UX evidence and patient voice (Zeeba Health)

Written 13 Nov 2026 by the UX-evidence research agent. Status: COMPLETE (first full version).

## How to read this file

- Every claim carries a source ID in square brackets, for example [S7]. The source list at the end gives the URL. All 62 listed sources were opened in this session.
- **Designers and tester: start at section 10 (the 100-point scorecard) and section 11 (the 30 rules).** Section 6.3 has the verdict on the raspberry accent.
- Anything I could not open is marked **NOT VERIFIED** and listed separately at the end. Do not quote those in public material until someone opens them.
- Patient quotes are kept under 15 words. Quotes marked (direct) were read by me in the source text. Quotes marked (extracted) came through an automatic page reader, so check the exact wording against the source before printing them anywhere public.
- Where the evidence is thin or mixed I say so. Several popular beliefs (faces always build trust, long onboarding quizzes convert better, mascots help) do not have solid published support.

## The ten findings that matter most

1. **She has been disbelieved, repeatedly.** 84% of 97,307 women in England said there were times they were not listened to by healthcare professionals [S1]. In Endometriosis UK's 2024 report (4,371 people), 78% were told by a doctor they were "making a fuss about nothing" or similar, and diagnosis took 8 years 10 months on average [S2]. The app must never add to that feeling.
2. **She lacks information.** Only 8% of women felt they had enough information on gynaecological conditions [S1]. 72% of people with endometriosis were given no written information at diagnosis [S9].
3. **Tracking can hurt.** Women with endometriosis said seeing a record full of symptoms made them feel constantly ill, and some stopped for that reason [S3]. Tracking is "a constant reminder" and women ask for "little victory" features [S4].
4. **People stop tracking mostly for ordinary reasons** (forgetting, upkeep, skipping, taking a break), and nearly half feel guilt or frustration afterwards [S10, S11]. Design for stopping and coming back.
5. **Period apps fail irregular cycles and feel patronising.** Predictions fail for PCOS [S5, S7]; users call pink, flowery design condescending [S7].
6. **Doctors may not look.** Some patients said the doctor "wouldn't even look at" the printout [S3]. A GP face-to-face consultation in England averages 9.24 minutes [S41]. The summary must work in under a minute.
7. **Plain language helps everyone.** More than 4 in 10 adults struggle with health content written for the public, more than 6 in 10 when it includes numbers [S15]. Rewriting for low literacy raised task success from 46% to 82% for low-literacy users and from 68% to 93% for high-literacy users [S35].
8. **Looks decide trust first.** In a study of women choosing health websites, 94% of the reasons for rejecting a site were about design, not content [S61].
9. **Privacy is now a buying factor.** In an ICO-commissioned poll of 1,152 UK women, data transparency (59%) and security (57%) ranked above cost and ease of use when choosing a period app [S57]. Flo settled with the US regulator over sharing health data with marketing firms [S42].
10. **Apple and the NHS already wrote most of the rules.** 44×44 pt controls, 17 pt default text, 4.5:1 contrast, never colour alone, one thing per screen, onboarding "fast, fun, and optional" [S25, S26, S30].

---

## 1. Patient voice

### 1.1 What women say about appointments

**Not listened to (England, all women's health).** The government's call for evidence drew 110,123 responses, 97,307 from England. 84% said there had been times they were not listened to. The report says this happens "at all stages of the healthcare pathway" and that symptoms were "not taken seriously or dismissed upon first contact". The figure was highest for ages 20 to 39 (86%) [S1].

**Comfort and information.** 77% felt comfortable talking to professionals about menstrual wellbeing and 71% about gynaecological conditions, yet only 17% and 8% felt they had enough information on those topics. Women rely on family or friends (74%), Google (71%), other online sources (69%), GPs (59%) and the NHS (54%). Among Black respondents, only 39% relied on GPs and 30% on the NHS, compared with 48% and 44% of white respondents [S1].

**Endometriosis UK, "Dismissed, ignored and belittled" (March 2024, n=4,371)** [S2]:
- Average time to diagnosis: 8 years 10 months (up from 8 years in 2020).
- 47% saw a GP 10 or more times before diagnosis; 74% had 5 or more GP appointments before endometriosis was even suspected.
- 52% went to A&E at least once; of those, only 2% were investigated for endometriosis and 19% were told to go home.
- 78% were told they were "making a fuss about nothing" or similar, or not believed (69% in 2020).
- 31% were 16 or under when they first wondered if their symptoms were a problem.
- Direct quotes: "I was constantly dismissed, ignored and belittled by medical professionals"; "I was told I was being dramatic"; "I was told all pain was in my head".

**APPG on Endometriosis inquiry (October 2020, over 10,000 responses)** [S9]: 58% visited the GP over 10 times; 53% went to A&E; 46% found their GP unhelpful or very unhelpful; 72% were given no written information at diagnosis; 95% said it harmed their wellbeing; 89% felt isolated; 90% wanted psychological support and were not offered it.

**PCOS in UK general practice (Hillman and colleagues, BJGP 2020; survey plus 11 interviews; revised with input from Verity members)** [S6]:
- 83.1% (231 of 278) felt their GP could have done more.
- Time from first GP visit to diagnosis ranged from under a week to over 10 years.
- 74.9% said PCOS affected their mental health but only 34.9% had discussed it with a GP.
- Only 19.0% could recall any discussion of long-term health risks.
- Direct quotes: "My first thought was I'm faulty."; "Listen to me carefully"; "It's a daily battle."; "I am always trying to control my weight."
- One woman was told her facial hair was "very common, maybe I have Spanish ancestors", which she called the worst thing a GP said to her.

**Reddit r/endo (Loughran and colleagues 2025, 194 posts)** [S8]: posters felt GPs dismissed symptoms or blamed weight, asked how to get a GP to take them seriously, and asked whether their symptoms "sound like" endometriosis. Quotes (extracted): "I feel like my GP thinks that I am exaggerating or overreacting."; "Does this sound like endometriosis?"

### 1.2 What women say about tracking tools

**Why they track (McKillop and colleagues 2016; 5 focus groups, 27 women with endometriosis)** [S4]: to manage symptoms and find triggers, to plan work and social life, to improve conversations with doctors, and to help other women. They want to track pain (type, strength, place, how long), bleeding, bowel and bladder symptoms, fatigue, sleep, mood, sex, work impact and treatments. Existing apps lacked the range to reflect their experience. Tracking could feel discouraging, a constant reminder of illness, so they asked for positive "little victory" features. Quotes (extracted): "when you're talking to the doctor, you don't always remember"; "It's a survival guide".

**What happens after months of use (Oikkonen and Temmes 2025; 16 people with endometriosis, 13 clinicians, 43 written stories)** [S3]:
- Helpful: seeing a pattern, seeing a monthly overview that makes the pain concrete, recording medicines.
- Harmful: seeing many symptoms made some feel constantly ill and they stopped; constant symptoms gave no pattern, which made the illness feel ever-present; some were too tired to log.
- Commercial period apps annoyed them with alerts about "abnormal" cycles.
- Clinicians: specialists liked a monthly symptom view and non-pain symptoms. Some patients said non-specialist doctors ignored the printout. Clinicians wanted the 0 to 10 pain scale because research and clinics use it.
- Quotes (extracted): "the doctor wouldn't even look at it"; "becomes so full of notes that it's not useful".

**PCOS and tracking (Chopra and colleagues, CHI 2021; 10 interviews plus a PCOS subreddit)** [S5]: 8 of 10 tracked in some way, but only 3 with an app. A common complaint was that apps cannot predict periods for irregular cycles. Women wanted to track PCOS-specific things: acne, facial hair growth, hair loss, weight, medicines. Direct quotes: tracking tools were "too complicated to maintain" and "not personal"; period apps are "one-layered"; she wanted "something more centric towards a person having PCOS".

**Period apps in general (Epstein and colleagues, CHI 2017; 2,000 app reviews, 687 survey responses, 12 interviews)** [S7]: people track to be prepared, to understand their body, and to give doctors accurate dates. They dislike wrong predictions, pink and flowery styling (found condescending or embarrassing), assumptions about sex, partners and wanting a baby, and the lack of discretion and export. Quotes (extracted): "they have tried to make it 'feminine' by adding flowers"; "a lot of them just felt kind of condescending"; "constant reminder of trying to conceive and not succeeding".

**What they love and hate in named apps (Flo, Clue, Bearable, Frendo).** I searched for Reddit threads comparing these apps and did not find one I could open, only vendor pages and app-store listings. I have not opened any Reddit thread directly. Treat any claim about what Reddit users think of a named app as **NOT VERIFIED**. The published studies above cover the same ground more reliably: wrong predictions, not enough symptom range, fertility assumptions, pink styling, privacy.

### 1.3 What this means for the three tabs

| She says | Source | Design consequence |
|---|---|---|
| "I was told I was being dramatic" | S2 | Never grade, question or soften what she records. Record it as she said it. |
| She forgets details in the appointment | S4 | The doctor summary is the product. One screen she can hand over or read aloud. |
| Seeing all symptoms made her feel always ill | S3 | Evidence tab shows good days too, and leads with what is useful for her, not a wall of red. |
| Too tired to log | S3 | A bad-day entry must take a few taps, with no typing. |
| Apps can't predict irregular cycles | S5, S7 | No cycle predictions. No "your period is late" messages. (Also matches the fixed purpose.) |
| Wants acne, hair, weight tracked | S5 | Symptom list must cover PCOS signs, worded without shame. |
| Pink and flowers feel condescending | S7 | No floral, no pastel-pink "girly" styling. |
| Doctor ignored the printout | S3 | Put the three most important facts at the top in large type. Use the 0 to 10 scale doctors use. |
| Got no written information | S1, S9 | Short, plain explanations inside the app, linked to NHS pages. |

### 1.4 Three evidence-based personas

These are composites built from the figures above. They are not real people.

**Persona A · Maya, 19, suspected endometriosis, heavy painful periods**
- Evidence base: 31% first worried about symptoms at 16 or under [S2]; teens told period pain is normal and they are "being dramatic" [S2]; 51% of 16 to 17 year olds use social media for health information [S1]; only 2% of that age group feel they have enough information on gynaecological conditions [S1].
- Situation: student, misses classes, has been to the GP three times and A&E once, sent home with painkillers. Her mum says it runs in the family.
- Phone confidence: high. Patience for forms: low. Will delete an app that looks childish or pink [S7].
- Needs: to be believed; words to use with the GP; proof of missed days; privacy from family and flatmates [S7].
- Worst day: curled up, cannot type. Needs a two-tap entry.
- Success: walks into the GP with one page showing "14 days of pain at 7 or above in 3 months, 6 days of college missed".

**Persona B · Priya, 28, diagnosed PCOS, irregular cycles, hair and weight distress**
- Evidence base: 83.1% felt the GP could have done more; 74.9% say mental health affected, 34.9% discussed it [S6]; "My first thought was I'm faulty" [S6]; apps fail irregular cycles, wants acne and hair tracked [S5]; cultural silence around PCOS noted by an Asian participant [S6].
- Situation: office job, diagnosed two years ago, given the pill and told to lose weight. Cycles of 35 to 90 days. Has tried Flo and Clue; the "late period" alerts upset her.
- Phone confidence: high. Trust: low after app privacy stories [S42, S57].
- Needs: tracking that does not assume a 28-day cycle; neutral words for hair, skin and weight; no weight targets, no diet advice; clear privacy.
- Worst day: a weight or hair comment from someone. Needs a place to record impact on mood without being told to cheer up.
- Success: a 6-month view she can take to an endocrinology referral.

**Persona C · Farah, 41, years of dismissal, low digital confidence, English as a second language**
- Evidence base: average wait 8 years 10 months, 47% saw GP 10 or more times [S2]; more than 4 in 10 adults struggle with health content, more than 6 in 10 with numbers [S15]; low-literacy readers read every word, cannot scan, and lose their place when scrolling [S35]; Black and Asian women rely less on GP and NHS sources [S1].
- Situation: two children, part-time work, heavy bleeding and pelvic pain for 12 years, told it is stress. Uses WhatsApp and the camera, little else. Her daughter set up her phone.
- Phone confidence: low. Fears pressing the wrong thing and losing data.
- Needs: one question per screen, big buttons, short everyday words, pictures that help, nothing that moves or times out, an undo for everything [S25, S30, S35].
- Worst day: flooding at work. Needs to record it in two taps and trust it saved.
- Success: hands the phone or a printed page to the GP, who understands it in 30 seconds.

---

## 2. Designing for pain, fatigue and brain fog

### 2.1 Why people stop tracking

- **The stage model (Li, Dey and Forlizzi, CHI 2010)** [S12]: five stages (preparation, collection, integration, reflection, action). Problems in an early stage carry into later ones. Collection barriers reported by 68 trackers: the tool was not to hand (13), forgetting (12), lack of time (11), motivation (5). Direct quote: "keeping up the motivation to do so, finding payback for the investment of time and effort."
- **The lived informatics model (Epstein and colleagues, 2015)** [S10]: real tracking includes deciding, choosing a tool, tracking, **lapsing** and **resuming**. Four kinds of lapse: forgetting, upkeep, skipping on purpose, and suspending. Around 15% of people still called themselves trackers after a month without using the tool. Direct quote: "technically, I haven't [stopped] – I am just in between usages".
- **After stopping (Epstein and colleagues, 2016; 193 former Fitbit users; the paper's title is "Reconsidering the Device in the Drawer")** [S11]: nearly half felt guilt or frustration. People who felt guilt liked a gentle invitation back; people who found tracking useless found the same message presumptuous. Messages that asked people to explain themselves were rated as judgemental.
- **Chronic illness is different.** In multiple sclerosis, tracking gave some people a sense of control and made others anxious. Direct quote: "sometimes, I feel a bit obsessed with it" [S13]. Fixed symptom lists could make people "worry unnecessarily about symptoms they don't have" [S13]. In migraine (279 surveyed), the design lessons were: support flexibility, account for burden, negativity and lapsing, and help people manage with uncertainty [S14].
- **Long-term conditions overall (Baykoca and colleagues 2026, overview of 19 reviews, 262 studies; read via the King's College London summary)** [S48]: people stop when an app asks too much, gives too little, or does not fit around changing symptoms, work and caring. Stopping is not always failure. Recommendations: cut data entry, let users set their own goals and reminders, use non-stigmatising language, design for low digital confidence.

### 2.2 What keeps people going

- Seeing a pattern or a change over time [S3]; a sense of control [S13]; a use for the data, especially in appointments [S4]; "little victories" [S4]; flexibility in what and when to track [S14, S48].
- The three needs in self-determination theory, as applied to health apps in [S48]: **autonomy** (it is my choice, I can change it), **competence** (I can do this, it is clear), **relatedness** (someone trusted is on my side). Women with endometriosis completed these scales in [S4].

### 2.3 Cutting effort

- **Cognitive load** is "the amount of mental resources that is required to operate the system". Cut clutter, build on what users already know, and take work off the user: show instead of ask, re-show what she already entered, set sensible defaults [S22].
- **One thing per screen.** GOV.UK: start with each page "containing just one thing"; it helps people understand, recover from errors, and use a phone [S30]. Apple's Assistive Access guidance: "Break up multistep workflows so people can focus on a single interaction per screen" [S25].
- **Tap targets.** Apple: 44×44 pt default on iPhone, 28×28 pt absolute minimum, about 12 pt padding around bezelled controls [S25]. NN/g: at least 1 cm × 1 cm physical size; make the main action bigger; older adults and people on the move need more [S23]. WCAG 2.2 AA floor: 24×24 CSS px [S24].
- **Gestures.** Use the simplest gesture; give a button alternative to every swipe [S25]. This matters for the pain slider: it needs tap-able numbers as well as drag.
- **No timers.** "Prefer dismissing views with an explicit action"; avoid auto-dismissing views [S25]. A toast that vanishes is a risk for Farah.
- **Confirm destructive actions twice**; make everything else undoable [S25, S21 heuristic 3].
- **Low-literacy reading** [S35]: one main column, main point at the top, nothing that moves, as little scrolling as possible.

### 2.4 Rules for a bad day

1. A complete entry is possible in 3 taps or fewer with no typing (pain number, save). Everything else is optional. [S3, S12, S48]
2. The app never shows a gap as a failure. No "you missed 4 days". [S10, S11]
3. After a break, the first screen is the same friendly entry screen, with no catching-up task. An optional "add earlier days" link is enough. [S10, S11]
4. Reminders are her choice, in her words, at her time, and easy to switch off. [S27, S48]
5. The Evidence tab shows good days and changes, so the record is not only a list of suffering. [S3, S4]

---

## 3. Health literacy and plain language

### 3.1 The numbers

- NHS digital service manual: "More than 4 in 10 adults struggle with health content written for the public" and "more than 6 in 10" when it includes numbers and statistics [S15]. The page does not give a reading age and says not to rely on readability tools: "It's best to test it with your users" [S15]. (A specific "UK average reading age of 9 to 11" figure is widely repeated; I did not open a primary source for it this session, so it is **NOT VERIFIED** here.)
- NN/g test with 50 users: rewriting a medical site for lower literacy raised success from 46% to 82% for lower-literacy users and from 68% to 93% for higher-literacy users, and cut task time by more than half for both. Recommended level: about US 6th grade (age 11 to 12) for main screens [S35].

### 3.2 NHS words (from the A to Z of NHS health writing) [S19]

| Use | Not |
|---|---|
| tummy, or "tummy (abdomen)" | abdomen alone |
| womb | uterus |
| pee, poo | urinate, stool, bowel movement |
| a very heavy bleed | haemorrhage |
| period products | sanitary or hygiene products |
| medicine | medication, drugs |
| condition, problem | disease, disorder |
| having, living with | suffering from |
| get or have symptoms | develop or experience symptoms |
| for a long time, does not go away | chronic (explain if used) |
| sudden | acute |
| usually | normally ("can make people feel abnormal") |
| chance | risk |
| ease the pain, help with pain | reduce pain |
| feeling sick, being sick | nausea, vomiting |
| doctor, nurse or other healthcare professional | clinician |
| GP, a GP, your GP | (do not say "triage" in a GP setting) |
| you, your | the patient, the user |
| cannot, do not (in body text) | can't, don't |
| for example, such as | eg, ie, etc |
| and | & (except A&E) |
| PMS (premenstrual syndrome) first time, then PMS | PMT |

Other NHS inclusive-language rules: only mention sex or gender when relevant; address the reader as "you"; do not ask for a title such as Miss or Mrs [S51]. For skin, say "brown and black skin" and "white skin", not "dark" or "light", and show the same symptom on several skin tones [S52]. This applies directly to acne and hair-growth pictures.

### 3.3 Numbers, dates and risk [S16]

- Numerals always, including 1 and 2. Round to whole numbers.
- Prefer "1 in 7 people" to "14.3%". "Percentages are often better avoided." Do not mix formats.
- Dates as "6 August 2026". Months in full. Times as "5:30pm". Ranges with "to", not a dash. Durations as "6 hours 30 minutes".
- The NHS says visual aids may help with statistics but research is not yet strong enough for it to recommend them [S16].

### 3.4 Charts for people who do not read charts

Evidence opened this session (via the CDC health literacy research summaries) [S49]:
- Tables scored highest for understanding and bar graphs did well in younger and older adults; pie and clock charts were liked but poorly understood (van Weert 2021).
- In 420 men, numeracy predicted correct answers for line graphs and pie charts but **not** for bar charts or pictographs (Hamstra 2015). So bars and icon grids are safer for low numeracy.
- Showing options one at a time rather than all together improved understanding, especially for low numeracy (Zikmund-Fisher 2011, 1,781 women).
- A systematic review of probability formats found conflicting evidence and concluded that "best" depends on the goal (Ancker 2022).
- **NOT VERIFIED** (search result only, page blocked): the Turchioe 2019 systematic review of 39 patient-facing visualisation studies, reported as finding that more patients understand number lines and bar graphs than line graphs.

What follows for the Evidence tab:
1. Say it in a sentence first, in numerals: "Pain at 7 or above on 9 of the last 30 days." The chart supports the sentence, not the other way round. [S15, S16, S35]
2. Default to **bars** or a **calendar of dots** (one mark per day, an icon grid in time order). Avoid pie charts. Use a line only for an expert view. [S49]
3. One chart per card, one message per chart. [S49, S30]
4. Label values directly on the chart. Do not rely on a colour key. [S58]
5. Counts of days ("9 days") rather than averages ("mean 5.3") or percentages. [S16]
6. Test with real low-literacy users; the NHS says no formula replaces that. [S15]

There is no good published evidence I could open on the best way to show a **pain trend** to patients specifically. Mark that as an open question to test.

### 3.5 What GPs can use

- Mean GP face-to-face consultation in England: 9.24 minutes (1.3 million consultations, 316 practices, 2013 to 2014) [S41].
- Specialists valued a **monthly** symptom view and non-pain symptoms; clinicians wanted the 0 to 10 scale; some non-specialist doctors ignored printouts [S3].
- Period-app users want "concise summaries that doctors can use" and export [S7].
- **NOT VERIFIED** (abstract and search result only): West and colleagues, CHI 2018, describe six points where clinicians struggle with patient data, including judging its quality, finding what is relevant to today's problem, and data not being in a clinical format.

Rules for the doctor page: one side of A4; the top third answers "what, how long, how bad, what impact" in 4 lines; dates and counts; 0 to 10 scale; medicines tried; her one question for the doctor; no diagnosis words; no mascot or decoration.

---

## 4. Onboarding

### 4.1 What the platform owner says (Apple) [S26, S29, S27]

- "If onboarding is necessary, design a flow that's fast, fun, and optional." Ideally people understand the app "simply by experiencing it".
- Teaching too much backfires: people "feel overwhelmed and may be less likely to remember".
- Prefer interactive learning and context tips over a tutorial. If she skips it, do not show it again, but keep it findable in settings.
- "Provide reasonable default settings"; "Postpone nonessential setup flows or customization steps."
- Let people experience the app before asking for ratings or purchases.
- Permissions: "Avoid requesting permission at launch unless the data or resource is required for your app to function." Ask when she first uses the feature. A pre-alert screen is allowed, with **one** button titled "Continue" or "Next", not "Allow", and no cancel option.
- Notifications need explicit permission; never send marketing without separate agreement; provide an in-app screen to change the choice.

### 4.2 What usability research says (NN/g)

- Most apps should avoid onboarding where possible. It is justified when the app needs user information to work or the content depends on her answers (their example: a diet app asking current weight). Swipe-through "deck of cards" tutorials did not improve task performance in their research. Make skip obvious and show progress [S32].
- Customisation requests "should be brief and explain why the data is needed" [S32].
- Login walls: users cannot judge the value before signing up but know the cost is high, especially on a phone. Show real content first [S33]. Hidden rates or walls reduce trust: "I feel they are not open enough" [S39].
- Permission requests: tie the request to her action, offer value first, explain the benefit in plain words, not "to improve your experience" [S34].
- Progress indicators: in the study NN/g cites, people who saw a progress bar waited about three times longer and were more satisfied [S37].

### 4.3 Question count and drop-off

- Baymard's checkout research (the best-measured form on the internet): field count affects usability "far more than the number of steps"; the average checkout has 11.3 fields but most need only 8; 17% of shoppers have abandoned a checkout because it was too complicated [S59].
- GOV.UK: keep a "question protocol". Only ask a question if you know you need it, why, what you will do with it, and who must answer [S30].
- NHS: "make sure you need each question" and "consider the sensitivities around your questions" [S17].
- **NOT VERIFIED:** claims that long personalised quizzes (Noom, Flo) raise conversion. I found only vendor blogs, teardowns and one unnamed dashboard, with numbers pointing both ways. I found no published per-screen drop-off data from Flo, Noom or Duolingo on onboarding length. Do not cite "longer onboarding converts better" as evidence. Duolingo's own published numbers are about streaks, not onboarding (see section 8).

### 4.4 Sensitive questions

- Ask only what changes what she sees today [S30, S32]. Say why, in one line under the question [S32, S29].
- Every health question has "Prefer not to say" or "Skip", and skipping never blocks progress [S26, S44 choice].
- No title, no gender question unless needed [S51]. No weight question at onboarding (weight is a known distress point in PCOS [S6]).
- Use her words back to her; do not relabel what she said [S44 empowerment, S2].

### 4.5 Consent screens

- People do not read long terms. **NOT VERIFIED** in detail (SSRN blocked; figures from search results only): Obar and Oeldorf-Hirsch's "biggest lie on the internet" study, in which almost all participants agreed to terms containing absurd clauses.
- Apple: people are "less likely to be comfortable sharing data ... if they don't understand exactly how you plan to use it"; be specific; process on the device where possible [S29].
- UK trauma-informed practice: trust comes from transparency; choice means supported decision-making [S44].
- Practical rule that follows: the consent screen states in 3 short lines what is stored, who can see it, and how to delete it, with the full policy one tap away. (The consent wording itself is fixed by project rules and must not be changed without a version bump; this section is about layout and comprehension testing only.)

### 4.6 Order that the evidence supports

1. Show what the app does with one real example (a sample doctor page), not a slideshow. [S26, S32, S33]
2. Sign-up at the point where saving health data requires it, with the reason stated. (Zeeba must have an account and consent before any health data is saved, so a wall is justified here under NN/g's "high-value, personal" exception [S33]; the reason should be said in plain words.)
3. Consent, short and specific. [S29, S44]
4. No more than about 5 to 8 answers in total before she reaches Today, each on its own screen, each skippable, with a visible progress bar. [S30, S37, S59]
5. First entry made with her, on the real screen. [S26]
6. Notification permission asked only after her first saved entry, with a one-button primer. [S26, S29, S34]

---

## 5. Trust and "the same every time"

### 5.1 What makes a health product feel trustworthy

- **Looks come first.** Sillence and colleagues watched 15 women looking for menopause advice. 94% of comments about rejecting a site were about design: busy layout, poor navigation, boring colour, pop-up adverts, small print, too much text, a "corporate look and feel". For the sites they went on to trust, 83% of comments were about content: informative, unbiased, clear simple language, relevant illustrations, age-specific information [S61].
- **Four trust factors (NN/g)** [S39]: design quality ("Typos, broken links, and other mistakes quickly degrade credibility"), upfront disclosure, content that is complete and current, and links to the outside world (people trust outside sources more than the company's own claims).
- **The NHS uses colour for trust:** "Our brand colours help people recognise and trust that our services come from the NHS" [S53]. A stable palette is a trust signal in itself.

### 5.2 Privacy after Flo

- The US Federal Trade Commission said Flo promised to keep health data private but passed it, including pregnancy status, to Facebook's and Google's analytics units and others. The app had over 100 million users. The settlement required consent before sharing and an independent privacy review [S42].
- UK poll for the ICO (Savanta, 1,152 women, September 2023): a third had used a period or fertility app; transparency over data use (59%) and security (57%) mattered more than cost (55%) or ease of use (55%); 17% of those who saw more baby or fertility adverts found them distressing [S57] (the ICO's own page returned an error, so this is from a news report of the release).
- Users want discretion: neutral app name on screen, neutral notifications [S7].

Privacy cues to show in the design: a one-line promise on the first screen and under the consent button; "what we store / who sees it / delete everything" reachable in two taps from anywhere; no adverts ever; notifications that never name a symptom.

### 5.3 Consistency

- Nielsen heuristic 4: "Users should not have to wonder whether different words, situations, or actions mean the same thing" [S21].
- Jakob's law: users "prefer your site to work the same way as all the other sites they already know" [S38].
- GOV.UK: "Be consistent, not uniform" [S31].
- Apple: "Avoid using the same color to mean different things" [S28]; "Prefer system gestures and behaviors people are already familiar with" [S25].
- WCAG 2.2 has three criteria on this: consistent navigation (3.2.3), consistent identification (3.2.4), consistent help (3.2.6) [S40].

### 5.4 Why the McDonald's comparison holds, and its limit

- Ritzer's four features of the McDonald's model: efficiency (the quickest route from need to result), calculability (things are counted), **predictability** ("no matter where a person goes, they will receive the same service and receive the same product"), and control (standard procedures replace individual discretion) [S60, a Wikipedia summary of Ritzer].
- The known criticism is that it can become cold and impersonal [S60]. For Zeeba that is the exact risk to avoid: women are already treated as a number.
- **NOT VERIFIED:** Levitt's 1972 Harvard Business Review article "Production-line approach to service" (the classic source on McDonald's standardisation). Only the introduction was readable [S62]; I could not confirm the McDonald's passages.

Translated into interface rules:

| McDonald's principle | Zeeba rule (checkable) |
|---|---|
| Same menu board everywhere | The same 3 tabs, same order, same labels on every screen. Tab bar never hides. |
| Same counter, same steps | Every entry flow has the same skeleton: question on top, answer in the middle, one main button in the same place at the bottom. |
| The same burger every time | One card style, one button style, one sheet style. A component never looks different in two places. |
| Limited menu | One main action per screen. No more than 5 choices visible without a "More" row. |
| Picture menus | Every choice has an icon plus a word. Never icon alone, never word alone for key choices. |
| You always know the price | She always knows where she is (progress), what was saved (confirmation in the same place, same words), and how to go back. |
| Fast | A daily entry in under 30 seconds; app usable within 2 seconds of opening (cached data). |
| Friendly, scripted greeting | Fixed voice: warm, short, never clever at her expense. The same phrase for the same event every time ("Saved"). |
| Clean | No clutter, no adverts, no dead ends. |
| But not cold | Her name, her words, her choices appear on screen. The standard is in the structure, not in treating her as standard. [S44, S60] |

---

## 6. Colour

### 6.1 What is actually known

- **Hard rules.** Text contrast at least 4.5:1 (3:1 for large or bold text); interface parts and meaningful graphics at least 3:1; never use colour as the only signal [S25, S40, S53, S58]. Apple gives the same numbers and adds: check both light and dark, and support Increase Contrast [S25].
- **Colour-blindness.** About 1 in 12 men and 1 in 200 women; about 3 million people in the UK. Red/green types are most common, and people can confuse reds, greens, oranges, browns, purples, **pinks** and greys [S55]. Most Zeeba users are women, so the rate is low but not zero, and the doctor reading the PDF is as likely to be a man as a woman. Apple names red-green and blue-orange as hard pairs [S25].
- **Culture.** Apple: "red communicates danger in some cultures, but has positive connotations in other cultures" [S28]. **NOT VERIFIED** (search result only): Jonauskaite and colleagues 2020, 4,598 people in 30 nations, reported largely shared colour-emotion patterns (average similarity r = .88) with local differences.
- **Red and pain.** In a preregistered experiment (71 people), pain was rated most intense after a red cue and least after white, and people **expected** more pain from red [S56]. So red is the colour people already link with strong pain, which supports red-family for "severe" on a scale. The same study warns that red raises felt pain, which argues against flooding her screen with red when she is hurting.
- **The NHS reserves red for urgent care** and uses separate error and success colours [S53].
- **Pink.** App users described pink, flowery period apps as condescending and embarrassing, and asked for apps "that wasn't pink and/or flowery" (extracted quote) [S7]. This is evidence against pastel pink and floral decoration, not against every warm red. **NOT VERIFIED** (search results only): a Harvard Business School working paper reporting that explicitly gendered marketing backfires with women, and a UK dissertation reporting that younger women avoid pink-coded products.
- **Calm versus clinical.** Women rejected health sites with a "corporate look and feel" and "boring" colour [S61]. I found no opened study that compares "calm" and "clinical" palettes in health apps. Treat claims like "blue builds trust" as folklore unless someone produces a source.

### 6.2 What this means for the current palette

Current light theme (from `constants/zeebaUI.ts`): raspberry accent `#C81E55` on Apple grey `#F2F2F7` with white cards; period orange `#E8562A`; error red `#D70015`; secondary text `#6C6C72`. I computed WCAG contrast ratios for these this session.

| Pair | Ratio | Verdict against the rules above |
|---|---|---|
| Raspberry text on grey canvas | 4.99:1 | Passes 4.5:1 |
| Raspberry on white card / white text on raspberry button | 5.57:1 | Passes |
| Secondary grey text on canvas / on white | 4.67 / 5.22:1 | Passes, with little margin on the canvas |
| White text on period orange | 3.62:1 | **Fails** for normal text. Only acceptable for large or bold labels and icons |
| Input and chip outline `#8E8E93` on white | 3.26:1 | Passes 3:1 for components |
| White card against grey canvas | 1.12:1 | Card edges are almost invisible to low vision. Fine if nothing depends on seeing the edge; otherwise add an outline |
| Raspberry versus error red (lightness) | 1.03:1 | **Same lightness and close in hue.** For red/green colour-blind readers and in greyscale they are the same colour |
| Raspberry versus period orange (lightness) | 1.54:1 | Not distinguishable by lightness alone; must differ by shape or label |

### 6.3 Verdict on raspberry `#C81E55` on `#F2F2F7`: KEEP THE COLOUR, RESTRAIN ITS USE

**Verdict: restrain.** Do not change the hue on the evidence available; cut down where it appears and what it means.

Why not "change":
- The only opened evidence on pink in this product category is Epstein 2017 [S7]. What users objected to was a package: bright pink plus flowers plus "feminine" styling that felt condescending and embarrassing to have seen on their phone. The quotes are about apps that "tried to make it 'feminine' by adding flowers" and "a bright pink tracking app" (extracted). That is evidence against pink as the theme of the whole app, not against a dark, saturated red-pink used as an accent.
- `#C81E55` is not a pastel. It passes contrast for text and buttons (4.99:1 on the canvas, 5.57:1 on white), which baby pinks cannot do [S25, S40].
- No opened study shows that another accent hue (blue, green, purple) would be trusted more in a health app. Swapping it would be folklore, not evidence.

Why not plain "keep":
- At full-screen or large-area use, raspberry becomes "a bright pink app", which is exactly what [S7] users rejected, and Maya-type users will read it as girly.
- It sits at the same lightness as the error red (1.03:1) and close in hue, and red is what people expect "severe pain" to look like [S56]. One colour is close to carrying three meanings, against Apple's rule [S28].
- Pinks and reds are among the colours red/green colour-blind people confuse [S55]; a male GP reading the PDF has a 1 in 12 chance of that.

What "restrain" means, as rules the tester can check:
1. Raspberry is for **interactive things only**: the main button, the selected tab, links, the active control. Target: it covers no more than about 10% of any screen. No raspberry backgrounds, headers, gradients or full-width banners.
2. Raspberry is **never the pain scale** and never a chart series for symptoms. Pain uses its own single-hue ramp with numbers.
3. Raspberry is **never the error colour**. Errors always carry an icon and words.
4. Raspberry **does not appear on the doctor page or PDF**, which stays black, grey and one neutral data colour so it prints cleanly.
5. Nothing "feminine" sits next to it: no flowers, hearts, sparkles, script type or pastel-pink tints as large fills. Keep the tint `#FCE8EE` to small selected states.
6. The app icon and lock-screen notifications should not shout "period app" (discretion, [S7]).

When to revisit: if testing with 19 to 25 year olds produces "girly", "pink" or "period app" comments from more than a couple of participants, change the hue then. The evidence-neutral fallbacks would be a deeper berry or plum (further from pink, still warm, still passes contrast). That is a design choice to test, not something the literature settles.

### 6.4 Other implications for the palette

1. **Raspberry is defensible.** It meets contrast, it is not pastel, and it is not floral. The pink backlash evidence is about "girly" styling [S7]. Keep it saturated and adult; never pair it with flowers, hearts or script fonts.
2. **Raspberry is doing too many jobs next to red.** It is the action colour, close to the error colour, and close to what people read as "severe pain" [S56]. Apple says not to use one colour for different meanings [S28]. Give errors an icon plus words every time, and do not use raspberry as the "severe" end of the pain scale.
3. **Pain scale:** a single-hue ramp from pale to deep (lightness carries the meaning, so it survives colour-blindness and a black-and-white printer), with the number always shown. Deep red-family at the top end fits what people expect [S56], but keep the severe colour to the mark itself, not the whole screen.
4. **Period orange text labels** need dark text or larger type.
5. **Every colour-coded item needs a second cue** (number, word, icon or shape) [S58]. This is the single most common failure to check in mockups.
6. **The doctor PDF must work in greyscale.** GPs print in black and white.
7. **Grey canvas with white cards is the iOS convention**, which helps familiarity [S38, S25]. It is neutral, not "clinical" by any evidence I found.

---

## 7. Real photographs, illustration and mascot

### 7.1 What the evidence says

- **Real people get looked at; stock gets ignored.** NN/g eye-tracking: users ignore "feel-good" filler and stock models, and study photos of real people closely. Staff portraits drew more viewing time than text bios that took over three times the space, because they were "real people who actually work at the company" [S36].
- **Decoration on task screens is treated as advertising and skipped** [S36]. "Irrelevant images" add cognitive load [S22].
- **Women trusted health sites with "relevant illustrations"** and rejected corporate-looking ones [S61].
- **Faces and trust: mixed.** **NOT VERIFIED** (search results only, PDFs would not open): Cyr and colleagues (2009) found faces raised warmth and appeal, with trust rising only indirectly; Riegelsberger and Sasse (2002, 2003) found photos did not reliably raise trust and could make poor vendors look better. The honest summary is that a face helps when it is believable and relevant, and can backfire when it looks staged.
- **Skin tone.** NHS: show the same skin symptom on a range of skin tones; say "brown and black skin"; write alt text that names the tone [S52].
- **NHS guidance on photo choice:** the design-system images page returned an error, so I have no opened NHS rule on choosing photographs. **NOT VERIFIED.**
- **Mascots.** I found no controlled study showing that a mascot or virtual pet improves trust or outcomes in a health app. What turned up was reviews and vendor pages, including a secondhand report of a diary study where pet-style rewards turned supportive use into reward-chasing. **NOT VERIFIED.** The decision on Wren rests on brand judgement and user testing, not on published evidence.

### 7.2 Rules that follow

1. Photographs appear where a human presence helps (welcome, empty states, information pages, the website), and **not** on task screens such as the pain entry or the doctor page [S36, S22].
2. Use real, specific-looking women, not catalogue models. No laughing-at-nothing poses. If a photo could sit on a yoghurt advert, reject it [S36].
3. The set must show: ages from teens to 50s, several skin tones, different body sizes, at least one woman in a hijab, and visible acne or facial hair shown plainly and without a "before/after" framing [S52, S6, S44 cultural consideration].
4. Expressions are neutral to calm. Some may show tiredness or pain. No forced smiles next to pain content [S2, S44].
5. Anyone shown as a doctor, founder or reviewer must be the real person, named [S36, S39].
6. Never present a model as a patient with a quote. That is a fabricated testimonial [S39].
7. Every photo has alt text under 125 characters [S20].
8. Wren may greet, guide and celebrate that she recorded. Wren does not react to pain numbers, does not appear on the doctor page or PDF (existing project rule), and never replaces a label or instruction [S22, S26]. Test Wren with Farah-type and Maya-type users for "childish" reactions [S7, S19 "tummy... Some users find it childish"].

---

## 8. Gentle gamification

### 8.1 What is known

- **Streaks work by fear of loss.** Duolingo's own blog: as a streak grows, fear of losing it becomes the motivator. Allowing two "streak freezes" raised daily active learners by 0.38% without more days off; a better celebration animation raised 7-day retention of new learners by 1.7%; over 6 million people had a streak of 7 days or more. These are company figures, not independent research [S47].
- **Broken streaks push people away.** As summarised by The Decision Lab [S43] (secondary; the paper itself was not opened): Silverman and colleagues (Journal of Consumer Research, 2023) found people sometimes value the streak over the activity and are more likely to quit after a break; Etkin (2016) found that measuring an activity can drain the enjoyment from it. The same article describes Duolingo's "You made Duo sad" messages as guilt used as a tool.
- **Guilt is already the main feeling after stopping tracking** (nearly half of lapsed users) [S11], and tracking in chronic illness is already a reminder of being ill [S3, S4, S13].
- **Symptoms are not a behaviour she controls.** A streak rewards showing up daily. A woman in a flare who cannot log would be punished for being ill. No source I opened supports streaks for symptom tracking, and several point against it [S3, S11, S13, S14, S48].
- **What the motivation research supports instead** [S48, S4]: autonomy (her goals, her reminders), competence (clear feedback that what she did worked), relatedness (supportive language, a trusted person endorsing the tool).
- **Finch and Apple Fitness rings:** I found no opened, independent study of either. **NOT VERIFIED.** Do not cite them as evidence; they can be used as design references only.

### 8.2 Rules that follow

1. **No streaks, no "days in a row", no loss of anything for a missed day.** (Already a project rule; the evidence supports it.) [S11, S43, S47]
2. **Totals that only go up:** "42 days recorded", "3 months of evidence". They can never be broken. [S4 "little victory", S10]
3. **Celebrate the act, never the number.** Recording on a pain-9 day gets the same calm "Saved" as a pain-2 day. No confetti on a symptom entry. [S2, S56, S44]
4. **Milestones tied to usefulness:** "You now have enough for a doctor summary" is a reward with a purpose. [S12 "payback", S3]
5. **Coming back is welcomed, not noted.** No "we missed you", no count of days away. [S11]
6. **Rewards are optional and quiet.** Respect Reduce Motion; no auto-playing animation without a way to stop it. [S25]
7. **No leaderboards, no comparison with other women.** [S13, S44]
8. **Playful moments belong in low-stakes places** (onboarding, a first milestone, empty states), never on the doctor page. [S26 "fast, fun", S36]

---

## 9. Emotional and trauma-informed design

### 9.1 Principles

The UK government's working definition lists six principles [S44]. Each one maps to something checkable in a mockup.

| Principle [S44] | In the app |
|---|---|
| **Safety** (physical, psychological, emotional) | No surprises, no alarming colours or sounds, nothing lost by a wrong tap, private notifications. |
| **Trustworthiness** (transparency) | Says what is stored and who sees it; does what it says; same behaviour every time. |
| **Choice** | Every question skippable; she chooses what goes in the doctor summary; reminders are hers to set. |
| **Collaboration** | The summary is built with her and editable by her; her own words are kept. |
| **Empowerment** (a strong voice) | The app's output is her evidence in her name. It never tells her what her symptoms mean. |
| **Cultural consideration** | Photos, names, examples and wording that do not assume a white, young, slim, partnered user. |

### 9.2 Validating language

Why it matters: 78% have been told they were making a fuss [S2]; women want to hear "Listen to me carefully" answered [S6]. NHS wording norms: "living with", not "suffering from"; "usually", not "normally"; do not shame [S19]. Samaritans: show there is "no judgement or shame in the reaction"; changes are "their decision" [S45].

| Say | Do not say |
|---|---|
| "Saved. This is now part of your record." | "Great job!" after a pain entry |
| "That sounds like a hard day." | "Oh no! 😢" or "Stay positive!" |
| "You decide what goes in your summary." | "You should tell your doctor about this." |
| "You recorded pain at 8 or above on 6 days." | "Your pain is severe." (a verdict) |
| "Welcome back." | "You missed 5 days." |
| "Skip for now" | "Required" on a sensitive question |
| "Is this usual for you?" | "Is this normal?" [S19] |

The app records and reflects. It never interprets, never suggests a cause, and never names a condition (existing no-diagnosis rule).

### 9.3 When she logs severe pain

- Same calm confirmation as any other entry. No celebration, no alarm [S56, S44].
- One quiet, always-the-same line with a link, shown for entries at the top of the scale: where to get urgent help. NHS pattern: red is reserved for urgent-care information [S53]; use "a GP" for advice to seek care [S19].
- The link opens an urgent-help screen in NHS words: call 999 or go to A&E for an emergency; NHS 111 for urgent advice [S46]. The exact list of red-flag symptoms must come from NHS pages and be checked by a clinician. I have not verified a symptom list in this session and the app must not invent one.
- No pop-up that blocks her from saving. She came to record, so let her record first [S25, S21 heuristic 3].

### 9.4 If she writes about despair

UK signposting norms, from the NHS page on help for suicidal thoughts [S46]:
- "Help and support is available right now if you need it."
- Samaritans: call 116 123, any time, free.
- Shout: text "SHOUT" to 85258, any time, for people who do not want to talk.
- NHS 111, any time. 999 or A&E if she has seriously harmed herself or may be about to.
- Tone to copy: "You do not have to struggle with difficult feelings alone."

Samaritans guidance [S45]: no judgement or shame; do not pressure; never describe methods; point to 24-hour services, especially for people online late at night.

Design rules:
1. A "Need to talk to someone now?" link sits in the same place on every notes screen and in Profile. It is always there, so it never feels like an accusation. [S46, S44]
2. The help screen uses the NHS list above, tap-to-call and tap-to-text, with no extra words.
3. The app does not read her notes and judge her. Chat and analytics are off (project rule). If automatic detection is ever added, it needs clinical and Samaritans input first; Samaritans runs an advisory service for platforms (noted in search results; not opened, **NOT VERIFIED**).
4. Nothing she writes changes how the app treats her afterwards without her choosing it. [S44 choice]

---

## 10. The 100-point UX scorecard

For the testing agent. Every line can be checked from a mockup or a click-through. Score each line 0 (fails), half marks (partly), or full marks. A design with any **red-line fail** (marked ⛔) cannot score above 69 whatever its total.

### A. Core usability: Nielsen's 10 heuristics [S21] · 20 points (2 each)

| # | Criterion | Check on the mockup |
|---|---|---|
| A1 | Visibility of system status | After every save there is a visible confirmation in the same place with the same word. Multi-step flows show "step x of y" or a bar [S37]. |
| A2 | Match with the real world | No word on any screen that is in the "Not" column of section 3.2. Count violations; 0 = 2 points, 1 to 2 = 1, more = 0 [S19]. |
| A3 | User control and freedom | Every screen has a visible back or close. Every entry can be edited and deleted. Undo offered after delete [S25]. |
| A4 | Consistency and standards | Same component looks the same on all screens; same action has the same label everywhere; tab bar identical on all top-level screens [S28, S38]. |
| A5 | Error prevention | Destructive actions ask for confirmation; no free-text where a choice would do; sensible defaults (today's date pre-filled) [S22]. |
| A6 | Recognition, not recall | She never has to remember something from a previous screen; previous answers are shown back; choices are visible, not hidden in menus [S22]. |
| A7 | Flexibility and efficiency | A repeat entry ("same as yesterday") or quick entry exists; detail is optional [S14]. |
| A8 | Minimalist design | One main action per screen; no decorative image on a task screen; at most 2 text sizes plus a title per screen [S22, S36]. |
| A9 | Error recovery | Error messages are in plain words, say what happened and what to do, and use an icon plus text, not red alone [S58]. |
| A10 | Help | A context hint is available where a term might confuse; help is in the same place on every screen (WCAG 3.2.6) [S40]. |

### B. Effort on a bad day · 10 points

| # | Pts | Check | Source |
|---|---|---|---|
| B1 | 3 | A complete symptom entry can be saved in 3 taps or fewer from opening Today, with no typing. Count the taps. | S3, S12, S48 |
| B2 | 2 | Each onboarding or entry screen asks one thing. | S25, S30 |
| B3 | 2 | No screen shows missed days, gaps, or a broken count as a negative. ⛔ if a streak or "days in a row" appears. | S10, S11 |
| B4 | 2 | Nothing auto-dismisses or times out; toasts stay until dismissed or have a persistent equivalent. | S25 |
| B5 | 1 | The main action button is in the same reachable position (lower third) on every entry screen. | S23, S38 |

### C. Health literacy and plain language · 12 points

| # | Pts | Check | Source |
|---|---|---|---|
| C1 | 3 | Body text averages 15 words or fewer per sentence on sampled screens and uses everyday words (section 3.2). Sample 5 screens. | S15, S19, S35 |
| C2 | 2 | Numerals for all numbers; "1 in 5" or counts of days rather than percentages or decimals; dates as "6 August 2026". | S16 |
| C3 | 2 | Every chart has a one-sentence plain summary above it that states the finding. | S15, S35, S49 |
| C4 | 2 | Charts are bars, dot calendars or icon grids by default; no pie charts; values labelled directly. | S49, S58 |
| C5 | 2 | No diagnosis language anywhere: no condition named as hers, no cause, no probability, no treatment advice. ⛔ if present. | Project rule; S44 |
| C6 | 1 | Second person ("you", "your") throughout; no "the user" or "patients". | S19 |

### D. Accessibility: WCAG 2.2 AA and Apple HIG · 14 points

| # | Pts | Check | Source |
|---|---|---|---|
| D1 | 3 | All text meets 4.5:1 (3:1 if 18 pt or larger, or bold). Measure the 5 lowest-contrast text pairs. ⛔ if body text is below 3:1. | S25, S40 |
| D2 | 2 | Controls, icons that carry meaning, chart marks and input outlines meet 3:1 against what is next to them. | S40, S53 |
| D3 | 2 | No information by colour alone: every status, pain level, chart series and error has a number, word, icon or shape as well. Check by viewing the mockup in greyscale. | S58, S25 |
| D4 | 2 | All tap targets are at least 44×44 pt; none below 28×28 pt; adjacent targets have clear spacing. | S25, S23, S24 |
| D5 | 2 | Body text is 17 pt or larger; nothing below 11 pt; layout shown surviving text at 200% (one large-type mockup provided). | S25, S40 |
| D6 | 1 | Every drag or swipe has a tap alternative (pain slider has tappable numbers). | S25, S40 (2.5.7) |
| D7 | 1 | Motion is optional: a reduced-motion version is specified; no flashing; nothing auto-plays without a stop control. | S25 |
| D8 | 1 | Light and dark versions both shown and both pass D1 to D3. | S25, S28 |

### E. Emotional safety and trauma-informed design · 12 points

| # | Pts | Check | Source |
|---|---|---|---|
| E1 | 3 | No celebration (confetti, "Great job", happy mascot) is triggered by or sits next to a pain or symptom value. ⛔ if present. | S2, S44, S56 |
| E2 | 2 | Copy validates and never grades her: no "normal/abnormal", no "only", no "just", no advice she did not ask for. | S19, S45 |
| E3 | 2 | Every health question can be skipped, and the skip is as easy to see as the answer. | S44, S26 |
| E4 | 2 | Urgent-help and "talk to someone now" routes exist, are in the same place every time, and use NHS numbers (999, 111, Samaritans 116 123, Shout 85258). | S46, S45 |
| E5 | 2 | Returning after a gap shows the normal screen and a neutral welcome. No guilt wording, no count of days away. | S11 |
| E6 | 1 | Notifications shown in mockups reveal no symptom or health word on the lock screen. | S7, S57 |

### F. Onboarding · 10 points

| # | Pts | Check | Source |
|---|---|---|---|
| F1 | 2 | Value is shown before sign-up (a real example of the doctor summary or Today), not a feature slideshow. | S26, S32, S33 |
| F2 | 2 | Count the answers required before reaching Today: 8 or fewer = 2, 9 to 12 = 1, more = 0. | S30, S59 |
| F3 | 2 | Each question shows a one-line reason ("We ask this so that…"). | S29, S32, S34 |
| F4 | 1 | Progress indicator on every onboarding step. | S37, S32 |
| F5 | 2 | No permission prompt at launch; notification permission comes after first value, with a one-button primer titled "Continue" or "Next". | S26, S29 |
| F6 | 1 | Consent screen: what is stored, who sees it, how to delete, each in one short line; full policy one tap away. | S29, S44 |

### G. Trust, privacy and sameness · 10 points

| # | Pts | Check | Source |
|---|---|---|---|
| G1 | 2 | A plain privacy promise is visible on the welcome screen and at sign-up. No adverts or third-party logos anywhere. | S42, S57, S61 |
| G2 | 2 | "What we store" and "Delete my data" are reachable in 2 taps from Profile. | S29, S57 |
| G3 | 2 | Navigation is identical on every top-level screen: same tabs, order, labels, icons (WCAG 3.2.3, 3.2.4). | S40, S21 |
| G4 | 2 | Sameness audit: pick any 2 screens; cards, buttons, headings, spacing and the save pattern match. One mismatch = 1, more = 0. | S28, S31, S60 |
| G5 | 1 | No spelling mistakes, placeholder text, misaligned items or stretched images in the mockups. | S39 |
| G6 | 1 | It looks like an iPhone app: system type, standard back gesture, standard sheets and switches. | S25, S38 |

### H. Doctor-usefulness · 8 points

| # | Pts | Check | Source |
|---|---|---|---|
| H1 | 3 | The summary fits one side of A4 and the top third states: main problem, how long, how bad (0 to 10), effect on work or daily life. A stranger can repeat those 4 facts after 30 seconds. | S41, S3 |
| H2 | 2 | Uses dates, counts and the 0 to 10 scale; shows a monthly view; lists medicines tried. | S3, S7 |
| H3 | 1 | Readable when printed in black and white. | S58 |
| H4 | 1 | No mascot, photos, celebration or brand decoration on the doctor page or PDF. | S61, project rule |
| H5 | 1 | She can choose what is included before sharing. | S44, S3 |

### I. Imagery, colour and delight · 4 points

| # | Pts | Check | Source |
|---|---|---|---|
| I1 | 1 | Photos show believable, varied women (age, skin tone, body size, at least one hijab; acne or facial hair shown plainly). No stock-catalogue poses. | S36, S52, S6 |
| I2 | 1 | No pastel-pink, floral, heart or "girly" motifs. The accent colour is used only on interactive items and covers no more than about 10% of any screen; it is absent from the doctor page. | S7, section 6.3 |
| I3 | 1 | Each colour has one meaning. The action colour, the error colour and the "severe" colour are told apart by more than hue. | S28, S56, S58 |
| I4 | 1 | At least one moment of delight exists (first entry, first milestone), it is optional, and it is tied to recording, not to symptoms. | S26, S4 |

**Total: 100.** Bands: 90 or more = ready to show the owner; 80 to 89 = fix the listed items first; 70 to 79 = redesign the failing sections; below 70 or any ⛔ = reject.

### System Usability Scale (SUS) notes [S50]

- SUS is a 10-question survey answered by **real users after using the thing**. It cannot be filled in by looking at a mockup. The testing agent must not report a SUS score for static designs; it would be made up.
- Scoring: for odd items subtract 1 from the answer; for even items subtract the answer from 5; add up and multiply by 2.5. Range 0 to 100.
- The average across about 500 studies is 68. Above about 80.3 is the top 10% (grade A). Below 51 is the bottom 15%. A SUS score is not a percentage.
- It works with small samples but gives a wide margin; report a range, not a single number. It tells you how usable something feels, not what is wrong with it.
- Use it once a clickable build exists: 5 to 8 women per persona group, including at least 3 with low digital confidence, each doing 3 tasks (first entry, find a pattern, produce the doctor summary), then SUS. Target: mean above 80, and no persona group below 68.
- Until then, the testing agent can run a **cognitive walkthrough**: for each of the 3 personas and each of the 3 tasks, at each step ask "Will she know what to do? Will she see the control? Will she know it worked?" and log every "no". That is honest and checkable from mockups.

---

## 11. Thirty design rules

1. Record what she says exactly; never grade, doubt or reinterpret it. [S2]
2. No diagnosis, cause, probability or treatment language anywhere. [project rule; S44]
3. One thing per screen. [S25, S30]
4. A bad-day entry takes 3 taps or fewer and no typing. [S3, S12]
5. Everything beyond the pain number is optional. [S14, S48]
6. No streaks; use totals that only go up. [S11, S43]
7. Never show a gap as a failure; welcome her back without comment. [S10, S11]
8. Never celebrate next to a pain value. [S2, S56]
9. Tap targets 44×44 pt or larger; main action larger still. [S25, S23]
10. Body text 17 pt or larger and it must survive 200% enlargement. [S25]
11. Text contrast 4.5:1; controls and chart marks 3:1; check light and dark. [S25, S40]
12. Never use colour alone; always add a number, word, icon or shape. [S58]
13. One colour, one meaning; keep action, error and "severe" visibly different. [S28]
14. No pastel pink, flowers or hearts. [S7]
15. Use NHS everyday words: tummy, womb, pee, poo, medicine, usually. [S19]
16. Numerals, counts of days and "1 in 5", not percentages or decimals. [S16]
17. Say the finding in one sentence above every chart. [S15, S35]
18. Bars, dot calendars and icon grids first; no pie charts. [S49]
19. No cycle predictions and no "late" or "abnormal" alerts. [S5, S7, S3]
20. Include PCOS signs (acne, hair growth, hair loss) in neutral words; no weight targets. [S5, S6]
21. Show good days and changes, not only bad days. [S3, S4]
22. The doctor summary is one page, top third answers what, how long, how bad, what impact. [S41, S3]
23. Use the 0 to 10 pain scale and a monthly view for doctors. [S3]
24. Show value before sign-up; say why each question is asked; 8 answers or fewer before Today. [S32, S33, S59]
25. No permission prompt at launch; prime notifications after the first saved entry. [S26, S29]
26. State privacy plainly at the start; "what we store" and "delete" within 2 taps; no adverts ever. [S42, S57]
27. Same tabs, same components, same words, same save pattern on every screen. [S21, S38, S60]
28. Real, varied, believable women in photos; none on task screens or the doctor page. [S36, S52]
29. Nothing times out, auto-plays or needs a swipe without a tap alternative; honour Reduce Motion. [S25]
30. Urgent help and "talk to someone" are always in the same place with NHS numbers: 999, 111, Samaritans 116 123, Shout 85258. [S46, S45]

---

## Sources opened this session (62)

Patient voice
- S1 · DHSC, Results of the "Women's Health – Let's talk about it" survey (2022). https://www.gov.uk/government/calls-for-evidence/womens-health-strategy-call-for-evidence/outcome/results-of-the-womens-health-lets-talk-about-it-survey
- S2 · Endometriosis UK, "Dismissed, ignored and belittled" (March 2024). https://www.endometriosis-uk.org/sites/default/files/2024-03/Endometriosis%20UK%20diagnosis%20survey%202023%20report%20March.pdf
- S3 · Oikkonen and Temmes, Self-tracking in endometriosis, Social Studies of Science (2025). https://www.ebi.ac.uk/europepmc/webservices/rest/PMC12675829/fullTextXML (same paper as https://pmc.ncbi.nlm.nih.gov/articles/PMC12675829/)
- S4 · McKillop, Voigt, Schnall, Elhadad, Self-tracking among women with endometriosis, Journal of Participatory Medicine (2016). https://participatorymedicine.org/journal/evidence/research/2016/12/29/exploring-self-tracking-as-a-participatory-research-activity-among-women-with-endometriosis
- S5 · Chopra, Zehrung, Shanmugam, Choe, Living with Uncertainty and Stigma (PCOS), CHI 2021. https://par.nsf.gov/servlets/purl/10315475
- S6 · Hillman and colleagues, Women's experiences of diagnosis and management of PCOS, BJGP (2020). https://bjgp.org/content/bjgp/70/694/e322.full.pdf
- S7 · Epstein and colleagues, Examining Menstrual Tracking, CHI 2017. https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5432133/fullTextXML
- S8 · Loughran, Daken, du Plessis, Mullens, How women with endometriosis use Reddit, IJERPH (2025). https://www.ebi.ac.uk/europepmc/webservices/rest/PMC12652951/fullTextXML
- S9 · APPG on Endometriosis, Inquiry Report 2020. https://endometriosis-uk.org/sites/endometriosis-uk.org/files/files/Endometriosis%20APPG%20Report%20Oct%202020.pdf

Tracking and burden
- S10 · Epstein, Ping, Fogarty, Munson, A Lived Informatics Model of Personal Informatics (2015). https://my.eng.utah.edu/~cs5540/au16/readings/PersonalInformatics-Epstein2015.pdf
- S11 · Epstein and colleagues, Reconsidering the Device in the Drawer (2016). https://homes.cs.washington.edu/~jfogarty/publications/ubicomp2016.pdf
- S12 · Li, Dey, Forlizzi, A Stage-Based Model of Personal Informatics Systems, CHI 2010. https://my.eng.utah.edu/~cs5540/au16/readings/PersonalInformatics-Li2010.pdf
- S13 · Ayobi and colleagues, Quantifying the Body and Caring for the Mind (MS), CHI 2017. https://discovery.ucl.ac.uk/id/eprint/1543127/1/Ayobi_Quantifying_the_body_AAM.pdf
- S14 · Schroeder and colleagues, Examining Self-Tracking by People with Migraine (2018), summary page. https://library.selfresearch.org/research/examining-self-tracking-by-people-with-migraine-goals-needs-and-opportunities-in-a-chronic-health-condition/
- S48 · King's College London summary of Baykoca and colleagues (2026), JMIR mHealth and uHealth. https://www.kcl.ac.uk/why-do-we-stop-using-health-apps-and-is-that-always-a-problem

NHS and GOV.UK
- S15 · NHS digital service manual, Health literacy. https://service-manual.nhs.uk/content/health-literacy
- S16 · NHS, Numbers, measurements, dates and time. https://service-manual.nhs.uk/content/numbers-measurements-dates-time
- S17 · NHS, How to write good questions for forms. https://service-manual.nhs.uk/content/how-to-write-good-questions-for-forms
- S18 · NHS, Inclusive content (index page). https://service-manual.nhs.uk/content/inclusive-content
- S19 · NHS, A to Z of NHS health writing. https://service-manual.nhs.uk/content/a-to-z-of-nhs-health-writing
- S20 · NHS, Accessibility: design. https://service-manual.nhs.uk/accessibility/design
- S30 · GOV.UK Service Manual, Structuring forms. https://www.gov.uk/service-manual/design/form-structure
- S31 · GOV.UK, Government design principles. https://www.gov.uk/guidance/government-design-principles
- S44 · OHID, Working definition of trauma-informed practice (2022). https://www.gov.uk/government/publications/working-definition-of-trauma-informed-practice/working-definition-of-trauma-informed-practice
- S46 · NHS, Help for suicidal thoughts. https://www.nhs.uk/mental-health/feelings-symptoms-behaviours/behaviours/help-for-suicidal-thoughts/
- S51 · NHS, Sex, gender and sexuality. https://service-manual.nhs.uk/content/inclusive-content/sex-gender-and-sexuality
- S52 · NHS, Skin symptoms. https://service-manual.nhs.uk/content/inclusive-content/skin-symptoms
- S53 · NHS design system, Colour. https://service-manual.nhs.uk/design-system/styles/colour
- S54 · NHS, Colour vision deficiency (no figures on the page). https://www.nhs.uk/conditions/colour-vision-deficiency/

Nielsen Norman Group
- S21 · 10 Usability Heuristics. https://www.nngroup.com/articles/ten-usability-heuristics/
- S22 · Minimize Cognitive Load. https://www.nngroup.com/articles/minimize-cognitive-load/
- S23 · Touch Targets on Touchscreens. https://www.nngroup.com/articles/touch-target-size/
- S32 · Mobile-App Onboarding. https://www.nngroup.com/articles/mobile-app-onboarding/
- S33 · Login Walls. https://www.nngroup.com/articles/login-walls/
- S34 · Permission Requests. https://www.nngroup.com/articles/permission-requests/
- S35 · Writing for Lower-Literacy Users. https://www.nngroup.com/articles/writing-for-lower-literacy-users/
- S36 · Photos as Web Content. https://www.nngroup.com/articles/photos-as-web-content/
- S37 · Progress Indicators. https://www.nngroup.com/articles/progress-indicators/
- S38 · End of Web Design (Jakob's law). https://www.nngroup.com/articles/end-of-web-design/
- S39 · Trustworthiness in Web Design. https://www.nngroup.com/articles/trustworthy-design/

Apple Human Interface Guidelines (read through Apple's own data files because the pages need JavaScript)
- S25 · Accessibility. https://developer.apple.com/design/human-interface-guidelines/accessibility (data: https://developer.apple.com/tutorials/data/design/human-interface-guidelines/accessibility.json)
- S26 · Onboarding. https://developer.apple.com/design/human-interface-guidelines/onboarding
- S27 · Managing notifications. https://developer.apple.com/design/human-interface-guidelines/managing-notifications
- S28 · Color. https://developer.apple.com/design/human-interface-guidelines/color
- S29 · Privacy. https://developer.apple.com/design/human-interface-guidelines/privacy

W3C
- S24 · Understanding SC 2.5.8 Target Size (Minimum). https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html
- S40 · WCAG 2.2 quick reference (read as far as 2.2.1; later criteria named from its contents list). https://www.w3.org/WAI/WCAG22/quickref/?versions=2.2&levels=aaa
- S58 · Understanding SC 1.4.1 Use of Color. https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html

Clinicians, charts, measurement
- S41 · Stevens and colleagues, GP consultation duration in England, BMJ Open (2017). https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5701995/fullTextXML
- S49 · CDC, Health literacy research summaries: numeracy. https://cdc.gov/health-literacy/php/research-summaries/numeracy.html
- S50 · MeasuringU, Measuring usability with the System Usability Scale. https://measuringu.com/sus/
- S59 · Baymard Institute, Checkout form fields. https://baymard.com/blog/checkout-flow-average-form-fields

Trust, privacy, standardisation
- S42 · FTC press release on Flo Health (January 2021). https://www.ftc.gov/news-events/news/press-releases/2021/01/developer-popular-womens-fertility-tracking-app-settles-ftc-allegations-it-misled-consumers-about
- S57 · Verdict, ICO to review period tracking apps (September 2023; news report of the ICO poll). https://www.verdict.co.uk/ico-to-review-period-tracking-apps-over-data-security-fears/
- S60 · Wikipedia, McDonaldization (summary of Ritzer). https://en.wikipedia.org/wiki/McDonaldization
- S61 · Sillence, Briggs, Fishwick, Harris, Trust and Mistrust of Online Health Sites, CHI 2004. https://hci.rwth-aachen.de/materials/conferences/CHI2004/1p663.pdf
- S62 · Levitt, Production-line approach to service, HBR 1972 (introduction only was readable). https://hbr.org/1972/09/production-line-approach-to-service

Colour, gamification, safe messaging
- S43 · The Decision Lab, Streak creep (secondary summary of Silverman 2023 and Etkin 2016). https://thedecisionlab.com/insights/consumer-insights/streak-creep-the-perils-of-too-much-gamification
- S45 · Samaritans, Talking about suicide, self-harm and internet use (guidance for practitioners). https://samaritans.org/about-samaritans/research-policy/internet-suicide/guidance-for-practitioners/talking-about-suicide-self-harm-internet-use
- S47 · Duolingo blog, How the streak builds habit. https://blog.duolingo.com/how-duolingo-streak-builds-habit/
- S55 · Colour Blind Awareness, About colour blindness. https://www.colourblindawareness.org/colour-blindness/
- S56 · Wiercioch-Kuzianik and colleagues, Red induces hyperalgesia, Scientific Reports (2023). https://www.ebi.ac.uk/europepmc/webservices/rest/PMC10115883/fullTextXML

## NOT VERIFIED (found in search results but not opened, or blocked)

Do not quote these as fact until someone opens them.

| Claim | Why not verified | Where to look |
|---|---|---|
| Gibson-Helm and colleagues: a third of women waited over 2 years for a PCOS diagnosis; nearly half saw 3 or more professionals | Search results only; secondary reports disagree on exact figures | DOI 10.1210/jc.2016-2963 |
| Zaman and colleagues 2026: "Pain and Doctor Visits" is the most negative topic across women's-health subreddits | Page and PDF returned no text | https://formative.jmir.org/2026/1/e87782 |
| Turchioe 2019 review: number lines and bars understood better than line graphs | Publisher blocked automated reading; Europe PMC error | https://www.thieme-connect.com/products/ejournals/html/10.1055/s-0039-1697592 |
| West and colleagues, CHI 2018: six clinician barriers to patient-generated data | PDF did not download | https://eprints.soton.ac.uk/419930/ |
| Jonauskaite 2020: colour-emotion links in 30 nations | PDF did not download | https://biopen.bi.no/bi-xmlui/bitstream/11250/2761614/1/Jonauskaite_etal_2020_PsychScience.pdf |
| Cyr 2009 and Riegelsberger 2002/2003 on faces and trust | PDFs did not download | https://core.ac.uk/download/301343578.pdf · https://discovery.ucl.ac.uk/id/eprint/119042/ |
| Silverman 2023 (streaks) and Etkin 2016 (quantification) original papers | Read only through S43 | Journal of Consumer Research |
| Obar and Oeldorf-Hirsch: nobody reads terms | SSRN returned 403 | https://papers.ssrn.com/abstract=2757465 |
| ICO's own press release for the 2023 poll | Returned 404; used S57 instead | https://ico.org.uk/about-the-ico/media-centre/news-and-blogs/2023/09/ico-to-review-period-and-fertility-tracking-apps |
| Levitt on McDonald's specifics | Only the introduction loaded | S62 |
| "UK average reading age is 9 to 11" | No primary source opened; the NHS page gives no reading age | Office for National Statistics / National Literacy Trust |
| Harvard working paper and Lincoln dissertation on gendered or pink marketing backfiring | Search results only | newamerica.org/insights/products-over-ploys/ (cites it) |
| Reddit opinions of Flo, Clue, Bearable, Frendo | No thread opened; only vendor pages surfaced | old.reddit.com/r/endometriosis, r/PCOS |
| Finch, Apple Fitness rings, mascots: effect on trust or outcomes | No independent study found | (open question) |
| Flo, Noom, Duolingo onboarding-length results | Only vendor blogs and an unnamed dashboard | (open question) |
| NHS guidance on choosing photographs | Design-system images page returned 404 | service-manual.nhs.uk |
| Samaritans' 10 industry principles for platforms | Search results only | samaritans.org "Managing self-harm and suicide content online" |
| A clinically checked list of red-flag symptoms for the urgent-help screen | Not researched; needs NHS pages and a clinician | nhs.uk condition pages |

## Open questions the evidence does not answer (test with users)

1. Which pain-trend chart do women with low graph confidence read correctly: bars by week, or a dot calendar?
2. Does Wren read as friendly or childish to a 19-year-old and to a 41-year-old with low digital confidence?
3. Do real photographs raise trust in this app, or does a staged look lower it?
4. How many onboarding questions will these women answer before giving up?
5. Does a UK GP actually read the one-page summary in a 9-minute appointment, and which 4 lines do they read first?
