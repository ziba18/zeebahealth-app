# Zeeba Health: UI and UX suggestions

Review of the Flutter app on branch `flutter`, 1 Dec 2026. Written from reading the code and `assets/locale/en-uk.json`, not from running the app on a phone, so anything about "how it feels" is a reading of the code and should be checked on a device.

All suggestions respect the rules in CLAUDE.md: ChatGPT-neutral palette, one knitted Wren (never on Doctor or the PDF), no streaks, no confetti on a symptom entry, no diagnosis, score, likelihood, "fertile" or predictions, "Pain" said plainly, "health" not "women's health", period tracker stays an optional tool. Anything that would touch a rule is in the last section, "Needs owner decision".

Priorities: **P0** fix before launch. **P1** should be done for launch. **P2** polish, can wait.

What is already good (keep it): recording a day is two taps (slide, Save) and works offline ("Saved on this phone"); Reduce Motion is honoured almost everywhere; the pain slider has a digit on the thumb so colour is never the only signal (`lib/views/components/kit/pain_slider.dart:8`); Dynamic Type is capped sensibly rather than ignored; the tab bar is labelled and has a selected state that is not colour only (`main_tab_bar.dart:144`); the Doctor tab leads with the report; deletes are confirmed and say they cannot be undone.

---

## 1. Onboarding and sign-in

**1.1 (P1) Too many screens before the first pain number.** First run is Welcome, Intro (3 pages), Register, Verify email code, Consent, Name, "What would you like to keep a record of?", "Do you have periods?" (plus a date screen), Reminders, Ready (fake wait), then Today. That is 10 to 12 screens (`lib/router/app_routes.dart:56-67`, `welcome_screen.dart:49`, `intro_screen.dart:51`).
Suggestion: (a) drop the Intro carousel or fold its three lines (Record, Prove, Reach, `en-uk.json:11-18`) onto the Welcome screen; the headline already says it. (b) Move Reminders to after her first saved entry ("Want a nudge tomorrow?") where she has a reason to say yes. (c) Keep Name, Focus and Periods, but let every one be skippable with one tap. Consent and email verification must stay before any health data (CLAUDE.md), so the order of those cannot change.

**1.2 (P1) The "Ready" screen makes her wait about 2.3 seconds for nothing.** Three lines "Record ready / Charts ready / Report ready" tick off on a timer, not on real work (`lib/blocs/onboarding_ready_bloc.dart:13-14, 47-60`). Under Reduce Motion it is skipped, which shows it is not needed.
Suggestion: show the final state straight away with the "Write my first note" button enabled. If you keep the animation, make the button tappable at once so a fast user is never held up.

**1.3 (P1) "Just {n} quick questions" can be wrong.** The count text and "Question X of Y" (`en-uk.json:483, 490`) change depending on whether she has periods and which branch she is on. Check that the total never changes mid-flow; if it can, say "A few quick questions" and drop "X of Y".

**1.4 (P1) Password reset can end in "we delete your account".** When email reset is off, the copy tells her to email support so "we can delete the account so you can start again" (`en-uk.json:78`). For someone with a record that is the worst outcome. Make sure reset by email is on before launch; if it must stay off, say "we will help you get back in" and have support verify rather than delete.

**1.5 (P2) Focus areas and the period-tool choice live on the phone only** (`lib/blocs/focus_bloc.dart:14-34`, `lib/periodTool` note in CLAUDE.md). A new phone or reinstall silently resets what goes first on Today and turns the period tool off again. Say so in Settings ("kept on this phone"), or sync them with the profile.

**1.6 (P2) Back from the first onboarding step goes to Welcome while she is signed in** (`lib/views/components/onboarding/scaffold.dart:99-103`, fallback `context.go(Routes.welcome)`). Hide Back on the first step, or make it a quiet "Sign out" so it is not a trap.

**1.7 (P2) Social sign-in buttons and email form order.** "Continue with Apple / Google / email" and "or use your email" are fine, but the password hint "Tap Show to check it" (`en-uk.json:40`) points at a control the screen reader calls "Show password" (`onboarding.show_password`). Say "Use the Show button to check it".

---

## 2. Today and capture

