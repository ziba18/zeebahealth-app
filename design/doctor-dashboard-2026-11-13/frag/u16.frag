UX 16: touch the chart
<div style="padding: 16px 16px 0">
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px">
<div aria-live="polite"><div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85">{{wkLabel}}</div>
<div style="font-size: 40px; line-height: 44px; font-weight: 800">{{wkValue}} <span style="font-size: 16px; font-weight: 600; color: #6B5E85">{{wkUnit}}</span></div>
<p style="margin: 2px 0 0; font-size: 15px; color: #6B5E85">{{wkNote}}</p></div>
<div style="display: grid; grid-template-columns: repeat(12, minmax(0, 1fr)); gap: 4px; height: 170px; margin-top: 12px; border-bottom: 1px solid #E9E1F2">
<sc-for list="{{weeks}}" as="w" hint-placeholder-count="12">
<button aria-label="{{w.aria}}" onClick="{{w.pick}}" style="border: 0; padding: 0; background: {{w.col}}; border-radius: 8px 8px 0 0; display: flex; align-items: flex-end; cursor: pointer"><span style="display: block; width: 100%; height: {{w.h}}; background: {{w.c}}; border-radius: 6px 6px 0 0"></span></button>
</sc-for>
</div>
<div aria-hidden="true" style="display: flex; justify-content: space-between; font-size: 12px; color: #6B5E85; margin-top: 4px"><span>3 Jul</span><span>Aug</span><span>18 Sep</span></div>
</section>
<p style="margin: 12px 4px 0; font-size: 13px; color: #6B5E85; text-align: center">Touch any week. The number above follows your finger.</p>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
var wk = st.wk == null ? 11 : st.wk; dim = false;
=====RET=====
var cnt = [1,0,1,1,1,1,1,2,1,1,4,4], worst = [4,0,6,5,5,7,7,7,8,6,9,9];
var starts = ['3 Jul','10 Jul','17 Jul','24 Jul','31 Jul','7 Aug','14 Aug','21 Aug','28 Aug','4 Sep','11 Sep','18 Sep'];
R.weeks = cnt.map(function (v, i) { var on = i === wk; return { h: (v * 38 + 6) + 'px', c: on ? '#F0527F' : '#F7A8BF', col: on ? '#FFF1F5' : 'transparent', aria: 'Week of ' + starts[i] + ': ' + v + ' symptom days', pick: set({ wk: i }) }; });
R.wkLabel = 'WEEK OF ' + starts[wk].toUpperCase(); R.wkValue = String(cnt[wk]); R.wkUnit = cnt[wk] === 1 ? 'symptom day' : 'symptom days';
R.wkNote = cnt[wk] ? 'Worst that week: ' + worst[wk] + ' out of 10.' : 'No notes that week.';
