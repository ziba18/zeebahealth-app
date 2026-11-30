(function(){
const C=Object.assign({lo:'#D5DCE4',hi:'#16263B',ink:'#16263B',mute:'#6A7380',line:'#E3E0DA',bleed:'#B5532F',sel:'#C81E55',bg:'#fff',shape:'dot',barW:4,barR:2,w:318,skin:'#EEF0F2',skinLine:'#9AA4AF',figStyle:'line',ringW:8,ringGap:5,ringCol:'#16263B'},window.CFG||{});
const D=(m,d)=>new Date(2026,m-1,d),key=d=>(d.getMonth()+1)+'-'+d.getDate();
const MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],MONF=['January','February','March','April','May','June','July','August','September','October','November','December'];
const PAIN={'7-8':4,'7-19':6,'7-25':5,'7-31':5,'8-9':7,'8-16':7,'8-22':7,'8-24':5,'9-2':8,'9-7':6,'9-11':6,'9-13':8,'9-15':6,'9-17':9,'9-19':7,'9-21':8,'9-23':8,'9-24':9};
const BL=[[D(6,26),D(7,2)],[D(7,24),D(7,29)],[D(8,21),D(8,26)],[D(9,18),D(9,23)]];
const bleed=d=>{for(const [a,b] of BL)if(d>=a&&d<=b){const n=Math.round((d-a)/864e5)+1;return(n==2||n==3)?2:1}return 0};
const days=(a,b)=>{const o=[];for(let d=new Date(a);d<=b;d.setDate(d.getDate()+1))o.push(new Date(d));return o};
const hx=h=>[1,3,5].map(i=>parseInt(h.substr(i,2),16));
const mix=(a,b,t)=>{a=hx(a);b=hx(b);return'rgb('+a.map((x,i)=>Math.round(x+(b[i]-x)*t)).join(',')+')'};
const T=v=>Math.max(0,Math.min(1,(v-1)/8.5)),col=v=>mix(C.lo,C.hi,T(v)),tcol=v=>T(v)>.42?'#fff':C.ink;
const svg=(w,h,inner,extra)=>`<svg viewBox="0 0 ${w} ${h}" width="${w}" height="${h}" ${extra||''} xmlns="http://www.w3.org/2000/svg">${inner}</svg>`;
const dia=(x,y,r,heavy)=>`<path d="M${x} ${y-r}L${x+r} ${y}L${x} ${y+r}L${x-r} ${y}Z" fill="${heavy?C.bleed:C.bg}" stroke="${C.bleed}" stroke-width="1.6"/>`;
const mark=(x,y,r,v)=>{const f=col(v);
  if(C.shape=='square')return`<rect x="${x-r}" y="${y-r}" width="${2*r}" height="${2*r}" rx="${C.sqR||5}" fill="${f}"/>`;
  if(C.shape=='blob')return`<rect x="${x-r}" y="${y-r}" width="${2*r}" height="${2*r}" rx="${r*.72}" fill="${f}"/>`;
  return`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}"/>`};
function cal4(){const W=C.w,L=44,s=(W-L)/7,rh=s+13,st=D(8,24);let o='';
  'MTWTFSS'.split('').forEach((c,i)=>o+=`<text x="${L+i*s+s/2}" y="12" text-anchor="middle" font-size="11" font-weight="600" fill="${C.mute}">${c}</text>`);
  for(let r=0;r<5;r++){const ws=new Date(2026,7,24+r*7);o+=`<text x="0" y="${22+r*rh+s/2+4}" font-size="11" fill="${C.mute}">${ws.getDate()} ${MON[ws.getMonth()]}</text>`;
   for(let c=0;c<7;c++){const d=new Date(2026,7,24+r*7+c);if(d<D(8,28)||d>D(9,24))continue;const x=L+c*s+s/2,y=22+r*rh+s/2,p=PAIN[key(d)],b=bleed(d),R=s*.43;
    if(p){o+=mark(x,y,R,p)+`<text x="${x}" y="${y+5}" text-anchor="middle" font-size="14" font-weight="700" fill="${tcol(p)}">${p}</text>`}
    else o+=`<circle cx="${x}" cy="${y}" r="2.6" fill="${C.dotIdle||C.line}"/>`;
    if(key(d)=='9-24')o+=`<circle cx="${x}" cy="${y}" r="${R+3}" fill="none" stroke="${C.ink}" stroke-width="1.4"/>`;
    if(b)o+=dia(x,y+R+8,4.2,b==2)}}
  return svg(W,22+5*rh,o)}
function cal3(){const W=C.w,g=14,mw=(W-2*g)/3,s=mw/7;let o='';
  [[7,'July','4 days · highest 6'],[8,'August','4 days · highest 7'],[9,'September','10 days · highest 9']].forEach(([m,n,cap],i)=>{const x0=i*(mw+g);
   o+=`<text x="${x0}" y="12" font-size="13" font-weight="700" fill="${C.ink}">${n}</text>`;
   const first=(D(m,1).getDay()+6)%7,nd=new Date(2026,m,0).getDate();
   for(let d=1;d<=nd;d++){const dt=D(m,d);if(dt>D(9,24))break;const k=first+d-1,x=x0+(k%7)*s+s/2,y=24+Math.floor(k/7)*(s+3)+s/2,p=PAIN[key(dt)],b=bleed(dt);
    if(p)o+=mark(x,y,s*.44,p);else o+=`<circle cx="${x}" cy="${y}" r="1.6" fill="${C.dotIdle||C.line}"/>`;
    if(b)o+=`<rect x="${x-s*.4}" y="${y+s*.44+.6}" width="${s*.8}" height="${b==2?2.6:1.6}" fill="${C.bleed}"/>`}
   o+=`<text x="${x0}" y="${24+6*(s+3)+12}" font-size="11.5" fill="${C.ink}">${cap}</text>`});
  return svg(W,24+6*(s+3)+18,o)}
function axis(W,H,top,L){let o='';[0,5,10].forEach(v=>{const y=top+H-v/10*H;o+=`<line x1="${L}" x2="${W}" y1="${y}" y2="${y}" stroke="${C.line}" stroke-width="1" ${v?'stroke-dasharray="2 3"':''}/><text x="${L-6}" y="${y+4}" text-anchor="end" font-size="11" fill="${C.mute}">${v}</text>`});return o}
function bars4(){const W=C.w,L=20,H=96,top=18,ds=days(D(8,28),D(9,24)),s=(W-L)/28;let o=axis(W,H,top,L);
  ds.forEach((d,i)=>{const x=L+i*s+s/2,p=PAIN[key(d)],b=bleed(d);
   if(p){const h=p/10*H;o+=`<rect x="${x-C.barW/2}" y="${top+H-h}" width="${C.barW}" height="${h}" rx="${C.barR}" fill="${C.barFlat||col(p)}"/><text x="${x}" y="${top+H-h-4}" text-anchor="middle" font-size="11" font-weight="700" fill="${C.ink}">${p}</text>`}
   if(b)o+=dia(x,top+H+13,4,b==2);
   if([0,10,20,27].includes(i))o+=`<text x="${x}" y="${top+H+38}" text-anchor="${i==0?'start':i==27?'end':'middle'}" font-size="11" fill="${C.mute}">${d.getDate()} ${MON[d.getMonth()]}</text>`});
  o+=`<text x="${L}" y="${top+H+17}" font-size="11" fill="${C.bleed}" font-weight="600">Bleeding</text>`;
  return svg(W,top+H+42,o)}
function bars3(){const W=C.w,L=20,H=96,top=18,ds=days(D(6,26),D(9,24)),s=(W-L)/ds.length;let o=axis(W,H,top,L);
  ds.forEach((d,i)=>{const x=L+i*s+s/2,p=PAIN[key(d)],b=bleed(d);
   if(p){const h=p/10*H;o+=`<rect x="${x-1.5}" y="${top+H-h}" width="3" height="${h}" rx="1" fill="${C.barFlat||col(p)}"/>`;if(p==9||key(d)=='7-8')o+=`<text x="${Math.min(x,W-4)}" y="${top+H-h-4}" text-anchor="${key(d)=='9-24'?'end':'middle'}" font-size="11" font-weight="700" fill="${C.ink}">${p}</text>`}
   if(b)o+=`<rect x="${x-s/2}" y="${top+H+7}" width="${s+.3}" height="${b==2?8:5}" fill="${C.bleed}"/>`;
   if((d.getDate()==1&&d.getMonth()>6)||i==0)o+=`<text x="${x}" y="${top+H+38}" font-size="11" fill="${C.mute}">${i==0?'26 Jun':'1 '+MON[d.getMonth()]}</text>`});
  return svg(W,top+H+42,o)}
function bars12(){const W=C.w,L=20,H=96,top=18,s=(W-L)/12;let o='';[0,5,10].forEach(v=>{const y=top+H-v/10*H;o+=`<line x1="${L}" x2="${W}" y1="${y}" y2="${y}" stroke="${C.line}" ${v?'stroke-dasharray="2 3"':''}/><text x="${L-6}" y="${y+4}" text-anchor="end" font-size="11" fill="${C.mute}">${v}</text>`});
  const v={6:4,7:4,8:10},w={6:6,7:7,8:9};for(let i=0;i<12;i++){const m=(9+i)%12,x=L+i*s+s/2;
   if(v[m]){const h=v[m]/10*H;o+=`<rect x="${x-7}" y="${top+H-h}" width="14" height="${h}" rx="${C.barR+1}" fill="${col(w[m])}"/><text x="${x}" y="${top+H-h-4}" text-anchor="middle" font-size="11" font-weight="700" fill="${C.ink}">${v[m]}</text>`}
   else if(i<9)o+=`<line x1="${x-5}" x2="${x+5}" y1="${top+H-3}" y2="${top+H-3}" stroke="${C.mute}" stroke-dasharray="2 2"/>`;
   o+=`<text x="${x}" y="${top+H+16}" text-anchor="middle" font-size="11" fill="${C.mute}">${MON[m][0]}</text>`}
  o+=`<text x="${L+4}" y="${top+30}" font-size="11.5" fill="${C.mute}">Your record starts on 26 June 2026</text>`;
  return svg(W,top+H+22,o)}
function grid28(){const W=C.w,n=14,g=4,s=(W-(n-1)*g)/n;let o='';const ds=days(D(8,28),D(9,24));
  ds.forEach((d,i)=>{const x=(i%n)*(s+g),y=Math.floor(i/n)*(s+g),on=(PAIN[key(d)]||0)>=7;
   o+=`<rect x="${x+.7}" y="${y+.7}" width="${s-1.4}" height="${s-1.4}" rx="${C.gridR||4}" fill="${on?C.ink:C.bg}" stroke="${on?C.ink:C.skinLine}" stroke-width="1.2"/>`;
   if(on)o+=`<path d="M${x+s*.3} ${y+s*.3}L${x+s*.7} ${y+s*.7}M${x+s*.7} ${y+s*.3}L${x+s*.3} ${y+s*.7}" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/>`});
  return svg(W,2*s+g,o)}
function months(){const W=C.w,H=70,top=16,bw=C.monthW||34;let o='';[['July',4,6],['August',4,7],['September',10,9]].forEach(([n,dn,w],i)=>{const x=W/6+i*W/3,h=dn/10*H;
  o+=`<rect x="${x-bw/2}" y="${top+H-h}" width="${bw}" height="${h}" rx="${C.barR+1}" fill="${C.docBar||col(w)}"/><text x="${x}" y="${top+H-h-5}" text-anchor="middle" font-size="13" font-weight="700" fill="${C.ink}">${dn} days</text><text x="${x}" y="${top+H+17}" text-anchor="middle" font-size="13" font-weight="600" fill="${C.ink}">${n}</text><text x="${x}" y="${top+H+33}" text-anchor="middle" font-size="12" fill="${C.mute}">highest ${w}/10</text>`});
  o+=`<line x1="0" x2="${W}" y1="${top+H}" y2="${top+H}" stroke="${C.ink}" stroke-width="1"/>`;return svg(W,top+H+38,o)}
function strips(){const W=C.w,L=78,Rt=58,ds=days(D(8,28),D(9,24)),s=(W-L-Rt)/28,rh=24;let o='';
  const rows=[['Pain',d=>PAIN[key(d)]?col(PAIN[key(d)]):null,'10 days'],['Bleeding',d=>bleed(d)?C.bleed:null,'6 days'],['Stopped me',d=>(PAIN[key(d)]||0)>=7?C.ink:null,'7 days'],['Medicines',d=>null,'not by day']];
  rows.forEach(([n,f,t],r)=>{const y=r*rh;o+=`<text x="0" y="${y+13}" font-size="12.5" font-weight="600" fill="${C.ink}">${n}</text><rect x="${L}" y="${y+2}" width="${28*s}" height="15" rx="3" fill="${r==3?'none':C.stripBg||'#EEEBE4'}" ${r==3?`stroke="${C.mute}" stroke-dasharray="2 3"`:''}/><text x="${W}" y="${y+13}" text-anchor="end" font-size="12.5" fill="${C.ink}" font-weight="${r==3?400:700}">${t}</text>`;
   ds.forEach((d,i)=>{const c=f(d);if(c){const hv=r==1&&bleed(d)==1;o+=`<rect x="${L+i*s+.5}" y="${y+(hv?7:2)}" width="${s-1}" height="${hv?10:15}" rx="1.500" fill="${c}"/>`}})});
  o+=`<text x="${L}" y="${4*rh+10}" font-size="11" fill="${C.mute}">28 Aug</text><text x="${L+28*s}" y="${4*rh+10}" text-anchor="end" font-size="11" fill="${C.mute}">24 Sep</text>`;return svg(W,4*rh+14,o)}
/* our own figure */
const HALF_ARM='M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z',HALF_LEG='M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.500 240 58.500 200 60 150L60 142Z',TORSO='M35 50Q60 43 85 50C87 70 80 88 79 104C78 120 87 130 86 148Q60 158 34 148C33 130 42 120 41 104C40 88 33 70 35 50Z';
function shapes(a){return`<ellipse cx="60" cy="21" rx="12.5" ry="14.500" ${a}/><rect x="54" y="32" width="12" height="16" ${a}/><path d="${TORSO}" ${a}/><path d="${HALF_ARM}" ${a}/><path d="${HALF_LEG}" ${a}/><g transform="translate(120 0) scale(-1 1)"><path d="${HALF_ARM}" ${a}/><path d="${HALF_LEG}" ${a}/></g>`}
function fig(back){let o=shapes(`fill="${C.skinLine}" stroke="${C.skinLine}" stroke-width="${C.figStroke||2.4}" stroke-linejoin="round"`)+shapes(`fill="${C.skin}"`);
  const l=`stroke="${C.skinLine}" stroke-width="1" fill="none" stroke-linecap="round" opacity=".8"`;
  if(back)o+=`<path d="M60 50V132M47 62Q52 72 48 82M73 62Q68 72 72 82M46 150Q53 156 60 150Q67 156 74 150" ${l}/>`;
  else o+=`<path d="M49 70Q54 74 59 70M61 70Q66 74 71 70M60 108v2M46 136Q60 150 74 136" ${l}/>`;return o}
const LEGS='<ellipse cx="46" cy="190" rx="8" ry="24"/><ellipse cx="74" cy="190" rx="8" ry="24"/>';
const ZF=[['shoulder','Shoulder tip','<circle cx="36" cy="54" r="5.500"/><circle cx="84" cy="54" r="5.500"/>'],['chest','Chest','<ellipse cx="60" cy="66" rx="14" ry="8"/>'],['upper','Upper tummy or bloating','<ellipse cx="60" cy="96" rx="14" ry="8.500"/>'],['tr','Lower tummy, your right','<circle cx="46.500" cy="118" r="6.800"/>'],['tc','Lower tummy, middle','<circle cx="60" cy="119" r="6.800"/>'],['tl','Lower tummy, your left','<circle cx="73.500" cy="118" r="6.800"/>'],['bladder','Bladder, low down','<ellipse cx="60" cy="132.500" rx="7" ry="4.800"/>'],['deep','Vagina or deep inside','<ellipse cx="60" cy="144" rx="6" ry="4.800"/>'],['legs','Thighs or legs',LEGS]];
const ZB=[['shoulder','Shoulder tip','<circle cx="36" cy="54" r="5.500"/><circle cx="84" cy="54" r="5.500"/>'],['lback','Lower back','<ellipse cx="60" cy="110" rx="17" ry="8.500"/>'],['hips','Hips','<ellipse cx="42" cy="130" rx="6" ry="8"/><ellipse cx="78" cy="130" rx="6" ry="8"/>'],['bottom','Bottom or back passage','<ellipse cx="60" cy="141" rx="11" ry="8"/>'],['legs','Thighs or legs',LEGS]];
const FIG2=/*FIG2*/{};let figN=0;
const CAP={front:['your right','Front','your left'],back:['your left','Back','your right'],cfront:['your right','Front','your left'],cback:['your left','Back','your right']};
function fig2(spec,passive){return'<div class="fig'+(passive?' passive':'')+'">'+spec.split(',').map(x=>{const [k,w]=x.split(':');figN++;const sv=FIG2[k].replace(/(pf1|pb1|f1|b1)-clip/g,'$1-clip'+figN).replace(/class="fig-zone ?"/g,passive?'class="fig-zone"':'class="zone fig-zone"');return`<figure class="fig-fig${k[0]=='c'?' fig-inset':''}" data-kind="${k}" style="width:${w}px">${sv}<figcaption><span>${CAP[k][0]}</span><b>${CAP[k][1]}</b><span>${CAP[k][2]}</span></figcaption></figure>`}).join('')+'</div>'}
function mapInput(w,on){return fig2('front:'+w+',back:'+w)}
function mapHeat(w,crop){return fig2('front:'+w+',back:'+w,true)}
function heatify(e,w,crop){const H={'tummy-right':[10,0],'tummy-middle':[10,1],'tummy-left':[10,0],legs:[4,1],'lower-back':[1,1],deep:[1,1]},sc=w/144,NS='http://www.w3.org/2000/svg';
  e.querySelectorAll('svg').forEach(sv=>{if(crop)sv.setAttribute('viewBox','28 72 144 300');sv.querySelectorAll('.fig-zone').forEach(z=>{const h=H[z.dataset.zone];if(!h){z.style.display='none';return}const n=h[0],v=n==10?9.5:n==4?7.5:3;z.style.setProperty('--zone',col(v));
   if(h[1])z.querySelectorAll('rect,circle').forEach(r=>{const t=document.createElementNS(NS,'text');const x=r.tagName=='rect'?+r.getAttribute('x')+r.getAttribute('width')/2:+r.getAttribute('cx'),y=r.tagName=='rect'?+r.getAttribute('y')+r.getAttribute('height')/2:+r.getAttribute('cy');const fs=12.5/sc;t.setAttribute('x',x);t.setAttribute('y',y+fs*.36);t.setAttribute('text-anchor','middle');t.setAttribute('class','fig-count');t.style.fontSize=fs+'px';t.style.fill=tcol(v);t.textContent=n;z.appendChild(t)})})})}
function ring(n,of,size,sw,label){const r=(size-sw)/2,c=size/2,gap=C.ringGap,circ=2*Math.PI*r,seg=circ/of-gap;let o='';
  for(let i=0;i<of;i++)o+=`<circle cx="${c}" cy="${c}" r="${r}" fill="none" stroke="${i<n?C.ringCol:C.ringIdle||C.line}" stroke-width="${sw}" stroke-linecap="${C.ringCap||'butt'}" stroke-dasharray="${seg} ${circ-seg}" stroke-dashoffset="${-(i*(seg+gap))}" transform="rotate(-90 ${c} ${c})"/>`;
  o+=`<text x="${c}" y="${c+(label?2:7)}" text-anchor="middle" font-size="${size*.26}" font-weight="${C.ringWeight||600}" fill="${C.ink}" style="font-family:${C.numFont||'inherit'}">${n}<tspan font-size="${size*.14}" font-weight="500"> of ${of}</tspan></text>`;
  if(label)o+=`<text x="${c}" y="${c+size*.17}" text-anchor="middle" font-size="11" fill="${C.mute}">${label}</text>`;return svg(size,size,o)}
const IC={sun:'<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.400 1.400M17 17l1.400 1.400M5.6 18.4L7 17M17 7l1.400-1.400"/>',bars:'<path d="M5 20v-6M12 20V5M19 20v-10"/>',doc:'<path d="M7 3h7l4 4v14H7zM14 3v4h4M10 12h5M10 16h5"/>',back:'<path d="M15 5l-7 7 7 7"/>',chev:'<path d="M9 5l7 7-7 7"/>',help:'<circle cx="12" cy="12" r="9"/><path d="M9.500 9.500a2.500 2.500 0 1 1 3.500 2.300c-.7.4-1 .9-1 1.700M12 17v.2"/>',lock:'<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',plus:'<path d="M12 5v14M5 12h14"/>',check:'<path d="M5 12.500l4.500 4.500L19 7.500"/>',drop:'<path d="M12 3c3 4 6 7 6 11a6 6 0 0 1-12 0c0-4 3-7 6-11z"/>',pdf:'<path d="M12 4v11M7.500 10.500L12 15l4.500-4.500M5 20h14"/>',print:'<path d="M7 9V4h10v5M7 17H5v-6h14v6h-2M7 14h10v6H7z"/>',share:'<path d="M12 15V4M8 8l4-4 4 4M6 12v8h12v-8"/>',phone:'<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/>',pill:'<rect x="3" y="9" width="18" height="6" rx="3" transform="rotate(-40 12 12)"/><path d="M9.700 9.200l4.600 5.600"/>',cal:'<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>',x:'<path d="M6 6l12 12M18 6L6 18"/>',book:'<path d="M5 4h9a4 4 0 0 1 4 4v12H9a4 4 0 0 1-4-4zM9 8h5"/>',pen:'<path d="M4 20l4-1L19 8l-3-3L5 16z"/>',tube:'<path d="M9 3h6M10 3v7l-5 9a1.500 1.500 0 0 0 1.300 2.200h11.400A1.500 1.500 0 0 0 19 19l-5-9V3M8 15h8"/>',body:'<circle cx="12" cy="5" r="2.200"/><path d="M12 8v7M7 10h10M12 15l-3 6M12 15l3 6"/>',chat:'<path d="M5 5h14v11H10l-5 4z"/>',link:'<path d="M10 14a4 4 0 0 0 5.700 0l3-3a4 4 0 0 0-5.700-5.700l-1 1M14 10a4 4 0 0 0-5.700 0l-3 3A4 4 0 0 0 11 18.700l1-1"/>',mic:'<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0 0 12 0M12 17v4"/>'};
const R={cal:r=>r=='4w'?cal4():cal3(),bars:r=>r=='4w'?bars4():r=='3m'?bars3():bars12(),grid:()=>grid28(),strips:()=>strips(),months:()=>months()};
const SENT={'4w':'Symptoms on <b>10 of the last 28 days</b>. 7 of those at 7 out of 10 or above.','3m':'Symptoms on <b>18 days since 26 June</b>. 10 of those at 7 out of 10 or above.','1y':'Your record starts on 26 June 2026. Symptoms on <b>18 days</b> so far. 10 of those at 7 out of 10 or above.'};
const WORD=v=>'out of 10';
function draw(root,range){root.querySelectorAll('[data-chart]').forEach(e=>{const f=R[e.dataset.chart];if(f)e.innerHTML=f(e.dataset.fixed||range||'4w')});root.querySelectorAll('[data-sent]').forEach(e=>e.innerHTML=SENT[range||'4w']);root.querySelectorAll('[data-for]').forEach(e=>e.hidden=!e.dataset.for.split(' ').includes(range||'4w'))}
window.Z={ZF,ZB,fig,fig2,col,tcol,ring,mapInput,mapHeat,svg,WORD,PAIN,mix};
document.querySelectorAll('i[data-ic]').forEach(e=>e.innerHTML=`<svg viewBox="0 0 24 24">${IC[e.dataset.ic]||''}</svg>`);
const SB='<span>9:41</span><span><svg viewBox="0 0 68 12" fill="currentColor"><rect x="0" y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.500" width="3" height="9.500" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/><path d="M24 4.500a8 8 0 0 1 11 0l-1.500 1.600a5.800 5.800 0 0 0-8 0zM26.700 7.300a4.200 4.200 0 0 1 5.600 0L29.500 10.300z"/><rect x="42" y=".5" width="22" height="11" rx="3.200" fill="none" stroke="currentColor" opacity=".45"/><rect x="43.800" y="2.300" width="18.400" height="7.400" rx="1.800"/><rect x="65.300" y="4" width="1.700" height="4" rx=".8" opacity=".5"/></svg></span>';
document.querySelectorAll('.ph').forEach((p,i)=>{const n=i+1,inner=p.innerHTML,tab=p.dataset.tab;
  const tabs=tab?`<nav class="tabs">${[['today','sun','Today'],['evidence','bars','Evidence'],['doctor','doc','Doctor']].map(([k,ic,l])=>`<button class="${k==tab?'on':''}"><i data-ic="${ic}"><svg viewBox="0 0 24 24">${IC[ic]}</svg></i><span>${l}</span></button>`).join('')}</nav>`:'';
  p.innerHTML=`<div class="screen"><div class="in"><div class="sb ${p.dataset.sb||''}">${SB}</div><div class="body">${inner}</div>${tab?'<div class="tabfade"></div>':''}${tabs}</div></div><div class="cap">${n} ${p.dataset.cap}</div>`;
  if(window.CFG&&CFG.pre)CFG.pre(p,n);
  p.querySelectorAll('[data-map]').forEach(e=>{const a=e.dataset.map.split(',');e.innerHTML=a[0]=='heat'?mapHeat(+a[1],a[2]=='crop'):mapInput(+a[1]);if(a[0]=='heat')heatify(e,+a[1],a[2]=='crop')});
  p.querySelectorAll('[data-closeup]').forEach(e=>{const w=e.dataset.closeup||300;e.innerHTML=`<div class="seg cu-seg"><button class="on" data-side="cfront">Front</button><button data-side="cback">Back</button></div><div class="cu">${fig2('cfront:'+w)}${fig2('cback:'+w)}</div>`;const f=e.querySelectorAll('.fig');f[1].hidden=true;const bs=e.querySelectorAll('[data-side]');bs.forEach((b,i)=>b.onclick=()=>{bs.forEach(x=>x.classList.toggle('on',x==b));f[0].hidden=i!=0;f[1].hidden=i!=1});if(/side=b/.test(location.search))bs[1].onclick()});
  p.querySelectorAll('[data-ring]').forEach(e=>{const a=e.dataset.ring.split(',');e.innerHTML=ring(+a[0],+a[1],+a[2],+a[3],a[4])});
  draw(p,'4w');
  p.querySelectorAll('[data-range]').forEach(b=>b.onclick=()=>{p.querySelectorAll('[data-range]').forEach(x=>x.classList.toggle('on',x==b));draw(p,b.dataset.range)});
  /* zones */
  const sel=new Set([...p.querySelectorAll('.zone.on')].map(z=>z.dataset.zone));(p.dataset.zon||'').split(',').filter(Boolean).forEach(x=>sel.add(x));
  const zs=()=>{const on=[...sel];p.querySelectorAll('.zone').forEach(z=>z.classList.toggle('on',sel.has(z.dataset.zone)));p.querySelectorAll('[data-zchip]').forEach(c=>c.classList.toggle('on',sel.has(c.dataset.zchip)));p.querySelectorAll('[data-zsum]').forEach(e=>e.textContent=on.length?on.length+(on.length==1?' place chosen':' places chosen'):'Nothing chosen yet');if(window.CFG&&CFG.onZones)CFG.onZones(p,on)};
  const tog=id=>{sel.has(id)?sel.delete(id):sel.add(id);zs()};
  p.querySelectorAll('.zone').forEach(z=>z.onclick=()=>tog(z.dataset.zone));p.querySelectorAll('[data-zchip]').forEach(c=>c.onclick=()=>tog(c.dataset.zchip));if(p.querySelector('.zone,[data-zchip]'))zs();
  /* single / multi choice */
  p.querySelectorAll('[data-group]').forEach(g=>g.querySelectorAll('.opt').forEach(o=>o.onclick=()=>{if(g.dataset.group=='one')g.querySelectorAll('.opt').forEach(x=>x.classList.remove('on'));o.classList.toggle('on',g.dataset.group=='one'?true:!o.classList.contains('on'))}));
  p.querySelectorAll('.tick').forEach(t=>t.onclick=()=>t.classList.toggle('on'));
  p.querySelectorAll('.switch').forEach(t=>{const c=t.closest('.sec'),row=c?(c.querySelector('.sh')||c):t;row.setAttribute('role','switch');row.onclick=()=>{t.classList.toggle('off');if(c)c.classList.toggle('offsec',t.classList.contains('off'))}});
  /* pain */
  let val=null;const setv=v=>{val=Math.max(0,Math.min(10,v));p.querySelectorAll('[data-v]').forEach(b=>b.classList.toggle('on',+b.dataset.v==val));p.querySelectorAll('[data-painout]').forEach(e=>e.textContent=val);p.querySelectorAll('[data-painword]').forEach(e=>e.textContent=WORD(val));p.querySelectorAll('[data-save]').forEach(b=>{b.disabled=false;b.classList.remove('dis');b.textContent=b.dataset.save||'Save'});p.querySelectorAll('[data-saved]').forEach(e=>e.hidden=true);if(window.CFG&&CFG.onPain)CFG.onPain(p,val)};
  p.querySelectorAll('[data-v]').forEach(b=>b.onclick=()=>setv(+b.dataset.v));p.querySelectorAll('[data-step]').forEach(b=>b.onclick=()=>setv((val==null?5:val)+(+b.dataset.step)));
  p.querySelectorAll('[data-save]').forEach(b=>b.onclick=()=>{if(b.disabled)return;b.textContent='Saved';p.querySelectorAll('[data-saved]').forEach(e=>e.hidden=false)});
  if(window.CFG&&CFG.init)CFG.init(p,n);
});
if(/long/.test(location.search))document.body.classList.add('long');const m=location.search.match(/only=(\d)/);if(m){document.body.classList.add('only');const p=document.querySelectorAll('.ph')[m[1]-1];if(p)p.classList.add('show')}
})();
