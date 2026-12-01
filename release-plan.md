# Zeeba Health: release plan and production-readiness review

Written 1 December 2026 on branch `flutter`. Target: UK launch in Q1 2027.
This is an engineering and product reading of public sources and the repo. It is not legal or regulatory advice.
Facts marked [S#] are cited in section 8. Anything marked "unverified" I could not confirm.

---

## 1. Verdict

**Not production-ready today. Ready for a closed beta in roughly 3 to 4 weeks, and for a UK public launch in March 2027 if the must-do items below are done.**

The idea and the compliance posture are strong. The product is deliberately a record-and-report tool (no score, no
diagnosis, no prediction), which keeps it out of the MHRA medical-device definition as the owner has read it
(`CLAUDE.md`, MHRA no-score rule) [S6][S7]. The server has a real privacy page, an explicit-consent gate, tests, London
hosting and a draft DPIA. What blocks launch is mostly operational and unfinished: the Flutter port has never been
shipped, there is no purchase flow, the database has no backups, the DPIA is unsigned, nothing has been tested on a
real phone in the Flutter build, and store accounts, signing and fees are not done.

### Scored checklist (0 = absent, 5 = launch-ready)

| Area | Score | Evidence from the repo | Gap |
|---|---|---|---|
| Product | 3.5/5 | Record, Prove (evidence pack, PDF), Reach (doctor report) exist in the RN app; the Flutter port is under way (`docs/FLUTTER_PORTING.md`, 201 Dart files). Body map, offline cache, outbox, period tool. | Flutter port not yet checked on a device; owner has not approved the period tool; no real-user feedback yet. |
| Clinical safety / regulatory | 3.5/5 | No-score, no-diagnosis, no-prediction rules written down; emergency and guard phrase test sets in `backend/tests/` (emergency_set, guard_set v1-v21, injection sets). | No written intended-purpose statement or regulatory position paper; no DCB0129 hazard log (needed only if sold into the NHS); no clinician review of report wording; owner copy rule "do not emphasise it will not diagnose" must still not create an implied claim. |
| Privacy / legal | 3/5 | `backend/app/routers/legal.py` UK GDPR privacy page (retention, deletion, rights); consent required before any record is saved (server refuses without `health_consent_at`); in-app account deletion (`user_bloc.dart`, `profile_bloc.dart`); `CONSENT_VERSION`; draft DPIA. | DPIA is DRAFT and unsigned; ICO fee not paid (DPIA says "OWNER"); processor agreements (Supabase, Google Cloud, Resend) not recorded; Resend (US) transfer needs a safeguard note; legal controller name and support mailbox unset; Apple team is the coworker's, not an organisation owned by the owner. |
| Security | 3/5 | bcrypt, 1 h access and 30 d refresh tokens, hashed reset codes, per-user query filtering with tests (`test_records_ownership.py`, `test_api_hardening.py`, `test_rate_limit_ip.py`), `/docs` off in prod, app lock (`local_auth`). | No independent penetration test; rate limits live in one process (1 instance); password accounts unconfirmed until `RESEND_API_KEY` is set; Google iOS client id equals the web id (see below); no secret scanning evidence; no crash or security monitoring. |
| Reliability / infra | 2/5 | Cloud Run `zeebahealth-api` in `europe-west2`, Supabase London, `api.zeebahealth.com` through Firebase Hosting. Offline cache and outbox in the app. | **Supabase free plan: no backups, pauses after 7 days idle.** Single instance that sleeps (cold starts; 60 s Firebase cut-off). No uptime monitor, no alerting, no staging, no tested restore. The old Render service still must run for Basket Buddy. |
| Store readiness | 2/5 | Bundle id `com.zeebahealth.app` consistent on iOS and Android; entitlements include Sign in with Apple; `PrivacyInfo.xcprivacy` present; usage strings for mic, speech, photos, camera, Face ID; `store/` has description, keywords, promo, subtitle; support page in `support-site/`; ASC record exists. | Android release build is signed with the **debug** key (`android/app/build.gradle.kts:39`) and no keystore exists; no screenshots; age rating and App Privacy answers not done; no demo account; Play Console not set up (Health apps declaration is mandatory for every app [S11]); App Store record belongs to the coworker's team; account is on Extended Review after the October 2.3 rejection (`store/APP_STORE.md`). `google_sign_in` iOS id in `dart_defines.json` equals the web id: iOS sign-in will fail or be rejected until a separate iOS OAuth client is created and the reversed id is added to Info.plist. |
| Monetisation | 1/5 | Server side exists: `routers/billing.py`, `services/billing.py`, `entitlements` table, `test_billing.py`. | No purchase package in `pubspec.yaml` (no `purchases_flutter`), no paywall screen, no RevenueCat project, no ASC products, no Paid Apps agreement, no tier or price decision. |
| Support | 2/5 | Support page, support email setting, in-app deletion. | Support mailbox is a personal Gmail in `dart_defines.json.example`; no help-centre or macro replies; no escalation path for a user in distress. |
| Analytics / measurement | 1.5/5 | Analytics deliberately off (needs its own consent line). | No crash reporting at all (no Sentry or Crashlytics in `pubspec.yaml`); no funnel measure; no beta feedback channel. A privacy-safe approach is needed (see 3). |
| Test and code quality | 3/5 | 31 Flutter test files + `integration_test/auth_flow_test.dart`; `flutter analyze` on this branch: 0 errors, 0 warnings, 124 info lints (mostly `curly_braces_in_flow_control_structures`); 39 backend test files; no TODO/FIXME in lib, packages or backend app. Many working-tree changes are still uncommitted (59 entries in `git status`). | No device-level test of the Flutter build; integration coverage covers auth only; no accessibility audit. |

**Overall: roughly 2.7 / 5. Decision: NO-GO for public release now. GO for internal and TestFlight beta once the Section 3 "must" items marked Beta are done.**

---

## 2. Market summary and positioning

### Market (category name used here only because market reports use it)

- Published estimates of the global femtech market for 2025 range from about $9 billion to about $70 billion, because firms
  define it differently; growth forecasts mostly sit between 9% and 18% a year, and North America is the largest region
  [S1]. The narrower "women's health app" segment is estimated at about $5.3 to $5.8 billion for 2025 [S1]. Treat all of
  these as order-of-magnitude only.
- Flo Health raised over $200 million at a valuation above $1 billion in July 2024 [S2]; user and revenue figures
  reported for it conflict between sources (unverified), so do not quote them in a pitch without the primary source.
- Privacy is the category's biggest risk and the biggest opening. A US jury found Meta liable in August 2025 for
  collecting Flo users' data without consent, and Flo and Google settled for $8 million and $48 million [S3]. Flo had
  earlier settled with the US FTC (2021) [S3]. A UK launch that is privacy-first and in London is a real selling point.
- The clinical need is documented. The 2020 APPG on Endometriosis inquiry (10,000+ responses) found an average of
  8 years to diagnosis; 58% had visited their GP more than 10 times before diagnosis [S4]. An Endometriosis UK survey
  of 3,075 people (Sept to Oct 2025) reports 9 years 4 months, with longer for ethnically diverse communities; the two
  are from different methods, so do not present them as a trend [S4]. The government's renewed Women's Health Strategy
  was published on 15 April 2026 [S5]. NICE guideline NG73 on endometriosis is the diagnosis and management standard
  for clinicians [S5].

### Competitor table

Prices are from third-party aggregators or listings and may be stale: check each store page before quoting.

| Product | What it is | How it makes money | Regulatory / privacy note | Where Zeeba differs |
|---|---|---|---|---|
| Flo | Largest cycle and pregnancy tracker, AI features, perimenopause tools | Premium subscription (aggregator shows about $4.99/month; unverified) [S8] | Privacy settlements and verdict above [S3] | Zeeba is a case-building tool for the appointment, not a cycle predictor |
| Clue | Cycle tracker, science-led, Berlin | Clue Plus subscription; price set per region by the app store [S8] | Reported 10m monthly users (secondary source) | Zeeba focuses on pain evidence and the clinician report |
| Stardust | Cycle tracker with a privacy and astrology angle | Subscription (about $7.99/month on one aggregator; unverified) | No official figures found | Not in the same job |
| Bearable | Symptom and mood tracker for chronic conditions | Subscription (not researched in this pass; verify) | Not researched | Closest in "symptom to doctor" but generic; Zeeba is UK, pain-first, with the body map and evidence pack |
| Juno (Juno: Chronic Illness Support) | Chat-based symptom tracker for chronic illness that exports a PDF for doctors; lists endometriosis and PCOS among many conditions | Subscription (Pro yearly $99.99 on the App Store listing); company says 90,000+ patients (self-reported) [S9] | Claims Oxford research; no independent evaluation found | Nearest direct competitor on the "PDF for the doctor" job. Zeeba is narrower, UK, on-device-friendly, no chat |
| Endo-specific apps (Phendo, Flutter Health, Endo.Digital, Joii, "Endometriosis Tracker") | Endo symptom diaries; Joii's app is by a UK menstrual brand [S9] | Mostly free, grant-funded or brand-funded | Not researched in depth | Verify each one's current store status before the pitch; I did not confirm Phendo, Flutter Health or Endo.Digital details |
| PCOS apps | Various | Subscription | Not researched | Zeeba shows no PCOS score by design (MHRA reading) |
| Natural Cycles | Regulated contraception and fertility app (the "regulated contrast") | Subscription: NICE briefing gave £49.99/year with thermometer; the UK App Store listing shows £69.99/year and £9.99/month [S10] | Medical device (CE-marked class IIb per NICE; company says registered with MHRA) | Shows what regulation costs. Zeeba avoids that route by not predicting. Never let marketing drift toward fertility or contraception claims |

**Positioning line (owner-approved):** "Other apps track your cycle. Zeeba builds your case." Keep the word "health" in names and
descriptions (owner rule, 29 Nov). Launch audience stays endometriosis and PCOS, women first.

---

## 3. What to add before release

Effort: S = under 2 days, M = 3 to 7 days, L = 1 to 3 weeks. Tags: **Beta** = needed before TestFlight/Play internal testing;
**Launch** = needed before public release.

### Must

| # | Item | Why | Effort | Gate |
|---|---|---|---|---|
| 1 | **Upgrade Supabase to Pro (backups, no pause) and do one tested restore** | Free plan has no backups and pauses after 7 days idle; losing health records would end the product. Already planned in `CLAUDE.md` | S | Beta |
| 2 | **Fix Google sign-in**: create a separate iOS OAuth client, put the reversed client id in Info.plist, make `dart_defines.json` iOS id differ from the web id; create the Android client with the release SHA-1 | The iOS id currently equals the web id (wrong); `scripts/sync_google_signin_ios.sh` exists but the example file still shows the same value | S | Beta |
| 3 | **Real Android release signing** (upload keystore, `key.properties`, Play App Signing) | Release is currently signed with the debug key | S | Beta |
| 4 | **Device test of the Flutter build on a real iPhone and Android phone**, then run `integration_test/` on both; extend it past auth (record, offline outbox sync, report PDF, delete account) | The port has never been shipped; the owner's rule is to see it before it is pushed | M | Beta |
| 5 | **Crash and error reporting** (Sentry EU region or Crashlytics) configured with no health text, no user email, scrubbed breadcrumbs; add a line to the privacy page and DPIA | No visibility today; needed to run a beta. Needs consent wording check because it is a new processor | S to M | Beta |
| 6 | **Sign the DPIA, pay the ICO fee, sign processor agreements** (Supabase, Google Cloud, Resend), set `LEGAL_CONTROLLER`, `SUPPORT_EMAIL`, `RESEND_API_KEY`, `MAIL_FROM` | Special-category data under UK GDPR; DPIA is DRAFT; email verification stays off without Resend | M (owner time) | Launch (do for Beta if real users) |
| 7 | **Apple account ownership**: move the app to the owner's own Apple Developer organisation (or confirm the coworker's team is an organisation), accept Paid Apps agreement, bank and tax | Needed for 5.1.1 data-handling confidence, for IAP and for control of the listing; transfer is paused in `CLAUDE.md` | M (waiting time) | Launch |
| 8 | **Paid plan end to end**: choose tiers, add `purchases_flutter`, paywall screen, RevenueCat project (entitlement `plus`), ASC and Play products, webhook, restore purchases, deletion note ("cancel in Apple settings"), privacy page and DPIA update, `require_plus` on anything that costs money | Server is built; the app and store side are not. Apple requires IAP for digital subscriptions (verify the current text of guideline 3.1.1 before submitting) | L | Launch |
| 9 | **Store submission pack**: 6.9" screenshots from a real device, age rating, App Privacy labels, demo account with sample notes, review notes, Google Play Data safety form, Play Health apps declaration [S11], content rating | Extended Review after the 2.3 rejection means one polished submission | M | Launch |
| 10 | **Written intended-purpose statement and regulatory position** (one page): what the app does, what it never does, who it is for, with the MHRA guidance cited [S6][S7]; have a UK medical-device or digital-health regulatory adviser read it | The whole launch rests on "not a medical device"; MHRA says intended purpose is judged from the maker's claims, including marketing and store text. Keep a copy for Apple review notes | S to M (plus adviser time) | Launch |
| 11 | **Marketing and in-app copy audit against the intended purpose**: no "detect", "diagnose", "screen", "risk", "likely", no endometriosis or PCOS checklist that implies a result; claims about pain statistics carry a source (CLAUDE.md rule) | Claims make the purpose. Owner's wish to de-emphasise "will not diagnose" must be balanced by never implying it does | S | Launch |
| 12 | **Monitoring and a restore/rollback runbook**: uptime check on `/warmup`, Cloud Run alerts, minimum-instance decision (cost versus cold starts), Alembic migration rule (run before deploy), keep Render alive | A health app that times out at the appointment fails its one job | S | Beta |
| 13 | **Emergency and safety handling in the Flutter app**: confirm the urgent-phrase check and "seek urgent help" text from the RN app (`test_emergency.py`, `test_urgent_phrases.py`) is ported and covered by a Flutter test | A user may log severe symptoms; the safety net must exist in the shipped client | S | Beta |

