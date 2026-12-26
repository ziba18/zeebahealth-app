# Zeeba Health — Claude Code Project Notes

## NEWEST (2026-12-26, afternoon): features taken from other apps, a truer first day, phone builds 42 to 44
The owner: "make a new phone build so i can test it. then keep working for three more hours. see what other similar
apps do and implement". All on `owner/ui-ux`; the owner has not approved any of it yet. Each file's top comment names its source.
- **Logging:** "Same as last time" and "Save now" (Verity); **"When did it start?"** on the bleeding card (Flo, Clue):
  the days since then are saved with that one Save, how heavy left empty, never over a day already logged
  (`planBleedingSince`, `LogBloc.since`). Asked only while the day before has no bleeding.
- **Today:** the last seven days as a strip (Flo, Juno); Medicines today, ticked (Juno, Medisafe; phone only, printed in
  the report); "Your appointment" before a visit and "How did it go?" after (Juno, Guava); "Remind me" on a medicine or
  an appointment, its name and day filled in (Medisafe; `record_reminder.dart`).
- **Charts:** a row of the page's parts at the top (Airbnb); "Your year", a dot a day for pain, bleeding or anything
  tracked (Daylio; `year_card.dart`, also the page of each thing in "What you track", in place of its 14-day strip);
  "Before and after" a treatment: two counts of days, no cause and no percentage (Bearable). With no pain number there is
  ONE card that opens the log, not four empty charts.
- **The first conversation:** "bad period pain" was read as no periods at all, so no tracker and no estimate. Many ways of
  saying yes are read now, and an answer about periods it cannot read is asked again. New question `PathQ.lastDays`, "How
  many days did it last?": only the first day was saved before, and the tracker said periods last "1 day". Not sure = the
  first day alone.
- One milestone card for one save. A report holding only bleeding says "Your first entries". Records' empty page opens the log.
- **Preview:** `?seed=empty` is a new account; what is saved in the first conversation now survives into Today. A browser
  keeps an old build up to 10 minutes: clear its cache before believing a fault.
- **Phone builds:** raise the number in `pubspec.yaml`, push to `owner/phone-build`; GitHub makes an Android APK (test key:
  email sign-in only) and an UNSIGNED iPhone app. The iPhone app is signed on the owner's Mac with the files in
  `~/zeeba-backups/` and sent with `eas submit --path`: TestFlight only, never the App Store until the owner says.
- **Live server:** `zeebahealth-api-00011-sor` has all the traffic, pinned: a later deploy needs `update-traffic`.
- **Not checked:** notifications, Google and Apple sign-in and large text on a real phone.

## (2026-12-26): ten test agents, room for thirty people at once, Hasan's access removed
- **Server (`backend/`), for 30 people at once.** The database's session pooler (port 5432) takes 15 connections in all,
  shared with Render, and refuses the 16th: a test with 30 people got 500s. Two changes: at most ten connections from
  this server (`database.py`), and `DATABASE_URL` on Cloud Run uses the TRANSACTION pooler, port **6543**, which queues.
  With both, 30 and 60 at once: no failure, under a second. Sign-in calls are limited per internet address: 20 a
  minute refused the eleventh person signing up on one Wi-Fi; now 150 (guessing is still stopped per email).
  `checks.yml` runs the server's tests too (job `server`).
- **Cloud Run revision `zeebahealth-api-00011-sor`** (tag `check`) has these, a new `SECRET_KEY` (everyone signs in
  again), the app's own Google client id added to `GOOGLE_WEB_CLIENT_ID` (it was missing: every Google sign-in was
  refused) and no `APPLE_ALLOW_EXPO_GO`. It is live since 26 Dec. It keeps the published privacy and terms text. Rollback: `zeebahealth-api-00009-tdx`.
- **The new privacy and terms pages must not be published yet:** `legal.py` still has `[OWNER: …]` for the postal
  address and the ICO number (`test_legal_pages.py` is an expected failure until they are filled in).
- **The conversation reads what people type:** misspelt "stoped"/"menapause"; any time for the reminder ("9pm" used to
  mean no reminder); a question to the app is asked again, not tracked; problems told in answer to another question are
  followed (`pathMentioned`); "no" to what bothers her is not a tracker. **Bleeding with no periods** is answered with
  "see a GP" and never with "heavy periods" (`pathBleedsWithoutPeriods`). A row under "What you told us" opens on its
  own question (`/path/change?q=main`).
- **The next-period estimate** reads the record with two slips forgiven (`_periodsForEstimate`): a day or two left out
  of a period, and one stray day near a longer period. The record, the tracker and the report still count exactly what
  was logged; what counts as a period there is still the owner's to settle.
- Also: the same thing cannot be tracked twice; a quick double tap on Save no longer opens an empty log; Profile has
  "Help and feedback" (an email to `supportEmail`); a chart that starts part-way into a month says so; approximate
  dates are never shown as a day; a treatment's stop date offers no year before an approximate start; report wording.
- **Left, hers to decide:** the report puts treatments and all visits before how often and her words; a pain log takes 7
  taps; daily answers have no row in Records; period words like "follicular". In a browser only, the browser's own
  Back leaves a form without asking.

## (2026-12-23): the look is Lovable's C3 design in C5's colours (the owner's pick; build seen in the preview)
The owner chose from 15 looks (Miro, section 12): "can we mix c3 and c5 ? i like the design in c3 but the colors in c5".
Where an older entry says black buttons, grey cards on Today, a glass tab bar or a hexagon +, this one is right.
- **Source, copied and not redrawn:** Lovable project "Zeeba Health pages", `src/routes/looks.tsx` and `src/styles.css`
  (C3 "Pomegranate Marble", C5 "Painted Scarf"). `kit/marble.dart` has the veins, the small label and the lined row.
- **Colours** (`ZPalette.light`): blue 153CC5 (`hero`, `dataDeep`: the arch, the open tab, chart columns), crimson
  B90F36 (`action` = the one main button; `data` = pain), gold DCAA32 (`thread`: fine lines, never words), ink 101014,
  white, pale fill EFF2FC. Chosen chips, ticks and the + stay ink. Bleeding keeps its orange in calendars and the
  tracker, so it is told apart from pain; on the period strip it is crimson, as in C5.
