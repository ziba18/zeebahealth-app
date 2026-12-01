# Zeeba Health — Codebase & Production Review

**Date:** 30 Nov 2026  
**Branch reviewed:** `main` (includes merged `design/chatgpt-neutral`)  
**Stack:** Expo SDK 58 · React Native 0.88 · React 19 · TypeScript (strict) · FastAPI · Postgres (Supabase London)

---

## Verdict: is it ready for production?

**No — not ready to ship to the App Store yet.**

The core product loop (record → evidence → doctor PDF) is substantially built, with UK-oriented consent, offline cache, and London hosting in place. What blocks a production launch is mostly **process and polish**, not missing pillars:

| Gate | Status |
|---|---|
| Record · Prove · Reach loop | Built |
| Consent before health data | Built (`CONSENT_VERSION` = `2026-12`) |
| Chat / Friends / analytics | Correctly **off** for launch |
| Owner Expo Go check of every page | **Required, not complete** |
| Real-device / TestFlight validation of latest UI | Incomplete |
| App Store screenshots, privacy labels, demo account | Incomplete (`store/APP_STORE.md`) |
| Owner-only legal (ICO, DPIA sign-off, processor agreements) | Incomplete |
| Remove `APPLE_ALLOW_EXPO_GO` before launch | Still required |
| Paid plan / purchase screen | Server only; no in-app paywall |
| Localization | **None** (English only) |
| Planned launch | Early 2027 (UK) |

**Bottom line:** treat this as a strong pre-launch MVP codebase, not a production release candidate.

---

## 1. Project structure

```
zeebahealth-app/
├── app/                     # Expo Router screens (file-based)
│   ├── (auth)/              # Welcome → sign-in → consent → onboarding
│   ├── (tabs)/
│   │   ├── today/           # Record (pain / symptoms / bleeding)
│   │   ├── timeline/        # Evidence (list, calendar, period tracker)
│   │   ├── doctor/          # For my doctor (report + PDF)
│   │   └── profile/         # Account, records, tools, settings
│   ├── art-lab.tsx          # Preview-only (redirects in release)
│   ├── wren-lab.tsx         # Preview-only
│   └── clinic-mock.tsx      # Preview-only desktop mock
├── components/
│   ├── auth/                # Auth shells, social buttons, legal links
│   ├── ui/                  # Icon set
│   └── zeeba/               # Product UI (kit, capture, doctor, period, …)
├── constants/               # Config, design tokens, data-location copy
├── lib/                     # API, offline, auth routing, records math, features
├── stores/                  # Zustand: auth, records, chat
├── hooks/                   # Auth bootstrap
├── algorithms/              # Legacy cycle helpers (Friends path only)
├── backend/                 # FastAPI + Alembic + tests
├── assets/                  # Wren, body map, icons, splash
├── design/                  # Brand / handover / kit docs (not shipped)
├── docs/compliance/         # DPIA draft
├── store/                   # App Store listing copy
└── support-site/            # Support pages helper
```

### Navigation model

| Tab (user-facing) | Route folder | Pillar |
|---|---|---|
| Today | `app/(tabs)/today/` | Record |
| Evidence | `app/(tabs)/timeline/` | Prove |
| For my doctor | `app/(tabs)/doctor/` | Reach |
| Profile (hidden tab) | `app/(tabs)/profile/` | Account / tools |

Profile is reached from the avatar (`HeaderAvatar`), not the tab bar (`components/zeeba/MainTabBar.tsx`).

### State & data flow

| Layer | Files | Role |
|---|---|---|
| Auth session | `stores/authStore.ts`, `hooks/useAuth.ts`, `lib/authRouting.ts` | Sign-in, consent gate, routing |
| Health records | `stores/recordsStore.ts`, `lib/api.ts` | Load / save / delete `/records` |
| Offline | `lib/offlineCache.ts`, `lib/outbox.ts` | Local copy + queued symptom saves |
| Capture UI state | `lib/captureStore.ts` | Opens `CaptureSheet` from anywhere |
| Feature flags | `lib/features.ts` | `CHAT_ENABLED`, `FRIENDS_ENABLED` |
| Design tokens | `constants/zeebaUI.ts` | Colours, type, spacing, light-only |

---

## 2. Features and related files

### 2.1 Auth, consent, onboarding

