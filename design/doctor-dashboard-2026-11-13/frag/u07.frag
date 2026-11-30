UX 07: jump chips
<div>
<div role="tablist" aria-label="Jump to" style="display: flex; gap: 8px; padding: 12px 16px; background: rgba(243,227,236,0.96); border-bottom: 1px solid #E3D5EE">
<sc-for list="{{chips}}" as="c" hint-placeholder-count="4">
<button role="tab" aria-selected="{{c.on}}" onClick="{{c.pick}}" style="height: 44px; padding: 0 16px; border: 0; border-radius: 22px; background: {{c.bg}}; color: {{c.fg}}; font: 600 15px -apple-system, system-ui, sans-serif; cursor: pointer">{{c.name}}</button>
</sc-for>
</div>
<div style="padding: 14px 16px 0; display: flex; flex-direction: column; gap: 12px">
<sc-for list="{{secs}}" as="s" hint-placeholder-count="4">
<section style="background: #FFFFFF; border-radius: 22px; padding: 16px; border: {{s.bd}}">
<div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85">{{s.kicker}}</div>
<h2 style="margin: 4px 0 4px; font-size: 19px; line-height: 24px; font-weight: 800">{{s.title}}</h2>
<p style="margin: 0; font-size: 15px; line-height: 21px; color: #6B5E85">{{s.text}}</p>
</section>
</sc-for>
</div>
</div>
=====PRE=====
var chip = st.chip || 0; dim = false;
=====RET=====
var S = [
{ name: 'Overview', kicker: 'OVERVIEW', title: 'Symptoms on 10 of the last 28 days.', text: 'Seven of them at 7 out of 10 or worse. Twice as many days as the month before.' },
{ name: 'Trend', kicker: 'TREND · 12 WEEKS', title: 'One day a week, then four.', text: 'About one symptom day a week since July, then four in each of the last two weeks.' },
{ name: 'Days', kicker: 'DAY BY DAY', title: 'Worst days: 17 and 24 Sep, 9 out of 10.', text: 'Other days at 7 or more: 2, 13, 19, 21 and 23 Sep.' },
{ name: 'Words', kicker: 'IN MY WORDS', title: '“I had to leave work and go home.”', text: 'Wed 23 Sep · 8 out of 10. On 7 of 10 days it stopped you doing things.' }];
R.chips = S.map(function (s, i) { var on = i === chip; return { name: s.name, on: on ? 'true' : 'false', bg: on ? '#2B2140' : '#FFFFFF', fg: on ? '#FFFFFF' : '#2B2140', pick: set({ chip: i }) }; });
R.secs = S.slice(chip).concat(S.slice(0, chip)).map(function (s, i) { return { kicker: s.kicker, title: s.title, text: s.text, bd: i === 0 ? '2px solid #F0527F' : '2px solid transparent' }; });
