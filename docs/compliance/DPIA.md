# Zeeba Health — Data Protection Impact Assessment (draft)

**Status: DRAFT, not signed.** Written 11 November 2026 from the code on branch `design/native-midnight`.
The owner must read it, correct anything that is wrong, fill the gaps marked **OWNER**, and sign and date it
before launch. Review it again whenever a row in section 3 changes (new provider, new kind of data, a feature
switched back on). It is not legal advice; a UK data protection solicitor should read it once before launch.

A DPIA is required here because the app stores health information (special category data) at scale-able size
(ICO: do one "before beginning any type of processing that's likely to be high risk").

## 1. Who is responsible

| | |
|---|---|
| Controller (legal name) | **OWNER: legal name of the person or company responsible.** Set it on the server as `LEGAL_CONTROLLER`; the privacy page prints it. |
| Contact for data requests | **OWNER: support mailbox.** Server `SUPPORT_EMAIL`, app `EXPO_PUBLIC_SUPPORT_EMAIL`. Today both fall back to a personal Gmail. |
| ICO registration (data protection fee) | **OWNER: registration number and renewal date.** Must be paid before launch. |
| App Store seller | The App Store record is on the coworker's team (see `store/APP_STORE.md`). The seller name shown to users must match, or be explained by, the controller above. |

## 2. What the app does and why

Women record symptoms (in their own words, with strength 0–10 and body area; since 2026-11-23 the body area can be marked by tapping named parts of a front and back body picture, which stores the part names, for example "Lower tummy", "Left hip"), period days, medicines, health
history, appointments and notes for a doctor. The app shows these back as charts and a dated summary she can
print or share as a PDF herself. It never diagnoses, scores risk or suggests treatment.

Purpose: let her keep and present an accurate record. No other use: no advertising, no sale, no research use,
no profiling, no automated decisions.

## 3. Record of processing

