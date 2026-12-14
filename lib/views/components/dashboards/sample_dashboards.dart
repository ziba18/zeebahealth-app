// Example numbers for the three welcome cards (nobody is signed in there, so there is no record to count).
// They come from design/dashboards/sam_records.csv, the sample dataset behind the dashboards the owner approved
// on 14 Dec 2026, counted the way design/dashboards/dashboards.py `metrics()` counts them (as at 13 Dec 2026).
// To change them, change the CSV, count again and copy the numbers here. Never shown to a signed-in user.
import 'package:zeeba_shared/zeeba_shared.dart';

/// "Home" 7-day lines: the highest pain number each day, Mon 7 to Sun 13 Dec, and Mon 30 Nov to Sun 6 Dec.
const sampleWeek = DashWeek(
  dates: [
    '2026-12-07',
    '2026-12-08',
    '2026-12-09',
    '2026-12-10',
    '2026-12-11',
    '2026-12-12',
    '2026-12-13',
  ],
  now: [4, 7, 6, 6, 9, 8, 8],
  before: [2, 6, 6, 4, 5, 4, 2],
);

/// "Highlights" paired columns: 29 Jun to 20 Sep beside 21 Sep to 13 Dec.
const samplePainDays = (before: 15, now: 42);
const sampleHighDays = (before: 7, now: 19);

/// "My record" ring: days with pain since July by the pain number entered (1 to 3, 4 to 6, 7 to 10): 57 days.
const sampleBands = [9, 22, 26];
