import re,subprocess,os,sys
E=open('../13-zeeba-flagship.html').read()
st=re.findall(r'<style>(.*?)</style>',E,re.S)
i=E.find('<symbol');j=E.rfind('<svg',0,i);k=E.find('</svg>',E.rfind('</symbol>'))+6
SYMS=E[j:k]
def ic(n,extra=''):return f'<svg {extra}><use href="#i-{n}"/></svg>'
CHEV='<svg class="chev"><use href="#i-chev"/></svg>'
PLUSA='<svg class="chev" style="color:var(--accent);width:22px;height:22px"><use href="#i-plus"/></svg>'
def nav(label,n=0,tot=0,help=True):
    pr=''.join('<i class="on"></i>' if x<n else '<i></i>' for x in range(tot))
    mid=f'<div style="flex:1;margin:0 12px"><p class="c" style="text-align:center;font-weight:600;margin-bottom:5px;color:#48484A;font-size:15px">{label}</p>'+(f'<div class="prog" style="margin:0" role="img" aria-label="{label}">{pr}</div>' if tot else '')+'</div>'
    return f'<div class="nav"><button class="circ" aria-label="Back">{ic("back")}</button>{mid}<button class="circ" aria-label="Need help now?">{ic("help")}</button></div>'
def why(t):return f'<div class="note" style="margin-top:10px"><svg width="22" height="22" style="flex:none;margin-top:1px;color:#48484A"><use href="#i-help"/></svg><p class="b" style="line-height:1.35"><b>Why we ask.</b> {t}</p></div>'
def dock(nxt='Next',skip='Skip'):return f'<div class="dock"><div class="dock2"><button class="btn quiet">{skip}</button><button class="btn" data-next>{nxt}</button></div></div>'
def radios(items):
    return '<div class="list">'+''.join(f'<button class="li noicon{" on" if on else ""}" data-choice style="min-height:56px"><div class="tx"><b>{a}</b>{f"<span>{b}</span>" if b else ""}</div><span class="radio"></span></button>' for a,b,on in items)+'</div>'
def chips(items,multi=True):
    return '<div class="chips">'+''.join(f'<button class="chip{" on" if on else ""}" data-{"check" if multi else "choice"}>{a}</button>' for a,on in items)+'</div>'
def upnext(items,title='Up next'):
    return f'<p class="lab" style="margin:16px 4px 6px;font-size:15px">{title}</p><div class="list">'+''.join(f'<button class="li noicon"><div class="tx"><b>{a}</b><span>{b}</span></div>{CHEV}</button>' for a,b in items)+'</div>'
def q(t,sub=''):return f'<h2 class="t1" style="margin:10px 4px 6px">{t}</h2>'+(f'<p class="b" style="margin:0 4px 12px;color:#3A3A3C">{sub}</p>' if sub else '')
def phone(body,cap,tab=None,extra=''):
    return f'<div class="unit"><div class="phone"><div class="screen"{f" data-tab={chr(34)}{tab}{chr(34)}" if tab else ""}>{body}</div></div><div class="cap">{cap}</div></div>'
def scroll(inner,pb=120):return f'<div class="scroll" style="padding-bottom:{pb}px">{inner}</div>'
top='''<div class="top" style="margin-bottom:8px"><div><h2 class="large">Today</h2><p class="b" style="margin-top:2px;color:#3A3A3C">Thursday 24 September</p></div><div class="acts"><button class="circ" aria-label="Need help now?">'''+ic('help')+'''</button><button class="avatar" aria-label="Profile">S</button></div></div>'''
def drop(level,idn):
    return f'<svg viewBox="0 0 24 28" width="34" height="40" aria-hidden="true"><defs><linearGradient id="{idn}" x1="0" y1="1" x2="0" y2="0"><stop offset="{level}" stop-color="#E0492F"/><stop offset="{level}" stop-color="#fff"/></linearGradient></defs><path d="M12 2.5c5 6.500 8 10.500 8 15a8 8 0 0 1-16 0c0-4.500 3-8.500 8-15z" fill="url(#{idn})" stroke="#B5341D" stroke-width="1.6" stroke-linejoin="round"/></svg>'
