# Brief for the design agents (13 Nov 2026)

You are a senior product designer on Zeeba Health. Read these first, in this order:
1. `../00-PRODUCT-SPEC.md` (what each screen is for, the content, the sample data, the legal line). The flow and the
   content are FIXED. You design how it looks and feels.
2. `../research/05-ux-evidence.md` §10 (the 100-point scorecard your work will be scored on) and §11 (30 rules).
3. `../research/02-legal-uk.md` §8.1 (25 do / don't rules).
4. `../research/03-competitors-west.md` and `../research/04-competitors-asia-world.md`: the blocks on your reference apps.
5. `../photos/CATALOGUE.md` (50 real photographs, web copies in `../photos/web/`).
6. `../current-app/` (screenshots of the app as it is today, for the house look: white cards on #F2F2F7, raspberry
   #C81E55 accent, SF system type, floating glass tab bar with Today · Evidence · Doctor).

## The owner's bar (her words)
"McDonald's for women": instantly comfortable and trusted for millions of ordinary, non-technical women; the same good
quality on every screen. "Fun, interactive, understandable." "Use real images so that it's more connection to the
user." "Make the colours make sense, make the flow make sense." "The highest expectation of UI and UX." Earlier work
was rejected as "made up", "basic", "not professional". The owner wants designs built on what the best real apps do.

## Non-negotiable method
- **Look before you draw.** For each direction, open the reference apps' real screenshots in `../refs/<app>/` with the
  Read tool (at least 8 images per direction) before writing any HTML. Write down, at the top of your HTML in the
  "reference band", which apps and which screenshot files each pattern comes from. Take patterns (layout, spacing,
  chart type, colour approach, type scale, component shapes), never another company's name, logo, mascot or artwork.
- **Render and look.** After writing each file, render it and open the PNG with the Read tool. Fix what looks wrong
  (overflow, clipped text, weak hierarchy, misaligned items, empty areas, low contrast). Repeat until it would pass as a
  screenshot of a shipped top-25 App Store app. Render command (run from the `mockups/` folder; one direction at a time):
  `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=3000,1080 --user-data-dir=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad/chrome-<YOUR-ID> --screenshot=shots/<FILE>.png "file://$PWD/<FILE>.html"`
  To check one phone closely, add `?only=3` support (see below) and use `--window-size=430,900`.
- No animation on first paint (headless screenshots capture the first frame): content must be visible without waiting.

## File format (one HTML file per direction)
- Path: `mockups/<NN>-<slug>.html` (your numbers and slugs are in your task). Self-contained: inline CSS and JS, no
  external scripts, fonts or CDNs. System font stack: `-apple-system, "SF Pro Text", system-ui, sans-serif`; rounded
  numerals `ui-rounded, "SF Pro Rounded", system-ui`; serif where a direction wants one: `"New York", ui-serif, Georgia, serif`.
- Images only by relative path: `../photos/web/<name>.jpg`, `../assets/wren-icon.svg` (Wren, the app's mascot, drawn on
  a peach square: show it in a circle or rounded square), `../assets/<clay icon>.svg`.
- Page layout: light page background, a **reference band** at the top (direction name, one-sentence idea, "Modelled on:
  App (file), App (file)...", the palette as labelled swatches with hex and what each colour means), then **one row of 7
  phone frames**, each 390×844 CSS px with a 44 px status bar area, rounded 48 px corners, a thin bezel, a caption under
  each ("1 Welcome"...). Content inside a phone may scroll vertically; the first screenful must carry the screen.
- If the URL has `?only=N`, show only phone N at full size (for close checks and for the gallery).
- The 7 phones, in order:
  1. **Welcome** (real photograph, Wren, headline, Get started / I have an account)
  2. **Onboarding question** "What brings you here?" (Wren asks; choices; why we ask; Skip; progress)
  3. **Today**, before today's check-in (the pain 0–10 control is live: tapping changes the number and enables Save)
  4. **Check-in follow-up: Where does it hurt?** (your own simple body map, front and back, tappable zones) with the
     progress through the optional follow-ups and a Skip
  5. **Evidence** (statement sentence, range switch that works, at least four real charts from the sample data)
  6. **For my doctor** (30-second summary on top, Record strength, the seven sections, PDF / Print / Share)
  7. **Blood tests and hormones** detail (her number, unit, lab's range as she copied it, date, "my lab marked this
     outside its range" tick, add a result) with the link to the reading page "What doctors look for".
- Use the sample data in spec §9 exactly. Do not invent other numbers. Charts are drawn as inline SVG or CSS from
  those numbers. Everything on a chart has a label, a unit and a digit.
- UK English, NHS everyday words, sentence case. No emoji as icons (draw simple inline SVG line icons). No lorem ipsum.
- Legal line: no score, percentage, likelihood or "match" for any condition; no ticks against criteria; no automatic
  flags or red/amber/green on results; no "abnormal", "worsening", "detect", "diagnose", "predict", "risk".
  "Record strength" measures how complete her record is. Footer line: "Zeeba can't diagnose."
- Photographs: welcome, intro, quiet moments and milestone cards only. None on the doctor page or on task controls.
  Crop with `object-fit: cover` and pick `object-position` so faces are not cut. Keep text off faces. Never put a
  condition name over or beside a recognisable face (use a still-life or a faceless photo there).
- Accessibility: text contrast 4.5:1, targets 44 px, body text 17 px, never colour alone.

## What "a direction" means
Each direction is a complete, coherent look for the whole app, faithful to how its reference apps really look, applied
to our fixed content. Directions must be clearly different from each other (colour, type, shape, density, how photos
and Wren are used, chart style, how the check-in control works), so the owner has real choice.

## When you finish a direction
Append to `mockups/NOTES-<your id>.md`: file name, references actually opened (file paths), the three decisions that
define the direction, what you fixed after looking at the render, and what you would still improve. Keep working
through your list; then go back and raise the weakest one. A tester will score every direction on the 100-point
scorecard and send you fixes through the lead. Do not edit any file outside `mockups/`. No sign-ups, no purchases.
