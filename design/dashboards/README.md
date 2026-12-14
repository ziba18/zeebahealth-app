# Zeeba Health dashboards (Python, sample data)

The owner approved these on 14 Dec 2026 ("I love this"). They copy the layout of four Revolut dashboards she
collected on her Canva board, drawn with Zeeba Health data. Finished page:
https://claude.ai/artifact/RHcJqYKt7ewEqMrfBtSiRc

**This is the code behind every Zeeba dashboard.** A dashboard is never drawn by hand or shown empty: it is
computed from a dataset. To change a dashboard, change the data or the code here and rebuild.

| File | What it does |
|---|---|
| `make_dataset.py` | Builds `sam_records.csv`: the app's sample user "Sam" (`packages/zeeba_shared/test/domain/fixtures/seed_rn.json`) plus synthetic rows after 24 Sep 2026, made with a fixed random seed and marked `source = synthetic`. |
| `sam_records.csv` | The dataset (105 rows: pain entries, bleeding days, appointments, treatments). |
| `dashboards.py` | Counts with pandas and draws each chart with matplotlib (SVG): paired columns, mix bars, ring, stacked months, split bar, 7-day lines, paired bars. |
| `build_page.py` + `page.css` | Puts the charts and numbers into one self-contained HTML page (the artifact above). |

The four dashboards: "Last 12 weeks, highlights", "My record", "Treatments", "Home".

Run (needs Python 3 with pandas, numpy, matplotlib, scipy; use a throwaway virtual environment):

```
python make_dataset.py ../../packages/zeeba_shared/test/domain/fixtures/seed_rn.json sam_records.csv
python build_page.py index.html
```

Rules the charts keep: only counts of what she entered and pain numbers as entered; no predictions, scores,
percent changes or "regular / irregular"; "Pain" said plainly; light mode; Zeeba colours, no Revolut marks.
