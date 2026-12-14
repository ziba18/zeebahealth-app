"""Build the sample dataset for the dashboards.

Rows up to 24 Sep 2026 come straight from the app's own sample user "Sam"
(the design-preview seed file). Rows after that date are synthetic, made
here with a fixed random seed, and are marked source = "synthetic".
"""
import json
import sys
from datetime import date, timedelta

import numpy as np
import pandas as pd

SEED_FILE = sys.argv[1]
OUT_CSV = sys.argv[2]
LAST_DAY = date(2026, 12, 13)

seed = json.load(open(SEED_FILE))["buckets"]
rows = []

for r in seed["symptom"]:
    d = r["data"]
    rows.append(dict(record_id=r["id"], date=d["date"], kind="pain", pain_score=d["score"],
                     zones="; ".join(d["zones"]), stopped=d["stopped"],
                     impacts="; ".join(d.get("impacts", [])), source="app_seed"))
for r in seed["period_day"]:
    d = r["data"]
    rows.append(dict(record_id=r["id"], date=d["date"], kind="bleeding", flow=d["flow"], source="app_seed"))
for r in seed["appointment"]:
    d = r["data"]
    rows.append(dict(record_id=r["id"], date=d["date"], kind="appointment", title=d["who"],
                     detail="; ".join(d.get("outcomes", [])), source="app_seed"))
for r in seed["medicine"]:
    d = r["data"]
    rows.append(dict(record_id=r["id"], date=d["started"], kind="treatment", title=d["name"],
                     detail=d["category"], helped=d["helped"], source="app_seed"))

# ---- synthetic extension: 25 Sep to 13 Dec 2026 -------------------------
rng = np.random.default_rng(18)
bleeds = {date(2026, 10, 16): 6, date(2026, 11, 13): 6, date(2026, 12, 10): 4}
flows = ["Medium", "Heavy", "Heavy", "Medium", "Medium", "Light"]
bleed_days = {}
for start, n in bleeds.items():
    for i in range(n):
        bleed_days[start + timedelta(days=i)] = flows[i]
for i, (d, flow) in enumerate(sorted(bleed_days.items()), 1):
    rows.append(dict(record_id=f"synthetic-period-{i}", date=d.isoformat(), kind="bleeding",
                     flow=flow, source="synthetic"))

IMPACTS = ["Left work or study early", "Cancelled plans", "Day off work or study", "Broken sleep"]
d, n = date(2026, 9, 25), 0
while d <= LAST_DAY:
    near_bleed = any((d + timedelta(days=k)) in bleed_days for k in (0, 1, 2))
    daily = d >= date(2026, 11, 30)          # the last two weeks have an entry every day
    if daily or rng.random() < (0.8 if near_bleed else 0.3):
        score = int(rng.integers(6, 10)) if near_bleed else int(rng.integers(2, 7))
        zones = ["Lower tummy centre"] if rng.random() < 0.85 else []
        if rng.random() < 0.35: zones.append("Lower back")
        if score >= 7 and rng.random() < 0.3: zones.append("Legs")
        if rng.random() < 0.2: zones.append("Left hip")
        if near_bleed and rng.random() < 0.15: zones.append("Deep inside")
        if not zones: zones = ["Lower back"]
        stopped = bool(score >= 7 or (score >= 5 and rng.random() < 0.3))
        impacts = [str(rng.choice(IMPACTS))] if stopped and rng.random() < 0.7 else []
        n += 1
        rows.append(dict(record_id=f"synthetic-symptom-{n}", date=d.isoformat(), kind="pain",
                         pain_score=score, zones="; ".join(zones), stopped=stopped,
                         impacts="; ".join(impacts), source="synthetic"))
    d += timedelta(days=1)

cols = ["record_id", "date", "kind", "pain_score", "zones", "stopped", "impacts",
        "flow", "title", "detail", "helped", "source"]
df = pd.DataFrame(rows, columns=cols).sort_values(["date", "kind", "record_id"])
df["pain_score"] = df["pain_score"].astype("Int64")
df.to_csv(OUT_CSV, index=False)
print(len(df), "rows written;", df.groupby(["kind", "source"]).size().to_dict())
