/* Shared sample data ("Sam", spec section 9) and chart drawing. T (theme) is defined by each direction before this runs. */
var PAIN = {5:8,10:6,14:6,16:8,18:6,20:9,22:7,24:8,26:8,27:9};          /* index 0 = 28 Aug, 27 = 24 Sep */
var BLEED = {21:1,22:2,23:2,24:1,25:1,26:1};                              /* 18-23 Sep, 2 = heavy */
var STOPPED = {5:1,16:1,20:1,22:1,24:1,26:1,27:1};
function dayNum(i){ return i < 4 ? 28 + i : i - 3; }
function dayLabel(i){ return dayNum(i) + (i < 4 ? ' Aug' : ' Sep'); }
function drop(x, y, s, fill, stroke){
  return '<path d="M'+x+' '+(y-s)+' C'+(x+s*0.95)+' '+(y-s*0.05)+' '+(x+s*0.8)+' '+(y+s)+' '+x+' '+(y+s)+' C'+(x-s*0.8)+' '+(y+s)+' '+(x-s*0.95)+' '+(y-s*0.05)+' '+x+' '+(y-s)+'Z" fill="'+fill+'"'+(stroke?' stroke="'+stroke+'" stroke-width="1.5"':'')+'/>';
}
function svg(w, h, inner, label){
  return '<svg viewBox="0 0 '+w+' '+h+'" width="100%" role="img" aria-label="'+label+'" style="display:block;font-family:'+T.numFont+'">'+inner+'</svg>';
}
function calDots(){
  var W = 326, cw = W/7, ch = 66, top = 20, s = '';
  ['Fri','Sat','Sun','Mon','Tue','Wed','Thu'].forEach(function(d, c){
    s += '<text x="'+(c*cw+cw/2)+'" y="12" text-anchor="middle" font-size="12" font-weight="600" fill="'+T.sub+'">'+d+'</text>';
  });
  for (var i = 0; i < 28; i++){
    var c = i % 7, r = Math.floor(i/7), cx = c*cw + cw/2, y0 = top + r*ch, cy = y0 + 32;
    var lab = (i === 0 || dayNum(i) === 1) ? dayLabel(i) : dayNum(i);
    s += '<text x="'+cx+'" y="'+(y0+11)+'" text-anchor="middle" font-size="12" fill="'+T.sub+'"'+(i===27?' font-weight="700"':'')+'>'+(i===27?'Today':lab)+'</text>';
    if (PAIN[i]){
      var p = T.pain(PAIN[i]);
      s += T.calShape === 'square'
        ? '<rect x="'+(cx-16)+'" y="'+(cy-16)+'" width="32" height="32" rx="'+(T.calR||6)+'" fill="'+p[0]+'"/>'
        : '<circle cx="'+cx+'" cy="'+cy+'" r="16" fill="'+p[0]+'"/>';
      s += '<text x="'+cx+'" y="'+(cy+5.5)+'" text-anchor="middle" font-size="16" font-weight="700" fill="'+p[1]+'">'+PAIN[i]+'</text>';
    } else {
      s += T.calShape === 'square'
        ? '<rect x="'+(cx-16)+'" y="'+(cy-16)+'" width="32" height="32" rx="'+(T.calR||6)+'" fill="'+T.empty+'"/>'
        : '<circle cx="'+cx+'" cy="'+cy+'" r="16" fill="'+T.empty+'"/>';
    }
    if (BLEED[i]) s += drop(cx, cy+25, BLEED[i] === 2 ? 6.5 : 4.5, T.bleed);
  }
  return svg(W, top + 4*ch, s, 'Calendar of the last 28 days. Each day shows the number you gave. Drops mark period days.');
}
function painBars(){
  var W = 326, L = 22, R = 322, top = 18, base = 126, step = (R-L)/28, bw = T.barW || 7.5, s = '';
  [0,5,10].forEach(function(v){
    var y = base - v*(base-top)/10;
    s += '<line x1="'+L+'" x2="'+R+'" y1="'+y+'" y2="'+y+'" stroke="'+T.grid+'" stroke-width="1"'+(v? ' stroke-dasharray="2 3"':'')+'/>';
    s += '<text x="'+(L-6)+'" y="'+(y+4)+'" text-anchor="end" font-size="12" fill="'+T.sub+'">'+v+'</text>';
  });
  for (var i = 0; i < 28; i++){
    var x = L + i*step + step/2;
    if (PAIN[i]){
      var h = PAIN[i]*(base-top)/10, p = T.pain(PAIN[i]);
      s += '<rect x="'+(x-bw/2)+'" y="'+(base-h)+'" width="'+bw+'" height="'+h+'" rx="'+(T.barR===undefined?bw/2:T.barR)+'" fill="'+p[0]+'"/>';
      s += '<text x="'+x+'" y="'+(base-h-4)+'" text-anchor="middle" font-size="12" font-weight="700" fill="'+T.ink+'">'+PAIN[i]+'</text>';
    } else {
      s += '<circle cx="'+x+'" cy="'+(base-3)+'" r="1.5" fill="'+T.tick+'"/>';
    }
    if (BLEED[i]) s += drop(x, base+31, BLEED[i] === 2 ? 5.5 : 3.8, T.bleed);
  }
  [[0,'28 Aug'],[7,'4 Sep'],[14,'11 Sep']].forEach(function(a){
    s += '<text x="'+(L + a[0]*step + 1)+'" y="'+(base+15)+'" font-size="12" fill="'+T.sub+'">'+a[1]+'</text>';
  });
  s += '<text x="'+R+'" y="'+(base+15)+'" text-anchor="end" font-size="12" font-weight="700" fill="'+T.ink+'">24 Sep</text>';
  s += '<text x="'+L+'" y="'+(base+35)+'" font-size="12" font-weight="600" fill="'+T.bleedText+'">Period</text>';
  s += '<line x1="'+(L+44)+'" x2="'+R+'" y1="'+(base+31)+'" y2="'+(base+31)+'" stroke="'+T.grid+'" stroke-width="1"/>';
  return svg(W, base+44, s, 'Bars of the number you gave each day, 0 to 10, with period days marked underneath.');
}
function monthBars(){
  var M = [['July',6,4,'5.0'],['August',7,4,'6.5'],['September',9,10,'7.5']];
  var W = 326, L = 22, top = 18, base = 118, s = '';
  [0,5,10].forEach(function(v){
    var y = base - v*(base-top)/10;
    s += '<line x1="'+L+'" x2="322" y1="'+y+'" y2="'+y+'" stroke="'+T.grid+'" stroke-width="1"'+(v? ' stroke-dasharray="2 3"':'')+'/>';
    s += '<text x="'+(L-6)+'" y="'+(y+4)+'" text-anchor="end" font-size="12" fill="'+T.sub+'">'+v+'</text>';
  });
  M.forEach(function(m, i){
    var cx = L + 50 + i*100, h = m[1]*(base-top)/10, p = T.pain(m[1]), bw = T.monthW || 44;
    s += '<rect x="'+(cx-bw/2)+'" y="'+(base-h)+'" width="'+bw+'" height="'+h+'" rx="'+(T.barR===undefined?8:T.barR)+'" fill="'+p[0]+'"/>';
    s += '<text x="'+cx+'" y="'+(base-h+20)+'" text-anchor="middle" font-size="17" font-weight="700" fill="'+p[1]+'">'+m[1]+'</text>';
    s += '<text x="'+cx+'" y="'+(base+17)+'" text-anchor="middle" font-size="13" font-weight="600" fill="'+T.ink+'">'+m[0]+'</text>';
    s += '<text x="'+cx+'" y="'+(base+33)+'" text-anchor="middle" font-size="12" fill="'+T.sub+'">'+m[2]+' days · average '+m[3]+'</text>';
  });
  return svg(W, base+40, s, 'Highest number given each month, 0 to 10: July 6, August 7, September 9.');
}
function stoppedGrid(){
  var W = 326, cw = W/14, s = '';
  for (var i = 0; i < 28; i++){
    var c = i % 14, r = Math.floor(i/14), x = c*cw + 2, y = r*30 + 2, on = STOPPED[i];
    s += '<rect x="'+x+'" y="'+y+'" width="'+(cw-4)+'" height="24" rx="'+(T.gridR===undefined?6:T.gridR)+'" fill="'+(on?T.stop:T.empty)+'"/>';
    if (on) s += '<circle cx="'+(x+(cw-4)/2)+'" cy="'+(y+12)+'" r="3" fill="#fff"/>';
  }
  return svg(W, 60, s, '28 squares, one for each day. 7 are filled with a dot: the days it stopped you.');
}
function dotMatrix(){
  var W = 326, L = 24, R = 322, top = 20, rh = 10, base = top + 10*rh, step = (R-L)/28, s = '';
  [1,5,10].forEach(function(v){ s += '<text x="'+(L-8)+'" y="'+(base - (v-0.5)*rh + 4)+'" text-anchor="end" font-size="12" fill="'+T.sub+'">'+v+'</text>'; });
  for (var i = 0; i < 28; i++){
    var x = L + i*step + step/2, v = PAIN[i] || 0;
    for (var k = 1; k <= 10; k++){
      var y = base - (k-0.5)*rh;
      s += k <= v ? '<circle cx="'+x+'" cy="'+y+'" r="3.6" fill="'+T.pain(v)[0]+'"/>' : '<circle cx="'+x+'" cy="'+y+'" r="1.6" fill="'+T.dot+'"/>';
    }
    if (v) s += '<text x="'+x+'" y="'+(base - v*rh - 5)+'" text-anchor="middle" font-size="12" font-weight="700" fill="'+T.ink+'">'+v+'</text>';
    if (BLEED[i]) s += drop(x, base+31, BLEED[i] === 2 ? 5.5 : 3.8, T.bleed);
  }
  s += '<line x1="'+L+'" x2="'+R+'" y1="'+(base+3)+'" y2="'+(base+3)+'" stroke="'+T.grid+'"/>';
  [[0,'28 Aug'],[7,'4 Sep'],[14,'11 Sep']].forEach(function(a){ s += '<text x="'+(L + a[0]*step + 1)+'" y="'+(base+17)+'" font-size="12" fill="'+T.sub+'">'+a[1]+'</text>'; });
  s += '<text x="'+R+'" y="'+(base+17)+'" text-anchor="end" font-size="12" font-weight="700" fill="'+T.ink+'">24 Sep</text>';
  s += '<text x="'+L+'" y="'+(base+35)+'" font-size="12" font-weight="600" fill="'+T.bleedText+'">Period</text>';
  return svg(W, base+44, s, 'A column of dots for each day: the number of filled dots is the number you gave, 0 to 10. Drops mark period days.');
}
function spark(){
  var s = '';
  for (var i = 0; i < 28; i++){ var v = PAIN[i] || 0; s += '<rect x="'+(i*3)+'" y="'+(30 - (v ? v*3 : 2))+'" width="2" height="'+(v ? v*3 : 2)+'" rx="1" fill="'+(v ? T.pain(v)[0] : T.tick)+'"/>'; }
  return '<svg viewBox="0 0 84 30" width="84" height="30" role="img" aria-label="Small chart of the last 28 days">'+s+'</svg>';
}
function tickRows(){
  var rows = [['Sharp pain',[5,16,20,24,27]],['Squeezing pain',[10,14,18,22,26]],['Tiredness',[18,22,27]],['Dizziness',[10,20,27]]];
  var W = 326, L = 112, step = (W-L-22)/28, s = '';
  rows.forEach(function(r, k){
    var y = 6 + k*30;
    s += '<text x="0" y="'+(y+15)+'" font-size="14" fill="'+T.ink+'">'+r[0]+'</text>';
    for (var i = 0; i < 28; i++){
      var on = r[1].indexOf(i) >= 0;
      s += '<rect x="'+(L+i*step)+'" y="'+(on?y:y+8)+'" width="'+(step-2)+'" height="'+(on?20:12)+'" rx="'+(T.tickR||2)+'" fill="'+(on?T.tickOn:T.empty)+'"/>';
    }
    s += '<text x="'+W+'" y="'+(y+16)+'" text-anchor="end" font-size="15" font-weight="700" fill="'+T.ink+'">'+r[1].length+'</text>';
  });
  s += '<text x="'+L+'" y="'+(6+4*30+10)+'" font-size="12" fill="'+T.sub+'">28 Aug</text><text x="'+(W-22)+'" y="'+(6+4*30+10)+'" text-anchor="end" font-size="12" fill="'+T.sub+'">24 Sep</text>';
  return svg(W, 6+4*30+16, s, 'One row for each thing you noted. A tall mark is a day it appears in your notes.');
}
function ring(n, of, size, stroke, color, track){
  var r = (size - stroke)/2, c = 2*Math.PI*r, seg = c/of, gap = 6, s = '';
  for (var i = 0; i < of; i++){
    s += '<circle cx="'+size/2+'" cy="'+size/2+'" r="'+r+'" fill="none" stroke="'+(i<n?color:track)+'" stroke-width="'+stroke+'" stroke-dasharray="'+(seg-gap)+' '+(c-seg+gap)+'" stroke-dashoffset="'+(-i*seg - gap/2)+'" transform="rotate(-90 '+size/2+' '+size/2+')"/>';
  }
  return '<svg viewBox="0 0 '+size+' '+size+'" width="'+size+'" height="'+size+'" role="img" aria-label="'+n+' of '+of+' parts filled" style="display:block">'+s+'</svg>';
}
/* Body figure: the shared drawing v2 (mockups/shared/body-figure-v2.svg.html), recoloured with this direction's tokens. */
var FIG = /*FIG*/;
document.head.insertAdjacentHTML('beforeend', '<style>'+FIG.css+'.fig{display:block;gap:0}.fig .fig-fig{width:100%}.fig-fig figcaption{font-size:13px}.tabbar button{font-size:13px!important}.fig-fig figcaption b{font-size:13px}.heat .fig-zone{--zone:transparent;pointer-events:none}.heat .fig-zone text{display:none}.heat [data-zone^="tummy-"]{--zone:var(--h10)}.heat [data-zone="legs"]{--zone:var(--h4)}.heat figcaption{display:none}[hidden]{display:none!important}[data-draw^="fig:w"] figcaption{justify-content:center}[data-draw^="fig:w"] figcaption span{display:none}</style>');
function fig(kind, heat){
  var inner = FIG[kind];
  if (heat) inner = inner.replace(/(id="|url\(#)/g, '$1h');
  return '<div class="fig'+(heat?' heat':'')+'" style="--fig-line:'+T.figLine+';--fig-skin:'+T.figSkin+';--zone:'+T.zone+';--zone-on:'+T.zoneOn+';--zone-text:'+T.zoneText+';--h10:'+T.heat(10)+';--h4:'+T.heat(4)+'">'+inner+'</div>';
}
var WORDS = ['No pain','Very mild','Mild','Mild','Moderate','Moderate','Moderate','Strong','Strong','Very strong','Worst pain'];
document.querySelectorAll('[data-draw]').forEach(function(el){
  var a = el.getAttribute('data-draw').split(':');
  el.innerHTML = a[0] === 'fig' ? fig(a[1], a[2] === 'heat') : a[0] === 'ring' ? ring(5, 7, +a[1], +a[2], T.ringColor, T.ringTrack) : window[a[0]]();
});
document.querySelectorAll('[data-zones-init]').forEach(function(root){
  root.getAttribute('data-zones-init').split(',').forEach(function(id){ root.querySelectorAll('[data-zone="'+id+'"]').forEach(function(x){ x.classList.add('on'); }); });
});
/* ?only=N shows one phone at full size */
(function(){
  var m = /[?&]only=(\d)/.exec(location.search);
  if (!m) return;
  document.body.classList.add('only');
  document.querySelectorAll('.unit').forEach(function(u, i){ if (i + 1 !== +m[1]) u.style.display = 'none'; });
})();
/* Pain 0-10: keys, a real slider and + / - all set the same number and enable Save */
document.querySelectorAll('[data-painset]').forEach(function(set){
  var root = set.closest('.screen'), cur = null;
  function choose(v){
    cur = v;
    root.querySelectorAll('[data-pain]').forEach(function(b){
      var bv = +b.getAttribute('data-pain');
      b.classList.toggle('on', bv === v); b.classList.toggle('below', bv < v);
      b.setAttribute('aria-pressed', bv === v);
    });
    root.querySelectorAll('[data-pain-out]').forEach(function(o){ o.textContent = v; });
    root.querySelectorAll('[data-pain-word]').forEach(function(o){ o.textContent = v === 0 ? 'out of 10 · no pain' : v === 10 ? 'out of 10 · worst pain you can imagine' : 'out of 10'; });
    root.querySelectorAll('[data-save]').forEach(function(b){ b.disabled = false; b.classList.remove('off'); });
    root.querySelectorAll('input[data-slider]').forEach(function(i){ i.value = v; i.style.setProperty('--p', (v*10) + '%'); });
    root.classList.add('picked');
  }
  root.querySelectorAll('[data-pain]').forEach(function(b){ b.addEventListener('click', function(){ choose(+b.getAttribute('data-pain')); }); });
  root.querySelectorAll('input[data-slider]').forEach(function(i){ i.addEventListener('input', function(){ choose(+i.value); }); i.addEventListener('click', function(){ choose(+i.value); }); });
  root.querySelectorAll('[data-step]').forEach(function(b){ b.addEventListener('click', function(){
    var d = +b.getAttribute('data-step');
    choose(cur === null ? (d > 0 ? 1 : 0) : Math.max(0, Math.min(10, cur + d)));
  }); });
  root.querySelectorAll('[data-save]').forEach(function(b){ b.addEventListener('click', function(){ root.classList.add('saved'); }); });
});
/* A second question in the same phone: Continue shows it, Back returns */
document.querySelectorAll('[data-goto]').forEach(function(b){
  b.addEventListener('click', function(){
    var root = b.closest('.screen'), k = b.getAttribute('data-goto');
    root.querySelectorAll('[data-q]').forEach(function(p){ p.hidden = p.getAttribute('data-q') !== k; });
  });
});
/* Front / back switch on the body map */
document.querySelectorAll('[data-side]').forEach(function(b){
  b.addEventListener('click', function(){
    var root = b.closest('.screen'), k = b.getAttribute('data-side');
    root.querySelectorAll('[data-side]').forEach(function(x){ x.classList.toggle('on', x === b); });
    root.querySelectorAll('[data-side-panel]').forEach(function(p){ p.hidden = p.getAttribute('data-side-panel') !== k; });
  });
});
/* Range switch */
document.querySelectorAll('[data-range]').forEach(function(b){
  b.addEventListener('click', function(){
    var root = b.closest('.screen'), k = b.getAttribute('data-range');
    root.querySelectorAll('[data-range]').forEach(function(x){ x.classList.toggle('on', x === b); x.setAttribute('aria-selected', x === b); });
    root.querySelectorAll('[data-panel]').forEach(function(p){ p.hidden = p.getAttribute('data-panel').split(' ').indexOf(k) < 0; });
  });
});
/* Body zones and matching chips */
document.addEventListener('click', function(e){
  var z = e.target.closest('[data-zone]');
  if (z){
    var root = z.closest('.screen'), id = z.getAttribute('data-zone'), on = !z.classList.contains('on');
    root.querySelectorAll('[data-zone="'+id+'"]').forEach(function(x){ x.classList.toggle('on', on); });
    var names = [];
    root.querySelectorAll('button[data-zone].on').forEach(function(x){ names.push(x.textContent.trim()); });
    root.querySelectorAll('[data-zone-out]').forEach(function(o){ o.textContent = names.length ? names.length + ' chosen: ' + names.join(', ') : 'Nothing chosen yet'; });
    return;
  }
  var sw = e.target.closest('.sw');
  if (sw){ sw.classList.toggle('on'); sw.setAttribute('aria-checked', sw.classList.contains('on')); return; }
  var ch = e.target.closest('[data-choice]');
  if (ch){
    var g = ch.parentElement; if (!g.hasAttribute('data-multi')) g.querySelectorAll('[data-choice]').forEach(function(x){ x.classList.remove('on'); });
    ch.classList.toggle('on', g.hasAttribute('data-multi') ? !ch.classList.contains('on') : true);
    var r2 = ch.closest('.screen'); r2.querySelectorAll('[data-next]').forEach(function(b){ b.disabled = false; b.classList.remove('off'); });
    return;
  }
  var ck = e.target.closest('.check');
  if (ck){ ck.classList.toggle('on'); ck.setAttribute('aria-checked', ck.classList.contains('on')); }
});

/* ?side=back opens the back view of the body map; ?q=b the follow-up onboarding question (for renders) */
if (/[?&]side=back/.test(location.search)) document.querySelectorAll('[data-side="back"]').forEach(function(b){ b.click(); });
if (/[?&]q=b/.test(location.search)) document.querySelectorAll('[data-goto="b"]').forEach(function(b){ b.click(); });
