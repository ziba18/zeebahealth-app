UX 14: a small pop-up explains
<div>
<div style="padding: 16px 16px 0">
<p style="margin: 0 0 12px; font-size: 14px; color: #6B5E85; text-align: center">Tap a number for a quick explanation.</p>
<section style="background: #FFFFFF; border-radius: 22px; padding: 16px"><div style="font-size: 17px; font-weight: 700">Past 12 weeks</div><p style="margin: 4px 0 0; font-size: 14px; line-height: 20px; color: #6B5E85">About one symptom day a week, then four in each of the last two.</p></section>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
<sc-if value="{{ open }}" hint-placeholder-val="{{ true }}">
<div role="dialog" aria-label="{{cur.name}}" style="position: absolute; left: 16px; right: 16px; top: {{popTop}}; background: #FFFFFF; border-radius: 20px; padding: 16px; box-shadow: 0 18px 40px rgba(20,10,30,0.35)">
<div aria-hidden="true" style="position: absolute; top: -10px; left: 240px; width: 0; height: 0; border-left: 10px solid transparent; border-right: 10px solid transparent; border-bottom: 10px solid #FFFFFF"></div>
<div style="display: flex; justify-content: space-between; align-items: flex-start; gap: 10px"><div><div style="display: flex; align-items: center; gap: 8px; font-size: 15px; font-weight: 700"><span style="width: 12px; height: 12px; border-radius: 6px; background: {{cur.c}}"></span>{{cur.name}}</div><p style="margin: 6px 0 0; font-size: 15px; line-height: 21px">{{cur.head}}</p><p style="margin: 6px 0 0; font-size: 13px; line-height: 18px; color: #6B5E85">{{cur.about}}</p></div><button aria-label="Close" onClick="{{close}}" style="flex: none; width: 44px; height: 44px; border: 0; border-radius: 22px; background: #F1EAF8; color: #2B2140; font-size: 16px; cursor: pointer">✕</button></div>
<a href="#" style="display: inline-block; margin-top: 8px; font-size: 15px; font-weight: 700; text-decoration: none">More detail ›</a>
</div>
</sc-if>
</div>
=====PRE=====
var open = st.open == null ? true : st.open; pickExtra = { open: true }; dim = open;
=====RET=====
R.open = open; R.close = set({ open: false }); R.popTop = (212 + sel * 44) + 'px';