**2.1 (P1) The most visible text on a hard day is a disclaimer.** The Today footer says "Zeeba Health can't diagnose..." (`en-uk.json:959`, shown at `today_screen.dart:200-210`), and the same safety line repeats on Profile (`profile_screen.dart:269`) and Doctor (`doctor_screen.dart:~228`). Three disclaimers in three tabs add noise. See also "Needs owner decision" (owner said not to lead with it).
Suggestion: keep one safety line (the `shell`/`safety_text` one: "If you feel very unwell or you're worried, contact your GP, NHS 111 or 999") on Profile only, and drop it from Today and Doctor.

**2.2 (P0) Developer text reaches users in the capture sheet.** "Voice notes come with the App Store version. For now, tap the microphone on your keyboard to dictate." (`en-uk.json:126`, shown at `capture_sheet.dart:411`). In a store build this is wrong and confusing.
Suggestion: when dictation is not available, show "Tap the microphone on your keyboard to dictate" or nothing at all.

**2.3 (P1) Topic chips are matched by English label.** `QuickRows` finds rows with `r.label == 'Bleeding'` and `r.label == 'Pain'` and filters with `primary.contains(r.label)` (`today_cards.dart:822-846, 862`). It works today because the labels are never translated, but renaming any chip silently breaks Bleeding opening its sheet. Use the `key` field (`'bleeding'`) for logic and keep `label` for display only.

**2.4 (P1) Chips are 48 high but the capture sheet's "Speak / Type" pair and the note topics all open the same sheet with a hidden tag.** The tag strings ("Pain today", "Tired") are stored as data (`today_cards.dart:795-805`). Make sure the tag is never shown back to her as if she wrote it (the code comment says it is not; add a test).

**2.5 (P1) After saving, the toast is the only confirmation and it vanishes in 3 seconds** (`tokens.dart:292`, `toast.dart:59-62`). On Today she sees "Done for today", which is good. But in the capture sheet, a failed or pending save should stay on screen until she dismisses it.
Suggestion: keep error and "saved on this phone" messages visible longer (8 s, or until tapped), and keep 3 s only for plain success.

**2.6 (P1) Offline notice looks like a success.** "No connection. Showing what is saved on this phone." is shown with the same green tint and green check as "Saved" (`main_shell.dart:57-59`, `toast.dart:179-196`). A warning styled as success is confusing and the check mark reads as "all good".
Suggestion: give the toast a neutral/grey `info` style with a "cloud-off" icon for offline, and keep green for saved.

**2.7 (P2) Today after the first entry puts "Add another number" above "Speak / Type".** The caption "Something changed? Add to today any time." is good. But a second pain number needs a tap on "Add another number" and then a slide and Save; for flare days she may want to add several. Consider a time-of-day label on each entry in the "today" list so two numbers on one day read as two moments.

**2.8 (P2) The "short phone" layout drops the date** (`today_screen.dart:133-137`) so on an iPhone SE nothing says what day she is recording for. Keep the date as a small caption in the check-in card header (it is already there: `formatDay(today)` at `today_cards.dart:446`), and make sure it does not clip with large text.

**2.9 (P2) Recording a past day.** The capture sheet supports a past date ("Note for {day}", `en-uk.json:139`) but Today has no obvious way to log yesterday ("I forgot last night"). Add a quiet "Yesterday" chip next to the date in the check-in card.

**2.10 (P2) Dead code on Today.** `WeekDashboard`, `PillarHeader`, `GhostNoteCard`, `LatestNoteCard` are ported but not used (`today_cards.dart:1-5`). Delete or gate them; they carry strings (`today.week_in_way_1` and `_2`, `today.day_letters`) that split a sentence across keys and will be hard to translate.

---

## 3. Evidence

**3.1 (P1) Tab reset throws away her place.** Every tab press resets that tab's stack to its root, even when she switches away and back (`main_shell.dart:63-67`). If she is in the middle of editing a note, glances at Doctor, and comes back, the edit screen is gone. The comment explains this avoids stale notes, but the cost is real.
Suggestion: only reset when she taps the tab she is already on; when switching tabs, restore the stack and rely on the existing "This note isn't here any more" message for a deleted note.