### Should

| # | Item | Why | Effort |
|---|---|---|---|
| 14 | Clinician review of the report wording and the "Questions for your GP" text by a UK GP or gynaecologist; record sign-off | Credibility with doctors is the product; also supports DTAC clinical-safety evidence | M |
| 15 | Accessibility pass (Dynamic Type, VoiceOver and TalkBack labels, contrast, 44 pt targets) | Chronic-pain users; store review; NHS DTAC expects accessibility [S12] | M |
| 16 | Privacy-safe product measurement: server-side counts only (sign-ups, first entry, report exported), no third-party SDK, no health content; later opt-in analytics | Needed to judge the 30-day sale goal without breaking the privacy promise | S to M |
| 17 | Release automation: `flutter analyze` and `flutter test` in CI, build numbers, fastlane or Codemagic for TestFlight and Play internal | The repo has no CI for the Flutter app (only the keep-warm workflow) | M |
| 18 | Clear the 124 info lints; commit the 59 uncommitted working-tree entries in reviewable commits | Clean baseline for release | S |
| 19 | Support desk: a zeebahealth.com mailbox, canned replies, a distress-signposting reply (NHS 111, Samaritans), response time promise | The Gmail address in the sample config is not professional | S |
| 20 | Independent penetration test of the API and auth flows | Special-category data; also evidence for DTAC | M to L (paid) |
| 21 | Android dark mode and the dark/tinted iOS icons still showing older Wrens | Polish; not blocking | S to M |