- **Headings** are `ZFont.display`: Newsreader's display cut, in place of C3's Baskerville (Apple's only, cannot be shipped).
- **Today:** Wren in the middle over the greeting (no speech bubble), the next period in a blue arch on marble, then
  lined rows with no cards. **Charts** open with the marble heading and thin bars. **Report:** an arch cover
  ("My health, in my words."), then lined rows. **Tab bar:** flat, a round black +.
- Forms, the log pages, Profile and Records keep their layout and take the colours and headings. The PDF is unchanged.
- **Same day, "yes, fix all three":** (1) signing out says what it deletes (daily answers, what she tracks, medicine
  reminders: phone only) and offers the export first. (2) The conversation asks only what the app uses: age, goals and
  the follow-ups on heavy periods, timing and flushes are gone, and "when does it come?" is asked only of someone with
  periods. (3) "Your week" on Charts (`week_answers_card.dart`, shared `week_answers.dart`): a bar a day for each thing
  she tracks, from the first answer, beside the week before; Today no longer greets someone who only gives daily
  answers as new. Not changed: stopping a tracker takes its past answers out of the report until it is added again.
- Light only. Try a change on `owner/ui-ux-next` first (it runs the same checks), then move it to `owner/ui-ux`.

## (older) (2026-12-22): the first conversation, her path, and a board of anything she wants to track (owner's direction; NOT yet approved)
The owner, 22 Dec: onboarding "is gonna be like monday.com … it's like a chat bot" (a text box, four or five answers,
each question following from the answers before), then the app on a personal path; NOT a named condition ("it will be
diagnosis, what we don't want to do") but "I want to be able to predict when my period might be coming and what to
look out for and the patterns I want to see"; and "it's like a CRM, but for women's health … manage and track
everything and anything they want". Where older entries differ (MyFitnessPal onboarding, "no predictions"), this one
is right.
- **The conversation** (`pages/onboarding/chat_screen.dart`, `blocs/path_chat_bloc.dart`, `/onboarding/chat`; to change
  the answers `/path/change`): copied from monday's assistant (monday.com/w/sidekick and /w/vibe; the file's top
  comment has the parts). It replaced the name, goals, encouragement, About you, periods, reminder and "all set"
  pages: all deleted. A tap on one of her answers asks from there again. One `PATCH /me` at the end.
- **It is rules, not a live AI**, and the app never says otherwise. All of it is in shared `domain/path/`:
  `path_questions.dart` (which question comes next; reading typed words), `path_plan.dart` (`buildPathPlan`: what comes
  first, what to track, what to look out for), `next_period.dart`, `path_patterns.dart`. A server model could replace
  `buildPathPlan` alone; consent wording, privacy page, DPIA and `CONSENT_VERSION` come first.
- **The next period may be estimated, and nothing else.** A range, called an estimate, outlined where logged days are
  filled. From at least two gaps she logged (the last six), else the usual gap she told us, else no dates. Never
  ovulation, a fertile window, "regular" or a due date. The "don't use it to plan or avoid pregnancy" line is on
  the path page and the tracker. No estimate on Today when the period tracker is off.
- **What to look out for** (`components/path/look_out_card.dart`): first what SHE said comes before a period, then NHS
  signs (pages read on 22 Dec 2026, linked) picked by what she chose to track, never by what she logs: an automatic
  flag would make this a medical device. The card says so.
- **Patterns** (`path_patterns_card.dart`; the path page and the top of Charts): counts of her own days in two groups.
  No percentage, no cause.
- **What you track** (`pages/path/tracking_screen.dart`, `/today/tracking`; from Today, the path and Profile): monday CRM's
  board, copied from monday.com/crm. Every daily tracker, pain, periods, notes, treatments, appointments and tests as
  rows with the last answer. "+ Add" takes the app's own thirteen or anything she names (`own:<name>`).
- **Logging them:** ONE more card on the log's first page ("How your day was", `log-pick-path`), then a line of four
  answers for each on page 2. Still one way to log, one Save.
- **Daily answers and the conversation stay on the phone** (`PathBloc`, encrypted `cache` box, emptied at sign-out;
  lost with the phone). Sending them to the server needs the consent, privacy page and DPIA change first.
- **The daily answers ARE in the doctor's report** (same day; the owner: "yes"). The report is made on the phone, so
  nothing is sent: section "What I track each day" (`DailySection`, shared `domain/path/daily_report.dart`), counts of
  each answer and her days before a period beside her other days. Mood is not in it: it is the report's private Mood
  section, off until she switches it on. Also a fourth file in Profile → Export (`dailyToCsv`), her only backup.
  `legal.py` and the DPIA say so on this branch; **the privacy page is NOT deployed: deploy it before a build with
  these features ships.**
- **The period tracker is NOT in Profile** (owner, 22 Dec, angry that it was: "I want it in the main app"). It is on
  Today: the "Next period" card ends in "Log a period day" and "Period tracker". Also the Period row of "What you
  track" (always there: the way back when the tracker is switched off) and the calendar in Records. Never put it back in Profile or settings; older entries that say so are history.
- "My goals" and "About you" are gone from Profile: "Your path" and "What you track" took their place.
- `checks.yml` runs the tests in three parts side by side.

## (older) (2026-12-19): logging is Juno's pages, measured in the app; forms, a saved entry and a period are pages of the log; a Records row says what it is (pushed on `owner/ui-ux`, build `8c92c5c`; the owner has NOT seen it yet)
The owner, late on 18 Dec, of the log page drawn from ChatGPT's and Lovable's pictures: "It still looks like shit
and AI slop. It doesn't look like any of the real apps that I told you to copy. I give you a 0 out of 100. Please,
for the love of God, make it exactly like the apps I told you, man." She then installed Juno on her Mac, signed in
and handed it over ("Take over the app on my PC"), and stepped away: "make the right decisions and keep working
… at the end, run agents to test the app and make sure to reiterate until the app gets a 10 outa 10 score".
**This entry is the app as it is. Where the three 18 Dec entries below say something else, this one is right.**
- **The rule now:** a page is a copy of the REAL app she named, opened and measured in that app. Juno for logging,
  Today's list, the forms and every card and sheet; ChatGPT's own list of chats for Records; MyFitnessPal for
  onboarding (hers, untouched). A picture drawn by ChatGPT or by Lovable is NOT a reference any more: the page
  built from those got 0 out of 100. Another app's artwork, wording and colours are never copied; its layout,
  sizes and behaviour are. What is deliberately not copied is written down with the reason, in the file's top
  comment.
- **How Juno was measured:** Juno 3.16.1 on her Mac is the iPhone app drawn at 77% of its size, so a Mac
  measurement divided by 0.77 is the phone's. Its "Log a symptom" pages, its leave-without-saving sheet, its Home,
  its Symptoms tab and its "Add medication" pages were walked in the app. **Nothing was saved in her Juno account
  and no setting was changed: keep it that way** (never press its last "Continue" or "Add", never start a trial).
  Her account is empty, so a filled "Today" list came from Juno's own App Store pictures. Juno's Settings page
  shows her real name and email: never copy them anywhere. MyFitnessPal has no Mac version (the App Store asked
  for her Apple password: hers to enter, not ours).
- **The log pages** (`log/log_sheet.dart`; its top comment is the full list, part by part; logic in
  `blocs/log_bloc.dart`, `LogStep`): a whole page that comes up over the tab bar; its pages follow each other
  sideways. Every page has Juno's frame: a round grey back button (none on page 1), the title in bold 26, the
  count under it ("2 of 4 · Today": from page 2 on it names the day; page 1 says "Step 1" until something is
  ticked, because before a tick nobody knows how many pages there will be), a round close button, and ONE pinned pill
  56 high (black "Continue", then "Save" on the last page; grey with white words while it cannot be pressed,
  and then its words say what it waits for: "Tick what to log", "Choose a pain number", "Write your note").
  The title rows stay put and what scrolls up fades out 10 under the count line (`_StepPage`): on a short
  phone a card's name showed right against "2 of 4 · Today" (round 7).
  - Page 1, what to log: **the day, as a grey pill to tap** ("Thursday 24 September"; black while its chooser
    is open; key `log-day`), then a grey card each for Pain, Bleeding and Note (a white tile with a picture,
    the name, a circle to tick; a ticked card has a black ring). Under "Something else", three cards with an
    arrow: a medicine or treatment, an appointment, a test or result. The day is asked here, first, because
    the Bleeding card is about that day's record (Juno asks it on its third page: not copied, on purpose).
    The title is "Log today", "Log yesterday" or "Log an earlier day": the pill under it names the day, the
    title never repeats the date.
  - **Saved bleeding is never ticked for her.** On a day that already has bleeding the card says "Logged:
    Medium. Tick to change." and nothing is asked again unless she ticks it. Ticked, page 2 has "No bleeding
    this day" to take it off: the four answers go pale and cannot be pressed, the card says "This day will
    have no bleeding on your record." and the pill reads "Take bleeding off this day" (never a bare "Save"
    for taking something away).
  - **A row that is about bleeding opens on the bleeding question** (`LogStart.bleeding`, from `openLogDay`
    in `timeline_nav.dart` and from Today's Bleeding row): a day on a period's page, a bleeding row in
    Records or in a day's sheet, Today's "Bleeding" row. With nothing changed the pill says "Nothing new to
    save" and closing does not ask.
  - Page 2, how strong: a card for each ticked thing. Pain: the dotted slider ("0 to 10" until a number is
    chosen, then the number alone) and, once a number is chosen, a small white "Clear" pill at the end of
    the number's line that takes the number off again (`PainSlider(clearable:)`, inside `OnGrey`; until
    round 5 it sat on a line of its own under the slider and pushed the Bleeding card down when a number
    was chosen). Bleeding: how heavy, four answers
    (Spotting, Light, Medium, Heavy), none required ("How heavy? · Optional"; "Choose one, or leave it
    empty." on a bleeding-only page; that line is hidden, its room kept, while "No bleeding this day" is
    ticked). Under 360 wide the four answers are a size smaller, with room at the track's two ends
    (`SegmentedControl`, `snug` in `kit/controls.dart`; "Spotting" and "Heavy" ran to the ends: round 6).
    **The title says what the page holds:** "How strong is it?" (pain
    alone), "Pain and bleeding" (both), "How heavy is it?" (bleeding alone), "Take bleeding off?" (with "No
    bleeding this day" ticked).
  - Page 3, "About the pain", only for a pain number above 0: the Pain card with her number at its end and
    a white block of rows: How long, Where is it? (the body picture, in a small sheet), What it stopped. An
    answer is shown whole (up to six lines; `LogAskRow.valueLines`). **A short answer sits beside its
    question; one that does not fit on one line there goes UNDER the question, with the row's whole width**
    (`LogAskRow._under` in `log/log_parts.dart`, on the log pages and on a saved entry alike; test
    `test/views/log/log_parts_test.dart`). Until round 5 a long answer stayed in the third of the row
    beside the question and stacked three ragged lines high. **Under its question, the question's line is
    still a row like the others (picture, question, arrow) and the answer runs to the row's end; a list of
    ticked things breaks after one of them, never inside it** (`LogAskRow(list: true)` on "Where is it?"
    and "What it stopped"; `_whole` joins the words of one thing with no-break spaces when that thing fits
    on a line). Until round 6 the answer kept the column between the picture and the arrow and the picture
    sat in the middle of the block. The body picture's "Pick from a list
    instead" is five short lists by part of the body (Tummy and pelvis, Back, Head and chest, Shoulders and
    arms, Legs and feet; left before right; `_listGroups` in `capture/zone_editor.dart`); the list scrolls
    into view when it opens (it opened under the sheet's edge: round 5).
  - Page 4, "Anything to add?" ("Your note" when a note is all she ticked): the note in a white box 140 high.
    When she ticked Note (alone, or beside pain or bleeding), the box is ready to type in. After pain or
    bleeding without that tick the page only offers a note and the keyboard stays down.
  - **A page with nothing to ask is left out, and Save is on the last page there is** (`LogBloc.steps`,
    worked out from what is ticked): bleeding alone is two pages (what to log, how heavy), a note alone is
    two, pain 0 is three, pain above 0 is four. (Round 2: bleeding alone walked four pages.)
  - Closing asks "Leave without saving?" only about something she ENTERED (`LogBloc.asksBeforeClosing`): a
    pain number, words in the note, a different bleeding answer, a place, how long, what it stopped. A tick
    alone is never asked about (rounds 2 and 3). A tick is still hers while a form is open
    (`LogBloc.holdsHers`): the pages come back with it after "Something else".
  - **"Something else" saves NOTHING.** The pages step aside exactly as she left them (`LogBloc.setAside`,
    `CaptureBloc.suspendCapture`), that record's form opens on the day the pages were for, and when the form
    closes the same pages come back (`CaptureBloc.resumeCapture`; `_openRecordForm(kind, day, hers)` in
    `shell/main_shell.dart`). Only after a SAVED form, with nothing of hers left on the pages, is she put on
    the tab she started from. **Round 2 found the real fault here: it used to save what was ticked (a pain
    number, a bleeding day) on the way to the form, without Save being pressed. The one Save is the only
    thing that writes her record: keep it that way.** The form's saved message stays on screen when the
    log pages come back (`ZSheet.keepToast`, while `CaptureBloc.resuming`).
  - `CaptureOptions.start` (`LogStart.pain | bleeding | note`): a button that already says what she came to log
    (the period tracker's "Log this day", a widget button) opens the pages with that card ticked, on the page
    that asks about it. Back still goes to page 1.
  - **No new kind of data:** the same `symptom` and `period_day` records. Still ONE way to log.
- **The log's own parts are shared** (`log/log_parts.dart`): `LogCard` (the grey card with a white tile and a
  name), `LogRows` (the white block), `LogAskRow` (a row ending in its answer or "Add" and an arrow),
  `LogTickRow`. A saved entry's page is built from them. Do not draw these a second time.
- **A saved entry's page** (`timeline/entry_detail.dart`): what the log pages saved, in their look. The title
  is "Pain" when the entry holds a number, else "Note". A "Pain" card with the rows Day, How strong (her number
  in the data colour, once on the page), How long, Where is it?, What it stopped (When and Tried only when an
  old entry holds them), then a
  "Note" card with her words in a white box (no quotation marks; an arrow at its end, like a row). A row
  opens a small sheet with ONE thing to change and a black "Save" pill; the day saves as soon as it is
  chosen, and the Day row is a row like the others (it was drawn as a pill button). One slider (an old entry with two numbers keeps its
  two-number editor). **A row's sheet says "No changes to save" in grey until it holds something other than
  it opened with** (`EntryBloc.changed`: a tick taken off and put back, or a box typed in and emptied, is
  not a change). **An entry that holds a pain number keeps one: its "How strong" sheet has no "Clear".**
  Round 5 found the real fault: cleared and saved, the entry became an empty "Note" that still held where
  the pain was and what it stopped, which the log only asks about a number above 0. Deleting the entry is
  how a number comes off her record. "Delete entry" asks in the small sheet. The pinned pill says "Done". It covers the tab
  bar. `entry_editors.dart` is deleted.
- **A period's page** (`timeline/period_run.dart`, opened from "Period · 18–23 Sep" in Records): a page of
  the log too since 19 Dec. One grey card named by its days with how many at its end, a white block with a
  row for each day ending in how heavy she said it was ("Add" where she did not say; a tap opens the log
  pages for that day), the pinned "Done". **The page keeps the days it was opened for**
  (`PeriodRunBloc.shown`): a day whose bleeding is taken off from it stays as a row reading "No bleeding"
  (a tap opens the log for that day again) and the card's count then reads "6 of 7 days": the days that
  still have bleeding, out of the rows on the page (`timeline.n_of_days`; "6 days" over seven rows read as
  a miscount: round 5). In round 4 the row vanished and the page shrank under her finger. Tests:
  `test/views/timeline/period_run_test.dart`.
- **Forms** (`records/record_detail.dart`; a medicine, an appointment, a test or result): a page of the log.
  The log's title row (`ScreenLarge(logHead: true)`: the title bold 26 on the round back button's own line),
  ONE grey card for each question (`FieldGroup` in `records/grouped_rows.dart`; it was one tall card split by
  lines), white text boxes 52 high, the date as a white pill to tap (`record-date-pill`),
  and the same pinned pill: "Add a name to save" (no full stop), "Save", "No changes to save". The pill names
  ONE missing thing at a time, the first ("Add a name to save", then "Add when you started to save"): it
  listed all of them in one long sentence (round 4). The date's line keeps the pill's height (37), so
  "Exact day" and "Around" stay where they are when the line turns into the pill or back
  (`records/record_date_field.dart`; they jumped by 11 points: round 5). **The date is ONE pill in every
  state**: "Not set yet", "Choose a day" and "Choose a year" in grey words; a day, "Around June 2020" or
  "Still using" in black words. A tap opens what the chosen chip asks about (the days; the year and the
  months), a second tap closes it, and the pill is black while that is open; before a chip is chosen a tap
  opens the days. Until round 6 it was a pill for an exact day, plain words for "Around …" and grey words
  for the rest. On "Still using" the line is NOT a button: a tap there chose "Exact day" for her (round 7).
  **What a chip opens comes into view** (`_showPanel`: the page scrolls just as far as needed and the date's
  own line stays under the top bar; on a phone the days opened under the pinned button: round 7). A
  treatment's stop date offers no year before the one it started in (every day there was greyed out), and
  no row of years at all when there is one year to choose from; leaving "Around March 2020" for "Exact day"
  opens the days on March 2020, not on this month (`_jump`, `within`). An appointment's date is asked as
  "When", as a test's is (it said "Date"). "After the appointment" is the log's small grey label between
  the cards (`FieldHeading` in `records/grouped_rows.dart`, the look of the log's "Something else"); it
  was a grey card holding a heading alone. **"Around" and back to "Exact day" brings back the day she had, and "Around" again brings
  back what she had there** (`_keptExact`, `_keptAround`, `_aroundFor`; tests in
  `test/views/profile/records_test.dart`). Round 6 found the real fault: the day was thrown away, the line
  said "Choose a day", and leaving then asked "Leave without saving?" about a date she had only looked at.
  The saved message has Wren beside it, as a save from the log pages has. "Told to me by a doctor" cannot be saved
  empty: the pill says "Add what you were told to save" (`RecordDetailBloc.missingFor`; words in any of its
  three boxes are enough). **Profile → My details** follows the forms: the pill is grey "No changes to save"
  until something changes, and leaving with a change asks "Leave without saving?" (`EditProfileBloc.dirty`,
  `requestBack`). The My goals and About you sheets too: grey "No changes to save" until something differs
  from what is saved.
- **Today's log** (`log/today_log_card.dart`): Juno's "Today" list. The heading with a small grey "+ Add" pill;
  nothing today = a picture, one grey line, a grey pill "+ Log today"; otherwise one card row for each thing on
  today's record (pain with her number at the end, a note, bleeding, a treatment started today, a test or result
  dated today). An appointment is not listed twice: "At a glance" already shows her next one.
- **Records** (`timeline/timeline_screen.dart`, `timeline/history_row.dart`): still ChatGPT's own list of chats,
  measured in her browser: ONE small label ("Newest first"), then rows that are a title alone. **Her instruction,
  word for word: "When I say copied like ChatGPT, I mean copied exactly like ChatGPT's UI for showing the text.
  It looks so scattered and overwhelming. When I say copy from something, I mean exactly copy paste." Do not add
  a date, a time, a number at the row's end or a label per stretch of time, whoever asks** (the test agents
  did). What changed on 19 Dec is inside those limits:
  - A row's title says what it is: "Pain 9/10 · her first sentence" (or where it hurt), a note = her words,
    "Period · 18–23 Sep", one day of bleeding "Bleeding, medium · Wed 23 Sep" or "Spotting · Sat 12 Sep"
    (never "Period ended" for a day by itself), "Appointment · Specialist clinic",
    "Treatment · naproxen 250 mg", "Procedure or surgery · what was done", "Told to me by a doctor · " and
    her first words.
  - **A search result says why it matched**, on the same one line: when the title does not hold the word she
    typed, her own words follow it from that word on ("Appointment · GP · …and heavy bleeding";
    `searchSnippet` in shared `timeline/feed.dart`; tests in `test/shared/search_snippet_test.dart`). The
    matched word comes first so the row's end never cuts it off.
  - **A period is found as a whole** (`searchFeed`: a run of two or more bleeding days is matched on all its
    days together and all of them stay in the result, so the row is still "Period · 18–23 Sep", never a
    loose day of it). The row then says which day matched: "Period · 18–23 Sep · heavy on Sat 19 Sep"
    (`searchRunReason`; tests in `test/shared/search_period_test.dart`). "spotting" finds spotting days.
  - **Records starts afresh when she comes to it from another tab**: the list, an empty search box, this
    month, the top of the page (`TimelineBloc.startAfresh`, told by `shell/tab_arrivals.dart`). Coming back
    from a page opened on top of it (an entry, a period, a form, Profile) leaves it exactly as it was.
    Profile opens at its top the same way. Profile's "Privacy" is two cards since round 5: the words
    ("Where your notes are kept") in one, the three rows (Export my records, Privacy policy, Terms of use)
    in another; one card held a block of words and then rows under a line.
  - **A calendar day's sheet** (`timeline/day_sheet.dart`) is the app's grey list with an arrow at each row's
    end (`Group` / `GroupRow`; titles from `dayRowTitle` in `history_row.dart`): as bare titles its rows did
    not look tappable (round 4). A bleeding row there does not repeat the day's date. Records' own list is
    untouched: title-only rows.
  - **When:** once the list has scrolled, the small bar at the top names the stretch of time of the row under
    it ("Previous 7 days", "August", "December 2025"), as the Photos app names the days on screen
    (`ScreenLarge.barTitle`; `_nameTopRow` measures inside the page only).
  - The calendar behind the header's button is a month (always six rows, and its one-line summary always
    there, so nothing under it moves from month to month), its key, and a plain "Period tracker" row when
    the tool is on. **Gone from the page:** the five "show" chips (All, Bleeding, Pain, Notes, Cycle: a 9 Dec
    developer-side addition she never approved). `TimelineBloc.calendarLayers` / `setCalendarShow` are still
    in the code, used by no page.
  - The search box's edge is soft grey when in use, not black.
- **One name:** that record is "Treatment" in Today's list and in Records (`timeline.medicine`); the log's
  first page says "Medicine or treatment" because that is what she is choosing between.