**3.2 (P1) The Overview opens with a sentence and weeks, but no way to see "how bad over time".** It shows "Symptoms on N of the last M days", weeks shaded by number, and tiles (`patterns_view.dart:120-215`). A doctor-facing evidence tool is helped by one plain chart of her highest pain number per week (counts of her own entries, no trend wording, no verdict).
Suggestion: add a "Highest number each week" bar or dot chart under the weeks card, with the same text equivalent the other charts have. This is her own data shown back; it is not a score.

**3.3 (P1) Segmented control is 32 high.** `ZHeights.segmented = 32` (`tokens.dart:259`) is used for the Overview / Notes / Calendar switch and the Doctor range switch. Apple's minimum is 44. The code comment says a 48 hit area is used for some controls (`controls.dart:787`); confirm the segmented control does the same, and if not, extend the tap area.

**3.4 (P1) Empty chart states are quiet but not guiding.** "Charts appear after {n} days of notes" (`en-uk.json:~881`) is honest. Add a progress line she can act on: "3 of 7 days. Add today to get closer", using counts only (no streak, no percent).

**3.5 (P2) The key for the calendar is long text read aloud before the grid** (`en-uk.json:797`). Collapse it into a visible legend row for sighted users and keep the long version as the semantics label.

**3.6 (P2) Period tracker button on Calendar.** Only shown when the tool is on, which is right. Make sure the same empty state ("This tool is off" with a Turn on button, `en-uk.json:550`) is reachable from Profile > Tools without going through Evidence.

---

## 4. Doctor report

**4.1 (P1) A decorative photo sits above the report.** The Doctor tab opens with a 168 pt photo (`doctor_screen.dart:~109-125`), which pushes the report preview and the Share bar's content below the fold on small phones. The tab's job is "get the report out".
Suggestion: remove the photo from this tab, or shrink it to a thin header strip and show it only when the report is empty. It also loads a 115 KB asset every visit.

**4.2 (P1) The promise says "one page"; the preview says "about 2 pages".** Today: "Everything you record goes into one page" (`en-uk.json:1046`), Intro: "Take one clear page to your doctor" (`en-uk.json:17`), but the preview computes a page count with an estimate (`document_preview.dart:172-190`, "about {n} pages").
Suggestion: (a) say "your report" everywhere instead of "one page", or (b) make page 1 genuinely stand alone (evidence pack first, as CLAUDE.md describes) and say "page 1 is the summary". Also build the real PDF to get the real page count instead of an estimate.

**4.3 (P1) Disabled Share and Print give no visible reason.** When the report is empty or busy the buttons are greyed and only the screen-reader hint says why (`doctor_screen.dart:~655-690`, `en-uk.json:~310`). Show a one-line caption above the bar: "Add a note to make your report".

**4.4 (P1) Tab is "Doctor", page title is "For my doctor".** `shell.tab_doctor` is "Doctor" (`en-uk.json:775`), the screen title and the older guide key say "For my doctor" (`en-uk.json:298, 456`), and body copy says "the For my doctor page" (`en-uk.json:342`). Pick one name. "Doctor" is shorter on the tab bar; use "For my doctor" only as the screen title or use one everywhere.

**4.5 (P2) Report options are one tap away but hidden** behind a "Change" link (`doctor_screen.dart:~384`). Good. Add the visit type ("This visit is...") to that summary line so she can see at a glance what the report is set for.

**4.6 (P2) Learn pages and questions.** "Choose from common questions" is helpful. Cap shown as "{n} of 8" is good; also show the cap before she reaches it ("up to 8").

**4.7 (P2) PDF sharing should confirm what leaves the phone.** Add one line under Share: "Your PDF is made on this phone" (if true), so a privacy-minded user knows nothing is uploaded. Check this is true before writing it.

---

## 5. Profile and settings

**5.1 (P0) "Where your notes are kept" is out of date.** It says the database is "in Ireland (EU)" and the server "runs in the United States" (`en-uk.json:647-648`, flagged in `lib/views/pages/profile/data_location.dart:5-8`). CLAUDE.md says database and server are now in London (24 Nov). The consent line also says "kept in the EU" (`en-uk.json:95`). A wrong privacy statement is a trust and legal problem.
Suggestion: update all three lines to match the real setup (London database and server) and keep the privacy page and DPIA in the same change. Needs the owner's wording sign-off because it is a legal statement, but the current text is wrong.

