UX 11: tap-through story
<div>
<div style="padding: 16px 16px 0">
<button onClick="{{start}}" style="width: 100%; min-height: 72px; border: 0; border-radius: 22px; background: #2B2140; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; cursor: pointer">▶ Play my 28 days as a story</button>
<p style="margin: 12px 0 0; font-size: 14px; color: #6B5E85; text-align: center">Three cards, one fact each. Tap to move on.</p>
</div>
<sc-if value="{{ open }}" hint-placeholder-val="{{ true }}">
<section role="dialog" aria-label="Story" style="position: absolute; inset: 0; background: {{storyBg}}; color: #1B0A2A; box-sizing: border-box; padding: 56px 24px 0">
<div role="img" aria-label="Story progress" style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 5px"><sc-for list="{{segs}}" as="s" hint-placeholder-count="3"><span style="height: 4px; border-radius: 2px; background: {{s.c}}"></span></sc-for></div>
<div style="display: flex; justify-content: space-between; align-items: center; margin-top: 10px"><span style="font-size: 15px; font-weight: 800; letter-spacing: 0.5px">MY LAST 28 DAYS</span><button aria-label="Close" onClick="{{close}}" style="width: 44px; height: 44px; border: 0; border-radius: 22px; background: rgba(27,10,42,0.14); color: #1B0A2A; font-size: 18px; cursor: pointer">✕</button></div>
<div style="font-size: 170px; line-height: 160px; font-weight: 900; letter-spacing: -8px; margin-top: 60px">{{cur.v}}</div>
<div style="font-size: 44px; line-height: 46px; font-weight: 900; letter-spacing: -1px">{{cur.name}}</div>
<p style="margin: 18px 0 0; font-size: 22px; line-height: 29px; font-weight: 700">{{cur.head}}</p>
<p style="margin: 10px 0 0; font-size: 17px; line-height: 23px">{{cur.sub}}</p>
<div style="position: absolute; left: 24px; right: 24px; bottom: 34px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px">
<button onClick="{{prev}}" style="height: 56px; border: 0; border-radius: 28px; background: rgba(27,10,42,0.14); color: #1B0A2A; font: 800 17px -apple-system, system-ui, sans-serif; cursor: pointer">‹ Back</button>
<button onClick="{{next}}" style="height: 56px; border: 0; border-radius: 28px; background: #1B0A2A; color: #FFFFFF; font: 800 17px -apple-system, system-ui, sans-serif; cursor: pointer">{{nextLabel}}</button>
</div>
</section>
</sc-if>
</div>
=====PRE=====
var open = st.open == null ? true : st.open; dim = false;
=====RET=====
R.open = open; R.close = set({ open: false }); R.start = set({ open: true, sel: 0 });
R.storyBg = ['#FF8FB8', '#FFC24D', '#5FDDCF'][sel];
R.segs = [0, 1, 2].map(function (i) { return { c: i <= sel ? '#1B0A2A' : 'rgba(27,10,42,0.25)' }; });
R.prev = set({ sel: Math.max(0, sel - 1) });
R.next = sel === 2 ? set({ open: false }) : set({ sel: sel + 1 });
R.nextLabel = sel === 2 ? 'Share ›' : 'Next ›';