| Data | Whose | Where it lives | Why | Lawful basis | Kept until |
|---|---|---|---|---|---|
| Email, name, password hash (bcrypt), sign-in flags | User | Supabase Postgres, UK (London, `eu-west-2`) | Account | Contract, Art. 6(1)(b) | Account deleted |
| Health records (symptoms and pain incl. the named body parts she marks on the body picture, period days, treatments tried incl. non-medicine ones, history, appointments incl. what she said, what she was told and what happened next, days her symptoms stopped work, study, plans or sleep, doctor note). Since 2026-11-18 (consent `2026-12`) | User | Supabase Postgres, UK (London, `eu-west-2`), table `health_records` | The service she asked for | Explicit consent, Art. 6(1)(a) + 9(2)(a) | Account deleted |
| Consent record (time, wording version) | User | Same database, `users` | Proof of consent | Legal obligation / legitimate interests | Account deleted |
| Settings (cycle length, reminder time, time zone, date of birth if given) | User | Same database, `profiles` | Run the app | Contract | Account deleted |
| Email codes (hash only, 15 minutes) | User | Same database, `email_codes` | Confirm address, reset password | Contract / security | Used, expired, or account deleted |
| Sign-in attempts per email and IP (counts) | User | Server memory only | Stop password guessing | Legitimate interests, Art. 6(1)(f) | 15 minutes; lost on restart |
| Sign-in tokens | User | Phone keychain (this device only) | Stay signed in | Contract | Sign-out |
| Copy of her records and account details, kept for offline use (added 2026-11-11) | User | Phone only (the app's own storage) | Open the app and read her record with no connection | Explicit consent (same records she agreed to store) | Sign-out, account deletion, account switch |
| Her own medicine and appointment reminders: time, day, and a label if she types one (a medicine name is health data). Added 2026-12-07, **not yet approved by the owner** | User | Phone only: the app's preferences, the phone's notification schedule, and (if she adds the home-screen widget) the widget's own storage on the phone. Never sent to the server, never in the report | Alerts she asked for; "what's next" on the home screen | Explicit consent (she types and sets each one herself); needs the owner's decision on whether the consent wording should name it | She deletes it, sign-out, account deletion |
| What she says in the first conversation (age group, periods, what bothers her, work, coffee) and what she tracks each day (tiredness, sleep, mood, anything she names). Added 2026-12-22 | User | Phone only: the encrypted offline copy. Never sent to the server. The daily answers are printed in the report and in files she makes on the phone; mood only when she switches it on | Choose what to show her first; count her own days for her and her doctor | Explicit consent (she types and answers it herself); nothing reaches the controller | Sign-out, account deletion, account switch |
| Chat messages (**feature off at launch**) | User | Phone only; text sent to Groq (US) for a reply | Help wording symptoms | Explicit consent (needs its own consent line before it is switched on) | Sign-out / deleted on phone |
| Onboarding step analytics (**off at launch; nothing asks for the opt-in**) | User | Mixpanel | Improve onboarding | Consent (PECR) | — |
| Paid plan (**not switched on**): plan name, expiry, product id, event type and time | User | Same database, `entitlements`, `purchase_events`; RevenueCat and Apple hold the purchase itself | Give access to what was bought | Contract | Account deleted |
| Waitlist and research answers (website, separate from the app) | Visitor | Same Supabase project, own tables | Launch updates; anonymous research | Consent | **OWNER: set a period** |

Processors: Supabase (database, UK, London), Google Cloud (server on Cloud Run and request routing through Firebase Hosting, UK, London; moved from Render, US, on 24 Nov 2026), Resend (code emails, US), Apple / Google (sign-in),
Expo (app updates). Groq and Mixpanel only if those features are switched on.

**OWNER, before launch:** accept each processor's data processing agreement (Supabase, Google Cloud, Resend) and keep a
copy. Resend is in the US, so its agreement must include the UK transfer terms (UK addendum to the
standard contractual clauses, or the UK–US data bridge if the provider is certified). The privacy page says these
safeguards exist; that sentence is only true once the agreements are accepted.

## 4. Is it necessary and proportionate?

- Only what she types is collected. No location, contacts, advertising ID, health-kit data or device fingerprint.
- Voice notes are turned into text on the phone; audio never leaves it.
- Photos attached in chat stay on the phone.
- Date of birth is optional.
- She can export everything (`GET /me/export`) and delete everything (Profile → Delete account), immediately.
- Under 16s: the consent screen asks her to confirm she is 16 or over. There is no age check beyond that.

## 5. Risks and what is in place

| # | Risk to the person | Likelihood / severity | In place | Left over |
|---|---|---|---|---|
| 1 | Someone else reads her records through the API | Low / severe | Every query is filtered by the signed-in account; tests cover it. Tokens expire (1 h access, 30 d refresh) and are cancelled on password change, reset, or "sign out everywhere". | Low |
| 2 | Account taken over through an unconfirmed email | Low / severe | Password accounts confirm the address by emailed code once email is set up; the first Apple/Google sign-in removes an unconfirmed password; reset codes are hashed, 15 minutes, five tries. | Low once `RESEND_API_KEY` is set. **Until then password accounts are unconfirmed.** |
| 3 | Password guessing | Medium / severe | bcrypt, common-password blocklist, 8 wrong tries locks the email for 15 minutes, per-IP limits. | Limits live in one server's memory: fine for one server, must move to a shared store before a second server is added. |
| 4 | Database reached directly, bypassing the API | Low / severe | Supabase's public API roles have row level security on with no policies **and** no table privileges; the database password is only on the server. Encrypted in transit (TLS) and at rest (provider disk encryption). | Records are not encrypted with a key the provider cannot see. Consider field-level encryption later. |
| 5 | Someone picks up her unlocked phone | Medium / high | Optional app lock (Face ID / Touch ID / passcode); a plain cover hides the app in the app switcher; chats, the last PDF and the offline copy of her records are removed at sign-out. | App lock is off by default. |
| 6 | A provider is breached or misuses data | Low / severe | Few providers; health records only at Supabase (UK, London) and passing through Google Cloud (UK, London). | Agreements not yet accepted (section 3). |
| 7 | Health information sent to an AI provider | — | Chat is off in launch builds (`EXPO_PUBLIC_CHAT_ENABLED` unset). | Before switching on: Groq agreement with zero retention, a separate consent line, App Store privacy label update. |
| 8 | Sharing with friends exposes period dates | — | Friends is off in the app and on the server. | Do not switch on until invites need a confirmed email. |
| 9 | She believes the app gave medical advice | Low / high | No diagnosis anywhere; urgent-symptom wording points to 999/111; terms and consent screen say it is not a medical service. | Keep marketing claims inside this line (MHRA: a symptom diary is not a device; interpretation can make it one). |
| 10 | Records lost | Low / medium | Provider backups. | **OWNER: confirm the Supabase plan's backup retention**; the free plan's is limited. |
| 11 | The service is unavailable when she needs her record | Medium / low | The app opens with no connection and shows the copy of her record kept on the phone; notes written offline are sent later; she can export a PDF in advance. | Render's free plan sleeps when idle. |
| 12 | The report reveals time off work to someone other than a doctor (an employer, a family member) | Low / high | The report is made for a doctor ("For a GP / gynaecology appointment"); every section, including "What it affected" and its page-1 counts, can be switched off before she shares it; nothing is sent anywhere unless she shares it. | She chooses who receives the PDF. Added 2026-11-18. |
| 13 | Other people's details in her notes (clinicians she names, what they said) | Medium / low | The form says "You don't need to name anyone"; names are optional; stored under her account only, deleted with it; page 1 of the report lists the role she chose ("GP") before any name. | A named clinician could ask what is held; it is her account of her own care. Added 2026-11-18. |
| 14 | The report is read as the app's verdict on her care (e.g. "Nothing offered 2") | Low / medium | Counts of her own ticks only, never zeros, never a label such as "dismissed"; footer says it is patient-reported and not clinically verified; no score or flag (MHRA line). | Keep campaign copy from implying the app judges clinicians. Added 2026-11-18. |
| 15 | Someone who picks up or glances at her phone learns she takes a medicine or has an appointment, from an alert on the lock screen or the home-screen widget (added 2026-12-07) | Medium / moderate | Alerts and the widget say only "Medicine" or "Appointment" and a time unless she switches "Show names" on; the widget is something she adds herself; nothing from her record (symptoms, pain, bleeding, notes) is ever given to the widget; cleared at sign-out; excluded from phone backups on Android. | The time and the word "Medicine" are still visible. The widget's storage on the phone is not encrypted by the app (only reminder times and words are in it). Not yet tried on a phone. |

## 6. If something goes wrong

A personal data breach that is likely to risk people's rights must be reported to the ICO within 72 hours of
becoming aware of it, and to the people affected if the risk is high. **OWNER: decide who watches the support
mailbox and Google Cloud/Supabase alerts, and write the steps down here** (who decides, where the logs are, how to
force everyone to sign in again: bump `token_version` for all users; how to rotate `SECRET_KEY` and the database
password).

## 7. Sign-off

| | Name | Date |
|---|---|---|
| Prepared by | Claude Code (draft from the codebase) | 2026-11-11 |
| Reviewed and accepted by controller | **OWNER** | |
| Next review | Before any row in section 3 changes, or 12 months | |
