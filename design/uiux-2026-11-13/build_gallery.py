#!/usr/bin/env python3
"""Builds the shareable gallery in ./gallery/ from the mockups, renders, photos and gallery-data.json.

  python3 build_gallery.py

gallery/index.html is the page (no doctype/html/head/body: the publisher wraps it).
gallery/mockups/*.html are the interactive directions, with a "back to all directions" bar added.
"""
import json, os, re, shutil, html, glob
from PIL import Image

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, 'gallery')
D = json.load(open(os.path.join(ROOT, 'gallery-data.json')))

shutil.rmtree(OUT, ignore_errors=True)
for d in ('mockups', 'shots', 'photos/web', 'assets'):
    os.makedirs(os.path.join(OUT, d))

BACK = ('<a href="../index.html" style="position:fixed;left:12px;bottom:12px;z-index:99999;background:#1c1c1e;color:#fff;'
        'font:600 14px -apple-system,system-ui,sans-serif;padding:10px 16px;border-radius:999px;text-decoration:none;'
        'box-shadow:0 4px 14px rgba(0,0,0,.25)">&larr; All directions</a>')

used = set()
D['directions'] = [d for d in D['directions'] if os.path.exists(os.path.join(ROOT, 'mockups', d['file'] + '.html')) and os.path.exists(os.path.join(ROOT, 'mockups', 'shots', d['file'] + '.png'))]
for d in D['directions']:
    f = d['file']
    src = open(os.path.join(ROOT, 'mockups', f + '.html'), encoding='utf-8').read()
    for m in re.findall(r'\.\./(photos/web/[\w\-.]+|assets/[\w\-.]+)', src):
        used.add(m)
    src = re.sub(r'(<body[^>]*>)', lambda m: m.group(1) + BACK, src, count=1)
    open(os.path.join(OUT, 'mockups', f + '.html'), 'w', encoding='utf-8').write(src)
    im = Image.open(os.path.join(ROOT, 'mockups', 'shots', f + '.png')).convert('RGB')
    # the row of phones without the reference band: find the band height from the data, else keep all
    top = d.get('crop_top', 0)
    im = im.crop((0, top, im.width, im.height))
    w = min(2400, im.width)
    im = im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)
    im.save(os.path.join(OUT, 'shots', f + '.jpg'), quality=80, optimize=True)
    d['_ratio'] = im.height / im.width
for u in sorted(used):
    p = os.path.join(ROOT, u)
    if os.path.exists(p):
        shutil.copy(p, os.path.join(OUT, u))
    else:
        print('MISSING', u)

e = html.escape

def direction_card(d):
    scores = []
    if d.get('ux') is not None:
        scores.append(f'<span class="score"><b>{d["ux"]}</b><i>/100</i> UX scorecard</span>')
    if d.get('shelf') is not None:
        scores.append(f'<span class="score"><b>{d["shelf"]}</b><i>/10</i> next to the real apps</span>')
    if d.get('legal'):
        scores.append(f'<span class="score legal">{e(d["legal"])}</span>')
    notes = f'<div class="notes"><div><h4>What works</h4><p>{e(d.get("good",""))}</p></div><div><h4>What still holds it back</h4><p>{e(d.get("weak",""))}</p></div></div>' if d.get('good') else ''
    pick = '<span class="pick">Lead\'s shortlist</span>' if d.get('pick') else ''
    return f'''
<article class="dir" id="d{d["n"]}">
  <header>
    <div class="num">{d["n"]}</div>
    <div class="ttl"><h3>{e(d["name"])} {pick}</h3><p>{e(d["idea"])}</p></div>
  </header>
  <p class="refs"><b>Modelled on</b> {e(d["refs"])}</p>
  <div class="strip" tabindex="0" aria-label="{e(d["name"])}: seven screens, scroll sideways"><img class="{d.get("cls","")}" src="shots/{d["file"]}.jpg" alt="{e(d["name"])}: welcome, first question, Today, where it hurts, Evidence, For my doctor, blood tests" decoding="async" style="aspect-ratio:{1/d["_ratio"]:.4f}"></div>
  <div class="meta">
    <div class="scores">{"".join(scores)}</div>
    <a class="open" href="mockups/{d["file"]}.html">Open and tap through</a>
  </div>
  {notes}
</article>'''

page = open(os.path.join(ROOT, 'gallery-template.html'), encoding='utf-8').read()
proto_src = os.path.join(ROOT, 'mockups', '13p-flagship-prototype.html')
proto = ''
if os.path.exists(proto_src):
    src = open(proto_src, encoding='utf-8').read()
    for m in re.findall(r'\.\./(photos/web/[\w\-.]+|assets/[\w\-.]+)', src):
        if os.path.exists(os.path.join(ROOT, m)):
            shutil.copy(os.path.join(ROOT, m), os.path.join(OUT, m))
    src = re.sub(r'(<body[^>]*>)', lambda m: m.group(1) + ('<style>@media (max-width:499px){.zb-back{display:none!important}}</style>' + BACK.replace('<a href', '<a class="zb-back" href').replace('bottom:12px', 'top:12px;opacity:.85').replace('left:12px','right:12px;left:auto')), src, count=1)
    open(os.path.join(OUT, 'mockups', '13p-flagship-prototype.html'), 'w', encoding='utf-8').write(src)
    proto = '<div class="proto"><p><b>Try the flagship like an app.</b> A tappable prototype: go through the first run, save a day, mark where it hurts, open Evidence and the doctor page. Best opened on your phone. Nothing is saved or sent.</p><a class="open" href="mockups/13p-flagship-prototype.html">Open the prototype</a></div>'
page = page.replace('@@PROTO@@', proto)
page = page.replace('@@DIRECTIONS@@', '\n'.join(direction_card(d) for d in D['directions']))
page = page.replace('@@JUMP@@', ''.join(f'<a href="#d{d["n"]}">{d["n"]} {e(d["short"])}</a>' for d in D['directions']))
for k, v in D.get('text', {}).items():
    page = page.replace('@@' + k + '@@', v)
open(os.path.join(OUT, 'index.html'), 'w', encoding='utf-8').write(page)

files = {}
for p in glob.glob(os.path.join(OUT, '**', '*'), recursive=True):
    if os.path.isfile(p) and not p.endswith('index.html'):
        rel = os.path.relpath(p, OUT)
        files[rel] = rel
json.dump(files, open(os.path.join(ROOT, 'gallery-files.json'), 'w'), indent=0)
tot = sum(os.path.getsize(os.path.join(OUT, f)) for f in files) + os.path.getsize(os.path.join(OUT, 'index.html'))
print('built', len(D['directions']), 'directions;', len(files), 'supporting files;', round(tot / 1e6, 1), 'MB')
