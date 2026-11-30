# Builds ../13f-flagship-evidence.html: the complete Evidence tab in the flagship look.
# Head (styles, icons, figure templates) and script are copied from ../13-zeeba-flagship.html (designer E); that file is not edited.
import re, os
D=os.path.dirname(os.path.abspath(__file__)); M=os.path.dirname(D)
E=open(os.path.join(M,'13-zeeba-flagship.html')).read()
head=E[:E.index('<div class="band"')]
head=head.replace('<title>','<title>13f Evidence · ',1)
script=re.findall(r'<script>.*?</script>',E,flags=re.S)[-1]
mine=open(os.path.join(D,'symbols.html')).read()
extra_syms='<svg width="0" height="0" style="position:absolute"><defs>'+''.join(re.findall(r'<symbol id="i-(?:chat|book)".*?</symbol>',mine,flags=re.S))+'</defs></svg>'
units=re.split(r'(?=<div class="unit")',E)
ev=[u for u in units if 'data-ev-say' in u][0]
ev=ev[ev.index('<div class="unit">')+len('<div class="unit">'):ev.rindex('<div class="cap">')]
ev=ev.replace('Deep inside or bottom on 1.','Deep inside (vagina) on 1. Bottom (back passage) on 1.')

PAIN={5:8,10:6,14:6,16:8,18:6,20:9,22:7,24:8,26:8,27:9}; BLEED={21:1,22:2,23:2,24:1,25:1,26:1}
def col(v): return '#3F3CA8' if v>=7 else '#8E8CE6'
def drop(x,y,heavy,s=1):
    f='#E0492F' if heavy else '#fff'
    return '<path transform="translate(%.1f,%s) scale(%s)" d="M0 -6C2.4 -3 4 -1 4 1a4 4 0 0 1-8 0c0-2 1.6-4 4-7z" fill="%s" stroke="#B5341D" stroke-width="1.3"/>'%(x,y,s,f)
def dlabel(i): return '28 Aug' if i==0 else '1 Sep' if i==4 else str(28+i if i<4 else i-3)
def cal():
    h=''.join(f'<div class="wd">{d}</div>' for d in 'FSSMTWT')
    for i in range(28):
        v=PAIN.get(i)
        dot=('<i class="'+('m' if v<7 else '')+'" style="background:'+col(v)+'">'+str(v)+'</i>') if v else '<i class="e"></i>'
        dr=f'<svg viewBox="-5 -7 10 13">{drop(0,0,BLEED[i]==2)}</svg>' if i in BLEED else ''
        h+=f'<div class="d">{dlabel(i)}{dot}{dr}</div>'
    return f'<div class="cal calc">{h}</div>'
def months():
    W,base=326,100; s=''
    for i,(mn,v,hi) in enumerate([('July',4,6),('August',4,7),('September',10,9)]):
        x=i*W/3+W/6; bh=v*7.5
        s+=f'<rect x="{x-27:.1f}" y="{base-bh}" width="54" height="{bh}" rx="5" fill="#3F3CA8"/><text x="{x:.1f}" y="{base-bh-5}" text-anchor="middle" font-size="13" font-weight="700" fill="#1C1C1E">{v} days</text>'
        s+=f'<text x="{x:.1f}" y="118" text-anchor="middle" font-size="13" font-weight="600" fill="#1C1C1E">{mn}</text><text x="{x:.1f}" y="136" text-anchor="middle" font-size="13" fill="#3A3A3C">highest {hi}</text>'
    return f'<svg viewBox="0 0 {W} 142" width="100%" role="img" aria-label="Days with symptoms recorded each month: July 4, August 4, September 10">{s}</svg>'
