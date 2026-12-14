"""Put the matplotlib charts and the counted numbers into one self-contained HTML page."""
import html
import sys
from pathlib import Path

import pandas as pd

import dashboards as D

HERE = Path(__file__).parent
df = D.load(HERE / "sam_records.csv")
m = D.metrics(df)
L, P, W, PW = m["last12"], m["prev12"], m["week"], m["prevweek"]
e = html.escape


def fmt(d, f="%-d %b %Y"):
    return pd.Timestamp(d).strftime(f)


ICON = {
    "pain": '<circle cx="12" cy="12" r="3" fill="currentColor"/><circle cx="12" cy="12" r="7"/>',
    "bleeding": '<path d="M12 4c3 4 5 6.5 5 9a5 5 0 0 1-10 0c0-2.5 2-5 5-9z" fill="currentColor"/>',
    "appointment": '<rect x="5" y="6" width="14" height="13" rx="2"/><path d="M5 10h14M9 4v4M15 4v4"/>',
    "treatment": '<rect x="4" y="9" width="16" height="6" rx="3"/><path d="M12 9v6"/>',
    "cal": '<rect x="5" y="6" width="14" height="13" rx="2"/><path d="M5 10h14M9 4v4M15 4v4"/>',
    "cmp": '<rect x="4" y="6" width="7" height="12" rx="1.5"/><path d="M14 6h4a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-4" stroke-dasharray="2 2"/>',
}


def icon(k, s=16):
    return (f'<svg class="i" viewBox="0 0 24 24" width="{s}" height="{s}" fill="none" stroke="currentColor" '
            f'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{ICON[k]}</svg>')


# ------------------------------------------------------------ picture 1 ----
zones = list(L["zones"].add(P["zones"], fill_value=0).sort_values(ascending=False).index)[:6]
pairs = [
    ("Days with pain", P["pain_days"], L["pain_days"]),
    ("Days with pain of 7 or more", P["high_days"], L["high_days"]),
    ("Days of bleeding", P["bleed_days"], L["bleed_days"]),
    ("Days pain stopped me", P["stopped_days"], L["stopped_days"]),
]
svgs = [D.pair_columns(a, b, "12 wks before", "Last 12 wks") for _, a, b in pairs]


def tile(i, cls):
    return f'<div class="t {cls}"><h4>{pairs[i][0]}</h4>{svgs[i]}</div>'


mix = D.mix_bars([("Last 12 weeks", L["zones"].to_dict()), ("12 weeks before", P["zones"].to_dict())], zones)
legend = "".join(f'<span><i style="background:{c}"></i>{e(z)}</span>' for z, c in zip(zones, D.ZONE_RAMP))
dash1 = f"""
<div class="dash d1">
  <h3 class="dtitle">Last 12 weeks, highlights</h3>
  <div class="g1">
    {tile(0, 'a')}
    <div class="t b"><div><h4>{pairs[1][0]}</h4>{svgs[1]}</div><p class="aside">Counted from Sam's own entries, {fmt(D.LAST12[0], '%-d %b')} to {fmt(D.LAST12[1])}, beside the 12 weeks before.</p></div>
    <div class="t c hero"><b>On record for {m['days_on_record']} days</b><small>since {fmt(m['first_day'])}, as at {fmt(D.TODAY)}</small></div>
    <div class="t d big"><b>{m['highest']}/10</b><span>Highest pain entered, on {m['highest_times']} days since July</span></div>
    {tile(2, 'e')}
    <div class="t f"><h4>Where the pain was</h4>{mix}<div class="lg2">{legend}</div></div>
    {tile(3, 'g')}
  </div>
</div>"""

# ------------------------------------------------------------ picture 2 ----
bt = m["bands_total"]
months = m["bands_month"]
in_progress = months.index[-1]
ring = D.ring(list(bt), m["six_pain_days"])
st_wide = D.stacked_months(months, in_progress, 600, 350)
st_phone = D.stacked_months(months, in_progress, 330, 250)
ring_leg = "".join(f'<div><i style="background:{c}"></i><span>{n}</span><small>{v} days</small></div>'
                   for (n, c), v in zip(D.BANDS, bt))
bar_leg = "".join(f'<span><i style="background:{c}"></i>{n}</span>' for n, c in D.BANDS)
stopped, notstopped = m["six_stopped"], m["six_pain_days"] - m["six_stopped"]
appts = ""
for _, a in m["appointments"].iterrows():
    out = a.detail.split("; ")[0] if isinstance(a.detail, str) and a.detail else ""
    pill = f'<em>{e(out)}</em>' if out else '<em class="none">No outcome entered</em>'
    appts += (f'<div class="ap"><span class="ic">{icon("appointment", 15)}</span>'
              f'<span class="who">{e(a.title)}<small>{fmt(a.date, "%b %Y")}</small></span>{pill}</div>')