**5.2 (P1) No "export my data".** Profile has Delete account but no way to download her records (UK GDPR portability) (`profile_screen.dart:~236-265`). The PDF is a report, not her data.
Suggestion: add "Download my data" (JSON or CSV) under Account. It also builds trust: she can leave.

**5.3 (P1) Account deletion is a confirm card far down the page** and the page scrolls to it (`profile_screen.dart:~290-310`). Fine, but the confirm should require a deliberate second action (type "DELETE" or hold to confirm) since it is permanent and there are no backups on the free plan.

**5.4 (P2) Profile is long, with five groups and its own Rise animation per group** (`profile_screen.dart:136-262`). Consider collapsing Privacy lines into one row that opens a page, so Account actions are not buried.

**5.5 (P2) "Friends" is off but its copy still talks about "cycle phase"** (`en-uk.json:619, 693-695`). It is gated by `friendsEnabled = false`, so users never see it. Keep it gated; see "Needs owner decision" before it ever returns.

**5.6 (P2) Edit details asks for "Usual days between periods" and "period length"** (`en-uk.json:~660`). Say what it is used for ("Used for the cycle ring only" if true) or hide when the period tool is off or she said she has no periods.

---

## 6. Accessibility

**6.1 (P0) The not-found screen is a placeholder.** `NotFoundScreen` shows the raw text "NotFoundScreen" with no way back (`lib/views/pages/shell/not_found_screen.dart:9`, wired at `lib/router/go_router.dart:19`). A bad deep link or a stale route lands here: a dead end.
Suggestion: a simple screen with "That page isn't here" and a "Go to Today" button (or "Go to Welcome" if signed out).

**6.2 (P1) Several tap targets are under 44 pt.** `ZHeights.chip = 36`, `addChip = 36`, `datePill = 36`, `segmented = 32` (`tokens.dart:254-262`; used at `controls.dart:700, 913`). Where the visible shape is smaller, expand the hit area to 44 (use the existing `minHit`, which is used only once at `pain_slider.dart:360`).

**6.3 (P1) Text below 12 pt.** Tab label is 11 (`main_tab_bar.dart:299`), chart axis text is 10 to 11 (`dash.dart:278`, `report_dashboard.dart:334, 415, 489`, `recent_strip.dart:141, 161`, `patterns_view.dart:494, 872`). Most of these are not scaled by Dynamic Type through `Txt` and are hard-coded. Minimum 12 for anything she must read, and let chart labels grow with the text size up to a cap.

**6.4 (P1) White text on the bleeding colour.** `onClay` (white) on `clay` `#E8562A` is about 3.6:1, below the 4.5:1 needed for small text (`tokens.dart:35-37`; used for day numbers at `month_calendar.dart:210`). Use a darker clay for filled day cells or put dark ink on a light clay tint, as spotting already does.

**6.5 (P1) Toast time is too short for assistive tech.** 3 seconds (`tokens.dart:292`). The toast is a live region, which helps, but sighted low-vision users can miss it. Raise to 5 to 6 seconds, and pause the timer while it is being touched.

**6.6 (P2) No high-contrast or bold-text handling.** The theme is fixed light (`app_theme.dart:15`) and nothing reads `MediaQuery.highContrast` or `boldText`. At least honour bold text for body copy and make the hairlines (`E5E5E5`) and card borders (10% black) stronger when high contrast is on. Hairlines are fine as decoration but the card edge is how some people see a card.

**6.7 (P2) Light only, by owner choice.** Fine for now, but check Smart Invert and the iOS "Increase contrast" setting render the neutral palette correctly.

**6.8 (P2) Screen reader order on Today.** The greeting header, state line, check-in card and chips all have good labels. Add an explicit `Semantics(sortKey)` or check with VoiceOver that "Done for today" is read before the entries list, and that the hidden-by-opacity greeting (`today_screen.dart:~250`, opacity 0 during tour) is also excluded from semantics, not just invisible.

---

## 7. Copy and British English

**7.1 (P1) Straight and curly apostrophes are mixed.** 73 strings use ’ and 14 use ' (for example `capture.save_failed` `en-uk.json:~143`, `timeline.note_gone`, `records.*`, `timeline.delete_message`, `records.delete_message` at `en-uk.json:726, 903`). Pick the curly one everywhere.

