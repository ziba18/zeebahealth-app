UX 08: time range changes everything
<div style="padding: 14px 16px 0">
<div role="group" aria-label="Time range" style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); background: #E6DBF3; border-radius: 14px; padding: 3px">
<sc-for list="{{ranges}}" as="r" hint-placeholder-count="3">
<button aria-pressed="{{r.on}}" onClick="{{r.pick}}" style="height: 44px; border: 0; border-radius: 11px; background: {{r.bg}}; box-shadow: {{r.sh}}; color: #2B2140; font: 600 15px -apple-system, system-ui, sans-serif; cursor: pointer">{{r.name}}</button>
</sc-for>
</div>
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px; margin-top: 14px">
<div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85">{{rangeLabel}}</div>
<h2 style="margin: 4px 0 12px; font-size: 21px; line-height: 26px; font-weight: 800">{{rangeHead}}</h2>
<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 10px; text-align: center">
<sc-for list="{{ms}}" as="m" hint-placeholder-count="3">
<div style="background: #F6F0FB; border-radius: 16px; padding: 12px 6px"><span style="display: block; width: 12px; height: 12px; border-radius: 6px; background: {{m.c}}; margin: 0 auto 4px"></span><div style="font-size: 30px; font-weight: 800">{{m.v}}</div><div style="font-size: 12px; font-weight: 600; color: #6B5E85">{{m.name}}</div></div>
</sc-for>
</div>
<p style="margin: 14px 0 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{rangeNote}}</p>
</section>
<p style="margin: 12px 4px 0; font-size: 13px; color: #6B5E85; text-align: center">One switch re-counts the header, the rings and every card.</p>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
var rg = st.rg == null ? 1 : st.rg; dim = false;
var V = [['4', '4', '4'], ['10', '7', '7'], ['18', '10', '12']];
M.forEach(function (m, i) { m.v = V[rg][i]; });
=====RET=====
R.ranges = ['7 days', '28 days', '3 months'].map(function (n, i) { var on = i === rg; return { name: n, on: on ? 'true' : 'false', bg: on ? '#FFFFFF' : 'transparent', sh: on ? '0 1px 3px rgba(0,0,0,0.14)' : 'none', pick: set({ rg: i }) }; });
R.rangeLabel = ['18 – 24 SEP', '28 AUG – 24 SEP', '26 JUN – 24 SEP'][rg];
R.rangeHead = ['Symptoms on 4 of the last 7 days.', 'Symptoms on 10 of the last 28 days.', 'Symptoms on 18 of the last 91 days.'][rg];
R.rangeNote = ['All four were at 7 out of 10 or worse.', 'Twice as many as the 28 days before.', 'More than half of them came in September.'][rg];