| Feature | Screens / key files |
|---|---|
| Welcome / intro | `app/(auth)/welcome.tsx`, `intro.tsx` |
| Email register / login / forgot password | `register.tsx`, `login.tsx`, `forgot-password.tsx` |
| Apple / Google | `components/auth/SocialAuthButtons.tsx`, `lib/socialAuth.ts`, backend `routers/auth.py` |
| Email verify | `app/(auth)/verify-email.tsx`, backend `services/email_codes.py` |
| Health consent | `app/(auth)/consent.tsx`, `constants/config.ts` (`CONSENT_VERSION`), backend consent endpoint |
| Post-sign-in routing | `lib/authRouting.ts` → verify → consent → onboarding → Today |
| Onboarding | `onboarding/name.tsx`, `basics.tsx` (focus areas), `last-period.tsx` (“Do you have periods?”), `reminders.tsx`, `ready.tsx` |
| Focus topics (on device) | `lib/focus.ts` |
| App lock (Face ID) | `lib/appLock.ts`, Profile switch |

### 2.2 Today — symptom capture (Record)

| Feature | Files |
|---|---|
| Today home + Wren greeting | `app/(tabs)/today/index.tsx`, `components/zeeba/Wren.tsx`, `motion.tsx` |
| Check-in / rough day / chips | `components/zeeba/capture/TodayCards.tsx` |
| Capture sheet (voice / type) | `CaptureSheet.tsx`, `FollowUp.tsx`, `MicButton.tsx`, `Waveform.tsx` |
| Body map (49 regions) | `BodyMap.tsx`, `ZoneEditor.tsx`, `lib/records/bodyMapData.ts`, `assets/bodymap/` |
| Pain scale | `kit-parts/PainSlider.tsx`, `severity.tsx` |
| Save moment / flight to Doctor | `saveMoment.ts`, `SaveFlight.tsx` |
| Bleeding from Today | `LogBleedingSheet.tsx` |
| Voice (on-device) | `lib/transcription.ts`, `lib/speechModule.ts` |
| Milestones / first-run tour | `lib/milestones.ts`, `guide/TourOverlay.tsx`, `MilestoneCelebration.tsx` |
| Chat (off in launch) | `app/(tabs)/today/chat.tsx`, `components/zeeba/chat/*`, `lib/features.ts` |

### 2.3 Evidence — timeline & calendar (Prove)

| Feature | Files |
|---|---|
| Evidence hub | `app/(tabs)/timeline/index.tsx` |
| Month calendar | `timeline/MonthCalendar.tsx`, `DaySheet.tsx` |
| Entry list / detail | `EntryCard.tsx`, `EntryDetail.tsx`, `app/.../entry/[id].tsx` |
| Bleeding / period run | `BleedingDetail.tsx`, `PeriodRun.tsx`, routes under `timeline/bleeding/`, `period/` |
| Patterns (descriptive only) | `PatternsView.tsx`, `lib/records/patterns.ts` |
| Feed / navigation helpers | `timeline/feed.ts`, `navigation.ts`, `session.ts` |

### 2.4 Period tracker (optional tool)

| Feature | Files |
|---|---|
| On/off (phone only) | `lib/periodTool.ts` |
| Tracker UI + cycle ring | `components/zeeba/period/PeriodTracker.tsx`, `CycleRing.tsx`, `periods.ts` |
| Route | `app/(tabs)/timeline/period-tracker.tsx` |
| Entry points | Profile → Tools; Evidence → Calendar (when on) |

Writes the same `period_day` records as “Add bleeding”. No next-period / fertile / “regular” predictions (by product rule).

### 2.5 For my doctor (Reach)

| Feature | Files |
|---|---|
| Report dashboard | `app/(tabs)/doctor/index.tsx`, `ReportDashboard.tsx` |
| Summary model (single source of truth) | `lib/records/summary.ts` |
| PDF / share / print | `doctor/share.ts`, `DocumentView.tsx`, `DocumentPreview.tsx` |
| Show on screen | `app/(tabs)/doctor/show.tsx` |
| Agenda editor | `AgendaEditor.tsx` |
| Heat strip | `HeatStrip.tsx` |
| Fixed reading pages | `app/(tabs)/doctor/learn/[page].tsx`, `lib/learn/pages.ts`, `questions.tsx` |

Evidence pack glance tiles (days off work/study, plans cancelled, sleep, treatments, appointments) live in the summary/report layer — counts of her ticks only, no scores.

### 2.6 Profile & records

