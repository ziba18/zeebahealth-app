# Builds ../13c-flagship-first-run.html. Styles, icons, welcome and consent are copied from ../13-zeeba-flagship.html (designer E); that file is not edited.
import re, os
D=os.path.dirname(os.path.abspath(__file__)); M=os.path.dirname(D)
E=open(os.path.join(M,'13-zeeba-flagship.html')).read()
styles=re.findall(r'<style>(.*?)</style>',E,flags=re.S)
base,flag=styles[0],styles[2]
syms=open(os.path.join(D,'symbols.html')).read()
units=re.split(r'(?=<div class="unit")',E)
def inner(u): return u[u.index('<div class="unit">')+len('<div class="unit">'):u.rindex('<div class="cap">')]
welcome=inner(units[1]); consent=inner(units[8])
assert '<li>appointment notes, notes for your doctor</li>' in consent
if 'sex-related pain' not in consent: consent=consent.replace('<li>appointment notes, notes for your doctor</li>','<li>appointment notes, notes for your doctor</li><li>mood, sex-related pain, fertility and family history, if you choose to answer those questions</li>')
consent=consent.replace('line-height:1.36','line-height:1.25').replace('font-size:16px;line-height:1.35','font-size:16px;line-height:1.28').replace('min-height:56px;align-items:center','min-height:52px;align-items:center')
consent=consent.replace('<div class="scroll" style="padding-bottom:120px">','<div class="scroll" style="padding-bottom:120px;padding-top:40px">')
consent=consent.replace('<i class="on"></i><i></i><i></i><i></i><i></i><i></i><i></i>','<i class="on"></i><i class="on"></i><i class="on"></i>')

PAIN={5:8,10:6,14:6,16:8,18:6,20:9,22:7,24:8,26:8,27:9}; BLEED={21:1,22:2,23:2,24:1,25:1,26:1}
def col(v): return '#3F3CA8' if v>=7 else '#8E8CE6'
def bars(W=310,H=120,labels=True):
    L,R,top,base=22,W-4,16,H; step=(R-L)/28; s=''
    for v in (0,5,10):
        y=base-v*(base-top)/10
        s+=f'<line x1="{L}" x2="{R}" y1="{y}" y2="{y}" stroke="#D1D1D6"/><text x="{L-6}" y="{y+4}" text-anchor="end" font-size="13" fill="#48484A">{v}</text>'
    for i in range(28):
        x=L+i*step+step/2
        if i in PAIN:
            h=PAIN[i]*(base-top)/10
            s+=f'<rect x="{x-3.6:.1f}" y="{base-h:.1f}" width="7.2" height="{h:.1f}" rx="3.6" fill="{col(PAIN[i])}"/>'
            if labels: s+=f'<text x="{x:.1f}" y="{base-h-4:.1f}" text-anchor="middle" font-size="13" font-weight="700" fill="#1C1C1E">{PAIN[i]}</text>'
        if i in BLEED:
            r=5.2 if BLEED[i]==2 else 3.6; y=base+30
            s+=f'<path d="M{x:.1f} {y-r:.1f}C{x+r:.1f} {y:.1f} {x+r*.8:.1f} {y+r:.1f} {x:.1f} {y+r:.1f}C{x-r*.8:.1f} {y+r:.1f} {x-r:.1f} {y:.1f} {x:.1f} {y-r:.1f}Z" fill="#E0492F"/>'
    s+=f'<text x="{L}" y="{base+16}" font-size="13" fill="#48484A">28 Aug</text><text x="{R}" y="{base+16}" text-anchor="end" font-size="13" font-weight="700" fill="#1C1C1E">24 Sep</text>'
    s+=f'<text x="{L}" y="{base+34}" font-size="13" font-weight="600" fill="#B5341D">Period</text>'
    return f'<svg viewBox="0 0 {W} {H+40}" width="100%" role="img" aria-label="Bars of the number given each day, 0 to 10, with period days marked underneath" style="display:block;font-family:ui-rounded,system-ui">{s}</svg>'