P=[]
# 1 Today answered
P.append(phone('<div class="wash"></div>'+scroll('<div class="fs">'+top+'''
 <div style="display:flex;gap:4px;align-items:center;margin:0 0 6px -8px"><img src="../assets/wren-calm.svg" alt="Wren" style="width:56px;height:56px"><p class="b" style="font-weight:600">Morning, Sam. Ready when you are.</p></div>
 <div class="card" style="padding:14px 12px 12px"><h3 class="t2" style="padding:0 4px">How's your body today?</h3><p class="b" style="margin-top:3px;padding:0 4px;color:#3A3A3C">Think about the worst your pain got in the last 24 hours.</p>
  <div class="arc" data-arc data-value="9"></div><div class="anch"><span>0 = no pain</span><span>10 = worst pain you can imagine</span></div>
  <button class="btn" data-save>Save</button>
  <button class="btn quiet" style="min-height:48px;margin-top:8px">'''+ic('sun')+'''Good day, nothing to add</button></div>
 '''+why("The worst point of the day is easier to remember than an average.")+'</div>'),'1 Today · the arc answered: 9 out of 10, then Save','today'))
# 2 hub
hub=[('Where did it hurt?','Lower tummy, middle',1),('Any bleeding today?','None · spotting · light · medium · heavy',0),('What was it like?','Cramping · sharp or stabbing · dull ache · bloated',0),('Did it stop you doing anything?','Work or school · sleep · moving about · seeing people',0),('Did you take anything for it?','Your usual medicines, and if they helped',0),('Anything else?','Say it in your own words',0),('Your 5 questions','Pee, poo, sex, tiredness, feeling sick',0)]
rows=''.join(f'<button class="li noicon" style="min-height:60px"><div class="tx"><b>{a}</b><span>{b}</span></div>'+(f'<span class="done">{ic("tick")}<span class="vh">Done</span></span>' if d else CHEV)+'</button>' for a,b,d in hub)
P.append(phone(scroll(nav('Today, 24 September')+'''
 <div class="card" style="padding:12px 16px;margin-top:6px"><div style="display:flex;align-items:center;gap:8px;color:#1B6B34;font-size:17px;font-weight:700"><svg width="22" height="22"><use href="#i-tick"/></svg>Saved<span style="color:#1C1C1E;font-weight:600;margin-left:4px">9 out of 10 · today, 9:41</span><button class="link" style="margin-left:auto;margin-right:-6px">Edit</button></div></div>
 '''+q('A little more, if you like','All optional. Each takes a tap or two.')+f'<div class="list">{rows}</div>',pb=110)+'<div class="dock"><button class="btn quiet" style="background:#fff;box-shadow:0 0 0 1.5px #C7C7CC inset">That\'s enough for today</button></div>','2 "A little more, if you like" · 1 done, 6 to choose from, or stop here'))
# 3 bleeding
lv=[('None','0'),('Spotting','.18'),('Light','.4'),('Medium','.68'),('Heavy','1')]
toks='<div class="toks">'+''.join(f'<button class="tok{" on" if a=="Heavy" else ""}" data-choice>{drop(l,"d"+str(n))}<span>{a}</span></button>' for n,(a,l) in enumerate(lv))+'</div>'
signs=['I changed my pad or tampon every 1 to 2 hours','I used 2 products together','Clots bigger than a 10p coin','I bled through to my clothes or bedding','None of these']
P.append(phone(scroll(nav('Optional · 2 of 7',2,7)+q('Any bleeding today?')+toks+'<p class="b" style="margin:8px 4px 0;color:#3A3A3C"><b>Why we ask.</b> So your report can show if pain follows your period.</p>'
 +'<div class="card" style="margin-top:14px;padding:14px 16px 6px"><h3 class="say" style="margin-bottom:4px">Did any of these happen?</h3>'+''.join(f'<button class="check{" on" if n==0 else ""}" data-check style="font-size:17px;min-height:48px"><i></i>{s}</button>' for n,s in enumerate(signs))+'</div><p class="b" style="margin:0 4px;color:#3A3A3C">Doctors often ask about these.</p>')+dock(),'3 Bleeding today? · five one-tap drops; the NHS signs appear only after Heavy'))