| Feature | Files |
|---|---|
| Profile home | `app/(tabs)/profile/index.tsx` |
| Edit profile / settings | `edit-profile.tsx`, `settings.tsx` |
| Medicines / appointments / history | `records/[kind]/`, `components/zeeba/records/*`, `recordKinds.ts` |
| Friends (off) | `friends.tsx` + `FRIENDS_ENABLED = false` |
| Delete account / sign out | Profile + `stores/authStore.ts` |

### 2.7 Backend API

| Area | Files |
|---|---|
| App entry | `backend/app/main.py` |
| Auth / profiles / records | `routers/auth.py`, `profiles.py`, `records.py` |
| Legal pages | `routers/legal.py` (`/privacy`, `/terms`) |
| Chat (deployed, unused in launch app) | `routers/chat.py`, `services/llm.py`, `output_guard.py` |
| Friends | `routers/connections.py` (+ server `FRIENDS_ENABLED`) |
| Billing foundation | `routers/billing.py`, `services/billing.py`, model `entitlements` |
| Basket Buddy (separate app) | `routers/basket_buddy.py` — keep Render up for old builds |
| Migrations | `backend/alembic/versions/` |
| Tests | `backend/tests/` (~37 test modules) |

### 2.8 Intentionally off / incomplete for launch

| Switch | Where | Notes |
|---|---|---|
| Chat | `lib/features.ts` | Needs processor agreement, consent line, privacy label |
| Friends | `lib/features.ts` + server | Email-invite matching + cycle phase; not launch-safe |
| Analytics | `lib/analytics.ts` | No-op stub; Mixpanel removed |
| Billing UI | none in app | RevenueCat server ready; no purchase screen |
| Design preview | `lib/preview/flag.ts` | `__DEV__` + env only; cannot ship login-free |

---

## 3. Theme and localization

### Theme — yes

| Aspect | Detail |
|---|---|
| Token file | `constants/zeebaUI.ts` |
| Kit | `components/zeeba/kit.tsx` + `kit-parts/*` |
| Brand docs | `design/BRAND.md`, `design/KIT.md`, `design/HANDOVER.md` |
| Current look | ChatGPT-style **neutral light**: white canvas, near-black ink, grey fills; colour reserved for data (pain, bleeding, saved, errors) |
| Dark mode | Palettes exist (`palettes.dark`) but **`DARK_MODE_ENABLED = false`**; `app.config.ts` `userInterfaceStyle: 'light'` |
| Dynamic colours | iOS `DynamicColorIOS` when dark is re-enabled; Android historically light-only when dynamic pairs are used |
| Type | Apple system faces on iOS; web uses loaded stand-ins (`lib/webFonts*.ts`) |
| Mascot | Knitted Wren everywhere except Doctor tab / PDF (`components/zeeba/Wren.tsx`) |

### Localization — no

| Check | Result |
|---|---|
| `i18n` / `i18next` / `expo-localization` | **Not present** |
| Locale folders / translation JSON | **None** |
| Copy | Hardcoded English (UK-oriented) throughout screens and kit |
| Dates / numbers | Custom helpers in `lib/records/dates.ts`, `format.ts` — English month names, not `Intl` locale packs |

For production UK launch this is acceptable if the App Store language stays English (U.K.). Multi-language support would be a later version (string extraction + locale files + date formatting).

---

## 4. Issues to fix for the next version (with files)

Prioritised for a post-Expo-Go / pre-TestFlight pass.

### P0 — launch / compliance / safety

| Issue | Related files |
|---|---|
| Finish owner device check of every page before any new store build | Whole `app/` tree; rule in `store/APP_STORE.md`, `CLAUDE.md` |
| Remove server `APPLE_ALLOW_EXPO_GO` before App Store | Backend config / Render (or Cloud Run) env; `design/HANDOVER.md` §5 |
| Support mailbox: default is a personal Gmail | `constants/config.ts` (`SUPPORT_EMAIL`), EAS `EXPO_PUBLIC_SUPPORT_EMAIL` |
| Sign DPIA; ICO fee; processor agreements; App Privacy answers | `docs/compliance/DPIA.md`, `store/APP_STORE.md` |
| Screenshots + demo account for App Review | `store/APP_STORE.md` |
| Privacy page may need a line for on-device period-tool / focus choices | `backend/app/routers/legal.py`, `lib/periodTool.ts`, `lib/focus.ts` |
| Confirm Cloud Run is the user-facing API and migrations are applied before deploys | `CLAUDE.md` London notes; `backend/alembic/` |