**7.2 (P1) "Your record holds 1 day."** is correct but stiff; "Your record holds 23 days" reads like a database (`en-uk.json:955-956`). Try "23 days on your record", which is what the strip below already says.

**7.3 (P1) Error copy repeats "Check your connection and try again" about 25 times.** When the cause is not the connection (for example a 500) this is wrong. Use a shared message with two forms: offline ("You're offline. Try again when you're back online") and server ("Something went wrong on our side. Try again in a minute").

**7.4 (P2) Sentences split across keys.** `timeline.statement_a/b/c` (`en-uk.json:843-846`), `today.week_in_way_1/2` (`1024`), `today.week_of_7`, `timeline.sleep_word` (`869`). These cannot be translated and make grammar fragile. Use one string with placeholders.

**7.5 (P2) Wording.** "Lovely. This is what you'll see." (`onboarding.remind_hint_chosen`) is cheerful but out of tone for someone in pain; "Got it" is calmer. "Shall I remind you once a day" uses "I" for Wren; the rest of the app says "we"/nothing. Pick one voice. "Done for today" is good (not a streak).

**7.6 (P2) "Pain" is used well but a few labels hide it.** "Rough day" and "Note" (`today.entry_rough`, `entry_note`) are fine for tone, but the Evidence feed should say "Pain 7/10" where there is a number so it reads as evidence, not diary.

**7.7 (P2) Delete messages differ.** "removed from your record and your report" vs "removed from your records and your report" (`en-uk.json:726, 903`). Use one phrase.

---

## 8. Visual consistency

**8.1 (P1) 105 hard-coded `Color(0x...)` values in views** (for example `consent_screen.dart`, `choice_card.dart`, `field.dart`, `legacy.dart`, `patterns_view.dart`, `main_tab_bar.dart:106`). When the palette changes, these stay behind. Move them to `ZColors` tokens (shadow colours, white fades, transparent) so a future dark mode is possible.

**8.2 (P1) `ZColors.ink2` and `ink3` are the same colour** (`tokens.dart:25-26`), so the two-level hierarchy does not exist. Either remove `ink3` or give it a real, lighter value used only for non-essential text (and keep it at 4.5:1).

**8.3 (P2) The kit has two sets of controls.** `lib/views/components/kit/legacy.dart` (933 lines) and `controls.dart` (939 lines) overlap (`BigButton` is in both, `onboarding/scaffold.dart:12` hides one). Retire `legacy.dart` so buttons, chips and cards behave the same everywhere.

**8.4 (P2) Back controls differ.** The onboarding back is a 48 pt pill with a shadow (`scaffold.dart:100-125`); other screens use `ScreenBack`. Use one style.

**8.5 (P2) Wren in toasts.** Wren appears at 46 pt on every successful save toast (`toast.dart:~190`). It fits the rules (reacts to recording, not to the number), but with the greeting Wren also on Today it can feel like a lot. Consider a plain check on repeat saves in one session.

**8.6 (P2) The Doctor photo breaks the neutral, data-first look of the rest of the tab.** See 4.1.

---

## 9. Performance (visible)

**9.1 (P1) Staggered `Rise` and `FadeIn` animations on every tab visit.** Today, Profile (6 groups) and Doctor re-run entrance animations each time the tab resets (and, with 3.1, every tab press resets). Play them once per session or only on first appearance; this also cuts jank on older phones.

**9.2 (P1) Large widgets.** `layout.dart` (1,353 lines), `patterns_view.dart` (1,001), `report_dashboard.dart` (998), `document_view.dart` (939) build big trees with `IntrinsicHeight` (for example `patterns_view.dart:~230`, which does a second layout pass). Profile on a mid-range phone, scrolling the Overview with 6 months of data.

**9.3 (P2) Report page-count estimate** lays out the document off-screen (`document_preview.dart:~172`) just to guess pages. Cache it by data hash so it is not recomputed on each rebuild.

**9.4 (P2) Skeletons are good; add a timeout.** `SkeletonCards` shows while loading (`today_screen.dart:~190`, `doctor_screen.dart:~85`). If the server is cold (Cloud Run sleeps when idle) the first load can take several seconds. After about 8 seconds show "Waking things up... this can take a moment" with the offline copy as fallback.

