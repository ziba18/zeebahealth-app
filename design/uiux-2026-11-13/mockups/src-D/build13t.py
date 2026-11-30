# Builds ../13t-flagship-teal-serif.html: every phone of ../13-zeeba-flagship.html (read only), restyled by CSS only.
import os,json,re
d=os.path.dirname(os.path.abspath(__file__))
src=open(d+'/build13b.py').read()
g={'__file__':d+'/build13b.py'}
exec(src[:src.index("page_css='''")],g)
SER='"New York",ui-serif,Georgia,serif'
serif='''
.large,.t1,.t2,.h,.say,h1,h2,h3,.card>b:first-child{font-family:%s!important;letter-spacing:-.2px!important;font-weight:600!important}
.large{font-size:32px!important}
.num,.arc .hero .n,.pain-big .num{font-family:%s!important;font-weight:600!important;letter-spacing:-1px!important}
.arc .hero .n{font-size:78px!important}
'''%(SER,SER)
tpl=g['tpl'].replace('</style></head>',serif+'</style></head>').replace('if(b)b.click();','')
cut=g['cut'];s=g['s'];n=len(g['u'])
units=[]
for i in range(n):
    try:units.append(cut(i))
    except Exception as e:print('skip',i,e)
units=[x for x in units if x]
cr=g['cr'];v=g['CW'][1]['v'];ink='#1C1C1E'
ratio='Contrast, computed from the hex values: body text %s on card #FFFFFF = <b>%.1f:1</b> · body text on canvas %s = <b>%.1f:1</b> · links and selected tab %s on white = <b>%.1f:1</b> · selected tab %s on its lozenge %s = <b>%.1f:1</b> · Save, white on %s = <b>%.1f:1</b> · white digit on the darkest pain colour %s = <b>%.1f:1</b> · bleeding label %s on white = <b>%.1f:1</b> · grey secondary text #636366 on canvas = <b>%.1f:1</b>.'%(ink,cr(ink,'#FFFFFF'),v['canvas'],cr(ink,v['canvas']),v['accent'],cr(v['accent'],'#FFFFFF'),v['accent'],v['accent-soft'],cr(v['accent'],v['accent-soft']),v['save'],cr('#FFFFFF',v['save']),v['pain3'],cr('#FFFFFF',v['pain3']),v['bleed-text'],cr(v['bleed-text'],'#FFFFFF'),cr('#636366',v['canvas']))
rows=''
for r in range(0,len(units),6):
    rows+='<div class="row3">%s</div>'%''.join('<div class="slot" data-u="%d"></div>'%i for i in range(r,min(r+6,len(units))))
css='''
*{box-sizing:border-box;margin:0;padding:0}
html,body{background:#E9E9EE;font-family:-apple-system,"SF Pro Text",system-ui,sans-serif;color:#1C1C1E;-webkit-font-smoothing:antialiased}
body{padding:18px 24px 30px;min-width:2950px}
h1{font-size:24px;letter-spacing:-.3px}.idea{font-size:14px;color:#3A3A3C;line-height:1.45;max-width:1500px;margin:4px 0 8px}
.sw{display:flex;flex-wrap:wrap;gap:6px 16px;font-size:12px;color:#3A3A3C;margin-bottom:14px}.sw span{display:flex;align-items:center;gap:6px}.sw i{width:18px;height:18px;border-radius:5px;border:1px solid rgba(0,0,0,.14)}
.row3{display:flex;gap:44px;margin-bottom:10px}
.slot iframe{border:0;width:440px;height:985px;display:block;background:transparent}
.ratio{font-size:13px;line-height:1.5;max-width:1700px;margin-top:6px}
'''
sw=''.join('<span><i style="background:%s"></i>%s %s</span>'%(v[k],v[k],lab) for k,lab in [('canvas','canvas'),('accent','things she taps'),('save','Save button only'),('pain1','pain, low'),('pain2','pain, middle'),('pain3','pain, high'),('bleed','bleeding (drop shape)'),('wash1','header wash')])
out='''<!doctype html>
<html lang="en-GB"><head><meta charset="utf-8"><title>13t Flagship, teal and serif · Zeeba Health</title><meta name="viewport" content="width=device-width,initial-scale=1">
<style>%s</style></head><body>
<h1>13t · Flagship in deep teal with serif headings</h1>
<p class="idea">Every phone of 13-zeeba-flagship.html as it stood when this sheet was built (%d phones), unchanged apart from styling: the deep-teal colourway from 13b row 2 (teal for things she taps, raspberry kept for Save only, pale teal-grey canvas, teal header wash) and serif headings and numerals ("New York", falling back to Georgia); body text stays SF. The doctor page and the printed look stay ink on white. For comparing the whole journey in the house look (13) against the teal-and-serif look the benchmark judge ranked joint top (03 Report first). Each phone is its own frame, so it scrolls and its controls work.</p>
<div class="sw">%s</div>
%s
<p class="ratio">%s</p>
<script>
var TPL=%s,UNITS=%s;
document.querySelectorAll('.slot').forEach(function(r){var f=document.createElement('iframe');f.title='Flagship screen '+(+r.dataset.u+1);f.srcdoc=TPL.replace('%%%%CW%%%%','cw2').replace('%%%%UNIT%%%%',function(){return UNITS[+r.dataset.u]});r.appendChild(f)});
</script></body></html>'''%(css,len(units),sw,rows,ratio,json.dumps(tpl).replace('</','<\\/'),json.dumps(units).replace('</','<\\/'))
open(d+'/../13t-flagship-teal-serif.html','w').write(out);print('built 13t',len(out),'phones',len(units))
