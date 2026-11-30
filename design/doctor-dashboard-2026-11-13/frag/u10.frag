UX 10: ring zooms full screen
<div>
<div style="padding: 16px 16px 0">
<p style="margin: 0 0 12px; font-size: 14px; color: #6B5E85; text-align: center">Tap a number and its ring fills the screen.</p>
<section style="background: #FFFFFF; border-radius: 22px; padding: 16px"><div style="font-size: 17px; font-weight: 700">Past 12 weeks</div><p style="margin: 4px 0 0; font-size: 14px; line-height: 20px; color: #6B5E85">About one symptom day a week, then four in each of the last two.</p></section>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
<sc-if value="{{ open }}" hint-placeholder-val="{{ true }}">
<section role="dialog" aria-label="{{cur.name}}" style="position: absolute; inset: 0; background: linear-gradient(180deg, #2B2140 0%, #1B1430 100%); color: #FFFFFF; padding: 60px 24px 0; box-sizing: border-box; display: flex; flex-direction: column; align-items: center">
<div style="width: 100%; display: flex; justify-content: space-between; align-items: center"><span style="font-size: 17px; font-weight: 700">{{cur.name}}</span><button aria-label="Close" onClick="{{close}}" style="width: 44px; height: 44px; border: 0; border-radius: 22px; background: rgba(255,255,255,0.16); color: #FFFFFF; font-size: 18px; cursor: pointer">✕</button></div>
<div style="position: relative; width: 250px; height: 250px; margin-top: 24px">
<svg aria-hidden="true" viewBox="0 0 250 250" width="250" height="250"><g fill="none" stroke-width="24" transform="rotate(-90 125 125)"><circle cx="125" cy="125" r="100" stroke="rgba(255,255,255,0.14)"></circle><circle cx="125" cy="125" r="100" stroke-linecap="round" style="stroke: {{cur.c}}; stroke-dasharray: {{dash}}"></circle></g></svg>
<div style="position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center"><div style="font-size: 72px; line-height: 72px; font-weight: 800">{{cur.v}}</div><div style="font-size: 14px; opacity: 0.8">{{cur.of}}</div></div>
</div>
<h2 style="margin: 26px 0 6px; font-size: 22px; line-height: 28px; font-weight: 700; text-align: center">{{cur.head}}</h2>
<p style="margin: 0; font-size: 16px; line-height: 22px; text-align: center; opacity: 0.85">{{cur.sub}}</p>
<p style="margin: 14px 0 0; font-size: 14px; line-height: 20px; text-align: center; opacity: 0.7">{{cur.about}}</p>
<div style="display: flex; gap: 10px; margin-top: 22px"><sc-for list="{{ms}}" as="m" hint-placeholder-count="3"><button aria-label="{{m.name}}" onClick="{{m.pick}}" style="width: 52px; height: 52px; border: 0; border-radius: 26px; background: rgba(255,255,255,0.12); cursor: pointer; display: flex; align-items: center; justify-content: center"><span style="width: 18px; height: 18px; border-radius: 9px; background: {{m.c}}"></span></button></sc-for></div>
</section>
</sc-if>
</div>
=====PRE=====
var open = st.open == null ? true : st.open; pickExtra = { open: true }; dim = open;
=====RET=====
R.open = open; R.close = set({ open: false });
R.dash = ([0.357, 0.7, 0.7][sel] * 628.3).toFixed(1) + ' 628.3';