### Not needed for launch (do not build now)

Personal predictions, PCOS or endometriosis scores, chat assistant, Friends, analytics SDKs, Health Connect/HealthKit sync.
Note: if HealthKit or Health Connect is added later, extra store declarations apply [S11] and Apple restricts using
health data for advertising or selling it [S13].

---

## 4. What to add after release

### First 30 days (1 Apr to 30 Apr 2027 if launch is mid-March)
- Daily watch on crashes, sign-up to first-entry rate, report exports, deletions, support tickets; weekly review.
- Ship two or three fast fixes through store updates (Flutter has no over-the-air update by default; plan for a Shorebird or store-only cadence and check cost).
- Collect 20 user interviews (patients and two or three GPs); ask which page of the report the doctor actually read.
- First paid conversions (owner goal: first sale within 30 days of launch). Run an intro offer only if the owner approves it (RULE 0 on free trials applied to the agents, not necessarily to the product: confirm).
- Monthly review of the privacy page against the code.

### Days 31 to 90
- Apply to ORCHA and prepare a DTAC pack (data protection, clinical safety, technical security, interoperability, usability and accessibility) [S12]; ORCHA is an assessor, not a regulator [S12]. Use the NICE Evidence Standards Framework tier for the app's function as a guide (this is a reading, not a ruling) [S12].
- Partner outreach: Endometriosis UK, PCOS charities, and women's health hubs [S5]; a clinician advisory group.
- Add the owner-promised later feature: free painting of pain on the body map.
- Blood and hormone results only after consent wording, privacy page, DPIA and `CONSENT_VERSION` are updated (CLAUDE.md).
- Android parity checks across low-end devices; web preview stays internal.
- Decide on a second platform: Google Play public release if the beta shows Android demand.

