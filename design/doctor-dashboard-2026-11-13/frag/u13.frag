UX 13: header shrinks as you scroll
<div>
<div style="padding: 16px 16px 0">
<button onClick="{{toggle}}" style="width: 100%; min-height: 56px; border: 0; border-radius: 22px; background: #2B2140; color: #FFFFFF; font: 700 16px -apple-system, system-ui, sans-serif; cursor: pointer">↓ Show what happens when I scroll</button>
<section style="background: #FFFFFF; border-radius: 22px; padding: 16px; margin-top: 12px"><div style="font-size: 17px; font-weight: 700">Past 12 weeks</div><p style="margin: 4px 0 0; font-size: 14px; line-height: 20px; color: #6B5E85">About one symptom day a week, then four in each of the last two.</p></section>
</div>
<sc-if value="{{ scrolled }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, #F3E3EC 0%, #EADCF8 100%)">
<div style="background: #3A1E14; color: #FFFFFF; padding: 54px 16px 10px; box-shadow: 0 6px 18px rgba(0,0,0,0.2)">
<div style="display: flex; align-items: center; gap: 12px">
<svg aria-hidden="true" viewBox="0 0 128 128" width="44" height="44"><g fill="none" stroke-width="12" stroke-linecap="round" transform="rotate(-90 64 64)"><circle cx="64" cy="64" r="56" stroke="rgba(255,255,255,0.25)"></circle><circle cx="64" cy="64" r="56" stroke="#FF5C93" stroke-dasharray="125.7 351.9"></circle><circle cx="64" cy="64" r="40" stroke="rgba(255,255,255,0.25)"></circle><circle cx="64" cy="64" r="40" stroke="#FFA91F" stroke-dasharray="175.9 251.3"></circle><circle cx="64" cy="64" r="24" stroke="rgba(255,255,255,0.25)"></circle><circle cx="64" cy="64" r="24" stroke="#2FCFC0" stroke-dasharray="105.6 150.8"></circle></g></svg>
<div style="flex: 1"><div style="font-size: 16px; font-weight: 700">For my doctor</div><div style="font-size: 13px; opacity: 0.85">10 days · 7 at 7/10+ · 7 stopped me</div></div>
<button onClick="{{toggle}}" aria-label="Back to top" style="width: 44px; height: 44px; border: 0; border-radius: 22px; background: rgba(255,255,255,0.18); color: #FFFFFF; font-size: 18px; cursor: pointer">↑</button>
</div>
<div role="tablist" aria-label="Sections" style="display: flex; gap: 6px; margin-top: 10px"><sc-for list="{{tabs}}" as="t" hint-placeholder-count="3"><button role="tab" aria-selected="{{t.on}}" onClick="{{t.pick}}" style="height: 40px; padding: 0 14px; border: 0; border-radius: 20px; background: {{t.bg}}; color: {{t.fg}}; font: 600 14px -apple-system, system-ui, sans-serif; cursor: pointer">{{t.name}}</button></sc-for></div>
</div>
<div style="padding: 14px 16px 0">
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px">
<h2 style="margin: 0 0 4px; font-size: 20px; line-height: 25px; font-weight: 800">{{cur.head}}</h2>
<p style="margin: 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{cur.sub}}</p>
<div role="img" aria-label="By week" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; align-items: end; height: 130px; margin-top: 12px; border-bottom: 1px solid #E9E1F2"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><div style="display: flex; flex-direction: column; align-items: center; gap: 4px"><span style="font-size: 13px; font-weight: 700">{{b.n}}</span><span style="width: 100%; height: {{b.h}}; border-radius: 8px 8px 0 0; background: {{b.c}}"></span></div></sc-for></div>
<div aria-hidden="true" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; text-align: center; font-size: 12px; color: #6B5E85; margin-top: 4px"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><span>{{b.l}}</span></sc-for></div>
</section>
<p style="margin: 12px 4px 0; font-size: 13px; color: #6B5E85; text-align: center">The photo folds into this small bar, so the numbers and tabs stay in reach.</p>
</div>
</div>
</sc-if>
</div>
=====PRE=====
var scrolled = st.scrolled == null ? true : st.scrolled; dim = false;
=====RET=====
R.scrolled = scrolled; R.toggle = set({ scrolled: !scrolled });
R.tabs = M.map(function (m, i) { var on = i === sel; return { name: m.name, on: on ? 'true' : 'false', bg: on ? '#FFFFFF' : 'rgba(255,255,255,0.14)', fg: on ? '#2B2140' : '#FFFFFF', pick: set({ sel: i }) }; });
