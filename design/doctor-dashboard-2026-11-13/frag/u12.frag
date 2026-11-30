UX 12: tap a day
<div style="padding: 16px 16px 0">
<div style="display: flex; justify-content: space-between; align-items: baseline"><span style="font-size: 18px; font-weight: 700">This week</span><span style="font-size: 13px; color: #6B5E85">Tap a day</span></div>
<div style="display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); text-align: center; font-size: 11px; font-weight: 700; color: #6B5E85; margin-top: 10px">
<sc-for list="{{week}}" as="d" hint-placeholder-count="7">
<button aria-label="{{d.aria}}" onClick="{{d.pick}}" style="border: 0; background: transparent; padding: 0; font: inherit; color: inherit; cursor: pointer; min-height: 66px"><div>{{d.wd}}</div><div style="margin: 6px auto 0; width: 40px; height: 40px; border-radius: 20px; background: {{d.bg}}; color: {{d.fg}}; border: {{d.bd}}; box-sizing: border-box; display: flex; align-items: center; justify-content: center; font-size: 15px">{{d.n}}</div><div style="font-size: 11px; margin-top: 3px; color: #D6336C; height: 14px">{{d.p}}</div></button>
</sc-for>
</div>
<section aria-live="polite" style="background: #FFFFFF; border-radius: 22px; padding: 18px; margin-top: 12px">
<div style="display: flex; align-items: center; gap: 10px"><span style="height: 34px; padding: 0 14px; border-radius: 17px; background: {{dayChip}}; color: {{dayInk}}; font-weight: 800; font-size: 17px; display: flex; align-items: center">{{dayValue}}</span><span style="font-size: 17px; font-weight: 700">{{dayDate}}</span></div>
<p style="margin: 10px 0 0; font-family: 'New York', ui-serif, Georgia, serif; font-style: italic; font-size: 20px; line-height: 27px">{{dayWords}}</p>
<div style="display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px"><sc-for list="{{dayTags}}" as="t" hint-placeholder-count="2"><span style="background: #F6F0FB; border-radius: 14px; padding: 6px 12px; font-size: 13px; font-weight: 600">{{t.t}}</span></sc-for></div>
</section>
<button style="width: 100%; height: 54px; border: 0; border-radius: 27px; background: #F0527F; color: #FFFFFF; font: 700 17px -apple-system, system-ui, sans-serif; margin-top: 14px">Share my report</button>
</div>
=====PRE=====
var day = st.day == null ? 6 : st.day; dim = false;
=====RET=====
var wd = ['F', 'S', 'S', 'M', 'T', 'W', 'T'], full = ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'], n = [18, 19, 20, 21, 22, 23, 24], p = [0, 7, 0, 8, 0, 8, 9];
var words = { 1: 'I had to lie down for the afternoon.', 3: 'I could not do the shopping or cook.', 5: 'I had to leave work and go home.', 6: 'I couldn’t move around or stand without help.' };
var legs = { 5: 1, 6: 1 }, v = p[day];
R.week = n.map(function (x, i) { var hi = p[i] > 0, on = i === day; return { wd: wd[i], n: String(x), p: hi ? p[i] + '/10' : '', bg: on ? '#F0527F' : hi ? '#FBDCE6' : 'transparent', fg: on ? '#FFFFFF' : '#2B2140', bd: on ? '0' : '1.5px dashed #F0527F', aria: full[i] + ' ' + x + ' September: ' + (hi ? p[i] + ' out of 10' : 'no note'), pick: set({ day: i }) }; });
R.dayDate = full[day] + ' ' + n[day] + ' Sep'; R.dayValue = v ? v + '/10' : 'No note'; R.dayChip = v ? '#F0527F' : '#EFE8F6'; R.dayInk = v ? '#FFFFFF' : '#2B2140';
R.dayWords = v ? '“' + words[day] + '”' : 'Nothing written this day.';
R.dayTags = v ? [{ t: 'Lower tummy' }].concat(legs[day] ? [{ t: 'Legs' }] : []).concat([{ t: 'Stopped me' }, { t: day < 6 ? 'Bleeding' : 'No bleeding' }]) : [{ t: 'Bleeding' }];