def first_bar():
    W,x0,base,h=326,24,96,80; dw=(W-x0-4)/28; s=''
    for v in (0,5,10):
        y=base-v*h/10; s+=f'<line x1="{x0}" x2="{W}" y1="{y}" y2="{y}" stroke="#E5E5EA"/><text x="{x0-6}" y="{y+4}" text-anchor="end" font-size="13" fill="#48484A">{v}</text>'
    for i in range(28):
        x=x0+i*dw+dw/2
        if i==27: s+=f'<rect x="{x-3.5:.1f}" y="{base-72}" width="7" height="72" rx="2.5" fill="#3F3CA8"/><text x="{x:.1f}" y="{base-76}" text-anchor="middle" font-size="13" font-weight="700" fill="#1C1C1E">9</text>'
        else: s+=f'<circle cx="{x:.1f}" cy="{base-1.5}" r="1.3" fill="#AEAEB2"/>'
    s+=f'<text x="{x0}" y="116" font-size="13" fill="#48484A">28 Aug</text><text x="{W}" y="116" text-anchor="end" font-size="13" font-weight="700" fill="#1C1C1E">Today</text>'
    return f'<svg viewBox="0 0 {W} 122" width="100%" role="img" aria-label="One bar: today, 9 out of 10">{s}</svg>'
def tired():
    V=[6,7,5,8,6,4,7,8,6,5,7,9,6,7,5,6,8,7,6,4,5,7,8,6,7,5,6,7]
    W,x0,base,h=326,24,78,64; dw=(W-x0-4)/28; s=''
    for v in (0,5,10):
        y=base-v*h/10; s+=f'<line x1="{x0}" x2="{W}" y1="{y}" y2="{y}" stroke="#E5E5EA"/><text x="{x0-6}" y="{y+4}" text-anchor="end" font-size="13" fill="#48484A">{v}</text>'
    for i,v in enumerate(V):
        x=x0+i*dw+dw/2; s+=f'<rect x="{x-3.5:.1f}" y="{base-v*h/10:.1f}" width="7" height="{v*h/10:.1f}" rx="2.5" fill="#0B7285"/>'
    s+=f'<text x="{x0}" y="96" font-size="13" fill="#48484A">28 Aug</text><text x="{W}" y="96" text-anchor="end" font-size="13" font-weight="700" fill="#1C1C1E">24 Sep</text>'
    return f'<svg viewBox="0 0 {W} 100" width="100%" role="img" aria-label="Sample: tiredness each day, 0 to 10">{s}</svg>'
def strip(kind):
    s=''
    for i in range(28):
        c=i%14; r=i//14; x=c*23.3+1; y=r*28+1
        if kind=='rec' and i in PAIN:
            tc='#fff' if PAIN[i]>=7 else '#1C1C1E'
            s+=f'<rect x="{x:.1f}" y="{y}" width="20" height="22" rx="5" fill="{col(PAIN[i])}"/><text x="{x+10:.1f}" y="{y+16}" text-anchor="middle" font-size="13" font-weight="700" fill="{tc}">{PAIN[i]}</text>'
        else: s+=f'<rect x="{x+.75:.1f}" y="{y+.75}" width="18.5" height="20.5" rx="5" fill="#fff" stroke="#8E8E93" stroke-width="1.5" stroke-dasharray="3 2.5"/>'
    return f'<svg viewBox="0 0 327 52" width="100%" role="img" aria-label="28 days: 10 show the number recorded, 18 are empty outlines" style="font-family:ui-rounded,system-ui">{s}</svg>'

TOP='''<div class="top" style="margin-bottom:10px"><h2 class="large">Evidence</h2><div class="acts"><button class="circ" aria-label="Need help now?"><svg><use href="#i-help"/></svg></button><button class="avatar" aria-label="Profile">S</button></div></div>'''
def back(title,to='Evidence'): return f'''<div class="nav"><button class="circ" aria-label="Back to {to}"><svg><use href="#i-back"/></svg></button><span class="mid">{title}</span><button class="circ" aria-label="Need help now?"><svg><use href="#i-help"/></svg></button></div>'''
def phone(body,cap,tab=True):
    t=' data-tab="evidence"' if tab else ''
    return '<div class="unit"><div class="phone"><div class="screen"'+t+'>\n<div class="scroll">'+body+'</div>\n</div></div><div class="cap">'+cap+'</div></div>\n'
