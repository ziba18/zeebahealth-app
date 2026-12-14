"""Count Sam's records with pandas and draw every chart with matplotlib (SVG).

Nothing here predicts or scores anything: each number is a count of entries
in sam_records.csv, or a pain number exactly as it was entered.
"""
import io
import re
import warnings

import matplotlib
matplotlib.use("svg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.patches import FancyBboxPatch
from scipy.interpolate import PchipInterpolator

# Zeeba Health colours (light mode only)
INK, INK2 = "#3A0F1E", "#7D5F66"
BURGUNDY, RASPBERRY, ROSE = "#7A1F3A", "#C4245A", "#E596AE"
PREV = "#E3CFCB"            # "the period before" (Revolut uses grey for this)
GRID = "#EADAD6"
BANDS = [("Pain 1 to 3", ROSE), ("Pain 4 to 6", RASPBERRY), ("Pain 7 to 10", BURGUNDY)]
ZONE_RAMP = ["#3A0F1E", "#7A1F3A", "#C4245A", "#E596AE", "#F3C6D1", "#FBE9EC"]

warnings.filterwarnings("ignore", message="Glyph")   # arrows are drawn by the browser font
plt.rcParams.update({"svg.fonttype": "none", "font.family": "Helvetica", "font.size": 11})
FONT_STACK = "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'Inter', 'Segoe UI', Roboto, Helvetica, Arial, sans-serif"

TODAY = pd.Timestamp("2026-12-13")                       # last full day in the data
LAST12 = (TODAY - pd.Timedelta(days=83), TODAY)          # 21 Sep to 13 Dec
PREV12 = (LAST12[0] - pd.Timedelta(days=84), LAST12[0] - pd.Timedelta(days=1))
WEEK = (TODAY - pd.Timedelta(days=6), TODAY)             # Mon 7 to Sun 13 Dec
PREVWEEK = (WEEK[0] - pd.Timedelta(days=7), WEEK[0] - pd.Timedelta(days=1))


# ---------------------------------------------------------------- data ----
def load(path):
    df = pd.read_csv(path, parse_dates=["date"])
    df["stopped"] = df["stopped"].astype("boolean").fillna(False).astype(bool)
    return df


def between(df, span):
    return df[(df.date >= span[0]) & (df.date <= span[1])]


def explode(series):
    return series.dropna().str.split("; ").explode()


def band(score):
    return 0 if score <= 3 else 1 if score <= 6 else 2


def metrics(df):
    pain, bleed = df[df.kind == "pain"], df[df.kind == "bleeding"]
    m = {}
    for name, span in (("last12", LAST12), ("prev12", PREV12), ("week", WEEK), ("prevweek", PREVWEEK)):
        p, b = between(pain, span), between(bleed, span)
        m[name] = dict(
            pain_days=int(p.date.nunique()),
            entries=int(len(p) + len(b)),
            high_days=int(p[p.pain_score >= 7].date.nunique()),
            bleed_days=int(b.date.nunique()),
            stopped_days=int(p[p.stopped].date.nunique()),
            zones=explode(p.zones).value_counts(),
            impacts=explode(p.impacts).value_counts(),
            highest=int(p.pain_score.max()),
        )
    # worst pain number of each day, for the two 7-day lines
    daily = pain.groupby("date").pain_score.max()
    m["week_line"] = daily.reindex(pd.date_range(*WEEK))
    m["prevweek_line"] = daily.reindex(pd.date_range(*PREVWEEK))
    # six months of pain days, split by the pain number entered
    six = pain[pain.date >= "2026-07-01"].copy()
    six["band"] = six.pain_score.map(band)
    m["bands_total"] = six.groupby("band").date.nunique().reindex([0, 1, 2], fill_value=0)
    m["bands_month"] = (six.groupby([six.date.dt.to_period("M"), "band"]).date.nunique()
                        .unstack(fill_value=0).reindex(columns=[0, 1, 2], fill_value=0))
    m["six_pain_days"] = int(six.date.nunique())
    m["six_stopped"] = int(six[six.stopped].date.nunique())
    m["highest"] = int(pain.pain_score.max())
    m["highest_times"] = int((pain.pain_score == pain.pain_score.max()).sum())
    m["first_day"] = df[df.kind.isin(["pain", "bleeding"])].date.min()
    m["days_on_record"] = int((TODAY - m["first_day"]).days + 1)
    m["recent"] = df[df.kind.isin(["pain", "bleeding"])].sort_values(["date", "kind"]).tail(3)[::-1]
    m["treatments"] = df[df.kind == "treatment"]
    m["appointments"] = df[df.kind == "appointment"].sort_values("date")
    return m


# ------------------------------------------------------------- drawing ----
def canvas(w, h):
    fig = plt.figure(figsize=(w / 100, h / 100), dpi=100)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, w); ax.set_ylim(0, h); ax.axis("off")
    return fig, ax