def nav(label,n,total=6,back=True):
    dots=''.join('<i class="on"></i>' if i<n else '<i></i>' for i in range(total))
    return f'''<div class="nav">
      <button class="circ" aria-label="Back"><svg><use href="#i-back"/></svg></button>
      <div style="flex:1;margin:0 12px"><p class="c" style="text-align:center;font-weight:600;margin-bottom:5px;color:#48484A">{label}</p><div class="prog" style="margin:0" role="img" aria-label="{label}">{dots}</div></div>
      <button class="circ" aria-label="Need help now?"><svg><use href="#i-help"/></svg></button>
    </div>'''
def wren(pose,hello,q,size=84):
    h=f'<p class="b" style="margin-bottom:2px;color:#48484A">{hello}</p>' if hello else ''
    return f'''<div style="display:flex;gap:6px;align-items:flex-end;margin:12px 0 14px">
      <img src="../assets/wren-{pose}.svg" alt="Wren" style="width:{size}px;height:{size}px;margin:0 -6px -6px -10px">
      <div class="bubble">{h}<h2 class="t1">{q}</h2></div>
    </div>'''
def why(t): return f'''<div class="note" style="margin-top:12px">
      <svg width="22" height="22" style="flex:none;margin-top:1px;color:#48484A"><use href="#i-help"/></svg>
      <p class="b" style="line-height:1.35"><b>Why we ask.</b> {t}</p>
    </div>'''
def dock(next_='Continue'): return f'''<div class="dock"><div class="dock2"><button class="btn quiet">Skip</button><button class="btn" data-next>{next_}</button></div></div>'''
def rows(items,h=60):
    o=''
    for t in items:
        on=t.startswith('*'); t=t.lstrip('*'); sub=''
        if '|' in t: t,sub=t.split('|'); sub=f'<span>{sub}</span>'
        o+=f'<button class="li noicon{" on" if on else ""}" data-choice style="min-height:{h}px"><div class="tx"><b>{t}</b>{sub}</div><span class="radio"></span></button>'
    return f'<div class="list">{o}</div>'
def phone(body,cap,attrs=''): return f'<div class="unit"><div class="phone"><div class="screen"{attrs}>\n{body}\n</div></div><div class="cap">{cap}</div></div>\n'
def question(label,n,pose,hello,q,hint,answers,whyt,cap,h=60,extra=''):
    hint=f'<p class="b" style="margin:0 4px 10px;color:#3A3A3C">{hint}</p>' if hint else ''
    return phone(f'''  <div class="scroll" style="padding-bottom:120px">
    {nav(label,n)}
    {wren(pose,hello,q)}
    {hint}{answers}
    {why(whyt)}{extra}
  </div>
  {dock()}''',cap)
def intro(k,title,sub,art,cap):
    dots=''.join(f'<i class="{"on" if i==k else ""}"></i>' for i in range(3))
    return phone(f'''  <div class="wash" style="height:300px"></div>
  <div class="scroll" style="padding:44px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:48px"><button class="circ" aria-label="Back"><svg><use href="#i-back"/></svg></button><button class="link" style="color:#1C1C1E;font-weight:600">Skip</button></div>
    <h2 style="font-size:34px;font-weight:800;letter-spacing:-.6px;line-height:1.08;margin:10px 4px 6px">{title}</h2>
    <p class="b" style="color:#3A3A3C;margin:0 4px 16px">{sub}</p>
    {art}
  </div>
  <div class="dock" style="background:var(--canvas)">
    <div class="pager" role="img" aria-label="Card {k+1} of 3">{dots}</div>
    <button class="btn">{'Next' if k<2 else 'Get started'}</button>
    <p style="font-size:14px;text-align:center;color:#48484A;margin-top:8px">{k+1} of 3</p>
  </div>''',cap)

P=[]
# 1 welcome (E's, unchanged)
P.append(f'<div class="unit">{welcome}<div class="cap">1 Welcome · photo: no face in frame (stand-in, not for release)</div></div>\n')
# 2-4 intro cards
P.append(intro(0,'Record in<br>a minute a day','One number, 0 to 10. Everything else is optional.',
 '''<div class="card demo" style="padding:14px 12px 12px"><span class="tag">EXAMPLE</span><h3 class="t2" style="padding:6px 4px 0">How's your body today?</h3>
      <div class="arc" data-arc data-value="6" data-demo></div><div class="anch"><span>0 = no pain</span><span>10 = worst pain you can imagine</span></div>
      <div class="btn" style="pointer-events:none">Save</div></div>
    <div style="display:flex;align-items:center;gap:2px;margin-left:-8px"><img src="../assets/wren-calm.svg" alt="Wren" style="width:64px;height:64px"><p class="b" style="font-weight:600">Two taps on a hard day. That is enough.</p></div>''',
 '2 Intro 1 of 3 · the real check-in, shown as an example'))
