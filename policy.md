# Zeeba Health: privacy policy and terms review for the UK launch

Reviewed 1 December 2026 against the code on branch `flutter` (Flutter app in `lib/`, shared package in
`packages/zeeba_shared/`, FastAPI server in `backend/`) and the live pages at `api.zeebahealth.com/privacy` and
`atossa-backend.onrender.com/privacy`. The policy text lives in `backend/app/routers/legal.py` (served at `/privacy`
and `/terms`). **This is a reading of the sources listed in section 7, not legal advice;** a UK data protection
solicitor should read the final text once before launch.

## 1. Summary verdict

**Not ready to launch as it was. Ready to deploy once the owner fills the gaps in section 6.**

The old privacy page was wrong about the app that will ship: it described Groq chat, Mixpanel analytics and Expo
updates, none of which are in the Flutter launch build, and said nothing about Render (US), request logs, the
encrypted copy on the phone, the right to complain to us first, the ICO number or the controller's address. Both
live pages are older still (24 Nov on Google Cloud, 23 Nov on Render) and also name Groq, Mixpanel and Expo.

`legal.py` has been rewritten to match what the code does today (section 2, "fixed"). Five things cannot be fixed
in the text and need the code, infrastructure or the owner:

1. **Render still serves the full API, reading the London database** (`/records` answers 401, so a valid token
   works there). Health data can therefore be processed in the US by a provider that the old page did not name.
   The new page discloses it honestly; the real fix is to cut Render down to Basket Buddy only (section 2, F-05).
2. **The consent screen says "It is kept in the EU"**; it is kept in the UK (London). The wording is versioned
   (`CONSENT_VERSION 2026-12`) so only the owner can change it, with a version bump.
3. **The controller is not a legal person yet** (`LEGAL_CONTROLLER` defaults to "Zeeba Health"), there is no
   address, no ICO fee paid, the support address is a personal Gmail, and the App Store seller is a coworker's team.
4. **Processor agreements (and their UK transfer terms) are not accepted** for Supabase, Google Cloud, Render
   and Resend, so the transfer sentence is only true once they are.
5. **The `/chat` route is still live on the server** and forwards text to Groq (US) if `LLM_API_KEY` is set,
   although the app never calls it.

The paid plan, RevenueCat and DMCC subscription rules are not live risks today: there is no purchase screen and no
RevenueCat SDK in the app, and billing is off on the server. Section 5 lists what must be true before it is switched on.

## 2. Findings

Severity: **High** = unlawful or misleading as things stand, fix before launch; **Medium** = a gap a regulator or
App Review would expect closed; **Low** = good practice.

