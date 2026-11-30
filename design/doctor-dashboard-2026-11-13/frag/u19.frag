UX 19: my view and the doctor's view
<div>
<div style="padding: 14px 16px 0">
<div role="tablist" aria-label="Who is looking" style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); background: #E6DBF3; border-radius: 14px; padding: 3px">
<sc-for list="{{modes}}" as="t" hint-placeholder-count="2"><button role="tab" aria-selected="{{t.on}}" onClick="{{t.pick}}" style="height: 44px; border: 0; border-radius: 11px; background: {{t.bg}}; box-shadow: {{t.sh}}; color: #2B2140; font: 600 15px -apple-system, system-ui, sans-serif; cursor: pointer">{{t.name}}</button></sc-for>
</div>
<section style="background: #FFFFFF; border-radius: 22px; padding: 6px 16px; margin-top: 14px">
<sc-for list="{{ms}}" as="m" hint-placeholder-count="3"><div style="display: flex; align-items: center; gap: 12px; min-height: 64px; border-bottom: 1px solid #F1EAF8"><span style="width: 12px; height: 12px; border-radius: 6px; background: {{m.c}}"></span><span style="font-size: 26px; font-weight: 800; min-width: 34px">{{m.v}}</span><span style="flex: 1; font-size: 16px; font-weight: 600">{{m.name}}<span style="display: block; font-size: 13px; font-weight: 400; color: #6B5E85">{{m.of}}</span></span></div></sc-for>
<p style="margin: 12px 0; font-family: 'New York', ui-serif, Georgia, serif; font-style: italic; font-size: 18px; line-height: 24px">“I had to leave work and go home.”</p>
</section>
</div>
<sc-if value="{{ doc }}" hint-placeholder-val="{{ true }}">
<section aria-label="Doctor's view" style="position: absolute; inset: 0; background: #FFFFFF; color: #000000; padding: 56px 22px 0; box-sizing: border-box">
<div style="display: flex; justify-content: space-between; align-items: center"><span style="font-size: 13px; font-weight: 700; letter-spacing: 0.8px">SYMPTOM SUMMARY</span><button onClick="{{mine}}" style="height: 44px; padding: 0 16px; border: 1.5px solid #000000; border-radius: 22px; background: #FFFFFF; color: #000000; font: 600 15px -apple-system, system-ui, sans-serif; cursor: pointer">Back to my view</button></div>
<h1 style="margin: 12px 0 2px; font-size: 26px; font-weight: 800">Sam</h1>
<div style="font-size: 14px; color: #3A3A3C">28 Aug – 24 Sep 2026 · 18 notes since 26 Jun</div>
<div style="border-top: 2px solid #000000; margin-top: 14px">
<sc-for list="{{docRows}}" as="r" hint-placeholder-count="6"><div style="display: flex; justify-content: space-between; align-items: baseline; min-height: 52px; border-bottom: 1px solid #C7C7CC; font-size: 17px"><span>{{r.k}}</span><span style="font-size: 22px; font-weight: 800">{{r.v}}</span></div></sc-for>
</div>
<p style="margin: 16px 0 0; font-size: 17px; line-height: 24px">“I couldn’t move around or stand without help.” <span style="color: #3A3A3C">24 Sep, 9 out of 10.</span></p>
<p style="margin: 18px 0 0; font-size: 13px; color: #3A3A3C">Recorded by the patient. Evidence, never a diagnosis.</p>
</section>
</sc-if>
</div>
=====PRE=====
var doc = st.doc == null ? true : st.doc; dim = false;
=====RET=====
R.doc = doc; R.mine = set({ doc: false });
R.modes = ['My view', 'Doctor’s view'].map(function (n, i) { var on = (i === 1) === doc; return { name: n, on: on ? 'true' : 'false', bg: on ? '#FFFFFF' : 'transparent', sh: on ? '0 1px 3px rgba(0,0,0,0.14)' : 'none', pick: set({ doc: i === 1 }) }; });
R.docRows = [{ k: 'Days with symptoms', v: '10 of 28' }, { k: 'Days at 7/10 or worse', v: '7' }, { k: 'Average pain', v: '7.5 / 10' }, { k: 'Worst day', v: '9 / 10' }, { k: 'Days it stopped activity', v: '7' }, { k: 'Days of bleeding', v: '6' }];
