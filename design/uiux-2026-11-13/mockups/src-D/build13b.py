# Builds ../13b-flagship-colourways.html from ../13-zeeba-flagship.html (read only; E's file is not edited).
import re,os,json
d=os.path.dirname(os.path.abspath(__file__))
s=open(d+'/../13-zeeba-flagship.html').read()
u=[m.start() for m in re.finditer(r'<div class="unit"',s)]
st='\n'.join(re.findall(r'<style[^>]*>(.*?)</style>',s,re.S))
sc=re.search(r'<script>(.*?)</script>',s,re.S).group(1)
pre=s[s.index('<body'):u[0]];pre=pre[pre.index('>')+1:];pre=pre[:pre.rindex('<div class="row">')];pre=re.sub(r'<style[^>]*>.*?</style>','',pre,flags=re.S)
def unit(i):
    a=u[i];b=u[i+1]
    t=s[a:b]
    t=t[:t.rindex('</div>')+6] if False else t
    return t
# units are followed by row wrappers in the source; cut each unit at its own closing tag by depth
def cut(i):
    a=u[i];depth=0
    for m in re.finditer(r'<div\b|</div>',s[a:]):
        depth+=1 if m.group()!='</div>' else -1
        if depth==0:return s[a:a+m.end()]
units=[cut(2),cut(4),cut(5)]
# stylesheet: theme hexes outside :root become variables
r0=st.index(':root{');r1=st.index('}',r0)+1
root,rest=st[r0:r1],st[:r0]+st[r1:]
for hx,var in [('#3F3CA8','var(--pain3)'),('#8E8CE6','var(--pain2)'),('#C9C7F2','var(--pain1)'),('#DDDCF6','var(--pain1)'),('#E4E3F8','var(--pain0)'),('#8E1240','var(--accent-dark)')]:
    rest=re.sub(re.escape(hx),var,rest,flags=re.I)
root=root[:-1]+';--pain0:#E4E3F8;--accent-dark:#8E1240;--wash1:#FCE3EA;--wash2:#F6E6F4;--save:var(--accent)}'
def lum(h):
    c=[int(h[i:i+2],16)/255 for i in (1,3,5)];c=[x/12.92 if x<=.03928 else ((x+.055)/1.055)**2.4 for x in c];return .2126*c[0]+.7152*c[1]+.0722*c[2]
def cr(a,b):
    x,y=sorted([lum(a),lum(b)],reverse=True);return (x+.05)/(y+.05)