def rbox(ax, x, y, w, h, r, **kw):
    r = max(0.1, min(r, w / 2, h / 2))
    ax.add_patch(FancyBboxPatch((x + r, y + r), w - 2 * r, h - 2 * r,
                                boxstyle=f"round,pad={r},rounding_size={r}", mutation_aspect=1, **kw))


def svg(fig, label):
    buf = io.StringIO()
    fig.savefig(buf, format="svg", transparent=True)
    plt.close(fig)
    s = buf.getvalue()
    s = s[s.index("<svg"):]
    s = re.sub(r"<metadata>.*?</metadata>", "", s, flags=re.S)
    s = re.sub(r'(<svg[^>]*?) width="[^"]*" height="[^"]*"', r"\1", s, count=1)
    s = s.replace("<svg ", f'<svg role="img" aria-label="{label}" ', 1)
    s = re.sub(r"'?Helvetica'?", FONT_STACK, s)
    global _n
    _n += 1                                   # keep ids unique when many SVGs share a page
    return re.sub(r'(id="|url\(#|href="#)', rf"\g<1>c{_n}", s)


_n = 0


def pair_columns(prev, cur, prev_name, cur_name, w=230, h=178):
    """Revolut "2025 Highlights" tile: grey column for before, bold column for now, pill above."""
    fig, ax = canvas(w, h)
    top = h - 34
    bw, gap, x0 = w * 0.36, 8, w * 0.10
    scale = top / max(prev, cur, 1)
    for i, (v, name, fill, fg) in enumerate(((prev, prev_name, PREV, INK), (cur, cur_name, BURGUNDY, "#FFFFFF"))):
        x, bh = x0 + i * (bw + gap), max(v * scale, 46)
        rbox(ax, x, 0, bw, bh, 3, fc=fill, ec="none")
        ax.text(x + 6, bh - 8, name, fontsize=6.2, color=fg, va="top")
        ax.text(x + 6, bh - 20, f"{v}", fontsize=17, color=fg, va="top")
    diff = cur - prev
    pill = "no change" if diff == 0 else f"{'↑' if diff > 0 else '↓'} {abs(diff)} days"
    x, y = x0 + bw + gap + bw / 2, max(cur * scale, 46) + 16
    pw = 72 if diff == 0 else 62
    rbox(ax, x - pw / 2, y - 9, pw, 18, 9, fc="#FFFFFF", ec=INK2, lw=0.8)
    ax.text(x, y, pill, fontsize=8, color=INK, ha="center", va="center")
    return svg(fig, f"{prev} days in the 12 weeks before, {cur} days in the last 12 weeks")