def kv(rows,first=True):
    o=''
    for i,(a,b) in enumerate(rows):
        st=' style="border:0"' if (i==0 and first) else ''
        o+='<div class="kv"'+st+'><span>'+a+'</span><span>'+b+'</span></div>'
    return o
def rank(rows,mx):
    return '<div class="rank">'+''.join(f'<div><span>{t}</span><u><i style="width:{max(n/mx*100,0):.0f}%"></i></u><b>{n}</b></div>' for t,n in rows)+'</div>'
def li(icon,t,sub='',right='<svg class="chev"><use href="#i-chev"/></svg>'):
    sub=f'<span>{sub}</span>' if sub else ''
    return f'<button class="li"><span class="ic"><svg><use href="#{icon}"/></svg></span><div class="tx"><b>{t}</b>{sub}</div>{right}</button>'

P=[]
P.append(f'<div class="unit">{ev}<div class="cap">1 Evidence, 4 weeks · designer E\'s screen, unchanged · the range switch works</div></div>\n')
# 2 scrolled on
P.append(phone(f'''
    <div class="card" style="padding:10px 14px 6px;margin-top:4px;margin-bottom:10px">
      <div class="kick k-pain" style="margin-bottom:2px"><svg><use href="#i-cal"/></svg>Day by day<span class="r">10 entries<svg><use href="#i-chev"/></svg></span></div>
      <p class="b" style="font-weight:600;margin-bottom:4px">Highest: 9, on 17 and 24 September.</p>
      {cal()}
    </div>
    <div class="card" style="padding:10px 14px 6px;margin-bottom:10px">
      <div class="kick k-pain" style="margin-bottom:2px"><svg><use href="#i-chat"/></svg>What you ticked most<span class="r"><svg><use href="#i-chev"/></svg></span></div>
      <p class="b" style="font-weight:600;margin-bottom:4px">Days you ticked each one, of 10. <span class="tag">SAMPLE COUNTS</span></p>
      {rank([('Sharp or stabbing',5),('Cramping',5),('Legs, as a place',4),('Tiredness 5 or above',3),('Felt sick',2)],5)}
    </div>
    <div class="card" style="padding:10px 14px 2px;margin-bottom:0">
      <div class="kick k-bleed" style="margin-bottom:0"><svg><use href="#i-drop"/></svg>Your periods<span class="r"><svg><use href="#i-chev"/></svg></span></div>
      <div class="kvc">{kv([('Started 26 June','first recorded'),('Started 24 July','28 days after'),('Started 21 August','28 days after'),('Started 18 September','28 days after')])}</div>
    </div>''','2 The same page scrolled on · calendar, counts of what she ticked (sample counts), period start dates'))
# 3 three months
P.append(phone(f'''{TOP}
    <p style="font-size:20px;font-weight:600;line-height:1.28;letter-spacing:-.2px;margin:0 4px 4px">Symptoms recorded on <b>18 days since 26 June</b>. Highest 9 out of 10.</p>
    <p class="c" style="margin:0 4px 10px;color:#48484A">26 June to 24 September 2026</p>
    <div class="seg" style="margin-bottom:10px"><button>4 weeks</button><button class="on">3 months</button><button>1 year</button></div>
    <div class="card" style="padding:12px 14px 10px;margin-bottom:10px">
      <div class="kick k-pain" style="margin-bottom:4px"><svg><use href="#i-bars"/></svg>Month by month<span class="r">18 entries<svg><use href="#i-chev"/></svg></span></div>
      <p class="b" style="font-weight:600;line-height:1.3">July 4 days, August 4, September 10. Highest number each month is underneath.</p>
      <div style="margin-top:6px">{months()}</div>
      <p class="b" style="color:#3A3A3C;margin-top:6px">Days you recorded. Your record began on 26 June.</p>
    </div>
    <div class="card" style="padding:12px 14px 4px;margin-bottom:0">
      <div class="kick k-ink" style="margin-bottom:2px"><svg><use href="#i-pill"/></svg>What you've tried<span class="r"><svg><use href="#i-chev"/></svg></span></div>
      <div class="kvc">{kv([('Birth control pills, 2015 to 2016','did not help'),('Pain relievers, since 2015','help a little'),('Cortisone injection, April 2019','helped a little')])}</div>
    </div>''','3 Evidence at 3 months · counts by month, nothing compared or graded'))