dash2 = f"""
<div class="dash d2">
  <nav class="side" aria-label="App sections (not working, shown for layout)"><span class="logo">Z</span>
    <span>Today</span><span class="on">Evidence</span><span>Doctor</span></nav>
  <div class="main2">
    <h3 class="dtitle">My record</h3>
    <div class="card who"><span class="av">S</span><div><b>Sam</b><p><em class="ok">Recording</em> Sample user · first entry {fmt(m['first_day'])} · last entry {fmt(D.TODAY)}</p></div>
      <div class="btns"><span class="btn">{icon('pain', 14)} Add entry</span><span class="btn">···</span></div></div>
    <div class="tabs"><span class="on">Pain</span><span>Bleeding · {int(df[df.kind == 'bleeding'].date.nunique())}</span><span>What it stopped</span><span>Treatments · {len(m['treatments'])}</span><span>Appointments · {len(m['appointments'])}</span></div>
    <div class="g2">
      <div class="card ringc"><h4>Days with pain <span class="lnk">Since July</span></h4>{ring}<div class="lg3">{ring_leg}</div></div>
      <div class="card split"><h4>Pain that stopped me <span class="lnk">Detail view</span></h4>
        <div class="sp"><span class="hot">Stopped me</span><b>{m['six_pain_days']} days</b><span>Did not</span></div>{D.split_bar(stopped, notstopped)}
        <div class="sp"><span class="hot">{stopped}</span><span>{notstopped}</span></div></div>
      <div class="card over"><h4>Days with pain over time <span class="lnk">Monthly</span></h4>
        <div class="lg1">{bar_leg}<span><i class="dash-i"></i>Month not finished</span></div>
        <div class="wide-only">{st_wide}</div><div class="phone-only">{st_phone}</div></div>
      <div class="card apps"><h4>Appointments <span class="lnk">All appointments</span></h4><div class="aprow">{appts}</div></div>
    </div>
  </div>
</div>"""

# ------------------------------------------------------------ picture 3 ----
rows3 = ""
for (_, t), col in zip(m["treatments"].iterrows(), (D.BURGUNDY, D.RASPBERRY, D.INK)):
    rows3 += (f'<div class="row3"><span class="logo3" style="background:{col}">{e(t.title[0])}</span>'
              f'<span class="nm"><b>{e(t.title)}</b><small>{e(t.detail)}</small></span>'
              f'<span class="val"><b>{fmt(t.date, "%b %Y")}</b><small>Helped: {e(t.helped.lower())}</small></span></div>')
dash3 = f"""
<div class="dash d3">
  <h3>Treatments</h3>
  <div class="list3">{rows3}</div>
  <p class="fine"><b>Sam's own words, as she entered them. The date is when she started each one.</b><br>
  Sample record. Zeeba Health lists what was tried and what she said happened. It does not recommend a treatment.</p>
</div>"""

# ------------------------------------------------------------ picture 4 ----
ln_wide = D.week_lines(m["week_line"], m["prevweek_line"], 620, 230)
ln_phone = D.week_lines(m["week_line"], m["prevweek_line"], 330, 200)
dz = [(z.replace(" centre", "").replace(" ", "\n", 1) if len(z) > 9 else z, int(L["zones"].get(z, 0)), int(P["zones"].get(z, 0)))
      for z in zones[:4]]
imp = list(L["impacts"].index[:3])
di = [(i.replace("work or study early", "work or\nstudy early").replace("off work or", "off work\nor").replace("Cancelled ", "Cancelled\n").replace("Broken ", "Broken\n"),
       int(L["impacts"].get(i, 0)), int(P["impacts"].get(i, 0))) for i in imp]
bars_a, bars_b = D.paired_bars(dz), D.paired_bars(di)
dw = W["highest"] - PW["highest"]
chg = "the same as the 7 days before" if dw == 0 else f"{'▲' if dw > 0 else '▼'} {abs(dw)} {'higher' if dw > 0 else 'lower'} than the 7 days before"
recent = ""
for _, r in m["recent"].iterrows():
    if r.kind == "pain":
        name, val = f"Pain, {r.zones.split('; ')[0].replace(' centre', '').lower()}", f"{int(r.pain_score)}/10"
    else:
        name, val = "Bleeding", r.flow
    recent += f'<div class="ro"><span class="ic sq">{icon(r.kind, 14)}</span><span>{e(name)}<small>{fmt(r.date, "%a %-d %b")}</small></span><b>{e(val)}</b></div>'