P.append(intro(1,'See it<br>add up','Your days, counted and drawn. Nothing is guessed.',
 f'''<div class="card" style="padding:14px 14px 10px"><span class="tag">SAMPLE RECORD</span>
      <p class="say" style="margin:8px 0 10px">Sam's record: symptoms on <span class="num">10</span> of the last <span class="num">28</span> days.</p>
      {bars()}
      <p class="b" style="margin-top:6px;color:#3A3A3C;font-size:16px;line-height:1.3">The number given each day, 0 to 10. Drops are period days.</p></div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px"><div class="card" style="margin:0;padding:12px 14px"><span class="num" style="font-size:30px">7</span><p class="b" style="line-height:1.25">days at 7 out of 10 or above</p></div><div class="card" style="margin:0;padding:12px 14px"><span class="num" style="font-size:30px">7</span><p class="b" style="line-height:1.25">days it stopped me</p></div></div>''',
 '3 Intro 2 of 3 · a real chart from the sample record'))
P.append(intro(2,'Hand your doctor<br>one clear page','PDF, print, or show it on your phone.',
 f'''<div class="paperpg" style="transform:rotate(-1.2deg);margin:6px 2px 14px">
      <div class="hd"><div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:20px">Sam</b><span class="tag" style="background:#1C1C1E;color:#fff">SAMPLE REPORT</span></div><p style="font-size:14px;color:#3A3A3C;margin-top:2px">For: Specialist clinic, 24 September 2026<br>Recorded by the patient. Not a clinical record.</p></div>
      <div class="bd"><p class="lab">In one line, in my words</p><p style="font-size:18px;font-weight:700;line-height:1.25">Pelvic pain and heavy periods for about 12 years.</p>
        <div class="four"><div><b>10</b><span>days with symptoms</span></div><div><b>7</b><span>days at 7 or above</span></div><div><b>7</b><span>days it stopped me</span></div></div>
        <p style="font-size:14px;color:#3A3A3C;margin-top:6px">Last 28 days, as I recorded them.</p><p class="lab" style="margin-top:10px">Pain and periods, last 28 days</p>{bars(310,70,False)}</div></div>
    <p class="b" style="text-align:center;color:#3A3A3C">You can see this before you sign up.</p>''',
 '4 Intro 3 of 3 · the sample report itself, before any account'))
# 5 sign up
P.append(phone('''  <div class="wash"></div>
  <div class="scroll" style="padding:44px 20px 30px">
    <div style="display:flex;align-items:center;height:48px"><button class="circ" aria-label="Back"><svg><use href="#i-back"/></svg></button></div>
    <div style="display:flex;align-items:flex-end;gap:4px;margin:8px 0 6px -10px"><img src="../assets/wren-wave.svg" alt="Wren" style="width:92px;height:92px"><h2 class="large" style="padding-bottom:10px">Make your<br>account</h2></div>
    <div class="note" style="margin-bottom:18px"><svg width="22" height="22" style="flex:none;margin-top:1px;color:#48484A"><use href="#i-lock"/></svg><p class="b" style="line-height:1.35"><b>Why an account.</b> So your record is kept safe and you can get it back.</p></div>
    <button class="btn" style="background:#000;font-size:19px;min-height:56px"><span style="font-family:-apple-system,'SF Pro Text';font-size:22px;margin-top:-3px">&#63743;</span>Continue with Apple</button>
    <button class="btn" style="background:#fff;color:#1F1F1F;border:1px solid #747775;font-size:19px;min-height:56px;margin-top:12px"><svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true"><path fill="#4285F4" d="M23 12.3c0-.8-.1-1.6-.2-2.300H12v4.400h6.200a5.300 5.300 0 0 1-2.300 3.500v2.900h3.700c2.200-2 3.400-5 3.400-8.500z"/><path fill="#34A853" d="M12 23.500c3.100 0 5.700-1 7.600-2.800l-3.700-2.900c-1 .7-2.300 1.100-3.900 1.100-3 0-5.500-2-6.400-4.700H1.800v3A11.500 11.500 0 0 0 12 23.500z"/><path fill="#FBBC05" d="M5.600 14.200a6.900 6.900 0 0 1 0-4.400v-3H1.800a11.500 11.500 0 0 0 0 10.400l3.800-3z"/><path fill="#EA4335" d="M12 5.100c1.700 0 3.200.6 4.400 1.700l3.300-3.300A11.500 11.500 0 0 0 1.800 6.800l3.800 3C6.500 7.100 9 5.100 12 5.100z"/></svg>Continue with Google</button>
    <div style="display:flex;align-items:center;gap:12px;margin:18px 4px;color:#48484A;font-size:16px"><i style="flex:1;height:1px;background:#C7C7CC"></i>or<i style="flex:1;height:1px;background:#C7C7CC"></i></div>
    <button class="btn quiet" style="background:#fff;min-height:56px;font-size:19px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5.500" width="18" height="13" rx="2.500"/><path d="M4 7.500l8 6 8-6"/></svg>Continue with email</button>
    <p class="b" style="text-align:center;margin-top:18px">Already have one? <button class="link" style="padding:0;font-weight:600">Sign in</button></p>
    <p style="font-size:17px;color:#3A3A3C;text-align:center;line-height:1.4;margin-top:16px">Private to your account. No adverts.<br>Next, we ask before storing any health information.<br><u style="color:var(--accent);text-underline-offset:3px">Terms</u> · <u style="color:var(--accent);text-underline-offset:3px">Privacy policy</u></p>
  </div>''','5 Sign up · Apple first, then Google, then email'))