**9.5 (P2) Warm the server.** The first open after idle hits a cold Cloud Run instance. The old app warmed it from the auth screens; check the Flutter app still does (`lib/views/components/auth/auth_warmer.dart` is imported by the onboarding scaffold) and also warm on app resume.

---

## 10. Needs owner decision

These would change or touch a written rule, so they are not recommended without the owner.

| # | Idea | Rule it touches |
|---|------|-----------------|
| D1 | Remove or soften "can't diagnose" lines on Today, consent and the Doctor tab (`en-uk.json:105, 350, 959`). | CLAUDE.md 24 Nov: do not emphasise "will not diagnose" (so lean to removing the repeated ones), but the app must still not diagnose and the medical-device position depends on it. |
| D2 | Age gate wording "I am 16 or over" (`en-uk.json:97`). | CLAUDE.md lists 18+ as "not yet confirmed". Needs the owner's answer plus the DPIA and privacy page. |
| D3 | "Next period in N days", "fertile window", "ovulation day", "regular / irregular" in the period tracker or cycle ring. | Fixed purpose and MHRA medical-device rules; owner rejected predictions. Not recommended. |
| D4 | A "Record strength" ring or "5 of 7 parts" on Today. | Allowed in principle ("never a percentage", counts only) but not yet approved on Today; also the period tracker must never be on Today. |
| D5 | A chart of "highest pain per week" (3.2) with any wording like "getting worse" or "improving". | Counts only, no trend verdicts. The chart is fine; any trend sentence needs approval. |
| D6 | Free painting of pain on the body map. | Marked as "later version" by the owner, who asked to be reminded. |
| D7 | Turning Friends back on (cycle phase shared with friends). | CLAUDE.md: Friends is off in three places that must move together; it also shows a phase to someone else, which touches the "never a cycle predictor" purpose. |
| D8 | Turning Chat on ("Talk it through instead"). | CLAUDE.md: needs consent line, processor agreement, DPIA and App Privacy answers first. |
| D9 | Reminder moved after first save (1.1b), or the intro carousel dropped. | Owner approved the flow; ask before changing it. |
| D10 | Removing the Doctor tab photo (4.1) or the Ready screen animation (1.2). | Owner approved the photo on 23 Nov; show before removing. |
| D11 | Any use of Wren on Doctor or the PDF, any streak, "well done" on pain numbers, confetti on an entry. | Hard rules. Not suggested. |
| D12 | A data export (5.2) with health data leaving the phone. | New kind of data flow: needs consent text and privacy page review. |

---

## Top 10, in order

1. **(P0) Fix the privacy statements**: Profile "Where your notes are kept" says Ireland and United States; consent says EU. Real setup is London (`en-uk.json:95, 647-648`).
2. **(P0) Replace the not-found placeholder** with a real screen and a way home (`not_found_screen.dart:9`).
3. **(P0) Remove the developer string** "Voice notes come with the App Store version" (`en-uk.json:126`, `capture_sheet.dart:411`).
4. **(P1) Make the password-reset dead end safe**: do not tell users support will delete the account (`en-uk.json:78`).
5. **(P1) Stop resetting each tab's stack when switching tabs** (`main_shell.dart:63-67`).
6. **(P1) Put the report first on the Doctor tab**: remove or shrink the 168 pt photo, add a reason when Share is disabled, and settle "one page" vs "about 2 pages" (`doctor_screen.dart:~109`, `en-uk.json:17, 1046`).
7. **(P1) Cut first-run screens**: drop the intro carousel, move Reminders after the first entry, remove the fake 2.3 s "Ready" wait (`onboarding_ready_bloc.dart:13-14`).
8. **(P1) Accessibility pass**: 44 pt hit areas (`tokens.dart:254-262`), no text under 12 pt (`main_tab_bar.dart:299`), fix white-on-clay contrast (`month_calendar.dart:210`), longer toast and a neutral offline style (`toast.dart`, `main_shell.dart:57`).
9. **(P1) Add "Download my data"** and a stronger delete confirmation (`profile_screen.dart:~236-310`).
10. **(P1) Copy and consistency clean-up**: one name for the Doctor tab, curly apostrophes everywhere, one honest error message instead of 25 copies of "check your connection", and move 105 hard-coded colours into tokens.
