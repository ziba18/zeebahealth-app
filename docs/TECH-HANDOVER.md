# Technical handover (30 Nov 2026)

For the developer taking over the technology and moving the app from React Native to Flutter. Everything that is
not a secret is in this repository. Secrets are not, and never should be: the owner hands those over privately.

## Read in this order

1. `README.md`: what the product is.
2. `CLAUDE.md`: the owner's decisions and standing rules, newest first. Written for Claude Code, and the fastest
   way to learn what has been approved, rejected and promised. Older sections are history.
3. `WORKLOG.md`: dated detail behind every decision.
4. `design/HANDOVER.md` and `design/BRAND.md`: design system, Wren, colour and type. Both were written on 9–11 Nov
   and the look has changed since (ChatGPT-neutral palette, knitted Wren, light mode only): where they disagree
   with `CLAUDE.md` or the code, the code is right.
5. `docs/compliance/DPIA.md` and `backend/app/routers/legal.py` (the live privacy page): what the app may and
   may not do with health data. The privacy page must stay true to the code.

## What is where

| Part | Location | Notes |
|---|---|---|
| Mobile app (Expo SDK 58, React Native, TypeScript) | `app/`, `components/zeeba/`, `lib/`, `constants/`, `stores/`, `hooks/`, `types/` | Screens are file-routed under `app/`. Current branch `design/chatgpt-neutral`, merged into `main`. |
| API server (Python, FastAPI, SQLAlchemy, Alembic) | `backend/` | Independent of the app's language: a Flutter app talks to the same HTTP API. Run locally with `API_DOCS=1` and open `/docs` for the full OpenAPI description. |
| Database schema | `backend/alembic/versions/` | Run `alembic upgrade head` by hand; deploys do not run it. |
| API description | `docs/openapi.json` | Every endpoint with request and response shapes, exported from the server on 30 Nov 2026. Use it to generate or hand-write the Flutter API client. Re-export after server changes. |
| Server wiring | `infra/` | Firebase forwarding config and the Cloud Run settings (no secrets). |
| Website | `website/` | Static HTML on Vercel. Its database objects: `website/database.sql`. |
| Logos, icons, Wren, body map | `assets/`, `design/logo/`, `design/gpt-images-2026-11-23/` | App icon is `assets/icon.png`. Wren is `assets/wren/wren-knitted.png`. |
| Body map regions | `lib/records/bodyMapData.ts`, `assets/bodymap/` | Generated file: port the data, do not redraw it. |
| PDF report | `lib/records/summary.ts`, `components/zeeba/doctor/share.ts` and the Doctor tab | Page 1 is the evidence pack: see `docs/feature-brief-evidence-pack-2026-11-18.md`. |
| Store listing | `store/` | App Store record: Apple ID 6832575398, bundle id `com.zeebahealth.app`. |
| Design explorations | `design/` | `design/uiux-2026-11-13/` (only direction 1, "Apple Health native", was chosen) and `design/doctor-dashboard-2026-11-13/` (not approved). |
| Research | `research_notes/`, `design/uiux-2026-11-13/research/` | |

## Where it runs

| Service | What | Identifier |
|---|---|---|
| Supabase | Postgres only (the app never calls Supabase; the website calls three functions) | project `zeebahealth-london`, ref `dalkcfpyzsexyemcovhe`, `eu-west-2` |
| Google Cloud Run | API server | service `zeebahealth-api`, project `zeebahealth`, `europe-west2`, 1 instance max |
| Firebase Hosting | forwards `api.zeebahealth.com` to Cloud Run | site `zeebahealth` |
| Vercel | website and DNS for `zeebahealth.com` | |
| Render | older copy of the server, still used by the separate Basket Buddy app | `atossa-backend.onrender.com`; do not suspend |
| Expo / EAS | builds | `@zamaniziba18/zeebahealth` |
| Apple | App Store Connect | bundle id `com.zeebahealth.app` |
| RevenueCat, Resend | in-app purchase, email | server code exists; keys not yet set |

Deploy the server:
`gcloud run deploy zeebahealth-api --source backend --region europe-west2 --project zeebahealth --quiet`

## What the owner must give you privately

Not in git, by design. Ask for access to each account rather than for copied passwords where possible.

- Values for `.env` and `backend/.env` (names are in `.env.example` and `backend/.env.example`).
- Membership of: the Supabase organisation, the Google Cloud project `zeebahealth` (includes Firebase), Vercel,
  Expo, App Store Connect / Apple Developer, Render, RevenueCat, Resend, and the Google sign-in credentials.
- The database backup and server settings the owner keeps outside the repository.

## Deliberately not in this repository

- Secrets and keys of any kind.
- `design/uiux-2026-11-13/refs/`: other companies' App Store screenshots collected for research.
- Stock photographs used as stand-ins in mock-ups (some mock-ups will show missing images). The list with
  sources is `design/uiux-2026-11-13/photos/CATALOGUE.md`. They are not cleared for a shipped app.
- Two third-party reports saved as text in the doctor-dashboard folder.
- The agents' office and the dissertation, which are in separate private repositories and are not app code.

## Out of date, but still in the repository

- `design/friend-review/shots/`: app screenshots from 18 Nov, before the current look. For the current look run
  `npm run preview:web`.
- Dark and tinted iOS icons, the Android monochrome icon and the splash image still show an older Wren.
- Older sections of `CLAUDE.md` and `WORKLOG.md` mention files that no longer exist. They are history.

Removed on 30 Nov 2026 to clear the way (all still in git history before that date): the September–October design
notes and screenshots (`MVP.md`, `design/KIT.md`, `design/PORT_PLAN.md`, `design/SPRINT_LOG.md`,
`design/lovable-reference/`, `reports/`, `research_notes/Zeeba Health design research/`), the duplicate
`support-site/`, the switched-off Friends screen with its cycle-phase maths (`algorithms/`), and about 300
`claude/*` branches made by automated agents up to 1 Nov. The server still has the Friends endpoints, switched off.

## Moving to Flutter: things that are easy to break

- **Keep the server and its API.** Consent, rate limits, plan checks and the no-record-without-consent rule are
  enforced there.
- **Keep the bundle id** `com.zeebahealth.app` (and Android package) so the existing App Store record is used.
- **Sign-in order** is fixed: verify email → consent screen → onboarding → app (`lib/authRouting.ts`). Changing
  the consent wording means bumping `CONSENT_VERSION` on the server and the privacy page together.
- **Offline behaviour:** records are queued on the phone and a copy of the account is cached
  (`lib/offlineCache.ts`); a failed network check must not sign the user out.
- **Feature switches that must stay off at launch:** Friends, chat, analytics (`lib/features.ts` and the matching
  server settings).
- **Period tracker** is an optional tool that writes the same `period_day` records as "Add bleeding". No
  predictions, no "fertile", no "regular / irregular".
- **Medical-device line:** the app shows counts of what she recorded. No condition names as conclusions, no
  scores or likelihoods, no treatment advice. See the rules in `CLAUDE.md`.
- **Light mode only**, the ChatGPT-neutral palette in `constants/zeebaUI.ts`, colour used for data only.
- Any new provider or kind of data goes into the privacy page and the DPIA in the same change.