# 4 like + stop
P.append(phone(scroll(nav('Optional · 3 of 7',3,7)+q('What was it like?')+chips([('Cramping',0),('Sharp or stabbing',1),('Dull ache',0),('Bloated',0),('Something else, in my own words',0),('Nothing in particular',0)])
 +'<p class="b" style="margin:10px 4px 0;color:#3A3A3C"><b>Why we ask.</b> Your own words help the doctor understand it.</p>'
 +'<h2 class="t1" style="margin:22px 4px 10px">Did it stop you doing anything?</h2>'+chips([('Work or school',0),('Sleep',0),('Moving about',0),('Seeing people',0),('Housework or caring',0),('Nothing',0)])
 +'<p class="b" style="margin:10px 4px 0;color:#3A3A3C"><b>Why we ask.</b> Doctors often ask how symptoms affect daily life.</p>')+dock(),'4 What was it like? and Did it stop you doing anything? · two short ones share a screen'))
# 5 medicine
P.append(phone(scroll(nav('Optional · 5 of 7',5,7)+q('Did you take anything for it?','Tap your usual medicines.')
 +'<div class="list"><button class="li noicon on" data-check style="min-height:60px"><div class="tx"><b>Pain relievers</b><span>On your list since 2015</span></div><span class="radio"></span></button><button class="li noicon" style="min-height:56px"><div class="tx"><b style="color:var(--accent)">Add a medicine</b></div>'+PLUSA+'</button><button class="li noicon" data-check style="min-height:56px"><div class="tx"><b>Nothing today</b></div><span class="radio"></span></button></div>'
 +'<h3 class="say" style="margin:18px 4px 8px">Pain relievers: did it help?</h3>'+radios([("Didn't help",'',0),('Helped a little','',1),('Helped a lot','',0)])
 +'<p class="b" style="margin:6px 4px 0;color:#3A3A3C"><b>Why we ask.</b> Doctors need to know what you tried and if it worked.</p>')+dock(),'5 Medicine today, and did it help? · her own list, her own words'))
# 6 anything else
P.append(phone(scroll(nav('Optional · 6 of 7',6,7)+q('Anything else?','Say it in your own words.')
 +'<div class="card" style="min-height:230px;padding:16px;display:flex;flex-direction:column"><p class="b" style="font-size:19px;line-height:1.4">Very sharp pain across my lower belly. I feel dizzy, lightheaded and very tired.<span class="caret"></span></p><div style="margin-top:auto;display:flex;align-items:center;gap:10px;padding-top:14px"><button class="btn quiet" style="width:auto;padding:0 18px;min-height:48px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0 0 12 0M12 17v4"/></svg>Speak</button><span class="s" style="margin-left:auto">Kept exactly as you wrote it</span></div></div>'
 +chips([('Nothing in particular',0)])
 +why("You know your body. Some things don't fit a tick box."))+dock('Save'),'6 Anything else, in your own words · type or speak (her note for 24 September)'))
# 7 endo set
def qc(t,opts,w,on=None):return f'<div class="card" style="padding:14px 14px 12px"><h3 class="say" style="margin-bottom:10px">{t}</h3>'+chips([(o,o==on) for o in opts],multi=False)+f'<p class="b" style="margin-top:10px;color:#3A3A3C"><b>Why we ask.</b> {w}</p></div>'
P.append(phone(scroll(nav('Your questions · 1 and 2 of 5',2,5)
 +qc('Did it hurt to pee today?',['No','A little','A lot','I saw blood in my pee'],'Doctors often ask about this.')
 +qc('Did it hurt to poo today?',['No','A little','A lot','I saw blood'],'Doctors often ask about this.')
 +upnext([('Any pain during or after sex?',"Doesn't apply today · No · Yes, during · Yes, after. You can turn this question off."),('How tired were you today?','0 to 10. 0 = not tired · 10 = worn out'),('Did you feel sick today?','No · A little · A lot')]),pb=120)+dock(),'7 Endometriosis set · one tap each; the same five for everyone who chose it'))
# 8 PCOS set
dig=''.join(f'<button data-choice><span>{n}</span></button>' for n in range(11))
P.append(phone(scroll(nav('Your questions · 1 and 2 of 4',2,4)
 +'<p class="b" style="margin:4px 4px 10px;line-height:1.3;font-weight:600">Because you told us PCOS, these come first. It does not change what Zeeba tells you.</p>'
 +qc("How's your skin today?",['Clear','A few spots','Lots of spots','Oily'],'Doctors often ask about this.')
 +f'<div class="card" style="padding:14px 10px 12px"><h3 class="say" style="margin:0 4px 6px">How tired were you today?</h3><div class="digits dg">{dig}</div><div class="anchors" style="margin:4px 6px 8px;font-size:15px"><span>0 = not tired</span><span>10 = worn out</span></div><p class="b" style="margin:0 4px;color:#3A3A3C"><b>Why we ask.</b> Doctors often ask about tiredness.</p></div>'
 +upnext([('How was your mood today?','Then: How did you sleep last night?')]),pb=120)+dock(),'8 PCOS (PMOS) set · tiredness runs 0 not tired to 10 worn out, the same direction as pain'))