# 4 tap-through list
E7=[('2 Sep',8,'Sharp pain across my lower belly.'),('13 Sep',8,'Sharp pain across my lower belly and down both legs.'),('17 Sep',9,'The pain was sharp and went down my legs. I also felt dizzy and lightheaded.'),('19 Sep',7,'Squeezing pain across my lower belly and I felt very tired.'),('21 Sep',8,'Sharp pain low down that was worse during my period.'),('23 Sep',8,'Strong squeezing pain across my lower belly, sometimes running down my legs.'),('24 Sep',9,'Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired.')]
rows=''.join(f'<button class="ent"><span class="dt">{d}</span><i>{n}</i><span class="w">{w}</span><svg class="chev"><use href="#i-chev"/></svg></button>' for d,n,w in reversed(E7))
P.append(phone(f'''{back('Entries')}
    <h2 class="t2" style="margin:0 4px 2px">7 days at 7 out of 10 or above</h2>
    <p class="b" style="margin:0 4px 10px;color:#3A3A3C">Last 28 days, newest first. Your words, as you wrote them.</p>
    <div class="list" style="margin-bottom:0">{rows}</div>''','4 Tap a number, see the entries behind it · here "7 days at 7 out of 10 or above"'))
# 5 one entry
P.append(phone(f'''{back('Entry')}
    <p class="b" style="margin:0 4px;color:#3A3A3C">Thursday 24 September 2026, 9:41</p>
    <div style="display:flex;align-items:baseline;gap:8px;margin:0 4px 10px"><span class="num" style="font-size:64px;line-height:1.05">9</span><span style="font-size:20px;font-weight:600">out of 10</span><button class="btn quiet" style="width:auto;min-height:44px;padding:0 20px;margin-left:auto;background:#fff">Edit</button></div>
    <div class="card" style="padding:12px 16px"><p class="lab">In your words</p><p style="font-size:19px;line-height:1.35;font-weight:500">"Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired."</p></div>
    <div class="card" style="padding:4px 16px">
      <div class="ekv" style="border:0"><span>Where</span><b>Across my lower belly and down my legs</b></div>
      <div class="ekv"><span>How long</span><b>Since early this morning</b></div>
      <div class="ekv"><span>It stopped me</span><b>"I couldn't move around or stand without help."</b></div>
      <div class="ekv"><span>Period</span><b>Not a period day</b></div>
    </div>
    <p class="b" style="margin:0 4px 8px;color:#3A3A3C">On your report under Pain levels and Where in my body.</p>
    <button class="btn text" style="color:#1C1C1E;min-height:44px">Delete this entry</button>''','5 One entry opened · her words kept exactly; she can edit or delete it'))