### Days 91 to 180
- Clinician-facing share link or "send to GP" flow (still her record, still no scoring).
- Employer or insurer channel only if privacy design allows it; never share individual records.
- Chat assistant only with Vertex AI London, written retention terms, a consent line and DPIA update (CLAUDE.md plan).
- Consider DCB0129 and DCB0160 clinical-safety work if an NHS organisation wants to deploy it [S12].
- Re-check the MHRA position: UK software-as-a-medical-device policy is under review (December 2025 call for evidence) [S6].
- Evidence study with a university partner (usability and doctor-satisfaction, not diagnostic accuracy).

---

## 5. Dated release plan (today, 1 Dec 2026, to Q1 2027)

Dates are proposals for the owner to confirm. They assume about one person plus Claude Code and owner decisions answered promptly.
Owner rule: show before pushing or submitting.

| Dates | Milestone | Exit criteria |
|---|---|---|
| 1 to 11 Dec 2026 | **Stabilise the Flutter port.** Commit the working tree in reviewable commits; fix the Google iOS client id; Android keystore; clear lints; extend integration tests; port or verify emergency handling | `flutter analyze` clean; all tests green; app runs on an iPhone and an Android phone |
| 1 to 15 Dec | **Owner decisions** (Section 7), start Apple org transfer, buy Supabase Pro, create RevenueCat project | Decisions logged in CLAUDE.md |
| 14 to 31 Dec | **Infra hardening.** Supabase Pro, restore test, uptime monitor, alerts, set Resend and the support mailbox, Sentry EU, privacy page and DPIA updates; keep-warm decision | Restore tested; email verification on; DPIA updated |
| 4 to 15 Jan 2027 | **Paywall build and sandbox purchase tests** (Flutter `purchases_flutter`, products in ASC and Play) | Sandbox purchase, restore and webhook verified; entitlement cannot be client-written |
| 4 to 15 Jan | **Regulatory pack**: intended-purpose statement, copy audit, adviser read; sign the DPIA; pay the ICO fee | Signed documents on file |
| 18 Jan | **Go/No-go 1: beta start.** Owner reviews the build on her own phone | Criteria in "Beta go/no-go" below |
| 18 Jan to 12 Feb | **TestFlight and Play internal/closed beta** with 20 to 50 invited people (patients from endometriosis and PCOS communities, plus 2 or 3 GPs). Weekly build. Feedback form | Crash-free sessions at least 99.5%; no data loss; no privacy or safety incident |
| 1 to 12 Feb | **Store assets**: screenshots, age rating, App Privacy, Play Data safety and Health apps declaration, demo account, review notes | Pack complete |
| 15 Feb | **Go/No-go 2: submit.** Single polished App Store submission; Play production release request | Criteria below |
| 15 Feb to 5 Mar | **Review window** (allow two review rounds; Extended Review applies). Fixes ship as new builds. Pre-launch waiting list and press kit prepared | Approved with manual release selected |
| 8 to 12 Mar | **Release candidate freeze**, final restore test, support rota, status page | Checklist signed |
| **15 Mar 2027** | **Go/No-go 3 and public UK launch** (phased: release to the waiting list first, then open) | Criteria below |
| 15 Mar to 30 Apr | First 30 days (Section 4) | |
| 31 Mar | Latest date still inside Q1; if blocked, slip to April rather than skip a gate | |

