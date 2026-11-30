UX 09: cards flip to explain
<div style="padding: 16px 16px 0; display: flex; flex-direction: column; gap: 10px">
<p style="margin: 0; font-size: 14px; color: #6B5E85; text-align: center">Tap a card to turn it over.</p>
<sc-for list="{{cards}}" as="k" hint-placeholder-count="3">
<button aria-pressed="{{k.on}}" onClick="{{k.pick}}" style="min-height: 112px; border: 0; border-radius: 22px; background: {{k.bg}}; color: {{k.fg}}; padding: 16px; text-align: left; font: 400 15px -apple-system, system-ui, sans-serif; cursor: pointer; display: flex; align-items: center; gap: 14px; box-shadow: 0 12px 22px -16px rgba(90,40,120,0.5)">
<span style="font-size: 44px; font-weight: 800; min-width: 54px; text-align: center">{{k.big}}</span>
<span style="flex: 1"><span style="display: block; font-size: 17px; font-weight: 700">{{k.title}}</span><span style="display: block; font-size: 14px; line-height: 20px; margin-top: 2px; opacity: 0.85">{{k.text}}</span></span>
<span aria-hidden="true" style="font-size: 18px; opacity: 0.7">⟲</span>
</button>
</sc-for>
<button style="height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 4px">Share my report</button>
</div>
=====PRE=====
var flip = st.flip == null ? 1 : st.flip; dim = false;
=====RET=====
R.cards = M.map(function (m, i) { var back = i === flip; return { on: back ? 'true' : 'false', bg: back ? '#2B2140' : '#FFFFFF', fg: back ? '#FFFFFF' : '#2B2140', big: back ? '?' : m.v, title: back ? 'What this means' : m.name, text: back ? m.about + ' ' + m.sub : m.of, pick: set({ flip: back ? -1 : i }) }; });