# 6 where it hurts
P.append(phone(f'''{back('Where it hurts')}
    <p style="font-size:20px;font-weight:600;line-height:1.28;margin:0 4px 8px">Lower tummy on 10 days. Legs on 4.</p>
    <div class="seg" style="margin-bottom:10px"><button class="on">4 weeks</button><button>3 months</button><button>1 year</button></div>
    <div class="card" style="padding:12px 10px 10px">
      <div style="display:flex;gap:10px;align-items:flex-end;justify-content:center">
        <div style="text-align:center"><div class="fig heat" data-fig="f" data-mode="heat" data-heat="tummy-right:10,tummy-middle:10,tummy-left:10,legs:4" data-fs="13" style="width:84px"></div><p class="c" style="font-weight:700;color:#1C1C1E;margin-top:4px">Front</p></div>
        <div style="text-align:center"><div class="fig heat" data-fig="b" data-mode="heat" data-heat="legs:4" data-fs="13" style="width:84px"></div><p class="c" style="font-weight:700;color:#1C1C1E;margin-top:4px">Back</p></div>
      </div>
      <p class="c" style="text-align:center;margin-top:2px;color:#48484A">The number on a place is the days you chose it.</p>
    </div>
    <div class="list" style="margin-bottom:0">
      <button class="li noicon"><div class="tx"><b>Lower tummy</b></div><span class="cnt">10 days</span><svg class="chev"><use href="#i-chev"/></svg></button>
      <button class="li noicon"><div class="tx"><b>Thighs or legs</b></div><span class="cnt">4 days</span><svg class="chev"><use href="#i-chev"/></svg></button>
    </div>
    <p class="b" style="margin:10px 4px 0;color:#3A3A3C;line-height:1.3">Since 26 June, also 1 day each: lower back, deep inside (vagina), bottom (back passage).</p>''','6 Where it hurts · the shared figure, front and back, with a count on each place'))
# 7 good days too
P.append(phone(f'''{back('Good days too')}
    <p style="font-size:20px;font-weight:600;line-height:1.28;margin:0 4px 10px">18 of the last 28 days have nothing recorded.</p>
    <div class="card" style="padding:14px 14px 10px">
      {strip('rec')}
      <div class="ekv" style="border:0;margin-top:6px"><span>Symptoms recorded</span><b>10 days</b></div>
      <div class="ekv"><span>"Good day" recorded</span><b>0 days</b></div>
      <div class="ekv"><span>Nothing recorded</span><b>18 days</b></div>
    </div>
    <div class="note" style="margin-bottom:12px"><svg width="22" height="22" style="flex:none;margin-top:1px;color:#48484A"><use href="#i-help"/></svg><p class="b" style="line-height:1.35">Nothing recorded is not the same as a good day. Zeeba only knows what you record, and your report says so.</p></div>
    <div class="card" style="padding:14px 16px;margin-bottom:0"><div class="kick k-ink"><svg><use href="#i-sun"/></svg>On a good day</div><p class="b">Tap "Good day, nothing to add" on Today. One tap, and the day counts on your record.</p></div>''','7 Good days too · empty days are shown as empty, never as good days'))
# 8 add to your record
tick='<span class="okt"><svg><use href="#i-tick"/></svg></span>'
def part(t,sub,filled):
    if filled: return f'<button class="li noicon" style="min-height:54px">{tick}<div class="tx"><b>{t}</b><span>{sub}</span></div><svg class="chev"><use href="#i-chev"/></svg></button>'
    return f'<button class="li noicon" style="min-height:60px"><span class="okt no"></span><div class="tx"><b>{t}</b><span>{sub}</span></div><span class="addb">Add</span></button>'
P.append(phone(f'''{back('Add to your record')}
    <div class="card" style="padding:12px 16px">
      <p class="b" style="font-weight:700">5 of 7 parts of your record filled</p>
      <div class="parts" role="img" aria-label="5 of 7 parts filled"><i class="on"></i><i class="on"></i><i class="on"></i><i class="on"></i><i class="on"></i><i></i><i></i></div>
      <p class="b" style="color:#3A3A3C">This counts what is in your record. It says nothing about your health.</p>
    </div>
    <p class="gl" style="font-size:15px">Not filled yet</p>
    <div class="list">{part('Blood tests and hormones','Add a blood test result, if you have one',0)}{part("What I'd like from today",'Add your questions for the doctor',0)}</div>
    <p class="gl" style="font-size:15px">Filled</p>
    <div class="list" style="margin-bottom:0">{part('Pain levels','18 days',1)}{part('Where in my body','18 days',1)}{part('Bleeding and cycle','4 periods',1)}{part('Medicines and treatments','3 tried',1)}{part("What I've been told before",'3 appointments',1)}</div>''','8 Add to your record · what is filled and what is not; each missing part is one tap'))
