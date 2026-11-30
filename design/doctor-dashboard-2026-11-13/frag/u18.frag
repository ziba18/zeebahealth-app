UX 18: pick a question
<div style="padding: 16px 16px 0">
<div style="font-size: 18px; font-weight: 700">What will your doctor ask?</div>
<div role="tablist" aria-label="Questions" style="display: flex; flex-wrap: wrap; gap: 8px; margin-top: 10px">
<sc-for list="{{ms}}" as="m" hint-placeholder-count="3">
<button role="tab" aria-selected="{{m.on}}" onClick="{{m.pick}}" style="height: 46px; padding: 0 18px; border: 0; border-radius: 23px; background: {{m.qbg}}; color: {{m.qfg}}; font: 700 16px -apple-system, system-ui, sans-serif; cursor: pointer">{{m.q}}</button>
</sc-for>
</div>
<section role="tabpanel" style="background: #FFFFFF; border-radius: 22px; padding: 18px; margin-top: 12px">
<div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85">YOUR ANSWER</div>
<h2 style="margin: 4px 0 4px; font-size: 22px; line-height: 28px; font-weight: 800">{{cur.head}}</h2>
<p style="margin: 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{cur.sub}}</p>
<div role="img" aria-label="By week" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; align-items: end; height: 130px; margin-top: 12px; border-bottom: 1px solid #E9E1F2"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><div style="display: flex; flex-direction: column; align-items: center; gap: 4px"><span style="font-size: 13px; font-weight: 700">{{b.n}}</span><span style="width: 100%; height: {{b.h}}; border-radius: 8px 8px 0 0; background: {{b.c}}"></span></div></sc-for></div>
<div aria-hidden="true" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; text-align: center; font-size: 12px; color: #6B5E85; margin-top: 4px"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><span>{{b.l}}</span></sc-for></div>
</section>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
=====RET=====
R.ms.forEach(function (m, i) { var on = i === sel; m.qbg = on ? '#2B2140' : '#FFFFFF'; m.qfg = on ? '#FFFFFF' : '#2B2140'; });