# 9 weekly
ph='<div class="li noicon" style="min-height:52px"><div class="tx"><b style="color:#48484A;font-weight:400">Questions 1 to 4</b><span>PHQ-4 official wording goes here</span></div></div>'
P.append(phone(scroll(nav('Once a week · about 2 minutes',1,3)+q('This week, how did you sleep?')+radios([('Well most nights','',0),('Up and down','',0),('Badly most nights','',0),('Nothing in particular','',0)])
 +'<p class="b" style="margin:4px 4px 0;color:#3A3A3C"><b>Why we ask.</b> Doctors often ask about sleep.</p>'
 +'<p class="lab" style="margin:8px 4px 4px;font-size:15px">Up next</p><div class="list"><div class="li noicon" style="min-height:56px"><div class="tx"><b>Mood check: 4 short questions</b><span>PHQ-4 official wording goes here. Your answers are kept as you gave them. Zeeba does not add them up.</span></div></div>'
 +'<button class="li noicon"><div class="tx"><b>This week, how many days did your symptoms stop you working or studying?</b></div>'+CHEV+'</button></div>'
 +'<div class="list"><button class="li noicon" style="min-height:56px"><div class="tx"><b>Need to talk to someone now?</b><span>Help now: Samaritans, Shout, NHS 111</span></div>'+CHEV+'</button></div>',pb=120)+dock(),'9 Weekly two-minute check · sleep, mood (official PHQ-4 wording to be pasted in), work or study'))
# 10 quarterly
def hrow(l):return '<div class="hrow"><span>'+l+'</span><div class="seg">'+''.join('<button data-choice>'+o+'</button>' for o in ['None','A little','Some','A lot'])+'</div></div>'
P.append(phone(scroll(nav('Every 3 months · only if you want to',1,5)+q('Do you have dark, thick hair in any of these places?')
 +'<div class="card" style="padding:12px 12px 8px"><p class="lab" style="font-size:15px;margin:0 2px 2px">Face</p>'+hrow('Chin')+hrow('Upper lip')+'<p class="lab" style="font-size:15px;margin:8px 2px 2px">Body</p>'+hrow('Tummy')+hrow('Chest')+'</div>'
 +'<p class="b" style="margin:0 4px;color:#3A3A3C"><b>Why we ask.</b> Your own view counts. The 2023 PCOS guideline says so.</p>'
 +'<p class="lab" style="margin:10px 4px 4px;font-size:15px">Up next</p><div class="list">'+''.join('<button class="li noicon" style="min-height:46px"><div class="tx"><b>'+t+'</b></div>'+CHEV+'</button>' for t in ['Do you remove hair from your face or body?','Darker, thicker patches of skin?','Has any of this changed quickly?'])+'</div>'
 +'<p class="b" style="margin:0 4px;font-size:15px;color:#3A3A3C">Shown to everyone: tell your GP if hair growth changes quickly.</p>',pb=110)+dock(),'10 Every 3 months, PCOS (PMOS): hair and skin self-check · named areas, her own answers, never added into a score'))