# 6 consent (E's)
P.append(f'<div class="unit">{consent}<div class="cap">6 Consent, on its own screen, before any health question · controller name is a placeholder</div></div>\n')
# 7 name
P.append(phone(f'''  <div class="scroll" style="padding-bottom:120px">
    {nav('Question 1 of 6',1)}
    {wren('wave','Hello, I am Wren.','What should we call you?')}
    <label class="field"><span class="c" style="color:#48484A;font-weight:600">Your first name or a nickname</span><span class="inp">Sam<i></i></span></label>
    <button class="chip" style="margin-top:10px;min-height:48px;font-size:17px;padding:0 16px">I'd rather not say</button>
    {why('So this feels like yours. It goes on your report only if you want it to.')}
    <div role="img" aria-label="A fountain pen on letters beside a jar of daisies" style="height:214px;border-radius:22px;margin-top:14px;background:url(../photos/web/still-daisies-pen-letters.jpg) 50% 68%/cover"></div>
  </div>
  {dock()}''','7 Question 1 of 6 · the only typing in the first run, and it can be skipped · photo: stand-in, not for release'))
# 8, 9
P.append(question('Question 2 of 6',2,'calm','Nice to meet you, Sam.','What brings you here?','Use your own words for it. Pick one.',
  rows(['*Endometriosis','PCOS|now also called PMOS','Both',"I don't have a name for it yet",'Something else'],62),
  'It decides which check-in questions come first. It does not change what Zeeba tells you.','8 Question 2 of 6 · her own words, one tap'))
P.append(question('Question 2 of 6 · one more',2,'calm','','Has a doctor told you that you have it?','',
  rows(['Yes, a doctor has told me','*No, or not yet',"I'm not sure"],62),
  'Your doctor will want to know what has been confirmed so far.','9 Follow-up to question 2 · its own screen · photo: stand-in, not for release',extra='<div role="img" aria-label="A hand holding a cup of tea among blankets; no face in frame" style="height:196px;border-radius:22px;margin-top:14px;background:url(../photos/web/rest-tea-in-bed-hand.jpg) 50% 46%/cover"></div>'))