def mix_bars(rows, zones, w=420, h=104):
    """Revolut "Revenue Mix": one flat bar per period, cut into blocks, total at the end."""
    fig, ax = canvas(w, h)
    left, bar_h = 100, 24
    longest = max(sum(c.values()) for _, c in rows)
    scale = (w - left - 44) / longest
    for i, (name, counts) in enumerate(rows):
        y, x = h - 34 - i * 42, left
        ax.text(0, y + bar_h / 2, name, fontsize=8, color=INK, va="center")
        for z, col in zip(zones, ZONE_RAMP):
            n = counts.get(z, 0)
            if n:
                ax.add_patch(plt.Rectangle((x, y), n * scale - 1.5, bar_h, fc=col,
                                           ec="#E3CFCB" if col == ZONE_RAMP[-1] else "none", lw=0.6))
                x += n * scale
        ax.text(x + 5, y + bar_h / 2, f"{sum(counts.values())}", fontsize=14, color=INK, va="center")
    return svg(fig, "Pain entries by body area, last 12 weeks and the 12 weeks before")


def ring(values, total, w=250, h=214):
    """Revolut "Total compensation": open ring in three parts, total in the middle."""
    fig, ax = canvas(w, h)
    cx, cy, r = w / 2, h / 2 - 12, 92
    sweep, gap = 270.0, 9.0
    usable = sweep - gap * (len(values) - 1)
    a = 225.0
    for v, (_, col) in zip(values, BANDS):
        span = usable * v / sum(values)
        t = np.radians(np.linspace(a, a - span, 60))
        ax.plot(cx + r * np.cos(t), cy + r * np.sin(t), color=col, lw=8.5, solid_capstyle="round")
        a -= span + gap
    ax.text(cx, cy + 30, "Total", fontsize=11, color=INK, ha="center")
    ax.text(cx, cy - 8, f"{total}", fontsize=30, fontweight="bold", color=INK, ha="center")
    ax.text(cx, cy - 30, "days with pain", fontsize=9, color=INK2, ha="center")
    return svg(fig, f"{total} days with pain, split by the pain number entered")


