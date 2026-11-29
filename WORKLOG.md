# MVP Work Log

Running log for the `mvp-symptom-capture` branch: what changed, what broke,
what was decided and why. Newest entries at the top.

## 2026-11-26 — Period tracker tool (uncommitted on `design/chatgpt-neutral`; owner has not seen it yet)

Owner: the last thing before testing is a period tracker "like Flo and Clue", but a tool inside the app, not a
major part, because many women don't menstruate (perimenopause, menopause, hysterectomy, never had periods).
- **One record, not two.** The tool reads and writes the same `period_day` records as "Add bleeding", so the
  Evidence calendar, the report and the PDF pick everything up with no change. No server, consent or privacy
  page change: period days are already in consent point 1.
- **Screen** `components/zeeba/period/PeriodTracker.tsx`, route `/(tabs)/timeline/period-tracker`. Top card: her
  logged facts ("Period, day 3" / "N days since your last period started") and one tap for today. Calendar: tap
  days to mark or unmark, then Save (the "edit period dates" pattern in Flo and Clue). "What your record shows":
  periods logged, shortest to longest length, shortest to longest start-to-start gap (ranges, never averages).
  "Your periods": each run with length, flow words, her highest pain number on those days, days since the one
  before; opens the existing period run screen.
- **Arithmetic** `components/zeeba/period/periods.ts` (`loggedPeriods`, `planPeriodEdit`). A day added by tapping
  is "started" when it opens a run and "still going" otherwise; nothing is ever marked "ended" for her; flow and
  notes on existing days are kept; a spotting-only run is not a period.
- **On or off** `lib/periodTool.ts`: kept on the phone only (like `lib/focus.ts`), cleared on sign-out and account
  deletion. Never asked = on only if she has period days. Off hides the tracker button and the two period fields
  in My details; "Bleeding" on Today stays for everyone (bleeding after menopause must still be recordable).
- **Ways in:** Profile → Tools → Period tracker (shows On/Off), and Evidence → Calendar → "Period tracker" (only
  when on). Nothing added to Today.
- **Sign-up question changed:** "When did your last period start?" is now "Do you have periods?" (Yes /
  Sometimes / No). The date is asked only after Yes or Sometimes and stays optional. The app never asks why.
- **Cycle ring (owner asked the same day).** First built as a textbook hormone-curve chart from the owner's
  reference picture; owner: "I don't like it. Can you replace it with a cyclic ring?" Replaced by `CycleRing.tsx`
  in the tracker, under the top card, only when she has a logged period: a ring of 28 days in four phase arcs
  (Period 1–5 in clay, Follicular 6–12, Ovulation 13–15, Luteal 16–28; today's phase dark), a marker on her day,
  "Day N" and the phase name in the middle. Wording is "in a textbook 28-day cycle, day N falls in…"; past day
  28 no marker. One caption: textbook pattern, cycles differ, not for planning or avoiding pregnancy. Checked in
  the web preview only. Whether App Store 2.3 / the 4 Nov fixed purpose is comfortable with phases is the
  owner's call.
- **Fix (owner saw it in Expo Go):** "The action 'RESET' with payload {index 0, routes index} was not handled by
  any navigator." The Evidence stack's "back to the list when the tab loses focus" reset, and the tab bar's
  matching one, sent a partial state, which this router version refuses, so a detail opened from another tab
  stayed in the stack. The period tracker opened from Profile made it show. Both now use `stackToRoot`
  (`components/zeeba/timeline/navigation.ts`): POP_TO_TOP, then REPLACE with `index` when the root is not the
  list. Checked in the web preview: no error, Evidence opens on its list. Not re-checked on the phone yet.
- **Left out on purpose:** next-period date, fertile window, ovulation, "regular / irregular". The 4 Nov fixed
  purpose says never a cycle or fertility predictor, and a prediction is a medical-device question. Owner to decide.
- **Checked:** `tsc` clean; arithmetic cases run by hand; web design preview (mark, unmark, save, off state,
  Profile row, Evidence button, sign-up question). **Not checked:** on a phone in Expo Go; offline saving.
- **Open:** the privacy page does not mention the on-phone on/off choice (nor the focus areas); one line may be
  wanted. `MonthCalendar` gained an optional `dayHint`; `OnboardingScreen` gained `onBack`.

## 2026-11-24 — Move to London: database, server and API domain all moved (DONE the same evening)

**Later that evening (privacy wording, owner-approved "deploy"):** removed "and it never tells you what condition you
might have" from the privacy page (owner may want likelihood scores later; that is still a medical-device feature).
Live as Cloud Run revision `zeebahealth-api-00005-zkt`. Terms page "It is not a medical service" line unchanged.
Gotcha: Firebase's LCY edge kept a cached "Site Not Found" 404 for `/health` for over an hour after the domain
switch. Fix: create a new Hosting version with the same config, finalize, release (re-releasing the active version
is refused). Expect a few seconds of 500s through the domain right after a Cloud Run deploy.
Owner: "we need everything in London, England", free now, and no moves at launch. Nothing committed.
**End state:** `api.zeebahealth.com` → Firebase Hosting → Cloud Run `zeebahealth-api` (`europe-west2`) → Supabase
`zeebahealth-london` (`eu-west-2`). CNAME switched at Vercel about 19:48; Firebase answered "Site Not Found" for
about 10 minutes before it attached the domain (live migration is not offered for CNAME records), and one edge
kept a cached 404 for `/health` a few minutes longer. Final test through the domain passed (register 201, 403
before consent, consent, record, login, read 0.09 s with `no-store`, 401 without a session, delete 204, 401 after).
Privacy page (owner approved the wording) is live: Google Cloud and Supabase "in the United Kingdom, London",
effective 24 November 2026. Wake after 22 idle minutes measured 0.35 s (not confirmed that the instance had fully
stopped). **Render must stay up:** shipped Basket Buddy builds call `atossa-backend.onrender.com` directly.
The lines below are the day's log in order.
- **Database moved.** New Supabase project `zeebahealth-london` (`dalkcfpyzsexyemcovhe`, `eu-west-2`). The Ireland
  project `xdczqwbetzpmneazszcu` is PAUSED, not deleted (free plan allows two active projects; the other is
  Basket Buddy's). Backup taken with `pg_dump` (public schema) and restored with `pg_restore`; all 17 tables match
  the Ireland row counts. Four expected restore errors (schema exists, platform default privileges).
- **Gotcha:** a new Supabase project grants `anon` and `authenticated` full rights on every restored table. Revoked
  by hand on all tables except `research_responses`, to match Ireland. Checked through the public API: `users`,
  `health_records`, `waitlist` answer 42501. Do this again after any future restore.
- **Website** (`~/projects/zeebahealth-site/index.html`, lines 823–824) repointed to the London project and its
  publishable key, deployed with `vercel deploy --prod`. `join_waitlist_v2` answers from London.
- **Local:** `backend/.env` `DATABASE_URL` now points at London (session pooler `aws-0-eu-west-2`). Backups, the
  password and the full address are in `~/zeeba-backups/` (outside the repo; never commit).
- **Render now reads London** (owner pasted the new `DATABASE_URL`, evening). First attempt failed the build:
  `alembic/env.py` passes the address to a config parser that chokes on `%`, and the first password had special
  characters (percent-encoded). Fixed locally in `env.py` (uncommitted, not on Render); worked around by resetting
  the database password to letters and digits only. Live test with a throwaway account passed: register 201,
  record without consent 403, consent 200, record 201, login 200, list 1, delete 204, login after delete 401; no
  test rows left (5 users, 11 records).
- **Ireland project deleted** (owner asked, evening) through the Supabase dashboard, after the London test passed.
  Only `zeebahealth-london` remains. The backup stays in `~/zeeba-backups/`.
- **Google Cloud:** the owner's account gets no free trial (an old closed "Paid account" billing account,
  `011C47-BBF839-30F6B4`, reopened by the owner). New project `zeebahealth` (number 1018190665932) linked to it;
  budget alert "Zeeba Health 1 GBP alert" at 50% and 100% of £1. Test deploy of the server:
  `gcloud run deploy zeebahealth-api --source backend --region europe-west2 --allow-unauthenticated
  --min-instances=0 --max-instances=1 --memory=512Mi --cpu=1 --env-vars-file <private yaml>` →
  https://zeebahealth-api-1018190665932.europe-west2.run.app . It uses LOCAL `backend/.env` values, not Render's
  (SECRET_KEY and the Basket Buddy keys may differ): NOT the cutover. Warm `/warmup` 0.20–0.29 s there against
  0.8–1.6 s on Render. True cold wake not measured yet. Render has 8 environment variables to carry over.
- **Cloud Run now carries Render's real settings** (owner exported the 8 variables; saved privately, never shown;
  `PYTHON_VERSION` dropped). Same `SECRET_KEY`, so sessions work on both servers. Full test on the London server
  passed (register, 403 before consent, consent, record, cross-server sessions, export, delete, Basket Buddy routes
  answer 401 on both, `/docs` 404).
- **Firebase Hosting** added to project `zeebahealth` (owner agreed to its terms). Site `zeebahealth.web.app`,
  one rewrite `**` → Cloud Run `zeebahealth-api` in `europe-west2`, published through the Hosting REST API with a
  `gcloud` token (no firebase CLI). Replies are `no-store`, cache MISS, served from London edges, ~0.11 s warm.
  In zsh write `${P}:addFirebase`: `$P:a…` is read as a path modifier.
- **Visitor address / rate limits:** through Firebase the forwarded list is `client, google-proxy`, so the default
  `TRUSTED_PROXY_HOPS=2` is right and Firebase drops any value the client sends. Direct hits on the `run.app`
  address arrive as `client-supplied, client`, so someone using that address could dodge the per-address limit
  (the per-email lockout still applies). Not fixed; a load balancer or a shared header secret would close it.
- **Domain:** `api.zeebahealth.com` registered as a Firebase custom domain. TXT `_acme-challenge.api` added at
  Vercel so the certificate is issued BEFORE traffic moves. Still to do once the certificate is active: replace
  the `api` CNAME (`atossa-backend.onrender.com` → `zeebahealth.web.app`, record `rec_f3be006ac3cdae5ee77cad11`).
- **Privacy page and DPIA drafted locally, not deployed:** Google Cloud and Supabase both "in the United Kingdom,
  London"; effective date 24 November 2026. Owner to approve the wording first.
- **Server is still on Render (Oregon) for real traffic, a bridge only.** Chosen target (owner delegated the choice): Google Cloud Run
  `europe-west2`, Firebase Hosting in front for `api.zeebahealth.com` (Cloud Run cannot map a custom domain in
  London), Vertex AI London for chat later. `backend/Dockerfile` + `.dockerignore` written, not built. Deploy with
  `--max-instances=1` (rate limits live in one process). `gcloud` is at
  `/opt/homebrew/share/google-cloud-sdk/bin/gcloud`, not signed in; billing account not created yet.
- **This Wi-Fi blocks the Postgres protocol** as well as `api.zeebahealth.com`; `pg_dump`/`psql` only worked on
  mobile data. On mobile data `api.zeebahealth.com` answered 200 (32 s wake).
- **Still to do:** server move; privacy page and DPIA (they name Ireland and the United States; change with the
  move, show the owner first); delete the Ireland project after the owner confirms; before chat goes live, get
  Google's abuse-logging retention and opt-out in writing, switch caching off, London endpoint only.
- Keep-warm: GitHub runs the 10-minute job only every 5–9 hours; not fixed (Cloud Run replaces it).

## 2026-11-23 — ChatGPT-style look, knitted Wren, pain body map, photo, new app icon
Branch `design/chatgpt-neutral` (from `feature/what-next` `6ca38f4`), committed and pushed. Owner approved each part.
- **Look:** light palette swapped for ChatGPT's (opened chatgpt.com in the browser as the reference): white canvas,
  ink `#0D0D0D`, grey fills `#F4F4F4`, hairline card borders, black main button. Data colours unchanged. The Evidence
  bar chart now draws in ink because it used the accent; owner has not commented on it.
- **Images:** Higgsfield account is on the free plan with 0 credits and the owner does not want to pay yet, so all
  images were generated in the owner's ChatGPT (chat "Generate Wren Render") and downloaded from there. Kept:
  knitted Wren, waiting-room photo, body map, minimal Wren mark (unused), icon option E medical. Originals in
  `design/gpt-images-2026-11-23/`.
- **Wren:** `Wren.tsx` is now an image with the same props (breathing, sway, hop). Moods no longer change the face.
- **Body map:** the ChatGPT picture was split into its 49 regions by following its own white lines (scipy connected
  components), giving one cut-out per region and a 112x140 tap grid; ChatGPT's example pink area was returned to
  grey. Browser clicks use offsetX/Y, native uses locationX/Y: the native path is NOT yet tested on a phone.
  New notes can no longer say lower tummy left / centre / right (the picture has one lower tummy area); owner was
  told and has not asked for the chips back.
- **Photo:** top of For my doctor and the last intro page.
- **Icon:** tried knitted Wren on peach, then full-frame; owner wanted "another face of Wren", chose ChatGPT option E
  (wink + chart) then asked for a medical report in place of the "financial" chart. Final: `402023e`. At home-screen
  size the report's ticks merge into a pattern; owner saw the preview and accepted it.
- **Privacy page:** body-picture line and date 23 Nov, live on Render (`be40d95`); DPIA draft updated.
- **Builds:** EAS iOS build 3 (`1b1884f2`, commit `fc5a1f9`) finished, not submitted. No new build until the owner
  sends more feedback from Expo Go. Owner found Expo Go slow: two Metro servers were running (mine was stopped).
- **Verified:** `tsc` clean, iOS bundle export OK, Today / Evidence / Doctor / the Where editor in the web preview.
  Not verified: any real phone, onboarding and intro screens, Android icon, removing a marked body part.

## 2026-11-20 — Full check, market research, "Before and after your appointment", simpler For my doctor
Branch `feature/what-next` (from `feature/evidence-pack` `3b0827c`), uncommitted.
- **Full check:** `tsc` clean, iOS bundle OK, 206 backend tests, AI eval 64/65 fields with 0 wrong fills, live DB at
  head `e6a8c0d2f4b3`, RLS on every table, no secrets in the repo. `*.zeebahealth.com` "down" = the University of
  Wolverhampton network filter again (checked OK from 7 countries); use mobile data or zeebahealth.vercel.app.
- **Security:** Mixpanel removed (`lib/analytics.ts` is now a no-op `track()`); `npm audit fix` cleared the critical
  (shell-quote) and high (node-forge) issues; 3 moderate remain inside Expo's own build tools (the only "fix" is a
  downgrade to Expo 52).
- **Market research** (agent): `research_notes/market-need-score-2026-11-20.md`, 59/100. A GP PDF is no longer rare
  (Verity Cycle, Flo, Clue …); the edge is the appointments log + treatments tried; the missing piece is "what next".
- **Owner decisions:** launch January 2027 with the full app and the price wall; free/paid split, PDF title and the
  Jan design (current look vs Apple-native) still open. Old unconsented data: delete before launch, not now
  (4 accounts, IDs in memory). Family/guardian sign-up: explained the legal routes; not decided.
- **Built:** `lib/learn/pages.ts` (fixed reading pages + 10 common GP questions, same for everyone, never chosen by
  her data), `app/(tabs)/doctor/learn/[page].tsx` (Endometriosis / PMOS (PCOS) / Referrals, second opinions and your
  options), `app/(tabs)/doctor/questions.tsx` (tick to add to her report questions, max 8). For my doctor: options
  fold into "Report for … Change"; glance tiles no longer repeated (they are in the paper preview); "Choose from
  common questions" under her questions; "Before and after your appointment" section. Every saved appointment links
  to the options page. Test `scripts/ai-eval/learn-pages.test.mjs` (43/43 app tests). Screens checked at 390×844.