# 10 tiles
T=[('t-pain','Pain',1),('t-drop','Heavy bleeding',1),('t-cal','Irregular or missing periods',0),('t-tired','Tiredness',1),('t-skin','Skin or hair changes',0),('t-mood','Mood',0),('t-loo','Bowel or bladder (poo or pee)',0),('t-baby','Trying for a baby',0)]
tiles=''.join(f'<button class="tile{" on" if on else ""}" data-multi><svg><use href="#{ic}"/></svg><span>{t}</span></button>' for ic,t,on in T)
P.append(phone(f'''  <div class="scroll" style="padding-bottom:120px">
    {nav('Question 3 of 6',3)}
    <div style="display:flex;gap:4px;align-items:center;margin:4px 0 8px -8px"><img src="../assets/wren-calm.svg" alt="Wren" style="width:60px;height:60px"><div><h2 class="t2">What bothers you most?</h2><p class="b" style="color:#3A3A3C">Pick up to 3. <b data-count>3 of 3 chosen</b></p></div></div>
    <div class="tiles" data-max="3">{tiles}</div>
    <div style="display:flex;gap:8px;margin-top:8px"><button class="chip" style="flex:1;justify-content:center;min-height:48px;font-size:16px">Something else</button><button class="chip" style="flex:1.2;justify-content:center;min-height:48px;font-size:16px">Nothing in particular</button></div>
    <p class="b" style="margin:10px 4px 0;line-height:1.3"><b>Why we ask.</b> Doctors often ask about this. We put it at the top of your report.</p>
  </div>
  {dock()}''','10 Question 3 of 6 · large tiles with a picture and a word'))
# 11 how long
P.append(question('Question 4 of 6',4,'calm','','How long has this been going on?','',
  rows(['Less than a year','1 to 2 years','3 to 5 years','6 to 10 years','*More than 10 years',"I'm not sure"],60),
  'How long you have had symptoms is one of the first things a doctor asks.','11 Question 4 of 6 · questions 5 and 6 are phones 13 and 14 in the third row'))
# 12 first entry landing
P.append(phone('''  <div class="wash"></div>
  <div class="scroll" style="padding-bottom:30px">
    <div class="top" style="margin-bottom:10px"><div><h2 class="large">It's on your record</h2><p class="b" style="margin-top:4px;color:#3A3A3C">Your first entry, Thursday 24 September</p></div></div>
    <div class="card" style="padding:14px 16px">
      <p class="b" style="color:#3A3A3C">How's your body today?</p>
      <div style="display:flex;align-items:center;gap:8px;margin-top:2px"><span class="num" style="font-size:34px;line-height:1.1">9</span><span style="font-size:17px;font-weight:600">out of 10</span><span style="display:inline-flex;align-items:center;gap:4px;color:#1B6B34;font-size:17px;font-weight:700;margin-left:10px"><svg width="20" height="20"><use href="#i-tick"/></svg>Saved</span><button class="link" style="margin-left:auto;margin-right:-6px">Edit</button></div>
    </div>
    <div class="card" style="padding:14px 16px 4px;position:relative;overflow:hidden">
      <div class="kick k-ink" style="margin-bottom:6px"><svg><use href="#i-doc"/></svg>Your report for the doctor</div>
      <div style="display:flex;align-items:baseline;gap:8px"><span class="num" style="font-size:48px;line-height:1">1</span><span style="font-size:20px;font-weight:700">day on your record</span></div>
      <p class="b" style="margin-top:2px;color:#3A3A3C;max-width:230px">This number only goes up.</p>
      <div class="parts" role="img" aria-label="1 of 7 parts filled" style="margin-top:10px"><i class="on"></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
      <p class="b"><b>1 of 7 parts of your record filled:</b> pain levels.</p>
      <img src="../assets/wren-happy.svg" alt="Wren, pleased that your record has begun" style="position:absolute;right:-10px;top:-4px;width:84px;height:84px">
      <div style="display:flex;align-items:center;gap:10px;border-top:1px solid var(--line);min-height:50px;margin-top:8px;font-size:16px"><span class="tag" style="background:#1C1C1E;color:#fff">NEW</span><span style="flex:1"><b>Thursday 24 September</b></span><span style="color:#3A3A3C">Pain levels</span></div>
    </div>
    <button class="btn" style="margin:2px 0 14px">Go to Today</button>
    <div class="card" style="padding:14px 16px;margin:0">
      <div style="display:flex;gap:10px;align-items:center"><img src="../assets/wren-glyph.svg" alt="" style="width:36px;height:36px"><h3 style="font-size:19px;font-weight:700;line-height:1.2">Shall I remind you in the evening?</h3></div>
      <p class="b" style="color:#3A3A3C;margin:6px 0 10px">One short check-in a day is enough. A reminder never says anything about your health.</p>
      <div style="display:flex;gap:10px"><button class="btn quiet" style="min-height:48px;flex:1">No thanks</button><button class="btn quiet" style="min-height:48px;flex:1.4;background:var(--accent-soft);color:#8E1240">Yes, pick a time</button></div>
    </div>
  </div>''','12 First entry lands on her record · the reminder ask comes only now, as a small card'))

