# Builds ../13g-flagship-store-frames.html from ../13-zeeba-flagship.html (read only), reusing build13b's template code.
import os,json
d=os.path.dirname(os.path.abspath(__file__))
src=open(d+'/build13b.py').read()
g={'__file__':d+'/build13b.py'}
exec(src[:src.index("page_css='''")],g)
tpl=g['tpl'].replace('</style></head>','.cap{display:none!important}.phone{box-shadow:none!important}</style></head>')
cut=g['cut']
units=[cut(i) for i in (2,2,3,4,5,7)]
F=[('strong','Your symptoms,','on the record.',''),
   ('soft','One number a day.','Two taps.',''),
   ('grey','Show exactly where','it hurts.',''),
   ('soft','See what it','adds up to.',''),
   ('grey','One clear page for','your appointment.',''),
   ('strong','Private to your account.','No adverts.','For women recording period pain, pelvic pain, endometriosis or PCOS symptoms, with or without a diagnosis. Zeeba keeps your own record. It can\'t diagnose and is not medical advice.')]
def row(cw,cls):
    h=''
    for i,(gr,a,b,small) in enumerate(F):
        fl={3:'chart',4:'summary'}.get(i)
        h+='<div class="frame f%d g-%s%s"><h2><b>%s</b><br>%s</h2>%s<div class="dev" data-cw="%s" data-u="%d"></div>%s</div>'%(i+1,gr,' last' if small else '',a,b,'<p class="small">%s</p>'%small if small else '',cw,i,'<div class="float" data-cw="%s" data-u="%d" data-float="%s"></div>'%(cw,i,fl) if fl else '')
    return '<div class="frames %s %s">%s</div>'%(cls,cw+'row',h)