### Go/no-go criteria

**Beta (18 Jan):** builds install on iOS and Android; sign-up, consent, record, offline sync, report and delete account all
pass on real phones; Google, Apple and email sign-in work; Supabase on Pro with a restore tested; crash reporting live;
Resend email verification on; privacy page matches the code; no known data-loss bug.

**Submit (15 Feb):** beta feedback processed; no open critical or high bugs; DPIA signed and ICO fee paid; intended-purpose
statement and copy audit done; paywall passes sandbox tests; store assets and demo account ready; owner has seen every
screen and the store text.

**Public launch (15 Mar):** approvals in both stores (or iOS only if Play is held back); crash-free sessions at least 99.5%
over the final two beta weeks; support mailbox staffed; monitoring and alerts verified; rollback rehearsed; cost still
inside the owner's budget (billing alert).

### Rollback

- **App:** phased release in App Store Connect lets you pause; halt the Play staged rollout; keep the previous build ready; ship a fixed build (Flutter has no instant over-the-air fix unless a code-push service is added).
- **Server:** Cloud Run keeps revisions; roll traffic back to the previous revision with `gcloud run services update-traffic`. Alembic migrations must be backward compatible for one release so the old server still works against the new schema; run `alembic upgrade head` before deploy and never drop a column in the same release.
- **Data:** Supabase Pro daily backups; restore drill documented before launch; point-in-time recovery if the owner buys it.
- **Billing:** keep entitlement checks server-side; a feature flag turns the paywall off and grants Plus to existing subscribers.
- **Kill switch:** the server can return a minimum app version and a maintenance message; add before launch.

