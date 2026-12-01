# Zeeba Health: missing features (1 Dec 2026)

What comparable health apps for women have that this app lacks, and what a UK health app is expected to do
with data across its life cycle. Checked against the code on branch `flutter` on 1 Dec 2026.

How to read it:

- **Competitor facts** come from the store listings and pages under Sources. Most of that is the developers'
  own marketing copy. "Search summary" means the page itself could not be opened and the fact comes from a
  search result's summary of it.
- **Status here** was checked in the code; the file named is the evidence.
- Rows that `policy.md` already covers carry its finding number (for example F-25).
- **Blocked by product rules** means the feature conflicts with a rule in `CLAUDE.md` (no diagnosis, no risk
  score, no personal cycle or fertility prediction, no streaks; chat, analytics and Friends off). It is listed
  so the gap is known, not as a recommendation. The owner decides.
- This is a reading of public sources, not legal advice.

**"Juno health" is three different products:**

- **Juno: Chronic Illness Support** (SharedGenes, Inc., US; on the UK App Store, 16+). An AI chat symptom
  companion that makes a PDF for doctors and lists endometriosis and PCOS among many conditions. This is the
  nearest competitor.
- **Juno – Family Health Advice** (Forward Clinical Ltd, UK). Parents message NHS paediatricians and midwives.
  A different job from Zeeba's; its CQC status was disputed in the press.
- **Juno Bio** (London). A home vaginal microbiome test kit. No app found.

## Top 10 by value for launch

1. **In-app "Download my data".** The server route exists and the app has no button. Flo, Clue, Bearable and
   Juno all offer export (F-25).
2. **Withdraw health consent without deleting the account**, plus revoking the Sign in with Apple token on
   deletion (F-15, F-22).
3. **Fix the stale "where it's kept" statements** in the app, the consent screen and the live pages
   (F-02, F-04). London hosting is a selling point that the app currently misstates.
4. **A retention rule for inactive accounts and for the website tables**, and drop the old unused tables
   (F-11, F-31).
5. **A written breach runbook and a complaints log.** The privacy page promises both; neither exists as a
   process (F-13, F-20).
6. **"Find a specialist" (the Reach pillar).** The fixed purpose promises it in v1; the app has only a reading
   page on referrals.
7. **Search and filter in notes, and a "highest pain each week" chart.** Clue has search; Phendo and Bearable
   have reviews and trends.
8. **Medication and appointment reminders.** Bearable and Juno have them; the app has one daily reminder.
9. **Privacy-safe crash reporting** (none today), with the privacy page and DPIA updated in the same change.
10. **Accessibility basics competitors ship:** dark mode and more languages (Juno has 15, Clue 27; the app has
    `en-uk.json` only and a fixed light theme).

Not in the top 10 because each needs an owner decision first: community, AI chat, partner sharing,
predictions, condition self-assessments, correlation "insights", Apple Health sync.

## Product features

