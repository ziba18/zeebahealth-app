import sys,os
d=os.path.dirname(os.path.abspath(__file__))
css=open(d+'/common.css').read(); js=open(d+'/common.js').read()
import re,json
v2=open(d+'/../shared/body-figure-v2.svg.html').read()
v2=v2[v2.index('<style>\n'):]
css=re.search(r'<style>(.*?)</style>',v2,re.S).group(1)+css
sv=re.findall(r'<svg viewBox.*?</svg>',v2,re.S)
js=js.replace('/*FIG2*/{}',json.dumps(dict(zip(['front','back','cfront','cback'],sv))).replace('</','<\\/'))
for n in sys.argv[1:]:
    s=open(f'{d}/{n}.src.html').read().replace('/*COMMON_CSS*/',css).replace('/*COMMON_JS*/',js).replace('<!--DOCSECTIONS-->',open(d+'/base/docsections.html').read())
    open(f'{d}/../{n}.html','w').write(s)
    print('built',n,len(s))
