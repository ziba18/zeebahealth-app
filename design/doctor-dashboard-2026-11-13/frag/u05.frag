UX 05: tabs across the top
<div style="padding: 14px 16px 0">
<div role="tablist" aria-label="Sections" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); background: #E6DBF3; border-radius: 14px; padding: 3px">
<sc-for list="{{tabs}}" as="t" hint-placeholder-count="4">
<button role="tab" aria-selected="{{t.on}}" onClick="{{t.pick}}" style="height: 40px; border: 0; border-radius: 11px; background: {{t.bg}}; box-shadow: {{t.sh}}; color: #2B2140; font: 600 14px -apple-system, system-ui, sans-serif; cursor: pointer">{{t.name}}</button>
</sc-for>
</div>
<sc-if value="{{ t0 }}" hint-placeholder-val="{{ true }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 6px 16px; margin-top: 14px">
<sc-for list="{{ms}}" as="m" hint-placeholder-count="3">
<div style="display: flex; align-items: center; gap: 12px; min-height: 64px; border-bottom: 1px solid #F1EAF8"><span style="width: 12px; height: 12px; border-radius: 6px; background: {{m.c}}"></span><span style="font-size: 26px; font-weight: 800; min-width: 34px">{{m.v}}</span><span style="flex: 1; font-size: 16px; font-weight: 600">{{m.name}}<span style="display: block; font-size: 13px; font-weight: 400; color: #6B5E85">{{m.of}}</span></span></div>
</sc-for>
<p style="margin: 12px 0; font-size: 15px; line-height: 21px">About one symptom day a week since July, then four in each of the last two weeks.</p>
</section>
</sc-if>
<sc-if value="{{ tChart }}" hint-placeholder-val="{{ false }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px; margin-top: 14px">
<h2 style="margin: 0 0 4px; font-size: 20px; line-height: 25px; font-weight: 800">{{cur.head}}</h2>
<p style="margin: 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{cur.sub}}</p>
<div role="img" aria-label="By week" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; align-items: end; height: 130px; margin-top: 12px; border-bottom: 1px solid #E9E1F2">
<sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><div style="display: flex; flex-direction: column; align-items: center; gap: 4px"><span style="font-size: 13px; font-weight: 700">{{b.n}}</span><span style="width: 100%; height: {{b.h}}; border-radius: 8px 8px 0 0; background: {{b.c}}"></span></div></sc-for>
</div>
<div aria-hidden="true" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; text-align: center; font-size: 12px; color: #6B5E85; margin-top: 4px"><sc-for list="{{bars}}" as="b" hint-placeholder-count="4"><span>{{b.l}}</span></sc-for></div>
</section>
</sc-if>
<sc-if value="{{ t3 }}" hint-placeholder-val="{{ false }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 6px 16px; margin-top: 14px">
<sc-for list="{{words}}" as="w" hint-placeholder-count="4">
<div style="padding: 12px 0; border-bottom: 1px solid #F1EAF8"><div style="font-size: 13px; font-weight: 700; color: #6B5E85">{{w.d}}</div><p style="margin: 4px 0 0; font-family: 'New York', ui-serif, Georgia, serif; font-style: italic; font-size: 18px; line-height: 24px">{{w.t}}</p></div>
</sc-for>
</section>
</sc-if>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
var tab = st.tab || 0; dim = tab === 1 || tab === 2; if (tab === 1) sel = 1; if (tab === 2) sel = 2;
=====RET=====
R.tabs = ['Overview', 'Pain', 'Impact', 'My words'].map(function (n, i) { var on = i === tab; return { name: n, on: on ? 'true' : 'false', bg: on ? '#FFFFFF' : 'transparent', sh: on ? '0 1px 3px rgba(0,0,0,0.14)' : 'none', pick: set({ tab: i }) }; });
R.t0 = tab === 0; R.tChart = tab === 1 || tab === 2; R.t3 = tab === 3;
R.words = [{ d: 'Thu 24 Sep · 9/10', t: '“I couldn’t move around or stand without help.”' }, { d: 'Wed 23 Sep · 8/10', t: '“I had to leave work and go home.”' }, { d: 'Mon 21 Sep · 8/10', t: '“I could not do the shopping or cook.”' }, { d: 'Sat 19 Sep · 7/10', t: '“I had to lie down for the afternoon.”' }];