# 11 good day
P.append(phone('<div class="wash"></div>'+scroll('<div class="fs">'+top+'''
 <div class="card" style="padding:14px 16px"><div style="display:flex;align-items:center;gap:8px;color:#1B6B34;font-size:17px;font-weight:700"><svg width="22" height="22"><use href="#i-tick"/></svg>Saved</div>
  <div style="display:flex;align-items:center;gap:8px;margin-top:2px"><span style="font-size:17px;font-weight:600">Good day, nothing to add · today, 9:41</span><button class="link" style="margin-left:auto;margin-right:-6px">Edit</button></div></div>
 <div class="card" style="padding:14px 16px"><div class="kick k-ink" style="margin-bottom:6px">'''+ic('doc')+'''Added to your report</div>
  <div style="display:flex;align-items:baseline;gap:8px"><span class="num" style="font-size:44px;line-height:1">28</span><span style="font-size:19px;font-weight:700">days on your record</span></div>
  <p class="b" style="margin-top:4px;color:#3A3A3C">This number only goes up. Good days are counted too.</p>
  <div style="display:flex;align-items:center;gap:10px;border-top:1px solid var(--line);min-height:52px;font-size:17px;margin-top:12px"><span class="tag" style="background:#1C1C1E;color:#fff;font-size:13px">New</span><span style="flex:1"><b>Thursday 24 September</b> · good day</span></div></div>
 <div style="display:flex;align-items:center;margin:2px 0 18px"><p class="b" style="flex:1;font-weight:600;padding-left:4px">Thank you for recording today.<br><button class="link" style="padding:0;font-size:16px;color:#48484A;text-decoration:underline;font-weight:400">Need help now?</button></p><img src="../assets/wren-calm.svg" alt="Wren, calm" style="width:96px;height:96px;margin-right:-18px"></div>
 <div class="dock2"><button class="btn quiet" style="width:auto;flex:1">Done for today</button><button class="btn" style="flex:1.3">Add a little more</button></div></div>'''),'11 A good day · saved with the same words and the same calm as a hard day','today'))
# 12 add to record
adds=[('flask','Blood test result','Copy the numbers from your results slip'),('pill','Medicine','What you take, and since when'),('cal','Appointment','Who you saw and what was said, in your words'),('drop','Period dates','The day it started. We don\'t predict anything.'),('pill','Contraception I\'m on','It can change your periods and some blood test results'),('body','Family history','Mum, sister or daughter with endometriosis or PCOS (PMOS)'),('tick','Treatments I\'ve tried','Helped · helped a little · didn\'t help · side effects')]
P.append(phone(scroll(nav('Today, 24 September')+q('Add to your record','Things that don\'t change every day. Add them once, any time.')
 +'<div class="list">'+''.join(f'<button class="li" style="min-height:64px"><span class="ic">{ic(i)}</span><div class="tx"><b>{a}</b><span>{b}</span></div>{PLUSA}</button>' for i,a,b in adds)+'</div>'
 +'<p class="foot">Zeeba can\'t diagnose. Nothing Zeeba shows you changes because of what you add here.</p>',pb=40),'12 Add to your record · the seven slower facts a doctor asks for'))