CW=[
 dict(k='cw1',name='1 · House raspberry on Apple grey',why='As built: one warm colour for everything she taps, on the system grey she already knows from her phone; raspberry covers about 10% of a screen.',
      v={'accent':'#C81E55','accent-soft':'#FBE8EE','accent-dark':'#8E1240','save':'#C81E55','canvas':'#F2F2F7','card':'#FFFFFF','pain0':'#E4E3F8','pain1':'#D6D5F7','pain2':'#8E8CE6','pain3':'#3F3CA8','bleed':'#E0492F','bleed-text':'#B5341D','wash1':'#FCE3EA','wash2':'#F6E6F4'}),
 dict(k='cw2',name='2 · Deep teal, raspberry only on Save',why='The research found the apps that read as proof (Balance, Guava, NHS App) use teal, navy or green with one warm accent; here raspberry is kept for the one button that commits an entry.',
      v={'accent':'#0E6B6B','accent-soft':'#DDF0EE','accent-dark':'#0A4F4F','save':'#C81E55','canvas':'#EDF3F2','card':'#FFFFFF','pain0':'#E3EAF3','pain1':'#CFDBEA','pain2':'#7F97B8','pain3':'#274472','bleed':'#D4472B','bleed-text':'#A93620','wash1':'#BFE5DF','wash2':'#D9EEF0'}),
 dict(k='cw3',name='3 · Ink navy with a coral accent',why='The Visible, Oura and Migraine Buddy family: navy carries the data and one warm coral marks what to tap; bleeding moves to a deep berry so it cannot be mistaken for the coral.',
      v={'accent':'#B03A24','accent-soft':'#FBE7E2','accent-dark':'#8A2F1E','save':'#B03A24','canvas':'#ECEFF6','card':'#FFFFFF','pain0':'#E4E8F2','pain1':'#D2D9EA','pain2':'#7C8DB5','pain3':'#1D2B4F','bleed':'#9C2A62','bleed-text':'#7E1F4E','wash1':'#C5D1EE','wash2':'#DFE5F4'}),
 dict(k='cw4',name='4 · Warm plum on cream',why='Grown-up and warm, and clearly not "period-app pink": the research rule is no pastel pink, so the warmth comes from the cream paper and a deep plum, with a cool blue-green pain scale for contrast.',
      v={'accent':'#6B2D5C','accent-soft':'#F0E3EC','accent-dark':'#4E1F43','save':'#6B2D5C','canvas':'#F5F0E8','card':'#FFFDF9','pain0':'#E2ECEE','pain1':'#CFE0E3','pain2':'#6C9FA9','pain3':'#1F5562','bleed':'#CC4529','bleed-text':'#A3361F','wash1':'#E9CFDF','wash2':'#F3E2D2'}),
 dict(k='cw5',name='5 · Soft lilac with raspberry',why='The Flo-familiar family the owner liked on 13 November; the research caution is that an all-over pastel wash is what women called condescending, so lilac is limited to the header wash and the canvas stays grey.',
      v={'accent':'#C81E55','accent-soft':'#F1E9FB','accent-dark':'#8E1240','save':'#C81E55','canvas':'#F2F2F7','card':'#FFFFFF','pain0':'#E4E3F8','pain1':'#D6D5F7','pain2':'#8E8CE6','pain3':'#3F3CA8','bleed':'#E0492F','bleed-text':'#B5341D','wash1':'#D9CBF6','wash2':'#EBE2FB'}),
]
HOUSE=CW[0]['v']
css='';rows='';maps={}
for c in CW:
    v=c['v']
    css+='.%s{%s}\n'%(c['k'],';'.join('--%s:%s'%(k,x) for k,x in v.items()))
    # runtime map for colours the flagship script writes as literals
    m={HOUSE['pain3']:v['pain3'],HOUSE['pain2']:v['pain2'],'#C9C7F2':v['pain1'],'#DDDCF8':v['pain1'],'#DDDCF6':v['pain1'],HOUSE['pain1']:v['pain1'],'#EFEEF6':v['pain0'],HOUSE['bleed']:v['bleed'],HOUSE['bleed-text']:v['bleed-text'],HOUSE['accent']:v['accent'],HOUSE['accent-soft']:v['accent-soft']}
    maps[c['k']]={a.upper():b for a,b in m.items() if a.upper()!=b.upper()}
    sw=''.join('<span><i style="background:%s"></i>%s %s</span>'%(v[k],v[k],lab) for k,lab in [('canvas','canvas'),('accent','things she taps'),('save','Save button'),('pain1','pain, low'),('pain2','pain, middle'),('pain3','pain, high'),('bleed','bleeding (drop shape)'),('wash1','header wash')])
    ink='#1C1C1E'
    ratio='Contrast, computed: body text %s on card %s = <b>%.1f:1</b> · body text on canvas %s = <b>%.1f:1</b> · main button, white on %s = <b>%.1f:1</b> · selected tab, %s on %s = <b>%.1f:1</b> · digit on the darkest pain colour, white on %s = <b>%.1f:1</b> · bleeding label %s on white = <b>%.1f:1</b>. All pass 4.5:1 only where the figure is 4.5 or more.'%(ink,v['card'],cr(ink,v['card']),v['canvas'],cr(ink,v['canvas']),v['save'],cr('#FFFFFF',v['save']),v['accent'],v['accent-soft'],cr(v['accent'],v['accent-soft']),v['pain3'],cr('#FFFFFF',v['pain3']),v['bleed-text'],cr(v['bleed-text'],'#FFFFFF'))
    rows+='<section class="cw"><div class="cwhead"><h2>%s</h2><p>%s</p><div class="cwsw">%s</div></div><div class="row3" data-cw="%s"></div><p class="ratio">%s</p></section>\n'%(c['name'],c['why'],sw,c['k'],ratio)
