# Infrastructure notes

How the live server is wired. No secrets here: values are set on the services themselves.

## `api.zeebahealth.com`

DNS (at Vercel): `api.zeebahealth.com` CNAME `zeebahealth.web.app`.
Firebase Hosting site `zeebahealth` has no pages; it forwards every request to Cloud Run.
`firebase/firebase.json` reproduces the live setting (read from Firebase on 30 Nov 2026).
To re-apply: `cd infra/firebase && firebase deploy --only hosting`.
Firebase ends requests after 60 seconds and briefly caches 404 answers.

## Cloud Run service `zeebahealth-api` (project `zeebahealth`, `europe-west2`)

Settings as read on 30 Nov 2026:

| Setting | Value |
|---|---|
| Built from | `backend/Dockerfile` (`gcloud run deploy --source backend`) |
| Maximum instances | 1 (rate limits and quotas live in the process's memory) |
| Minimum instances | 0 (sleeps when idle, to stay at £0) |
| CPU / memory | 1 CPU, 512 MiB, startup CPU boost on |
| Requests per instance | 40 |
| Request timeout | 60 s |
| Access | public (`allUsers` may invoke) |

Variables set on the service (names only): `DATABASE_URL`, `SECRET_KEY`, `GOOGLE_WEB_CLIENT_ID`,
`APPLE_ALLOW_EXPO_GO`, `LLM_API_KEY`, `BASKET_SUPABASE_SECRET_KEY`, `BASKET_GOOGLE_WEB_CLIENT_ID`, `REVENUECAT_API_KEY`,
`REVENUECAT_WEBHOOK_SECRET` (both set 2 Dec 2026).
Not yet set: `RESEND_API_KEY`.

**Before launch:** remove `APPLE_ALLOW_EXPO_GO` (it lets Expo Go sign in with Apple, for testing only).

## Render (`atossa-backend.onrender.com`)

An older copy of the same server, described by `render.yaml` in the repository root. Shipped builds of the
separate Basket Buddy app call it for sign-in, so it must keep running. The GitHub workflow
`.github/workflows/keep-backend-warm.yml` pings it every 10 minutes so it does not fall asleep.
Zeeba Health itself no longer uses it.