css='''
*{box-sizing:border-box;margin:0;padding:0}
html,body{background:#E9E9EE;font-family:-apple-system,"SF Pro Display","SF Pro Text",system-ui,sans-serif;color:#1C1C1E;-webkit-font-smoothing:antialiased}
body{padding:18px 24px 30px;min-width:2760px}
.band{display:flex;gap:28px;align-items:flex-start;margin-bottom:16px}
.band h1{font-size:24px;letter-spacing:-.3px;white-space:nowrap}.band .idea{font-size:14px;color:#3A3A3C;line-height:1.4;max-width:520px;margin-top:4px}
.band .src{font-size:12.5px;color:#3A3A3C;line-height:1.5;flex:1;max-width:1500px}.band .src b{color:#1C1C1E}
.sw{display:flex;flex-wrap:wrap;gap:6px 14px;font-size:12px;color:#3A3A3C;margin-top:8px}.sw span{display:flex;align-items:center;gap:6px}.sw i{width:18px;height:18px;border-radius:5px;border:1px solid rgba(0,0,0,.14)}
h3.rl{font-size:16px;margin:0 0 10px}
.frames{display:flex;gap:18px;margin-bottom:26px}
.cw1row{--strong:#C81E55;--strong2:#A3123F;--soft1:#FCE3EA;--soft2:#F6E6F4;--grey:#F2F2F7;--head:#1C1C1E;--em:#C81E55}
.cw2row{--strong:#0E6B6B;--strong2:#0A4F4F;--soft1:#CFEAE5;--soft2:#E3F1F2;--grey:#EDF3F2;--head:#1C1C1E;--em:#0E6B6B}
.frame{position:relative;flex:none;width:430px;height:932px;border-radius:26px;overflow:hidden;padding:54px 22px 0;text-align:center}
.g-strong{background:linear-gradient(170deg,var(--strong),var(--strong2));color:#fff}
.g-soft{background:linear-gradient(165deg,var(--soft1),var(--soft2) 60%,#fff)}
.g-grey{background:var(--grey)}
.frame h2{font-size:36px;line-height:1.12;letter-spacing:-.6px;font-weight:400;color:var(--head)}
.frame h2 b{font-weight:800}
.g-strong h2{color:#fff}
.g-soft h2 b,.g-grey h2 b{color:var(--head)}
.frame.last h2{font-size:29px}
.frame .small{font-size:14px;line-height:1.35;margin:10px 6px 0;color:#fff}
.dev{position:absolute;left:50%;top:166px;width:406px;height:860px;margin-left:-180.500px;transform:scale(.89);transform-origin:0 0;border-radius:56px;box-shadow:0 24px 50px rgba(0,0,0,.22)}
.frame.last .dev{top:226px}
.dev iframe{border:0;width:406px;height:860px;display:block;border-radius:56px;background:transparent}
.frames.small{zoom:.62}
.cw1row{--tint1:rgba(200,30,85,.78);--tint2:rgba(163,18,63,.9)}.cw2row{--tint1:rgba(14,107,107,.78);--tint2:rgba(10,79,79,.9)}
.frame.f1{background:linear-gradient(180deg,var(--t88) 0,var(--t88) 175px,var(--t28) 340px,var(--t28) 62%,var(--t70) 100%),url(../photos/web/anon-walk-open-road.jpg) 100% 50%/cover}
.cw1row{--t88:rgba(200,30,85,.88);--t28:rgba(200,30,85,.26);--t70:rgba(163,18,63,.7)}.cw2row{--t88:rgba(14,107,107,.88);--t28:rgba(14,107,107,.26);--t70:rgba(10,79,79,.7)}
.frame.f1 .dev{transform:scale(.66);left:auto;right:14px;margin-left:0;transform-origin:100% 0;top:318px}
.frame.f3 .dev{transform:scale(1.2);margin-left:-243.600px;top:158px}
.frame.f4 .dev,.frame.f5 .dev{transform:scale(.8);margin-left:-162.400px;top:236px}
.float{position:absolute;left:50%;top:330px;overflow:hidden;border-radius:26px;background:#fff;box-shadow:0 26px 60px rgba(0,0,0,.28),0 0 0 1px rgba(0,0,0,.05);visibility:hidden}
.frame.f5 .float{top:330px}
.float iframe{border:0;width:406px;height:860px;display:block;transform-origin:0 0;position:absolute;left:0;top:0}

.note{font-size:13px;color:#3A3A3C;max-width:1500px;line-height:1.5}
'''
out='''<!doctype html>
<html lang="en-GB"><head><meta charset="utf-8"><title>13g Flagship store frames · Zeeba Health</title><meta name="viewport" content="width=device-width,initial-scale=1">
<style>%s</style></head><body>
<div class="band"><div><h1>13g · Flagship store frames</h1><p class="idea">The App Store listing as six portrait frames (1290 × 2796 proportion, drawn at 430 × 932): one short promise above one real flagship screen, on the house colours. Design mock-up only; nothing is submitted anywhere.</p></div>
<div class="src"><b>Modelled on:</b> Flo (refs/flo/01–04.jpg: two-line headline, first line heavy and second line light, on a flat brand tint, one screen per frame) · Clue (refs/clue/01–04.jpg: first frame on the solid brand colour with white type, then pale frames; the device runs off the bottom edge) · Balance (refs/balance/01–06.jpg: a device centred under a centred headline, last frame is the report for the appointment) · Visible (refs/visible/01–07.jpg: first frame carries the brand line, last frame is "share with your doctor"; headline plus one small supporting line) · Migraine Buddy (refs/migraine-buddy/01–04.jpg: the body-map screen gets its own frame) · Bearable (refs/bearable/01–04.jpg: "Your private journal" as a frame of its own) · Apple Health (refs/apple-health/sheet-1.jpg: plain device, no props). Frames 4 and 5 float one enlarged card out of the phone, and frame 3 runs the phone off the frame, as Flo, Clue and Visible do. Not taken: award laurels, press logos, user counts, testimonials, hands pointing at the screen (we have none to show, and legal rule 22 limits testimonials). Headlines are the lead's six; the small line on frame 6 is the audience and the cleared footer. Screens are phones 3 (unanswered, then answered), 4, 5, 6 and 8 (consent) of 13-zeeba-flagship.html, embedded unchanged.
<div class="sw"><span><i style="background:#C81E55"></i>#C81E55 raspberry: first and last frame</span><span><i style="background:#FCE3EA"></i>#FCE3EA blush wash</span><span><i style="background:#F2F2F7"></i>#F2F2F7 Apple grey</span><span><i style="background:#0E6B6B"></i>#0E6B6B deep teal (second row)</span><span><i style="background:#CFEAE5"></i>#CFEAE5 pale teal wash</span></div></div></div>
<h3 class="rl">House raspberry</h3>
%s
<h3 class="rl">The same six frames in the deep-teal colourway (13b row 2), smaller</h3>
%s
<p class="note">Frame 1 photograph: anon-walk-open-road (stand-in, not for release; a woman seen from behind) under a brand tint that is 88%% behind the headline and 26%% over the picture; white headline on the tinted sky = F1TOK:1 (raspberry) and F1TEAL:1 (teal). Contrast, computed: white on #C81E55 = 5.6:1 · white on #A3123F (bottom of the raspberry gradient) = 7.7:1 · white on #0E6B6B = 6.3:1 · #1C1C1E on #FCE3EA = 14.0:1 · #1C1C1E on #F2F2F7 = 15.2:1.</p>
<script>
var TPL=%s,UNITS=%s;
document.querySelectorAll('.float').forEach(function(r){var f=document.createElement('iframe');f.title='Enlarged card';f.scrolling='no';f.srcdoc=TPL.replace('%%%%CW%%%%',r.dataset.cw).replace('%%%%UNIT%%%%',function(){return UNITS[+r.dataset.u]});
 f.onload=function(){setTimeout(function(){var d=f.contentDocument,all=[].slice.call(d.querySelectorAll('.unit *'));
  var find=function(t){var m=all.filter(function(e){return e.textContent.indexOf(t)>-1&&e.getBoundingClientRect().width>0});return m[m.length-1]};
  var x0,y0,x1,y1,pad=0;
  if(r.dataset.float==='chart'){var c=find('Pain and your period');c=c&&c.closest('.card');if(!c)return;var b=c.getBoundingClientRect();x0=b.left;y0=b.top;x1=b.right;y1=b.bottom}
  else{var a=find('In one line'),z=find('stopped me');if(!a||!z)return;var zb=z.getBoundingClientRect().bottom;while(z.parentElement&&z.getBoundingClientRect().width<250)z=z.parentElement;var b1=a.getBoundingClientRect(),b2=z.getBoundingClientRect();x0=Math.min(b1.left,b2.left);y0=b1.top;x1=Math.max(b1.right,b2.right);y1=zb+6;pad=12}
  x0-=pad;y0-=pad;x1+=pad;y1+=pad;var w=x1-x0,k=404/w;r.style.width='404px';r.style.height=((y1-y0)*k)+'px';r.style.marginLeft='-202px';f.style.transform='translate('+(-x0*k)+'px,'+(-y0*k)+'px) scale('+k+')';r.style.visibility='visible'},200)};
 r.appendChild(f)});
document.querySelectorAll('.dev').forEach(function(r){var f=document.createElement('iframe');f.title='Flagship screen';f.scrolling='no';f.srcdoc=(r.dataset.u==='0'?TPL.replace('if(b)b.click();',''):TPL).replace('%%%%CW%%%%',r.dataset.cw).replace('%%%%UNIT%%%%',function(){return UNITS[+r.dataset.u]});r.appendChild(f)});
</script></body></html>'''%(css,row('cw1',''),row('cw2','small'),json.dumps(tpl).replace('</','<\\/'),json.dumps(units).replace('</','<\\/'))
cr=g['cr']
def blend(top,a,bot):
    t=[int(top[i:i+2],16) for i in (1,3,5)];b=[int(bot[i:i+2],16) for i in (1,3,5)];return '#%02X%02X%02X'%tuple(round(a*x+(1-a)*y) for x,y in zip(t,b))
out=out.replace('F1TOK','%.1f'%cr('#FFFFFF',blend('#C81E55',.88,'#E6E6E6'))).replace('F1TEAL','%.1f'%cr('#FFFFFF',blend('#0E6B6B',.88,'#E6E6E6')))
open(d+'/../13g-flagship-store-frames.html','w').write(out);print('built 13g',len(out))
cr=g['cr'];print('%.1f %.1f %.1f %.1f'%(cr('#FFFFFF','#C81E55'),cr('#FFFFFF','#A3123F'),cr('#FFFFFF','#0E6B6B'),cr('#1C1C1E','#FCE3EA')))