| Feature | Who has it | Status here (evidence) | Notes |
|---|---|---|---|
| **Recording** | | | |
| Large fixed symptom list (70 to 200+ items) | Flo (70+), Clue (200+), Frendo, Phendo | Partial: free text plus seven topic chips (`today.topic_*` in `en-uk.json`); chips for bleeding, bowel, urine, skin, tiredness (`packages/zeeba_shared/lib/src/domain/capture/holistic.dart`) | Her own words are the product; a long list is optional |
| Mood, energy and sleep as their own scales | Bearable, Balance, Juno | Partial: "mood" and "tired" topics, "Broken sleep" as an impact (`domain/records/fields.dart`); no scales | Low cost; counts only |
| Medication log with dose reminders | Bearable, Juno, Frendo (logs medications) | Partial: "Treatments tried" with "did it help" (`record_kinds.dart`); no schedule or reminder | Keep it a record, not treatment advice |
| Copy yesterday's entry in one tap | Juno | Missing; back-dating exists in the capture sheet but there is no "Yesterday" shortcut (`suggestion.md` 2.9) | |
| Activities, diet and trigger logging | Bearable, Frendo, PCOS Tracker | Missing | Fine as her own notes; see correlations below |
| Weight, glucose, hormone or lab results | PCOS Tracker App (weight), Posiva (hormones, glucose) | Missing | New kind of data: consent wording, privacy page, DPIA and a `CONSENT_VERSION` bump first |
| Photo or document attachments on a note | Juno (uploaded documents) | Missing: `image_picker` is used only in chat (`lib/views/components/chat/attach_sheet.dart`), which is off | New kind of data: privacy page and DPIA first |
| Contraception logging | Clue | Missing | Needs owner decision (fixed purpose: not a fertility tool) |
| Ovulation tests, basal temperature | Flo, Natural Cycles | Missing | **Blocked by product rules: needs owner decision** |
| Free painting of pain on the body | none found | Missing: 49 tappable regions only (`capture/body_map.dart`) | The owner asked to be reminded of this |
| **Insight and charts** | | | |
| Period, ovulation and fertile-window predictions | Flo, Clue, Natural Cycles, Allura | Not shown. But `computeCyclePrediction` still exists in `domain/algorithms/cycle_prediction.dart`, and `cycle_phase.dart` reads `nextPeriodStart` | **Blocked by product rules: needs owner decision.** Worth checking that no screen can show it: `CLAUDE.md` says prediction code was removed |
| PCOS / endometriosis self-assessment | Flo Symptom Checker (its listing says not available in the UK or EU), Frendo (called a screening tool by a third party) | Missing by design | **Blocked by product rules: needs owner decision** |
| Perimenopause score or stage estimate | Flo, Natural Cycles | Missing | **Blocked by product rules: needs owner decision** |
| Correlations between symptoms and sleep, food, medication | Bearable, Juno ("patterns and triggers") | Missing | **Needs owner decision.** An automatic "X is linked to Y" suggests a cause. A side-by-side view of her own counts may be acceptable |
| Symptom forecasts | Clue | Missing | **Blocked by product rules: needs owner decision** |
| Monthly or weekly review | Phendo, Bearable | Partial: Evidence overview and tiles (`timeline/patterns_view.dart`); no periodic summary | Counts only, no verdict wording |
| Body map of where pain was logged, in insights | Phendo | Partial: zones listed as text in `patterns_view.dart`; the map itself is only in capture | |
| Pain-over-time chart | Bearable, Phendo | Partial (`suggestion.md` 3.2 proposes "highest number each week") | |
| Search across entries | Clue | Missing: the only search is for chats | |
| **Sharing with clinicians** | | | |
| Doctor report as PDF | Juno, Clue (Plus), Flo (cycle report), Balance | Have it: `doctor_screen.dart`, `utils/platform/doctor_pdf.dart` | Free here; Clue charges for it |
| Password-protected export file | Flo, Clue (secondary source) | Missing: the PDF goes to the share sheet unprotected (`shared_pdf.dart`) | Optional |
| Share link or "send to clinician" | none verified | Missing | In `release-plan.md` for days 91 to 180 |
| Find a specialist or clinic | none verified | Missing: only the reading page "Referrals and your options" (`domain/learn/pages.dart`) | Promised in the fixed purpose (Reach) |
| Appointment reminders | Juno (through optional Gmail suggestions) | Partial: appointments are records; no reminder | Local notification only, no email access |
| **Community and content** | | | |
| Community feed or forum | Juno, Balance, Clue Community, Flo Secret Chats | Missing; Friends is off | **Blocked by product rules: needs owner decision.** A third-party review of Balance flags users sharing medical details in its community |
| Partner or family sharing | Flo for Partners, Clue Connect (one listing) | Off: `backend/app/routers/connections.py` exists, feature gated | **Blocked by product rules: needs owner decision** |
| Article library | Clue (400+), Flo, Balance | Partial: three reading pages (endometriosis, PCOS/PMOS, referrals) | More pages are allowed if kept apart from her data |
| Live sessions with clinicians | Balance+ | Missing | Not a launch item |
| AI chat companion | Juno, Allura | Off: `chat_screen.dart` and `backend/app/routers/chat.py` exist | **Blocked by product rules: needs owner decision** |
| **Wellbeing** | | | |
| Pacing or energy support | Juno (spoon theory) | Missing | Needs owner decision (drifts from "record and prove") |
| Breathing exercise, mini-game | Juno | Missing | Same |
| Streaks or challenges | Balance+ ("challenges") | Missing by design (`milestones_bloc.dart`: a total that only goes up) | **Blocked by product rules** |
| **Integrations** | | | |
| Apple Health / Health Connect | Bearable, Natural Cycles, Juno (per its policy), Clue (one listing) | Missing: no health package in `pubspec.yaml` | `release-plan.md` says not for launch. Apple 5.1.3 and Google Play Health Connect rules then apply |
| Wearables (Oura, Apple Watch, Fitbit, WHOOP) | Clue, Natural Cycles, Bearable (Fitbit) | Missing | Not a launch item |
| Home-screen widgets, Live Activity | Juno, Bearable | Missing | A widget would show health data on the lock screen |
| **Accessibility and localisation** | | | |
| Dark mode | Bearable | Missing: fixed light theme (`lib/styles/app_theme.dart`) | Owner chose light only |
| Many languages | Clue (27), Flo (21), Juno (15) | Missing: `assets/locale/en-uk.json` only | UK launch; consider Welsh later |
| Voice input | Juno | Have it: on-device dictation (`utils/platform/dictation.dart`) | |
| Offline use | Juno | Have it: encrypted cache and outbox | |
| **Account and paid plan** | | | |
| Paid tier and purchase screen | Juno Pro (£4.49 a week to £99.99 a year), Clue Plus (£7.99 a month, £29.99 a year), Balance+ (£3.99 to £89.99), Bearable | Partial: built on 1 Dec 2026 behind `SUBSCRIPTIONS_ENABLED` (off). `lib/views/pages/profile/plus_screen.dart`, `lib/blocs/subscription_bloc.dart`, server `routers/billing.py`. Nothing is gated behind it yet | Waits for the owner's tier and price decision, a RevenueCat project and store products (`policy.md` §5) |
| Change password, sign out everywhere, in the app | not verified for competitors | Partial: server has `/auth/change-password` and `/auth/logout-all`; nothing in `lib/` calls them | Cheap to add |
| Restore across devices | Bearable | Partial: records sync; focus areas and the period-tool switch are phone-only (`suggestion.md` 1.5) | |
| Passcode or biometric lock | Bearable | Have it: `utils/platform/app_lock.dart`, `shell/privacy_cover.dart` | |