- **Kit and shell, the same everywhere:**
  - One card: a grey fill, no outline, no shadow, white tiles and white controls inside (`OnGrey` in
    `kit/controls.dart` tells chips, option rows and text boxes they sit on grey). `ZCard(tone:
    CardTone.sunken)`, `PressableCard(flat: true)`, `FieldGroup`, `TileRow` / `ClayTile` / `TickCircle`
    (`kit/tile_row.dart`). The report tab ("For my doctor", its "Change" panel and "In the report" cards
    included) and Profile → Medicine & appointments have it too since 19 Dec. So do the report tab's
    "Referrals and your options" card, its "Questions to ask your GP" (a grey list, the log's own circle at
    each row's end) and its reading pages.
  - **Nothing on the signed-in pages has an outline.** A chip is a filled pill (`ZChip`: grey on white, white
    on a grey card, black when chosen). A text box is a filled box (`ZTextField`, `CaptureTextBox`: white on
    a grey card, grey on the white page or a sheet) with a pale edge and the cursor while she types
    (`ZColors.focusEdge`), never a black ring. Ticking is always a circle (`OptionRow`: it drew a square for
    "several"). A segmented control's track is a step darker on a grey card. Juno's small grey "+" pill is
    `GreyPill` in the kit (Today's "+ Add", Medicine & appointments' "+ Medicine", the "+ Add" of Profile's
    three lists and, with `plus: false`, the report tab's "Change" / "Done", its "Choose from common
    questions" (it was a bare text link) and the pain slider's "Clear"; its words end in "…" when there is
    no room for them). The older tinted `AddButton` is deleted. Profile's section headings are words alone (each had a small icon). The report tab's
    "Print" and "Show" are grey fills beside the black "Save PDF" (they were white with an outline), its
    "Add a question" is a filled box (it was dashed), and a reminder's hour and minute buttons are the round
    grey button. The report tab's "Read my report" card has the pages and notes on one line and the dates
    on the next, and "Report for" keeps the number beside "notes" (`doctor/document_preview.dart`,
    `doctor_screen.dart`; a date was cut in two at the card's edge and "notes" stood alone: round 6). Still outlined, on purpose: the secondary `Button` (her onboarding and tracker use it; the
    reading pages' links to other sites too).
  - The pinned pill that cannot be pressed is a darker grey than Juno's, so its white words can be read
    (4.5 to 1): not copied, on purpose.
  - **One Save button:** the flat black pill, 56 high, words alone (`BigPill`), pinned on a page
    (`ScreenLarge.footer`: the log, the forms, a saved entry, a period, Profile → My details) and last in a
    sheet (My goals, About you, a reminder, a calendar day's "Log this day"). The report tab's share button
    ("Save PDF") is the same pill since round 4 (it had a picture and a shadow). Until 19 Dec the Profile pages
    and those sheets had the kit's `Button` (a tick before the words, a shadow under it): that one is now
    only on her onboarding and tracker pages.
  - One question sheet (`kit/ask_sheet.dart`, `AskSheet`): Juno's small sheet, airy on purpose (the tile sits
    64 under the close button's row, measured in Juno). One wording for leaving: "Leave without saving?",
    and one sentence under it, "What you entered here will not be kept." (a form said it another way until
    round 7).
    Its picture is a plain "leave" picture in ink; red (`AskSheet(danger: true)`, a bin) is only for the two
    delete sheets (the leave sheet had a red cross: round 4).
  - Every `ZSheet` closes with the round grey button with a cross (`roundClose` is true unless said).
  - A pinned button has the page fading out over it, not a line (`ScreenLarge.footer`).
  - **One pushed-page frame** (`ScreenLarge`): every page opened on top of a tab has the log pages' own title
    row (`logHead`, true unless said): the round grey back button 12 from the edge (no word; a screen reader
    hears "Back to Records"; tests find it by key `back:<label>`), the title bold 26 on the button's line,
    a grey count line under it where the page has one ("6 saved"), and at the row's end the page's one
    small control (the grey "+ Add" pill, the tracker's round "?"). A form's title sits exactly where a log
    page's did (in the browser it sat 22 higher: the title jumped when a form opened from the log). The
    large title on lines of its own is kept only for the reading pages, whose titles are sentences, and for
    the switched-off Friends page (`logHead: false`).
  - **Every page opened on top of a tab covers the tab bar** (`_coversBar` in `shell/main_shell.dart`: true
    unless the page on top is one of the four tabs): the log pages, a form, a saved entry, a period's days,
    the period tracker, the report's questions and reading pages, and Profile with all its pages (Profile is
    not a tab: with the bar showing, the tab she had come from stayed lit). **A tab keeps its place under
    such a page:** the tab's own page grows by the bar's height while the bar is covered, and a tab scrolled
    to its end used to come back lower by that much (the report tab's last rows each open a page). A tab's
    page now ends with exactly the room the bar gave up (`_roomGivenUp` in `kit/layout.dart`; test
    `test/views/kit/screen_large_bar_room_test.dart`).
  - **The report tab's first cards** (`pages/doctor/doctor_screen.dart`, `doctor/document_preview.dart`): the
    appointment card and "Read my report" share the app's white tile (44 across, corners of 10; one was
    round, the other a tall rectangle). "Report for" is one line where it fits (a browser) and otherwise two
    whole lines, "GP · 30 notes" and the dates under it; "Change" and "Done" keep the same room
    (`GreyPill(roomFor:)`), so the card has one height open and closed. A date is never cut in two (its
    spaces are no-break spaces). **"My questions" shows a question ticked on "Questions to ask your GP" the
    first time**: round 7 found the real fault (`AgendaEditor._emitted` was a late field first read in
    `didUpdateWidget`, so the first change made elsewhere, or her saved note arriving late, was never
    shown). **With motion reduced the tab's growing blocks are not wrapped in `AnimatedSize`** (`_Options`,
    and `_AnimateSize` in `doctor/report_dashboard.dart`): one with no duration trips Flutter's own check
    the second time it is laid out (GitHub's smoke test found it once the line was measured during layout).
    Tests in `test/views/doctor/doctor_screen_test.dart`.
  - The tracker's day lines (`wheelDayLines` in `period/cycle_wheel_tracker.dart`): her words with no
    quotation marks, as on a saved entry, and no ".," where one of the things that got in the way is her own
    sentence. Wording only: the ring and the colours are hers.
  - Each record list keeps its own rows (`RecordsList`'s provider is keyed by kind): in a browser, an
    address changed by hand from one list to another showed the first list under the second's address.
  - The browser draws text boxes at a phone's size (`visualDensity` in `styles/app_theme.dart`: they were 37
    high in the preview). The preview's "Privacy policy" opens the real public page (`LegalUrls`).
  - Profile → Tools → "Medicine & appointments" has a clock; the bell is the daily reminder's. Terms has its
    own picture (it shared the privacy policy's) and Export has the share picture (it had Records' list).
  - **The tour's card on narrow phones** (`guide/tour_overlay.dart`, `tourStyle`; `styles/showcase_theme.dart`):
    the tour package (flow_showcase 1.0.2, the newest published) draws its twelve dots at a fixed size beside
    "Next", and on a narrow phone they ran under the button (round 4). Under 393 wide the card has tighter
    edges; under 360 wide (a 320-wide phone, or a larger one with the display zoomed) the tightest edges and
    a smaller "Next" (`buildShowcaseTheme(tight:)`), so the dots fit down to 320 wide (seen in the preview at
    320, 360 and 393). The lasting answer is smaller dots, which the package's version 1.1 can draw
    (`stepIndicatorDotSize`) and 1.0.2 cannot: the developer's package to publish and bump.
- **Test agents (three each round, in the web preview at phone size; scores out of 10, as they gave them).**
  - Round 1, build `6b3ac07`: log pages against Juno 6.5, logging end to end 6, Records and one look 5.5.
  - Round 2, build `5780b25`: 7, 7, 6.7. Nothing crashed. It found the real fault ("Something else" saved
    what was ticked) and: bleeding alone took four pages; a lone bleeding day read "Period ended"; closing
    asked after a tick on unchanged bleeding; squares for ticking; outlined chips beside white ones; the
    number twice on a saved entry; a search result that did not say why it matched; a dark edge on the
    search box; the calendar jumping; the period page and the tracker in the older frame with the tab bar
    showing. All fixed (builds `3eb633e`, `6268f2b`, `24fca1b`).
  - Round 3, build `a428955`: 8, 8.5, 7.8. Every round-2 complaint was confirmed fixed, and a form opened
    from the log saved nothing. It found: a bleeding row opened on page 1, not on the bleeding question;
    the form's saved message vanished when the log pages came back; "When and where?" asked neither; "No
    bleeding this day" left the four answers lit under a pill that said "Save"; long sentences on the
    Bleeding card and a date in the title; closing asked after a tick alone; a search for "medium" showed
    a loose day of a period and "spotting" found nothing; Records came back in its search or its calendar
    after a visit to another tab; a doctor's words could be saved empty; "My details" left without asking;
    one white outlined card on the report tab; two heights of title on pushed pages; icons on Profile's
    headings; a second look of "+ Add". All fixed (builds `ec25522`, `b9a474c`).
  - Round 4, build `36b927f`: 8.5, 8.5, 8.4. Every round-3 complaint was confirmed fixed. It found: a chosen
    pain number could not be cleared; "Pick from a list instead" was two long lists; page 2 was titled "How
    strong is it?" with bleeding on it; the count read "1 of 4" before anything was ticked; long answers cut
    to two lines; the saved entry's Day row drawn as a pill button and its note in quotation marks; a
    period's page lost a day's row when its bleeding was taken off; a red cross on the leave sheet; a day
    sheet's rows did not look tappable; a form's pill listed everything missing in one sentence; My goals
    and About you had a black Save before any change; the report's share button had a picture and a shadow;
    "Choose from common questions" was a bare link; the tour's dots ran under "Next" on narrow phones. All
    fixed (builds `426fbea`, `6e7498e`, `cccc899`, `6f62cd6`). One finding was not a defect: the line under
    Records' calendar holds two separate counts (days with notes, days with bleeding).
  - Round 5, build `6f62cd6`: 8.6, 8.7, 8.7. Every round-4 complaint was confirmed fixed and nothing
    crashed. It found one real fault (clearing the pain number of a saved entry left an empty "Note" that
    still held the pain's details) and: a black Save on a saved entry's small sheet before any change; a
    long answer stacked three lines high in a narrow column beside its question; "Clear" pushed the page
    down when a number was chosen; "Pick from a list instead" opened under the sheet's edge; "Choose one,
    or leave it empty." stayed over answers that could not be pressed; the note box was not ready to type
    in when Note was ticked beside pain; "6 days" over seven rows on a period's page; "Exact day" and
    "Around" jumped when the date line changed; Profile's Privacy card mixed a block of words with rows.
    All fixed (build `2249d2f`; GitHub's tests 471 passed) and seen by hand at 393 and 320 wide.
  - Round 6, ONE agent (her Claude usage is limited), build `2249d2f`: 9.2, 9.0, 9.0 (9.1 overall). Every
    round-5 complaint was confirmed fixed. It found one real fault (on a form, "Around" and then "Exact
    day" threw away the day that was set, and leaving then asked about it) and: a form's date drawn three
    ways; a long answer under its question in a narrow column with the picture in the middle of the block;
    the four bleeding answers tight against their track at 320 wide; two lines on the report tab that
    broke badly. All fixed (build `c466bff`; GitHub's tests 474 passed) and seen by hand at 393 and 320
    wide. One finding was not a defect: every Profile row has its picture in the same white tile (`GroupRow`;
    the tile is faint on the grey card). It did not test the medicine and appointment forms end to end,
    "Something else" and back, Profile's pages, the tracker, the reading pages or large text.
  - Round 7, ONE agent, build `c466bff`: 9.3, 8.9, 9.1 (9.1 overall). All five round-6 fixes were confirmed,
    and "Something else" passed end to end (a form opened with pain, places and ticks entered; the log came
    back as left; nothing was saved until the one Save). It found one real fault (a question ticked on the
    common-questions page did not show under "My questions" the first time) and: dates cut in two on the
    report tab at 320 wide and a "Report for" card that changed height between "Change" and "Done"; years
    before the start offered for a treatment's stop date; a tap on "Still using" that chose "Exact day";
    the days opening under the pinned button; an approximate date that opened this month's days; ".," and
    quotation marks in the tracker's day lines; a card's name right under the log's count line when
    scrolled on a short phone; a round tile beside a square one; "Date" on one form and "When" on another.
    All fixed (builds `10f59cb`, `3293a6b`, `844ff23`, `8c92c5c`; GitHub's tests 480 passed) and seen by hand at 393,
    320 and a desktop's width. It did not test My details, About you, Pictures to share, reminders, the
    search box, an appointment's past-visit fields, the Show screen or Charts.
  **Not changed, on purpose:** dates in Records' rows (her instruction, above); an entry logged after midnight
  in the preview sorts by the real clock on the preview's fixed day (a preview artefact); Spotting among the
  bleeding answers; Charts and the report count over different stretches of time (hers or the developer's);
  the period tracker's colours and wheel and the Charts dashboards (hers); what counts as a period (the
  tracker counts a spotting day next to a period, the report does not: hers to settle, see the 18 Dec entry);
  the tracker's day list shows a day's highest pain number only; no saved message after one row of a saved
  entry is changed (the row shows the new answer); "Exercise" and "Sex" among what the pain stopped; a tap
  on the Records tab while on it does not reset it. From round 4: Profile → Treatments tried keeps her
  approved dashboard rows (white cards with an outline; a tester marked them down); no date in a Records
  row even when the search was a date (her instruction); a form opened from the log has Back and no close
  button; that form's title is "Add a treatment" while the log's card says "Medicine or treatment"; the
  compact "How long" sheet; where the saved message sits; the report tab's small "Print" and "Show" tiles.
  From round 5: with Note ticked beside pain or bleeding and nothing written, Save still saves the rest
  (nothing of hers is lost; a tester wanted the pill to wait for words); the day chooser marks no days
  (Juno's is plain too); the report tab's own pinned bar (Save PDF, Print, Show) over the tab bar and the
  outlined tiles in "Pictures to share" (hers); the sample data has no spotting day to search for.
  From round 6: the "deleted" message has a tick where the "saved" one has Wren (Wren is for recording
  only); a delete sheet's confirm button is the black pill under a red picture (Juno's small sheet). **Hers
  to decide:** a period's row in Records stays where the period BEGAN when a day is added to it
  (`BleedingRunItem.date` is the first day: the ported rule "N13", pinned by the developer's shared-package
  test `timeline_period_test.dart`), so bleeding logged today can sit rows below "Today" in a list headed
  "Newest first". In ChatGPT a chat moves to the top when it is written in. From round 7, left: My goals
  is chips (her MyFitnessPal copy); the questions list is one grey list with hairlines while "What did it
  stop?" is separate white rows (two lists on purpose: rows that open or tick on a page, answers in a
  sheet); "Change" sits at the middle of its card's height.
- **NOT copied yet, and why:** Juno asks for a medicine one question a page (six pages, dots for progress, one
  pill-shaped box, "Continue"). Our three forms are one page each, with a card for each question: a pager
  would mean rebuilding `record_detail.dart` and its tests, and it does not suit changing a saved record. If
  she wants Juno's one-question pages there, that is the next piece of work.
- **Left alone on purpose** (hers, approved): the tab bar's glass capsule and hexagon +, Today's "At a glance"
  and the 7-day tile (white cards with an outline), the Charts dashboards and their treatment rows (also
  Profile → Treatments tried), the report's document, onboarding, Wren, the period tracker's ring and colours.
- **Not updated:** `integration_test/` still walks the old logging. Not tried on a phone: everything here was
  seen in the web preview at phone size (393 × 852) and at a desktop browser's width (the app is a 600-point
  column there: it is how she sees the preview on her Mac), with passes at 320 and 360 wide, and checked by GitHub's tests (480 passed, 2 skipped).

## (2026-12-18, late evening; superseded in part on 19 Dec, see the entry above: their drawings are no longer a reference) ChatGPT and Lovable design the pages, Claude copies; Records is one list like a chat history
The owner, 18 Dec, with Records → All on her screen: "the pages still look like shitty ai", then "in the records,
it's too many scattered long list. i want to have a feel, like a chat history from chatgpt. use the chatgpt and the
lovable for designing everything. your design sucks".
- **The rule for the signed-in pages:** Claude does not design or restyle a page. ChatGPT (her account) and Lovable
  (her workspace) design it; the app is built from their picture and their code, part by part, with the source in
  the file's top comment and on the Miro board. Nothing from Claude's own taste in between. Where the two differ,
  write down which one was followed and why.
- **The two sources (both made on 18 Dec):**
  - ChatGPT: the chat "Records UI Mockup" in her account. Three phone pictures: Records, Home, Log. Each was asked
    for as "exactly like the chat history list of the ChatGPT iOS app in light mode".
  - Lovable: project "Zeeba Health pages" (id `bc2ed4fd-961d-4183-8c76-ddaaa7c5b6c2`, workspace "Ziba's Lovable",
    not published): a clickable phone-size version of Home, Log, Records, one entry, Charts, Report and Profile.
    Its sizes and colours are in `src/styles.css`; read the files through the Lovable connector
    (`read_source_code_file`, ref = `latest_commit_sha` from `get_project`). Its preview needs her Lovable sign-in,
    which the browser on this Mac does not have. **The free credits ran out on that first build
    ("out_of_credits"): no more Lovable messages until they renew. Never buy credits and never upgrade.**
  - Both draw the same look: white page, black text, quiet grey `5D5D5D`, fills `F4F4F4`, hairlines `E5E5E5`, one
    black pill button, raspberry `C4245A` for pain numbers only, a flat tab bar with a round black +.
- **Records, built** (`lib/views/pages/timeline/timeline_screen.dart`):
  - ONE list of everything she saved, newest first, grouped by how long ago: Coming up (dated after today), Today,
    Yesterday, Previous 7 days, Previous 30 days, then a month at a time ("August"; "December 2025" in another
    year). An approximate date keeps its own month or year and is never put on a made-up day
    (`groupFeedByRecency` in shared `timeline/feed.dart`; tests in `test/shared/records_recency_test.dart`).
  - One line per entry (`HistoryRow` in `timeline/history_row.dart`): her words (or where the pain was, for a
    number saved without words), then quiet grey "Tue 22 Sep · pain" and the number in the data colour. Under
    Today and Yesterday the row gives the time, not the day. A run of bleeding days is one line ("Period",
    "18–23 Sep · 6 days") where the period began. No box, no line under a row, no arrow: Lovable's
    `.history-row` and ChatGPT's own chat history. (ChatGPT's picture has hairlines and arrows; Lovable's page
    and the real chat history do not, and she asked for the feel of the real one.)
  - A grey search box first. The calendar is behind ONE button in the header, which becomes a list button on
    the calendar. Words in the search box show the matches over the calendar too.
  - **Gone:** the cards (`EntryCard` is still in `entry_card.dart`, on no page; its helpers are used), the row of
    filter chips, the 14-day strip (`recent_strip.dart` deleted), the Day · Month · All switch and the day page
    with a section per kind (`diary_day.dart` deleted). `TimelineMode` is `list | month`; `TimelineSession` has no
    filter and no diary day. A kind of entry is found by typing its name in the search box ("appointment",
    "bleeding", "medicine"). `TimelineFilter` and `filterFeed` stay in the shared package, used by no page.
  - The calendar's day sheet shows the same rows (`day_sheet.dart`).
  - The + in the bar always opens the log page for today. Another day is logged from the calendar ("Log this
    day").
  - The first-run tour's Records step points at the calendar button ("One list, newest first").
- **Kit:** `kit/plain.dart` has `GroupLabel` (the small grey label) and `PlainRow`: a history row with
  `divider: false, chevron: false`, or a list row with a hairline and an arrow (Lovable's `.plain-row`). Build the
  next pages from these two; do not make another row.
- **Designed, NOT built:** Home (ChatGPT's picture; Lovable `src/routes/index.tsx`): greeting and date, "Today"
  rows, one black "Log today" pill, "Pain, last 7 days" bars, "For your doctor" rows. The Log page (ChatGPT's
  picture; Lovable `src/components/health/log-sheet.tsx`): Close · Today, the pain number large, the slider, plain
  rows, two segmented choices for bleeding, a grey note box, "Something else" rows, one black Save. The entry
  page, Charts, Report and Profile are in Lovable only. Today has owner-approved parts (At a glance, her 7-day
  tile, the clay icons): show her the picture before replacing them.
- **Left alone on purpose:** the tab bar. Both sources draw a flat bar with a round +, but the glass capsule is from
  the owner-approved 9 Nov design and the hexagon + is hers (8 Dec): ask her, do not change it. Also her
  dashboards, onboarding and Wren.
- **Checked:** GitHub checks green (analysis clean; 421 tests passed, 2 skipped). By hand in the web preview: the
  list, scrolling back to old months, search by a kind's name, the calendar button and back, a day sheet with a
  row, opening a note from it. Not on a phone. Large text: one test (200% text at 320 wide), not a real device.
- **For her:** Miro section 9 (ChatGPT's three pictures beside the new Records page, what was copied, what is
  next). Preview: https://ziba18.github.io/zeebahealth-app/ → Records.
- `new-version` was not touched: the developer builds the phone app from it, and she has not approved this look.

## (2026-12-18, evening; the rule stands, the one-page log it describes was replaced on 19 Dec, see the top entry) no invented UI. Every screen is a copy of a real app's screen (owner's rule)
The owner, 18 Dec, after seeing the first version of the log page: "i dont want to see any AI slop ui design.
everything should be copied from a real app reference". That first version took its order from Clue and Flo but was
drawn in our own style. It was rebuilt the same evening (pushed on `owner/ui-ux`; she has not said yes yet).
- **The rule:** before drawing or restyling any part, open the real screen (her Juno recording, Miro section 6;
  MyFitnessPal, Miro section 4; Flo's and Clue's App Store pictures), copy its layout, and write the source in the
  file's top comment and on the Miro board beside ours. What is deliberately not copied is written down with the
  reason. Another app's artwork, icons and wording are never copied: the layout is.
- **The log page, part by part** (`log/log_sheet.dart`; the same list is its top comment):
  - Each part is a grey rounded card with a white tile and its name (`_PartCard`): Juno's log pages 12 to 15.
  - Pain: the number large over a dotted slider with a white knob (`PainSliderLook.dots` in
    `kit/pain_slider.dart`): Juno "How bad is it?". Not copied: Juno's word for the number (the scale has words at
    its two ends only) and its start at 5 (nothing is pre-selected).
  - "Where is it?" and "What it stopped" are rows ending in "Add" that open in place (`_AskRow`,
    `LogBloc.whereOpen` / `stoppedOpen`): Juno "When did it happen?". Nothing about them is asked until a number
    above 0 is chosen, as before.
  - Bleeding / Spotting and Light / Medium / Heavy are round tinted icons, the chosen one ringed with a tick badge
    (`_RoundChoice`): Flo's "Log and track symptoms" App Store picture. Heaviness stays optional (Flo requires
    it): a guess must not go into an evidence record.
  - Note: a white box three lines tall in the card, a round mic button in the card's corner where voice works:
    Juno "Anything else?".
  - "Something else": grey rows with a white tile and a chevron (`_MoreRow`): Juno "Log a symptom", Clue's "What
    do you want to track?".
  - Still one page with one Save (Juno asks over four pages): her "no repetition" request; Clue and Flo also log
    a day on one screen.
- **The same card on Today:** `log/today_log_card.dart` is a grey card with white rows inside (Juno's Pacing card
  and its "Today" with "+ Add"). Records had it too (`diary_day.dart`) until later that evening: see the entry
  above.
- **One slider everywhere:** `SeverityRow` (the saved note's "How strong" editor) uses the dotted look too. The
  older look (`PainSliderLook.segments`: digits under the track, minus and plus buttons) is still in
  `pain_slider.dart` and nothing uses it.
- **Tests:** the dotted slider has no digits to tap: `tapPainNumber(tester, n)` in `test/support/app_harness.dart`
  taps its track (key `pain-slider-track`).
- Seen in the web preview (slider, body picture, rows, bleeding, note, Save). Not on a phone; the mic button does
  not show in a browser.
- For her: Miro section 8 part I (ours beside the real screens) and the Google Doc "Zeeba Health: the log page,
  copied from real screens (18 Dec 2026, evening)" in the Drive folder "Zeeba UI references".

## (2026-12-18; its one way to log, its data rules and its colours stand; the page itself is now Juno's four pages, see the top entry) logging rebuilt as ONE log page; white look back, light only
The owner, 18 Dec, in her words: she hates how the app logs data and where features sit, "the bleeding log and today
log"; "Reconstruct the whole thing"; and "fix the colorings and the branding. i hate the colors we have". She also
asked for a combination of Clue, Flo, Juno and MyFitnessPal. The write-up for her is Miro section 8.
- **One log page** (`lib/views/components/log/log_sheet.dart`, `lib/blocs/log_bloc.dart`): a day pill, then Pain (0 to
  10, then where and what it stopped), Bleeding (Bleeding / Spotting, then how heavy), Note (typed or spoken),
  "Something else" (a medicine, an appointment, a test or scan: each its own form). One Save; nothing is required.
  The first and last day of a period are worked out from the days around it (`planBleedingDay` in shared
  `period/periods.dart`): she is never asked. It writes the same `symptom` and `period_day` records as before:
  **no new kind of data**.
- **Every way in opens that page**, through `CaptureBloc.openCapture(CaptureOptions(date:))`: Today's card, the + on
  every tab, Records (the calendar's day sheet, a saved bleeding row), the period
  tracker (its calendar, its wheel's "Log this day", "Log today"), the home-screen widget's buttons, the chat's "My
  period". **Never add a second way to log.**
- **Bleeding has one editor.** The old "Bleeding" page is deleted (`bleeding_day_screen`, `bleeding_detail`,
  `bleeding_day_bloc`, route `bleeding/:date`): a saved bleeding day opens the log page (`openLogDay` in
  `timeline_nav.dart`). The **period tracker writes nothing itself**: its one-tap "My period started today", its
  mark-then-Save calendar and their draft are gone; a tap on a day opens the log page (`PeriodTrackerBloc.openDay`).
  The price: filling in several past days is one day at a time. If she wants a fast way back, shared
  `planPeriodEdit` is still there. A bleeding record's old `note` (from the deleted page) is still shown in the
  period's rows and cannot be edited; taking the bleeding off that day removes it, and the log page says so first.
- **The log page's small rules:** 0 means no pain, so "where" and "what it stopped" are asked, and saved, only above
  0; unticking saved bleeding says "Save will take the bleeding off this day"; a day whose bleeding is already saved
  says "Nothing new to save yet"; one saved message ("Saved to your record." / "Saved for {day}.").
- **The + logs for today** (since the late evening of 18 Dec; before that it followed the day shown in Records' Day
  view, which is gone). A medicine, appointment or health-history form opened from the log page's "Something else"
  starts on the day the log page was for (`?date=` on `recordDetail`, `blankRecord(kind, day:)`).
- **Records is one list and a calendar** (see the entry above; that morning it had three views, Day, Month, All).
  The older fourth view, "Summary", drew the Charts tab's charts a second time (`patterns_view.dart`, deleted).
  Charts are the Charts tab only; its 4 / 12 weeks switch has "How far back" over it and its dates under it.
- **Today** is the greeting, "Today's log" (`log/today_log_card.dart`: what is on record today as pills, one button),
  At a glance and the 7-day tile. The slider with its own Save, the row of round buttons and the preview-only "Talk
  it through instead" are gone. The footer signposts only (no "can't diagnose" lead-in; owner, 24 Nov).
- **Deleted:** the Add list behind the + (`add_sheet`), the two-step note sheet (`capture_sheet`, `follow_up`,
  `noted_card`, `mic_button`, `capture_sheet_bloc`), the bleeding sheet (`log_bleeding_sheet`, `log_bleeding_bloc`),
  Today's check-in card (`today_cards`, `dash`, `today_charts`) and their tests. `TodayBloc` only works out what
  Today shows.
- **Colours:** `ZPalette.light` is the ChatGPT-neutral look she approved on 23 Nov (white page, near-black ink and
  buttons, grey fills). Colour is for data only: `ZColors.data` / `dataDeep` (pain), `clay` (bleeding), `saved`,
  `error`. The developer's Clay palette is kept as `ZPalette.clayTheme`, unused. **Light only:**
  `AppAppearance.darkModeEnabled` is false (owner, 20 Nov: dark is "ugly and annoying") and Profile's Appearance row
  is hidden. Splash colours are white. The dashboards keep their approved burgundy and raspberry.
  On the neutral palette a **selected chip is a solid ink fill** and a **secondary button is white with an outline**
  (`kit/controls.dart`; the grey tint read as switched off). The first-run pages' pink and peach glows are drawn in
  the dark palette only (`onboarding/scaffold.dart`).
- **Guides on a wide screen:** `TourLayer` (`guide/tour_overlay.dart`, mounted in `material_app_child.dart`) is an
  overlay that fills the window. flow_showcase draws window coordinates inside its overlay, and the navigator's
  overlay is the 600-point column, so every spotlight sat (width - 600) / 2 to the right on a tablet or in a browser.
  **In a browser** the package's spotlight had no hole when its target lay wholly inside the window (it cuts the hole
  with `Path.combine`), so on the web `_Shade` in the same file draws the dimmed screen itself, with an even-odd hole,
  and the package's own dimming is switched off (`_ownShade`). Phones draw the package's picture, as before.
- **Today's "My report" row** shows `DoctorBloc.doc.entries`, the Report page's own count (it counted every note).
- **Charts' first card** says "Pain or a note" (it counts days with a pain number or a note; a day with bleeding
  alone is under Bleeding), and the weekly chart is "Days with pain or a note, week by week". In "My record" a
  visit still to come reads "Coming up" where it read "No outcome entered".
- **Web preview:** closing any sheet threw in a debug web build ("setState() or markNeedsBuild() called during
  build", a red page); `kit/sheet.dart` now tells its owner after the frame. GitHub Pages lets the browser keep
  `main.dart.js` for 10 minutes: after a deploy the preview can run the old build that long.
- **Health history is on the Records tab** (a test, a scan, a procedure, what a doctor told her): `HistoryItem` in
  shared `timeline/feed.dart`, so the list, its search and the day page show it; the list has a "Health history"
  filter and the day page a fifth section with Add. An approximate date groups by month or year and is never put
  on a day. Before, it could be added from the log page and then showed only in Profile and the report.
- **Profile → "Where your notes are kept" says London** (database and server), to match the app's own privacy page
  (`legal.py`); it still said Ireland and the United States. **Not changed:** the consent screen's "kept in the EU"
  (consent wording: needs a new `CONSENT_VERSION`, the server and the privacy page in the same change).
- **Hers to decide (asked on Miro, section 8 G):** more symptom sections on the log page (tiredness, bowel, bladder,
  mood: `SymptomData` has the fields and the report prints them, but no screen fills them; asking for them is new
  health data, so consent wording, privacy page, DPIA and `CONSENT_VERSION` come first); her set-up goals no longer
  change anything; Profile's "My records" lists the same treatments, appointments and health history as Records.
- **Two rules for what a period is (found by a test agent, NOT changed: needs her answer, then one shared rule):**
  the app's pages (tracker, Charts, Records' period card, the CSV) count a spotting day next to a period as part
  of it (`loggedPeriods` / `bleedingRuns`, the rule ported from the old app and pinned by the shared package's
  golden tests, which GitHub does not run on this branch); the report does not (`_periodRuns` in shared
  `summary.dart`: spotting is listed apart, and a spotting day in the middle splits the period). With spotting on
  the day before a period, the tracker says it started a day earlier than the report, and the length and the gap
  differ by a day. The tracker still says "These dates are already in the report for your doctor."
- **Found by the test agents, not changed (hers or the developer's):** one dry day splits a period in two
  (`loggedPeriods` joins consecutive days only: a clinical rule, not invented here); saving a past appointment moves
  the report to "Since last visit"; Charts has two month-by-month pain charts with different bands; "My details"
  still asks usual cycle and period length, which nothing uses; the onboarding's own wording and its "2 of 5"
  counter; `#/intro` cannot be reached. The preview hides "Delete account" on purpose (it must not call the server).
  Also: the report quotes five notes and only counts the rest, so a new note can be "in your report" without its
  words; Today's "73 days recorded", Charts' "On record for 168 days" and the tracker's "6 periods logged" against
  the report's "Periods logged 4" each count something different under a similar name; the preview's sample data
  holds "Day off work or study", a value the app never offers (`impactOptions` has "Missed work or study"), so
  Sam's report lists both.
- **Not updated:** `integration_test/` still walks the old logging (not run on GitHub; rewrite before relying on
  it). The Android widget and iOS widget buttons were not tried on a phone after this change.
- Checked: GitHub's tests, and by hand plus three test agents in the web preview (their reports: the Google Doc
  in the Drive folder "Zeeba UI references", 18 Dec). Not on a phone.

## NEWEST (2026-12-15, evening): period tracker redesign + "How to use"; dark dashboard colours; Google login refused by the server (uncommitted on `new-version`)
- **Period tracker** (patterns from Clue, logged days only, still no predictions): the first card is the wheel, the
  last period and one button; then the calendar, three fact tiles and **"Cycle by cycle"** (`cycle_strips.dart`): one
  strip of days per cycle, bleeding as cells, her pain numbers as bars. Counts: shared `loggedCycles`.
- **"How to use"** (`period_guide.dart`, `flow_showcase`, the tour's look via `tourStyle`): up to four steps, only for
  parts on screen; plays once by itself (pref `zeeba.periodGuide.v1`, never in the design preview), again from the "?"
  beside the title; Back closes it.
- **Dark colours for the dashboard tiles** (`DashColors` in `dash_tiles.dart`): dark glass on the welcome photos, and
  more pain is LIGHTER in dark. Light values are the owner's, unchanged. Contrast: `dash_colors_test.dart`.
- Seen on the Motorola in the design preview, light and dark; the owner has not seen it.
- **Google login fails on the live server (401)**: tested on the Motorola with a real account. The token is good (right
  issuer, verified email, audience = the app's `GOOGLE_WEB_CLIENT_ID`, `1018190665932-shhil…`), so the server's own
  `GOOGLE_WEB_CLIENT_ID` list very likely lacks that id. Cloud Run setting, not app code; the server's value was not
  read. iPhone builds send the same audience. **Apple login: not tested end to end** (needs a real iPhone).

## NEWEST (2026-12-15): the owner's dashboards are in `new-version` (fast-forward to `owner/ui-ux` `107be644`; not pushed)
Miro frame 7, "Dashboards: Revolut layout" (owner approved 14 Dec). Built by the owner's side on `owner/ui-ux`,
on top of `8914b16b`; `new-version` was fast-forwarded to it on 15 Dec. Do not redesign these: they are hers.
- **Tiles:** `lib/views/components/dashboards/` (`dash_tiles.dart`, `last_twelve_weeks.dart`, `treatment_row.dart`,
  `sample_dashboards.dart`); counts in shared `domain/records/dashboards.dart`. Source drawings and sample data:
  `design/dashboards/` (Python).
- **Where:** the three welcome photo cards each carry a dashboard tile; Today has a 7-day pain tile under At a
  glance; Charts opens with a "Last 12 weeks" block; treatments are rows with her own did-it-help answer as a pill.
- **Onboarding:** the goals page asks MyFitnessPal's way (eight goals, up to three, no pictures); the
  encouragement page lost its "First on Today" list.
- **Added by the developer's side, 15 Dec (uncommitted):** the "My record" dashboard on Charts, under the
  "Last 12 weeks" block (`dashboards/my_record.dart`, counts in shared `buildDashRecord`): length of her record
  and highest pain entered, days with pain one column a month in three strengths (this month paler, never a
  projection), pain days that stopped her beside those that did not, her four newest appointments with the
  outcome she ticked. The older chart cards under the 4 / 12 weeks switch are still there.
- Checked by tests only; not seen on a phone. TestFlight build 1.0.0 (17) does NOT have any of it.

## NEWEST (2026-12-14): five notes from the owner's Miro board (uncommitted on `new-version`; tests only, not seen on a phone)
Relayed by the developer. The board could not be opened live (login-gated); its PDF export is one low-resolution
page, enough to see the layout, not the wording.
- **Onboarding is the owner's own** (branch `owner/ui-ux`, 14 commits, fast-forwarded into the local
  `new-version` on 14 Dec; not pushed): three photo welcome cards, "Sign up for free / Log In", the questions laid
  out the MyFitnessPal way, an encouragement page after the first question (`encourage_screen.dart`). It is what
  the Miro board shows in "Zeeba Health (ours)". Do not redesign these screens: a first attempt that day (About
  you split into three screens, a recap on "You're all set") was taken out because the board showed otherwise.
- **Today** is greeting, check-in and ONE "At a glance" card (`TodayGlance` in `today_summary.dart`): record,
  report, appointment, reminder, each a clay icon and a line. The shortcut pills, the three-number card and the
  "For your doctor" rows are gone (the three numbers open Charts).
- **Records → All has a search box** (`search_field.dart`; logic `searchFeed` in shared `timeline/feed.dart`): a
  date as she types it ("24 Sep", "24/09", "Thursday") or words from a record. Internal tags are not searched.
- **Charts: "Pain level, month by month"** (`PainMixCard`, `buildPainMix`): one stacked bar a month, split by the
  five steps of the pain scale, the month's day count at its end. No row for a month with no number.
- **Light palette "Clay"** (`tokens.dart`): from the approved clay icons (burgundy `7A1F3A`, raspberry `C4245A`,
  blush page `FDF2EF`, maroon ink). Android splash colour follows. Dark palette, the Android widget's colours and
  the iOS splash are unchanged. **Owner approved the icons, not this palette: show it first.**

## NEWEST (2026-12-13): iOS widget has the three buttons in code; still not in the Xcode project (uncommitted)
- `ios/ZeebaWidget/ZeebaWidget.swift`: medium size shows Pain / Note / Bleeding, each a link to
  `zeebahealth://widget/<action>`. App side: URL scheme `zeebahealth` in `Info.plist`,
  `ios/Runner/SceneDelegate.swift` holds the action, the `takeWidgetAction` channel call returns it, and
  `QuickActions` now runs on iOS as well as Android.
- Checked: the widget file type-checks (`swiftc -typecheck -parse-as-library -application-extension`), the app
  builds for the simulator, and iOS routes the link to the app. **Not checked:** what the app does after the
  link (the simulator's "Open in Zeeba Health?" prompt could not be pressed), and the widget on a device.
- **Blocked on the Apple account** (team `5MZF6USVHW`, Paul's): App Group `group.com.zeebahealth.app`, App ID
  `com.zeebahealth.app.ZeebaWidget`, two new App Store profiles. Steps: `ios/ZeebaWidget/README.md`. Do not run
  `add_widget_target.rb` before the profiles exist: the release build would stop signing.

## NEWEST (2026-12-12): Today's "Prove" and "Reach" cards replaced; note form simplified (uncommitted on `new-version`)
The developer relayed on 12 Dec: the owner **rejected the Prove and Reach cards**, forms should feel like
MyFitnessPal's, and **the other apps are for improving our UI/UX, not for copying their features**.
- **Today, lower half** (`lib/views/components/capture/today_summary.dart`; `record_strip.dart` and
  `report_card.dart` are deleted, the knitted stitch strip with them): "Your record" is one compact card of three
  numbers (days recorded, notes, strongest pain number of the last 4 weeks) that opens Records; "For your
  doctor" is two rows with a small pill (My report → Open; next appointment → Open, or Appointment → Add).
  No eyebrow, no illustration, no full-width button. Still counts of her own entries only: no goals, bars or
  empty days (no streaks).
- **Note form, step 1** (`capture_sheet.dart`): no Speak | Type switch; the field comes first with a "Speak
  instead" / "Type instead" row under it, and "Save now" appears only once there are words.
- **Later the same day:** the mic is inside the note field, at its end (no "Speak instead" row); Today's
  check-in card lost its "RECORD" label and icon and sits under a plain "Today's check-in" heading with the date.
- **Option rows** (`ChipGroup(rows: true)` → `OptionRow` in `kit/controls.dart`): full-width answers with a radio
  or tick at the end, for a form's main question. Used for the follow-ups "when" and "what it stopped", the
  bleeding sheet's status, and "Who you saw", "What it was", "Did it help?" in the record forms. Short optional
  extras (flow, treatment kind) stay as chips. Not yet switched: the saved-note editor, the review card,
  bleeding detail, reminders, About you.
- **Today's check-in card:** the three full-width buttons (Add another number, Speak, Type) and the cloud of
  topic chips are one row of round buttons that swipes sideways (`TodayActions` in `today_cards.dart`, after
  Flo's Today): Pain number (once today has one), Note, Speak (where voice works), then the topics, Bleeding
  included. Option rows now also in the review card, the saved-note editor and bleeding detail.
- **No small capitals anywhere** (`_uppercase` in `kit/txt.dart` returns false; `ZType.groupLabel` is 15
  semibold ink, `eyebrow` 13 semibold): card and section labels on Charts, Records, For my doctor and Profile
  read as sentences ("Pain number, day by day"). Tests look for the words as written, not in capitals.
- **The four tabs (later the same day):** Records' day sections have an "Add" pill and put "Nothing yet" under the
  section name (`diary_day.dart`); Charts opens with a three-number card (`StatCell`) before the charts; Profile's
  "What I keep a record of" names at most three areas.
- **The photograph on For my doctor is off the screen** (owner-approved 23 Nov; taken off at the developer's
  request on 12 Dec, the owner has not confirmed). The file stays in `assets/photos/`; the block to restore is in
  git history of `doctor_screen.dart`.
- **Wren travels between screens** (`wrenHero` / `wrenHeroTag` in `kit/wren.dart`): the Wren of the opening
  screen and of "You're all set" flies to her place beside Today's greeting (`WrenSays(hero: true)`). One per
  screen. Proven by `test/views/kit/wren_hero_test.dart` with the app's router shape; not yet seen on a phone
  (the design preview's opening screen lasts a frame or two).
- **Motion added 12 Dec (all opacity / transform, off under Reduce Motion):** the tabs fade in when they replace
  a screen (`app_routes.dart`, was a sideways slide); changing tab fades the new page up 8 points in 180 ms
  (`main_shell.dart`); option rows ease their colour and the tick pops in; the numbers on Today's record card and
  Charts' first card count up (`StatCell`). Wren's flight: every Wren up to 192 wide shares one decoded image
  (`cacheWidth` in `wren.dart`), the travelling Wren is a still picture, and the path is a straight line.
  **No animation is shorter than 370 ms** (developer's rule, 12 Dec; `ZMotion.min`): `fast` 370, `base` 400,
  `sheet` 420, and every hard-coded duration was raised. Waits that follow an animation went up with it (the
  save chip waits 440 ms for the sheet; a follow-up moves on after 430). Wren's flight and the tabs' fade last
  `ZMotion.flight` (850 ms). **Every scrolling `ScreenLarge` page** now fades its sections up in turn
  (`rise: false` to opt out; Today, Charts, For my doctor and Profile opt out because they stagger their own
  sections, and two fades on one section dropped frames). The tabs' page fade ends after the first 45% of the
  flight (about 380 ms), so only Wren uses the whole 850 ms. **Never stack fades over a whole page.**
  **Judge smoothness in a profile or release build only**: debug builds drop frames on every animation.
- **The design preview's "today" is 24 Sep 2026** (`previewToday` in `utils/config.dart`, Sam's sample data). A
  phone showing that date is running the preview build, not a bug.
- Seen on the Motorola in the design preview (dark). The owner has not seen it: show before building further.

## REJECTED BY THE OWNER 12 Dec, removed (history only). Was: (2026-12-11, later) pregnancy week count, with a path for a loss
Asked for by the developer after trying Flo, Clue and MyFitnessPal on the Motorola. Not seen by the owner; not
seen on a phone (it was locked): only tests.
- **Optional tool**, like the period tracker: Profile → Tools → Pregnancy (`pregnancy_screen.dart`,
  `PregnancyBloc`), and one pill on Today while it is on (or "Count your pregnancy weeks" when she said
  "Pregnancy" in About you). She gives her due date, or the first day of her last period and the app counts
  40 weeks (`packages/zeeba_shared/lib/src/domain/pregnancy.dart`): then always "estimated" / "around", with
  "the date from your midwife or scan is the one to use".
- **Phone only** (pref `zeeba.pregnancy`): not sent, not in the report, forgotten when the account changes.
  Sending it needs consent wording, privacy page, DPIA and `CONSENT_VERSION` first.
- **No advice and nothing about the baby** (no size comparisons, no "what to expect"): that would be health
  content needing verified sources and the owner. **Owner to check:** the App Store purpose text and whether a
  due-date estimate needs a medical-device view (this is a calendar count, not a reading of her body).
- **Loss:** "Turn off" offers "My pregnancy ended in a loss": a short sympathy card, the count gone, "Pregnancy"
  removed as her life stage so Today never offers it again, her records untouched. It names the Miscarriage
  Association, Tommy's and Sands without phone numbers (not verified here).
- **Asked for and NOT built:** an anonymous community ("Secret Chats": a user-to-user service, with moderation
  and Online Safety Act duties, and chat is off by rule); a log of sex (protected / unprotected: sex-life data
  is special category and reads as contraception tracking; needs consent, privacy page, DPIA, server change and
  the owner); real subscription products (owner's price, Apple agreements, real RevenueCat key). The Plus screen
  already shows a free trial when the store product has one.

## NEWEST (2026-12-11): "About you" in onboarding: life stage, gender, age group (uncommitted on `new-version`)
Asked for by the developer (Amirhassan) on 11 Dec; whether the owner has seen it is not known.
- **One new onboarding step** after "What would you like to keep a record of?" (`about_screen.dart`,
  `QuestionKey.about`): onboarding is now five questions (four without the name). Every answer is optional and
  Skip is always in view. Changeable in Profile → Settings → About you.
- **Kept on the phone only** (`AboutBloc`, pref `zeeba.about`), like the focus areas: not sent to the server, not
  in the report, forgotten when the account on the phone changes. A life stage (pregnancy, menopause) is health
  information: **sending it to the server or printing it needs the consent wording, privacy page, DPIA and
  `CONSENT_VERSION` in the same change.** The privacy page does not mention these answers yet.
- Age groups start at 16–17 (the consent screen asks her to confirm 16 or over). Nothing in the app acts on the
  answers yet: no advice, nothing about conceiving or pregnancy.

## NEWEST (2026-12-10, afternoon): user test on the Motorola (Android 17), fixes from it (uncommitted on `new-version`)
Walked first run to Today, a note, a medicine, Records / Charts / Report / Profile on a release build with a
throwaway account (deleted afterwards through the app). What changed:
- **Android release builds:** `scripts/build_android.sh` (APK; `aab` for Play). Gradle now refuses a release
  with no `https` `API_URL` (a bare `flutter build apk` reached the phone twice and every sign-in said "Check
  your connection"); a release that somehow has none shows a plain "made without its settings" screen
  (`lib/main.dart`). Release is signed with `android/key.properties` (alias `my-key-alias`).
- **Android splash:** follows light/dark with the app's page colour; `splash_icon_padded.png` keeps all of Wren
  inside the Android 12+ circle. `adb` launches show no splash icon unless `am start --splashscreen-show-icon`.
- **Note follow-ups:** Continue is pinned in the sheet footer with Save now (it was below the fold).
- **Medicine / appointment / history forms:** Save is pinned (`ScreenLarge.footer`); the day chooser closes once
  a day is picked ("Exact day" again reopens it).
- **Every `ScreenLarge` page:** the focused text field is scrolled above the keyboard (`_KeyboardPad`).
- Wording that named the iPhone on Android now says "your phone"; the dark-mode halo behind onboarding art is
  the faint warm one again; the tour's first step no longer says "start with one number" once today is recorded.
- **Second pass the same day (design preview on the phone, then release signed out):** Android Back on a tab's
  first screen goes to Home (from Profile, to the tab she came from) instead of closing the app
  (`main_shell.dart`); Today's main Save button is full width; sign-up no longer says "that email already has
  an account" when the server refused the *password*, and sign-in / sign-up say "too many tries" on a 429.
  The design preview is debug-only and signed with the debug key: putting it on the phone means uninstalling
  the release build first. Seeding the live server with test records by script is not allowed.
- **Third pass (live, signed in, throwaway account made in the app and deleted after):** online save, save in
  airplane mode ("Saved on this phone"), cold start with no connection (opens from the phone's copy and says
  so) and sync on return all work on the Motorola. Records → All filters are one sideways-scrolling row; the
  period tracker headline counts like its ring ("Day 7 since your last period started").
- **`integration_test/` on a simulator:** `flutter test integration_test/<file> -d <simulator id>`. The harness
  now loads strings from the app bundle on a device (`preloadTestStrings`); before that every test failed
  there. On the iPhone 17 Pro simulator `today_flow_test.dart` is 6 pass / 4 fail: three expect the no-voice
  button "Write a note instead" (the simulator has voice), one does not reach the tour's last step. Not fixed.
- Video and screenshots of the day's tests: `reports/ux-test-2026-12-10/` (not git-ignored; do not commit).
- **Left for the owner (wording / design decisions):** the consent screen says data is "kept in the EU" and
  Profile says the database "runs in the United States"; it is in London (changing consent wording means a new
  `CONSENT_VERSION`). The body map is a white box in dark mode. The tour is 12 steps straight after onboarding.

## NEWEST (2026-12-10, later): Android release crash fixed; home widget has Pain / Note / Bleeding buttons (uncommitted on `new-version`)
- **Release builds died at launch on Android** ("Unable to get provider androidx.startup.InitializationProvider …
  WorkDatabase_Impl.<init>"): R8 removed classes WorkManager reaches by name (it comes in through `flow_widget`).
  Fixed by `android/app/proguard-rules.pro`, wired in `android/app/build.gradle.kts`. Debug builds never showed
  it. **Check every release build on a real Android phone before handing it over**; build with
  `flutter build apk --release --dart-define-from-file=dart_defines.json`.
- **Android widget** (`ReminderWidgetProvider.kt`, `res/layout/widget_reminders.xml`): next reminders on top,
  three buttons under them. A tap starts `MainActivity` with the extra `com.zeebahealth.app.WIDGET_ACTION`
  (`pain` | `note` | `bleeding`); Dart takes it in `lib/utils/platform/quick_actions.dart` and the tabs shell
  acts on it. Only views RemoteViews allows (no `Space`). The widget still shows nothing from her record.
  The iOS widget has no buttons yet.
- `adb shell am force-stop` cancels a widget's buttons until the app next runs: use `am kill` when testing.

## NEWEST (2026-12-10): saving is phone-first (Flutter app, uncommitted on `new-version`; not yet tried on a phone)
Owner reported that saving is hard. Cause found in code: every save waited on the server (up to 60 s when it
is asleep or the network blocks it), and only symptom notes survived a dead connection.
- **Every new record** (note, pain number, bleeding day, medicine, appointment, history, doctor note) is written
  to the outbox first, shown at once, then sent (`RecordsBloc.create`, `lib/blocs/records_bloc.dart`). Save waits
  at most `saveWait` (4 s) for the server; after that the toast says "Saved on this phone" and it sends in the
  background and on every return to the app. Edits and deletes of records the server already has still wait
  on the server.
- A waiting entry gets a new id when it is sent: look records up through `RecordsBloc.idNow(id)`.
- Never notify-and-await a real disk write inside `create` before the request: screen tests run on a fake clock
  and hang at teardown. The design preview skips the outbox unless `previewOffline` is set.
- A queued entry is dropped only when the server refuses it for good (400/422-style). 401/403/429 keep it.
- The note sheet has **"Save now" on the first step** (her words alone are a note) and the same label on the
  follow-ups (was "That's all for now"). The bleeding sheet says why Save is greyed out.

## REJECTED BY THE OWNER 12 Dec, removed (history only). Was: (2026-12-09) cycle estimates are allowed
The developer (Amirhassan) said in chat on 9 Dec 2026 that the owner "approved all changes", in answer to the
question whether she had approved predictions and the new health fields. This is her approval as relayed by him:
she has not been shown the screens. It replaces "still no personal predictions" in the 26 Nov entry below.
- **Built that day:** an estimate of the next period (a range) and of the ovulation window on the period tracker,
  dashed/hollow marks for estimated days on the tracker calendar and the Records calendar's Cycle layer, and one
  line on Today while the tracker is on. Logic: `packages/zeeba_shared/lib/src/domain/period/cycle_estimate.dart`.
- **Rules that hold for estimates:** made only from cycles she logged (at least two, the last six); with fewer,
  no dates at all and the screen says how many more periods to log. Always a range or "around", always the word
  "estimated", always drawn dashed or hollow (solid = logged). Still never "fertile window", never "you are
  ovulating", never "regular / irregular", and the "don't use it to plan or avoid pregnancy" line stays: a fertile
  window or contraception/conception claim is what MHRA guidance treats as a medical device.
- **Also built that day:** a colour per textbook phase (`CyclePhaseColors` in `lib/styles/tokens.dart`), calendar
  layers (All, Bleeding, Pain, Notes, Cycle), two cycle-history charts, and Profile → Privacy → "Export my
  records" (three CSV files made on the phone, plus the way to the PDF).
- **Not built yet:** mood / energy / sleep scores, height, weight, health status, contraception. Approved in the
  same message, but they are new kinds of health data: consent wording, privacy page, DPIA and `CONSENT_VERSION`
  go in the same change, and the privacy page must be live before a build that collects them ships.
- **Owner to check:** the App Store purpose text (4 Nov) says "never a cycle/fertility predictor"; the listing
  must match the app before submission.

## NEWEST (2026-11-29): say "health", not "women's health" (owner)
Owner: "I want to keep the naming: health instead of women health. It doesn't mean I'm excluding women but just to
fit in a broader spectrum." In the name, taglines, README, store text and general descriptions write "health".
The launch focus (endometriosis + PCOS), campaigns aimed at women and the 4 Nov fixed purpose text are unchanged
unless she says so: ask before rewriting those. Same day: `design/chatgpt-neutral` was merged into `main`
(`1ae0d30`) so the GitHub front page is current; `main` also keeps the keep-warm workflow.

## NEWEST (2026-11-26): period tracker tool (uncommitted on `design/chatgpt-neutral`; owner has NOT seen or approved it)
Owner asked for a period tracker "like Flo and Clue" as a small tool, not a main part, inclusive of women who
don't have periods. See WORKLOG 2026-11-26. Rules that now hold:
- It is an **optional tool**: Profile → Tools → Period tracker, and a button on Evidence → Calendar when on. Never
  put it on Today or in the tab bar. The on/off choice lives on the phone only (`lib/periodTool.ts`).
- It writes the same `period_day` records as "Add bleeding": never add a second store for periods.
- Sign-up asks "Do you have periods?" first and never asks why. "Bleeding" on Today stays for everyone.
- **Cycle ring** (owner asked, 26 Nov; `components/zeeba/period/CycleRing.tsx`): a ring of 28 days with the four
  textbook phases and a marker on her day, "Day N" in the middle. The owner rejected a hormone-curve chart the
  same day ("I don't like it"): do not bring it back. Her day is a count from her own log; the phase is always
  worded "in a textbook 28-day cycle, day N falls in…", never "you are ovulating", never "fertile", and it is
  not scaled to her cycle. Past day 28 there is no marker. Keep the "don't use it to plan or avoid pregnancy" line.
- **Still no personal predictions** (next period date, fertile window, her own ovulation day) and no "regular /
  irregular". Ask the owner before adding any of that (fixed purpose + medical-device rules).
- Not yet tried on a phone. Show it and ask before committing.

## NEWEST (2026-11-24): database and server are in LONDON (uncommitted notes + small backend changes on `design/chatgpt-neutral`)
Owner: "we need everything in London, England", free now, no moves at launch. Done on 24 Nov. See WORKLOG 2026-11-24.
- **Database:** Supabase project `zeebahealth-london`, ref `dalkcfpyzsexyemcovhe`, region `eu-west-2`. The Ireland
  project `xdczqwbetzpmneazszcu` is DELETED: every older note that names it is history. Session pooler host
  `aws-0-eu-west-2.pooler.supabase.com`. Free plan: no backups, pauses after 7 days idle; Pro before launch.
- **Server:** Google Cloud Run service `zeebahealth-api`, project `zeebahealth` (number 1018190665932), region
  `europe-west2`, 1 instance max (rate limits live in one process), sleeps when idle. Deploy from this Mac:
  `/opt/homebrew/share/google-cloud-sdk/bin/gcloud run deploy zeebahealth-api --source backend --region europe-west2
  --project zeebahealth --quiet` (keeps the settings). **Pushing to `mvp-symptom-capture` no longer updates what users
  reach.** Migrations are not run on deploy: run `alembic upgrade head` yourself first.
- **Domain:** `api.zeebahealth.com` → CNAME `zeebahealth.web.app` (Firebase Hosting, one rewrite to Cloud Run).
  DNS is at Vercel (`vercel dns ls zeebahealth.com`). Firebase cuts requests off at 60 s and caches 404s briefly.
- **Render (`atossa-backend.onrender.com`) must stay running:** shipped Basket Buddy builds call that address
  directly. It reads the London database. Never suspend it; its privacy page text is now stale.
- **Website** (`~/projects/zeebahealth-site`, not a git repo) calls the London project's RPC functions directly.
- **Gotchas:** after restoring into a new Supabase project, revoke `anon`/`authenticated` on every table except
  `research_responses`. Database passwords: letters and digits only on Render (`%` breaks its build). The owner's
  usual Wi-Fi blocks Postgres and `api.zeebahealth.com`; use mobile data. Secrets, backup and settings are in
  `~/zeeba-backups/` (never commit, never print).
- **Money:** Google billing account is a normal paid account (no free trial), with a £1 budget alert. Owner wants
  it to stay at £0 until launch: no always-on instance, no load balancer, no Secret Manager without asking.
- **Chat stays off.** Planned provider: Vertex AI at `europe-west2` (Google documents UK processing for named
  Gemini models). Before switching on: abuse-logging retention and opt-out in writing, caching off, London endpoint
  only, no Grounding, `llm.py` change for Google auth, consent line, privacy page, DPIA.
- **Owner (24 Nov): do not emphasise "this app will not diagnose" in what users read**; she may want that later.
  The app still must not diagnose today (medical-device rules); just don't lead with the disclaimer in copy.

## NEWEST (2026-11-23): ChatGPT-style look, knitted Wren, body map, new icon, on branch `design/chatgpt-neutral` (pushed; latest `402023e` + notes)
Owner asked for a more professional look inspired by chatgpt.com and for real images in place of drawn art. Images
are made in the owner's ChatGPT through the browser (Higgsfield is NOT paid for: free plan, 0 credits, "don't want
to pay yet"). Owner approved all of this on 23 Nov. See WORKLOG 2026-11-23. Rules that now hold:
- **Light palette = ChatGPT neutral** (`constants/zeebaUI.ts`): white page, near-black ink, grey fills. Colour is for
  data only (pain scale, bleeding, saved, errors). The raspberry accent is gone from buttons, links and tabs.
- **Wren is one knitted picture everywhere** (`assets/wren/wren-knitted.png`, `components/zeeba/Wren.tsx`). One pose:
  `mood` only changes movement. The old drawn Wren is in git (`6ca38f4`). Still never on the Doctor tab or PDF.
- **App icon** = ChatGPT "Option E, medical report edition": winking knitted Wren holding a report. Owner-approved.
  Dark and tinted iOS icons, the Android monochrome icon and the splash still show older Wrens.
- **Pain body map** (`components/zeeba/capture/BodyMap.tsx`, `lib/records/bodyMapData.ts`, `assets/bodymap/`):
  ChatGPT's front/back figure kept exactly, 49 tappable regions, names saved into `zones` ("Lower tummy", "Left
  hip"; sides are HER left and right). The data file is generated: do not hand-edit it. "Deep inside" and "Bottom"
  stay as chips. Older notes keep their old zone words. **Later version (owner asked to be reminded): free painting
  of pain on the body.**
- Privacy page line about the body picture is LIVE (`be40d95` on `mvp-symptom-capture`, 23 Nov; the owner gave the
  push command in chat). Consent wording unchanged, so `CONSENT_VERSION` stays `2026-12`.
- **Owner wants to see things before they are pushed or submitted.** Show first, then commit.
- **No new build until the owner has given more feedback from Expo Go** (said 23 Nov). EAS build 3 (`fc5a1f9`,
  not submitted to Apple) has the first knitted icon and is out of date.
- Source images: `design/gpt-images-2026-11-23/`. ChatGPT chat: "Generate Wren Render".

## NEWEST (2026-11-18): evidence pack built on branch `feature/evidence-pack` (not deployed, not on a device)
Positioning (owner-approved for the pitch): "Other apps track your cycle. Zeeba builds your case." Page 1 of the
report is now the evidence pack: glance tiles incl. days off work or study / left early / plans cancelled / nights
of broken sleep, Treatments tried, Appointments (seen by · what happened next · counts of her own ticks). Rules:
counts of her ticks only, never zeros, never the word "dismissed", no score; older impact values are never
relabelled as missed. `CONSENT_VERSION` is now `2026-12`; the matching privacy page is live (`0edccd6` on
`mvp-symptom-capture`, 18 Nov). The "Your case" Evidence screens wait for the app design decision. See WORKLOG 2026-11-18 (later).
Earlier pending work was committed on `design/wren-guide` (`7c391c5`); the two design sprint folders stay untracked.

## NEWEST (2026-11-15): mission line, goals and the word "Pain" (owner-approved)
- **Mission line:** "Zeeba Health turns dismissed pain and symptoms into dated evidence a doctor takes seriously."
  No gender word in the purpose sentence (room to expand later); campaigns and the launch audience stay about women.
- **"Pain"** is a key word: say it plainly and often in the app and campaigns (period pain, pelvic pain, IUD pain);
  never soften it to "discomfort" or "cramps". Factual claims about pain in campaigns still need a verified source.
- The 4 Nov fixed purpose stays as the App Store purpose; endometriosis + PCOS is the **launch focus**, not a new purpose.
- Launch Q1 2027. First-sale goal is now "within 30 days of launch" (replaces 26 Nov 2026).

## NEWEST (2026-11-13, evening): UI/UX sprint for endometriosis + PCOS, in `design/uiux-2026-11-13/` (untracked; nothing built into the app)
The owner narrowed the audience ("women with PCOS and endometriosis", "only for women", "McDonald's for women") and
asked for a two-hour agent-run research and design sprint while away. Output: `00-PRODUCT-SPEC.md` (start there),
`research/` (clinical, UK law, 95 competitor apps with real store screenshots in `refs/`, UX evidence + a 100-point
scorecard), `mockups/` (12 directions, the recommended `13-zeeba-flagship.html` in the house look, and its companion
sheets 13b–13g and prototype 13p), three reviewer reports, and a gallery for the owner:
https://claude.ai/artifact/Qj4f5HLNwqUzcvgVvdgEP9 . See WORKLOG 2026-11-13 (evening). Rules that came out of it:
- **No PCOS / endometriosis score, likelihood, "match" or automatic flag.** MHRA guidance names a personal risk score
  as a medical device. Lawful instead: counts of her own entries, "Record strength" (how complete her record is,
  "5 of 7 parts", never a percentage), a fixed reading page of published criteria kept apart from her data, and the
  same GP questions for everyone. This is a reading of the sources, not legal advice.
- The NHS now calls PCOS "PMOS" (June 2026). Write "PCOS (now also called PMOS)".
- Blood and hormone results are a new kind of data: consent wording, privacy page, DPIA and `CONSENT_VERSION` first.
- Free-stock photographs of recognisable women cannot ship near condition names (Pexels terms). Mock-ups only.
- `design/uiux-2026-11-13/refs/` holds other companies' store screenshots: it is git-ignored; never commit it.
- **Direction chosen (owner, 15 Nov):** only direction 1, "Apple Health native" (`mockups/01-apple-native.html`). All
  others, the flagship included, were rejected as "too much text and look bad"; the gallery now shows only direction 1.
- **Not yet confirmed by the owner:** 18+ (the audience question was settled on 15 Nov, see above),
  and everything else in the gallery's "Decisions that are yours". Show it and ask before building any of it.

## NEWEST (2026-11-11, later): "Wren guides you" redesign on branch `design/wren-guide` (uncommitted, not on a device yet)
The owner said of the Native/Midnight build: "change the onboarding, change the whole UI, I hate it", and asked for a
fun, interactive, lightly gamified, Apple-like app with a 3D-looking Wren who guides non-technical users. Built that
day: Wren v3 (`components/zeeba/Wren.tsx`), the motion kit (`components/zeeba/motion.tsx`), clay icons
(`components/zeeba/art/ClayIcon.tsx`), a new first-run flow (welcome → intro → sign-up → consent → Wren-guided
questions), a rebuilt Today, milestones, a first-run tour, and website motion. Read WORKLOG 2026-11-11 (later) and
`design/BRAND.md` §4–4b before touching UI. Rules that now hold: **no streaks** (a total that only goes up), Wren
reacts to recording and never to the pain number, no confetti on a symptom entry, Wren never on the Doctor tab or
PDF, consent wording unchanged, no animation packages. The palette and Apple system type below are unchanged.
The owner has not yet seen or approved this build: show it and ask before building further on it.
**The web design preview talks to the live server: never submit its sign-up, sign-in or consent forms.**
**Offline (11 Nov, night):** the app keeps a copy of her account details and records on the phone
(`lib/offlineCache.ts`) and opens from it when the server cannot be reached; a failed launch check no longer signs her
out unless the server itself refuses the session. Clear the copy wherever the outbox is cleared. The privacy page line
about it is in `legal.py` but not deployed.
**Logo (11 Nov, night):** owner chose Wren. Redrawn masters in `design/logo/` (smooth, no knit pattern), installed as
the app icon, splash and Android icons. The in-app Wren (`Wren.tsx`) and the website still use the knitted v3 until
the owner approves the new look.

## START HERE (2026-11-09): `design/HANDOVER.md` + `design/BRAND.md`
Current app work is on branch **`design/native-midnight`**: owner-approved design **Native (light) + Midnight (dark)**,
Apple system type, Wren mascot, glass tab bar, tabs Today · Evidence · Doctor, new onboarding. The handover doc has the
branch map, design-system architecture (dynamic Light/Dark colour tokens — read before touching UI), sign-in facts
(Google can't run in Expo Go; Apple works there only via server env `APPLE_ALLOW_EXPO_GO`, remove before launch) and
the open-items list. App Store record: Apple ID 6832575398 (see `store/APP_STORE.md`; do NOT submit until the owner says). Design must be research-led (owner rejected a self-picked palette 0/100 on 9 Nov).

## UK LAUNCH SAFETY (2026-11-11; server part DEPLOYED that evening, app part still uncommitted on `design/native-midnight`)
Owner wants the app security- and privacy-safe for a UK launch. Read WORKLOG 2026-11-11 and `docs/compliance/DPIA.md`
(draft; owner signs) before touching sign-in, records or the privacy page. Rules that now hold:
- **No health data without explicit consent.** Sign-in order: verify email (password accounts, only when the server
  has `RESEND_API_KEY`) → consent screen → onboarding → app (`lib/authRouting.ts`). The server refuses to save a
  record without `users.health_consent_at`. Changing the consent wording means bumping `CONSENT_VERSION`.
- **Friends is off** in three places that must move together: `lib/features.ts`, server `FRIENDS_ENABLED`, privacy page.
- **Chat and analytics are off in launch builds.** Switching either on needs its own consent line, a processor
  agreement and new App Privacy answers first.
- The privacy page (`backend/app/routers/legal.py`) must stay true to the code: any new provider or kind of data
  goes there and in the DPIA in the same change.
- `/docs` is off in production (`API_DOCS=1` locally). The health-check routine's `/docs` fetch will 404.
- Server commit `34bad30` is live on Render (`mvp-symptom-capture`; same change is `816da99` on `design/native-midnight`). Migrations
  `a9c3e5f7b1d2`, `c2e4a6b8d0f1`, `e6a8c0d2f4b3` are applied. Claude cannot push to the deployed branch (blocked as a
  production deploy): prepare a local branch and give the owner the `git push` line.
- **Paid plan (server foundation only, 2026-11-11).** `backend/app/services/billing.py` + `routers/billing.py`:
  Apple in-app purchase through RevenueCat; the plan lives in its own `entitlements` table that only the server
  writes, after asking RevenueCat itself. Never add a client-writable field that affects plan, quota or price, and
  put `require_plus` on any endpoint that costs money to serve. Off until `REVENUECAT_API_KEY` and
  `REVENUECAT_WEBHOOK_SECRET` are set. No purchase screen exists in the app yet (needs the owner's tier decision
  and a RevenueCat project). Migration `e6a8c0d2f4b3`.
- If the repo is ever made private: GitHub Actions minutes become metered (2,000 a month free) and the keep-warm
  workflow on `main` runs every 10 minutes.
- Owner-only steps (ICO fee, legal controller name, support mailbox, Resend, processor agreements, Apple team type):
  `design/HANDOVER.md` §7 item 9.

## NAME: the app is now **Zeeba Health** (owner, 2026-11-08)
Zeeba Health was renamed Zeeba Health ("Zeeba" only as a casual short form in copy; never "Zeeba Health" in anything a user sees).
Repo `ziba18/zeebahealth-app` is PUBLIC (owner, 2026-11-09; made private for a few hours on 2026-11-11, then public again "for now" at the owner's request), folder `~/projects/zeebahealth-app`. Older notes below still say Zeeba Health; read them as Zeeba Health.
Identifiers (2026-11-08, new App Store listing): bundle id / Android package `com.zeebahealth.app`, Expo slug + URL scheme
`zeebahealth`, new EAS project `@zamaniziba18/zeebahealth` (id 69e41ccd-094f-4227-a786-3a2ade8834da; the old EAS
project and App Store app 6762570606 belong to Zeeba Health), on-device keys `zeeba.*` / `zeeba_*`. Backend: Render service
`zeebahealth-api` (custom domain api.zeebahealth.com; internal Render name kept until the service is renamed); it also serves Basket Buddy
sign-in, so never suspend it, and don't rename it in render.yaml (Blueprint would create a new service).
Folders: `components/zeeba/` (was components/zeeba), `constants/zeebaUI.ts` (was zeebaUI.ts).

## RED LINE: Claude usage (owner, 2026-11-02)
The agents used the owner's whole weekly limit by 1 Nov, three days before the reset, and the owner needs Claude every day.
That must never happen again. All 13 cloud routines (9 agents, watchdog, usage guard, both health checks) are disabled until
at least Thursday 5 Nov 2026. Never re-enable, fire or create a routine unless the owner says so in that conversation, and
any restart must keep a clear share of the limit for the owner. This overrides the agent schedules below.

## The app's soul (owner, 2026-10-28 — read first, applies to everything)
> There is a lot of dismissal of women's problems in healthcare, and that's why I'm building this app. The specific
> angle is advocacy, data proof, and empowering women to have their voices heard by medical professionals. Women
> frequently face medical gaslighting, where their symptoms are dismissed as "just stressed" or "hormonal". Giving
> them hard data, undeniable trend dashboards, and exportable medical proof is a powerful way to arm them. The app
> isn't just a diary, it's a data-driven medical advocate that prints out PDF reports for clinical appointments. It
> counters medical gaslighting by arming women with concrete charts, exportable logs, and numbers. The name of the
> app needs to sound completely indisputable, objective, and authoritative to contrast the "it's all in your head"
> brush-off.

Use this to judge design, copy, the privacy policy and the rename (a new name is being chosen: Zeeba Health ≈ "a tosser" in UK
English, and the owner proposed HerData). The no-diagnosis rule below still holds: the app proves what she recorded,
never a condition ("evidence, not verdict"). The agents' copy is `agents/MISSION.md` in ziba18/zeeba-hq.

## Fixed purpose (owner, 2026-11-04 — App Store 2.3 means it must not change after relaunch)
Helps women turn **any dismissed women's health symptom** (pelvic pain, heavy periods, perimenopause, fatigue and more,
not only PCOS/endo) into clear, dated evidence, and get it in front of a doctor who takes it seriously. Three pillars,
all in v1 and the store listing: **Record · Prove (charts + PDF) · Reach (share with clinician, find a specialist)**.
Never a diagnosis tool, a doctor, or a cycle/fertility predictor. Open, being researched: who pays, first market.
Full text: `agents/OWNER.md` (2026-11-04) in ziba18/zeeba-hq.

## Current work: MVP pivot (branch `mvp-symptom-capture`)

**Redesign built locally (2026-10-01/02, uncommitted):** "Warm Paper, Deep Ink" —
tabs Today · Timeline · For my doctor (+ Profile/Records via avatar), new kit
(`design/KIT.md` is the reference — read it before touching UI), design-preview web
mode `npm run preview:web` (Sam seed, no login; never set its env var in EAS).
Plan/status: `design/PORT_PLAN.md`; WORKLOG 2026-10-01/02. Final agent review 9/10.
Decided 2026-10-26: Friends shares only the cycle phase (opt-in per friend, "What I share" view, API-enforced), app icon
concept A, wordmark approved, plum store frames, name stays Zeeba Health. Still open: Expo Go device check before any TestFlight build.

**SDK 58 (2026-10-24, uncommitted):** Expo Go moved to SDK 58, so the project is now
expo 58 / RN 0.88 — see WORKLOG 2026-10-24.

**SDK 57 (2026-09-25, uncommitted):** upgraded from Expo SDK 54 / RN 0.81
to SDK 57 / RN 0.86 so the app runs in the App Store Expo Go (SDK 57 only).
Test with plain `npx expo start` + QR scan. `expo-dev-client` removed.
Build 22 (SDK 54) crashes on launch on iOS 26 — see WORKLOG 2026-09-25.
User said: **no TestFlight pushes** until every page is checked in Expo Go.

Zeeba Health is pivoting from a cycle-tracking app to a symptom-capture tool for
PCOS/endometriosis patients: turning how someone describes symptoms into a
structured, GP-ready summary. No diagnostic language anywhere in the UI —
never names a condition, gives a probability, suggests a cause, or
recommends treatment. `MVP.md` has the three-feature roadmap (status +
acceptance criteria per feature); `WORKLOG.md` is the dated, detailed log
of every decision, what was verified, and why — treat WORKLOG.md as the
source of truth for specifics, this file is just the orientation summary.

**Cleanup (2026-09-24, later):** all cycle *prediction* code is gone
(app, server, `training/`, TFLite stubs), as are `/captures`, the old
`/cycles/symptoms*` endpoints, the old hidden screens and ~23 unused npm
packages. `/chat` is deliberately kept deployed but unused. See the top
WORKLOG entry.

**One design system (2026-09-24, latest):** every screen now uses
`components/zeeba/kit.tsx` + `constants/zeebaUI.ts`; the old theme
(`constants/colors|theme|typography`, ThemeContext, dark mode, Fraunces)
is gone. Onboarding is name → basics → last-period → reminders, with the
MVP-breaking promises removed. See WORKLOG.

**Redesign (2026-09-24):** the app now has three tabs — Chat, Dashboard,
For my doctor — ported from a Lovable prototype; new generic `/records`
backend store. See the top WORKLOG entry. Not yet run on a device or
simulator before the TestFlight build. The Chat tab no longer uses the
`/chat` LLM (it is a fixed four-question flow).

**Status as of 2026-09-24 (before the redesign):** everything was committed and pushed —
`mvp-symptom-capture` (`d0ff597`) matches GitHub, and Render serves this
branch. Steps A–C of Feature 1's capture layer are live-verified; Step D
(voice) is code-complete but not live-verified (blocked on disk space,
see below). The chat tab now has a real `/chat` backend (see below).

### Done
- Branch + `MVP.md` + `WORKLOG.md`
- Backend: `/captures` endpoints (`POST`, `GET ?limit=10`),
  `symptom_captures` table + Alembic migration — verified live via curl
  (create, validation rejects, list ordering, auth enforcement)
- (Historical — `capture.tsx` has since been deleted.) Frontend: `app/(tabs)/chat/capture.tsx` — text-capture path verified
  live in Expo Go in the simulator (register → onboarding → save →
  persisted across remount). Voice-capture path (`lib/transcription.ts`,
  `expo-speech-recognition`) is written with full failure-mode handling
  but **not yet run** — needs a dev-client build, not Expo Go, since
  it's a native module Expo Go doesn't include.
- Out-of-roadmap additions (details in WORKLOG.md / MVP.md): Period Log
  page, and invite-only Friends cycle-phase matching (`/connections`).
- **Chat (`POST /chat`, 2026-09-24):** auth-required proxy to an
  OpenAI-compatible LLM — Groq free tier, `openai/gpt-oss-20b`,
  `reasoning_effort=low` (without it the model returns *empty* replies;
  the old default `llama-3.1-8b-instant` was retired). System prompt in
  `backend/app/services/llm.py` enforces the no-diagnosis rule **at prompt
  level only** — no server-side filter yet. Chat text therefore leaves our
  backend for Groq (a deliberate tradeoff against the earlier
  privacy-first plan; the base URL is swappable to a self-hosted model).
  `chat/index.tsx` `send()` calls it; the fake `AI_RESPONSE` is gone.
  Verified live on Render; **not** yet verified inside a TestFlight build.
- **Cold-start fix (2026-09-24):** Render's free tier sleeps after ~15 min
  idle, which made login slow. Added `GET /warmup` (wakes the process +
  opens a DB connection), `pool_pre_ping`/`pool_recycle` on the engine,
  `warmBackend()` in `lib/api.ts` called from `app/(auth)/_layout.tsx`
  on mount and on app foreground, and a GitHub Action
  (`.github/workflows/keep-backend-warm.yml`, **on `main` only** — GitHub
  runs schedules from the default branch) that pings `/warmup` every
  10 min.
- TestFlight: build 19 (v1.1.0) queued with `--auto-submit` on
  2026-09-24 — check `eas build:list` / App Store Connect for the outcome.
  **Build 20 (the redesign, commit `89ad606`) was queued the same day**
  (build `a9057a19-c91a-40cb-892a-53ceb02ceaeb`, submission scheduled) —
  check its outcome the same way.
- A temporary entry point (clipboard icon next to the profile avatar in
  the chat header) routes to the capture screen for testing. Step E
  replaces this with the real integration.

### Not done yet
- **Step D live verification** — blocked on disk space (see below).
  Once there's room, retry with a **direct `xcodebuild` call**, not
  `npx expo run:ios` — that's broken on this Mac (Expo CLI's devicectl
  JSON parsing doesn't match this Xcode version, 26.4.1, and
  misclassifies the simulator as a physical device, demanding code
  signing that will never be there). Working command:
  ```
  xcrun simctl boot "iPhone 17 Pro"   # or whatever's available
  xcrun simctl list devices booted    # get the UDID
  cd ios && xcodebuild -workspace ZeebaHealth.xcworkspace -scheme ZeebaHealth \
    -configuration Debug -sdk iphonesimulator -derivedDataPath build \
    -destination 'platform=iOS Simulator,id=<UDID>' build
  ```
  Then `xcrun simctl install booted ios/build/Build/Products/Debug-iphonesimulator/ZeebaHealth.app`
  and launch it, with Metro running (`npx expo start`) alongside.
  **Delete `ios/build` after** — it's ~3GB of derived data and this
  Mac has very little headroom.
- **Step E** (partly done): the fake `AI_RESPONSE` / analysing animation
  is already stripped and `send()` is wired to `/chat`. Still to do: wire
  real voice/text entry points in `app/(tabs)/chat/index.tsx` into the
  capture screen, replacing the temporary header clipboard icon; consider
  a server-side check on chat replies (swap in a safe fallback if one
  names a condition).
- `main` has only the keep-warm workflow; the MVP branch has all app work.
  Merge into `main` when the MVP is ready.
- Features 2 (Missing Piece Questions) and 3 (Next Step Tracker) are
  explicitly out of scope until Feature 1 is fully done — don't start
  them early.

### Local dev environment facts
- Backend: `cd backend && source .venv/bin/activate && uvicorn app.main:app --port 8000`.
  Postgres is hosted on a Supabase project (ref `xdczqwbetzpmneazszcu`,
  org "ziba18's Org") used purely as free DB hosting — the app itself
  never talks to Supabase directly, only to this FastAPI backend.
- `.env` (root) and `backend/.env` are gitignored and already populated
  from a prior session — don't need to be recreated. `backend/.env` also
  has `LLM_API_KEY` (Groq). Never print or commit it.
- **Deploy:** Render service `zeebahealth-api`
  (`https://api.zeebahealth.com`, id `srv-dap3bj6gekts73fkupn0`)
  auto-deploys the `mvp-symptom-capture` branch; blueprint in
  `render.yaml`. `LLM_API_KEY` must be set as a variable **on the service**
  — a Render Environment Group only counts if it's *linked* to the service
  (the old unused group isn't). The app's TestFlight build uses
  `EXPO_PUBLIC_API_URL` from the EAS `production` env.
- Build/submit: `eas build --platform ios --profile production
  --auto-submit` (the App Store Connect API key is already on EAS).
  **EAS builds are limited on the free plan (~15 iOS/month)** — for
  JS-only changes use `eas update --channel production --environment production --message "..."`
  (`--environment` is required since SDK 55)
  instead (expo-updates added 2026-09-24, `runtimeVersion` = fingerprint,
  channels = profile names). Only builds made after that commit receive
  updates; build 22 and earlier do not.
- **Disk space is tight on this Mac** — check `df -h /` before any
  native build. Clean up `ios/build` and `android/` derived-data
  directories after testing; don't leave them lying around.
- Test accounts created during dev/testing are cleaned up after each
  session (see WORKLOG.md for the SQL/Python cleanup pattern used).



### Agent team — 7 cloud routines (2026-10-19)
The app was pulled from the App Store; the owner wants a full team working around the clock.
Seven routines run in Anthropic's cloud (laptop can be off). **Back to back (owner, 2026-10-26):** all six
workers fire every hour 23:00–07:00 UTC (= UK time in winter) and in 2-hour day blocks 07–09, 11–13, 15–17, 19–21
(cron `0 0-8,11,12,15,16,19,20,23 * * *`), each a 45-minute session held open by `agents/bin/clock.sh`
(a session ends as soon as the model replies without a tool call; before this, runs lasted 1–5 min). Each agent keeps a
≥25-task `BACKLOG.md`; the PM runs at :40 in the same hours, adds ≥5 tasks per agent each run, and writes reports at
06:40/08:40/12:40/16:40/20:40 (5 a day since 2026-10-26). **Owner goal (2026-10-26, Claude Max plan): first paying customers by 2026-11-26** — see OWNER.md. 8th agent Research writer `trig_01Nsj99CZsS93yJFSkG59yqF` works on the dissertation in private repo `ziba18/zeeba-research`. All Sonnet 5.5. Usage guard `trig_01VtWrXkGHcRSGaiEv1rU2nj` (07:50/15:50) pauses all 7 if a run hits a
plan limit. RULE 0 in RULES.md: no payments or free trials, ever.
Their shared office is the **private repo `ziba18/zeeba-hq`**, branch **`claude/agents-hq`**
(moved there 2026-10-20 because this app repo is public; local clone `~/projects/_archive-zeeba/zeeba-hq`): `agents/README.md`, `RULES.md`, `CONTEXT.md`, `OWNER.md` (owner approvals/answers —
the only way to authorise outward actions), `bin/push.sh`, and one folder per agent with
`CHARTER.md` (edit to change the job), `STATE.md`, `log/`. Daily reports by the PM:
`agents/reports/YYYY-MM-DD-{morning,evening}.md` (06:40 and 19:40 UTC) + a Google Doc in Drive folder
"Zeeba Health Agents". Code changes only on `claude/<agent>-*` branches **in this (public) repo** for review — agents never push to
`main`/`mvp-symptom-capture`, never deploy, never post/message/spend. Routine IDs: Data
`trig_01VSCYE3DLGUf9bHJ3vMMtFe`, AI Brain `trig_011hE271Ypq4Y3vBBXHykv8c`, Safety
`trig_014WdTMMf85x26Q9wZUDQJ1t`, Finance `trig_013YCD2yE9RfHBxNBXntpNos`, Marketing
`trig_019DKEPVZSKVNwEqFtU8Q7CB`, Design `trig_01MoabdY1SRHc6Tj1eC1RG2d`, PM
`trig_01Ju1pFcLkez7B5u4rUWe5wY`. Usage: check claude.ai/settings/usage; "usage credits" auto-spend is
OFF — keep it off. Default env network access = **Full** (2026-10-19). Video = Kling **web free
credits only** (API is paid); voice = ElevenLabs free plan. Manage at https://claude.ai/code/routines. See WORKLOG 2026-10-19.

### Daily cloud health check (2026-10-16)
Routine "Zeeba Health daily health check (5am)" (`trig_01SdCbNC4eBveA7ZgyXLBPxD`,
https://claude.ai/code/routines/trig_01SdCbNC4eBveA7ZgyXLBPxD) runs every day at 05:00 **UTC** in
Anthropic's cloud (independent of the laptop): read-only typecheck + iOS bundle + backend import
check on `mvp-symptom-capture`, wakes Render (`/warmup`, `/docs`, `/basket-buddy/auth/apple`) and
runs `select 1` on Supabase via the MCP connector. Read its reports in the run history at
claude.ai/code/routines. Commands are listed in WORKLOG 2026-10-16. Basket Buddy has its own routine. Both
share the Render backend, which also serves `/basket-buddy/auth/{apple,google}` (see
`backend/app/routers/basket_buddy.py`).

## Reference stack: "$30K/month app" video (saved 2026-10-15)
From https://www.youtube.com/watch?v=P4QodeA_lQ0 (Starter Story, Benji Chen). Cursor IDE +
Claude Code (Max) for code; Figma designs first, then fed to Claude Code; Supabase backend;
**Superwall** (paywall A/B tests), **Mixpanel** (onboarding funnel analytics), **Loops**
(win-back emails to churned users); GoDaddy domain; Apple Developer account. Growth: UGC
creators -> TikTok -> Meta paid ads. Zeeba Health already uses Claude Code and Supabase (Postgres
behind FastAPI, kept deliberately). Superwall/Mixpanel/Loops are not yet adopted — each needs
a user-created account/key, and analytics on health data needs App Store privacy-label changes.

### Separate, paused thread (unrelated to the MVP work)
Transferring the app's App Store Connect listing from the coworker's
Apple Developer account to the user's own — paused, user needs to enroll
in the Apple Developer Program (Individual is sufficient, confirmed via
Apple's docs — no Organization/D-U-N-S needed) before this can continue.
