import re
def rd(f):return open('../'+f).read()
F,C,D=rd('13-zeeba-flagship.html'),rd('13c-flagship-first-run.html'),rd('13d-flagship-check-in.html')
E,V=rd('13e-flagship-doctor-report.html'),rd('13f-flagship-evidence.html')
def styles(s):return re.findall(r'<style>(.*?)</style>',s,re.S)
def units(s):return s.split('<div class="unit"')
def screen(s,i,name,cls):
    x=units(s)[i];a=x.index('<div class="screen');b=x.index('<div class="cap"')
    seg=x[a:b].rstrip();assert seg.endswith('</div>');seg=seg[:-6]
    assert seg.startswith('<div class="screen')
    return seg.replace('<div class="screen',f'<div data-name="{name}" class="screen {cls}',1)
def prefix(css,p):
    css=re.sub(r'/\*.*?\*/','',css,flags=re.S);out=[];i=0;n=len(css)
    while i<n:
        j=css.find('{',i)
        if j<0:break
        sel=css[i:j].strip();d=1;k=j+1
        while k<n and d:
            d+=css[k]=='{';d-=css[k]=='}';k+=1
        body=css[j:k]
        if sel.startswith('@'):out.append(sel+body)
        else:out.append(','.join(p+' '+q.strip() for q in sel.split(','))+body)
        i=k
    return '\n'.join(out)
fs,cs,ds=styles(F),styles(C),styles(D)
es,vs=styles(E),styles(V)
esc=re.findall(r'<script>(.*?)</script>',E,re.S)[-1]
ORDJS=esc[esc.index('var ORD='):esc.index("ord('gp');")]
myd=ds[0][ds[0].index('body{min-width:2560px}'):]
i=F.find('<symbol');j=F.rfind('<svg',0,i);k=F.find('</svg>',F.rfind('</symbol>'))+6
SYMS=F[j:k]
TPL=''.join(re.findall(r'<template.*?</template>',F,re.S))
figcss=[x for x in fs if '.fig-zone' in x and len(x)<4000]
S=[screen(C,1,'welcome','s-c'),screen(C,2,'intro1','s-c'),screen(C,3,'intro2','s-c'),screen(C,4,'intro3','s-c'),screen(C,5,'signup','s-c'),screen(C,6,'consent','s-c'),screen(C,7,'name','s-c'),screen(C,8,'brings','s-c'),screen(C,9,'told','s-c'),screen(C,10,'bothers','s-c'),screen(C,11,'howlong','s-c'),
 screen(F,3,'today','s-f'),screen(F,9,'saved','s-f'),screen(F,10,'badday','s-f'),screen(D,2,'hub','s-d'),screen(F,4,'where','s-f'),screen(D,3,'bleeding','s-d'),screen(F,5,'evidence','s-f'),screen(F,6,'doctor','s-f'),screen(F,13,'help','s-f'),
 screen(D,4,'like','s-d'),screen(D,5,'medicine','s-d'),screen(D,6,'anything','s-d'),screen(D,7,'endoset','s-d'),screen(D,8,'pcosset','s-d'),screen(D,11,'goodsaved','s-d'),
 screen(V,4,'days7','s-v'),screen(V,5,'entry','s-v'),screen(V,6,'wheredetail','s-v'),screen(V,8,'addrecord','s-v'),screen(V,9,'questions','s-v'),
 screen(F,14,'reading','s-f'),screen(F,7,'blood','s-f'),screen(E,2,'sections','s-e'),screen(E,3,'wishes','s-e'),screen(E,5,'share','s-e')]
fscript=re.findall(r'<script>(.*?)</script>',F,re.S)[-1]
def sub1(a,b):
    global fscript
    assert a in fscript,a[:60]
    fscript=fscript.replace(a,b,1)
