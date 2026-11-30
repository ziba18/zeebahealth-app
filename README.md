<div align="center">
  <img src="assets/icon.png" alt="Zeeba Health app icon" width="140" />

  # Zeeba Health

  **Zeeba Health turns dismissed pain and symptoms into dated evidence a doctor takes seriously.**

  Other apps track your cycle. Zeeba builds your case.

  **Status:** in development, not yet on the App Store. Launch is planned for early 2027 in the UK.
  Current work is on the `design/chatgpt-neutral` branch.
</div>

**Taking over the code?** Start with [`docs/TECH-HANDOVER.md`](docs/TECH-HANDOVER.md).

---

## What the app does

Three pillars: **Record · Prove · Reach.**

- **Today**: record pain and symptoms in a few taps. A front and back body map with 49 regions shows where the
  pain is, a 0–10 scale shows how bad, and she can add what it stopped her doing. Bleeding can be added from here too.
- **Evidence**: every entry in her own words, as a list or a month calendar, with a detail view for each one.
- **Doctor**: pick a date range and build a report to share as a PDF, print, or show on screen in the appointment.
  Page 1 is the evidence pack: days off work or study, plans cancelled, nights of broken sleep, treatments tried,
  and appointments with what happened next. These are counts of her own entries.
- **Profile**: medicines, appointments, health history, settings, app lock, and account deletion.
- **Period tracker** (optional tool, off by default): Profile → Tools. It writes the same records as "Add bleeding"
  and shows a 28-day cycle ring. It makes no personal predictions.
- **Wren**: a knitted bird who guides first-time users. Wren reacts to recording, never to the pain number.
- **Sign-in**: Apple, Google, or email with email verification. Explicit consent is asked before any health data is saved.
- **Offline**: the app keeps a copy of her records on the phone and opens from it when the server cannot be reached.
  Entries made offline are sent when the connection returns.

Switched off in launch builds: the chat assistant, Friends, and analytics. Each needs its own consent line and
privacy work before it can be turned on (see `lib/features.ts`).

### Product rules for contributors

The app shows what she recorded. It does not name a condition, give a probability or score, suggest a cause, or
recommend treatment, because UK medical-device rules apply to software that does. It also has no streaks, no
"regular / irregular" labels, and no period or fertility predictions. Read `CLAUDE.md` before changing copy,
sign-in, records, or the privacy page.

## Tech stack