## Privacy and data life cycle

| Feature | Who has it or expects it | Status here (evidence) | Notes |
|---|---|---|---|
| **Collect** | | | |
| Explicit, versioned consent before any health data | UK GDPR Art 9(2)(a); ICO: "obtain valid consent" | Have it: `consent_screen.dart`, `consentVersion` in `lib/utils/config.dart`, server gate in `records.py` | Wording says "kept in the EU"; it is London (F-04) |
| Separate optional consents, changeable in settings | Clue | Not needed today (no analytics, AI or research); no settings place for future ones | Build when chat or analytics is switched on |
| Anonymous mode (health data not linked to name, email or IP) | Flo | Missing: an account needs an email | Large change; a possible later selling point |
| Age handling for 16 and 17 year olds | Juno (extra protections); the ICO children's code applies if under-18s are likely to use the app | Partial: tick box "I am 16 or over"; no children's code section in the DPIA (F-21) | 18+ is still an open owner decision |
| Collect only what is needed | Google Play health policy; UK GDPR Art 5(1)(c) | Partial: optional date of birth and cycle fields are collected with little use (`edit_profile_screen.dart`) | Say what each is for, or drop it |
| **Store** | | | |
| UK or EU hosting, stated plainly | Clue (Berlin) | Have it in fact (London); stated wrongly in the app: Ireland and US in `en-uk.json` (`profile.data_*`), shown by `profile/data_location.dart` | Top-10 item 3 |
| Certified security programme | Flo (ISO 27001 and 27701), Natural Cycles | Missing; no penetration test (`release-plan.md` item 20) | Later |
| Encrypted copy on the phone, no cloud backup | Apple 5.1.3(ii) | Have it: encrypted Hive boxes, key in the Keychain; Android `allowBackup="false"` | Not checked: whether the iOS files are excluded from iCloud backup |
| Screen hidden in the app switcher, screenshots blocked | not verified for competitors | Partial: `privacy_cover.dart` covers the app when inactive; no Android `FLAG_SECURE` found | |
| Database backups with a tested restore | UK GDPR Art 32 | Missing: the Supabase free plan has no backups (`3d-party.md`) | Owner: Pro before launch |
| **Use** | | | |
| No adverts, no sale, no AI training, stated up front | Juno, Clue; Apple 5.1.3(i) | Have it in `legal.py` ("In short") | Clue's and Bearable's App Privacy labels still declare tracking; Zeeba's would not |
| Analytics that exclude health text | Juno | Not applicable: no analytics, and no crash reporting either | A crash reporter is a new processor: privacy page and DPIA in the same change |
| Server AI route really off | n/a | Partial: `/chat` is still mounted and forwards to Groq if the key is set (F-06) | |
| **Share** | | | |
| Named processors with regions | Juno | Have it in `legal.py`; processor agreements not accepted (F-07); Render in the US can read the database (F-05) | |
| Controller name, address and ICO number | UK GDPR Art 13 | Missing: still placeholders in `legal.py` (two server tests fail on them) | Owner |
| User-controlled sharing only | all | Have it: she shares the PDF herself | |
| **Retain** | | | |
| Retention period per kind of data | Juno (30 days after deletion; backups 35 days; crash logs 12 months) | Partial: listed in `legal.py`; inactive accounts are kept for ever; no last-seen column | F-11 |
| Expired codes and old tables cleaned up | UK GDPR Art 5(1)(e) | Partial: expired `email_codes` rows linger (F-24); unused tables `cycle_predictions`, `cycle_logs`, `symptom_captures`, `emergency_contacts`, `health_metrics` still exist | |
| Website waitlist and research retention | same | Missing (F-31) | |
| **Delete** | | | |
| In-app account deletion | Apple 5.1.1(v); Google Play; all competitors | Have it: `DELETE /me`, Profile → Delete account | |
| Web page for deletion requests (Google Play needs a link) | Google Play | Partial: `support-site/index.html` explains deletion and gives an email, which is a personal Gmail | Needs the support mailbox |
| Withdraw health consent without deleting the account | Juno (processing stops within 15 days). Flo requires account deletion | Missing: no "withdraw" anywhere in `lib/`; email route only (F-15) | Top-10 item 2 |
| Delete single entries | Bearable, Juno | Have it: `DELETE /records/{id}` | |
| Revoke the Sign in with Apple token on deletion | Apple's account-deletion guidance | Missing: no "revoke" in `backend/app` (F-22) | |
| Delete the customer at the payment processor | UK GDPR Art 17 | Done in code on 1 Dec 2026 (`services/billing.py` `delete_customer`); only runs once billing is on (F-23) | Not deployed |
| **Export** | | | |
| In-app data download | Flo, Clue (per a secondary guide), Bearable, Juno | Partial: `GET /me/export` exists (`profiles.py`); nothing in `lib/` or `packages/` calls it (F-25) | Top-10 item 1; JSON, plus CSV for records |
| Import from another app | none found | Missing | Skip |
| **Breach and accountability** | | | |
| Breach handling (72 hours to the regulator, tell users at high risk) | Juno; UK GDPR Arts 33 and 34 | Have the wording in `legal.py`; no runbook (DPIA §6 unfilled, F-20) | Top-10 item 5 |
| Complaints process (duty from 19 June 2026 under the Data (Use and Access) Act 2025) | CMS commentary | Partial: wording in `legal.py`; no log or owner for the mailbox (F-13) | |
| Signed DPIA, ICO fee paid | ICO | Missing: draft DPIA, fee unpaid | Owner |
| Written "not a medical device" position | MHRA: an app that simply replaces a written symptom diary is unlikely to be a device; a symptom checker that matches symptoms to conditions is treated differently | Missing as a document (`release-plan.md` item 10) | The MHRA line came from a search summary: read the guidance PDF itself |