---

## 6. Risks and mitigations

| Risk | Likelihood / impact | Mitigation |
|---|---|---|
| App is judged a medical device (copy or features imply diagnosis, risk or likelihood) [S6][S7] | Medium / severe | No scores, no prediction, written intended purpose, copy audit, adviser sign-off; re-check on every feature |
| App Store rejection (guideline 1.4.1 medical apps, 2.3 accurate metadata, 5.1.1 data handling) [S13] | Medium / high (Extended Review) | One polished submission, clear review notes and demo account, data-handling answers consistent with the privacy page |
| Data loss from the free Supabase plan | Medium / severe | Pro plan and restore test (item 1) |
| Privacy incident or regulator complaint (special-category health data); the Flo cases show the cost [S3] | Low / severe | No third-party trackers, DPIA signed, minimal processors, deletion in app, breach runbook (72-hour ICO duty is in the DPIA) |
| Cold starts or the 60 s Firebase cut-off make the app feel broken | Medium / medium | Offline-first client, keep-warm, consider one minimum instance after launch once revenue exists |
| Flutter port regressions (never shipped) | Medium / high | Device tests, integration suite, beta |
| Google sign-in fails on iOS or Android | High today / medium | Item 2; test with release SHA-1 |
| No purchase flow means no revenue | High today / high | Item 8 on the critical path |
| Competitors (Juno does the same PDF job; Flo and Clue have scale) [S2][S9] | Medium / medium | Stay narrow: UK, pain, evidence pack, privacy, doctor credibility |
| Single owner and one Apple team that is not hers | Medium / high | Item 7, document every credential in `~/zeeba-backups/` |
| Cloud and tooling cost overrun | Low / medium | Budget alert at £1 exists; set higher alerts for launch month |
| User in distress logs severe symptoms and no one responds | Low / severe | Urgent-phrase handling, signposting text, support reply macros |
| Medical claims in marketing about pain statistics without source | Medium / medium | Cite sources (e.g. [S4]); legal read of ads |