# 13 last period, 14 appointment (questions 5 and 6; in the run they sit between phones 11 and 12)
cells=''.join('<span></span>' for _ in range(1))
for d in range(1,31):
    cls='on' if d==18 else ('fut' if d>24 else '')
    lab=' aria-label="%d September 2026"'%d
    cells+='<button class="%s"%s%s>%d</button>'%(cls,lab,' disabled' if d>24 else '',d)
calendar='''<div class="card" style="padding:8px 10px 10px;margin-bottom:10px">
      <div style="display:flex;align-items:center;justify-content:space-between"><button class="circ" style="box-shadow:none;background:var(--fill)" aria-label="Month before"><svg><use href="#i-back"/></svg></button><b style="font-size:19px">September 2026</b><button class="circ" style="box-shadow:none;background:var(--fill);opacity:.4" aria-label="Month after" disabled><svg style="transform:scaleX(-1)"><use href="#i-back"/></svg></button></div>
      <div class="mcal"><i>Mon</i><i>Tue</i><i>Wed</i><i>Thu</i><i>Fri</i><i>Sat</i><i>Sun</i>'''+cells+'''</div>
      <p class="b" style="text-align:center;font-weight:600;margin-top:4px">Started Friday 18 September</p>
    </div>'''
P.append(phone(f'''  <div class="scroll" style="padding-bottom:120px">
    {nav('Question 5 of 6',5)}
    <div style="display:flex;gap:4px;align-items:center;margin:2px 0 8px -8px"><img src="../assets/wren-calm.svg" alt="Wren" style="width:60px;height:60px"><h2 class="t2">When did your last period start?</h2></div>
    {calendar}
    <div style="display:flex;gap:8px"><button class="chip" style="flex:1.2;justify-content:center;min-height:48px;font-size:16px">I don't have periods</button><button class="chip" style="flex:1;justify-content:center;min-height:48px;font-size:16px">I'm not sure</button></div>
    <p class="b" style="margin:10px 4px 0;line-height:1.3"><b>Why we ask.</b> So your report can show your symptoms next to your periods. <b>Zeeba does not predict your next period.</b></p>
  </div>
  {dock()}''','13 Question 5 of 6 · comes after phone 11 · tap a day; no prediction follows from it'))
P.append(phone(f'''  <div class="scroll" style="padding-bottom:120px">
    {nav('Question 6 of 6',6)}
    {wren('calm','Last question.',"Do you have a doctor's appointment coming up?")}
    <div class="list">
      <button class="li noicon on" data-choice style="min-height:66px"><div class="tx"><b>Yes, on this date</b><span style="font-size:17px;color:#1C1C1E;font-weight:600">Thursday 24 September 2026</span></div><span class="addb" style="background:var(--fill);color:#1C1C1E">Change</span><span class="radio" style="margin-left:6px"></span></button>
      <button class="li noicon" data-choice style="min-height:60px"><div class="tx"><b>Not yet</b></div><span class="radio"></span></button>
    </div>
    <p class="b" style="margin:4px 4px 8px;font-weight:600">Who is it with?</p>
    <div style="display:flex;gap:8px"><button class="chip" data-choice style="flex:.7;justify-content:center;min-height:48px;font-size:17px">GP</button><button class="chip on" data-choice style="flex:1.5;justify-content:center;min-height:48px;font-size:17px">Gynaecologist</button><button class="chip" data-choice style="flex:.9;justify-content:center;min-height:48px;font-size:17px">Other</button></div>
    {why('So your report is ready in time.')}
  </div>
  {dock('Finish')}''','14 Question 6 of 6 · comes before phone 12 · sets "ready by" on Today'))