- **Before launch:** NICE NG73 points come from the 13 Nov research (nice.org.uk blocked automated reading): check them
  at source in a browser; a clinician should read the three pages once. The NHS second-opinion page 404'd, so the
  page only says "ask for a different GP".

## 2026-11-18 (evening) — Desktop web copy for sharing: https://zeebahealth-preview.vercel.app
The owner asked for a desktop version to share with a friend. Built from `feature/evidence-pack` (`3b0827c`) with
`EXPO_PUBLIC_DESIGN_PREVIEW=1 npx expo export --platform web --dev` (preview mode needs a dev bundle): Sam's sample
data, no login, no network. Deployed as a separate Vercel project `zeebahealth-preview` (the website is untouched),
with an SPA rewrite in `vercel.json`. Gotcha: Vercel never uploads folders named `node_modules`, so the fonts under
`assets/node_modules/` 404'd and the app stayed blank waiting for fonts; fixed by renaming to `assets/nm/` and
rewriting the 15 paths in the bundle. Checked live: Today and For my doctor render. To refresh after app changes,
repeat the export, the rename and `vercel deploy --prod` from the output folder. No app code changed.
Same evening, for the friend to comment on: https://claude.ai/artifact/3LtgodBRe84RHPHZbSuSHv (12 real phone screenshots
taken from the web copy through the Chrome DevTools protocol at 390×844, light mode; claude.ai comments, click any spot).
Private until the owner shares it from the page's Share menu.
Made the standard friends' sharing page (owner: keep the same page): source, screenshots, `shoot.mjs` and `refresh.sh`
in `design/friend-review/` (README there has the steps). Comment mode now ends after sending, on Esc or with "Done
commenting" (customAnchors).

## 2026-11-18 (later) — Evidence pack built: treatments, appointments and what pain stopped on page 1 of the report

Owner: "Settle and commit the previous uncommitted work, and then do what you need to do ... Do what you just
recommended." Recommendation was: build the PDF page first (independent of the undecided app UI), with the consent,
privacy page and DPIA changes in the same change; leave the "Your case" Evidence screens until the app design is
settled; tagline on website and pitch now, App Store text at submission.