sub1("var pain={","var pain=window.__pain={")
sub1("drawEv('4w');","drawEv('4w');window.__drawEv=drawEv;")
sub1("(function(){var c=document.querySelector('[data-ev-cal]');","window.__cal=function(){var c=document.querySelector('[data-ev-cal]');")
sub1("c.innerHTML=h;})();","c.innerHTML=h;};window.__cal();")
sub1("(function(){var g=document.querySelector('[data-mg]');","window.__mg=function(){var g=document.querySelector('[data-mg]');")
sub1("w.scrollLeft=w.scrollWidth;})();","w.scrollLeft=w.scrollWidth;};window.__mg();")
PCSS='''
html,body{height:100%;margin:0;background:#DDDDE3}
body{padding:0!important;min-width:0!important;display:flex;align-items:center;justify-content:center;overflow:hidden}
#app{position:relative;width:100%;max-width:430px;height:100%;overflow:hidden;background:#F2F2F7}
#app .screen{position:absolute;inset:0;width:auto;height:auto;border-radius:0;visibility:hidden;pointer-events:none;z-index:0}
#app .screen.cur{visibility:visible;pointer-events:auto;z-index:1}
@media (min-width:500px){body{align-items:flex-start}#app{flex:none;width:390px;max-width:none;height:844px;margin-top:24px;border-radius:48px;box-shadow:0 0 0 8px #1C1C1E,0 30px 60px rgba(0,0,0,.25);transform:scale(var(--fit,1));transform-origin:top center}}
@media (max-width:499px){#app .screen[data-name="welcome"]{overflow-y:auto}#app .screen[data-name="welcome"]>div:last-of-type{bottom:auto!important;padding-bottom:calc(20px + env(safe-area-inset-bottom,0px))!important}}
@media (max-width:499px) and (max-height:720px){#app .screen[data-name="welcome"] h2{font-size:34px!important;margin-top:6px!important}#app .screen[data-name="welcome"] h2+p{font-size:17px!important;margin-top:8px!important}
 #app .screen[data-name="goodsaved"] img[src*="wren"]{width:48px!important;height:48px!important;margin-right:0!important}#app .screen[data-name="goodsaved"] .card{margin-bottom:8px;padding-top:10px!important;padding-bottom:10px!important}#app .screen[data-name="goodsaved"] .top{margin-bottom:4px!important}
 #app .screen[data-name="goodsaved"] img[src*="wren"]{margin-top:-6px;margin-bottom:-6px}
 #app .screen[data-name="today"] .arc{transform:scale(.88);margin:-8px auto -16px}#app .screen[data-name="today"] img[src*="wren"]{width:40px!important;height:40px!important}#app .screen[data-name="today"] .top{margin-bottom:2px!important}#app .screen[data-name="today"] .anch{margin:2px 2px 6px}#app .screen[data-name="today"] .card{padding-top:10px!important}
 #app .screen[data-name="saved"] [data-rec28]{display:none}#app .screen[data-name="saved"] .fs,#app .screen[data-name="goodsaved"] .fs,#app .screen[data-name="today"] .fs{min-height:0}}
@media (max-width:499px){#app .screen[data-name="where"] .scroll{padding-bottom:calc(140px + env(safe-area-inset-bottom,0px))!important}#app .status{display:none}#app .tabbar{bottom:calc(14px + env(safe-area-inset-bottom,0px))}#app .dock{padding-bottom:calc(18px + env(safe-area-inset-bottom,0px))}#app .ptoast{bottom:calc(96px + env(safe-area-inset-bottom,0px))}#app .sheet{padding-bottom:calc(22px + env(safe-area-inset-bottom,0px))}}
#app .s-f .fig,#app .s-d .fig,#app .s-c .fig{--fig-line:#3A3A3C;--fig-skin:#F6F1EC;--zone:#E3E2F3;--zone-on:#3F3CA8;--zone-text:#1C1C1E;display:block;gap:0}
#app .link{min-width:44px;flex:none;justify-content:center}
#app .legend i{font-size:12px}
.ptoast{position:absolute;left:16px;right:16px;bottom:104px;z-index:30;background:#1C1C1E;color:#fff;border-radius:16px;padding:14px 16px;font-size:16px;line-height:1.3;display:none;align-items:center;gap:12px;box-shadow:0 8px 24px rgba(0,0,0,.3)}
.ptoast.on{display:flex}.ptoast button{margin-left:auto;color:#fff;font-weight:700;min-height:44px;padding:0 8px;text-decoration:underline}
.pnote{font-size:14px;color:#48484A;text-align:center;margin:14px 8px 0;line-height:1.35}
#app button{transition:transform .1s ease-out}
#app button:active{transform:scale(.97)}
#app .arc button:active{transform:none}
@keyframes p-in{from{opacity:0;transform:translateX(16px)}to{opacity:1;transform:none}}
@keyframes p-back{from{opacity:0;transform:translateX(-16px)}to{opacity:1;transform:none}}
@keyframes p-fade{from{opacity:0}to{opacity:1}}
@keyframes p-rise{from{transform:translateY(100%)}to{transform:none}}
@keyframes p-pop{from{transform:scale(1.18)}to{transform:none}}
@keyframes p-draw{from{stroke-dashoffset:30}to{stroke-dashoffset:0}}
@keyframes p-tick{from{transform:translateY(8px);opacity:0}to{transform:none;opacity:1}}
#app.live .screen.cur{animation:p-in .22s ease-out}
#app.live.goback .screen.cur{animation:p-back .22s ease-out}
#app.live .screen.cur.tabs{animation:p-fade .18s ease-out}
#app.live .screen.cur .sheet{animation:p-rise .26s cubic-bezier(.2,.8,.2,1)}
#app.live .screen.cur .dim{animation:p-fade .2s ease-out}
#app.live .arc button.on{animation:p-pop .2s ease-out}
#app.live .screen.cur .tickdraw{stroke-dasharray:30;animation:p-draw .28s ease-out .1s both}
#app.live .ticknum{display:inline-block;animation:p-tick .24s ease-out}
#app.live .ptoast.on{animation:p-rise .22s ease-out}
.psheet{position:absolute;inset:0;z-index:40}.psheet[hidden]{display:none}
#app.live .psheet .sheet{animation:p-rise .26s cubic-bezier(.2,.8,.2,1)}#app.live .psheet .dim{animation:p-fade .2s ease-out}
.psample{display:none;align-items:center;gap:10px;background:#1C1C1E;color:#fff;border-radius:16px;padding:6px 14px 6px 6px;margin:6px 0 10px;font-size:16px;font-weight:600}
.psample .circ{flex:none}
#app.sample .psample{display:flex}
#app.sample .screen[data-name="doctor"] .tabbar,#app.sample .screen[data-name="doctor"] .fade,#app.sample .screen[data-name="doctor"] .acts,#app.sample .screen[data-name="doctor"] .pmore{display:none}
#app.lesswren .screen[data-name="today"] img[src*="wren"],#app.lesswren .screen[data-name="saved"] img[src*="wren"],#app.lesswren .screen[data-name="goodsaved"] img[src*="wren"]{display:none}
.hubdone{width:28px;height:28px;border-radius:14px;background:#1B6B34;color:#fff;display:grid;place-items:center;flex:none}.hubdone svg{width:18px;height:18px}
@media (prefers-reduced-motion: reduce){#app *,#app .screen{animation:none!important;transition:none!important}#app button:active{transform:none}}
'''
ROUTER=r'''
(function(){
var $=function(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))};
var app=document.getElementById('app'),toast=document.querySelector('.ptoast'),hist=[],cur=null,state={saved:false,v:9};
var scr=function(n){return app.querySelector('.screen[data-name="'+n+'"]')};
var TABS={today:1,saved:1,goodsaved:1,evidence:1,doctor:1};
function show(n,back){var s=scr(n);if(!s)return;$('.screen',app).forEach(function(x){x.classList.remove('cur','tabs')});
  app.classList.toggle('goback',!!back);s.classList.add('cur');if(TABS[n]&&cur&&TABS[cur])s.classList.add('tabs');
  var sc=s.querySelector('.scroll');if(sc)sc.scrollTop=0;cur=n;toast.classList.remove('on');var sh=app.querySelector('.psheet');if(sh)sh.hidden=true;
  if(n==='doctor'){var w=s.querySelector('[data-mgw]');if(w)w.scrollLeft=w.scrollWidth;}}
function go(n){if(n==='home')n=state.saved==='good'?'goodsaved':state.saved?'saved':'today';if(n===cur)return;if(cur)hist.push(cur);show(n)}
function back(){var p=hist.pop()||'today';show(p,true)}
function say(t){toast.querySelector('span').textContent=t;toast.classList.add('on')}
/* additions to copied screens */
scr('signup').querySelector('.scroll').insertAdjacentHTML('beforeend','<p class="pnote">Prototype: nothing is saved or sent.</p>');
var gd=$('.btn.quiet',scr('today')).filter(function(b){return /Good day/.test(b.textContent)})[0];
if(gd)gd.insertAdjacentHTML('afterend','<button class="btn text" data-bad style="min-height:44px;margin-top:4px">Bad day? Only the number</button>');
var sv=scr('saved'),tk=sv.querySelector('.card svg');if(tk)tk.classList.add('tickdraw');
var num=sv.querySelector('.num');
$('p',sv).forEach(function(e){if(/That is all you need to do/.test(e.textContent))e.innerHTML='Thank you for recording today.<br><button class="link" aria-label="Need help now?" style="padding:0;font-size:16px;color:#48484A;text-decoration:underline;font-weight:400">Need help now?</button>'});
function fixEv(){var p=window.__pain;if(!p||!state.saved||state.saved==='good')return;var ns=0,n7=0,hi=0;for(var i=0;i<28;i++){if(p[i]){ns++;if(p[i]>=7)n7++;if(p[i]>hi)hi=p[i]}}
  var ev=scr('evidence'),rb=ev.querySelector('[data-range] button.on'),r=rb?rb.dataset.r:'4w',say=ev.querySelector('[data-ev-say]'),sent=ev.querySelector('[data-ev-sent]');
  if(r==='4w'){say.innerHTML='Symptoms recorded on <b>'+ns+' of the last 28 days</b>. '+n7+' of those at 7 out of 10 or above.';sent.textContent='3 of your '+ns+' symptom days were also period days.'}
  else{say.innerHTML=say.innerHTML.replace(/\b18 days/,(8+ns)+' days');sent.textContent=sent.textContent.replace(/September 10/,'September '+ns)}
  var tiles=$('.four b',scr('doctor'));if(tiles.length>=2){tiles[0].textContent=ns;tiles[1].textContent=n7}
  $('.lab,p,span',scr('doctor')).forEach(function(e){if(e.children.length===0&&/highest pain \d+/.test(e.textContent))e.textContent=e.textContent.replace(/highest pain \d+/,'highest pain '+hi)});}
$('[data-range] button').forEach(function(b){b.addEventListener('click',fixEv)});
function setSaved(v,animate){state.saved=true;state.v=v;
  if(window.__pain){window.__pain[27]=v;var rb=document.querySelector('[data-range] button.on');try{window.__drawEv(rb?rb.dataset.r:'4w');window.__cal();window.__mg()}catch(e){}}
  fixEv();
  [sv,scr('hub'),scr('where')].forEach(function(root){var w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT),t;while(t=w.nextNode()){if(/\d+ out of 10/.test(t.nodeValue))t.nodeValue=t.nodeValue.replace(/\d+ out of 10/,v+' out of 10')}});
  if(!num)return;num.classList.remove('ticknum');
  if(animate&&!matchMedia('(prefers-reduced-motion: reduce)').matches){num.textContent='28';setTimeout(function(){num.textContent='29';void num.offsetWidth;num.classList.add('ticknum')},420)}else num.textContent='29';}
/* multi-choice from the first-run file */
$('[data-multi]').forEach(function(b){b.addEventListener('click',function(){var g=b.parentNode,max=+g.dataset.max||99,n=$('.on',g).length;
  if(b.classList.contains('on'))b.classList.remove('on');else if(n<max)b.classList.add('on');
  var c=b.closest('.screen').querySelector('[data-count]');if(c)c.textContent=$('.on',g).length+' of '+max+' chosen';})});
var SEQ=['welcome','intro1','intro2','intro3','signup','consent','name','brings','told','bothers','howlong','today'];
var sheet=app.querySelector('.psheet');
function openSheet(title,line){sheet.querySelector('h3').textContent=title;sheet.querySelector('p').textContent=line;sheet.hidden=false}
sheet.addEventListener('click',function(e){if(e.target.closest('button')||e.target.classList.contains('dim'))sheet.hidden=true;e.stopPropagation()});
var INFO={'What we store':'Symptoms, pain levels, where it hurts, periods and bleeding, medicines, blood test results you type in, and appointment notes. Private to your account.',
 'Download my record':'Gives you a copy of everything you have recorded, as a file you keep.',
 'Delete my account and record':'Asks you twice, then removes everything. It cannot be undone.',
 'Make a complaint':'Shows how to complain to us, and to the ICO if you are not happy with our answer.',
 'Privacy policy':'Opens the full policy in plain words.'};
function rowSheet(b){var t=b.querySelector('b'),sp=b.querySelector('.tx span,span');var title=t?t.textContent.trim():b.textContent.replace(/\s+/g,' ').trim();
  openSheet(title,INFO[title]||(sp&&sp!==t?sp.textContent.trim():'')||'This opens in the app.')}
/* additions to copied screens */
var docS=scr('doctor'),a3=docS.querySelector('.acts3');
if(a3)a3.insertAdjacentHTML('afterend','<div class="list pmore" style="margin-top:12px"><button class="li noicon" data-go="sections"><div class="tx"><b>Choose what goes in</b><span>Leave a part out for this appointment</span></div><svg class="chev"><use href="#i-chev"/></svg></button><button class="li noicon" data-go="wishes"><div class="tx"><b>What I\'d like from today</b><span>Your priority and your questions</span></div><svg class="chev"><use href="#i-chev"/></svg></button><button class="li noicon" data-go="blood"><div class="tx"><b>Blood tests and hormones</b><span>Sample rows</span></div><svg class="chev"><use href="#i-chev"/></svg></button></div>');
var dtop=docS.querySelector('.top');if(dtop)dtop.insertAdjacentHTML('beforebegin','<div class="psample"><button class="circ" aria-label="Back" style="color:#1C1C1E"><svg><use href="#i-back"/></svg></button>Sample report. Sam is an example.</div>');
var evS=scr('evidence'),evli=$('.li',evS).filter(function(b){return /Questions to ask/.test(b.textContent)})[0];
if(evli)evli.closest('.list').insertAdjacentHTML('beforebegin','<div class="list"><button class="li noicon" data-go="addrecord"><div class="tx"><b>Add to your record</b><span>5 of 7 parts of your record filled</span></div><svg class="chev"><use href="#i-chev"/></svg></button><button class="li noicon" data-go="days7"><div class="tx"><b>7 days at 7 out of 10 or above</b><span>See the entries behind this number</span></div><svg class="chev"><use href="#i-chev"/></svg></button></div>');
var wd=scr('hub').querySelector('.done');if(wd)wd.outerHTML='<svg class="chev"><use href="#i-chev"/></svg>';
var gs=scr('goodsaved'),gnum=gs.querySelector('.num');if(gnum)gnum.textContent='29';
/*ORDJS*/
if(document.getElementById('ord')){ord('gp');$('[data-seg] button').forEach(function(b){b.addEventListener('click',function(){$('button',b.parentNode).forEach(function(o){o.classList.remove('on')});b.classList.add('on');ord(b.dataset.v)})});}
var HUB={where:/Where did it hurt/,bleeding:/Any bleeding/,like:/What was it like/,medicine:/Did you take anything/,anything:/Anything else/,endoset:/Your 5 questions/,pcosset:/Your 5 questions/};
function tick(k){var row=$('.li',scr('hub')).filter(function(b){return HUB[k].test(b.textContent)})[0];if(!row)return;var c=row.querySelector('.chev');if(c)c.outerHTML='<span class="hubdone"><svg><use href="#i-tick"/></svg></span>'}
function mySet(){var on=scr('brings').querySelector('.li.on');return on&&/PCOS/.test(on.textContent)?'pcosset':'endoset'}
function toHub(k,done){if(done)tick(k);hist=hist.filter(function(h){return h!=='hub'&&!(h in HUB)});show('hub',true)}
app.addEventListener('pointerdown',function(){app.classList.add('live')},{once:true});
toast.querySelector('button').addEventListener('click',function(){toast.classList.remove('on')});
app.addEventListener('click',function(e){
  var b=e.target.closest('button,a,[role="button"]');if(!b||b.disabled||b.closest('.ptoast'))return;
  var s=b.closest('.screen');if(!s)return;var n=s.dataset.name,t=b.textContent.replace(/\s+/g,' ').trim(),al=b.getAttribute('aria-label')||'';
  if(b.closest('.tabbar')){app.classList.remove('sample');var i=$('button',b.closest('.tabbar')).indexOf(b);go(['home','evidence','doctor'][i]);return}
  if(al==='Need help now?'||b.classList.contains('avatar')){go('help');return}
  if(/^Back/.test(al)||al==='Close'){if(n==='badday'){show('today',true);hist.pop();}else if(n in HUB){toHub(n,false)}else{if(n==='doctor')app.classList.remove('sample');back();}return}
  if(b.dataset.go){go(b.dataset.go);return}
  var qi=SEQ.indexOf(n);
  if(qi>-1&&qi<SEQ.length-1){
    if(/I have an account/.test(t)){go('signup');return}
    if(/sample report/i.test(t)){app.classList.add('sample');go('doctor');return}
    if(n==='consent'&&/Not now/.test(t)){go('today');return}
    if(b.classList.contains('btn')&&!b.classList.contains('off')){go(SEQ[qi+1]);return}
    return}
  if(n==='today'){
    if(b.hasAttribute('data-save')){var v=+s.querySelector('.arc .n').textContent;setSaved(v,true);go('saved');return}
    if(b.hasAttribute('data-bad')){go('badday');return}
    if(/Good day/.test(t)){state.saved='good';go('goodsaved');return}
    if(/Your report/.test(t)){go('doctor');return}
    if(b.classList.contains('li')){rowSheet(b);return}}
  if(n==='badday'&&b.hasAttribute('data-save')){var v2=+s.querySelector('.arc .n').textContent;setSaved(v2,true);hist.pop();go('saved');return}
  if(n==='saved'||n==='goodsaved'){if(/Add a little more/.test(t)){go('hub');return}if(/Done for today/.test(t)){say('Done for today.');return}if(/Edit/.test(t)){go('today');return}}
  if(n==='hub'){for(var k in HUB){if(HUB[k].test(t)){go(k==='endoset'||k==='pcosset'?mySet():k);return}}
    if(/enough for today/.test(t)){hist=[];go('home');return}if(/Edit/.test(t)){go('today');return}}
  if(n in HUB&&b.classList.contains('btn')){if(/^(Next|Save)$/.test(t)){toHub(n,true);return}if(/^Skip$/.test(t)){toHub(n,false);return}}
  if(n==='evidence'){if(/Where it hurts/.test(t)){go('wheredetail');return}if(/Stopped you/.test(t)){go('days7');return}if(/Questions to ask/.test(t)){go('questions');return}if(/What doctors look for/.test(t)){go('reading');return}}
  if(n==='days7'&&b.classList.contains('ent')){go('entry');return}
  if(n==='entry'&&/Edit|Delete/.test(t)){say('This is a prototype. Nothing is changed or deleted.');return}
  if(n==='addrecord'){if(/Blood tests/.test(t)){go('blood');return}if(/like from today/.test(t)){go('wishes');return}}
  if(n==='reading'&&/Open my record/.test(t)){go('evidence');return}
  if(n==='blood'){if(/What doctors look for/.test(t)){go('reading');return}if(/Edit|Add a result/.test(t)){say('This is a prototype. Nothing is saved or sent.');return}}
  if(n==='doctor'&&/^(Save PDF|Print|Show|Share)$/.test(t)){go('share');return}
  if(n==='share'&&(/Save PDF/.test(t)||b.classList.contains('li'))){say('This is a prototype. Nothing is saved or sent.');return}
  if(n==='wishes'){if(/Questions to ask/.test(t)){go('questions');return}if(/^Save$/.test(t)){back();say('Kept for this visit to the prototype only.');return}}
  if(n==='help'){if(b.hasAttribute('data-toggle')){app.classList.toggle('lesswren',b.querySelector('.sw').classList.contains('on'));return}
    if(b.classList.contains('telrow')){say('This is a prototype. Nothing is called or opened.');return}}
  if(b.classList.contains('li')&&!b.hasAttribute('data-toggle')&&!b.hasAttribute('data-choice')&&!b.hasAttribute('data-check')){rowSheet(b);return}
});
function fit(){var k=window.innerWidth>=500?Math.min(1,(window.innerHeight-40)/868):1;app.style.setProperty('--fit',k.toFixed(4))}
function pad(){$('.screen',app).forEach(function(s){var d=s.querySelector('.dock'),sc=s.querySelector('.scroll');if(d&&sc)sc.style.paddingBottom=(d.offsetHeight+24)+'px'})}
fit();pad();window.addEventListener('resize',function(){fit();pad()});
var m=/[?&]screen=([a-z0-9]+)/.exec(location.search),first=m&&scr(m[1])?m[1]:'welcome';
if(first==='saved'||first==='hub')setSaved(9,false);
if(/[?&]sample=1/.test(location.search))app.classList.add('sample');
if(/[?&]lesswren=1/.test(location.search))app.classList.add('lesswren');
var sv7=/[?&]saved=(\d+)/.exec(location.search);if(sv7)setSaved(+sv7[1],false);
if(first==='badday'){/* shown as is */}
show(first);
/* self-test: ?play=1 clicks through the main path and writes the screens visited into the page title */
if(/[?&]play=1/.test(location.search)){var log=[cur];try{
  var tap=function(sel,txt){var s=app.querySelector('.screen.cur');var c=$(sel,s).filter(function(b){return !txt||txt.test(b.textContent)})[0];if(c)c.dispatchEvent(new MouseEvent('click',{bubbles:true}));else log.push('MISSING '+sel+' '+txt);log.push(cur)};
  var ok=function(k,v){log.push(k+':'+!!v)};
  tap('button',/sample report/);ok('sample',app.classList.contains('sample'));tap('.psample .circ');ok('sample-off',!app.classList.contains('sample'));
  tap('.btn',/I have an account/);tap('.circ[aria-label="Back"]');
  tap('button',/Get started/);tap('.btn',/Next/);tap('.btn',/Next/);tap('.btn',/Get started/);tap('.btn',/Google/);
  tap('.btn',/Agree/);ok('agree-disabled',cur==='consent');$('[data-consent]').forEach(function(c){c.click()});tap('.btn',/Agree/);
  tap('.btn',/Continue/);var pk=/[?&]pick=([a-z]+)/.exec(location.search);tap('.li',pk&&pk[1]==='endo'?/Endometriosis/:pk&&pk[1]==='both'?/Both/:/PCOS/);tap('.btn',/Continue/);tap('.btn',/Continue/);tap('.btn',/Continue/);tap('.btn',/Continue/);
  tap('.btn',/Good day/);tap('.link',/Edit/);
  tap('[data-save]');ok('save-disabled',cur==='today');tap('[data-pain="7"]');tap('[data-save]');ok('no9',/7 out of 10/.test(scr('saved').textContent)&&!/9 out of 10/.test(scr('saved').textContent));
  tap('.btn',/Add a little more/);
  tap('.li',/Where did it hurt/);tap('.fig-zone[data-zone="bladder"]');tap('.btn',/Next/);
  tap('.li',/Any bleeding/);tap('.tok',/Light/);tap('.btn',/Next/);
  tap('.li',/What was it like/);tap('.chip',/Cramping/);tap('.btn',/Next/);
  tap('.li',/Did you take anything/);tap('.btn',/Next/);
  tap('.li',/Anything else/);tap('.btn',/Save/);
  tap('.li',/Your 5 questions/);log.push('set='+cur);tap('.btn',/Skip/);
  ok('ticks5',$('.hubdone',scr('hub')).length===5);
  tap('.btn',/enough for today/);
  tap('.tabbar button',/Evidence/);tap('[data-range] button',/3 months/);ok('3m',/18 days since 26 June/.test(scr('evidence').textContent));tap('[data-range] button',/4 weeks/);ok('bar7',/>7<\/text><circle|>7<\/text>/.test(scr('evidence').querySelector('[data-ev-chart]').innerHTML.slice(-900)));var cd=$('[data-ev-cal] .d',scr('evidence'));ok('cal7',cd.length&&cd[cd.length-1].querySelector('i').textContent==='7');var mg=$('[data-mg] span',scr('doctor'));ok('grid7',mg[24*3-1].textContent==='7');
  tap('button',/Where it hurts/);tap('.circ');tap('[data-go="days7"]');tap('.ent',/24 Sep/);tap('.btn',/Delete/);ok('toast',toast.classList.contains('on'));tap('.circ');tap('.circ');
  tap('[data-go="addrecord"]');tap('.li',/Blood tests/);tap('.li',/What doctors look for/);tap('[data-pg="2"]');tap('.circ[aria-label="Back"]');tap('.circ[aria-label="Back"]');tap('.circ');
  tap('.li',/Questions to ask/);tap('.check',/tests are available/);ok('q-ticked',scr('questions').querySelectorAll('.check.on').length===1);tap('.circ');
  tap('.tabbar button',/Doctor/);tap('.btn',/Save PDF/);tap('.btn',/Save PDF/);ok('toast',toast.classList.contains('on'));tap('[data-v="gyn"]');ok('gyn-order',/Fertility/.test(document.getElementById('ord').textContent));tap('.circ[aria-label="Back"]');
  tap('[data-go="sections"]');var sw0=scr('sections').querySelector('.sw'),was=sw0.classList.contains('on');tap('[data-toggle]');ok('switch',sw0.classList.contains('on')!==was);tap('.li',/Family history/);ok('sheet',!sheet.hidden);sheet.querySelector('button').click();ok('sheet-closed',sheet.hidden);
  tap('.tabbar button',/Doctor/);tap('[data-go="wishes"]');tap('.chip',/A referral/);tap('.btn',/Save/);
  tap('.avatar');tap('.li',/What we store/);ok('store-sheet',!sheet.hidden&&/Symptoms, pain levels/.test(sheet.textContent));sheet.querySelector('button').click();
  tap('.li',/Less Wren/);ok('lesswren',app.classList.contains('lesswren'));tap('.circ[aria-label="Close"]');
  tap('.tabbar button',/Today/);tap('.link',/Edit/);tap('[data-bad]');tap('[data-pain="5"]');tap('[data-save]');ok('five-evidence',/6 of those at 7 out of 10 or above/.test(scr('evidence').textContent)&&/10 of the last 28 days/.test(scr('evidence').textContent));var t5=$('.four b',scr('doctor'));ok('five-doctor',t5[0].textContent==='10'&&t5[1].textContent==='6'&&/highest pain 9/.test(scr('doctor').textContent));tap('.link',/Edit/);tap('[data-bad]');tap('.circ[aria-label="Close"]');
  }catch(err){log.push('ERROR '+err.message)}
  document.body.setAttribute('data-play',log.join(' > '));}
})();
'''
html=f'''<!doctype html><html lang="en-GB"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"><title>Zeeba Health · tappable prototype</title>
<style>{fs[0]}</style>{''.join('<style>'+x+'</style>' for x in fs[1:])}
<style>{prefix(cs[1],'.s-c')}{prefix(cs[2],'.s-c')}{prefix(myd,'.s-d')}{prefix(es[0],'.s-e')}{prefix(es[1],'.s-e')}{prefix(vs[2],'.s-v')}{prefix(vs[3],'.s-v')}{PCSS}</style></head><body>
{SYMS}{TPL}
<div id="app">{''.join(S)}<div class="ptoast" role="status"><span></span><button>OK</button></div><div class="psheet" hidden><div class="dim"></div><div class="sheet" role="dialog" aria-modal="true"><div class="grab"></div><h3 class="t2" style="margin:4px 4px 8px"></h3><p class="b" style="margin:0 4px 6px;line-height:1.4"></p><p class="pnote" style="text-align:left;margin:0 4px 14px">Prototype: nothing is saved or sent.</p><button class="btn quiet" style="background:#fff">Close</button></div></div></div>
<script>{fscript}</script>
<script>{ROUTER.replace('/*ORDJS*/',ORDJS)}</script></body></html>'''
open('../13p-flagship-prototype.html','w').write(html)
print(len(html),len(S),len(TPL),[len(x) for x in fs])
