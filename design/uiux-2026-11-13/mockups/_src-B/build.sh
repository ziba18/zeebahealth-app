#!/bin/sh
# usage: build.sh 04-flo-familiar  -> writes ../04-flo-familiar.html and renders it
cd "$(dirname "$0")"
python3 - "$1" <<'PY'
import sys
n=sys.argv[1]
import re
v=re.sub(r'<!--.*?-->','',open('../shared/body-figure-v2.svg.html').read(),flags=re.S)
css=re.search(r'<style>(.*?)</style>',v,re.S).group(1)
figs=re.findall(r'<figure.*?</figure>',v,re.S)
M={'shoulder':'shoulder','chest':'chest','upper':'upper','tummy-right':'tr','tummy-middle':'tc','tummy-left':'tl','bladder':'bladder','deep':'deep','hips':'hips','legs':'legs','lower-back':'back','bottom':'bottom'}
def fx(f,cls):
    f=f.replace('class="fig-fig','class="'+cls+' fig-fig',1)
    return re.sub(r'data-zone="([a-z-]+)"',lambda m:'data-z="%s" data-zone="%s"'%(M[m.group(1)],m.group(1)),f)
blk='<style>'+css+'</style><div class="bm" data-view="front"><div class="bmt" role="group" aria-label="Front or back"><button class="on" data-bv="front" aria-pressed="true">Front</button><button data-bv="back" aria-pressed="false">Back</button></div><div class="fig">'+fx(figs[2],'vf')+fx(figs[0],'vf')+fx(figs[3],'vb')+fx(figs[1],'vb')+'</div></div>'
def cnt(f,zones,pre):
    f=f.replace('f1-clip',pre+'f-clip').replace('b1-clip',pre+'b-clip').replace('tabindex="0"','').replace('role="button"','')
    for z,(num,lvl,x,y) in zones.items():
        fillc={'hi':'var(--b-on)','mid':'var(--b-mid)','lo':'var(--b-zone)'}[lvl]
        tc='var(--b-text)' if lvl=='lo' else '#fff'
        def rp(m):
            g=m.group(0).replace('class="fig-zone "','class="fig-zone" style="--zone:%s"'%fillc)
            if num is None: return g
            return g[:-4]+'<text class="fig-count" x="%s" y="%s" text-anchor="middle" style="fill:%s;font-size:16px">%s</text></g>'%(x,y,tc,num)
        f=re.sub(r'<g class="fig-zone " data-zone="%s".*?</g>'%z,rp,f,count=1,flags=re.S)
    return f
cb='<div class="fig">'+cnt(figs[0],{'tummy-right':(None,'hi',0,0),'tummy-middle':(10,'hi',100,206),'tummy-left':(None,'hi',0,0),'legs':(4,'mid',79,310)},'c')+cnt(figs[1],{'lower-back':(1,'lo',100,186),'bottom':(1,'lo',100,233)},'c')+'</div>'
s=open(n+'.src.html').read().replace('<!--FIGCOUNT-->',cb).replace('/*LIBCSS*/',open('lib.css').read()).replace('/*LIBJS*/',open('lib.js').read()).replace('<!--FIGV2-->',blk)
open('../'+n+'.html','w').write(s)
PY
cd ..
P=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=3000,1080 --user-data-dir=$P/chrome-B --screenshot=shots/$1.png "file://$PWD/$1.html" 2>/dev/null
for i in ${2:-}; do
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=430,${3:-900} --user-data-dir=$P/chrome-B --screenshot=$P/B-$1-$i.png "file://$PWD/$1.html?only=$i${4:+&full=1}" 2>/dev/null
done
ls -la shots/$1.png