- **Settled:** all pending work on `design/wren-guide` committed as `7c391c5` (secret scan clean, type check
  clean). `design/uiux-2026-11-13/` and `design/doctor-dashboard-2026-11-13/` left untracked on purpose (stock
  photos and other apps' screenshots; public repo). New work is on branch **`feature/evidence-pack`**.
- **Data (no new record kind, no migration):** `MedicineData.category` (TREATMENT_CATEGORIES), shown everywhere as
  "Treatments tried"; `AppointmentData.seenBy`, `said`, `outcomes[]` (SEEN_BY_OPTIONS, OUTCOME_OPTIONS);
  IMPACT_OPTIONS now Missed work or study · Left work or study early · Cancelled plans · Broken sleep · Exercise ·
  Sex · Nothing today. Older values (`Work or study`, `Sleep`, `Plans with people`, LEGACY_IMPACTS) still show
  and count under their own words, never relabelled as missed. All in `lib/records/fields.ts`, `types/records.ts`.
- **Forms:** `RecordDetail.tsx` treatment form gets "What kind" chips and the missing "Side effects" field;
  appointment form gets "Who you saw" chips, optional "Name or place" ("You don't need to name anyone"), "What I
  said", "What they said", "What happened next" chips. Check-in question now "Did it stop you doing anything
  today?"; the editor label is "What it affected" everywhere.
- **Voice/typed pre-fill (`infer.ts`):** work only fills a day she missed ("off work", "called in sick", "took
  time off") or left early; "couldn't concentrate at work" fills nothing and the question asks her. Sleep → Broken
  sleep, plans → Cancelled plans. Eval (all v-sets, compared by area in `run.mjs`): 96 correct / 2 wrong of 107
  (before: 102 / 3); the 6 fewer are "struggled at work" notes that are not missed days.
- **Report (`lib/records/summary.ts`):** sections now start with Treatments tried and Appointments (both GP and
  gynae orders); four new glance tiles (days off work or study, left early, plans cancelled, nights of broken
  sleep) replace "Got in the way" when present; appointments table = date · seen by · what happened next, a title
  "Appointments · 6 since March 2024" and a line counting her own ticks (most first, ties in form order, never a
  zero, never "dismissed"); PDF page break after the pack; full words ("What I said / What they said", "What I
  noticed") in a later "In my words: appointments and treatments" block. Title becomes "Evidence pack — name"
  when there is a pack. Switching a section off removes it from page 1 too. On-screen DocumentView and
  ReportDashboard show the same facts. Sample PDF rendered with headless Chrome: page 1 holds agenda, tiles,
  treatments and appointments.
- **Tests:** `scripts/ai-eval/*.test.mjs` had been failing to load since `summary.ts` imports `constants/zeebaUI`
  (react-native). Added a test-only stub (`scripts/ai-eval/rn-stub.mjs`, wired in `ts-resolve-hooks.mjs`). New
  `evidence-pack.test.mjs` (6 tests). 40/40 app tests, 206 backend tests, `tsc` clean.
- **Consent etc.:** consent point 1 now "symptoms and pain, period days, treatments you have tried, appointments
  and what was said at them, how it affects your work, plans and sleep, health history, notes";
  `CONSENT_VERSION` `2026-11` → `2026-12` (everyone is asked again). Privacy page (`legal.py`, effective date 18 Nov)
  lists the new data and clinician names. **Deployed 18 Nov** at the owner's request: branch
  `server/privacy-2026-11-18` (`0edccd6`, only `legal.py`, on top of live `34bad30`) pushed to `mvp-symptom-capture`;
  https://api.zeebahealth.com/privacy served it about 75 s later (effective date 18 November 2026). DPIA §3 row updated, §5 risks 12–14
  (time off work seen by an employer, clinicians named in notes, counts read as a verdict). Delete-account text
  says treatments.
- **Website (`~/projects/zeebahealth-site`, not git):** title "Zeeba Health · Builds your case", og:title and the
  hero lead start "Other apps track your cycle. Zeeba builds your case." Deployed the same day at the owner's
  request (`vercel deploy --prod`, deployment `dpl_5J4nL6aZw2jeXo4SawGDSx2x3Z38`), alias zeebahealth.vercel.app moved
  to it; both addresses checked live. Backup of the old page in this session's scratchpad only.
- **Not done (as recommended):** "Your case" group on the Evidence tab; App Store text (at submission); show page 1
  to 2–3 GPs; voice, clinician co-design, wearables.

## 2026-11-18 — "Builds your case": evidence pack plan for treatments, appointments and life impact (plan and mock-up only; nothing built)

Owner's brief: read `docs/feature-brief-evidence-pack-2026-11-18.md`; check what the app already has for its six
features; plan features 1–3 (treatments tried, appointment history, impact on life) with the consent, privacy page,
DPIA and `CONSENT_VERSION` changes; suggest where "Other apps track your cycle. Zeeba builds your case." can go.
No app or server code changed, nothing stashed or committed; the existing uncommitted work is untouched apart from
this entry.

- **What exists (read from the code):** 1 Treatments = partly: the `medicine` record (name, dose, dates with
  "around", `helped` Helped/A little/No/Not sure, `sideEffects`) in `types/records.ts`, Profile → Records, and the
  PDF section "What I've tried" (`lib/records/summary.ts` ~772); there's no way to record a treatment that isn't a medicine (physio,
  diet, heat). 2 Appointments = partly: `AppointmentData` (who, why, told, tests, next, notes) +
  `AddAppointmentSheet` (`components/zeeba/capture/AppointmentCard.tsx`) + PDF "Appointments"; "who" is free text,
  and there is no "what I said" field or "what happened next" choice, so nothing can be counted. 3 Impact = partly: `impacts` chips on each
  note (`lib/records/fields.ts:21`: Work or study, Sleep, Exercise, Plans with people, Sex) + PDF "What it got in
  the way of" + glance tile; "got in the way" is not "missed". 4 Voice = partly (on-device Apple speech,
  `lib/transcription.ts`, parsing in `components/zeeba/capture/infer.ts`; not verified on a device). 5 Clinician-designed
  report = missing. 6 Wearables / research data = missing in the app (the website has `research_responses`).
- **Plan (not approved):** no new record kinds and no migration. Extend `medicine` (add `category`, show as
  "Treatments tried"), extend `appointment` (add `seenBy` choice, `said`, `outcomes[]`), and change the note's
  impact chips to "Missed work or uni / Left work or uni early / Cancelled plans / Broken sleep last night /
  Couldn't exercise / Sex / Nothing today" (old values still read). New "Your case" group at the top of Evidence;
  page 1 of the PDF becomes the evidence pack: glance + impact counts, treatments table, appointments table with
  counts of her own "what happened next" choices, her agenda. Wren is not on any of it. No score or flag.
- **Before shipping:** consent sentence names treatments, appointments and what was said, work/plans/sleep →
  bump `CONSENT_VERSION` `2026-11` → `2026-12`; privacy page (`backend/app/routers/legal.py` ~72) and DPIA §3/§5
  (work-absence data, clinicians named in her notes, the PDF shared beyond a doctor).
- **Mock-up:** https://claude.ai/artifact/XNGftxaXWVfCkeHt9GbuJx (Evidence "Your case", Add a treatment, Add an
  appointment, check-in impact question, A4 page 1). Sample data. Waiting for the owner's reaction.

## 2026-11-13 (evening) — Two-hour UI/UX sprint for endometriosis and PCOS (research, 12 directions, a flagship; nothing built into the app)

Owner's brief (20:39, then away for two hours, "don't ask me any questions"): audience is women with PCOS and
endometriosis, women only, "McDonald's for women"; research first, nothing from memory; UK law on patient data and
on a possible "PCOS likelihood score"; many design varieties built on what the best apps really do; a tester agent;
10/10 UX. Everything is in `design/uiux-2026-11-13/` (untracked). No app code, server code, deploy or commit.

- **Research** (agents; every claim carries a URL they opened; unverified items are marked):
  `research/01-clinical.md` (NICE NG73, the 2023 PCOS guideline, NHS; question bank §10.2, body zones §10.3, GP
  heading order §10.4), `02-legal-uk.md` (MHRA medical-device line, UK GDPR, consent wording §9.3, photos),
  `03-competitors-west.md` (46 apps, 5,334 reviews) and `04-competitors-asia-world.md` (49 apps: China, Japan,
  Korea, India) with real App Store screenshots in `refs/` (git-ignored), `05-ux-evidence.md` (62 sources, a
  100-point scorecard, 30 rules), `06-lead-browser-notes.md` (live UK charts: Flo no. 2 in Health & Fitness).
- **Findings that change the product:** a personal PCOS/endometriosis score is a medical device under MHRA guidance
  (likely Class IIa; offence if unregistered; disclaimers do not help): replaced by "Record strength" (parts of her
  record filled), a fixed reading page, the same GP questions for everyone, and counts of her own entries. The NHS
  now titles PCOS "PMOS". NICE NG73 1.3.3 says a symptom diary "can aid discussions". Nearest UK endometriosis apps
  have 16–31 ratings; Balance (menopause, GP report) is the UK proof of the model. No competitor has a pelvis-level
  pain map. A Tokyo university hospital endometriosis clinic asks patients to bring a one-page month grid, which
  became the model for the printed report.
- **Spec:** `00-PRODUCT-SPEC.md` (who it is for, the three tabs, first-run questions, rules, sample data, later
  corrections from the clinical and legal passes).
- **Designs** (`mockups/`, self-contained HTML, each direction 7 phones on the app's own sample record, each
  modelled on named real apps whose screenshots the designer opened; renders in `mockups/shots/`): 01 Apple Health
  native · 02 Records you can trust · 03 Report first · 04 Already familiar (Flo) · 05 Real women, bold type · 06
  Friendly data · 07 Wren guides you · 08 Gentle and tidy (Japan) · 09 Warm companion (China/Korea/India) · 10 Calm
  and premium · 11 Soft and reassuring · 12 The body tells it. Then **13 Zeeba flagship** (house look, 18 phones
  incl. consent, saved moment, bad-day entry, return after a gap, error, help and privacy, reading pages, largest
  text, dark sample, plain-pad alternative) and its companions: 13b five colourways, 13c first run (12 phones),
  13d daily check-in incl. the endometriosis and PCOS sets (12), 13e doctor report incl. three printed A4 pages,
  13f Evidence tab (12), 13g App Store frames, 13t the whole flagship in deep teal with serif headings, 13p tappable
  single-phone prototype (tried in the owner's Chrome on the published page: first run, save and back link work). Shared body figure:
  `mockups/shared/body-figure-v2.svg.html` (our own drawing; no usable public-domain outline was found).
- **Reviewers** (their reports are in `mockups/`): `TEST-REPORT.md` (measured by script: text sizes, targets,
  contrast, wording; flagship 92.5 → 98/100, the only one above 95; the twelve finished 89–92; none with a red-line
  fail), `BENCHMARK.md` (against the real apps: flagship 9/10, 03 Report first 9, others 7.5–8.5; check-in 9,
  printed report 9, store frames 7.5), `LEGAL-CHECK.md` (no score, match or judging of results anywhere; wording
  fixes applied; a solicitor must still confirm the device line, consent, 18+, photos), `CLINICAL-CHECK.md` (ten
  must-fix wording items found in the flagship sheets; seven fixed outright, three partly: the full NHS "when to call
  999 / use 111" screens are not drawn, the help link is not on every question screen, and the sample record still
  says "pain relievers" and "birth control pills").
  A 98 means no known rule is broken in a mock-up, not that women will love it; the tester's first three things to
  try with real users are the arc against the plain pad, the doctor page with GPs, and Wren on the saved moment.
- **Gallery for the owner:** https://claude.ai/artifact/Qj4f5HLNwqUzcvgVvdgEP9 (private). Rebuild with
  `python3 fill_gallery.py && python3 build_gallery.py` in `design/uiux-2026-11-13/`.
- **Also done:** 50 free Pexels photographs as stand-ins (`photos/`, catalogue with licences; recognisable faces
  cannot ship near condition names); six Wren poses on a transparent ground generated from
  `design/logo/generate-wren.mjs` into `assets/` (the smooth redrawn Wren the owner has not yet approved in-app);
  `.gitignore` now excludes `refs/`, `gallery/` and `mockups/shots/` there; `CLAUDE.md` has a short note.
- **Not done / open:** nothing is built into the app; no real users or clinicians have seen any of it; the reading
  pages, check-in questions and help numbers need a clinician's sign-off; photographs need a shoot or licensed
  stock; motion exists only in the prototype; the audience change is not yet reconciled with the 4 Nov fixed
  purpose; storing blood results needs consent wording, privacy page, DPIA and `CONSENT_VERSION` first; 18+ vs 16.
- **Blocked on the way:** Unsplash's site refuses automated downloads (bot check) and a workaround through the
  owner's browser was declined by the permission system, so the photo set is all Pexels. NICE CKS, NCBI Bookshelf
  and some regulator pages refused the fetch tool; the files list what could not be opened.

## 2026-11-12 to 13 — App test, first TestFlight build of Zeeba Health, "For my doctor" design exploration (nothing approved)

- **Tested** (12 Nov): typecheck clean; production iOS bundle exports; 206 server tests pass on an in-memory
  database; all 31 in-app route targets exist; email sign-up → consent → onboarding → record → sign-in → delete
  passed on the live server with a throwaway account (deleted); every screen clicked through in the web preview.
  Apple and Google sign-in not testable off a phone. Live server: password reset returns 503 (no Resend key).
- **Launch hang fixed** (`lib/api.ts`, `hooks/useAuth.ts`): requests now time out (60 s; 6 s for the launch check
  when a copy is on the phone), so a sleeping Render server no longer holds the opening screen. Not run on a phone.
- **TestFlight**: `eas build --platform ios --profile production --auto-submit` run by the owner; signed with the
  coworker's team (5MZF6USVHW), build b2667dce, 1.0.0 (2), FINISHED; submission scheduled, delivery not confirmed.
  Built from the uncommitted `design/wren-guide` working tree (eas.json has no requireCommit).
- **Expo packages** were updated to the SDK 58 patch versions by the owner on 12 Nov (uncommitted).
- **Expo Go would not load** on a Wi-Fi that blocks device-to-device traffic; worked over the iPhone hotspot.
  A later network reset every connection to zeebahealth.com; the server itself was up.
- **GitHub keep-warm** only ran every 5–8 hours, not every 10 minutes; the server sleeps between.
- **"For my doctor" design exploration**: six rounds on a design canvas, none approved; the owner ended the
  session unhappy. Full state, reactions and research in `design/doctor-dashboard-2026-11-13/README.md`.
  Nothing from it is in the app.


---

## 2026-11-11 (night) — App opens offline; Wren logo redrawn and installed as the app icon

**Offline (owner: "the app should load on devices that are offline… see the things they have put in").**
What was wrong: at launch `hooks/useAuth.ts` asked the server who she is, and on ANY failure, including no
connection or a sleeping server, deleted her sign-in and showed the welcome screen. Nothing she had recorded was
kept on the phone except unsent notes (the outbox).
Now:
- `lib/offlineCache.ts` (new): a copy of her account details and her records in AsyncStorage (one row per kind of
  record, because Android cannot read a row over about 2 MB). Removed on sign-out, account deletion, a session the
  server refuses, and account switch.
- `hooks/useAuth.ts`: no connection at launch = she stays signed in from the phone's copy; the server is asked again
  when the app comes forward and every 30 s. Only an answer from the server that refuses the session signs her out.
- `stores/recordsStore.ts`: every successful load and every change she makes refreshes the copy; when the server
  cannot be reached the copy is shown (`stale: true`) with unsent notes on top, and `load(userId, { quiet: true })`
  retries in the background. `app/(tabs)/_layout.tsx` says once "No connection. Showing what is saved on this phone."
- `lib/outbox.ts`: `isOfflineError` now also counts status 0 (no connection while renewing the session).
- Still needs a connection: signing in or creating an account; saving anything other than a symptom note
  (appointments, medicines, period days, edits, deletes); making the PDF was not checked offline.
- Privacy: the on-phone copy is described in `backend/app/routers/legal.py` (one new line; **needs a server deploy
  by the owner to show**) and in `docs/compliance/DPIA.md` (inventory row, risks 5 and 11).
- The app's code and pictures are inside a store or TestFlight build, so it starts with no network. Expo Go is
  different: it downloads the app from the Mac each time and cannot start offline.

**App size.** iPhone bundle measured: 4.7 MB of compiled code plus 104 KB of pictures (23 small PNGs). No fonts ship:
the two Newsreader files were being pulled in by a web-only import; moved to `lib/webFonts.web.ts` (`lib/webFonts.ts`
is empty for phones). Packages not referenced anywhere (`date-fns`, two `@expo-google-fonts/*`) are not in the
bundle, so they cost nothing on the device. The installed size is mostly the React Native / Expo runtime; the real
number needs a build (not made). The offline copy is text only: tens of kilobytes.

**Wren logo, redrawn (owner picked the Wren direction but disliked the knit texture and the look).**
New drawing `design/logo/generate-wren.mjs` → `wren-icon.svg` (+ `-dark`, `-cream`, `-tinted`, `wren-glyph`): smooth
raspberry body lit like a soft vinyl toy (glossy highlight, rim light, shading), chunky ribbed cream collar and hem,
cream top-stitching instead of the knit pattern, plum stopper, bigger glossy eyes with brows, open smile, a waving
mitten, stitched heart, soft "warmth" rings and three sparkles on the approved peach.
Installed in the app (the old files were the ATOSSA crest): `assets/icon.png`, new `assets/icon-dark.png` and
`assets/icon-tinted.png` (`ios.icon` in `app.config.ts`), `splash-icon.png` (the icon as a rounded tile),
`favicon.png`, Android foreground + monochrome (background colour `#FFB58D`). Deleted `assets/Zeeba-logo.png` (the
old crest, unused; still in git history). Board updated: https://claude.ai/artifact/3vAPvnraoWabqvWTNuxeMY
**Eight variations (owner: "give me different variations of Wren").** `design/logo/variations/` (SVG + 640 px PNG),
all from `generate-wren.mjs` options: 1 Wave (the installed icon), 2 Hug (holding a heart, blush ground), 3 Close-up
(face only, wink), 4 Peach Wren (peach body on raspberry), 5 Cosy night (wine body, closed eyes, moon), 6 Classic
with bow (squarer bottle, cream ground), 7 Bobble cheer (rounder, pom-pom, both mittens up), 8 Flat (two-tone, no
shading). On the board as a fourth frame. The app icon is unchanged until the owner picks.
Not done: the Wren INSIDE the app (`components/zeeba/Wren.tsx`) and on the website is still the knitted v3; port
the new look there once the owner approves it (no blur filters in react-native-svg, so it needs gradient-only
shading). `design/BRAND.md` §4 still describes v3.
Verified: `npx tsc --noEmit` clean; `npx expo export --platform ios` builds; `expo config` resolves the three iOS
icons. Not verified: offline behaviour on a real phone; how the icons look on a device; the board page itself.

## 2026-11-11 (evening) — Logo directions, junk research row deleted, sign-up error traced to the network

**Logo (proposal only; nothing in the app was changed).** The owner asked for a logo. Found first: `assets/icon.png`,
`assets/Zeeba-logo.png`, the splash and the Android icons are all still the OLD ATOSSA crest (a queen's profile with
the word ATOSSA). Any build made today would ship the old name on the Home Screen.
Research: pulled the UK App Store search shelf for six terms (endometriosis, symptom tracker, period tracker, pain
diary, menopause, pcos), 49 different apps, and tallied each icon's main colour: white 19, blue 8, red 7, teal 5,
pink 5, purple 2, grey 2, yellow 1, orange 0. Common pictures: flowers, feathers, petals, women's profiles, single
letters. Character icons (Bearable's bear, Daylio, Duolingo, Finch) read best at small sizes. Nobody uses a knitted
object, a hot-water bottle, or peach/orange.
Three directions drawn as 1024 px masters in `design/logo/` (SVG + PNG):
- **A · Wren** (recommended): Wren's face on the approved peach; `wren-icon` + `-dark` (midnight, peach glow),
  `-tinted` (one colour), `-cream` (alternative ground), `wren-glyph` (one-colour mark).
- **B · Heard**: a speech bubble holding three rising bars; `heard-icon` (raspberry) + `-dark`.
- **C · On the record**: a bold Z followed by a peach record dot; `record-icon` (midnight) + `-raspberry`.
Wordmark shown in Fraunces SemiBold (alternative Figtree Bold); both are open-licence. SF Pro cannot be used for a
logo outside Apple's own platforms. The PNGs use soft blurred shadows (SVG filters), fine for static icon files;
do not paste these SVGs into react-native-svg.
Board for the owner: https://claude.ai/artifact/3vAPvnraoWabqvWTNuxeMY (private). Awaiting the owner's pick; only
then replace the files in `assets/` and add the logo to `design/BRAND.md`.

**Junk research row.** Owner said yes: deleted `research_responses` id 2 (11:41 UTC, source `direct`). Checked
before and after; it was the only row from 11 Nov.

**"We couldn't create your account. Check your connection and try again."** Not a code fault. The Wi-Fi the Mac
was on runs a Fortinet web filter that intercepts `api.zeebahealth.com` and `zeebahealth.com` (the certificate
presented for our address is issued by Fortinet, not our host). The server was up: the direct Render address
`https://atossa-backend.onrender.com/warmup` answered 200 and allows browser requests. Same block as 10 Nov.
For testing on that network: `EXPO_PUBLIC_API_URL=https://atossa-backend.onrender.com npx expo start` (never in
`.env` or EAS), or use mobile data. Not verified: that sign-up then succeeds on the owner's phone.

## 2026-11-11 (later) — "Wren guides you": new Wren, motion, guided onboarding, light gamification, website motion

Owner, 11 Nov: "change the onboarding, change the whole UI, I hate it… very fun, interactive, professional… look at
what other health apps and gaming apps are doing… not fully gamify… make Wren much more beautiful and 3D looking
while it should be SVG… it shows people how to do step by step… my customers are not technical." Branch
**`design/wren-guide`** (off `design/native-midnight`). Nothing committed, pushed or deployed. Web preview only: not yet
on a real iPhone.

**Research first** (three agents; sources in the notes): health-app onboarding (Flo, Clue, Finch, Headspace, Gentler
Streak, Duolingo, Apple HIG, NHS and NN/g guidance), gamification and mascots, and what react-native-svg and the
built-in `Animated` can do. Decisions taken from it:
- No streaks. One total that only goes up ("N days on your record"); gaps are never shown as failures.
- Wren reacts to the act of recording, never the pain number. 8/10 or worse gets comfort, never confetti.
- Milestones celebrated once each: first entry, 3, 7, 14, 28 days, first report shared (`lib/milestones.ts`,
  AsyncStorage `zeeba.milestones`). A hard-day entry holds the celebration until a later, easier entry.
- One action per step when Wren teaches; bubbles of eight words or fewer.
- Account → verify email → consent → questions stays the legal order; a short tap-through intro comes before
  sign-up; the reminder question comes last.
- No new packages: `Animated` + `react-native-svg` only (Reanimated would force a new build and adds nothing here).

**Built:**
- `components/zeeba/Wren.tsx` v3: redrawn with 3D lighting, cream mittens, feet, blinking eyes; moods idle, happy,
  wave, proud, point (left/right/up/down), listening, thinking, comfort, sleepy. Stacked `Svg` layers inside
  `Animated.View`s, so all movement is view transforms. `size` is still the width; height is `size * WREN_ASPECT`.
- `components/zeeba/motion.tsx`: Pop, Rise, PressScale, Confetti, CountUp, ProgressSteps, Pulse, WrenSays.
- `components/zeeba/art/ClayIcon.tsx`: twelve soft 3D vector icons.
- First run (`app/(auth)/**`, `components/auth/**`, `components/zeeba/onboarding/**`): Welcome (Wren waving, "Get
  started" / "I already have an account") → `/intro` (three tap-through pages) → Create account (Continue with Apple,
  Google, email) → verify → consent (**wording unchanged**, new layout) → Wren's hello → name, focus, last period,
  reminder (one question a screen, big cards, pinned Continue) → "making your record" → "You're all set".
  Email sign-up is now email + password only (no name field, no repeat-password field; Wren asks the name next).
- Signed in (`app/(tabs)/**`, `components/zeeba/capture|guide|dash|timeline|records/**`, `kit-parts/**`): Today rebuilt
  around one check-in card (plus/minus, tap a digit or slide; "Done for today" afterwards), Wren's greeting, "N days on
  your record" with a knitted strip (one stitch per recorded day), the save moment (chip flies to the Doctor tab,
  toast with Wren), milestone celebrations, a four-step first-run tour (`lib/tour.ts`, `zeeba.tour.v1`, replay from
  Profile → "Show me around again"), livelier tab bar, Evidence numbers and bars that animate in, Profile with a clear
  Settings section (avatar top right, gear badge). Doctor tab: motion only, no mascot.
- Launch and not-found screens use Wren. Preview-only galleries: `/wren-lab`, `/art-lab`.
- Preview-only switches (behind `IS_PREVIEW`): `/today?tour=1`, `/today?milestone=first|days3|days7|days14|days28|shared`,
  `?seed=empty`.
- Website (`~/projects/zeebahealth-site/index.html`, one file, about 130 KB; backup in
  `~/projects/_archive-zeeba/zeeba-site-archive/2026-11-11-before-motion/`): the new Wren (alive: blinks, waves, eyes
  follow the pointer), a hero report that assembles itself, a sticky Record · Prove · Reach scroll story with a phone
  mock, a "Try it" slider, Wren guiding the report flow. Consent text, Supabase calls, PDF and storage keys unchanged
  (compared against the backup). **Not deployed.**

**Things to know:**
- The web design preview talks to the LIVE server (`.env` `EXPO_PUBLIC_API_URL`). Submitting the sign-up form in the
  preview creates a real account. Look, don't submit.
- During website testing one junk row was written to the live `research_responses` table (about 11:41 UK, 11 Nov,
  source `direct`, consent version `web-2026-11-10`, no email). Not deleted; owner to decide.
- "N days on your record" counts any day with a symptom entry or a period log.
- The page under the avatar is still titled "Profile" because the consent wording says "Profile, then Delete account".
- Tooling used to check screens: a headless-Chrome script driving the preview at iPhone size in real time (animations
  really run). `--force-prefers-reduced-motion` style virtual-time screenshots do NOT advance `Animated` springs.
- The Mac ran down to about 240 MB free: macOS added a 1 GB swap file under memory pressure from several agents and
  headless browsers at once. Run fewer in parallel next time.

**Review pass (a fresh-eyes agent walking it as a non-technical user, at 754 and 667 pt usable heights):** fixed an
escape answer hidden below the fold on the focus and last-period questions (now a plain button pinned under
Continue), `useUsableHeight()` for short-phone layouts, a wrong calendar key in dark mode, sideways-swipe chip rows
(now wrap), icon-only buttons (now carry a word), small switch targets in Settings, the Doctor tab opening on a form
("Read my report" now first), and jargon ("summary" → "report", "AT 7+ / 10" → "7/10 or worse", "Log" → "Add").
Kit sizes are now 56 pt main buttons, 48 pt others, 44 pt chips.

**Left open for the owner:** tour step 1 has Wren standing over part of the dimmed card; Settings has two switches
("Notifications", "Daily reminder") that can contradict each other; "My details" still asks cycle and period length,
which reads like a cycle tracker; card radius is 24 in first run and 20 in the main app; "logged" remains in
report-derived text from `lib/records`.

**Verified:** `npx tsc --noEmit` clean; `npx expo export --platform ios` builds (4.7 MB bundle); every screen checked
by screenshot in the web preview, light and dark; consent strings identical to before (diffed).
**Not verified:** anything on a real iPhone (native Apple button at 56 pt, keyboard avoidance, haptics, blur, safe-area
insets, the tour's measured positions inside a Modal, shadows); Safari and Firefox for the website.

---

## 2026-11-11 — Security and scale audit; account-takeover fix and table hardening (local, not deployed)

**Found (high):** sign-up with email + password never confirms the address, and Apple/Google sign-in finds the
account by email. Someone could register a stranger's address, wait for her to sign in with Apple/Google, then read
her notes with the password they chose.

**Fixed:** `users.email_verified` (false for password sign-up, true for Apple/Google). The first provider-confirmed
sign-in to an unconfirmed account removes its password and bumps `token_version` (`services/auth.py`
`get_or_create_social_user`). Side effect: someone who really did sign up with a password and later uses
Apple/Google with the same email signs in with Apple/Google from then on. Tests: `tests/test_social_takeover.py`.

**Also changed:** `/auth/refresh` rate limited (30/min per IP); length/range caps on profile update and social
sign-in fields; `health_records.user_id` foreign key (cascade) and `(user_id, created_at)` index.

**Migration `a9c3e5f7b1d2` (runs on the next Render deploy, not applied yet):** the column, the index, the foreign
key, a unique index on `lower(email)`, and `REVOKE ALL` from Supabase's `anon`/`authenticated` roles on the
backend's tables. Checked first on the live database (read-only): 0 duplicate emails by case, 0 orphan records.
SQL checked with `alembic upgrade f5b2c7d1a9e3:head --sql`; the chain cannot run on SQLite (an older migration
adds a constraint) and there is no local Postgres, so it has not been executed anywhere.

**Verified:** backend 189 passed; `tsc` clean. Git history scanned for secrets: only an old project's public anon
key and README placeholders.

### Later the same day — UK launch safety (owner: "fix all of these… security and privacy safe")

All local on `design/native-midnight`, nothing committed, pushed or deployed.

- **Explicit consent for health data.** New screen `app/(auth)/consent.tsx` (two switches, both off: 16 or over; agree
  to storing health information). `routeAfterSignIn` sends everyone there until `users.health_consent_version`
  equals `CONSENT_VERSION` (`constants/config.ts`, `'2026-11'`; change it to ask everyone again). Server:
  `POST /auth/consent` stamps the time; creating or updating a record answers 403 without it.
- **Email confirmation and password reset** by six-digit code (`services/email_codes.py`: keyed hash, 15 minutes,
  five tries; `services/mailer.py` sends through Resend). Endpoints `/auth/verify-email`, `/auth/verify-email/resend`,
  `/auth/forgot-password` (same answer for any address, email sent after the response), `/auth/reset-password`
  (ends every earlier session). App: `verify-email.tsx`, rebuilt `forgot-password.tsx`. **Without `RESEND_API_KEY`
  on the server nothing is emailed:** sign-up skips confirmation and the reset screen falls back to the support
  address.
- **Friends off** in the app (`FRIENDS_ENABLED` in `lib/features.ts`) and on the server (`FRIENDS_ENABLED` setting;
  the router is not mounted). Removed from the privacy page. Turn all three back on together.
- **Privacy page** rewritten for UK GDPR: controller, lawful bases, consent and how to withdraw it, rights, ICO
  complaint route, transfers, Resend. Controller name and contact come from `LEGAL_CONTROLLER` / `SUPPORT_EMAIL`.
- **App lock** (`lib/appLock.ts`, `expo-local-authentication`, switch on Profile): Face ID / Touch ID / passcode on
  launch and after every trip to the background, through the existing `PrivacyCover`. New native module, so the
  fingerprint changes: it needs a new build, not an update.
- **Sign-out clears the chats kept on the phone.** `/docs`, `/redoc`, `/openapi.json` are off unless `API_DOCS=1`
  (the daily health-check routine fetches `/docs`; point it at `/health` before it is ever re-enabled).
- **`/records` is paged** (500 a page, `next_cursor`); the app loops until the last page.
- Migration `c2e4a6b8d0f1` (consent columns, `email_codes` with RLS and no API-role privileges). Like `a9c3e5f7b1d2`
  it has only been checked as generated SQL, not run on Postgres.
- Draft DPIA and record of processing: `docs/compliance/DPIA.md` (owner must complete and sign).

**Verified:** backend 197 passed (new: `tests/test_launch_safety.py`, end to end through the HTTP layer); `tsc`
clean; `expo export --platform ios` bundles. **Not verified:** nothing was run on a phone; no email was actually
sent (no Resend key); Face ID was not exercised.

### Evening — repo private, RLS re-checked, paid-plan foundation

- **Repo made private, then public again the same evening** (owner: "keep it public for now", after hearing that
  private repos meter Actions minutes and the keep-warm workflow runs every 10 minutes).
- **RLS re-checked on the live database (read-only):** every public table has row level security on with zero
  policies, so Supabase's public key reads and writes nothing; no storage buckets; the app bundle contains no
  Supabase key or client. The three functions the website calls (`join_waitlist`, `join_waitlist_v2`,
  `submit_research_response`) only insert. `join_waitlist` (v1) has no length or format check and the site no longer
  calls it: candidate to drop.
- **Paid plan, server side only.** `entitlements` + `purchase_events` tables (migration `e6a8c0d2f4b3`),
  `GET /billing/me`, `POST /billing/refresh`, `POST /billing/revenuecat` (webhook), `require_plus` dependency.
  The app never sends a plan: the webhook and refresh both make the server ask RevenueCat
  (`GET /v1/subscribers/{user id}`) and store that answer. Webhook is closed (503) until both RevenueCat settings
  exist, needs the dashboard's Authorization value (constant-time compare), and a forged event with the right
  secret still grants nothing. Tests: `tests/test_billing.py` (206 passed in total). **Not verified:** the shape of
  RevenueCat's real response (no account yet); no purchase screen in the app.

### Night — server deployed

Backend-only commit (`816da99` here, cherry-picked as `34bad30`) pushed by the owner to `mvp-symptom-capture`; Render
deployed in about a minute. Before the push the three migrations were run on the live database inside a rolled-back
transaction. After: alembic head `e6a8c0d2f4b3`; three new tables with RLS on; no app table readable by Supabase's
API roles; 5 users and 11 records unchanged. Live checks: `/health` 200, `/docs` and `/openapi.json` 404,
`/connections/friends` 404, `/billing/me` and `/records` 401 without a token, `/billing/revenuecat` 503 (closed, no
keys yet), `/auth/forgot-password` 503 (no Resend key yet), `/privacy` shows the new wording.
RevenueCat (owner's existing account): project renamed Zeeba Health, entitlement `plus` created, webhook form filled
except the Authorization value (owner pastes it, and into Render as `REVENUECAT_WEBHOOK_SECRET`).
The app-side changes are still uncommitted.

**Left as it is, on purpose:** rate limits and quotas stay in one process's memory (correct for one server; move
to a shared store before adding a second); `/chat` still holds a worker thread while the model answers (chat is off
in launch builds); the Render free plan still sleeps (paid plan = owner's decision); `support-site/index.html`
still says reset by email isn't available (true until the Resend key is set).

**Only the owner can do (before launch):** pay the ICO data protection fee; set `LEGAL_CONTROLLER`,
`SUPPORT_EMAIL`, `RESEND_API_KEY`, `MAIL_FROM` on Render and `EXPO_PUBLIC_SUPPORT_EMAIL` in EAS; verify the
sending domain in Resend; accept the Supabase / Render / Resend data processing agreements; complete and sign the
DPIA; check in App Store Connect whether the team that owns the record is an organisation (guideline 5.1.1(ix));
update the App Privacy answers; remove `APPLE_ALLOW_EXPO_GO`.

---

## 2026-11-10 (later) — Today redesigned as Record → Prove → Reach; 0–10 is now a slider everywhere

**Why:** owner: pain level should be a slider; Today's items "look very random", no relation to the app's purpose.
Before: seven unrelated blocks (Wren card, topic chips, 0–10 tap row, This week tiles, appointment strip, latest
note, chat link).

**Research:** 0–10 numeric scale with end anchors only (IMMPACT core measure; "No pain" … "Worst imaginable");
phone sliders are valid but suffer finger slip and imprecision, so the slider snaps to integers, always shows the
number and saves on an explicit Log, never on release; no default thumb (avoids anchoring). Apple State of Mind:
one slider + optional details, short. Diary studies: shorter entries, visible acknowledgement, evening routine help
people keep going.

**What changed:**
- `components/zeeba/kit-parts/PainSlider.tsx` (new, exported from kit): ramp-coloured track filled to her number,
  11 ticks, digit in the thumb, tap or drag, haptic per step, adjustable for VoiceOver, arrow keys on web,
  optional big readout and Clear. `SeverityRow` now renders it, so the note flow's Usually / At worst and the entry
  detail use the same slider.
- Today (`app/(tabs)/today/index.tsx`): three numbered steps with `PillarHeader` (eyebrow + title + why):
  1 RECORD "Today's check-in" = one `CheckInCard` (Wren prompt → pain slider → Log pain N/10 → in your own words
  (speak/type) → other areas → "On your record today" chips that open each entry); 2 PROVE "This week on your
  record" = week tiles + latest note (Evidence link); 3 REACH "Your next appointment" / "For your doctor" = the
  appointment card ("Open my report"), with a line on how close it is.
- Removed unused HeroCard, StarterChips, HeroNumberCard, HeroChip, RoughDayCard.

**Verified:** `tsc` clean, iOS export OK, web preview light + dark; slider driven in headless Chrome: tap at 30% → 3,
drag to 80% → 8, keyboard ← ← → 6, Log saves (toast "Pain 6/10 is on your record."), slider resets, today's chips
1 → 2. **Not yet:** real iPhone (native PanResponder inside the ScrollView and sheets).

---

## 2026-11-10 — For my doctor rebuilt as an editable report dashboard (branch design/native-midnight, uncommitted)

**Why:** owner wants the doctor page professional, exportable, editable in place, a real dashboard, useful at a GP
or a gynaecology (OBGYN) appointment.

**Research:** Visible's Health Report PDF (symptom prevalence/burden, periods, meds; fixed, no editing), Clue's
doctor's report (6-cycle heatmap of counts), Guava "Prepare for visit" (by visit type, prioritised questions, PDF/
email/code), Bearable (tells users to screenshot charts and prepare by hand). NICE: keep a symptom diary; a gynae
history asks about bleeding (flooding, clots, pads/day, between periods, after sex), pain with sex, bowel, bladder.
Patient-data studies: "text summary + graph" rated most useful; the Powsner–Tufte one-page summary puts the key
numbers first. Nobody else lets her shape the report before it goes out, so that is the gap we fill.

**What changed:**
- Screen (`app/(tabs)/doctor/index.tsx`): Report for **GP · Gynaecology** (order only), time span, visit type →
  Preview the page → **At a glance** tiles → **agenda editor** (`AgendaEditor.tsx`: main priority chips + numbered
  questions, add/edit/remove/dictate in place; same saved note format) → **In the report**: every section is a card
  with its own include switch (`ReportDashboard.tsx`), quotes can be left out (next one fills in, "Put back"),
  compact calendar heatmap (weeks × days, ring = bleeding, dashed ring = spotting) → **What this report covers**
  (n of 13 areas + the empty ones). Single column on all widths (the web shell is too narrow for two).
- Model (`lib/records/summary.ts`): `audience` + `sectionOrder()`, `glance` (counts and her highest number; no
  threshold, no average), `spanDays` (one shared denominator), bleeding answers on Periods (`details`), new
  **Bowel and bladder** section, "Bleeding after sex" moved under the private Sex & intimacy switch,
  `hiddenQuotes`/`quoteKey`/`wordsHidden`, `coverageLine()` printed at the end of the page/PDF.
- PDF + on-screen page: "At a glance" band right after her agenda (agenda stays first, blueprint §3.7a).
  Share as text (`shareSummaryText`) in the full-page sheet, for practice online forms / portal messages.
- Removed the now-unused `AgendaField`, `PageOneCards`, `SectionToggles`.

**Verified:** `tsc` clean; `expo export --platform ios` OK; web preview light + dark, phone + desktop; in-place edits
driven in headless Chrome (gynae switch, two questions typed, quote left out, section off). Summary tests all pass
(fidelity 300 docs 0 problems, redline/tone 0 hits, v2 10/10, NG73, family history) plus new
`scripts/ai-eval/doctor-dashboard.test.mjs` (6/6). The fidelity test caught a "7/10 or more" threshold in the first
draft; removed. Note: these tests need a `react-native` stub to load in Node (they fail on import without one; that
predates this change). The sample report is now 3 A4 pages (was 2); page 1 carries the summary.
**Not yet:** a real iPhone check in Expo Go.

---

## 2026-10-24 — Merged AI Brain + Safety agent work; output guard live on /chat

Owner approved. Merged into `mvp-symptom-capture` and pushed (Render redeploys the backend):
- **AI Brain:** `claude/ai-brain-negation-rules` (eval harness `scripts/ai-eval/` + negation-aware,
  spoken-number pre-fill in `capture/infer.ts`; harness shows 0 wrong fills on v0) and
  `claude/ai-brain-output-guard` (`backend/app/services/output_guard.py`).
- **Guard wired into `POST /chat`** (`93b0e25`): emergency wording in the user's last message returns
  the fixed URGENT text without calling the model; every model reply goes through `check()` and is
  swapped for the fallback on a hit; only reason codes are logged, never text. As written, the guard
  replaced 6 of 10 ordinary Sage follow-ups ("worse with exercise?", "is this normal for you?",
  "any medication?", "related to your period?", "your diet changed", "which symptoms of yours") —
  bare topic words now only count inside advice/assertion/reassurance phrasing. 30 tests pass.
  Still English-only and paraphrase-blind; AI Brain's charter now says keep improving it.
- **Safety:** token `type` claim checked on decode (old tokens without it count as access, so no one
  is logged out); deps fastapi 0.115.5 → 0.159.1 (starlette 1.10) and python-jose 3.5.0; in-process
  rate limits (auth 20/min, chat 30/min per client). Verified in a fresh venv against the real DB:
  register/me/refresh OK, refresh-as-access and access-as-refresh 401, 21st login 429, test
  account deleted. Known gap: the limiter trusts the first X-Forwarded-For entry (spoofable) —
  passed back to Safety.
- Agents told via zeeba-hq `OWNER.md`; Design charter now requires **SVG-only icons**.
No EAS build / `eas update`.

---

## 2026-10-24 — Merged the Design agent's redesign stack

Owner approved the design stack. Merged `claude/design-card-facts` (which
contains the whole stack: token pass → capture-first Today → tab-bar pill →
Welcome card → document-first For my doctor → Timeline week rules → card
facts wrap) into `mvp-symptom-capture` as `4055b71`, on top of the SDK 58
upgrade (now committed as `e69edc4`). Only conflict: `today/index.tsx` —
took the design version; the chat moved to `today/chat.tsx`, which got the
SDK 58 `ScrollViewInstance` ref fix. Verified: `tsc --noEmit` clean, iOS
`expo export` OK. Frontend only (no backend change). Pushed. **No EAS
build or `eas update`** (owner: check in Expo Go first via `npx expo start`).

---

## 2026-10-24 — Upgrade to Expo SDK 58

The App Store Expo Go on the user's phone updated to SDK 58 and refused the
SDK 57 project ("Project is incompatible with this version of Expo Go");
older Expo Go can't be installed on iOS. Changes (committed `e69edc4`): expo
57.0.26 → 58.0.19, React Native 0.86.3 → 0.88.0, React 19.3, all expo-* to
58.x, gesture-handler 3.3, screens 4.30, safe-area 5.10, svg 15.16.
`expo-speech-recognition` stays at 57 (lazy-required, not in Expo Go anyway).
Breaking changes handled:
- RN 0.88 makes `ScrollView`/`View`/`TextInput` function components, so refs
  are typed with `ScrollViewInstance` / `HostInstance` / `TextInputInstance`.
- `BottomTabBarProps` no longer has `navigation`: `MainTabBar` uses
  `emitter.emit` (tabPress), `navigateToTab(route.key)`, and
  `descriptors[key].navigation.dispatch` for the nested-stack RESET.
Verified: tsc clean, expo-doctor 20/20, iOS export (4.2 MB Hermes bundle).
**Not yet run in Expo Go.** Check re-tapping a tab still resets its stack.

---

## 2026-10-20 — agent workspace moved to a private repo; owner decisions

- **Why:** `ziba18/zeebahealth-app` is **public**, so agent reports, security findings, contacts and owner decisions on
  `claude/agents-hq` were world-readable. The owner doesn't want this repo private: private Actions minutes
  (2,000/month) can't cover the 10-minute keep-warm job, and Render's link to the repo would need re-checking.
- **Move:** created **private** `ziba18/zeeba-hq` and copied the `agents/` folder (snapshot of `bf34868`, 42 files)
  to `main` + `claude/agents-hq` (`4fd5c4f`, rules update `761b520`). Local clone: `~/projects/_archive-zeeba/zeeba-hq`. All 7
  routines now have two sources: cloud checkouts are `/home/user/zeeba-hq` (office, push here) and
  `/home/user/zeebahealth-app` (app code; `claude/<agent>-*` code branches still go here). Cloud cwd is `/home/user`.
  RULES.md now covers both repos: nothing secret anywhere; nothing exploit-level or personal in the public one.
- **Gotchas:** (1) a create call with `mcp_connections: []` still attaches **all** connectors, so always follow it
  with `clear_mcp_connections: true`. (2) The cloud auto-mode classifier blocked a bare "probe: push test" push
  ("Modify Shared Resources"). Real agent prompts now state the owner's authorisation and the exact folder they own.
- **Owner decisions** (recorded in `agents/OWNER.md`): 2.3 rejection details (new app record needed; Extended Review
  warning, so submit only when polished); Apple account stays under the coworker's account (transfer dropped);
  card shadows approved; **Today = capture-first** with up to 3 guided follow-up questions (agent decision at the
  owner's request); **KI EndoLIST access granted** (PhysioNet account + DUA only). The DUA allows research use
  only, no sharing, data stays local. A permission request to the corresponding author is drafted in Drive
  ("Zeeba Health Agents" folder), not sent.

## 2026-10-19 — 7-agent cloud team set up

- **Why:** the app was taken off the App Store and the owner is unhappy with the result (design
  most of all). Asked for 7 agents (Data, AI Brain, Safety, Finance, Marketing, Design, Project
  Manager) running in parallel every 4 hours, all day, with the laptop shut, plus start- and
  end-of-day reports.
- **Shape:** 7 Claude Code routines on the "Default" cloud env. Cron `0 3,7,11,15,19,23 * * *` UTC
  for the six workers, `40 3,7,11,15,19,23 * * *` for the PM so it reads fresh work. 07 UTC run =
  start of day, 19 UTC run = end of day (07:00/19:00 London in winter, 08:00/20:00 BST).
  Models: Sonnet 5.5, except Design and PM on Opus 5.5.
- **Office:** branch `claude/agents-hq` (cut from `mvp-symptom-capture` at `921f5ab`, first commit
  `b679e27`). `claude/` prefix because cloud sessions can push to `claude/*` branches. Each agent
  writes only its own `agents/<name>/` folder; `agents/bin/push.sh` does a rebase-and-retry push so
  parallel runs don't conflict. Owner approvals go in `agents/OWNER.md`.
- **Connectors (all read-only by rule):** Data → Clinical-Trials; Safety → Supabase (advisors/schema);
  Finance → Supabase (org/plan); Design → Lovable (read-only, sending spends credits); PM → Google
  Drive (report docs). AI Brain and Marketing → none. Creating a routine without
  `mcp_connections` attaches **every** connector by default, so both were cleared afterwards.
- **Deliberate limits:** no agent posts, DMs, emails, signs up, applies for dataset access or spends
  credits without a matching line in `OWNER.md`. There are no LinkedIn/WhatsApp/Instagram connectors,
  and Higgsfield (AI video + TikTok publishing) is not attached until the owner approves a budget.
  Finance can't see bank accounts or invoices; anything the owner hasn't confirmed is marked ESTIMATE.
- **Test run (Data, `cse_01AU3NpJejtRsNyduSA5b8Qz`):** clone, branch checkout, WebSearch and
  Clinical-Trials work. **WebFetch fails** (`getaddrinfo ENOTFOUND` for ncbi.nlm.nih.gov,
  ukbiobank.ac.uk, figshare.com): the Default environment's network allowlist. Fix (owner):
  claude.ai/code → environment settings → network access **Full** (or add research domains).
- Watch run caps and plan usage: 42 runs/day.

- **Same evening — Pro-plan usage, lean schedule.** claude.ai showed "Approaching weekly usage limit"
  on the **Pro** plan; 42 runs/day can't fit. All 7 were paused, then the owner chose the **lean schedule**:
  PM `40 6,19 * * *` (reports), Design `0 8,14 * * *`, Data `0 9`, AI Brain `0 10`, Safety `0 11`,
  Finance `0 12`, Marketing `0 13` UTC; Design and PM moved Opus → Sonnet. The owner then reset the weekly
  limit (usage page: weekly 0%, resets Wed 8 PM) and all 7 were re-enabled. Usage credits ($24.13)
  auto-spend toggle is OFF and stays off. RULES.md now requires **checkpoint pushes** every ~10 min so a
  run cut off by a limit keeps its work (`f7aee79` on `claude/agents-hq`).
- **Network:** at the owner's request, Default env network access set Limited → **Full** in the browser
  ("Environment updated"). Fixes the WebFetch DNS failures. The two allowlisted domains became redundant.
- **Kling / ElevenLabs:** Kling's developer API has no free tier (prepaid packs), so "keep video free" =
  kling.ai website free credits only; Marketing keeps `content/kling-queue.md` of paste-ready prompts.
  ElevenLabs free plan (10k credits/mo, API key, no card) is approved in `agents/OWNER.md` for voice-overs;
  needs the owner's key added as a **network secret** on the Default environment. No claude.ai connector
  exists for either.
- **Usage checks:** cloud agents can't read the usage meter. Probe routine `trig_01TaWWmHZwHyK8WtWWYbFCod`
  checks whether the `Claude_Code_Remote` connector can (see result below).

## 2026-10-16 — main merged; Basket Buddy sign-in endpoints; daily 5am cloud health check

- **`mvp-symptom-capture` merged into `main`** and pushed (`4d21bc0`), at the user's request while
  1.1.0 (build 25) is still Waiting for Review. Keep-warm workflow survived. Render still deploys
  `mvp-symptom-capture`.
- **Age-rating "social media" questions** (new ASC banner): already answered "No" for every capability
  (web access, UGC, social media, messaging, ads); rating stays 13+. Nothing needed saving.
- **Basket Buddy sign-in endpoints (uncommitted):** `POST /basket-buddy/auth/{apple,google}`
  (`routers/basket_buddy.py`, `services/basket_buddy_auth.py`, `basket_*` settings in `config.py`).
  They verify the token with `social_auth.py` and return a session for Basket Buddy's own Supabase
  project. Nothing is written to Zeeba Health's DB. Hosted here rather than in a second Render service
  because the free plan's 750 h/month is already used by Zeeba Health's keep-warm. Needs
  `BASKET_SUPABASE_SECRET_KEY` + `BASKET_GOOGLE_WEB_CLIENT_ID` on Render. Checked with a mock-Supabase
  script; not live yet. Details: basket_buddy repo `WORKLOG.md`.
- **Basket Buddy Google sign-in "Invalid audience" (fixed same day):** `/basket-buddy/auth/google` now accepts
  a list of audiences (Basket Buddy's Web + iOS client IDs, `basket_google_known_client_ids` in `config.py`, plus
  `BASKET_GOOGLE_WEB_CLIENT_ID`). `verify_google_id_token` takes a str or list; with a str (Zeeba Health's `/auth/google`)
  the behaviour is unchanged. Tested with locally signed tokens; the user confirmed Apple and Google sign-in on
  Basket Buddy TestFlight build 12.
- **Daily cloud health check** — routine "Zeeba Health daily health check (5am)",
  `trig_01SdCbNC4eBveA7ZgyXLBPxD`, https://claude.ai/code/routines/trig_01SdCbNC4eBveA7ZgyXLBPxD.
  Runs in Anthropic's cloud (works with the laptop off), cron `0 5 * * *` **UTC** (5am London in
  winter, 6am during BST), model claude-sonnet-5-5, Supabase connector attached. Read-only: checks out
  `mvp-symptom-capture`, `npm ci` → `npx tsc --noEmit` → `npx expo export --platform ios`; backend
  `pip install` + `compileall` + `import app.main`; `curl` `/warmup` (retries; wakes Render + opens a DB
  connection), `/docs`, and the `/basket-buddy/auth/apple` route; `select 1` on Supabase
  `xdczqwbetzpmneazszcu` via MCP. Ends with a pass/fail table. Results: the routine's run history at
  claude.ai/code/routines. Needed GitHub connected to Claude (`/web-setup`, done 2026-10-16).
  Edit/pause: https://claude.ai/code/routines (deleting is only possible there).
- **First test run (2026-10-16 09:43 UTC, run `cse_011tiVgskWT2H4mauG5cxEtM`):** repo, `tsc`, iOS bundle,
  backend import (32 routes) and Supabase `select 1` (ACTIVE_HEALTHY) all PASS. **Render BLOCKED:** the
  cloud sandbox's egress proxy refuses `api.zeebahealth.com` (`CONNECT tunnel failed, response 403`).
  Fix = add `api.zeebahealth.com` (+ `uwqmhhbxthnpgcbgvgqh.supabase.co` for Basket Buddy) to the
  "Default" cloud environment's network allowlist at claude.ai/code (user action). Until then, the
  GitHub keep-warm Action on `main` is still what keeps Render awake.

## 2026-10-15 (evening) — build 23 rejected; build 24; Google sign-in fix

- **Build 23 failed Apple processing** (ITMS-90683, missing `NSMicrophoneUsageDescription`):
  `expo-image-picker`'s `microphonePermission: false` deleted the string that
  `expo-speech-recognition` adds. Fixed (`67a02a8`), checked with a clean prebuild in a scratch copy
  (the local `ios/` folder is a stale, gitignored prebuild — `expo config --type introspect` reads
  it, so don't trust introspect for Info.plist). **Build 24** processed fine → TestFlight.
- **Google sign-in failed on build 24** ("Session expired. Please log in again."). Real sign-in had
  never been tried before. Cause: Google's iOS ID tokens carry `at_hash`, and python-jose's
  `jwt.decode` rejects such a token unless given the access token. Fix: the app sends
  `GoogleSignin.getTokens().accessToken` with the ID token; `/auth/google` passes it as
  `access_token=` so `at_hash` is actually checked (not skipped). Field is optional.
  Also `lib/api.ts`: a 401 from `/auth/login|apple|google` no longer goes through refresh →
  "Session expired"; the server's reason is shown (this is what hid the real error).
  Verified: locally signed tokens (right/wrong/missing access token, no at_hash, wrong audience,
  unverified email) all behave; tsc clean. JS-only → ships to build 24 as an EAS update.
- Device-tested on build 24 + update: launch, Google + Apple sign-in, voice dictation,
  photos/camera, Share PDF — all pass. (An update applies on the launch *after* it downloads.)
- **Build 25** made so the binary itself has the Google fix (a reviewer's first launch runs the
  embedded JS). Attached to 1.1.0 and **submitted to App Review** — status "Waiting for Review".
  The "License Agreement Updated" banner did not block it.

---

## 2026-10-15 (later) — 1.1.0 prepared for App Store review

- **Build 23** (v1.1.0, commit `f84e3d2`) finished on EAS; auto-submit `eaa33a29` was waiting in the
  Expo free-tier queue at end of session. Not yet in TestFlight.
- **App Store Connect, version 1.1.0 created and filled:** new promo text, description, keywords,
  What's New, review notes, subtitle "Symptom notes for your doctor"; privacy URL →
  `https://api.zeebahealth.com/privacy`; age rating social-media questions = No (13+);
  release = automatic after approval (user's choice). New screenshots from `preview:web` via headless
  Chrome (iPhone 1206×2622, iPad 2064×2752: Today, chat, Timeline list/month, For my doctor); old
  cycle-app shots removed from 1.1.0 (still in the Asset Library).
- **Reviewer account** `reviewer@zeebahealth.com` did not exist in the current DB (lost in the auth move);
  user created it via the web app against the live backend (password = the one in ASC App Review),
  onboarding finished, one sample note saved.
- **Support site** (`support-site/index.html`, Vercel project `support-site`) rewritten for the new
  app and deployed by the user (`b44d736`).
- **Left:** build 23 → TestFlight; user tests launch (build 22 crashed on iOS 26), voice, Apple/Google
  sign-in, photos/camera, Share PDF; attach build 23 to 1.1.0; user clicks Add for Review → Submit.

---

## 2026-10-15 — Mixpanel onboarding analytics; privacy policy

User asked to apply the stack from a Starter Story video (P4QodeA_lQ0: Cursor + Claude Code,
Figma, Supabase, Superwall, Mixpanel, Loops, GoDaddy — saved in CLAUDE.md). Agreed scope for this
release: **Mixpanel only**. Superwall needs paid subscriptions/IAP (Zeeba Health has none; App Store
listing still on the coworker's account) and is a native module, not in Expo Go; Loops needs
churned users + email backend; GoDaddy breaks "free to host".
- `lib/analytics.ts` — `track()`; Mixpanel JS mode (`useNative=false`, AsyncStorage) so it runs in
  Expo Go; no-op without `EXPO_PUBLIC_MIXPANEL_TOKEN` and on web (design preview); never throws;
  no `identify()` — anonymous ID only. Events: Welcome Viewed, Signup Completed {method},
  Onboarding Step Completed {step, skipped?}, Onboarding Completed {reminder}. No health data.
- Privacy policy (`backend/app/routers/legal.py`): removed "we don't use analytics"; added Mixpanel
  and **Groq** (chat text was already going to Groq but wasn't listed) as service providers.
- **App Store Connect privacy label must be updated** before submitting: Product Interaction /
  Device ID used for Analytics, not linked to identity, not tracking.
- Token: set `EXPO_PUBLIC_MIXPANEL_TOKEN` in `.env` and in the EAS `production` env.
Verified: tsc clean, iOS export bundles. Not verified: events arriving in Mixpanel (no token yet).
- Later the same day: token set in `.env` + EAS production env (project "Zeeba Health", US residency, kept);
  test event accepted. IP geolocation turned off (`abe7409`). App Privacy label **published** with
  Device ID + Product Interaction (Analytics, not linked, not tracking). Full web click-through
  (local backend) passed: welcome/sign-in/register/forgot links, sign-up → onboarding → Today, all
  tabs + profile pages, sign out/in, wrong password, chat reply, save-as-note, session restore,
  delete account (test account gone). **To do with 1.1.0:** change the App Store Privacy Policy URL
  from `support-site-gold.vercel.app` to `https://api.zeebahealth.com/privacy`.

---

## 2026-10-06 — Today becomes a chat (uncommitted)

User asked for a ChatGPT-style first page instead of the mic hero + Rough day card, keeping the
"Warm Paper, Deep Ink" design. Decisions (user, asked up front): replies come from the **`/chat`
LLM** (Groq — chat text now leaves our backend again; still prompt-level no-diagnosis only, no
server-side filter); **attachments stay on the phone** (copied to the app's document folder; the AI
only sees "[Attached a photo: name]"); **chat history on the phone** (AsyncStorage, key per user,
removed on account deletion).
- `app/(tabs)/today/index.tsx` — header ☰ · Today · new chat · avatar; empty state = greeting +
  serif prompt + starter chips (chips only change the hint, "My period" opens LogBleedingSheet);
  thread (her words serif in a white bubble, replies plain ink); "Save as a note for my GP" →
  `openCapture({mode:'type', words})` (new `words` option); static "can't diagnose" caption.
- `components/zeeba/chat/` — `Composer` (+ · input · dictation via useDictation · send),
  `ChatDrawer` (new chat, search, grouped history, long-press → destructive ConfirmCard),
  `AttachSheet` (Photo, Take a photo (native only), File, Log bleeding, Make a full note).
- `stores/chatStore.ts`; preview mode answers with fixed questions, in memory.
- New packages (all in Expo Go): async-storage, expo-image-picker (+ config plugin with photo/camera
  strings — changes the fingerprint, so needs a new build, not an OTA update), expo-document-picker,
  expo-file-system. Icons added: menu, image, paperclip, arrow-up, search, square-pen.
- `TodayCards.tsx` / `AppointmentCard.tsx` are now unused (kept; Rough day and the appointment card
  are no longer on Today).
Verified: tsc clean, iOS export bundles, web preview at phone width (send → reply, drawer, + sheet,
save-as-note prefill), no console errors.
- **Lovable pass (same day):** sent the chat spec to the Lovable prototype (commit `210d167`,
  `src/components/zeeba/TodayChat.tsx`). Ported its visual choices: hairline under the header, plum
  ☰, balanced two-line prompt, starters as a 2×2 grid of white tiles, taller composer ("Your words…"),
  roomier thread, "+ Save as a note for my GP" link, drawer "Your chats" with a ⋯ delete button per
  chat (long-press kept) and a plum "Profile and settings" row, flat rows in "Add to your chat".
  NOT ported: Lovable's starters type the chip label into the box (kit rule: chips never put words in
  her mouth) and its per-reply direct save (we keep the capture sheet so she checks the note).
  ChatDrawer now unmounts at once on web (like the kit Sheet). While testing, Chrome-automation mouse
  clicks sometimes didn't reach the page at all (no pointerdown logged); a DOM click opened the drawer
  fine, so that was tooling, not the app. Not verified: Expo Go on a device (pickers, camera,
dictation, keyboard), live `/chat` from the app.

---

## 2026-10-02 — Sign-in check, account deletion, privacy policy

Audited sign-in/sign-up. Apple and Google sign-in were already fully wired
natively (expo-apple-authentication, @react-native-google-signin → backend
`/auth/apple`, `/auth/google`); Google client IDs are set in EAS `production`
and the live backend has `GOOGLE_WEB_CLIENT_ID` (garbage token → 401, not the
500 "not configured"). Supabase Auth was **not** added: it would only make
Google work inside Expo Go, at the cost of a second auth system (removed on
purpose 2026-09-08), and Apple via Supabase needs a Services ID + key from an
Apple Developer account the user doesn't have yet.
Fixes:
- **Security:** social sign-in finds the account by email but never checked
  `email_verified`, so an unverified Google email could sign in to someone
  else's password account. `_verified_email` in `social_auth.py` now requires
  it (Apple sends `"true"` as a string) and lowercases the email.
- `get_user_by_email` is case-insensitive (no duplicate accounts by case).
  Couldn't count existing mixed-case rows: the DB pooler timed out from here.
- Expo Go: the social buttons are replaced by a one-line note (Google's
  native module isn't in Expo Go; it could only error).
- Google client IDs checked equal (without printing) across EAS
  `production`, `backend/.env` and `render.yaml`; iOS URL scheme matches the
  iOS client.
- **Account deletion** (App Store guideline 5.1.1(v); there was none):
  `DELETE /me` clears every user-owned table (none cascade from `users` —
  add new tables to its list) and friend links both ways; Profile → "Delete
  account" with a destructive ConfirmCard, also cancels local reminders.
  Hidden in preview mode.
- **Privacy policy + terms**: `backend/app/routers/legal.py` serves `/privacy`
  and `/terms` (HTML, app palette). Linked from sign-up (`LegalLinks`) and a
  Profile "About" group. App Store Connect privacy URL =
  `https://api.zeebahealth.com/privacy`. Written to match the code —
  notably friends' apps receive name, cycle/period length and the last 12
  period dates (the UI only shows a phase). Not reviewed by a lawyer.
Verified: 6 locally signed token cases (verified/unverified/missing flag/
wrong audience, both providers); account deletion against in-memory SQLite
(only the deleted user's rows go; friend's data intact; old token → 401;
case-variant duplicate register → 400); legal pages render 200; tsc clean;
iOS export builds. Not verified: a real Apple/Google sign-in — needs a build
(no TestFlight push yet).

---

## 2026-10-01/02 — "Warm Paper, Deep Ink" redesign built locally (uncommitted)

The Lovable prototype ran out of credits partway through Stage 2a, and the user asked to port what
was built and finish the redesign in this repo with design/review agents. Plan and status:
`design/PORT_PLAN.md`; component and token reference: `design/KIT.md`; Lovable snapshot:
`design/lovable-reference/` (excluded from tsc).
- Foundation: exact palette/type/spacing tokens (`constants/zeebaUI.ts`, legacy `UI.*` aliases kept),
  Inter 400/500/600 + Instrument Serif Italic (Work Sans removed), rebuilt kit
  (`components/zeeba/kit-parts/*`), extended record types (all new fields optional, old data still
  renders; backend `/records` is free-form JSON so no migration), `lib/records/format.ts` (en-GB dates,
  strength, `noteCount`).
- Tabs are now Today · Timeline · For my doctor (+ Profile via the avatar). Old chat/dashboard/report
  screens, Charts, Calendar, DateChoice and RecordPage were deleted (still in git).
- Today + capture sheet (gap-only follow-ups, "Here's what I noted", Rough day, Log bleeding, toast);
  Timeline (List/Month, week groups, day sheet, period runs, entry/bleeding detail); Profile + Records;
  For my doctor (builder, A4 document model shared by preview/reader/Show on screen/PDF via
  expo-print); sign-in/onboarding re-skinned.
- Design-preview mode for reviewers: `npm run preview:web` (EXPO_PUBLIC_DESIGN_PREVIEW=1, signed in as
  Sam, seeded in-memory store, today = 2026-09-24). Never set it in EAS. Added react-dom,
  react-native-web, @expo/metro-runtime, expo-haptics, expo-keep-awake, @expo-google-fonts/inter.
- Reviews: round 1 UX 7 / visual 7 → round 2 8 / 8 → final pass (see
  `research_notes/Zeeba Health design research/local_review*`). Notable bugs found and fixed: closed
  Sheet layer swallowing the next tap; RN-web drops inline `pointerEvents: 'box-none'` (toast layer
  blocked taps for 3 s) — now only via StyleSheet.create; POP_TO_TOP double dispatch.
- Small decisions: selected SeverityRow = solid plum disc; When (period timing) and How long (free
  text) are separate fields; onboarding last-period no longer invents flow "Medium"; reminder copy
  now "If today's worth noting, I'm here. Two minutes is plenty."; welcome no longer shows the app
  icon (portrait with flowers is on the do-not-do list).
- OPEN for the user: Friends still computes and shares cycle phase (reviewers flag it as a
  prediction); the app icon; device check in Expo Go before any TestFlight build.
Verified: `tsc` clean, `expo export --platform ios` OK, web preview walked by reviewer agents.
NOT run in Expo Go on a device.

---

## 2026-09-25 — Expo Go warnings

First run in Expo Go (SDK 57) bundled and started; three warnings.
- Two from `expo-notifications`, printed at import time in Expo Go (the
  package registers a push-token listener as a side effect). The old
  `LogBox.ignoreLogs` block in `app/_layout.tsx` never worked: imports are
  hoisted above it, and LogBox doesn't filter the terminal. Replaced with
  `lib/expoGoWarnings.ts` (drops exactly those two messages, Expo Go only)
  loaded from a new entry `index.ts` (`package.json` main), which also
  loads `lib/crashGuard.ts` first.
- "Unable to get the view config … ExpoAppleAuthentication": Expo Go has
  no native view for Apple's button. `SocialAuthButtons` now hides the
  Apple button in Expo Go (Apple sign-in can't work there anyway).
tsc clean, iOS export builds from the new entry.

---

## 2026-09-25 — Upgrade to Expo SDK 57

The App Store Expo Go is SDK 57 only (my earlier "still supports SDK 54"
came from a May 2026 Expo post and was out of date), and older Expo Go
can't be installed on iOS. User chose to upgrade. Changes (uncommitted):
expo 54.0.37 → 57.0.25, React Native 0.81.5 → 0.86.3, React 19.1 → 19.2.3,
all expo-* to 57.x, gesture-handler 2.32, screens 4.26, safe-area 5.7,
svg 15.15, google-signin 16.1.5, TypeScript 6.0, @types/react 19.2.
Breaking changes handled: `android.edgeToEdgeEnabled` removed; splash
config moved into the `expo-splash-screen` plugin (with no props the
plugin now does nothing); `expo-font`/`expo-sharing`/`expo-status-bar`
plugins added as `expo install` asked; `MainTabBar` imports
`BottomTabBarProps` from `expo-router/tabs` (SDK 56 drops direct
`@react-navigation/*` imports); `eas update` needs `--environment`.
`fetch` is now `expo/fetch`, and `lib/api.ts` only uses standard calls.
Verified: tsc clean, expo-doctor 21/21, iOS export 3.4 MB Hermes bundle.
**Not run on a device yet.** Unknown whether RN 0.86 fixes the iOS 26
crash from build 22. The local gitignored `ios/` (1 GB) is a stale SDK 54
prebuild.

---

## 2026-09-25 — Test in Expo Go with plain `npx expo start`

User wants to test in Expo Go on their phone (App Store Expo Go still
supports SDK 54). Changes (uncommitted):
- **Removed `expo-dev-client`**: with it installed, `npx expo start`
  serves a development build and the QR code doesn't open in Expo Go. Only
  the `development` EAS profile used it (for Step D voice testing).
  Re-add it (`npx expo install expo-dev-client`) when voice needs a device
  test.
- **`lib/speechModule.ts`**: lazy-requires `expo-speech-recognition` (its
  import throws when the native module is missing, as in Expo Go, which
  broke the Chat tab). `useDictation`/`transcription` go through it; in
  Expo Go the mic reports "not available".
- **`.env` (gitignored)** gained `EXPO_PUBLIC_API_URL` = Render backend;
  without it the app called `localhost`, which the phone can't reach.
- In Expo Go only email sign-in works (Apple/Google need the real bundle).
tsc clean, expo-doctor 18/18, iOS export builds.

---

## 2026-09-25 — TestFlight build 22 crashes on launch (iOS 26.6.1)

User's crash log (`Zeeba Health-2026-09-25-100618.ips`, build 22 = `b572995`):
SIGSEGV inside Hermes (`stringPrototypeSplit` → `resizeWithinCapacity`) on
the JS thread, while the TurboModule queue was in
`ObjCTurboModule::performVoidMethodInvocation` →
`convertNSExceptionToJSError`: a void native method raised an ObjC
exception and RN converted it on the wrong thread, corrupting the Hermes
heap. Known RN 0.81 / iOS 26 release-only bug (react-native#54859,
expo#44606), no upstream fix. Process lived 38 s — about a Render cold
start — so the trigger is probably right after the first backend reply.
Most likely thrower: `RCTExceptionsManager` reporting a *fatal JS error*
(release builds turn those into an NSException). **Not confirmed** — the
log doesn't name the module or the JS error.

Added (uncommitted): `lib/crashGuard.ts` (release-only global JS error
handler that keeps fatal errors in JS instead of passing them to native),
a root `ErrorBoundary` in `app/_layout.tsx`, and `ErrorScreen` in the kit,
which shows the error message with "Try again". If the theory is right, the
app stays open and shows the real error. tsc clean, iOS export builds.
User said **do not push to TestFlight** — nothing built or shipped.

**Narrowed (same day):** build 21 (`7402b3b`) opens on the same phone and
build 22 crashes before any screen, so the cause is in `7402b3b..b572995`.
Ruled out by diffing the two IPAs downloaded from EAS: Info.plist differs
only in the removed permission strings; no native module the JS asks for
is missing from build 22's binary (JS strings vs binary strings).
Remaining differences: Expo/Babel patch updates (expo 54.0.34→.37,
expo-router 6.0.23→.24, expo-font, expo-file-system, Babel 7.29.x), the
deleted hidden screens (release expo-router evaluates every route at
startup) and `cancelPredictedCycleReminders()` at module load. Next
step without a build: read the phone's live log (Console.app over USB),
where RN prints "Unhandled JS Exception: …" before it crashes.

---

## 2026-09-24 — Review of the new screens + one design system for every screen

**1. Review of Chat / Dashboard / For my doctor (static — no device).**
Fixed (commit `1a2c049`): fields hidden behind the keyboard on every
Dashboard/doctor page (`automaticallyAdjustKeyboardInsets` on `Screen`);
a late dictation result re-filling the box after Send (`useDictation`
now has `cancel()` and ignores results after it); saving empty "noted"
words; Chat replies not announced to VoiceOver; `savePeriodDays` losing
successful saves when one request failed (→ duplicate period-day rows on
retry; now `allSettled`); calendar month arrows silently dropping unsaved
edits and jumping to a future day; doctor page re-rendering every row per
keystroke in the notes box; "I was told: None saved." wording; header
initial from non-name display names; tab labels overflowing at the
largest text size.

**2. Old-design screens rebuilt on `components/zeeba/kit.tsx`.**
Welcome, sign in, sign up, forgot password, onboarding, profile, edit
profile, settings, Friends, not-found and the loading screen. The kit
gained `TextField` props (keyboard types, `error`, `secret` with a
Show/Hide button), `SwitchRow`, `StepProgress`, `LoadingScreen`,
`SuccessNote`, and `Screen` `edges`. Pop-up `Alert`s replaced by inline
messages/confirm cards. `lib/authRouting.ts` is now the one place that
decides where a signed-in user goes (login previously skipped the name
step for users without a real name).

**Onboarding content changed, not just restyled** — the old copy broke the
MVP rules: welcome promised "Predict your next period & fertile window"
and "Emergency alerts for loved ones"; step 3's symptom picks were never
saved; step 4 offered period/ovulation/"unusual pattern" alerts that
don't exist; step 5's "invite a loved one" email was never sent. Now:
name (only if needed) → basics (cycle/period length, "I don't know" ok)
→ last period (saved as a `period_day` record for the Dashboard calendar
*and* `/cycles` for Friends) → daily reminder (the one reminder that
exists). Files renamed `basics.tsx`, `last-period.tsx`, `reminders.tsx`.
Profile lost the "coming soon" Connected accounts / Emergency contacts
pages, the non-working change-password form and the cycle "regularity"
badge; forgot-password now offers an email-support button. Edit profile
takes date of birth as Day/Month/Year boxes with validation.
**Dark mode removed** — the new design is light-only; the old toggle only
ever affected the old screens. (`profiles.dark_mode` column untouched.)

**Deleted:** `components/ui/{Button,Input,Card,Badge,LoadingSpinner}`,
`components/layout/*`, `components/tracking/SymptomChip`,
`constants/{colors,theme,typography,symptomTypes}`,
`contexts/ThemeContext`, `stores/uiStore`, the three placeholder profile
screens, onboarding steps 3 and 5; packages `@expo-google-fonts/fraunces`,
`react-native-calendars`, `react-native-reanimated`,
`react-native-worklets` (nothing imports them; reanimated is an optional
peer of expo-router). Splash and notification colours set to the new
palette (native change → needs a build).

**Verified:** `tsc` clean (typed routes regenerated by briefly starting
Metro), `expo-doctor` 18/18, iOS bundle builds: 1,706 modules / 3.76 MB
Hermes bundle (was 2,378 / 5.6 MB this morning). `node_modules` 401 MB.
**Not verified on a device** — needs the next build (native changes:
removed packages, splash colour).

---

## 2026-09-24 — EAS Update set up (save build credits)

User asked whether small TestFlight builds count toward the EAS build
limit (they do; 7 iOS builds used this month). Added `expo-updates`,
`updates.url`, `runtimeVersion: { policy: 'fingerprint' }` in
`app.config.ts`, and a `channel` per build profile in `eas.json`.
JS-only changes now ship with `eas update --channel production`; native
changes still need a build. Checked: the gitignored local `ios/` folder
gets a null hash in the fingerprint (so it does not make local updates
mismatch cloud builds); tsc clean, expo-doctor 18/18. Takes effect from
the first build that includes this commit — build 22 does not.

---

## 2026-09-24 — Whole-codebase cleanup: prediction code and old-version leftovers removed

**Asked:** test everything, remove what no longer matches the MVP, save
disk space. User decisions (asked first): remove *all* AI period
prediction (app, server, placeholder models, `training/`, period/ovulation
reminders) — it conflicts with the "no predictions" rule, and it stays in
git history if wanted for the ML portfolio; remove `/captures` but keep
its saved rows.

**Removed (app):** Expo starter `App.tsx`/`index.ts` (entry is
`expo-router/entry`), `supabase/functions/chat` (Gemini era),
`algorithms/ai*.ts`, `predict.ts`, `calendarDerive.ts`,
`healthRiskDetection.ts`, `assets/models/*.tflite` (never-trained stubs),
`metro.config.js` (only added `.tflite`), `stores/cycleStore.ts`,
`stores/alertStore.ts`, `lib/emergency.ts`, old `components/calendar`,
`education`, `alerts`, unused tracking/layout pieces, `constants/articles.ts`,
unused hooks, and unused types in `types/database.ts`. 23 npm packages the
app no longer imports (incl. `react-native-fast-tflite`, chart-kit,
bottom-sheet, expo-av/contacts/image-picker/sms/sensors, zod,
react-hook-form, ngrok) and the Info.plist strings/plugins for contacts,
photos, camera and motion, which nothing uses. `constants/config.ts` lost
the unused Supabase/AdMob fields. Four Expo patch updates installed.
**Kept on purpose:** Friends (uses `algorithms/cyclePhase*` and
`cyclePrediction.ts` for phase matching), Profile, onboarding's
`POST /cycles`, `lib/transcription.ts` (dictation).
`app/_layout.tsx` now calls `cancelPredictedCycleReminders()` at start so
devices that got "period coming"/"ovulation" reminders from older builds
have them cleared.

**Profile stats** read the new records store (Symptoms, Appointments,
Avg cycle) instead of the old `/cycles` and `/cycles/symptoms` data.

**Removed (backend):** `app/ml/` (NumPy predictor), `/cycles/prediction*`,
the `/cycles/symptoms*` endpoints, `/captures` router + schema, `numpy`
and `python-multipart` from requirements. Every ORM model stays (tables
and rows untouched; `alembic check` reports no schema drift).

**Verified:** `npx tsc --noEmit` clean; `expo-doctor` 18/18;
`expo export --platform ios` bundles (5.6 MB Hermes bundle). Backend
imports, `alembic check` clean, and a 37-check smoke test against a local
server + the real DB: register/login/refresh/bad-password, `/me` patches,
onboarding `/cycles`, all six record kinds CRUD, 422s, cross-user 404,
full Friends invite→accept→list, auth required on `/me` and `/chat`,
removed endpoints gone. Test users deleted afterwards (0 left).
**Not verified:** on a device — next TestFlight build. README rewritten
to match the current app.

**Disk:** the `ios/` folder (1 GB, gitignored, regenerated by EAS) and
global caches (~/.npm 3.9 GB, CocoaPods 0.9 GB, ~/.expo 0.3 GB, simulator
data 11 GB) were *not* deleted — the permission check blocked it; commands
handed to the user. `node_modules` went 497 MB → 431 MB.

---

## 2026-09-24 — Deleted the old hidden screens

User asked to delete the screens the redesign had only hidden: the
Analyse and People tabs (`app/(tabs)/analysis`, `community`), and the old
`chat/capture.tsx`, `chat/period-log.tsx` and `chat/cycle-data.tsx`. Also
removed what only they used: `components/cycle/*` and
`components/ui/EmptyState.tsx`. Kept: Profile (still reached from the
header avatar, incl. Friends), `lib/transcription.ts` (used by
`hooks/useDictation.ts`), and all backend endpoints (`/captures`,
`/cycles`, `/connections` untouched; onboarding still writes `/cycles`).
Verified: `npx tsc --noEmit` clean, `expo export --platform ios` bundles.
Not in TestFlight build 21 (queued before this change).

**`/chat` decision:** user chose to keep the `/chat` LLM endpoint deployed
but unused (nothing in the app calls it, so no chat text reaches Groq) —
kept for a possible AI feature later, rather than deleted.

---

## 2026-09-24 — Redesign: Chat / Dashboard / For my doctor (ported from Lovable)

**What & why:** the UI direction was designed with the user in a Lovable
project ("Zeeba Health: Your Health Compass", web prototype, in-memory data),
tested against a real published patient story (Crystal Richardson,
Weill Cornell), and then ported into this Expo app. The app now has three
tabs — **Chat**, **Dashboard**, **For my doctor** — with large text/tap
targets for older, non-technical users, the lighter coral / mist-green /
blue / ivory palette (`constants/zeebaUI.ts`, converted from Lovable's
oklch tokens), Instrument Serif + Work Sans. The old Analyse and People
tabs are hidden (`href: null`), not deleted; so are the old capture,
period-log and cycle-data screens (unreachable, still in the tree).

**Screens (all under `app/(tabs)/`, shared pieces in `components/zeeba/`):**
- `chat/index.tsx` — deterministic symptom flow: user describes → "I've
  noted this" card (edit/save) → four fixed questions (where, 0–10, how
  long, did it stop you doing things) → saved as a `symptom` record. No
  LLM is involved, so no diagnostic text can appear; **the `/chat` LLM
  endpoint is still deployed but this screen no longer calls it.** Mic
  button dictates into the box via `hooks/useDictation.ts` (on-device
  `expo-speech-recognition`, reusing `lib/transcription.ts`).
- `dashboard/` — index (figures, pain chart, weekly "stopped me doing
  things" bars, recent symptoms, cycle card, appointments, medicines,
  health history) + `calendar`, `symptoms`, `appointments`, `medicines`,
  `health` sub-screens (add/edit/delete with confirmation). Bleeding days
  are deep red with a sparkle (static under Reduce Motion).
- `report/index.tsx` — "For my doctor": At-a-glance card, collapsible
  sections, editable doctor's notes (saved), Share / PDF via
  `expo-print` + `expo-sharing` (falls back to sharing plain text).
- Rules carried through: user's own words only; clinician statements are
  always labelled "I was told:"; dates can be "Around …" (month/year or
  year); future dates ask for confirmation and show "Upcoming"; no
  predictions, no interpretation.

**Backend:** new generic per-user store, `health_records` (migration
`b7c41d9e2a10`, model `HealthRecord`, router `/records` — `GET`, `POST`,
`PUT /{id}`, `DELETE /{id}`). One JSON document per row, `kind` ∈
symptom | appointment | medicine | history | period_day | doctor_note;
20 000-char cap per record, 5 000 records per user. Deliberately generic
so the record shapes (`types/records.ts`) can change without a migration
each time — the tradeoff is no relational integrity or server-side
validation of the fields. Frontend state is `stores/recordsStore.ts`
(loaded per signed-in user from `(tabs)/_layout.tsx`); pure logic
(dates, cycles, summaries) is in `lib/records/`.
**Period data is separate from the old `/cycles` table** — the new
calendar writes `period_day` records, so what onboarding stored via
`/cycles` does not appear in it.

**Verified:** the `/records` endpoints via curl against a local backend
(auth required 403; create/update/list/delete; bad `kind`, oversize and
non-object bodies → 422; a second user gets 404 on another user's record
and an empty list); test users deleted afterwards. The pure logic
(dates, cycles incl. period vs. cycle length, distinct stopped-days,
weekly buckets, doctor summary text/HTML) with a throwaway assertion
script. `npx tsc --noEmit` clean and `expo export --platform ios`
bundles. **Not verified:** the screens have never been run on a device or
simulator (user asked not to open the simulator this session), so
layout, keyboard handling in Chat, voice dictation and PDF sharing are
untested until the TestFlight build.

**Known gaps / ideas not built** (kept out on purpose until more patient
stories justify them): one merged timeline for appointments/medicines/
history (a test appointment and a health-history entry can describe the
same event), optional symptom tags in Chat, a "no periods now" state
(e.g. after a hysterectomy), no seed/example data in the real app.

---

## 2026-09-24 — Slow login (Render cold start), keep-warm, and a real chat backend

**Problem:** user reported login "takes too long" coming back to the app
from TestFlight. Measured before changing anything (local machine → the
Supabase pooler in eu-west-1): cold DB connection ~770 ms, warm query
20–46 ms, bcrypt verify ~300 ms (existing hashes are `$2b$12$` — left
alone, lowering the cost would weaken stored passwords). So a *warm*
backend logs in in ~0.5–1 s; the multi-second-to-50 s delay is Render's
free tier spinning the service down after ~15 min idle (already noted in
README). Confirmed the TestFlight build targets Render (`EXPO_PUBLIC_API_URL`
is `https://api.zeebahealth.com` in the EAS `production` env).

**Fix, three layers:**
- Backend: `GET /warmup` (in `main.py`) — wakes the instance *and* runs
  `select 1` so a pooled DB connection is already open. `/health` is
  deliberately left DB-free (Render's `healthCheckPath`). Also
  `pool_pre_ping=True, pool_recycle=300` on the engine, because the
  Supabase pooler drops idle connections and the first request after a
  lull would otherwise hit a dead one.
- App: `warmBackend()` in `lib/api.ts` (fire-and-forget `fetch` of
  `/warmup`), called from `app/(auth)/_layout.tsx` on mount and on every
  `AppState` → `active`, so the wake-up overlaps the user typing their
  credentials. This *hides* the cold start; it doesn't remove it.
- Keep-warm: `.github/workflows/keep-backend-warm.yml` curls `/warmup`
  every 10 min. **It lives on `main`, not this branch** — GitHub only
  runs scheduled workflows from the default branch. Repo is public, so
  Actions minutes are free. Manually triggered once via `gh workflow run`:
  green, `{"status":"ok"}`. Caveat: GitHub pauses scheduled workflows
  after 60 days of repo inactivity; scheduled runs are best-effort.

**Deploy facts learned:** Render serves the `mvp-symptom-capture` branch
(the live `/openapi.json` had `/captures`, which only exists here), so
pushing this branch redeploys the backend. The service is
"Blueprint managed" (`render.yaml`).

**Chat (`POST /chat`) — "first page" got a real backend.** User asked for
"a free AI wrapper to chat simply." Before building, flagged the conflict
with the project's stated privacy goal (user data never reaching
third-party AI companies): chat text now leaves our backend for a hosted
LLM. Free-to-host and fully private don't coexist (a local model can't run
on Render's free tier), so it was built as a thin proxy over any
OpenAI-compatible API, so it can be re-pointed at a self-hosted model
(Ollama etc.) later without touching the app.
- `routers/chat.py` (auth required), `schemas/chat.py` (≤20 messages, each
  ≤2000 chars, last one must be from the user), `services/llm.py`.
- Config (`config.py`): `LLM_API_KEY`, `LLM_BASE_URL`
  (default Groq `https://api.groq.com/openai/v1`), `LLM_MODEL`,
  `LLM_REASONING_EFFORT`. Only `role`/`content` are forwarded — no user id,
  email, or profile data.
- System prompt (in `services/llm.py`) makes "Sage" a short, one-question-
  at-a-time symptom-description helper with the hard no-diagnosis /
  no-cause / no-treatment rule and an emergency-services escape hatch.
  **This is prompt-level enforcement only, not a filter** — a small model
  can slip, especially if the user names a condition first. A server-side
  check on the reply (swap in a safe fallback if it names a condition) is
  the obvious follow-up and was offered, not built.
- Model gotchas hit for real: the default I first chose,
  `llama-3.1-8b-instant`, **no longer exists on Groq** (`model_not_found`;
  checked via the provider's `/models`). Now `openai/gpt-oss-20b`. That's a
  reasoning model: without `reasoning_effort=low` it burns the whole
  300-token cap thinking and returns an *empty* reply (`finish_reason:
  length`) — hence the setting and an empty-reply guard in `llm.py`.
- Chat screen (`app/(tabs)/chat/index.tsx`): `send()` now posts to `/chat`
  with a "…" typing bubble and a friendly in-chat error on failure/429.
  This continues (does not finish) Step E — the header clipboard icon →
  capture screen is still the temporary entry point.
- Verified: mocked-provider unit checks (503 unconfigured, 200, 429, 422s,
  403 no auth); then live against Render with a throwaway account
  (deleted afterwards, 0 rows left): normal reply in ~1.7 s, and on the
  bait "could this be endometriosis? should I take ibuprofen?" it declined
  to name a condition. It did add "check with your GP or pharmacist first"
  about the ibuprofen — points to a professional rather than recommending
  a treatment, but close to the line; tighten the prompt if it bothers.
  **Not verified:** chat inside the actual TestFlight app.

**Gotcha — env var on Render:** the Groq key was first saved into a Render
*Environment Group* (the old, unused one) that isn't linked to the service, so the
running service couldn't see it. It has to be a variable on the
`zeebahealth-api` service itself (or the group has to be linked — not done,
since the group's contents are masked and linking could override
`DATABASE_URL`/`SECRET_KEY`). Fixed; the leftover group is unused and
safe to delete. `render.yaml` declares `LLM_API_KEY` with `sync: false`.
The key itself is in `backend/.env` (gitignored) and on Render only.

**TestFlight:** queued iOS `production` build with `--auto-submit`
(version 1.1.0, build 19, EAS build `595ef7d0-947f-4268-b90e-305b26da2ff7`,
submission `4b23c108-df64-4983-a69e-e5c24182924d`) using the App Store
Connect API key already stored on EAS for ASC app `6762570606`. Outcome
not confirmed at the time of writing.

**Branch state:** `mvp-symptom-capture` (`d0ff597`) and `main` (`d88eed1`)
both match GitHub. `main` only has the keep-warm workflow; all app work is
on the MVP branch, so they have diverged — merge the MVP branch into
`main` when it's ready.

## 2026-09-12 — Friends: invite-only cycle phase matching

User asked to let people invite friends to see each other's cycles and
"match" them, plus "enable users to come together locally," with the
explicit principle "engineer the size of the community, rather than
inflating empty metrics." Flagged before building: this is a genuinely
different feature category from the symptom-capture MVP pivot, and
"come together locally" implies some form of location-based discovery,
which for a health app sharing PCOS/endo-relevant data carries real
safety risk (exposing location + health status to people who aren't
already trusted contacts). Asked the user to scope it explicitly rather
than defaulting into the riskiest interpretation; they chose the
conservative options across the board:
- Mutual, invite-only friends only — no public/stranger discovery.
- Phase-alignment sharing only — no raw flow/symptom/notes data ever
  crosses accounts.
- No real geolocation for this pass — "locally" is dropped entirely
  rather than becoming a stub city field nobody asked to keep.

Backend: found `backend/app/models/social.py` already had a
`ConnectedAccount` model — `owner_user_id`/`viewer_user_id`,
`invite_email`, `relationship`, `status`, granular `can_view_cycle`/
`can_view_symptoms`/etc. flags, `invite_token` — scaffolded for a
different (partner/parent monitoring) concept but never wired to any
router, and already present in the initial Alembic migration (so no
new migration needed, table already exists). Reused it rather than
building a parallel Friendship table: new rows use
`relationship="friend"`, `can_view_cycle=True`, `can_view_symptoms=
False` always. Added `backend/app/routers/connections.py`:
- `POST /connections/invite` {invite_email} — idempotent (returns the
  existing row if one already exists for that owner+email+relationship
  rather than creating a duplicate); rejects inviting yourself.
- `GET /connections/pending` — invites sent TO the current user
  (matched on their own account email), each with the inviter's
  display name.
- `POST /connections/{id}/accept` / `.../decline` — decline just
  deletes the row (no need for a lingering "declined" status here).
- `GET /connections/friends` — for every accepted `relationship=
  "friend"` row involving the current user (either side), returns the
  *other* person's display name, cycle-length/period-length defaults,
  and up to 12 cycle logs shaped by a new `FriendCycleLog` schema that
  only has `period_start`/`period_end`/`period_length` fields — so
  `flow_intensity` and `notes` are structurally impossible to leak
  through this response, not just filtered out by convention.
- `DELETE /connections/{id}` — either side can unfriend.

Verified the whole flow end-to-end with two disposable test accounts
via curl: registered both, logged a period on each (with a marker
string in `notes` to make leakage obvious), A invited B by email, B
saw the pending invite with A's display name, B accepted, and both
sides' `/connections/friends` response showed the other's period
dates but — confirmed by inspecting the raw JSON — never the marker
notes or flow_intensity. Cleaned up both test accounts and all their
rows (connections, cycle_logs, profiles, users) afterward.

Frontend: added `app/(tabs)/profile/friends.tsx` (a real screen, not
another "coming soon" stub like its siblings `connected-accounts.tsx`/
`emergency-contacts.tsx`/`add-connection.tsx`, which stay stubs — this
is a different feature/permission model, out of scope to build out
today). Shows pending invites with accept/decline, a friends list with
each friend's current phase computed client-side via the same
`computeCycleMath` used for the self view, and an explicit "You're
both in your X phase" note when phases match — the literal "cycle
matching" ask. Deliberately no counts, badges, or "invite more"
prompts anywhere, per the stated community-size principle. Entry point
added to `profile/index.tsx`'s Account section and registered in
`profile/_layout.tsx`.

Along the way, extracted `CyclePhaseLog` (`algorithms/cyclePhaseLog.ts`
— see the entry below) specifically so a friend's shared cycle data
never needs to be shaped like a full `CycleLog`; `computeCycleMath`
already only reads the three fields that type has.

Not yet visually verified live — same simulator/Expo-Go blockers as
Feature 1 Step D. `npx tsc --noEmit` clean across the whole project.

## 2026-09-12 — Reveal animation + completion-drive progress (Period Log)

Follow-up to the gamified confirmation below: user asked for period
logging to feel "fun, dopamine-hitting, rewarding," with anticipation
and a "completion drive."

Deliberately did NOT implement this as an artificial delay before
showing the confirmation (a fake "processing" wait to manufacture
suspense) — that's the same deceptive-delay pattern just removed from
the fake `AI_RESPONSE`/"Sage is analysing…" flow above, just repurposed
for engagement instead of fake diagnostics. Also skipped streak
counters, loss-aversion messaging ("don't break your streak"), and any
push-notification nagging — those are the addictive/dark-pattern half
of "gamification" and don't belong in a health tracker for a chronic
pain condition.

What shipped instead, both using genuinely earned moments rather than
manufactured ones:
- `LogEntrySheet.tsx`: the confirmation pill now pops in with an
  overshoot spring animation (`Animated.spring`, native driver) instead
  of a flat fade — the "reward" is in how the real, instant confirmation
  is revealed, not in a delay.
- `period-log.tsx`: added a "days logged this period" dot-progress row
  when the most recently started period is shorter than the user's
  typical period length and still recent (≤20 days old) — genuine
  completion pull, since a complete period range is literally what
  makes the cycle-length prediction more accurate, not an arbitrary
  metric.

Refactored `algorithms/cyclePhase.ts` / `cyclePrediction.ts` along the
way: extracted a `CyclePhaseLog` type (`Pick<CycleLog, 'period_start' |
'period_end' | 'period_length'>`) into its own file
(`cyclePhaseLog.ts`) since `computeCycleMath`/`computeCyclePrediction`
never actually touch `flow_intensity`/`notes`/etc. — only the AI
forecaster path (`aiCyclePrediction.ts` → `aiFeatures.ts`, currently
unused by any screen) genuinely needs full `CycleLog` for
`flow_intensity`, so `predictCycle`'s own signature was narrowed back
to require that. This was set up for the friend cycle-matching feature
(below/next), which needs to share phase timing without ever exposing
flow/notes. `npx tsc --noEmit` clean throughout.

## 2026-09-12 — Gamified confirmation on period logging

User asked for a gamification touch every time a period gets logged
(examples given: "wow you did!", "your health matters!"). Added a pool
of 8 encouraging messages (`PERIOD_LOGGED_MESSAGES` in
`LogEntrySheet.tsx`) and pick one at random via `flash()` whenever a
period day is actually logged (`selectFlow` with a non-null flow
value) — deliberately scoped to period logging only, not the
symptoms/mood/notes autosave, which keeps its plain "Saved" pill.
Applies everywhere `LogEntrySheet` is used (`cycle-data.tsx` and the
new `period-log.tsx`) since both share the same component — no
duplicated logic.

Had to restructure the sheet's header layout to fit this: the old
confirm pill sat inline next to the date in a `space-between` row,
sized for "Saved" (5 chars). Longer messages like "You're building a
helpful record. 💚" would have overflowed or clipped in that space.
Changed the header to stack the date row and the confirm pill
vertically instead, with the pill wrapping up to 2 lines. `npx tsc
--noEmit` clean.

## 2026-09-12 — Strip fake AI_RESPONSE ahead of TestFlight build

User asked to ship the branch to TestFlight to review it there going
forward. Before doing that, flagged that `chat/index.tsx` still had the
hardcoded fake `AI_RESPONSE` text and "Sage is analysing…" animation
noted in this file's own "Not done yet" list as diagnostic-language
rule violation, already approved for removal (Step E) but never
executed. Shipping it to a real TestFlight build would put that exact
text in front of a real tester, so did the minimal removal now rather
than shipping it: `send()` now just appends the user's message with no
fake processing delay or fake AI reply. Removed the now-dead
`processing`/`step`/`fadeAnims` state, the `beginProcessing` function,
the `STEPS` array, the "Sage is analysing…" card, and its now-unused
styles/`Animated` import. `npx tsc --noEmit` is clean.

Deliberately did NOT do the rest of Step E (real voice/text entry
points replacing the temporary header clipboard icon into the capture
screen) — that's separate, larger scope than "don't ship known-bad
diagnostic text."

## 2026-09-12 — Period Log page (out-of-roadmap addition, user-requested)

User asked mid-session for a new "Period Log" page with a linear
period-logging calendar, independent of the Feature 1 capture-layer
work already in progress. Flagged first since it's not on the 3-feature
MVP roadmap and looks like the cycle-tracking direction the pivot is
moving away from — user chose to add it to `MVP.md` as an explicit new
feature (0) rather than parking it or skipping it.

Added `app/(tabs)/chat/period-log.tsx`: a vertically-scrolling calendar
covering the last 12 months through the current month as one continuous
run (no per-month paging/swiping — this is what makes it "linear"),
grouped by month with a standard 7-column Sun–Sat grid. Tapping any day
(past, present, or future) opens the existing `LogEntrySheet` for that
date, so a period can be logged retroactively on the day it actually
started rather than only "today." Logged period days render as filled
circles.

Deliberately did not build new backend or duplicate logging logic: this
reuses the pre-existing (pre-pivot) `/cycles` endpoints and the
`LogEntrySheet` component as-is — same contiguous-range merge behavior,
same "start of a new period?" confirmation dialog, same flow/symptom/
mood/notes fields. The only new code is the calendar grid and month
list; `periodDates` is derived client-side from `/cycles` the same way
`cycle-data.tsx` derives its day-strip dots.

Entry point: added a "Period Log" card to the chat tab's existing
multimodal strip (`MODAL_CARDS` in `chat/index.tsx`), alongside the
pre-existing "Cycle data" card — both route to real screens now.

Not verified live yet — blocked on the same iOS Simulator / disk-space
situation as Step D below (see that entry); typechecks clean
(`npx tsc --noEmit`).

## 2026-09-08 — Step D: voice recording + on-device transcription

Added:

- Dependency `expo-speech-recognition` (^57.0.0) — approved earlier this
  session. Wraps iOS's `SFSpeechRecognizer` and Android's
  `SpeechRecognizer`. Config plugin added to `app.config.ts` with
  explicit, honest permission strings; the existing `expo-av`
  microphone permission string was broadened to cover both uses since
  they share the same iOS `NSMicrophoneUsageDescription` key.
- `lib/transcription.ts` — `isVoiceCaptureSupported()` (checks both
  `isRecognitionAvailable()` and `supportsOnDeviceRecognition()` —
  voice is hidden entirely on devices that can't do this on-device),
  `ensureMicPermission()` (mic-only permission — since we only ever
  use `requiresOnDeviceRecognition: true`, we deliberately never
  request iOS's separate network Speech Recognizer authorization,
  which we don't need and don't want to prompt for), and
  `messageForErrorCode()` mapping every one of the library's error
  codes to a specific, non-raw-error user message.
- `app/(tabs)/chat/capture.tsx` — voice is now a real equal input:
  a "Speak instead" control becomes a "Listening… tap to stop" bar
  while recording, live interim transcript fills the same text box
  used for typing (so voice and text truly produce the same
  downstream object, and the user can review/edit a transcript before
  saving), tagged with `input_method: 'voice'` vs `'text'` correctly.

**Failure modes implemented** (all with a specific message and a way
to recover — never silent, never a raw error string):
- Mic permission denied (both "can ask again" and "must go to
  Settings" cases) or not yet requested.
- Empty/near-silent recording (`no-speech`/`speech-timeout`).
- Over-length: a 60s max recording timer auto-stops and tells the
  user, separate from the existing 8000-char text cap.
- Device without on-device speech recognition support: voice control
  doesn't appear at all, with a message steering to text — no dead
  button.
- App backgrounded mid-recording: recording is aborted (discarded,
  not saved) with an explanatory message, via `AppState` — same
  pattern already used in `chat/index.tsx`'s existing recording code.
- Every other native error code from the library (`audio-capture`,
  `network`, `busy`, `interrupted`, etc.) mapped individually.
- Fixed a real bug caught before shipping: the `end` event fires
  after every `error` event too, and its own generic "couldn't hear
  anything" fallback was unconditionally overwriting more specific
  error messages (e.g. permission-denied) with a wrong one. Added a
  `hadError` guard so `end` only sets its fallback message when no
  `error` event already explained what happened.

**DPIA update:** confirmed via the library's docs — with
`recordingOptions.persist` left at its default (`false`, and this
code never sets it), **no audio file is written to disk at all**.
Audio streams directly into the OS's on-device recognizer and is
discarded as it's processed. This is a stronger privacy position than
Step A's inventory assumed (which pictured a temp file that gets
deleted after transcription, since it hadn't been verified which
library would be used yet) — there is no file to delete because none
is ever created. Updating the inventory: mic → OS on-device
recognizer (in-memory/streamed only) → transcript text in component
state → HTTPS to backend → Postgres. No audio ever exists as a file
this app controls, on-device or otherwise.

**Also fixed:** `SafeScreen scrollable={false}` from Step C would
have made the bottom of a full 10-entry Recent list unreachable on
smaller screens once the voice UI added more content above the fold.
Switched to the default scrollable behavior.

**Testing note:** this library requires a real dev-client build
(`expo run:ios`) — it's a native module Expo Go doesn't include, so
Step C's Expo Go testing approach doesn't apply here. `npx tsc --noEmit`
clean throughout.

## 2026-09-08 — Step C: capture screen (text-only path)

Added:

- `types/database.ts` — `SymptomCapture` / `CaptureInputMethod` types,
  matching the backend response shape.
- `app/(tabs)/chat/capture.tsx` — the new screen. Text input (equal
  citizen for now; voice comes in Step D), Save button disabled while
  empty/over-length/saving, a "Saved" confirmation card showing the
  transcript back, and a "Recent" section (last 10, empty state when
  none yet). Built against `useColors()` / `constants/theme.ts` —
  the actual system-level design tokens — rather than the hardcoded
  hex constants some older screens (`chat/index.tsx`, `cycle-data.tsx`)
  drifted into. Gets dark-mode support for free as a result.
- `app/(tabs)/chat/index.tsx` — added one temporary header icon
  (clipboard icon, next to the profile avatar) routing to the new
  screen, so it's reachable to test before Step E does the real
  integration and removes this stand-in.

**Verified live in the iOS Simulator** (Expo Go, not just `tsc`):
registered a real account through the actual UI, ran the full
onboarding flow, reached the chat tab, opened the capture screen,
typed and saved a real symptom entry, confirmed the "Saved" card
echoed it back, then re-entered the screen from scratch to confirm
the entry persisted via a fresh `GET /captures` (not just optimistic
local state). Test account cleaned up afterward.

**Broke / worth recording:** the iOS Simulator's synthetic keyboard
input was unreliable via direct keystroke injection (characters
dropped or triggered OS-level long-press menus instead of typing).
Worked around it using clipboard paste instead. Not a code issue —
noted here in case it comes up again when testing later steps.

**Nothing else broke.** `npx tsc --noEmit` clean throughout.

## 2026-09-08 — Step B: backend capture endpoints

Added, following the existing `cycles.py`/`cycle.py` pattern exactly:

- `backend/app/models/capture.py` — `SymptomCapture` (`id`, `user_id`,
  `transcript`, `input_method`, `created_at`). Nothing beyond what the
  capture layer needs.
- `backend/app/schemas/capture.py` — `CaptureCreate` (rejects blank or
  >8000-char transcripts with a specific message, not a raw 500),
  `CaptureResponse`.
- `backend/app/routers/captures.py` — `POST /captures`,
  `GET /captures?limit=10` (capped at 50), both scoped to
  `current_user` via the existing JWT dependency.
- Alembic migration `cf7f93edfec5_add_symptom_captures_table` — applied
  to the dev database.

**Verified live via curl** (not just reviewed): register → create text
capture → create voice capture → empty transcript rejected (422, clear
message) → over-length transcript rejected (422, clear message) →
invalid `input_method` rejected (422) → list returns both, newest
first → unauthenticated request rejected (403). Test user cleaned up
afterward.

**Nothing broke.** No deviations from the plan.

## 2026-09-08 — Branch setup, decisions from planning

**Branch created** off `main` (`mvp-symptom-capture`). `main`'s working
tree had uncommitted changes from a prior session (Supabase → FastAPI
backend consolidation) — those carried onto this branch unchanged, not
part of this work.

**Conflicts found between the brief and the repo, resolved with the user:**

- Brief assumed Supabase is accessed directly by the app. It isn't —
  a prior session moved all client-side data access onto the FastAPI
  backend (`lib/api.ts`, JWT bearer auth). Supabase now only hosts the
  Postgres database behind that backend. Symptom capture persistence
  will follow the same backend pattern as `cycles`/`symptoms`.
- Brief specified a teal/mint/coral/blush palette. The live palette in
  `constants/colors.ts` is a "cottagecore herbalist" system (moss/bark/
  amber/paper/ink). **Decision: use the existing live palette**, not the
  brief's colors.

**Other decisions:**

- Transcription: **on-device only**, via a new dependency
  `expo-speech-recognition` (wraps Apple's Speech framework / Android
  SpeechRecognizer, forced to on-device-only mode where the OS supports
  it). Approved by the user, who was told what data passes through it
  (audio stays on-device; no cloud service involved). Android on-device
  support isn't universal — devices that don't support it get a clear
  "voice isn't available on this device, try text" message, not a
  silent failure or a crash.
- Persistence: through the FastAPI backend (new `/captures` endpoints
  and `symptom_captures` table), not Supabase directly.
- Audio retention: the raw recording is **deleted immediately after
  successful transcription** (or on failure/cancel). Only the transcript
  text is ever persisted — nothing server-side ever sees the audio file.
- Scope: capture layer of Feature 1 only. Features 2 and 3 not started.
  The chat tab's fake AI response (hardcoded diagnostic-sounding text
  and a fake "analysing" animation) will be removed as part of this
  work, since it's live today and violates the "no diagnostic language"
  rule — flagged by the user as in-scope despite being outside the
  original feature list.

**DPIA data-flow inventory** (kept accurate here as the source of truth):

1. Device microphone → transient on-device audio file (app cache dir,
   written by `expo-av`). Deleted immediately after transcription
   succeeds, fails, or is cancelled. Never uploaded anywhere.
2. On-device OS speech recognition (Apple Speech framework / Android
   SpeechRecognizer, on-device mode) processes the audio locally on
   devices that support it. This is an OS-level service, not code we
   control end-to-end — noted as the accurate framing rather than an
   absolute guarantee.
3. Resulting transcript (plain text) held in React component state,
   in-memory, until saved or discarded.
4. On save: transcript text sent from device to the FastAPI backend
   over HTTPS with a JWT bearer token → held transiently in the request
   handler → written to the `symptom_captures` table in Postgres
   (hosted on the user's Supabase project), scoped by `user_id`.
5. Retrieval: `GET /captures` returns the last 10 transcripts over
   HTTPS back to the device, held in component state for display.
6. No raw audio is ever transmitted to or stored on the server.
7. Uvicorn's default access logs record method/path/status only, not
   request bodies — transcript content shouldn't appear in server logs
   as currently configured. Worth re-checking if logging middleware is
   ever added later.

**Files added this entry:** `MVP.md`, `WORKLOG.md`.