stats = [("Days with pain", W["pain_days"]), ("Entries saved", W["entries"]),
         ("Days of bleeding", W["bleed_days"]), ("Days pain stopped me", W["stopped_days"])]
dash4 = f"""
<div class="dash d4">
  <div class="top4"><h3 class="dtitle">Home</h3><span class="chip"><span class="av s">S</span> Sam's record</span></div>
  <div class="g4"><div class="l4">
    <div class="card line"><h4>Pain over time ›</h4><div class="headline">{W['highest']}<small>/10 highest</small></div>
      <p class="chg">{chg}</p>
      <div class="chips"><span>{icon('cal', 13)} Last 7 days</span><span>{icon('cmp', 13)} vs 7 days before</span></div>
      <div class="wide-only">{ln_wide}</div><div class="phone-only">{ln_phone}</div></div>
    <div class="stats">{''.join(f'<div class="card st"><span>{t}</span><b>{v}</b></div>' for t, v in stats)}</div>
    <div class="card ba"><h4>Body areas by pain entries ›</h4>{bars_a}</div>
    <div class="card bb"><h4>What pain stopped, by entries ›</h4>{bars_b}</div>
    </div><div class="r4">
    <div class="card qa"><h5>Quick actions</h5><div class="q4">
      {''.join(f'<span class="q"><span class="ic">{icon(k, 14)}</span>{t}</span>' for k, t in (("pain", "New pain entry"), ("bleeding", "New bleeding"), ("appointment", "New appointment"), ("treatment", "New treatment")))}</div></div>
    <div class="card rec"><h5>Recent entries</h5>{recent}<span class="all">See all</span></div>
  </div></div>
  <p class="key4"><i style="background:{D.RASPBERRY}"></i>Last 7 days, or last 12 weeks in the two bar cards <i style="background:#C3ACA8"></i>The same length of time before</p>
</div>"""

# ------------------------------------------------------------- the page ----
sample = pd.concat([df[df.source == "app_seed"].sort_values("date").tail(7),
                    df[df.source == "synthetic"].sort_values("date").tail(7)])
sample = sample[["date", "kind", "pain_score", "zones", "stopped", "impacts", "flow", "title", "helped", "source"]].copy()
sample["pain_score"] = sample["pain_score"].astype("Int64").astype(str).replace("<NA>", "")
sample["date"] = sample["date"].dt.strftime("%Y-%m-%d")
sample["stopped"] = sample["stopped"].where(sample.kind == "pain", "")
table = sample.astype(object).fillna("").astype(str).replace("<NA>", "").to_html(index=False, border=0, classes="data")
counts = df.groupby("source").size()
code = "".join(f'<details class="src"><summary>{n}</summary><pre><code>{e((HERE / n).read_text())}</code></pre></details>'
               for n in ("make_dataset.py", "dashboards.py", "build_page.py"))


def section(n, name, pic, what, swaps, dash):
    li = "".join(f"<li><span>{a}</span><span>{b}</span></li>" for a, b in swaps)
    return f"""<section id="dashboard-{n}"><div class="sh"><p class="eyebrow">Dashboard {n} · copies picture {n} on your board</p>
<h2>{name}</h2><p>{pic} {what}</p>
<details class="swap"><summary>What stands in for what</summary><ul><li class="hd"><span>In the Revolut picture</span><span>Here</span></li>{li}</ul></details></div>{dash}</section>"""


