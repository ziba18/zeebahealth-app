UX 20: guided walk-through
<div style="padding: 16px 16px 0">
<section aria-live="polite" style="background: #FFFFFF; border-radius: 26px; padding: 20px; box-shadow: 0 16px 30px -18px rgba(90,40,120,0.4)">
<div role="img" aria-label="{{stepAria}}" style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 6px"><sc-for list="{{steps}}" as="s" hint-placeholder-count="4"><span style="height: 6px; border-radius: 3px; background: {{s.c}}"></span></sc-for></div>
<div style="font-size: 13px; font-weight: 700; letter-spacing: 0.6px; color: #6B5E85; margin-top: 14px">{{stepKicker}}</div>
<h2 style="margin: 4px 0 6px; font-size: 22px; line-height: 28px; font-weight: 800">{{stepHead}}</h2>
<p style="margin: 0; font-size: 16px; line-height: 23px; color: #4A3F5E">{{stepText}}</p>
<div style="display: grid; grid-template-columns: 110px minmax(0, 1fr); gap: 10px; margin-top: 18px">
<button onClick="{{back}}" style="height: 54px; border: 0; border-radius: 27px; background: #F1EAF8; color: #2B2140; font: 700 16px -apple-system, system-ui, sans-serif; cursor: pointer">Back</button>
<button onClick="{{next}}" style="height: 54px; border: 0; border-radius: 27px; background: {{nextBg}}; color: #FFFFFF; font: 700 16px -apple-system, system-ui, sans-serif; cursor: pointer">{{nextLabel}}</button>
</div>
</section>
<p style="margin: 12px 4px 0; font-size: 13px; color: #6B5E85; text-align: center">The ring being explained lights up in the photo above.</p>
<button style="width: 100%; height: 48px; border: 0; background: transparent; color: #D6336C; font: 700 16px -apple-system, system-ui, sans-serif; margin-top: 4px">Skip and see everything</button>
</div>
=====PRE=====
var step = st.step || 0; sel = Math.min(step, 2); dim = step < 3;
=====RET=====
R.steps = [0, 1, 2, 3].map(function (i) { return { c: i <= step ? '#F0527F' : '#E6DBF3' }; });
R.stepAria = 'Step ' + (step + 1) + ' of 4';
R.stepKicker = step < 3 ? 'STEP ' + (step + 1) + ' OF 4 · ' + cur.name.toUpperCase() : 'STEP 4 OF 4 · READY';
R.stepHead = step < 3 ? cur.head : 'That is your evidence.';
R.stepText = step < 3 ? cur.sub + ' ' + cur.about : 'Three numbers, each from your own notes. Share them with your doctor, or show them on your screen in the room.';
R.back = set({ step: Math.max(0, step - 1) }); R.next = set({ step: step < 3 ? step + 1 : 0 });
R.nextLabel = step < 3 ? 'Next ›' : 'Share my report'; R.nextBg = step < 3 ? '#2B2140' : '#F0527F';