### Mobile app
- **Framework**: [Expo SDK 58](https://expo.dev) · React Native 0.88 · React 19 · TypeScript
- **Routing**: [expo-router](https://docs.expo.dev/router/introduction/) (file-based routes)
- **State**: Zustand stores in `stores/`; health records in `stores/recordsStore.ts`
- **UI**: one design system. Tokens are in `constants/zeebaUI.ts`, shared components in `components/zeeba/kit.tsx`.
  The look is a ChatGPT-style neutral palette (white page, near-black ink, grey fills) with colour used only for
  data. Light mode only for now. Apple system type.
- **Report**: `expo-print` + `expo-sharing` for the doctor PDF
- **Voice**: `expo-speech-recognition`, on the device only. It is loaded lazily, so the app still runs in Expo Go.
- **Offline**: `lib/offlineCache.ts` (copy of account and records) and `lib/outbox.ts` (entries waiting to send)
- **Build**: [EAS Build](https://docs.expo.dev/build/introduction/) and EAS Update

### Python backend
- **API**: [FastAPI](https://fastapi.tiangolo.com), with routers for auth, profiles, records, billing, legal pages,
  chat (off) and friend connections (off)
- **Records**: `/records` is a per-user store, one JSON document per row. Kinds include symptom, appointment,
  medicine, history, period_day and doctor_note. The server refuses to save a record without recorded consent.
- **Database**: PostgreSQL through SQLAlchemy 2, with [Alembic](https://alembic.sqlalchemy.org) migrations.
  Hosted on [Supabase](https://supabase.com) in London (`eu-west-2`), used only as Postgres hosting.
- **Auth**: its own email and password JWTs, plus server-side checks of Apple and Google identity tokens
- **Billing**: server foundation for Apple in-app purchase through RevenueCat. The plan lives in a table only the
  server writes. It is off until the keys are set, and the app has no purchase screen yet.
- **Legal pages**: `GET /privacy` and `GET /terms`. The privacy page must stay true to the code.
- **Hosting**: Google Cloud Run in London (`europe-west2`), built from `backend/Dockerfile`, behind
  `api.zeebahealth.com`

## Project structure

```
zeebahealth-app/
├── app/
│   ├── (auth)/          # welcome, intro, sign in, sign up, verify email, consent, onboarding
│   └── (tabs)/
│       ├── today/       # record pain and symptoms
│       ├── timeline/    # the Evidence tab: list, calendar, entry detail, period tracker
│       ├── doctor/      # report builder, show-on-screen view, reading pages, questions
│       └── profile/     # profile, records, settings
├── components/zeeba/    # kit, tab bar, Wren, capture/ (body map), timeline/, period/, doctor/
├── constants/zeebaUI.ts # colour and type tokens
├── lib/                 # API client, auth routing, offline cache, outbox, app lock, features
├── lib/records/         # pure logic: dates, formatting, doctor summary, body map data (generated)
├── lib/preview/         # design-preview mode (sample data, no login)
├── stores/              # Zustand stores
├── backend/app/         # FastAPI: routers, models, schemas, services
├── backend/alembic/     # database migrations
├── docs/compliance/     # DPIA (draft)
├── design/              # HANDOVER.md, BRAND.md, mock-ups and source images
├── store/               # App Store listing notes
├── CLAUDE.md            # orientation notes and the rules that currently hold
└── WORKLOG.md           # dated log of every decision and what was verified
```

## Getting started

### Prerequisites

- Node 20+ and npm
- Python 3.11
- [Expo Go](https://expo.dev/go) (SDK 58) on your phone. Everything except voice dictation and Google sign-in
  works there.
- A Postgres database. A free [Supabase](https://supabase.com) project works.

### 1. Set up the backend

```bash
git clone https://github.com/ziba18/zeebahealth-app.git
cd zeebahealth-app/backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

Create `backend/.env`:

```env
DATABASE_URL=postgresql://postgres.your-project-ref:password@your-pooler-host:5432/postgres
SECRET_KEY=a-long-random-string
API_DOCS=1   # optional: serves /docs locally (it is off in production)
```

Run the migrations and start the server:

```bash
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

### 2. Run the app

```bash
cd ..   # back to the repo root
npm install
```

Create `.env` in the project root:

```env
EXPO_PUBLIC_API_URL=http://localhost:8000
```

```bash
npm start              # then scan the QR code with Expo Go
npm run preview:web    # design preview in the browser: sample data, no login
npx tsc --noEmit       # typecheck
```

`EXPO_PUBLIC_DESIGN_PREVIEW` (set by `preview:web`) is for local review only. Never set it in an EAS environment.

### 3. Deploy the backend

The live server is a Google Cloud Run service. Migrations are not run on deploy, so run `alembic upgrade head`
against the database first, then:

```bash
gcloud run deploy zeebahealth-api --source backend --region europe-west2 --project zeebahealth --quiet
```

Pushing to GitHub does not change what users reach.

### 4. Build the app

```bash
eas build --platform ios --profile production
```

Changes to screens, text and logic can go to installed builds without a new build:

```bash
eas update --channel production --environment production --message "what changed"
```

`runtimeVersion` uses the `fingerprint` policy, so an update only reaches builds with matching native code.

## Privacy

- Health data is saved only after explicit consent, and is stored in Postgres in London behind the FastAPI backend.
- Session tokens are kept in the device's secure storage through `expo-secure-store`.
- Voice dictation is transcribed on the device. No audio is uploaded.
- Attached photos and files stay on the phone.
- Chat, Friends and analytics are off in launch builds.
- Profile → Delete account permanently removes the account and every record.
- The full policy is served by the backend at `/privacy`. The data protection impact assessment draft is in
  `docs/compliance/DPIA.md`.

## License

All rights reserved © 2026 Zeeba Health. Published for transparency and portfolio purposes. Please do not
redistribute without permission.

---

<div align="center">
  Made with care for your health.
</div>