inner_css='''
html,body{background:transparent!important}
body{min-width:0!important;padding:0!important;margin:0}
.band,.rowhead{display:none!important}
.screen{background:var(--canvas)}
.wash{background:linear-gradient(160deg,var(--wash1) 0%,var(--wash2) 45%,transparent 78%)}
.btn[data-save]:not(.off){background:var(--save)}
body.cw4 .fade{background:linear-gradient(rgba(245,240,232,0),rgba(245,240,232,.96) 55%,#F5F0E8)}body.cw4 .status.blur{background:rgba(245,240,232,.86)}
body.cw3 .fade{background:linear-gradient(rgba(236,239,246,0),rgba(236,239,246,.96) 55%,#ECEFF6)}body.cw3 .status.blur{background:rgba(236,239,246,.86)}
body.cw2 .fade{background:linear-gradient(rgba(237,243,242,0),rgba(237,243,242,.96) 55%,#EDF3F2)}body.cw2 .status.blur{background:rgba(237,243,242,.86)}
.arc button.on{box-shadow:0 4px 12px rgba(0,0,0,.22)}
body:not(.cw1) .seg button.on{color:var(--accent-dark);box-shadow:inset 0 0 0 1.5px var(--accent),0 1px 4px rgba(0,0,0,.1)}
body:not(.cw1) .unit:not(.docunit) .parts i.on{background:var(--accent-dark);border-color:var(--accent-dark)}
body:not(.cw1) .wash{height:250px}
.wash{background:linear-gradient(160deg,var(--wash1) 0%,var(--wash2) 50%,transparent 82%)!important}
'''
recolour='''
(function(){var MAPS=%s,k=document.body.className,m=MAPS[k]||{};
 var b=document.querySelector('[data-pain="9"]');if(b)b.click();
 if(!Object.keys(m).length)return;var fix=function(x){return m[x.toUpperCase()]||x};
 document.querySelectorAll('.unit *').forEach(function(e){['fill','stroke','stop-color','color'].forEach(function(a){var v=e.getAttribute(a);if(v&&m[v.toUpperCase()])e.setAttribute(a,m[v.toUpperCase()])});
  var s=e.getAttribute('style');if(s){var t=s.replace(/#[0-9a-fA-F]{6}/g,fix).replace(/rgb\\((\\d+), ?(\\d+), ?(\\d+)\\)/g,function(x,a,b,c){var h='#'+[a,b,c].map(function(n){return(+n).toString(16).padStart(2,'0')}).join('').toUpperCase();return m[h]||x});if(t!==s)e.setAttribute('style',t)}})})();
'''%json.dumps(maps)
tpl='<!doctype html><html lang="en-GB"><head><meta charset="utf-8"><base target="_parent"><style>'+root+rest+inner_css+css.replace('.cw','body.cw')+'</style></head><body class="%%CW%%">'+pre+'%%UNIT%%<script>'+sc+'</'+'script><script>'+recolour+'</'+'script></body></html>'
page_css='''
*{box-sizing:border-box;margin:0;padding:0}
html,body{background:#E9E9EE;font-family:-apple-system,"SF Pro Text",system-ui,sans-serif;color:#1C1C1E;-webkit-font-smoothing:antialiased}
body{padding:18px 24px 30px}
.top13b h1{font-size:24px;letter-spacing:-.3px}.top13b p{font-size:14px;color:#3A3A3C;line-height:1.4;max-width:1280px;margin:4px 0 6px}
.cw{margin:22px 0 34px}
.cwhead h2{font-size:20px}.cwhead p{font-size:14px;color:#3A3A3C;line-height:1.4;max-width:1280px;margin:3px 0 8px}
.cwsw{display:flex;flex-wrap:wrap;gap:6px 16px;font-size:12px;color:#3A3A3C;margin-bottom:12px}.cwsw span{display:flex;align-items:center;gap:6px}.cwsw i{width:18px;height:18px;border-radius:5px;border:1px solid rgba(0,0,0,.14)}
.row3{display:flex;gap:16px}.row3 iframe{border:0;width:426px;height:930px;flex:none;background:transparent}
.ratio{font-size:13px;color:#1C1C1E;line-height:1.5;max-width:1280px;margin-top:6px}
'''
out='''<!doctype html>
<html lang="en-GB"><head><meta charset="utf-8"><title>13b Flagship colourways · Zeeba Health</title><meta name="viewport" content="width=device-width,initial-scale=1">
<style>%s</style></head><body>
<div class="top13b"><h1>13b · Flagship colourways</h1><p>The same three flagship screens (Today, Evidence, For my doctor: copied from 13-zeeba-flagship.html as it stood when this sheet was built, unchanged apart from colour) in five colourways, one row each. Today is shown with 9 tapped so the chosen-number colour and the live Save button are visible. In every row the pain scale is one hue from light to dark with its digit, bleeding keeps its own colour and drop shape, and the doctor page stays ink on white with no accent. The contrast figures under each row are computed from the hex values (WCAG relative luminance). Each phone is its own frame, so it still scrolls and its range switch still works.</p></div>
%s
<script>
var TPL=%s,UNITS=%s;
document.querySelectorAll('.row3').forEach(function(r){UNITS.forEach(function(u){var f=document.createElement('iframe');f.title='Flagship screen, colourway '+r.dataset.cw;f.srcdoc=TPL.replace('%%%%CW%%%%',r.dataset.cw).replace('%%%%UNIT%%%%',function(){return u});r.appendChild(f)})});
</script>
</body></html>'''%(page_css,rows,json.dumps(tpl).replace('</','<\\/'),json.dumps(units).replace('</','<\\/'))
open(d+'/../13b-flagship-colourways.html','w').write(out)
print('built 13b',len(out))
for c in CW:
    v=c['v'];print(c['k'],'btn %.2f'%cr('#FFFFFF',v['save']),'tab %.2f'%cr(v['accent'],v['accent-soft']),'pain3 %.2f'%cr('#FFFFFF',v['pain3']),'bleedtext %.2f'%cr(v['bleed-text'],'#FFFFFF'),'ink/canvas %.1f'%cr('#1C1C1E',v['canvas']))
