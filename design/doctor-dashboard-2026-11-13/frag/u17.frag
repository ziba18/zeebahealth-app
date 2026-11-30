UX 17: this month against last month
<div style="padding: 16px 16px 0">
<button role="switch" aria-checked="{{cmpOn}}" onClick="{{toggle}}" style="width: 100%; min-height: 56px; border: 0; border-radius: 22px; background: #FFFFFF; color: #2B2140; display: flex; align-items: center; justify-content: space-between; padding: 0 16px; font: 600 16px -apple-system, system-ui, sans-serif; cursor: pointer"><span>Compare with the 28 days before</span><span aria-hidden="true" style="width: 52px; height: 32px; border-radius: 16px; background: {{swBg}}; position: relative; display: block"><span style="position: absolute; top: 3px; left: {{swX}}; width: 26px; height: 26px; border-radius: 13px; background: #FFFFFF; box-shadow: 0 1px 3px rgba(0,0,0,0.25)"></span></span></button>
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px; margin-top: 12px; display: flex; flex-direction: column; gap: 16px">
<sc-for list="{{rows}}" as="r" hint-placeholder-count="4">
<div role="img" aria-label="{{r.aria}}">
<div style="display: flex; justify-content: space-between; font-size: 15px; font-weight: 600"><span>{{r.name}}</span><span>{{r.now}}<span style="font-weight: 400; color: #6B5E85">{{r.was}}</span></span></div>
<div style="height: 14px; background: #F1EAF8; border-radius: 7px; margin-top: 6px"><div style="height: 14px; width: {{r.wNow}}; border-radius: 7px; background: {{r.c}}"></div></div>
<div style="height: {{r.hPrev}}; background: #F1EAF8; border-radius: 4px; margin-top: 4px; overflow: hidden"><div style="height: 8px; width: {{r.wPrev}}; border-radius: 4px; background: #B9AECB"></div></div>
</div>
</sc-for>
</section>
<p style="margin: 12px 4px 0; font-size: 13px; color: #6B5E85; text-align: center">{{cmpNote}}</p>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
var cmp = st.cmp == null ? true : st.cmp; dim = false;
=====RET=====
R.cmpOn = cmp ? 'true' : 'false'; R.toggle = set({ cmp: !cmp }); R.swBg = cmp ? '#F0527F' : '#D5CCE2'; R.swX = cmp ? '23px' : '3px';
var D = [['Symptom days', 10, 5, 28, '#FF5C93'], ['Days at 7/10 or worse', 7, 3, 28, '#FFA91F'], ['Days it stopped me', 7, 3, 28, '#2FCFC0'], ['Average pain', 7.5, 6.2, 10, '#9B7BE0']];
R.rows = D.map(function (d) { return { name: d[0], now: String(d[1]), was: cmp ? '  was ' + d[2] : '', wNow: (d[1] / d[3] * 100) + '%', wPrev: (d[2] / d[3] * 100) + '%', hPrev: cmp ? '8px' : '0px', c: d[4], aria: d[0] + ': ' + d[1] + ' now, ' + d[2] + ' before' }; });
R.cmpNote = cmp ? 'Grey bars are 31 Jul to 27 Aug. Every number is higher now.' : 'Switch on to see the month before under each bar.';
