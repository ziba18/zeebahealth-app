import sys,os
d=os.path.dirname(os.path.abspath(__file__)); H=open(d+'/head.tpl').read(); T=open(d+'/mid.tpl').read(); J=open(d+'/js.tpl').read()
for n in sys.argv[1:]:
    f=open(d+'/u%s.frag'%n).read()
    title,rest=f.split('\n',1); body,rest=rest.split('=====PRE=====\n'); pre,ret=rest.split('=====RET=====\n')
    out=H.replace('@@TITLE@@',title)+body+T+J.replace('@@PRE@@',pre).replace('@@RET@@',ret)
    open(d+'/../project/U%s.dc.html'%n,'w').write(out); print('built',n,len(out))