def stacked_months(table, in_progress, w=600, h=300):
    """Revolut "Compensation over time": stacked columns, date inside the foot, dashed = not finished."""
    fig, ax = canvas(w, h)
    right, top = 46, 16
    n = len(table)
    slot = (w - right) / n
    bw = min(40, slot * 0.6)
    ymax = int(np.ceil(table.sum(axis=1).max() / 2) * 2)
    scale = (h - top) / ymax
    for v in (0, ymax // 2, ymax):
        ax.text(w, v * scale + (4 if v == 0 else -4), f"{v} days" if v else "0", fontsize=8,
                color=INK2, ha="right", va="bottom" if v == 0 else "top")
    for i, (month, counts) in enumerate(table.iterrows()):
        x, y = slot * i + (slot - bw) / 2, 0
        dashed = month == in_progress
        for v, (_, col) in zip(counts, BANDS):
            if v:
                rbox(ax, x, y, bw, v * scale - 3, 5, fc=col, alpha=0.45 if dashed else 1,
                     ec=BURGUNDY if dashed else "none", lw=1 if dashed else 0, ls=(0, (2, 2)) if dashed else "-")
                y += v * scale
        rbox(ax, x + bw / 2 - 15, 4, 30, 14, 4, fc="#FFFFFF", alpha=0.82, ec="none")
        ax.text(x + bw / 2, 11, month.strftime("%b"), fontsize=8, fontweight="bold", color=INK, ha="center", va="center")
    return svg(fig, "Days with pain each month, stacked by the pain number entered")


def split_bar(a, b, w=250, h=12):
    """Revolut "All time equity": one thin bar in two parts."""
    fig, ax = canvas(w, h)
    cut = 5 + (w - 10) * a / (a + b)
    ax.plot([5, cut - 5], [h / 2] * 2, color=RASPBERRY, lw=4.5, solid_capstyle="round")
    ax.plot([cut + 5, w - 5], [h / 2] * 2, color="#CDB7B3", lw=4.5, solid_capstyle="round")
    return svg(fig, f"{a} of {a + b}")


def week_lines(cur, prev, w=620, h=230):
    """Revolut "Total sales over time": smooth line for this period, grey line for the one before."""
    fig = plt.figure(figsize=(w / 100, h / 100), dpi=100)
    ax = fig.add_axes([4 / w, 26 / h, (w - 40) / w, (h - 34) / h])
    x = np.arange(7)
    xs = np.linspace(0, 6, 240)
    for series, col, lw in ((prev, "#C3ACA8", 1.8), (cur, RASPBERRY, 2.4)):
        ax.plot(xs, PchipInterpolator(x, series.values.astype(float))(xs), color=col, lw=lw, solid_capstyle="round")
    first = float(cur.iloc[0])
    ax.axhline(first, color=INK2, lw=0.7, ls=(0, (2, 3)))
    ax.text(0.0, first, f" {int(first)}/10 ", fontsize=8, color=INK, va="center", ha="left",
            bbox=dict(boxstyle="round,pad=0.35", fc="#F6E4E1", ec="none"))
    ax.set_xlim(-0.05, 6.1); ax.set_ylim(0, 10.4)
    ax.set_yticks([0, 2.5, 5, 7.5, 10]); ax.set_yticklabels(["0", "2.5", "5", "7.5", "10"])
    ax.yaxis.tick_right()
    ax.set_xticks(x); ax.set_xticklabels([d.strftime("%a") for d in cur.index])
    for lab, al in zip(ax.get_xticklabels(), ["left"] + ["center"] * 5 + ["right"]):
        lab.set_ha(al)
    ax.tick_params(length=0, labelsize=8, colors=INK2, pad=6)
    ax.grid(axis="y", color=GRID, lw=0.8)
    ax.set_axisbelow(True)
    for s in ax.spines.values():
        s.set_visible(False)
    return svg(fig, "Highest pain number each day, last 7 days against the 7 days before")


def paired_bars(rows, w=300, h=230):
    """Revolut "Staff by total sales": bright bar for this period over a grey bar for the one before."""
    fig = plt.figure(figsize=(w / 100, h / 100), dpi=100)
    ax = fig.add_axes([0.27, 0.09, 0.70, 0.90])
    top = max(max(c, p) for _, c, p in rows)
    step = 2 if top <= 10 else 5 if top <= 25 else 10
    xmax = int(np.ceil(top * 1.3 / step)) * step
    unit = xmax / (w * 0.70)                      # data units per pixel
    for i, (name, cur, prev) in enumerate(rows):
        y = len(rows) - 1 - i
        for v, yy, col in ((cur, y + 0.16, RASPBERRY), (prev, y - 0.14, "#D5C0BC")):
            if v:                                 # 8px bar with round ends, ending exactly at v
                ax.plot([4 * unit, max(v - 4 * unit, 4 * unit)], [yy, yy], color=col, lw=5.8, solid_capstyle="round")
        d = cur - prev
        mark = "no change" if d == 0 else f"{'▲' if d > 0 else '▼'} {abs(d)}"
        ax.text(cur + 5 * unit, y + 0.16, f"{cur}", fontsize=8.5, fontweight="bold", color=INK, va="center")
        ax.text(cur + (11 + 6 * len(str(cur))) * unit, y + 0.16, mark, fontsize=7, color=INK2, va="center")
        ax.text(-0.36, y + 0.02, name, fontsize=8, color=INK, va="center", transform=ax.get_yaxis_transform(),
                linespacing=1.25)
    ax.set_xlim(0, xmax); ax.set_ylim(-0.5, len(rows) - 0.45)
    ax.set_xticks(np.arange(0, xmax + 1, step)); ax.set_yticks([])
    ax.tick_params(length=0, labelsize=8, colors=INK2)
    ax.grid(axis="x", color=GRID, lw=0.8); ax.set_axisbelow(True)
    for s in ax.spines.values():
        s.set_visible(False)
    return svg(fig, "Counts for the last 12 weeks against the 12 weeks before")
