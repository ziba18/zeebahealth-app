import sys,os,re
d=os.path.dirname(os.path.abspath(__file__))
css=open(d+'/kit.css').read(); js=open(d+'/kit.js').read()
fs=open(d+'/../shared/body-figure-v2.svg.html').read()
SV=dict(zip(['front','back','cfront','cback'],re.findall(r'<svg.*?</svg>',fs[fs.index('</style>'):],flags=re.S)))
PF={'front':'f1','back':'b1','cfront':'pf1','cback':'pb1'}
def fig(m):
    a=m.group(1).split(); kind,uid=a[0],a[1]; on=[];counts={}
    for t in a[2:]:
        if '=' not in t: continue
        k,v=t.split('=',1)
        if k=='on': on=v.split(',')
        if k=='counts': counts=dict(x.split(':') for x in v.split(','))
    s=SV[kind].replace(PF[kind]+'-clip',uid+'-clip')
    if 'crop' in m.group(1).split(): s=s.replace('viewBox="28 4 144 468"','viewBox="28 80 144 270"')
    def z(mm):
        g=mm.group(0); key=mm.group(1)
        if key in on or key in counts: g=g.replace('class="fig-zone "','class="fig-zone on"').replace('aria-pressed="false"','aria-pressed="true"')
        if key in counts:
            t=''
            for r in re.finditer(r'<rect x="([\d.]+)" y="([\d.]+)" width="([\d.]+)" height="([\d.]+)"',g):
                x,y,w,h=map(float,r.groups()); t+=f'<text class="fig-count" x="{x+w/2}" y="{y+h/2+6}" text-anchor="middle">{counts[key]}</text>'
            g=g[:-4]+t+'</g>'
        return g
    return re.sub(r'<g class="fig-zone[^"]*" data-zone="([\w-]+)".*?</g>',z,s,flags=re.S)
SB='<div class="sb"><span>9:41</span><span><svg viewBox="0 0 68 12" fill="currentColor"><rect x="0" y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/><path d="M24 4.2a8.5 8.5 0 0 1 12 0l-1.4 1.4a6.5 6.5 0 0 0-9.2 0zM26.6 6.9a4.8 4.8 0 0 1 6.8 0L32 8.3a2.8 2.8 0 0 0-4 0zM30 9.2l1.6 1.6L30 12.4l-1.6-1.6z"/><rect x="43" y="0.5" width="21" height="11" rx="3.2" fill="none" stroke="currentColor" opacity=".45"/><rect x="45" y="2.5" width="17" height="7" rx="1.8"/><rect x="65.5" y="4" width="2" height="4" rx="1" opacity=".5"/></svg></span></div>'
HP='<button class="hp" aria-label="Help"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17v.5"/></svg></button>'
for n in sys.argv[1:]:
    s=open(f'{d}/{n}.src.html').read().replace('/*KITCSS*/',css).replace('/*KITJS*/',js).replace('<!--SB-->',SB).replace('<!--HP-->',HP)
    if '/*FLAGCSS*/' in s:
        f13=open(d+'/../13-zeeba-flagship.html').read()
        s=s.replace('/*FLAGCSS*/','\n'.join(re.findall(r'<style[^>]*>(.*?)</style>',f13,flags=re.S)))
        i=f13.index('<symbol'); a0=f13.rindex('<svg',0,i); a1=f13.index('</svg>',f13.rindex('</symbol>'))+6
        s=s.replace('<!--SPRITE-->',f13[a0:a1])
    s=re.sub(r'<!--FIG (.*?)-->',fig,s)
    open(f'{d}/../{n}.html','w').write(s)
    print('built',n,len(s))
