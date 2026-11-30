const Z=(()=>{
const D=s=>{const[a,b,c]=s.split('-').map(Number);return new Date(a,b-1,c)};
const dd=(a,b)=>Math.round((b-a)/864e5);
const MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
const entries=[['2026-07-08',4],['2026-07-19',6],['2026-07-25',5],['2026-07-31',5],['2026-08-09',7],['2026-08-16',7],['2026-08-22',7],['2026-08-24',5],['2026-09-02',8],['2026-09-07',6],['2026-09-11',6],['2026-09-13',8],['2026-09-15',6],['2026-09-17',9],['2026-09-19',7],['2026-09-21',8],['2026-09-23',8],['2026-09-24',9]].map(([s,n])=>({d:D(s),n}));
const bleeds=[['2026-06-26','2026-07-02'],['2026-07-24','2026-07-29'],['2026-08-21','2026-08-26'],['2026-09-18','2026-09-23']].map(([a,b])=>({a:D(a),b:D(b)}));
const bleedOn=dt=>{for(const b of bleeds){if(dt>=b.a&&dt<=b.b){const k=dd(b.a,dt);return(k==1||k==2)?2:1}}return 0};
const entryOn=dt=>entries.find(e=>+e.d==+dt);
let T={};
const pc=n=>n>=7?T.pain[2]:n>=4?T.pain[1]:T.pain[0];
const drop=(x,y,s,fill,stroke)=>`<path transform="translate(${x} ${y}) scale(${s})" d="M0 -6.5C3 -2.5 5 .6 5 3.2A5 5 0 0 1 -5 3.2C-5 .6 -3 -2.5 0 -6.5Z" fill="${fill}" stroke="${stroke||'none'}" stroke-width="1.4"/>`;
const tx=(x,y,t,o={})=>`<text x="${x}" y="${y}" text-anchor="${o.a||'middle'}" font-size="${o.s||12}" font-weight="${o.w||500}" fill="${o.f||T.mute}" font-family='${o.ff||T.font}'>${t}</text>`;
function shape(x,y,r,fill,stroke){
  if(T.dot=='square')return `<rect x="${x-r}" y="${y-r}" width="${2*r}" height="${2*r}" rx="${T.dotR||8}" fill="${fill}" ${stroke?`stroke="${stroke}" stroke-width="2"`:''}/>`;
  return `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${stroke?`stroke="${stroke}" stroke-width="2"`:''}/>`;
}
function cal(W=326){
  const cw=W/7,ch=72;let s=`<svg viewBox="0 0 ${W} ${ch*4+20}" width="${W}" role="img" aria-label="Calendar of the last 28 days. Each number is your pain from 0 to 10. A drop marks a bleeding day.">`;
  ['Fri','Sat','Sun','Mon','Tue','Wed','Thu'].forEach((w,i)=>s+=tx(cw*i+cw/2,11,w));
  for(let i=0;i<28;i++){const dt=new Date(2026,7,28+i),x=(i%7)*cw+cw/2,y=20+Math.floor(i/7)*ch+38,e=entryOn(dt),b=bleedOn(dt),r=17;
    s+=tx(x,y-23,dt.getDate()+((i==0||dt.getDate()==1)?' '+MON[dt.getMonth()]:''),{s:12,f:T.mute});
    if(e){const c=pc(e.n);s+=shape(x,y,r,c.bg,i==27?T.ink:null)+tx(x,y+5.5,e.n,{s:16,w:700,f:c.fg,ff:T.num})}
    else s+=shape(x,y,r,T.empty,null)+(i==27?'':'');
    if(b){s+=drop(x,y+26,.82,b==2?T.bleed:'#fff',T.bleed)}
  }
  return s+'</svg>';
}
function bars(W=326){
  const L=24,step=(W-L)/28,y0=126,H=176;let s=`<svg viewBox="0 0 ${W} ${H}" width="${W}" role="img" aria-label="Pain bars for the last 28 days with bleeding days underneath">`;
  [0,5,10].forEach(v=>{s+=`<line x1="${L}" x2="${W}" y1="${y0-v*10}" y2="${y0-v*10}" stroke="${T.grid}" stroke-width="1"/>`+tx(L-6,y0-v*10+4,v,{a:'end'})});
  for(let i=0;i<28;i++){const dt=new Date(2026,7,28+i),x=L+i*step+step/2,e=entryOn(dt),b=bleedOn(dt),bw=Math.min(step-3,9);
    if(e){const c=pc(e.n);s+=`<rect x="${x-bw/2}" y="${y0-e.n*10}" width="${bw}" height="${e.n*10}" rx="${T.barR}" fill="${c.bar||c.bg}"/>`+tx(x,y0-e.n*10-4,e.n,{s:12,w:700,f:T.ink,ff:T.num})}
    else s+=`<circle cx="${x}" cy="${y0}" r="1.3" fill="${T.mute}"/>`;
    if(b)s+=drop(x,y0+15,b==2?1.05:.8,b==2?T.bleed:'#fff',T.bleed);
  }
  [[0,'28 Aug','start'],[7,'4 Sep','middle'],[14,'11 Sep','middle'],[21,'18 Sep','middle'],[27,'24 Sep','end']].forEach(([i,l,a])=>s+=tx(a=='start'?L:a=='end'?W:L+i*step+step/2,y0+42,l,{a}));
  return s+'</svg>';
}
function months(W=326){
  const m=[['July',4,6],['August',4,7],['September',10,9]],H=168,y0=124,cw=W/3;let s=`<svg viewBox="0 0 ${W} ${H}" width="${W}" role="img" aria-label="Days with symptoms in each month">`;
  s+=`<line x1="0" x2="${W}" y1="${y0}" y2="${y0}" stroke="${T.grid}"/>`;
  m.forEach(([n,d,w],i)=>{const x=cw*i+cw/2,h=d*9.5,bw=T.monthW||54;
    s+=`<rect x="${x-bw/2}" y="${y0-h}" width="${bw}" height="${h}" rx="${Math.min(T.barR*2.4,12)}" fill="${T.count}"/>`+tx(x,y0-h-7,d+' days',{s:14,w:700,f:T.ink,ff:T.num})+tx(x,y0+18,n,{s:13,w:600,f:T.ink})+tx(x,y0+34,'highest '+w+' of 10',{s:12.5})});
  return s+'</svg>';
}
function cycles(W=326){
  const x0=52,cw=7,rows=[],H=4*36+26;let s=`<svg viewBox="0 0 ${W} ${H}" width="${W}" role="img" aria-label="Each period cycle as a row: bleeding days and days with symptoms">`;
  s+=tx(x0,10,'Day 1',{a:'start'})+tx(x0+14*cw,10,'14')+tx(x0+28*cw,10,'28',{a:'end'});
  bleeds.forEach((b,r)=>{const y=22+r*36,es=entries.filter(e=>dd(b.a,e.d)>=0&&dd(b.a,e.d)<28),len=Math.min(28,dd(b.a,D('2026-09-24'))+1);
    s+=tx(0,y+13,b.a.getDate()+' '+MON[b.a.getMonth()],{a:'start',s:12,w:600,f:T.ink});
    s+=`<rect x="${x0}" y="${y}" width="${len*cw}" height="18" rx="${T.barR}" fill="${T.empty}"/>`;
    const bl=dd(b.a,b.b)+1;s+=`<rect x="${x0}" y="${y+13}" width="${bl*cw}" height="5" rx="2" fill="${T.bleed}"/>`+drop(x0-7,y+12,.62,T.bleed);
    es.forEach(e=>{const c=pc(e.n);s+=`<rect x="${x0+dd(b.a,e.d)*cw+1}" y="${y}" width="${cw-2}" height="12" rx="2" fill="${c.bar||c.bg}"/>`});
    s+=tx(W,y+13,es.length+' days · highest '+Math.max(...es.map(e=>e.n)),{a:'end',s:12,w:600,f:T.ink,ff:T.num});
  });
  return s+'</svg>';
}
let uid=0;
function body(o={}){
  const pick=o.mode!='count',sel=o.sel||[];
  const P=['<ellipse cx="60" cy="21" rx="12.5" ry="14.5"/>','<rect x="54" y="32" width="12" height="16"/>','<path d="M35 50Q60 43 85 50C87 70 80 88 79 104C78 120 87 130 86 148Q60 158 34 148C33 130 42 120 41 104C40 88 33 70 35 50Z"/>'];
  const L='<path d="M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z"/><path d="M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.5 240 58.5 200 60 150L60 142Z"/>';
  const all=P.join('')+L+`<g transform="translate(120 0) scale(-1 1)">${L}</g>`;
  const sil=d=>`<g fill="var(--bline)" stroke="var(--bline)" stroke-width="1.6" stroke-linejoin="round">${all}</g><g fill="var(--body)">${all}</g><path d="${d}" fill="none" stroke="var(--bline)" stroke-width="1" stroke-linecap="round" opacity=".8"/>`;
  const dF='M49 70Q54 74 59 70M61 70Q66 74 71 70M60 108v2M46 136Q60 150 74 136',dB='M60 50V132M47 62Q52 72 48 82M73 62Q68 72 72 82M46 150Q53 156 60 150Q67 156 74 150';
  const e=(cx,cy,rx,ry)=>`<ellipse class="zs" cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry||rx}"/>`;
  const zn=(z,lab,cx,cy,...sh)=>`<g class="zn${sel.includes(z)?' on':''}" data-z="${z}" role="button" aria-label="${lab}"><title>${lab}</title>${sh.join('')}<path class="ck" d="M${cx-3.2} ${cy}l2.3 2.5 4.4-5.2"/></g>`;
  const lg=e(46,190,8,24)+e(74,190,8,24);
  let f,b,W=270;
  if(pick){
    f=zn('shoulder','Shoulder tip',36,54,e(36,54,5.5),e(84,54,5.5))+zn('chest','Chest',60,66,e(60,66,14,8))+zn('upper','Upper tummy or bloating',60,96,e(60,96,14,8.5))+zn('tr','Lower tummy, your right',46.5,118,e(46.5,118,6.8))+zn('tc','Lower tummy, middle',60,119,e(60,119,6.8))+zn('tl','Lower tummy, your left',73.5,118,e(73.5,118,6.8))+zn('bladder','Bladder, low down',60,132.5,e(60,132.5,7,4.8))+zn('deep','Vagina or deep inside',60,144,e(60,144,6,4.8))+zn('legs','Thighs or legs',46,190,lg);
    b=zn('shoulder','Shoulder tip',36,54,e(36,54,5.5),e(84,54,5.5))+zn('back','Lower back',60,110,e(60,110,17,8.5))+zn('hips','Hips',42,130,e(42,130,6,8),e(78,130,6,8))+zn('bottom','Bottom or back passage',60,141,e(60,141,11,8))+zn('legs','Thighs or legs',46,190,lg);
  }else{
    W=316;
    const h=(sh,op)=>`<g fill="var(--zon)" opacity="${op}">${sh}</g>`;
    const lb=(x1,y,n)=>`<path d="M${x1} ${y}H104" stroke="${T.ink}" stroke-width="1" fill="none"/><circle cx="${x1}" cy="${y}" r="1.8" fill="${T.ink}"/><text x="107" y="${y+4.5}" font-size="14" font-weight="700" fill="${T.ink}" font-family='${T.num}'>${n}<tspan font-size="12.5" font-weight="500" fill="${T.mute}" font-family='${T.font}'> ${n==1?'day':'days'}</tspan></text>`;
    f=h(e(46.5,118,6.8).replace('class="zs"','')+e(60,119,6.8)+e(73.5,118,6.8),1)+h(lg,.55)+lb(80,118,10)+lb(82,190,4);
    b=h(e(60,110,17,8.5),.32)+h(e(60,141,11,8),.32)+lb(77,110,1)+lb(71,141,1);
    f=f.replace(/class="zs"/g,'');b=b.replace(/class="zs"/g,'');
  }
  const bx=pick?145:158;
  const lab=(x,t)=>`<text x="${x}" y="290" text-anchor="middle" font-size="12.5" font-weight="600" fill="${T.mute}" font-family='${T.font}'>${t}</text>`;
  const lr=pick?`<text x="0" y="40" font-size="9" fill="${T.mute}" font-family='${T.font}'>your right</text><text x="120" y="40" text-anchor="end" font-size="9" fill="${T.mute}" font-family='${T.font}'>your left</text>`:'';
  return `<svg viewBox="0 0 ${W} 294" width="${o.w||340}" role="img" aria-label="Body map, front and back"><g transform="translate(5 0)">${sil(dF)}${f}${lr}</g><g transform="translate(${bx} 0)">${sil(dB)}${b}</g>${lab(65,'Front')}${lab(bx+60,'Back')}</svg>`;
}
function stopped(W=326){
  const cw=W/14;let s=`<svg viewBox="0 0 ${W} ${cw*2+2}" width="${W}" role="img" aria-label="7 of 28 days: pain stopped you doing something">`;
  for(let i=0;i<28;i++){const x=(i%14)*cw+cw/2,y=Math.floor(i/14)*cw+cw/2+1,r=cw/2-3;
    s+=i<7?shape(x,y,r,T.ink)+`<path d="M${x-3.5} ${y}h7" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>`:shape(x,y,r-1,'none',T.grid2||T.mute)}
  return s+'</svg>';
}
function ring(n,tot,size,on,off,sw=9,label){
  const r=(size-sw)/2,c=2*Math.PI*r,seg=c/tot,gap=4;let s=`<svg viewBox="0 0 ${size} ${size}" width="${size}" height="${size}" role="img" aria-label="${n} of ${tot} parts of your record filled">`;
  for(let i=0;i<tot;i++)s+=`<circle cx="${size/2}" cy="${size/2}" r="${r}" fill="none" stroke="${i<n?on:off}" stroke-width="${sw}" stroke-dasharray="${seg-gap} ${c-seg+gap}" stroke-dashoffset="${-i*seg}" transform="rotate(-90 ${size/2} ${size/2})" stroke-linecap="butt"/>`;
  s+=`<text x="${size/2}" y="${size/2+2}" text-anchor="middle" font-size="${size*.3}" font-weight="700" fill="${T.ink}" font-family='${T.num}'>${n}</text><text x="${size/2}" y="${size/2+size*.2}" text-anchor="middle" font-size="${Math.max(12.5,size*.14)}" fill="${T.mute}" font-family='${T.font}'>of ${tot}</text>`;
  return s+'</svg>';
}
const IC={
 today:'<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2.5M12 19v2.5M2.5 12H5M19 12h2.5M5.3 5.3l1.8 1.8M16.9 16.9l1.8 1.8M5.3 18.7l1.8-1.8M16.9 7.1l1.8-1.8"/>',
 evidence:'<path d="M5 20v-6M12 20V5M19 20v-9"/>',
 doctor:'<path d="M7 3h7l4 4v14H7z"/><path d="M14 3v4h4M10 12h5M10 16h5"/>',
 back:'<path d="M15 5l-7 7 7 7"/>',chev:'<path d="M9 5l7 7-7 7"/>',plus:'<path d="M12 5v14M5 12h14"/>',check:'<path d="M5 12.5l4.5 4.5L19 7.5"/>',
 lock:'<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
 flask:'<path d="M9 3h6M10 3v6l-5 9a2 2 0 0 0 2 3h10a2 2 0 0 0 2-3l-5-9V3M7.5 15h9"/>',
 pill:'<rect x="3" y="8.5" width="18" height="7" rx="3.5" transform="rotate(-35 12 12)"/><path d="M9.5 8.2l5 7.4"/>',
 cal:'<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M8 3v4M16 3v4"/>',
 drop:'<path d="M12 3c3.5 4.5 6 7.6 6 11a6 6 0 0 1-12 0c0-3.4 2.5-6.500 6-11z"/>',
 pdf:'<path d="M12 4v11M7.5 11l4.500 4.500L16.500 11M5 20h14"/>',print:'<path d="M7 9V4h10v5M7 17H5a1 1 0 0 1-1-1v-6h16v6a1 1 0 0 1-1 1h-2M7 14h10v6H7z"/>',share:'<path d="M12 15V4M8 7.500l4-4 4 4M6 12v7a1 1 0 0 0 1 1h10a1 1 0 0 0 1-1v-7"/>',phone:'<rect x="7" y="3" width="10" height="18" rx="2.500"/><path d="M11 18h2"/>',
 book:'<path d="M5 4h6a2 2 0 0 1 2 2v14a2 2 0 0 0-2-2H5zM19 4h-4a2 2 0 0 0-2 2v14a2 2 0 0 1 2-2h4z"/>',
 q:'<circle cx="12" cy="12" r="9"/><path d="M9.500 9.500a2.500 2.500 0 1 1 3.500 2.300c-.7.400-1 .900-1 1.700M12 17h.01"/>',
 body:'<circle cx="12" cy="5" r="2.500"/><path d="M7 10h10M12 10v5M9 21l3-6 3 6"/>',
 cramp:'<path d="M3 15l4.5-7 4.5 7 4.5-7 4.5 7"/>',tired:'<rect x="3" y="8" width="16" height="8" rx="2.5"/><path d="M22 11v2M6.5 11v2"/>',bloat:'<circle cx="12" cy="12" r="4.5"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3"/>',toilet:'<path d="M7 3v8M5 11h14a7 7 0 0 1-14 0M9.5 17.5L9 21h6l-.5-3.5"/>',sick:'<circle cx="12" cy="12" r="9"/><path d="M8 15.5q2-2 4 0t4 0M9 9.5h.01M15 9.5h.01"/>',fine:'<circle cx="12" cy="12" r="9"/><path d="M8 14q4 3.5 8 0M9 9.5h.01M15 9.5h.01"/>',drops:'<path d="M8 5c2.5 3.300 4 5.300 4 7.500a4 4 0 0 1-8 0c0-2.200 1.500-4.200 4-7.500zM17 11c1.800 2.300 3 3.800 3 5.500a3 3 0 0 1-6 0c0-1.700 1.200-3.200 3-5.500z"/>',
 s_cramp:'<circle cx="12" cy="12" r="9.5" fill="currentColor" fill-opacity=".2" stroke="none"/><path d="M5 14.500l3.500-5 3.500 5 3.500-5 3.500 5"/>',
 s_tired:'<rect x="3" y="7.500" width="16" height="9" rx="2.500" fill="currentColor" fill-opacity=".2"/><path d="M22 11v2"/><rect x="5.500" y="10" width="3" height="4" rx="1" fill="currentColor" stroke="none"/>',
 s_bloat:'<circle cx="12" cy="12" r="5.500" fill="currentColor" fill-opacity=".22"/><path d="M12 2.500v2.500M12 19v2.500M2.500 12H5M19 12h2.500M5.300 5.300L7 7M17 17l1.700 1.700M5.300 18.700L7 17M17 7l1.700-1.700"/>',
 s_sick:'<circle cx="12" cy="12" r="9" fill="currentColor" fill-opacity=".2"/><path d="M8 15.500q2-2 4 0t4 0M9 9.500h.01M15 9.500h.01"/>',
 s_pee:'<path d="M12 3c3.500 4.500 6 7.600 6 11a6 6 0 0 1-12 0c0-3.400 2.500-6.500 6-11z" fill="currentColor" fill-opacity=".2"/><path d="M9.500 14.500a2.500 2.500 0 0 0 2.500 2.500"/>',
 s_poo:'<path d="M5 11h14a7 7 0 0 1-14 0z" fill="currentColor" fill-opacity=".2"/><path d="M7 3.500V11M9.500 17.500L9 21h6l-.5-3.500"/>',
 s_heavy:'<path d="M8 5c2.500 3.300 4 5.300 4 7.500a4 4 0 0 1-8 0c0-2.200 1.500-4.200 4-7.500z" fill="currentColor" fill-opacity=".28"/><path d="M17 11c1.800 2.300 3 3.800 3 5.500a3 3 0 0 1-6 0c0-1.700 1.200-3.200 3-5.500z" fill="currentColor" fill-opacity=".28"/>',
 s_fine:'<circle cx="12" cy="12" r="9" fill="currentColor" fill-opacity=".2"/><path d="M8 14q4 3.500 8 0M9 9.500h.01M15 9.500h.01"/>',
 info:'<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.500h.01"/>',mic:'<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0 0 12 0M12 17v4"/>'
};
const ico=(k,sz=24,sw=1.9)=>`<svg viewBox="0 0 24 24" width="${sz}" height="${sz}" fill="none" stroke="currentColor" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${IC[k]}</svg>`;
const sbHTML=`<span>9:41</span><span style="display:flex;gap:6px;align-items:center"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="currentColor"/><rect x="5" y="5.500" width="3" height="6.500" rx="1" fill="currentColor"/><rect x="10" y="3" width="3" height="9" rx="1" fill="currentColor"/><rect x="15" y="0" width="3" height="12" rx="1" fill="currentColor"/></svg><svg width="26" height="12" viewBox="0 0 26 12"><rect x=".5" y=".5" width="22" height="11" rx="3.500" fill="none" stroke="currentColor" opacity=".45"/><rect x="2" y="2" width="19" height="8" rx="2" fill="currentColor"/><rect x="24" y="4" width="2" height="4" rx="1" fill="currentColor" opacity=".5"/></svg></span>`;
function tabs(a){return ['today','evidence','doctor'].map(k=>`<a class="tab${k==a?' on':''}" ${k==a?'aria-current="page"':''}>${ico(k,24)}<span>${k[0].toUpperCase()+k.slice(1)}</span></a>`).join('')}
function init(theme){
  T=theme;
  const q=new URLSearchParams(location.search),only=q.get('only');
  if(only){document.body.classList.add('only');if(q.get('full'))document.body.classList.add('full');document.querySelectorAll('.pw')[only-1]?.classList.add('show')}
  document.querySelectorAll('.pw').forEach((p,i)=>{const sc=p.querySelector('.screen');const sb=document.createElement('div');sb.className='sb'+(p.dataset.sb?' '+p.dataset.sb:'');sb.innerHTML=sbHTML;sc.prepend(sb)});
  document.querySelectorAll('[data-tabs]').forEach(n=>{n.innerHTML=tabs(n.dataset.tabs);n.insertAdjacentHTML('beforebegin','<div class="tscrim"></div>')});
  document.querySelectorAll('[data-ico]').forEach(n=>n.innerHTML=ico(n.dataset.ico,+n.dataset.sz||24,+n.dataset.sw||1.9)+n.innerHTML);
  document.querySelectorAll('[data-chart]').forEach(n=>{const k=n.dataset.chart,w=+n.dataset.w||326;n.innerHTML={cal:()=>cal(w),bars:()=>bars(w),months:()=>months(w),cycles:()=>cycles(w),stopped:()=>stopped(w),bodycount:()=>body({mode:'count',w}),bodypick:()=>body({w,sel:(n.dataset.sel||'').split(',')})}[k]()});
  document.querySelectorAll('.fig-zone[data-z="tc"]').forEach(x=>{x.classList.add('on');x.setAttribute('aria-pressed','true')});
  document.addEventListener('click',e=>{
    const z=e.target.closest('[data-z]');if(z){const on=!z.classList.contains('on');document.querySelectorAll(`[data-z="${z.dataset.z}"]`).forEach(x=>{x.classList.toggle('on',on);if(x.hasAttribute('aria-pressed'))x.setAttribute('aria-pressed',on)});window.onZones&&window.onZones()}
    const r=e.target.closest('[data-range]');if(r){r.parentNode.querySelectorAll('[data-range]').forEach(x=>{x.classList.toggle('on',x==r);x.setAttribute('aria-pressed',x==r)});setRange(r.dataset.range)}
    const bv=e.target.closest('[data-bv]');if(bv){const m=bv.closest('.bm');m.dataset.view=bv.dataset.bv;m.querySelectorAll('[data-bv]').forEach(x=>{x.classList.toggle('on',x==bv);x.setAttribute('aria-pressed',x==bv)})}
    const tg=e.target.closest('[role=switch]');if(tg){const v=tg.getAttribute('aria-checked')!='true';tg.setAttribute('aria-checked',v);tg.closest('.sec')?.classList.toggle('off',!v)}
    const cb=e.target.closest('[role=checkbox],[role=radio]');if(cb){if(cb.getAttribute('role')=='radio'){cb.parentNode.querySelectorAll('[role=radio]').forEach(x=>x.setAttribute('aria-checked',x==cb));window.onRadio&&window.onRadio(cb)}else cb.setAttribute('aria-checked',cb.getAttribute('aria-checked')!='true')}
  });
}
function setRange(r){
  const long=r!='4w';
  document.querySelectorAll('[data-r]').forEach(n=>n.hidden=(n.dataset.r=='4w')==long);
  document.querySelectorAll('[data-rt]').forEach(n=>n.textContent=r=='1y'?n.dataset.y:r=='3m'?n.dataset.m:n.dataset.w);
}
const words=['No pain','Very mild','Mild','Mild','Moderate','Moderate','Moderate','Strong','Strong','Very strong','Worst pain'];
return{init,ico,ring,body,cal,bars,months,cycles,stopped,pc,words,get T(){return T}};
})();