# 9 questions
Q=["These are the symptoms I have recorded and the dates. What could be causing them?","Could this be endometriosis or PCOS (PMOS)? What would rule them in or out?","What tests are available, and can I have them?","Would a referral to a gynaecologist or a hormone specialist be appropriate?","If the tests come back normal and I still have symptoms, what is the next step?","Can this be written in my notes, including that I asked about it today?","When should I come back if things do not improve?"]
qs=''.join(f'<button class="check q" data-check role="checkbox" aria-checked="false"><i></i><span>{q}</span></button>' for q in Q)
P.append(phone(f'''{back('Reading')}
    <h2 class="t2" style="margin:0 4px 2px">Questions you could ask your GP</h2>
    <p class="b" style="margin:0 4px 8px;color:#3A3A3C;line-height:1.3">The same list for everyone. Tick any you want on your report.</p>
    <div class="card" style="padding:0 14px;margin-bottom:0">{qs}</div>''','9 Questions you could ask your GP · fixed list; she ticks her own, none are ticked for her'))
# 10 reading group
P.append(phone(f'''
    <div class="card" style="margin-top:6px"><div class="kick k-ink"><svg><use href="#i-sun"/></svg>Days with nothing recorded<span class="r"><svg><use href="#i-chev"/></svg></span></div><p class="b"><b>18 of the last 28 days.</b> Zeeba only knows what you record.</p></div>
    <button class="card" style="width:100%;text-align:left;padding:12px 16px">
      <div class="kick k-ink" style="margin-bottom:2px"><svg><use href="#i-doc"/></svg>Add to your record<span class="r">Open<svg><use href="#i-chev"/></svg></span></div>
      <div class="parts" role="img" aria-label="5 of 7 parts filled"><i class="on"></i><i class="on"></i><i class="on"></i><i class="on"></i><i class="on"></i><i></i><i></i></div>
      <p class="b"><b>5 of 7 parts of your record filled</b></p>
    </button>
    <p class="b" style="text-align:center;color:#3A3A3C;margin:18px 0 0">That is everything from your record.</p>
    <div style="height:1.5px;background:#8E8E93;margin:16px 4px 0"></div>
    <h3 class="h" style="margin-top:18px;margin-bottom:4px">Reading</h3>
    <p class="b" style="margin:0 4px 10px;color:#3A3A3C">The same for everyone. It does not use your results.</p>
    <div class="list">
      {li('i-chat','Questions you could ask your GP','A fixed list. You choose.')}
      {li('i-book','What doctors look for','From NHS and NICE guidance.')}
    </div>
    <p class="foot" style="margin-top:12px">Zeeba can't diagnose. If you feel very unwell, contact your GP, NHS 111 or 999.</p>''','10 The end of Evidence · reading sits in its own group, below and apart from her record'))