### P1 — product / UX debt still open from reviews

| Issue | Related files |
|---|---|
| Bleeding note can appear on the GP PDF but has no edit UI in bleeding flows | `LogBleedingSheet.tsx`, `BleedingDetail.tsx`, `lib/records/summary.ts` |
| “Latest note” ordering can disagree across Today / Evidence / PDF | `TodayCards.tsx`, `timeline/feed.ts`, `summary.ts`, `lib/records/format.ts` |
| Today’s appointment can land under “Earlier” instead of “Coming up” | `lib/records/summary.ts` |
| Toast mis-aligned on wide / iPad layouts | `kit-parts/toast.tsx`, `app/_layout.tsx` (tablet column) |
| Offline outbox: possible duplicate symptom send if crash after success before dequeue | `lib/outbox.ts` (no server idempotency key yet) |
| Outbox covers **symptoms only** — bleeding / other kinds offline behaviour weaker | `lib/outbox.ts`, `stores/recordsStore.ts` |
| Friends screen still ships code that computes cycle phases | `app/(tabs)/profile/friends.tsx`, `algorithms/cyclePhase*.ts` — gated off, but dead weight / risk if re-enabled |
| Legacy cycle prediction leftovers | `algorithms/cyclePrediction.ts`, `lib/notifications.ts` (cancel-only path) |

### P2 — polish / next-version features

| Issue | Related files |
|---|---|
| Dark mode redesign (owner rejected current Midnight as ugly) | `constants/zeebaUI.ts`, splash/icon dark assets |
| Android monochrome / splash still older Wren art | `assets/android-icon-*.png`, `assets/splash-icon.png`, `app.config.ts` |
| Free painting of pain on body map (owner ask, deferred) | `BodyMap.tsx`, `bodyMapData.ts` |
| Chat on (with London Vertex path, consent, DPIA) | `lib/features.ts`, `backend/.../llm.py`, consent + legal |
| Purchase / Plus tier UI | new screen + `react-native-purchases`; `backend/.../billing.py` |
| Analytics (consent + PECR) | `lib/analytics.ts` |
| Localization | new `i18n` layer; all screen strings |
| Voice capture re-verify on current SDK / devices | `lib/transcription.ts`, capture sheet |
| Period tracker: owner sign-off of cycle-ring wording vs App Store 2.3 / fixed purpose | `CycleRing.tsx`, `PeriodTracker.tsx` |

---

## 5. Production UI / UX / CX / logic issues

### UI

1. **Light-only while dark palettes still exist** — phone dark mode is ignored; fine for now, but Android/iOS system sheets can still feel mismatched if the OS is dark.  
   → `constants/zeebaUI.ts`, `app.config.ts`
2. **Icon / splash inconsistency** — Home Screen icon is the new knitted “report” Wren; Android monochrome and splash can still show older art.  
   → `assets/`, `app.config.ts`
3. **Lab routes registered in root stack** — `art-lab` / `wren-lab` / `clinic-mock` redirect when not preview, but remain in the navigator. Low risk; clutter.  
   → `app/_layout.tsx`
4. **Serif / system type on web vs device** — web preview uses font stand-ins; Expo Go / device is the real check for SF / New York.  
   → `lib/webFonts*.ts`, `constants/zeebaUI.ts`
5. **Wide-layout toast** — can pin to the left outside the centred content column on tablet/web.  
   → `kit-parts/toast.tsx`

### UX

1. **Capture depth on a bad day** — follow-ups are strong for GP readiness but still longer than one-tap flare logging competitors; short phones already drop the date line (`today/index.tsx`). Keep checking SE-class heights.
2. **Period tool discovery** — optional and correctly off Today / tab bar, but easy to miss (Profile → Tools only until Calendar button appears). CX may need a one-time nudge after “Do you have periods? = Yes”.
3. **Evidence vs Doctor mental model** — Evidence is “her archive”; Doctor is “the case”. New users may not know which tab to open first after logging; Wren tour helps once.
4. **Friends copy / route residue** — feature off, but any accidental enable reintroduces cycle-phase sharing UX that conflicts with the “no predictor” story. Prefer delete or hard strip before launch.
5. **Google unavailable in Expo Go** — correct behaviour, but CX during owner testing is “use Apple or email”; don’t treat Expo Go Google failures as product bugs.  
   → `SocialAuthButtons.tsx`, `lib/socialAuth.ts`