MY='''
body{min-width:2560px}
.note{display:flex;gap:10px;background:#fff;border-radius:18px;padding:12px 14px}
.done{width:28px;height:28px;border-radius:14px;background:#1B6B34;color:#fff;display:grid;place-items:center;flex:none}.done svg{width:18px;height:18px}
.vh{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0)}
.toks{display:grid;grid-template-columns:repeat(5,1fr);gap:6px}
.tok{background:#fff;border-radius:18px;min-height:104px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;font-size:15px;font-weight:600;border:2px solid transparent}
.tok.on{background:var(--accent-soft);border-color:var(--accent);color:#8E1240}
.chip{font-size:17px}
.card .chip{background:var(--fill)}
.card .chip.on{background:var(--accent-soft)}
.li .tx span{font-size:15px}
.li.on > .radio{border-color:var(--accent);background:var(--accent)}
.caret{display:inline-block;width:2px;height:22px;background:var(--accent);vertical-align:-4px;margin-left:2px}
.dg{display:grid!important;grid-template-columns:repeat(6,1fr);gap:6px;margin:0 4px}
.dg button{height:46px;border-radius:12px;font-size:18px;color:#1C1C1E;background:var(--fill);font-weight:700}
.dg button.on{background:#3F3CA8;color:#fff}
.lab{color:#48484A}
.hrow{display:flex;align-items:center;gap:8px;min-height:50px}.hrow>span{width:74px;font-size:17px;font-weight:600;flex:none}.hrow .seg{flex:1;margin:0}.hrow .seg button{font-size:14px;min-height:44px;padding:0 2px}
.cap{font-size:14px}
.row + .row{margin-top:30px}
.dock .btn{min-height:54px}
'''
html=f'''<!doctype html><html lang="en-GB"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>13d Flagship check-in · Zeeba Health</title>
<style>{st[0]}{st[2]}{MY}</style></head><body>
{SYMS}
<div class="band" style="max-width:2512px"><div><h1>13d · The complete daily check-in</h1><p class="idea">"On the first page I will check on them and ask the right questions." Every question the app asks, in the flagship look (designer E's styles and components, unchanged): one number first, everything after it optional, the same calm on a good day. Question wording, answers and "why we ask" lines are from research/01-clinical.md section 10.2.</p></div>
<div class="src"><b>Modelled on (check-in references opened):</b> Flo (refs/flo/sheet-2.jpg: tap tiles with a tick, grouped under plain headings, one button at the bottom) · Bearable (refs/bearable/sheet-2.jpg: wrap of word chips, a row of level boxes per question, "entries in seconds") · Meiyou (refs/meiyou/03.jpg: one row per question with five drawn drops that fill for flow) · Manage My Pain (refs/manage-my-pain/sheet-1.jpg: the number first, then a short list of optional follow-up questions to open one at a time) · Endolog (refs/endolog/sheet-1.jpg: one question with one large number and Next; "Period: Light flow" as a single row on Today) · Zutool (refs/zutool/sheet-1.jpg: icon-and-two-line rows for the slower features). Patterns only. No photographs on these screens. Nothing the app says changes with her answers.</div></div>
<div class="rowhead">Row 1 <span>· every user, every day: the number, then a little more if she likes</span></div>
<div class="row">{''.join(P[:6])}</div>
<div class="rowhead">Row 2 <span>· the sets she chose, the slower rhythms, a good day, and the facts she adds once</span></div>
<div class="row">{''.join(P[6:])}</div>
<script>
(function(){{var $=function(s,r){{return Array.prototype.slice.call((r||document).querySelectorAll(s))}};
$('.screen').forEach(function(s){{s.insertAdjacentHTML('afterbegin','<div class="status blur" style="color:#1C1C1E"><span>9:41</span><svg viewBox="0 0 49 13" fill="currentColor"><use href="#i-sig"/></svg></div>');
 if(s.dataset.tab){{var t=s.dataset.tab;s.insertAdjacentHTML('beforeend','<div class="fade"></div><div class="tabbar"><button class="'+(t==='today'?'on':'')+'"><svg><use href="#i-sun"/></svg>Today</button><button><svg><use href="#i-bars"/></svg>Evidence</button><button><svg><use href="#i-doc"/></svg>Doctor</button></div>');}}}});
var m=/[?&]only=(\\d+)/.exec(location.search);
if(m){{document.body.classList.add('only');$('.rowhead').forEach(function(e){{e.style.display='none'}});$('.unit').forEach(function(u,i){{if(i+1!==+m[1])u.style.display='none'}});$('.row').forEach(function(r){{r.style.margin='0'}});}}
$('[data-arc]').forEach(function(a){{var cx=167,cy=162,R=140,h='';
 for(var i=0;i<=10;i++){{var t=Math.PI*(190-i*20)/180;h+='<button data-pain="'+i+'" aria-label="'+i+' out of 10" style="left:'+(cx+R*Math.cos(t)).toFixed(1)+'px;top:'+(cy-R*Math.sin(t)).toFixed(1)+'px">'+i+'</button>';}}
 h+='<div class="hero"><span class="ask">Tap your number</span><span class="n"></span><span class="o">out of 10</span></div>';a.innerHTML=h;
 function set(v){{a.classList.add('set');$('button',a).forEach(function(b){{b.classList.toggle('on',+b.dataset.pain===v)}});a.querySelector('.n').textContent=v;}}
 $('button',a).forEach(function(b){{b.addEventListener('click',function(){{set(+b.dataset.pain)}})}});if(a.dataset.value)set(+a.dataset.value);}});
$('[data-save]').forEach(function(b){{b.addEventListener('click',function(){{b.textContent='Saved';b.style.background='#1B6B34';}})}});
$('[data-choice]').forEach(function(b){{b.addEventListener('click',function(){{$('[data-choice]',b.parentNode).forEach(function(o){{o.classList.remove('on')}});b.classList.add('on')}})}});
$('[data-check]').forEach(function(b){{b.addEventListener('click',function(){{b.classList.toggle('on')}})}});
}})();
</script></body></html>'''
open('../13d-flagship-check-in.html','w').write(html)
print(len(html), 'i-sig' in SYMS)