body = "".join([
    section(1, "Highlights", "Your picture: the black “2025 Highlights” board.",
            "Same tiles in the same places: pairs of columns with the number inside and a pill above, a mix bar cut into blocks, one big-number tile and one picture tile.",
            [("Number of retail customers, 2024 and 2025", "Days with pain, the 12 weeks before and the last 12 weeks"),
             ("Retail transaction volume", "Days with pain of 7 or more"), ("Profit before tax", "Days of bleeding"),
             ("Total customer balances", "Days pain stopped her doing something"),
             ("Revenue mix by product", "Pain entries by body area"), ("“Top 3” tile", "Highest pain number entered"),
             ("Globe picture tile, “30 countries”", "Colour tile, days on record"), ("Pill “+30%”", "Pill with the change in days"),
             ("Photo of a woman", "A short note; no photo is used")], dash1),
    section(2, "My record", "Your picture: the dark “My profile” page with the ring and the tall columns.",
            "Same parts: name card, tab pills, an open ring with the total in the middle, a thin two-part bar, stacked columns with the date in the foot, and a bottom row of round icons with pills.",
            [("Total compensation ring", "Days with pain since July, split by the pain number she entered"),
             ("Base salary, vested equity, cash bonus", "Pain 1 to 3, pain 4 to 6, pain 7 to 10"),
             ("All time equity, vested and unvested", "Pain days that stopped her and pain days that did not"),
             ("Compensation over time, one column a year", "Days with pain, one column a month"),
             ("Dashed “projection” columns", "December, dashed because the month is not finished. Nothing is predicted."),
             ("Benefits row, “Enrolled”", "Appointments row, with the outcome she entered"),
             ("Side menu", "The app's three tabs")], dash2),
    section(3, "Treatments", "Your picture: the grey “ETFs” poster with three frosted rows.",
            "Same parts: a centred title, three see-through rows with a round badge, a name, a small grey line and two lines on the right, and small print underneath.",
            [("Three funds", "The three treatments in Sam's record"), ("Ticker under the name", "Kind of treatment"),
             ("Price", "Month she started it"), ("Green or red change", "Her answer to “did it help?”, in plain ink"),
             ("Concrete photo", "A soft blush wash"), ("Investment warning", "A line saying whose words these are")], dash3),
    section(4, "Home", "Your picture: the dark blue “Home” page with the wavy line.",
            "Same parts: a big number over two smooth lines, two chips, four number tiles, two cards of paired bars, quick actions and a short recent list.",
            [("Total sales over time, £6,478.96", "Highest pain number in the last 7 days"),
             ("Blue line and grey line", "Highest pain each day, last 7 days and the 7 days before"),
             ("Dotted line with “£505” tag", "Dotted line at Monday's number"),
             ("Net sales, order count, refunds, average order", "Days with pain, entries saved, days of bleeding, days pain stopped her"),
             ("Staff by total sales", "Body areas by pain entries, last 12 weeks and the 12 before"),
             ("Payment methods by total sales", "What pain stopped, by entries"),
             ("Green and red percentages", "The change as a plain count, in ink"),
             ("Quick actions, recent orders", "New entry buttons, recent entries")], dash4),
])

CSS = (HERE / "page.css").read_text()
page = f"""<!DOCTYPE html>
<html lang="en-GB">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Zeeba Health dashboards, Revolut layout</title>
<meta name="claude:search" content="Four health-record dashboards laid out like four finance dashboard pictures: a highlights board with paired columns, a record page with a ring and stacked monthly columns, a three-row treatments list, and a home page with a weekly line chart and paired bars. Charts are drawn by Python from a sample dataset. The viewer switches between the wide layout and a phone layout and can read the code and sample rows. Light blush page with burgundy and raspberry charts.">
<style>{CSS}</style>
</head>
<body>
<main>
<header class="intro">
<h1>Zeeba Health dashboards in the Revolut layout</h1>
<p>Four dashboards, one for each Revolut picture on your Canva board. Each keeps that picture's layout and chart types and shows a health record in Zeeba Health's light colours. Every chart is drawn by Python from a data file of {len(df)} rows for the sample user Sam.</p>
<p>{counts['app_seed']} rows are the app's own sample record for Sam, up to 24 September 2026. The other {counts['synthetic']} are made-up rows added by the code so the charts reach 13 December. Every number is a count of entries or a pain number as entered.</p>
<div class="toggle" role="group" aria-label="Layout"><button type="button" id="view-wide" aria-pressed="true">Laid out like the picture</button><button type="button" id="view-phone" aria-pressed="false">On a phone</button></div>
</header>
{body}
<section id="python"><div class="sh"><h2>The Python and the data</h2>
<p>Three scripts made this page. The first writes the data file, the second counts and draws, the third assembles the page. Open one to read it.</p></div>
{code}
<h3 class="th">14 of the {len(df)} rows in sam_records.csv</h3>
<div class="scroll">{table}</div></section>
</main>
<script>
(function(){{
  var w=document.getElementById('view-wide'),p=document.getElementById('view-phone');
  function set(phone){{document.body.classList.toggle('phone',phone);w.setAttribute('aria-pressed',String(!phone));p.setAttribute('aria-pressed',String(phone));}}
  w.addEventListener('click',function(){{set(false)}});p.addEventListener('click',function(){{set(true)}});
}})();
</script>
</body>
</html>"""
out = Path(sys.argv[1])
out.write_text(page)
print("wrote", out, f"{len(page) / 1024:.0f} KB")