# 11 Priya sample
P.append(phone(f'''
    <div class="top" style="margin-bottom:6px"><h2 class="large">Evidence</h2><span class="tag" style="background:#1C1C1E;color:#fff;margin-top:12px">SAMPLE · PRIYA, 28</span></div>
    <p style="font-size:19px;font-weight:600;line-height:1.28;margin:0 4px 8px">4 periods recorded since 2 April. 41, 67 and 38 days between starts.</p>
    <div class="card" style="padding:10px 14px 2px;margin-bottom:10px">
      <div class="kick k-bleed" style="margin-bottom:0"><svg><use href="#i-drop"/></svg>Your periods</div>
      <div class="kvc">{kv([('Started 2 April','first recorded'),('Started 13 May','41 days after'),('Started 19 July','67 days after'),('Started 26 August','38 days after')])}</div>
    </div>
    <div class="card" style="padding:10px 14px 6px;margin-bottom:10px">
      <div class="kick k-teal" style="margin-bottom:2px"><svg><use href="#i-bars"/></svg>Tiredness, 0 to 10</div>
      <p class="b" style="font-weight:600;line-height:1.25;margin-bottom:2px">Recorded on 28 of 28 days. Highest 9.</p>
      {tired()}
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
      <div class="card" style="margin:0;padding:10px 12px"><div class="kick k-ink" style="margin-bottom:2px">Skin and hair</div><p class="tl">Spots: July <b>12</b> days, August <b>9</b>, September <b>14</b>.</p><p class="tl">Hair check, 1 Sep: "a little" thinner.</p></div>
      <div class="card" style="margin:0;padding:10px 12px"><div class="kick k-ink" style="margin-bottom:2px">Mood and sleep</div><p class="tl">Low mood: <b>6</b> of 28 days.</p><p class="tl">Slept badly: <b>9</b> nights.</p><p class="tl">Woke still tired: <b>11</b>.</p></div>
    </div>''','11 The same page for a PCOS (PMOS) record · SAMPLE: "Priya" and every number here are invented to show the layout'))
# 12 empty state
P.append(phone(f'''{TOP}
    <p style="font-size:20px;font-weight:600;line-height:1.28;letter-spacing:-.2px;margin:0 4px 4px">One entry so far. This page fills as you record.</p>
    <p class="c" style="margin:0 4px 10px;color:#48484A">Your record began today, Thursday 24 September 2026</p>
    <div class="card" style="padding:12px 14px 10px;margin-bottom:10px">
      <div class="kick k-pain" style="margin-bottom:4px"><svg><use href="#i-bars"/></svg>Pain, day by day<span class="r">1 entry<svg><use href="#i-chev"/></svg></span></div>
      <p class="b" style="font-weight:600;line-height:1.3">Today: 9 out of 10.</p>
      <div style="margin-top:4px">{first_bar()}</div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-bottom:12px">
      <div class="card" style="margin:0;padding:12px"><div class="kick k-ink" style="margin-bottom:4px"><svg><use href="#i-doc"/></svg>Your record</div><div><span class="num" style="font-size:30px">1</span><span style="font-size:17px;font-weight:600"> day</span></div><p class="tl">This number only goes up.</p></div>
      <div class="card" style="margin:0;padding:12px"><div class="kick k-pain" style="margin-bottom:4px"><svg><use href="#i-body"/></svg>Where it hurts</div><p class="tl" style="margin-top:6px">Not added yet. It is optional.</p></div>
    </div>
    <div style="display:flex;align-items:center;gap:2px;margin-left:-8px"><img src="../assets/wren-calm.svg" alt="Wren" style="width:72px;height:72px"><p class="b" style="font-weight:600">Charts appear here as days are added. There is no rush.</p></div>''','12 Day one · one entry, one bar, no targets and no pressure'))

