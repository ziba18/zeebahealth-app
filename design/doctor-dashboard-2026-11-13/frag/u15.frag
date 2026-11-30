UX 15: switcher at the bottom
<div>
<div style="padding: 16px 16px 0">
<sc-if value="{{ v0 }}" hint-placeholder-val="{{ true }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 6px 16px">
<sc-for list="{{ms}}" as="m" hint-placeholder-count="3"><div style="display: flex; align-items: center; gap: 12px; min-height: 64px; border-bottom: 1px solid #F1EAF8"><span style="width: 12px; height: 12px; border-radius: 6px; background: {{m.c}}"></span><span style="font-size: 26px; font-weight: 800; min-width: 34px">{{m.v}}</span><span style="flex: 1; font-size: 16px; font-weight: 600">{{m.name}}<span style="display: block; font-size: 13px; font-weight: 400; color: #6B5E85">{{m.of}}</span></span></div></sc-for>
<p style="margin: 12px 0; font-size: 15px; line-height: 21px">Twice as many symptom days as the month before.</p>
</section>
</sc-if>
<sc-if value="{{ v1 }}" hint-placeholder-val="{{ false }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 18px"><div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85">PAST 12 WEEKS</div><h2 style="margin: 4px 0 6px; font-size: 20px; line-height: 25px; font-weight: 800">One symptom day a week, then four.</h2>
<svg role="img" aria-label="Symptom days per week over 12 weeks, rising to 4" viewBox="0 0 330 140" width="100%" height="150" style="display: block"><g stroke="#F1EAF8" stroke-width="1"><line x1="10" y1="16" x2="320" y2="16"></line><line x1="10" y1="68" x2="320" y2="68"></line><line x1="10" y1="120" x2="320" y2="120"></line></g><polygon points="10,94 38.2,120 66.4,94 94.6,94 122.8,94 151,94 179.2,94 207.4,68 235.6,94 263.8,94 292,16 320.2,16 320.2,120 10,120" fill="#F0527F" fill-opacity="0.14"></polygon><polyline points="10,94 38.2,120 66.4,94 94.6,94 122.8,94 151,94 179.2,94 207.4,68 235.6,94 263.8,94 292,16 320.2,16" fill="none" stroke="#F0527F" stroke-width="2.5" stroke-linejoin="round"></polyline><circle cx="320.2" cy="16" r="6" fill="#F0527F"></circle><g font-size="11" fill="#6B5E85"><text x="10" y="136">JUL</text><text x="140" y="136">AUG</text><text x="262" y="136">SEP</text></g></svg>
<p style="margin: 6px 0 0; font-size: 15px; line-height: 21px; color: #6B5E85">Average pain went from 5.0 in July to 7.5 in September.</p></section>
</sc-if>
<sc-if value="{{ v2 }}" hint-placeholder-val="{{ false }}">
<section style="background: #FFFFFF; border-radius: 22px; padding: 6px 16px">
<sc-for list="{{words}}" as="w" hint-placeholder-count="3"><div style="padding: 12px 0; border-bottom: 1px solid #F1EAF8"><div style="font-size: 13px; font-weight: 700; color: #6B5E85">{{w.d}}</div><p style="margin: 4px 0 0; font-family: 'New York', ui-serif, Georgia, serif; font-style: italic; font-size: 18px; line-height: 24px">{{w.t}}</p></div></sc-for>
</section>
</sc-if>
</div>
<div style="position: absolute; left: 16px; right: 16px; bottom: 26px; display: flex; flex-direction: column; gap: 10px">
<button style="height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif">Share my report</button>
<div role="tablist" aria-label="View" style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); background: rgba(255,255,255,0.92); border-radius: 30px; padding: 4px; box-shadow: 0 10px 28px rgba(60,30,90,0.2)">
<sc-for list="{{views}}" as="t" hint-placeholder-count="3"><button role="tab" aria-selected="{{t.on}}" onClick="{{t.pick}}" style="height: 48px; border: 0; border-radius: 26px; background: {{t.bg}}; color: {{t.fg}}; font: 700 15px -apple-system, system-ui, sans-serif; cursor: pointer">{{t.name}}</button></sc-for>
</div>
</div>
</div>
=====PRE=====
var view = st.view || 0; dim = false;
=====RET=====
R.v0 = view === 0; R.v1 = view === 1; R.v2 = view === 2;
R.views = ['Summary', 'Trends', 'My words'].map(function (n, i) { var on = i === view; return { name: n, on: on ? 'true' : 'false', bg: on ? '#2B2140' : 'transparent', fg: on ? '#FFFFFF' : '#2B2140', pick: set({ view: i }) }; });
R.words = [{ d: 'Thu 24 Sep · 9/10', t: '“I couldn’t move around or stand without help.”' }, { d: 'Wed 23 Sep · 8/10', t: '“I had to leave work and go home.”' }, { d: 'Mon 21 Sep · 8/10', t: '“I could not do the shopping or cook.”' }];