### CX (customer / clinical experience)

1. **No diagnosis — good** — enforced in product rules and chat output guard; still ensure Doctor learn pages and cycle-ring copy never imply “you are ovulating / fertile”.  
   → `CycleRing.tsx`, `lib/learn/pages.ts`
2. **Evidence pack counts only her ticks** — keep never showing zeros / “dismissed” / scores (MHRA risk).  
   → `lib/records/summary.ts`, Doctor UI
3. **Offline messaging** — toast “Showing what is saved on this phone” is clear; silent interval refresh is good. Confirm users understand unsynced bleeding edits if only symptoms queue.  
   → `app/(tabs)/_layout.tsx`, `lib/outbox.ts`
4. **Support path** — forgot-password falls back to personal email if env unset; poor CX and privacy for a health app.  
   → `constants/config.ts`
5. **Cold start** — Cloud Run sleeps when idle; warmup exists historically; measure real wake through `api.zeebahealth.com` before launch marketing.

### Logic

1. **Single summary model** — Doctor dashboard / PDF / show-on-screen share `lib/records/summary.ts` — correct architecture; remaining bugs are edge cases (appointment “today”, note sort order).
2. **Consent version gate** — `health_consent_version !== CONSENT_VERSION` forces re-consent; changing copy without bumping version is a compliance bug.  
   → `lib/authRouting.ts`, `consent.tsx`, `constants/config.ts`
3. **Period tracker day arithmetic** — `periods.ts` deliberately never marks “ended” for her; spotting-only runs are not periods. Re-test edge cases offline and across timezones (`todayKey()` local date).
4. **Outbox non-idempotent flush** — crash window can duplicate a symptom note on the server.  
   → `lib/outbox.ts` + records create API
5. **Legacy cycle algorithms still importable** — Friends screen still calls `computeCycleMath`; prediction module remains in repo. Dead for launch if flag stays false; risky if someone flips the flag.  
   → `algorithms/*`, `friends.tsx`
6. **Preview flag safety** — `IS_PREVIEW` requires `__DEV__`; good. Never set `EXPO_PUBLIC_DESIGN_PREVIEW` in EAS.  
   → `lib/preview/flag.ts`
7. **Basket Buddy / dual hosting** — Render must stay up for old Basket Buddy builds; app users should hit London Cloud Run via `api.zeebahealth.com`. Misconfigured `EXPO_PUBLIC_API_URL` would split data.  
   → `constants/config.ts`, deploy docs

---

## 6. Production readiness checklist (condensed)

**Do not submit until:**

- [ ] Owner completes Expo Go walkthrough of Today, Evidence, Doctor, Profile, capture, bleeding, period tool, PDF share
- [ ] New production build after that feedback (owner: no new build until more Expo Go feedback)
- [ ] App Store assets + privacy labels + demo account (`store/APP_STORE.md`)
- [ ] `APPLE_ALLOW_EXPO_GO` removed from production API
- [ ] Support email + legal controller + Resend (if email verify required) configured
- [ ] DPIA signed; ICO fee paid; processor agreements accepted
- [ ] Confirm privacy page matches shipped behaviour (chat off, friends off, offline cache, period tool)
- [ ] Fix P1 note-ordering / bleeding-note / appointment-today bugs if they still reproduce on device
- [ ] Decide: delete or permanently quarantine Friends + cycle algorithms for launch binary

**Already in good shape for a UK health MVP:**

- Explicit consent before records
- No diagnosis / no fertility prediction in the main product paths
- Chat & analytics off
- Offline cache for account + records
- One design system
- Doctor report single source of truth
- London data path documented

---

## 7. Suggested next-version focus (after launch gate)

1. Device-proven capture + PDF path (fix P1 logic bugs).  
2. Monetisation (tier decision → RevenueCat UI → privacy/DPIA update).  
3. Optional chat on London AI with full consent stack.  
4. Dark mode redesign (do not re-enable current Midnight as-is).  
5. Localization scaffold if expanding beyond UK English.  
6. Body-map free painting (owner reminder).  

---

*This review is based on the repository state on `main` as of 30 Nov 2026, plus project rules in `CLAUDE.md`, `README.md`, `store/APP_STORE.md`, `design/HANDOVER.md`, and prior design verification notes. It is not a legal or MHRA assessment.*