## Could not verify

- ico.org.uk refused automated reading (403). The ICO points here (the four tips, the outcome of the period-app
  review, the scope of the children's code) come from search summaries of ICO pages.
- Nothing was found on the "children's higher protection" change in the Data (Use and Access) Act, or ICO text
  on retention schedules and backups.
- Endometrix and Joii: no features found. Phendo and Frendo details come from store listings only.
- Clue Connect and Clue's Apple Health sync appear in one listing summary but not in the UK listing that was
  read. Clue's export steps come from a secondary guide.
- Natural Cycles partner view and Flo's retention period for inactive accounts: not found.
- Juno's Apple Health link is stated in its privacy policy only, not in its store listing.
- Google Play health policy wording came from search summaries: re-read the live policy before submitting.
- Competitor prices are from store listings on 1 Dec 2026 and change often.

## Sources

- Juno: Chronic Illness Support, UK App Store: https://apps.apple.com/gb/app/juno-chronic-illness-support/id6749455368
- Juno privacy policy: https://junocompanion.com/privacy
- Juno on Google Play (search summary): https://play.google.com/store/apps/details?id=com.junochat.app
- Juno – Family Health Advice (search summaries): https://appadvice.com/app/juno-family-health-advice/1521875885 ; https://www.healthcareitnews.com/news/emea/paediatrician-app-criticised-operating-without-cqc-registration
- Juno Bio (search summary): https://techcrunch.com/2020/09/30/juno-bio-launches-a-vaginal-microbiome-test-kit-targeting-the-womens-health-data-gap/
- Flo, UK App Store: https://apps.apple.com/gb/app/id1038369065 ; Symptom Checker: https://flo.health/product-tour/symptom-checker ; data and privacy (search summary): https://flo.health/your-data-and-privacy
- Clue, UK App Store: https://apps.apple.com/gb/app/id657189652 ; managing data (search summary): https://helloclue.com/articles/how-to-use-clue/how-you-can-manage-your-data-in-clue ; export guide (secondary): https://www.positioniseverything.net/how-to-export-and-back-up-period-tracking-data-without-cloud-sync/ ; Mozilla review: https://www.mozillafoundation.org/en/privacynotincluded/clue-period-cycle-tracker/
- Natural Cycles (search summaries): https://apps.apple.com/gb/app/id765535549 ; https://femtechinsider.com/natural-cycles-launches-perimenopause-app-mode-and-wearable-band/
- Balance, UK App Store: https://apps.apple.com/gb/app/id1503345959 ; third-party review (search summary): https://healthify.nz/apps/b/balance-app
- Bearable, UK App Store: https://apps.apple.com/gb/app/bearable-symptom-tracker/id1482581097
- Frendo, UK App Store: https://apps.apple.com/gb/app/frendo/id1561722663 ; review (search summary): https://healthify.nz/frendo-endometriosis-tracker-app
- Phendo (search summary): https://apps.apple.com/us/app/phendo/id1145512423
- PCOS apps (search summaries): https://apps.apple.com/gb/app/pcos-tracker/id1462891293 ; https://apps.apple.com/us/app/id6760195370 ; https://apps.apple.com/us/app/id6743565191
- ICO period and fertility app review (403 on fetch; search summaries): https://ico.org.uk/about-the-ico/media-centre/news-and-blogs/2024/02/ico-urges-all-app-developers-to-prioritise-privacy ; https://ico.org.uk/about-the-ico/media-centre/news-and-blogs/2023/09/ico-to-review-period-and-fertility-tracking-apps
- ICO children's code (search summary): https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/likely-to-be-accessed-by-children/
- Data (Use and Access) Act 2025 (search summaries): https://www.gov.uk/guidance/data-use-and-access-act-2025-data-protection-and-privacy-changes ; https://ico.org.uk/about-the-ico/what-we-do/legislation-we-cover/data-use-and-access-act-2025/the-data-use-and-access-act-2025-what-does-it-mean-for-organisations ; https://cms.law/en/gbr/legal-updates/data-use-and-access-act-2025-new-statutory-rules-on-handling-data-protection-complaints-from-19th-june-2026
- MHRA software guidance (search summaries): https://www.gov.uk/government/publications/medical-devices-software-applications-apps ; https://assets.publishing.service.gov.uk/government/uploads/system/uploads/attachment_data/file/1103566/Appendix_1_-_symptom_checkers.pdf
- Apple App Review Guidelines (read: 1.4.1, 5.1.1(v), 5.1.3): https://developer.apple.com/app-store/review/guidelines/ ; account deletion: https://developer.apple.com/support/offering-account-deletion-in-your-app
- Google Play (search summaries): account deletion https://support.google.com/googleplay/android-developer/answer/13327111 ; health apps https://support.google.com/googleplay/android-developer/answer/13996823 ; declaration https://support.google.com/googleplay/android-developer/answer/13996367
