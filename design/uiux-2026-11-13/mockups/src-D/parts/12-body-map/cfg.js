window.CFG={lo:'#D5E1EC',hi:'#1D3557',ink:'#1D2B4F',mute:'#56607A',line:'#DCD8CF',bleed:'#A6452C',shape:'square',sqR:6,barW:5,barR:1,w:324,skin:'#F3E6D8',skinLine:'#B0927A',figStroke:2,ringCol:'#1F6F8B',ringGap:4,ringWeight:700,docBar:'#1D2B4F',monthW:40,
 NAMES:{shoulder:'Shoulder tip',chest:'Chest',upper:'Upper tummy','tummy-right':'Lower tummy, right','tummy-middle':'Lower tummy, middle','tummy-left':'Lower tummy, left',bladder:'Bladder',deep:'Vagina or deep inside',legs:'Thighs or legs','lower-back':'Lower back',hips:'Hips',bottom:'Bottom or back passage'},
 pre(p,n){p._r=n==4?{'tummy-middle':9}:{};
  const g=p.querySelector('[data-mgrid]');if(g){const bl={18:1,19:2,20:2,21:1,22:1,23:1};const blk=(a,b)=>{let h='<table class="mg"><tr><th></th>',r1='<tr><td>Bleeding</td>',r2='<tr><td>Highest pain</td>',r3='<tr><td>Lower tummy</td>',r4='<tr><td>Stopped me</td>',r5='<tr><td>Medicines</td>';
    for(let d=a;d<=b;d++){const na=d>24,pv=Z.PAIN['9-'+d];h+=`<th>${d}</th>`;const c=na?' class="na"':'';
     r1+=`<td${c} style="color:#A6452C">${bl[d]?(bl[d]==2?'H':'◆'):''}</td>`;r2+=pv?`<td class="p" style="background:${Z.col(pv)};color:${Z.tcol(pv)}">${pv}</td>`:`<td${c}></td>`;r3+=`<td${c}>${pv?'●':''}</td>`;r4+=`<td${c}>${pv>=7?'✓':''}</td>`;r5+=`<td class="na"></td>`}
    return h+'</tr>'+r1+'</tr>'+r2+'</tr>'+r3+'</tr>'+r4+'</tr>'+r5+'</tr></table>'};g.innerHTML=blk(1,10)+blk(11,20)+blk(21,30)+'<p class="lab" style="margin:-2px 0 6px">Hatched: not recorded. Medicines by day are not on my record yet.</p>'}
 },
 draw(p){const N=CFG.NAMES,on=p._on||[],act=p._act,r=p._r;
  p.querySelectorAll('[data-ratename]').forEach(e=>e.innerHTML=act?N[act]+': <span style="font-weight:400;color:#56607A">how bad at its worst?</span>':'How bad was it at its worst?');
  p.querySelectorAll('[data-pain] [data-v]').forEach(b=>b.classList.toggle('on',act?r[act]===+b.dataset.v:b.classList.contains('on')));
  p.querySelectorAll('[data-rated]').forEach(e=>{e.innerHTML=on.map(i=>`<span class="${i==act?'act':''}" data-pick="${i}">${N[i]}<b>${r[i]==null?'–':r[i]}</b></span>`).join('')+((on.length==1||(!on.length&&p.querySelector('[data-map]')))?`<span class="empty" style="border:0;background:none;padding:0;font-weight:400">${on.length?'Tap another place to give it its own number.':'No place chosen yet. Tap the picture.'}</span>`:'');e.querySelectorAll('[data-pick]').forEach(c=>c.onclick=()=>{p._act=c.dataset.pick;CFG.draw(p)})})},
 onZones(p,on){const prev=p._on||[];p._on=on;Object.keys(p._r).forEach(k=>{if(!on.includes(k))delete p._r[k]});const added=on.find(k=>!prev.includes(k));p._act=added||(on.includes(p._act)?p._act:on[on.length-1]);CFG.draw(p)},
 onPain(p,v){if(p._act){p._r[p._act]=v}CFG.draw(p)}};