| # | Issue | Law / rule | Severity | Where it is fixed |
|---|---|---|---|---|
| F-01 | Policy named Groq (chat), Mixpanel (analytics) and Expo (updates) as recipients. The Flutter launch build has no chat (`chatEnabled` false in release), no analytics package (`analytics.dart` is a no-op) and no Expo. A notice must describe the actual processing. | UK GDPR Art 5(1)(a) transparency, Art 13(1)(e) | High | **Fixed in legal.py** (removed; says no analytics, no AI) |
| F-02 | Live pages are stale: Google Cloud page dated 24 Nov, Render page 23 Nov, both naming Groq, Mixpanel, Expo; Render's also says the server is in the US. | Art 13, Art 5(1)(a) | High | **Owner**: run migrations if any, deploy to Cloud Run and to Render (or make Render redirect `/privacy` and `/terms` to `api.zeebahealth.com`) |
| F-03 | No controller identity beyond a name that defaults to the app name; no postal address; no ICO registration number. | Art 13(1)(a); ICO fee duty (Data Protection (Charges and Information) Regulations 2018) | High | **legal.py placeholders** `CONTROLLER_ADDRESS`, `ICO_REGISTRATION`; **owner** sets `LEGAL_CONTROLLER`, pays the fee |
| F-04 | Consent screen point 3 says "It is kept in the EU". Records are in London (UK) since 24 Nov. A consent that misstates where the data is held is not fully "informed". | Art 4(11), Art 7, Art 9(2)(a); ICO consent guidance | High | **Owner**: new wording ("kept in the UK") and bump `CONSENT_VERSION`. Not changed here, as instructed |
| F-05 | Render (US, region not set in `render.yaml`, so Oregon by default) runs the same API with the London database password. `/records` is live there. It was not named as a processor; data reaching it is a restricted transfer. | Art 28, Art 44–46, Art 13(1)(e)(f) | High | **Disclosed in legal.py**. **Code/infra**: give Render a database role that can only read the Basket Buddy tables, or mount only `basket_buddy` routes there; accept Render's DPA; then remove the line |
| F-06 | `/chat` is mounted on the server whenever deployed and forwards message text to Groq (US) if `LLM_API_KEY` is set. App never calls it, but any signed-in user could. | Art 5(1)(c), Art 9, Art 44 | High | **Code**: mount `chat.router` only behind a `CHAT_ENABLED` server setting (like `FRIENDS_ENABLED`) and remove `LLM_API_KEY` from Cloud Run and Render |
| F-07 | No processor agreements on file; transfer safeguards claimed but not in place. | Art 28(3), Art 46; UK IDTA / Addendum | High | **Owner**: accept Supabase, Google Cloud, Render, Resend DPAs (and RevenueCat's before billing), keep copies |
| F-08 | Cycle length, period length and last-period date were listed as "settings" under contract (Art 6(1)(b)). They are data concerning health and fall under the explicit-consent basis. | Art 4(15), Art 9(1) | Medium | **Fixed in legal.py** (moved into health information) |
| F-09 | Date of birth (optional, `profiles.date_of_birth`), email-verified flag, join date and hashed codes were not listed. | Art 13(1)(c), Art 15 | Medium | **Fixed in legal.py** |
| F-10 | Request logs (IP, time, path, user agent) kept by Google Cloud Logging, about 30 days by default, and in-memory sign-in counts per IP were not disclosed. | Art 13(1)(c)(e), Art 13(2)(a) | Medium | **Fixed in legal.py** |
| F-11 | No retention period per category, only "as long as you have an account". | Art 13(2)(a); ICO storage limitation | Medium | **Fixed in legal.py** (list per category). **Owner decision**: inactive accounts are kept forever; consider deleting after e.g. 2 years of no sign-in, with an email warning first (needs code: a `last_seen_at` column and a scheduled job) |
| F-12 | Backup wording ("a short time") was vague; the London project is on the free plan with **no backups at all**, and Pro keeps daily backups for 7 days. | Art 13(2)(a), Art 5(1)(e), Art 32 (availability) | Medium | **Fixed in legal.py** ("up to 7 days", never restored). **Owner**: move to Supabase Pro before launch (also DPIA risk 10) |
| F-13 | No mention of the right to complain to the controller first, or that we acknowledge within 30 days. DUAA s103 made a complaints process a duty for controllers from 19 June 2026 (SI 2026/82 reg 3). Art 13 itself was not amended, so naming the route is best practice rather than strictly mandatory. | DPA 2018 s164A (inserted by DUAA s103) | Medium | **Fixed in legal.py** ("Complaints" section). **Owner**: actually log and acknowledge complaints |
| F-14 | Rights list lacked the right to object (needed where Art 6(1)(f) is used), the free-of-charge point, identity checks and the two-month extension. | Art 12(3)(5)(6), Art 13(2)(b), Art 21 | Medium | **Fixed in legal.py** |
| F-15 | Withdrawing consent was only possible by deleting the whole account. Withdrawal must be as easy as giving consent; the notice should also say withdrawal doesn't affect earlier processing. | Art 7(3), Art 13(2)(c) | Medium | **Fixed in legal.py** (email route added, Art 7(3) sentence). **Code (later)**: a "stop storing my health information" button that deletes `health_records` and clears `health_consent_at` without deleting the account |
| F-16 | Lawful basis for keeping the consent record not stated. | Art 7(1), Art 6(1)(c) | Low | **Fixed in legal.py** |
| F-17 | On-device storage not described: encrypted Hive boxes (`zeeba_cache`, `zeeba_outbox`, `zeeba_chats`), plain `zeeba_prefs`, Keychain token, last PDF. PECR reg 6 applies to storing information on a device; these are strictly necessary for the service she asked for, so no consent needed, but say so. | PECR reg 6 (as amended by DUAA); Art 13 | Low | **Fixed in legal.py** ("What stays on your phone") |
| F-18 | Voice note line said "Apple's speech recognition"; the Flutter app also runs on Android (on-device recogniser only, `dictation.dart`). | Art 13 accuracy | Low | **Fixed in legal.py** |
| F-19 | Policy didn't say records are not end-to-end encrypted or that the processor can technically read them. | Art 5(1)(a) fairness; ICO transparency | Low | **Fixed in legal.py** |
| F-20 | Breach notification to users not mentioned. | Art 33–34 | Low | **Fixed in legal.py**. **Owner**: write the breach steps in DPIA §6 |
| F-21 | Children: the app is 16+ but the Age Appropriate Design Code applies to under-18s likely to access it, so 16–17-year-olds are in scope. Defaults already fit (no profiling, no location, no nudges, no sharing by default). | ICO Children's code (DPA 2018 s123) | Medium | **Fixed in legal.py** (what we do if under 16 is reported). **Owner**: add a children's code section to the DPIA; keep app lock and privacy defaults; note there is no age check beyond the tick box |
| F-22 | Account deletion does not revoke the Sign in with Apple token. Apple requires apps offering Sign in with Apple to revoke tokens on account deletion (REST API `/auth/revoke`). | App Review Guideline 5.1.1(v); Apple account deletion requirements | Medium | **Code**: store Apple's refresh token at sign-in (or ask for an auth code on delete) and call `/auth/revoke` in `delete_account` |
| F-23 | Account deletion does not delete the customer in RevenueCat (when billing goes on). | Art 17, Art 28(3)(g) | Medium (Low until billing is on) | **Code**: call RevenueCat `DELETE /v1/subscribers/{app_user_id}` in `delete_account`; tell her deleting doesn't cancel the subscription (now in terms) |
| F-24 | Expired, unused email codes stay in `email_codes` until the next code or account deletion. | Art 5(1)(c)(e) | Low | **Fixed in legal.py** (worded truthfully). **Code**: delete expired rows on each write or in a daily job |
| F-25 | No in-app export: `GET /profiles/export` exists but the Flutter app has no button, so portability and access are by email only. DPIA §4 says "She can export everything". | Art 15, Art 20; DPIA accuracy | Low | Text says "Email us" (true). **Code (later)**: Profile → "Download my data"; correct DPIA §4 |
| F-26 | Terms: no party name or address; no age rule; no governing law; no NHS 111 / 999; no subscription terms; no Apple-specific clauses; "provided as it is" wording conflicts with the Consumer Rights Act 2015 (digital content and services must be of satisfactory quality and supplied with reasonable care and skill; those rights can't be excluded). | CRA 2015 s34–s47, s49–s57, s31; CCR 2013 reg 13; Apple Guideline 3.1.2 and EULA minimum terms | Medium | **Fixed in legal.py** (terms rewritten) |
| F-27 | Terms said "don't invite people who don't want to be contacted": Friends is off, so the line described a feature that doesn't exist. | Accuracy | Low | **Fixed in legal.py** |
| F-28 | "Women's health" wording: none found in legal.py. The new text says "health". | Owner rule (29 Nov) | Low | **Fixed / checked** |
| F-29 | Owner note (24 Nov): don't lead with "this app will not diagnose". The terms still need the "not a medical service" paragraph for liability and the MHRA line; it is kept but moved after "what it is", and the privacy page doesn't mention diagnosis at all. | Owner rule; MHRA software guidance | Low | **Kept on purpose**; owner to confirm |
| F-30 | App Store seller is the coworker's Apple team (Paul Rudenko). Health apps should be offered by a legal entity, and the seller shown must match or be explained by the controller. | App Review Guideline 5.1.1(ix); Art 13(1)(a) | High | **Owner**: move the app to an organisation account owned by the controller |
| F-32 | The regulator has been the **Information Commission** since 30 Sept 2026 (DUAA ss118–119); the page said "Information Commissioner's Office". | DUAA 2025; Art 13(2)(d) | Low | **Fixed in legal.py** ("the Information Commission (still known as the ICO)") |
| F-33 | No short summary at the top (an idea taken from Juno, see section 7). | ICO right to be informed (layered notices) | Low | **Fixed in legal.py** ("In short") |
| F-31 | Website (`zeebahealth.com`, Vercel) collects waitlist emails and research answers into the same Supabase project with no retention period set (DPIA §3). This review covers the app only. | Art 13, Art 5(1)(e) | Medium | **Owner**: a short website privacy notice and a retention period |

## 3. Data life-cycle map

Collection → use → storage → retention → deletion, for every kind of data the launch build handles.

| Data | Collected from / when | Used for | Stored where (region) | Processed by | Kept for | How it is deleted |
|---|---|---|---|---|---|---|
| Email, name | Sign-up form, or Apple / Google ID token | Account, sign-in, code emails | `users`, `profiles` in Supabase Postgres (London, `eu-west-2`) | Supabase; Google Cloud Run (London); Render (US) has DB access | Account lifetime | `DELETE /profiles` deletes the rows in one transaction; free-plan Supabase has no backups (Pro: 7 days) |
| Password hash (bcrypt) | Password sign-up | Sign-in | `users.hashed_password` (London) | Supabase, Cloud Run | Account lifetime | With the account |
| Email-verified flag, token version, join date | Server | Security, sign-out everywhere | `users` (London) | Supabase, Cloud Run | Account lifetime | With the account |
| Health consent time + version | Consent screen | Proof of consent (Art 7(1)); records endpoints refuse to save without it | `users.health_consent_at`, `health_consent_version` (London) | Supabase, Cloud Run | Account lifetime | With the account |
| Health records: symptoms and pain (0–10), body-map zone names, bleeding / `period_day`, treatments, appointments, impact days, history, doctor notes | Typed or tapped in the app after consent | Showing back, charts, PDF | `health_records` (JSON in `data`, by `kind`) (London) | Supabase, Cloud Run; reachable through Render | Account lifetime | `DELETE /records/{id}` per record; all with the account |
| Cycle and period length, cycle regularity | Onboarding / profile | Period tool display | `profiles` (London) | Supabase, Cloud Run | Account lifetime | With the account |
| Date of birth (optional), time zone, reminder time and switches, onboarding flag | Profile / onboarding | Run the app | `profiles` (London) | Supabase, Cloud Run | Account lifetime | With the account; DOB can be cleared in Edit profile |
| Email codes (hash only) | Verify / reset requests | Confirm address, reset password | `email_codes` (London) | Supabase, Cloud Run | Work 15 min; row stays until used, replaced or account deleted (F-24) | Deleted on use, on the next request, after 5 wrong tries, or with the account |
| Code email (address + code) | Server | Delivery | Resend (US) | Resend | Resend's log retention (owner to check in the Resend dashboard) | Resend's own deletion; not tied to our account deletion |
| Sign-in attempt counts per email and IP | Each sign-in | Rate limiting | Server memory (Cloud Run, London; Render, US) | Google Cloud, Render | 15 minutes, lost on restart | Expiry |
| Request logs (IP, time, path, status, user agent) | Every request | Security, debugging | Google Cloud Logging (`_Default` bucket); Render logs for requests to Render | Google; Render | About 30 days (Google default); Render per plan | Automatic expiry |
| Sign-in tokens (access 1 h, refresh 30 d) | Server, on sign-in | Stay signed in | Phone Keychain / Keystore (`flutter_secure_storage`, this device only) | Phone only | Until sign-out or expiry | Sign-out; cancelled server-side by password change, reset, "sign out everywhere" |
| Offline copy of account + records; outbox of unsent notes | App, from the server | Open and read offline; send later | Hive boxes `zeeba_cache`, `zeeba_outbox`, AES-encrypted with a key in Keychain / Keystore | Phone only | Until sign-out, account switch or deletion | Cleared at sign-out / deletion (`OfflineCache.clear`, outbox clear) |
| Chats box | Not used in launch builds (chat off) | — | `zeeba_chats` (encrypted Hive) | Phone only | — | Cleared at sign-out |
| Prefs: period tool on/off and "Do you have periods?" answer, app lock choice, tips seen | App | Per-phone choices | `zeeba_prefs` (plain Hive) | Phone only | Until changed or app removed | Removing the app; sign-out clears per-user items (owner to confirm the period answer is cleared) |
| Last shared PDF | Doctor tab, Share / Print | Hand the PDF to the share sheet | Temporary file in the app's folder | Phone; then wherever she sends it | Until the next PDF or sign-out | `deleteLastSharedPdf` |
| Voice dictation | Microphone, on request | Text into a field | Nothing stored; on-device recogniser only | Phone (Apple / Google on-device) | Not kept | — |
| Daily reminder | Reminder settings | Local notification | Phone notification schedule | Phone only | Until turned off | Cancelled by the app |
| App lock | Face ID / Touch ID / passcode | Gate the app | The phone's own check; the app never sees biometrics | Phone OS | — | — |
| Apple / Google sign-in tokens | Sign-in sheet | Verify identity, once | Not stored on the server (verified and discarded) | Apple, Google (independent controllers for their sign-in) | — | Apple token should be revoked on deletion (F-22) |
| Paid plan (**off**): plan, expiry, product id; webhook event id + type | RevenueCat, after an Apple purchase | Give access to what was bought | `entitlements`, `purchase_events` (London); RevenueCat (US) holds the customer record; Apple holds the purchase | RevenueCat, Apple | Account lifetime (ours); RevenueCat until deleted | Ours with the account; RevenueCat needs code (F-23) |
| Website waitlist + research answers | zeebahealth.com forms | Launch updates; anonymous research | Same Supabase project, own tables (London) | Supabase, Vercel (site hosting) | **Not set** (F-31) | Manual |

## 4. Processors and transfers

| Provider | Role | What it receives | Region | Transfer mechanism | Status |
|---|---|---|---|---|---|
| Supabase Inc. | Database host | All server-side data | UK, London (`eu-west-2`, AWS) | No restricted transfer for storage; support / sub-processor access from the US under the Supabase DPA (SCCs + UK Addendum; not DPF-certified as far as found) | DPA to accept; Pro plan for backups |
| Google Cloud (Google LLC / Google Cloud EMEA) | Cloud Run server; Firebase Hosting routing; Cloud Logging | Every request in transit; request logs | Cloud Run London (`europe-west2`); Firebase Hosting is a global edge network | Google Cloud Data Processing Addendum (incl. UK IDTA/Addendum terms); Google LLC is DPF-certified with UK Extension | Accept the CDPA in the Cloud console |
| Render Services Inc. | Second copy of the API (Basket Buddy), reads the London DB | Anything sent to `atossa-backend.onrender.com`; DB access | US (Oregon default) | UK Extension to the EU–US DPF (certified 6 Jan 2025) + Render DPA | **Cut down** (F-05); DPA to accept |
| Resend | Code emails | Email address, code, email text, delivery logs | US (an EU sending region changes only where mail is sent from; all stored data stays in the US) | UK Extension to the EU–US DPF (certified March 2025) + SCCs | DPA to accept; `RESEND_API_KEY` not yet set |
| Vercel Inc. | DNS for `zeebahealth.com`; hosts the website | DNS queries (no app data); website visitors' requests | Global | Vercel DPA (SCCs + UK Addendum; DPF) | Website only |
| Apple | Sign in with Apple; App Store; future payments | Sign-in identity; purchase | Global | Independent controller | — |
| Google (Sign-In) | Google sign-in | Sign-in identity | Global | Independent controller | — |
| RevenueCat Inc. (**off**) | Subscription status | App user id (our random UUID), Apple receipt and purchase history, last-seen time, device type and OS, locale and currency; IP in transit | US (AWS, Snowflake warehouse) | **Not DPF-certified**: its DPA (part of its terms) uses SCCs + UK Addendum; data deleted within 60 days of termination, backups within a further 90 | Before billing: DPA, privacy page line, DPIA row, App Privacy "Purchases" |
| Groq (**off**) | Chat replies | Message text | US | None in place | Server route still live (F-06) |

## 5. Subscription and RevenueCat checklist (before any paid plan goes on)

Nothing below is live: no purchase screen, no RevenueCat SDK in `pubspec.yaml`, billing off on the server.

- [ ] Owner decides the tier; products created in App Store Connect; Paid Apps agreement, bank and tax on the
      Apple team that will be the seller (ideally the controller's organisation account, F-30).
- [ ] **Apple 3.1.2 in-app disclosure** on the purchase screen, before the buy button: title, length of each
      period, price per period (and per-unit price if shown), what is included, auto-renew statement, trial
      length and what happens when it ends, working links to the privacy policy and terms of use (EULA).
- [ ] **Apple metadata**: privacy policy URL in its field; terms link in the App Description or a custom EULA in
      App Store Connect. Terms now say Apple's Standard EULA applies.
- [ ] "Restore purchases" button.
- [ ] Use `Purchases.logIn(<our user id>)` with our random UUID, never the email, so RevenueCat gets no direct
      identifier; don't set RevenueCat subscriber attributes (email, name) and don't send health data.
- [ ] RevenueCat DPA accepted; RevenueCat added to the privacy page ("Paid plan" section is ready to switch from
      "if" to present tense), DPIA §3 and App Privacy answers (Purchases → linked, not tracking).
- [ ] `delete_account` calls RevenueCat's delete-customer API (F-23); in-app copy tells her to cancel in Apple
      settings first (terms already say deleting doesn't cancel).
- [ ] Consumer Contracts Regulations 2013: Apple is the seller (merchant of record) and gives the 14-day
      cancellation right and refunds through reportaproblem.apple.com; our terms point there. Don't add our own
      waiver wording that contradicts Apple's.
- [ ] Consumer Rights Act 2015: features promised for Plus must work; no "as is" exclusions (fixed in terms).
- [ ] **DMCC Act 2024 subscription contract rules** (Part 4 Ch 2): draft Consumer Subscription Contracts
      (Cancellation and Information) Regulations 2026 were laid on 19 Oct 2026 for contracts made **on or after
      1 January 2027** (subject to approval by both Houses), so they will apply at a Q1 2027 launch. Duties: key
      pre-contract information shown together (not behind a link); reminder notices on a durable medium before a
      free trial or discount ends and about every 6 months on monthly plans; 14-day initial cooling-off (longer if
      the trader fails to inform) and a renewal cooling-off; refunds within 14 days; an online exit and an
      end-of-contract notice within 24 hours. The duties fall on "the trader", which for in-app purchase is Apple,
      but how duties split between store and developer is unclear in the draft guidance: don't make trial or
      price claims in the app that Apple's flow doesn't back, and re-check when the guidance is final.
- [ ] Never write plan or quota from the client; `require_plus` on paid endpoints (already the rule).
- [ ] Price shown in GBP including VAT.

## 6. Owner-only actions

1. **Fill the placeholders in `backend/app/routers/legal.py`**: `CONTROLLER_ADDRESS`, `ICO_REGISTRATION`; set
   the server setting `LEGAL_CONTROLLER` to the legal name of the person or company (sole trader name or
   "X Ltd"), and `SUPPORT_EMAIL` to a support mailbox (today a personal Gmail; also `SUPPORT_EMAIL` dart-define in
   the app). `tests/test_legal_pages.py` fails until the `[OWNER: ...]` values are gone, by design.
2. **Pay the data protection fee** to the Information Commission (tier 1 is £52, or £47 by direct debit; no exemption fits a health app) and put the number on the page.
3. **Consent wording**: change "It is kept in the EU" to the UK and bump `CONSENT_VERSION` (F-04). Optionally
   add "Withdraw by emailing us" to point 4.
4. **Accept DPAs** with Supabase, Google Cloud, Render, Resend (and RevenueCat before billing); keep copies; check
   each one's UK transfer terms (F-07).
5. **Render**: decide between cutting it to Basket Buddy only (recommended) and keeping it disclosed (F-05);
   redeploy or redirect its `/privacy` and `/terms`.
6. **Remove `LLM_API_KEY`** from Cloud Run and Render, or approve the server switch for `/chat` (F-06).
7. **Supabase Pro** before launch (backups; no 7-day pause).
8. **App Store seller**: move the app to an organisation account owned by the controller (F-30); redo App
   Privacy answers (now: Contact Info, Health & Fitness, Identifiers (user ID); no Usage Data, since there is no
   analytics; Purchases only when billing goes on).
9. **DPIA**: correct §3 (no Mixpanel package; Render row; request logs), §4 (no in-app export), add a children's
   code section, fill §6 breach steps, sign.
10. **Complaints process**: who reads the mailbox, a log, acknowledge within 30 days.
11. **Decide retention for inactive accounts** (F-11) and for the website tables (F-31).
12. **Confirm** the owner rule on "not a medical service" in the terms (F-29), then deploy with the gcloud line
    in CLAUDE.md. Nothing has been deployed, pushed or committed.

## 7. Sources

ico.org.uk blocked automated reading on 1 Dec 2026, so the ICO points below come from search results that link to ICO
pages and should be read on the page itself. Facts marked "unverified" in this report were not confirmed on a primary page.

**Law and commencement**
- UK GDPR Arts 5, 6, 7, 9, 12–15, 17, 20–22, 28, 32–34, 44–46: https://www.legislation.gov.uk/eur/2016/679/contents
- Data Protection Act 2018 (s9 age 13; s123 children's code; s164A complaints): https://www.legislation.gov.uk/ukpga/2018/12/contents
- Data (Use and Access) Act 2025: https://www.legislation.gov.uk/ukpga/2025/18/contents
- DUAA commencement plan (5 Feb 2026 main stage; 19 June 2026 complaints; 30 Sept 2026 Information Commission): https://www.gov.uk/guidance/data-use-and-access-act-2025-plans-for-commencement
- SI 2026/82 (Commencement No. 6): https://www.legislation.gov.uk/uksi/2026/82/made
- Information Commission takes over from the ICO: https://www.gov.uk/government/news/information-commission-succeeds-the-ico-as-uks-data-protection-regulator
- Complaints duty commentary (CMS): https://cms.law/en/gbr/legal-updates/data-use-and-access-act-2025-new-statutory-rules-on-handling-data-protection-complaints-from-19th-june-2026
- PECR 2003: https://www.legislation.gov.uk/uksi/2003/2426/contents ; DUAA PECR changes and fines (Blake Morgan): https://www.blakemorgan.co.uk/data-use-and-access-act-2025-privacy-and-electronic-communications-regulations/ ; ICO storage and access guidance, 29 Apr 2026 (Hunton): https://www.hunton.com/privacy-and-cybersecurity-law-blog/uk-ico-publishes-guidance-on-storage-and-access-technologies

**ICO guidance**
- Special category data, conditions (explicit consent needs no appropriate policy document): https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/special-category-data/what-are-the-conditions-for-processing/
- Right to be informed (Art 13 list): https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/individual-rights/the-right-to-be-informed/
- Children's code, 15 standards: https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/faqs-on-the-15-standards-of-the-children-s-code/
- UK Extension to the EU–US DPF: https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/international-transfers/adequacy-regulations/how-does-the-uk-extension-to-the-eu-us-data-privacy-framework-work
- Data protection fee: https://ico.org.uk/fee-guide and https://www.gov.uk/data-protection-register-notify-ico-personal-data/how-much-it-costs
- Personal data breaches (72 hours): https://ico.org.uk/for-organisations/report-a-breach/personal-data-breach/
- Direct marketing and PECR: https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/
- EU adequacy for the UK renewed 19 Dec 2025, to 27 Dec 2031: https://europa.eu/newsroom/ecpc-failover/pdf/ip-25-3059_en.pdf

**Consumer and subscription law**
- Consumer Contracts Regulations 2013, reg 37 (digital content waiver): https://www.legislation.gov.uk/uksi/2013/3134/regulation/37
- Consumer Rights Act 2015: https://www.legislation.gov.uk/ukpga/2015/15/contents
- DMCC Act 2024 subscription contracts (gov.uk): https://www.gov.uk/government/publications/subscription-contracts ; draft regulations of 19 Oct 2026 (CMS): https://cms.law/en/gbr/legal-updates/uk-subscription-contracts-the-government-publishes-the-missing-detail
- Apple UK Media Services Terms (14-day withdrawal, refunds): https://www.apple.com/uk/legal/internet-services/itunes/uk/terms.html

**Apple**
- App Review Guidelines (3.1.2 subscriptions; 5.1.1 privacy, account deletion, regulated fields): https://developer.apple.com/app-store/review/guidelines/
- Schedule 2 (s3.8(b) subscription disclosure): https://developer.apple.com/support/downloads/terms/schedules/Schedule-2-and-3-English-UK.pdf ; explainer: https://www.revenuecat.com/blog/engineering/schedule-2-section-3-8-b
- Standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
- Account deletion and Sign in with Apple token revocation: https://developer.apple.com/support/offering-account-deletion-in-your-app/

**Processors**
- RevenueCat privacy policy: https://www.revenuecat.com/privacy ; DPA: https://www.revenuecat.com/dpa ; sub-processors: https://www.revenuecat.com/subprocessors ; App Privacy data: https://www.revenuecat.com/docs/platform-resources/apple-platform-resources/apple-app-privacy ; deleting customers: https://www.revenuecat.com/docs/dashboard-and-metrics/customer-history/manage-users
- Resend DPF certification: https://resend.com/changelog/data-privacy-framework-certification ; regions: https://resend.com/docs/dashboard/domains/regions
- Render DPF certification: https://render.com/changelog/render-achieves-certification-under-the-eu-us-data-privacy-framework
- Vercel DPF: https://vercel.com/kb/guide/is-vercel-certified-under-dpf
- Supabase DPA: https://supabase.com/legal/dpa ; transfers FAQ: https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq
- Google Cloud Logging retention (`_Default` 30 days): https://docs.cloud.google.com/logging/docs/store-log-entries
- DPF list (check each provider's UK Extension status here): https://www.dataprivacyframework.gov/list

**Juno (note)**
"Juno health" most likely means **Juno: Chronic Illness Support** (SharedGenes, Inc., US), an AI symptom companion;
"My Juno Health: AI Doctor" is a different app. Its policy (https://junocompanion.com/privacy, updated 25 Nov 2026)
relies on explicit consent for health data, names a UK/EU representative and a DPO, and also uses Supabase and
RevenueCat. Ideas worth taking: a plain summary at the top (now added), a clear list of what it never does
(no sale, no ads, no AI training: now added), retention given for each kind of data (now added), and saying
plainly that its encryption is not end-to-end (now added). It also filters symptom text out of analytics and logs:
keep that rule if analytics ever comes back. Unlike Zeeba it sends health text to AI, which Zeeba does not do at launch.