---

## 7. Owner decisions needed

1. **Launch date and scope:** confirm 15 March 2027, iOS first with Android after, or both together.
2. **Pricing and tiers:** what is free (record, report) and what is Plus (for example unlimited history, extra report sections, export history)? Monthly, annual, any intro offer? Reminder: anything that costs money to serve must be server-gated.
3. **Apple account:** move the app to the owner's own organisation account (needs a D-U-N-S number for an organisation) or keep the coworker's team? Who signs the Paid Apps agreement and holds the bank details?
4. **Legal controller name and ICO fee:** sole trader, limited company or other? This sets who is named on the privacy page and who pays the fee.
5. **Sign the DPIA** after correcting it, and approve each processor (Supabase, Google Cloud, Resend, RevenueCat, crash reporter).
6. **Crash reporting:** accept a new processor (Sentry EU or Crashlytics) with scrubbed data, or beta with no monitoring (not recommended).
7. **Supabase Pro and Cloud Run minimum instance:** approve the monthly cost (current rule: stay at £0 until launch).
8. **Period tracker tool:** keep, defer, or remove for launch? (She has not seen or approved it. It adds regulatory surface with the cycle ring.)
9. **Support:** which mailbox, and who answers during launch month?
10. **Beta group:** who are the first 20 to 50 users and 2 or 3 GPs? Any charity partner?
11. **Free trial policy:** the "no free trials" rule was for the agent team; confirm whether the product may offer an intro offer.
12. **Copy rule on the disclaimer:** confirm how prominent the "not a medical device" line must be on store listing and in review notes, given the MHRA intended-purpose reading.
13. **Regulatory adviser budget** for the one-page position read and, later, ORCHA/DTAC.
14. **App Store category:** Health & Fitness primary, Medical secondary is recorded; consider whether "Medical" invites extra scrutiny and whether to use Health & Fitness only.

---

## 8. Sources

Verified through web search results in this session unless marked unverified. Some pages were seen only as search snippets.

