const K=(()=>{
const PAIN={'9-2':8,'9-7':6,'9-11':6,'9-13':8,'9-15':6,'9-17':9,'9-19':7,'9-21':8,'9-23':8,'9-24':9};
const days=[];for(let i=0;i<28;i++){const d=new Date(2026,7,28+i);const k=(d.getMonth()+1)+'-'+d.getDate();
 const bl=d.getMonth()==8&&d.getDate()>=18&&d.getDate()<=23;
 days.push({d:d.getDate(),m:d.getMonth(),dow:d.getDay(),pain:PAIN[k]||0,bleed:bl,heavy:bl&&(d.getDate()==19||d.getDate()==20)})}
const band=v=>v>=9?'p-d':v>=7?'p-c':v>=4?'p-b':v>=1?'p-a':'p-0';
const SH={
 drop:(f)=>`<svg viewBox="0 0 12 14" class="bl ${f?'hv':''}"><path d="M6 1 C8.5 4.5 10.5 6.8 10.5 9.2 A4.5 4.5 0 0 1 1.5 9.2 C1.5 6.8 3.5 4.5 6 1Z"/></svg>`,
 moon:(f)=>`<svg viewBox="0 0 14 14" class="bl ${f?'hv':''}"><path d="M9.5 1.5 A6 6 0 1 0 12.5 9.5 A5 5 0 0 1 9.5 1.5Z"/></svg>`,
 diamond:(f)=>`<svg viewBox="0 0 12 12" class="bl ${f?'hv':''}"><path d="M6 1 L11 6 L6 11 L1 6Z"/></svg>`};
function calendar(shape){const h=['F','S','S','M','T','W','T'];let s='<div class="cal">'+h.map(x=>`<div class="cal-h">${x}</div>`).join('');
 days.forEach(x=>{const lab=(x.d==1||x===days[0])?x.d+(x.m==7?' Aug':' Sep'):x.d;
  s+=`<button class="cal-c${x.pain?' has':''}${x.bleed?' ble':''}" aria-label="${x.d} ${x.m==7?'August':'September'}${x.pain?', pain '+x.pain:''}${x.bleed?', period':''}"><span class="cal-d">${lab}</span>`+
  (x.pain?`<span class="dot ${band(x.pain)}">${x.pain}</span>`:`<span class="dot p-0"></span>`)+(x.bleed?SH[shape](x.heavy):'<span class="bl-sp"></span>')+'</button>'});
 return s+'</div>'}
function painBars(shape,o={}){const W=o.w||334,H=150,L=22,sl=(W-L)/28,top=18,base=112;let s=`<svg viewBox="0 0 ${W} ${H}" class="pb" role="img" aria-label="Pain by day with period days underneath">`;
 [0,5,10].forEach(v=>{const y=base-(base-top)*v/10;s+=`<line x1="${L}" x2="${W}" y1="${y}" y2="${y}" class="pb-g"/><text x="${L-5}" y="${y+4}" text-anchor="end" class="pb-t">${v}</text>`});
 days.forEach((x,i)=>{const cx=L+sl*i+sl/2;if(x.pain){const h=(base-top)*x.pain/10;s+=`<rect x="${cx-sl*.38}" y="${base-h}" width="${sl*.76}" height="${h}" rx="${o.rx??3}" class="${band(x.pain)}"/><text x="${cx}" y="${base-h-4}" text-anchor="middle" class="pb-v">${x.pain}</text>`}
  if(x.bleed){s+=`<g transform="translate(${cx-5} ${base+6})"><g class="pb-bl${x.heavy?' hv':''}">${SH[shape](x.heavy).replace('<svg','<svg width="10" height="12"')}</g></g>`}});
 s+=`<text x="${L}" y="${H-4}" class="pb-t">28 Aug</text><text x="${L+sl*14}" y="${H-4}" class="pb-t" text-anchor="middle">11 Sep</text><text x="${L+sl*21.5}" y="${H-4}" class="pb-t" text-anchor="middle">18 Sep</text><text x="${W}" y="${H-4}" class="pb-t" text-anchor="end">24 Sep</text>`;
 return s+'</svg>'}
function stopped(){let s='<div class="stp">';days.forEach(x=>{s+=`<i class="${x.pain>=7?'on':''}"></i>`});return s+'</div>'}
const FIG='<ellipse class="bm-o" cx="60" cy="21" rx="12.5" ry="14.5"/><rect class="bm-o" x="54" y="32" width="12" height="16"/><path class="bm-o" d="M35 50Q60 43 85 50C87 70 80 88 79 104C78 120 87 130 86 148Q60 158 34 148C33 130 42 120 41 104C40 88 33 70 35 50Z"/><path class="bm-o" d="M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z"/><path class="bm-o" d="M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.5 240 58.5 200 60 150L60 142Z"/><g transform="translate(120 0) scale(-1 1)"><path class="bm-o" d="M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z"/><path class="bm-o" d="M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.5 240 58.5 200 60 150L60 142Z"/></g><g class="bm-fig"><ellipse class="bm-f" cx="60" cy="21" rx="12.5" ry="14.5"/><rect class="bm-f" x="54" y="32" width="12" height="16"/><path class="bm-f" d="M35 50Q60 43 85 50C87 70 80 88 79 104C78 120 87 130 86 148Q60 158 34 148C33 130 42 120 41 104C40 88 33 70 35 50Z"/><path class="bm-f" d="M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z"/><path class="bm-f" d="M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.5 240 58.5 200 60 150L60 142Z"/><g transform="translate(120 0) scale(-1 1)"><path class="bm-f" d="M35 50C25 51 21 60 21 73L17 128C16 141 27 142 28.5 131L37 80Z"/><path class="bm-f" d="M34 142C32 170 37 196 39.5 214C41 232 42 250 43 265C44 274 55.5 274 55.5 265C56.5 240 58.5 200 60 150L60 142Z"/></g></g>';
const DT={front:'M49 70Q54 74 59 70M61 70Q66 74 71 70M60 108v2M46 136Q60 150 74 136',back:'M60 50V132M47 62Q52 72 48 82M73 62Q68 72 72 82M46 150Q53 156 60 150Q67 156 74 150'};
const LEG='<ellipse cx="46" cy="190" rx="8.5" ry="24"/><ellipse cx="74" cy="190" rx="8.5" ry="24"/>',SHO='<circle cx="36" cy="54" r="5.5"/><circle cx="84" cy="54" r="5.5"/>';
const ZF=[['chest','Chest or shoulder',SHO+'<ellipse cx="60" cy="66" rx="14" ry="8"/>',60,70],
 ['upper','Upper tummy','<ellipse cx="60" cy="96" rx="14" ry="8.5"/>',60,100],
 ['tummy_r','Lower tummy, your right','<circle cx="46.5" cy="118" r="6.8"/>',46.5,122],
 ['tummy','Lower tummy, middle','<circle cx="60" cy="119" r="6.8"/>',60,123],
 ['tummy_l','Lower tummy, your left','<circle cx="73.5" cy="118" r="6.8"/>',73.5,122],
 ['bladder','Bladder','<ellipse cx="60" cy="132.5" rx="7" ry="4.8"/>',60,136],
 ['deep','Deep inside','<ellipse cx="60" cy="144" rx="6" ry="4.8"/>',60,148],
 ['legs','Legs',LEG,46,194]];
const ZB=[['chest','Chest or shoulder',SHO,60,58],
 ['back','Lower back','<ellipse cx="60" cy="110" rx="17" ry="8.5"/>',60,114],
 ['bottom','Bottom or back passage','<ellipse cx="60" cy="141" rx="11" ry="8"/>',60,145],
 ['legs','Legs',LEG,46,194]];
function body(view,o={}){const Z=view=='back'?ZB:ZF;let s=`<svg viewBox="10 3 100 228" class="bm" data-view="${view}">${FIG}<path class="bm-dt" d="${DT[view=='back'?'back':'front']}" style="fill:none"/>`;
 Z.forEach(z=>{const c=o.counts&&o.counts[z[0]];const on=(o.on||[]).includes(z[0])||c;
  s+=`<g class="bm-z${on?' on':''}" data-z="${z[0]}" role="button" aria-label="${z[1]}">${z[2]}`+(c?`<text x="${z[3]}" y="${z[4]}" text-anchor="middle" class="bm-n">${c}</text>${z[0]=='legs'?`<text x="${120-z[3]}" y="${z[4]}" text-anchor="middle" class="bm-n">${c}</text>`:''}`:'')+'</g>'});
 if(view!='back'&&!o.counts)s+='<text x="21" y="160" text-anchor="middle" class="bm-s">your</text><text x="21" y="169" text-anchor="middle" class="bm-s">right</text><text x="99" y="160" text-anchor="middle" class="bm-s">your</text><text x="99" y="169" text-anchor="middle" class="bm-s">left</text>';
 return s+'</svg>'}
function wire(){
 document.querySelectorAll('[data-k]').forEach(el=>{const a=el.dataset.k.split(':');const sh=el.dataset.shape||'drop';
  el.innerHTML=a[0]=='cal'?calendar(sh):a[0]=='bars'?painBars(sh,{rx:+(el.dataset.rx||3)}):a[0]=='stopped'?stopped():a[0]=='body'?body(a[1],{on:(el.dataset.on||'').split(',').filter(Boolean),counts:el.dataset.counts?JSON.parse(el.dataset.counts):null}):''});
 document.querySelectorAll('[data-rs]').forEach(g=>{g.querySelectorAll('button').forEach(b=>b.onclick=()=>{g.querySelectorAll('button').forEach(x=>{x.classList.remove('on');x.setAttribute('aria-pressed','false')});b.classList.add('on');b.setAttribute('aria-pressed','true');g.closest('[data-range]').dataset.range=b.dataset.r})});
 document.querySelectorAll('[data-map]').forEach(m=>{const sync=()=>{const on=new Set([...m.querySelectorAll('.fig-zone.on')].map(z=>z.dataset.zone));
   m.querySelectorAll('[data-chip]').forEach(c=>{const ids=c.dataset.chip.split(',');const sel=ids.some(i=>on.has(i));c.classList.toggle('on',sel);c.setAttribute('aria-pressed',sel)});
   const out=m.querySelector('[data-count]');if(out){const n=m.querySelectorAll('[data-chip].on').length;out.textContent=n?n+(n==1?' place chosen':' places chosen'):'Nothing chosen yet'}};
  const set=(id,v)=>m.querySelectorAll('.fig-zone[data-zone="'+id+'"]').forEach(q=>{q.classList.toggle('on',v);q.setAttribute('aria-pressed',v)});
  m.querySelectorAll('.fig-zone').forEach(z=>z.onclick=()=>{set(z.dataset.zone,!z.classList.contains('on'));sync()});
  m.querySelectorAll('[data-chip]').forEach(c=>c.onclick=()=>{const ids=c.dataset.chip.split(',');const v=!c.classList.contains('on');(v?[ids[0]]:ids).forEach(i=>set(i,v));sync()});
  m.querySelectorAll('[data-side]').forEach(b=>b.addEventListener('click',()=>{m.dataset.side=b.dataset.side}));sync()});
 document.querySelectorAll('[data-pick]').forEach(g=>g.querySelectorAll('button').forEach(b=>b.onclick=()=>{g.querySelectorAll('button').forEach(x=>{x.classList.remove('on');x.setAttribute('aria-pressed','false')});b.classList.add('on');b.setAttribute('aria-pressed','true')}));
 document.querySelectorAll('[data-sw]').forEach(b=>b.onclick=()=>{const v=b.getAttribute('aria-checked')!='true';b.setAttribute('aria-checked',v)});
 const n=new URLSearchParams(location.search).get('only');if(n){document.body.classList.add('only');const p=document.querySelectorAll('.ph')[n-1];if(p)p.classList.add('sel')}
}
const WORDS=['No pain','Very mild','Mild','Mild','Moderate','Moderate','Moderate','Severe','Severe','Very severe','Worst pain'];
function pain(root,cb){const keys=root.querySelectorAll('[data-v]'),num=root.querySelector('[data-num]'),w=root.querySelector('[data-word]'),save=root.querySelector('[data-save]');
 const set=v=>{keys.forEach(k=>{const kv=+k.dataset.v;k.classList.toggle('on',kv==v);k.classList.toggle('lte',kv<=v);k.setAttribute('aria-pressed',kv==v)});if(num)num.textContent=v;if(w)w.textContent='out of 10';root.classList.add('set');if(save){save.disabled=false;save.classList.remove('off')}cb&&cb(v)};
 keys.forEach(k=>k.onclick=()=>set(+k.dataset.v));
 if(save)save.onclick=()=>{if(save.disabled)return;root.classList.add('saved');save.textContent='Saved to your record';const t=root.querySelector('[data-after]');if(t)t.hidden=false;const ws=document.getElementById('wsay');if(ws)ws.textContent='Saved. Thank you for recording today.'};
 root.querySelectorAll('[data-step]').forEach(b=>b.onclick=()=>{const cur=root.classList.contains('set')?+num.textContent:(+b.dataset.step>0?-1:1);set(Math.max(0,Math.min(10,cur+ +b.dataset.step)))});}
return{wire,pain,days,band}})();
