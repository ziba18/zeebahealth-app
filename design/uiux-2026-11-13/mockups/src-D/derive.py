# builds NN.src.html from the 10 source + per-direction parts in parts/<n>/
import re,sys,os
d=os.path.dirname(os.path.abspath(__file__))
base=open(d+'/10-calm-premium.src.html').read()
def derive(name,title,repl,hook=None):
    pd=f'{d}/parts/{name}/'
    rd=lambda f:open(pd+f).read()
    s=base
    s=s.replace('<title>10 Calm and premium','<title>'+title)
    # css: keep 10's css and append overrides
    s=s.replace('</style></head>',rd('over.css')+'\n</style></head>')
    # band
    a=s.index('<div class="band">');b=s.index('<div class="row">')
    s=s[:a]+rd('band.html')+'\n'+s[b:]
    # sections
    parts=re.split(r'(?=<section class="ph)',s)
    head,secs=parts[0],parts[1:]
    tail_i=secs[-1].index('</section>')+len('</section>')
    tail=secs[-1][tail_i:];secs[-1]=secs[-1][:tail_i]+'\n\n'
    for i in range(1,8):
        f=pd+f'p{i}.html'
        if os.path.exists(f):secs[i-1]=open(f).read()+'\n\n'
    s=head+''.join(secs)+tail
    # cfg script
    a=s.index('<script>\nwindow.CFG=');b=s.index('</script>',a)+9
    s=s[:a]+'<script>\n'+rd('cfg.js')+'\n</script>'+s[b:]
    for x,y in repl:s=s.replace(x,y)
    if hook:s=hook(s)
    open(f'{d}/{name}.src.html','w').write(s)
def h11(s):
    a=base.index(' <div class="card"><h3>Pain and your period</h3>');b=base.index(' <p class="safe">',a)
    return s.replace('<!--EVCARDS-->',base[a:b].replace('Each circle is','Each square is'))
derive('11-soft-shapes','11 Soft and reassuring · Zeeba Health',[('wren-glyph.svg','wren-icon.svg'),('Each circle is a day','Each square is a day'),('#5d6c7f','#7A4C8A'),('stroke="#B5532F"','stroke="#0F6F78"'),('fill="#B5532F"','fill="#0F6F78"')],h11)
if os.path.exists(d+'/parts/12-body-map/over.css'):
    def h12(s):
        a=s.index(' <div class="card"><h3>Where it hurts</h3>');b=s.index(' <div class="card"><h3>Days it stopped you</h3>')
        blk=s[a:b].replace('heat,96,crop','heat,132,crop').replace('<h3>Where it hurts</h3>','<h3>Where it hurts</h3>')
        s=s[:a]+s[b:]
        c=s.index(' <div class="card"><h3>Day by day</h3>')
        return s[:c]+blk+s[c:]
    derive('12-body-map','12 The body tells it · Zeeba Health',[('#5d6c7f','#3E6A8A'),('stroke="#B5532F"','stroke="#A6452C"'),('fill="#B5532F"','fill="#A6452C"'),('Each circle is a day','Each square is a day')],h12)