- [S1] Femtech market estimates: Global Market Insights https://www.gminsights.com/industry-analysis/femtech-market ; Roots Analysis https://www.rootsanalysis.com/reports/femtech-market.html ; Fortune Business Insights https://www.fortunebusinessinsights.com/Femtech-market-107413 ; Women's health app segment https://www.rootsanalysis.com/reports/women-health-app-market.html
- [S2] Flo Series C and valuation: TechCrunch https://techcrunch.com/2024/07/30/fertility-tracking-app-flo-health-raises-200m-at-a-1b-valuation/ ; Flo overview https://en.wikipedia.org/wiki/Flo_(app) ; Clue (Sifted) https://sifted.eu/articles/clue-ceo-steps-down
- [S3] Flo and Meta: The Register https://www.theregister.com/2025/08/05/meta_flo_data/ ; TechCrunch https://techcrunch.com/2025/08/05/jury-rules-meta-violated-california-privacy-laws-by-collecting-menstrual-health-data-from-flo ; Malwarebytes (Google and Flo settlements) https://www.malwarebytes.com/blog/news/2025/09/google-and-flo-to-pay-56-million-after-misusing-users-health-data
- [S4] Endometriosis APPG report (Oct 2020) https://endometriosis-uk.org/sites/endometriosis-uk.org/files/files/Endometriosis%20APPG%20Report%20Oct%202020.pdf ; Endometriosis UK, The State of Endometriosis Care (2026) https://www.endometriosis-uk.org/sites/default/files/2026-02/Endometriosis%20-%20The%20State%20of%20Endometriosis%20Care%20Report.pdf
- [S5] Women's Health Strategy for England (2022) https://www.gov.uk/government/publications/womens-health-strategy-for-england/womens-health-strategy-for-england ; renewed strategy news (April 2026) https://www.gov.uk/government/news/womens-voices-to-be-at-the-heart-of-renewed-health-strategy . NICE NG73 (endometriosis: diagnosis and management) https://www.nice.org.uk/guidance/ng73 (not fetched in this session; RCOG material also not confirmed: add before external use).
- [S6] MHRA, Software and artificial intelligence (AI) as a medical device https://www.gov.uk/government/publications/software-and-artificial-intelligence-ai-as-a-medical-device ; Crafting an intended purpose https://www.gov.uk/government/publications/crafting-an-intended-purpose-in-the-context-of-software-as-a-medical-device-samd ; Medical device stand-alone software including apps https://www.gov.uk/government/publications/medical-devices-software-applications-apps
- [S7] MHRA symptom-checker appendix (indicative diagnosis, class I vs IIa) https://assets.publishing.service.gov.uk/government/uploads/system/uploads/attachment_data/file/1103566/Appendix_1_-_symptom_checkers.pdf . Note: the "personal risk score is a device" point in CLAUDE.md is the owner's reading; confirm with an adviser.
- [S8] Clue Plus pricing https://support.helloclue.com/hc/en-us/articles/115005215266-How-much-does-Clue-Plus-cost ; Flo Premium https://flo.health/flo-premium ; aggregator prices (unverified) https://floriva.pages.dev/compare/pricing/clue-app-pricing
- [S9] Juno: Chronic Illness Support https://apps.apple.com/us/app/juno-chronic-illness-support/id6749455368 ; Y Combinator launch https://www.ycombinator.com/launches/QT7-juno-ai-health-assistant-for-chronic-illness ; Joii endometriosis app https://digitalhealth.london/menstrual-health-brand-joii-launches-app-to-support-endometriosis . Not verified: Phendo, Flutter Health, Endo.Digital, Bearable pricing, Stardust figures.
- [S10] NICE MIB244 Natural Cycles https://www.nice.org.uk/advice/mib244/chapter/Summary ; UK App Store listing https://apps.apple.com/gb/app/id765535549 ; company UK page https://www.naturalcycles.com/uk
- [S11] Google Play Health apps declaration https://support.google.com/googleplay/android-developer/answer/13996367 ; Health apps policy https://support.google.com/googleplay/android-developer/answer/13996823 ; Health Connect publishing https://developer.android.com/health-and-fitness/health-connect/publish
- [S12] NHS England DTAC https://transform.england.nhs.uk/key-tools-and-info/digital-technology-assessment-criteria-dtac ; NICE Evidence Standards Framework https://www.nice.org.uk/corporate/ecd7/chapter/how-to-meet-the-standards ; ORCHA on DTAC https://www.orchahealth.com/resources/assessment-frameworks/dtac . DCB0129 (manufacturers) and DCB0160 (deploying organisations): described from knowledge, not confirmed in this session; check NHS England's pages.
- [S13] Apple App Review Guidelines https://developer.apple.com/app-store/review/guidelines/ ; Apple HealthKit page https://developer.apple.com/healthkit/ . Guideline numbers 1.4.1, 5.1.1, 5.1.3 and 3.1.1 should be re-read in full before submission (search returned only secondary text).

### Repo evidence used
`CLAUDE.md`, `README.md`, `MVP.md`, `design/HANDOVER.md`, `store/APP_STORE.md`, `docs/FLUTTER_PORTING.md`, `docs/compliance/DPIA.md`,
`backend/app/routers/legal.py`, `backend/tests/`, `dart_defines.json.example`, `android/app/build.gradle.kts`, `ios/Runner/` (Info.plist, entitlements, PrivacyInfo.xcprivacy), `pubspec.yaml`,
`flutter analyze` run on 1 Dec 2026 (0 errors, 0 warnings, 124 infos). `docs/TECH-HANDOVER.md` does not exist in this repo; `docs/FLUTTER_PORTING.md` was used instead. WORKLOG.md was skimmed (latest entries, billing and London move).
