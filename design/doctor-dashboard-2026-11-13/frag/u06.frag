UX 06: swipe through cards
<div style="padding: 16px 16px 0">
<section style="background: #FFFFFF; border-radius: 26px; padding: 18px; box-shadow: 0 16px 30px -18px rgba(90,40,120,0.4)">
<div style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700"><span style="width: 10px; height: 10px; border-radius: 5px; background: {{cur.c}}"></span>{{cur.name}} · card {{pageNo}} of 3</div>
<div style="font-size: 54px; line-height: 56px; font-weight: 800; margin-top: 6px">{{cur.v}} <span style="font-size: 16px; font-weight: 600; color: #6B5E85">{{cur.of}}</span></div>
<h2 style="margin: 6px 0 4px; font-size: 19px; line-height: 24px; font-weight: 700">{{cur.head}}</h2>
<p style="margin: 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{cur.sub}}</p>
<div role="img" aria-label="By week" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; align-items: end; height: 120px; margin-top: 10px; border-bottom: 1px solid #E9E1F2">
<sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><div style="display: flex; flex-direction: column; align-items: center; gap: 4px"><span style="font-size: 13px; font-weight: 700">{{b.n}}</span><span style="width: 100%; height: {{b.h}}; border-radius: 8px 8px 0 0; background: {{b.c}}"></span></div></sc-for>
</div>
<div aria-hidden="true" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; text-align: center; font-size: 12px; color: #6B5E85; margin-top: 4px"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><span>{{b.l}}</span></sc-for></div>
</section>
<div style="display: flex; align-items: center; justify-content: space-between; margin-top: 12px">
<button aria-label="Previous card" onClick="{{prev}}" style="width: 52px; height: 52px; border: 0; border-radius: 26px; background: #FFFFFF; color: #2B2140; font-size: 22px; cursor: pointer">‹</button>
<div role="img" aria-label="Card position" style="display: flex; gap: 8px"><sc-for list="{{dots}}" as="d" hint-placeholder-count="3"><span style="width: {{d.w}}; height: 8px; border-radius: 4px; background: {{d.c}}"></span></sc-for></div>
<button aria-label="Next card" onClick="{{next}}" style="width: 52px; height: 52px; border: 0; border-radius: 26px; background: #FFFFFF; color: #2B2140; font-size: 22px; cursor: pointer">›</button>
</div>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 12px">Share my report</button>
</div>
=====PRE=====
=====RET=====
R.pageNo = String(sel + 1); R.prev = set({ sel: (sel + 2) % 3 }); R.next = set({ sel: (sel + 1) % 3 });
R.dots = [0, 1, 2].map(function (i) { return { w: i === sel ? '22px' : '8px', c: i === sel ? '#F0527F' : '#CDBFE0' }; });