EXTRA='''
.mcal{display:grid;grid-template-columns:repeat(7,1fr);gap:2px 0;margin-top:4px;text-align:center}
.mcal i{font-style:normal;font-size:13px;font-weight:600;color:#48484A;height:22px}
.mcal button{height:44px;font:600 18px var(--round);border-radius:22px;display:grid;place-items:center}
.mcal button.on{background:var(--accent);color:#fff}
.mcal button.fut{color:#AEAEB2}
.addb{min-height:36px;padding:0 14px;border-radius:18px;font-size:16px;font-weight:600;display:inline-flex;align-items:center}

body{min-width:2564px}
.row + .row{margin-top:26px}
.pager{display:flex;justify-content:center;gap:8px;margin-bottom:14px}
.pager i{width:8px;height:8px;border-radius:4px;background:#C7C7CC}.pager i.on{width:24px;background:var(--accent)}
.demo .arc button{pointer-events:none}
.field{display:block;margin:4px 0 0}
.inp{display:flex;align-items:center;height:60px;border-radius:16px;background:#fff;border:2px solid var(--accent);padding:0 16px;font-size:22px;font-weight:600;margin-top:6px}
.inp i{width:2px;height:28px;background:var(--accent);margin-left:2px}
.tiles{display:grid;grid-template-columns:1fr 1fr;gap:8px}
.tile{min-height:88px;border-radius:18px;background:#fff;border:2px solid transparent;display:flex;align-items:center;gap:10px;padding:8px 12px;text-align:left;font-size:17px;font-weight:600;line-height:1.2;position:relative}
.tile svg{width:38px;height:38px;flex:none;padding:7px;border-radius:12px;background:var(--fill);color:#1C1C1E}
.tile.on{border-color:var(--accent);background:var(--accent-soft)}
.tile.on svg{background:#fff;color:var(--accent)}
.tile.on::after{content:"";position:absolute;top:8px;right:10px;width:12px;height:6px;border-left:2.5px solid var(--accent);border-bottom:2.5px solid var(--accent);transform:rotate(-45deg)}
.c{font-size:14px}
.tag{font-size:13px}
.link{min-width:44px}
'''
TSYM='''<svg width="0" height="0" style="position:absolute"><defs>
<symbol id="t-pain" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M13 2.500L5 13.500h6l-1 8 8-11h-6z"/></symbol>
<symbol id="t-drop" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linejoin="round"><path d="M12 3c3.500 4.300 6 7.400 6 10.600a6 6 0 0 1-12 0C6 10.400 8.500 7.300 12 3z"/></symbol>
<symbol id="t-cal" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><rect x="3.500" y="5" width="17" height="15.500" rx="3"/><path d="M3.500 10h17M8 3v3.500M16 3v3.500M9.500 15.500h.01M14.500 15.500h.01"/></symbol>
<symbol id="t-tired" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M19.500 14.500A8 8 0 0 1 9.500 4.500a8 8 0 1 0 10 10z"/></symbol>
<symbol id="t-skin" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><circle cx="12" cy="13" r="7.500"/><path d="M6 9c1.500-4 6-5.500 9-4 2 1 3 2.500 3.500 4M9.500 13h.01M14.500 13h.01M10 16.500h4"/></symbol>
<symbol id="t-mood" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M7 18.500a4.500 4.500 0 0 1-.5-9 5.500 5.500 0 0 1 10.600 1.200A4 4 0 0 1 17 18.500z"/></symbol>
<symbol id="t-loo" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M7 3.500h3v8M4.500 11.500h15a7 7 0 0 1-5 6.700V21H9.500v-2.800a7 7 0 0 1-5-6.700z"/></symbol>
<symbol id="t-baby" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 11h16a8 8 0 0 1-16 0zM12 11V3a8 8 0 0 1 8 8"/><circle cx="8" cy="20.500" r="1.200"/><circle cx="16" cy="20.500" r="1.200"/></symbol>
</defs></svg>'''
JS=r'''
var $=function(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))};
$('.screen').forEach(function(s){var light=s.dataset.status==='light';
  s.insertAdjacentHTML('afterbegin','<div class="status'+(light?'':' blur')+'" style="color:'+(light?'#fff':'#1C1C1E')+'"><span>9:41</span><svg viewBox="0 0 49 13" fill="currentColor"><use href="#i-sig"/></svg></div>');});
var m=/[?&]only=(\d+)/.exec(location.search);
if(m){document.body.classList.add('only');$('.unit').forEach(function(u,i){if(i+1!==+m[1])u.style.display='none'});$('.row').forEach(function(r){r.style.margin='0'});}
$('[data-arc]').forEach(function(a){
  var cx=167,cy=162,R=140,h='';
  for(var i=0;i<=10;i++){var t=Math.PI*(190-i*20)/180;h+='<button data-pain="'+i+'" aria-label="'+i+' out of 10" style="left:'+(cx+R*Math.cos(t)).toFixed(1)+'px;top:'+(cy-R*Math.sin(t)).toFixed(1)+'px">'+i+'</button>';}
  h+='<div class="hero"><span class="ask">Tap your number</span><span class="n"></span><span class="o">out of 10</span></div>';
  a.innerHTML=h;
  function set(v){a.classList.add('set');$('button',a).forEach(function(b){b.classList.toggle('on',+b.dataset.pain===v)});a.querySelector('.n').textContent=v;}
  $('button',a).forEach(function(b){b.addEventListener('click',function(){set(+b.dataset.pain)})});
  if(a.dataset.value)set(+a.dataset.value);
});
$('[data-choice]').forEach(function(b){b.addEventListener('click',function(){$('[data-choice]',b.parentNode).forEach(function(o){o.classList.remove('on')});b.classList.add('on')})});
$('[data-multi]').forEach(function(b){b.addEventListener('click',function(){var g=b.parentNode,max=+g.dataset.max,n=$('.on',g).length;
  if(b.classList.contains('on'))b.classList.remove('on');else if(n<max)b.classList.add('on');
  var c=b.closest('.screen').querySelector('[data-count]');if(c)c.textContent=$('.on',g).length+' of '+max+' chosen';})});
$('[data-consent]').forEach(function(b){b.addEventListener('click',function(){b.classList.toggle('on');var all=$('[data-consent]').every(function(c){return c.classList.contains('on')});var g=document.querySelector('[data-agree]');g.disabled=!all;g.classList.toggle('off',!all);})});
'''
BAND='''<div class="band">
  <div><h1>13c · Flagship first run</h1><p class="idea">The complete first run in the flagship look, for a woman who is not confident with a phone: one thing per screen, big targets, a picture and a word on every choice, Wren asking in plain words, and the report shown before any account. Fourteen phones, read left to right; phones 13 and 14 (third row) come between 11 and 12 in the run.</p></div>
  <div class="src"><b>Modelled on:</b> Flo (refs/flo/sheet-1.jpg one confident two-line headline over a single rounded card on a soft wash, used for the three intro cards; sheet-2.jpg choices as a grid of large tiles, each a picture with a word and a tick when chosen, used for "What bothers you most?") · Duolingo (refs/duolingo/sheet-1.jpg a progress bar across the top of every step, the character with a speech bubble asking the question, one full-width button fixed at the bottom) · Noom (refs/noom/sheet-1.jpg the real chart and the real plan shown inside the pitch, so value comes before sign-up: intro cards 2 and 3) · Headspace (refs/headspace/sheet-1.jpg very few words per screen, big rounded blocks, a calm character) · Apple Health (refs/apple-health/sheet-1.jpg grouped white rows with a radio on grey, one question and one button) · 13-zeeba-flagship.html by designer E (styles, arc control, parts bar, welcome and consent copied unchanged). Patterns only. <b>Order:</b> welcome, 3 intro cards, sign-up, consent, then questions 1 to 6; questions 5 "When did your last period start?" and 6 "Do you have a doctor's appointment coming up?" are phones 13 and 14 in the third row and come between phones 11 and 12; then the first entry (phone 12). Wording from research/01-clinical.md 10.2 and LEGAL-CHECK.md section A. Photograph is a faceless stand-in, not for release.</div>
</div>'''
html=f'''<!doctype html>
<html lang="en-GB"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>13c Flagship first run · Zeeba Health</title>
<style>{base}</style><style>{flag}</style><style>{EXTRA}</style></head><body>
{syms}{TSYM}
{BAND}
<div class="row">
{''.join(P[:6])}</div>
<div class="row">
{''.join(P[6:12])}</div>
<div class="row">
{''.join(P[12:])}</div>
<script>{JS}</script></body></html>'''
html=re.sub(r'(\d)\.(\d)00(?=[^0-9])',r'\1.\2',html)
open(os.path.join(M,'13c-flagship-first-run.html'),'w').write(html)
print(len(html))
