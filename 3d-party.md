# Third-party services: health check

Checked 1 Dec 2026, about 11:20 UK time, from this Mac. Every check was read-only: public GET requests, DNS
lookups, and Supabase status through its connector. Nothing was changed on any service.

## Summary

| Service | What it does for Zeeba Health | Status | Notes |
|---|---|---|---|
| Google Cloud Run `zeebahealth-api` (europe-west2) | The API | ✅ OK | `/health`, `/warmup` return `{"status":"ok"}`; cold start ≈ 4 s (sleeps when idle, by design for £0) |
| Firebase Hosting `zeebahealth.web.app` | Fronts `api.zeebahealth.com` (one rewrite to Cloud Run) | ✅ OK | First request 11 s while Cloud Run woke; `server: Google Frontend`, HSTS on |
| Firebase CLI on this Mac | Deploys hosting config | ⚠️ Signed out | Logged in as hasanmahani08@gmail.com, but its token is expired (401). Run `! firebase login --reauth` |
| Supabase `zeebahealth-london` (`dalkcfpyzsexyemcovhe`, eu-west-2) | Postgres database | ✅ ACTIVE_HEALTHY | Postgres 17. **Free plan: no backups, pauses after 7 days idle** → Pro before launch |
| Render `atossa-backend.onrender.com` | Old server; shipped Basket Buddy builds still call it | ✅ Up, slow | Cold start 19–29 s. **Its privacy page is stale**: says Ireland / United States, not London |
| Vercel (`zeebahealth.com`, `www`, DNS) | Website + DNS | ✅ OK | Both return 200 |
| Apple Sign in (JWKS) | Verifies Apple tokens | ✅ Reachable | |
| Google Sign-In (JWKS) | Verifies Google tokens | ✅ Reachable | **App config wrong**: iOS client id = web id in `dart_defines.json`; new clients needed (see below) |
| GitHub Actions "Keep backend warm" (`main`) | Pings the server | ⚠️ Works, wrong target | Last 5 runs succeeded, but GitHub fires them every 8–12 h, not every 10 min, and it pings **Render**, not Cloud Run |
| Resend (email codes) | Verify-email and password-reset emails | ❌ Not set up | `zeebahealth.com` has **no MX, SPF, DKIM (`resend._domainkey`) or DMARC** records. Email verification and reset stay off until this is done |
| Support mailbox | `SUPPORT_EMAIL` | ❌ Not set up | No MX record, so no `@zeebahealth.com` mailbox; the app still falls back to a personal Gmail |
| RevenueCat + Apple in-app purchase | Paid plan | ⏸ Off by design | Server code exists; no `REVENUECAT_*` keys, no project, no purchase screen in the app |
| Groq (chat LLM) | `/chat` | ⏸ Off by design | Chat off in launch builds; planned move to Vertex AI London |
| Firebase SDKs in the app | none | n/a | The Flutter app has no Firebase SDK (no Analytics, Crashlytics or messaging), so there is **no crash reporting** |

## Database security notes (Supabase advisors)

- **17 tables with RLS on and no policies (INFO).** This is intended: it blocks the public `anon`/`authenticated`
  roles completely, and the API connects as the database owner. Leave it.
- **3 `SECURITY DEFINER` functions callable without sign-in (WARN):** `join_waitlist`, `join_waitlist_v2`,
  `submit_research_response`. These are the website's waitlist and research-survey forms, so being public is
  intended. Check that each one validates its input and caps sizes, because anyone can call them at
  `/rest/v1/rpc/...`. Rate limiting is worth adding before any campaign drives traffic to the site.
- **5 unused indexes (INFO):** normal for a database with almost no traffic. Ignore until launch.
- Old tables from earlier versions are still there (`cycle_predictions`, `cycle_logs`, `symptom_captures`,
  `emergency_contacts`, `health_metrics`). The app no longer predicts cycles. Decide whether to drop them, and
  make the privacy page and DPIA match what is actually kept.

## Google Sign-In: what is needed

The current client id `803449042490-…` belongs to a different Google Cloud project, not `zeebahealth` (project
number 1018190665932). In Google Cloud Console, signed in as hasanmahani08@gmail.com, project `zeebahealth`, go to
APIs & Services → Credentials → Create credentials → OAuth client ID, and make these:

1. **Web application.** This is the server's token audience.
2. **iOS**, bundle id `com.zeebahealth.app`.
3. **Android**, package `com.zeebahealth.app`, with the debug SHA-1
   `26:A8:AB:10:EE:E0:F8:F0:79:5C:E3:BA:6C:0E:F0:B6:51:A1:62:86`. Add the Play signing SHA-1 later.

The OAuth consent screen has to be set up first (app name, support email, privacy URL
`https://api.zeebahealth.com/privacy`).

Then run `scripts/set_google_client_ids.sh <IOS_ID> <WEB_ID> <ANDROID_ID>`. Before shipping a build that uses
the new web id, add it to `GOOGLE_WEB_CLIENT_ID` on Cloud Run (and Render), comma-separated after the old one.
The server now accepts a list (`backend/app/routers/auth.py`, not deployed yet), so nobody is locked out during
the switch.

## Actions, in order

1. `firebase login --reauth`, then install gcloud (`brew install --cask google-cloud-sdk`) and sign in with
   `gcloud auth login`.
2. Create the Google OAuth clients (above) and deploy the backend change.
3. Add the Resend DNS records (MX/SPF/DKIM) and DMARC at Vercel DNS, set `RESEND_API_KEY`, and create the support
   mailbox.
4. Upgrade Supabase to Pro and test a restore.
5. Update the stale privacy page on Render (or redirect `/privacy` there to `api.zeebahealth.com/privacy`).
6. Point the keep-warm workflow at the service you actually want warm. Keeping Cloud Run warm costs nothing
   extra on request billing, but don't add min-instances (that costs money).
7. Add crash reporting before beta. Sentry has an EU region; Crashlytics would need a privacy-page update.