EXTRA='''
body{min-width:2564px}
.row + .row{margin-top:26px}
.calc .d{height:46px;font-size:13px}
.calc .d i{width:27px;height:27px;margin-top:1px;font-size:14px}
.calc .d{position:relative}.calc .d svg{position:absolute;right:3px;bottom:2px;margin:0}
.rank div{display:grid;grid-template-columns:172px 1fr 22px;align-items:center;gap:8px;min-height:27px;font-size:17px}
.rank u{display:block;height:14px;border-radius:7px;background:#EFEFF4;text-decoration:none}
.rank i{display:block;height:14px;border-radius:7px;background:#3F3CA8}
.rank b{text-align:right;font:700 17px var(--round)}
.kvc .kv{padding:5px 0;font-size:17px}
.kvc .kv span:first-child{color:#1C1C1E}
.kvc .kv span:last-child{white-space:nowrap}
.ent{display:flex;align-items:center;gap:10px;width:100%;min-height:74px;padding:8px 12px 8px 14px;text-align:left;position:relative}
.ent + .ent::before{content:"";position:absolute;top:0;left:14px;right:0;height:1px;background:var(--line)}
.ent .dt{width:50px;flex:none;font-size:15px;font-weight:600;line-height:1.2}
.ent i{width:36px;height:36px;border-radius:50%;background:#3F3CA8;color:#fff;display:grid;place-items:center;font:800 17px var(--round);flex:none}
.ent .w{flex:1;font-size:17px;line-height:1.25;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.ekv{display:flex;gap:12px;padding:11px 0;border-top:1px solid var(--line);font-size:17px;line-height:1.3;align-items:baseline}
.ekv span{width:112px;flex:none;color:#3A3A3C}
.ekv b{flex:1;font-weight:600}
.cnt{font:700 17px var(--round);white-space:nowrap}
.okt{width:26px;height:26px;border-radius:50%;background:#1C1C1E;color:#fff;display:grid;place-items:center;flex:none}
.okt svg{width:16px;height:16px}
.okt.no{background:#fff;border:1.5px dashed #636366}
.addb{min-height:36px;padding:0 16px;border-radius:18px;background:var(--accent);color:#fff;font-size:16px;font-weight:600;display:inline-flex;align-items:center}
.check.q{min-height:64px;align-items:center;font-size:17px;line-height:1.28;padding:8px 0;border-top:1px solid var(--line)}
.check.q:first-child{border-top:0}
.tl{font-size:17px;line-height:1.25;margin-top:3px}
.li .tx span{font-size:16px}
'''
BAND='''<div class="band">
  <div><h1>13f · Flagship Evidence tab</h1><p class="idea">The whole second tab, where the app "puts everything together": her counts, every number opening the entries behind it, what is still to add, and reading kept apart. Counts only: nothing is graded, compared or coloured as good or bad. Twelve phones, left to right, top row then bottom row.</p></div>
  <div class="src"><b>Modelled on:</b> Apple Health (refs/apple-health/02.jpg and sheet-1.jpg: one sentence stating the finding above each chart, two-up tiles, bars with direct labels, segmented range switch, grouped rows that open a detail) · Visible (refs/visible/sheet-1.jpg: plain bar columns with the value on top; tinted single-colour bars, no red and green) · Bearable (refs/bearable/sheet-1.jpg: ranked horizontal bars with the count at the right, one row per thing she noted; its percentages and "impact" claims are deliberately not taken) · ENdi (refs/endi/sheet-1.jpg: "3 of 25 days" counts beside location bars, range chips, big-number tiles) · Guava (refs/guava/04-large.jpg: questions for the visit listed first, day strips) · 13-zeeba-flagship.html by designer E (head, icons, figure and script copied; phone 1 is E's Evidence screen unchanged). Sample record "Sam", spec section 9; phone 2's ticked counts are sample counts (the seed has no chip data). Phone 11 is an invented layout sample. Wording per LEGAL-CHECK.md section A.</div>
</div>'''
JS='''<script>document.querySelectorAll('.check.q').forEach(function(b){b.addEventListener('click',function(){b.setAttribute('aria-checked',b.classList.contains('on'))})});</script>'''
html=head+extra_syms+f'<style>{EXTRA}</style>\n'+BAND+'\n<div class="row">\n'+''.join(P[:6])+'</div>\n<div class="row">\n'+''.join(P[6:])+'</div>\n'+script+'\n'+JS+'\n</body></html>'
open(os.path.join(M,'13f-flagship-evidence.html'),'w').write(html)
print(len(html), 'i-chat' in head, 'i-book' in head)
