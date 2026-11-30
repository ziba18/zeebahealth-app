import json,sys
D=json.load(open('gallery-data.json'))
# n: (ux, shelf, legal, good, weak)
S={
13:(98,9,'Wording clear; consent needs the company name','98 out of 100 from the tester, the only direction above 95, and 9 out of 10 from the benchmark judge. The whole journey in your house look. Numbers on an arc for the daily check-in, a pelvis map with a rating for each place, a report page laid out in the order a GP reads, and the screens every other direction leaves out. The benchmark judge called its doctor page the best screen produced.','It is a mock-up, not a product: Wren needs commissioned poses, the photographs need a real shoot, and motion cannot be judged from still screens.'),
1:(92,8,'Wording clear; photo is a stand-in','Closest to the app as it is built today, so the cheapest to ship. Feels like part of the iPhone. Evidence and blood tests could sit beside Apple Health.','Correct more than lovable: little delight, and Wren\'s glossy look sits oddly on a flat Apple layout.'),
2:(91.5,8,'Wording clear; photo is a stand-in','The most faithful to its reference. The doctor page ("Summary for your visit") is plain, dependable and reads like something from the health service.','No warmth anywhere. As a whole app it risks "basic" again; it may be the right look for the doctor side only.'),
3:(89.5,9,'Clear, and faceless so it could ship as drawn','Joint top with the benchmark judge. The report she is building is the hero from the first screen; grown-up teal and serif; modelled on Balance, the one UK app women already praise for its GP report.','Small text and pale controls cost it points with the tester; it is the least like your current app, so the most work to build.'),
4:(89.5,7.5,'Wording clear; photo is a stand-in','Works the way Flo works: week strip, round day hero, round symptom tiles. Nothing to learn for millions of women.','Today is busy, and its icons are not at Flo\'s level of illustration. Lowest with the benchmark judge.'),
5:(89,8.5,'Clear, and faceless so it could ship as drawn','The only direction with a voice of its own: a full-bleed photograph, confident serif headlines, cream paper. Looks like nothing else in the category.','Depends on photography you do not have yet (the welcome now shows a woman from behind at a window, as a stand-in); the tester marks it down for small text and for feeling less like an iPhone app.'),
6:(90.5,8,'Wording clear; photo is a stand-in','Friendly and orderly like Bearable: colour-coded rows, chunky number keys, clear counts. Tests a cooler main colour (blue with teal actions).','Several colours compete; less distinctive than the others.'),
7:(91.5,8,'Wording clear; photo is a stand-in','Wren does the asking, one big thing per screen, chunky buttons, a path that only goes forward. The friendliest first run.','Wren has one body with different faces; it needs properly drawn poses to carry a whole app.'),
8:(90,8.5,'Wording clear; photo is a stand-in','Calm and tidy, with the strongest single idea for the doctor page: a month grid like the diary a university hospital endometriosis clinic asks patients to bring.','The month grid is dense on a phone; better as a page of the PDF.'),
9:(91,8,'Wording clear; photo is a stand-in','A generous, warm home and a step-by-step "Prepare for my visit" that ends on a card in her own words.','Inspired by its references more than modelled on them; the visit steps are a header, not yet a flow.'),
10:(91.5,8.5,'Wording clear; photo is a stand-in','Quiet and precise. Its pain control (numbers on an arc around a large numeral) was judged the best of the set and went into the flagship.','Cooler in feeling; the arc\'s beads are slightly under full size.'),
11:(91,8,'Clear, and faceless so it could ship as drawn','Built for the worst pain day and the least confident user: one question, eleven large round numbers, six big body buttons. Almost nothing to work out.','There is less to explore on a good day, and its chart labels are small.'),
12:(89,8.5,'Clear, and faceless so it could ship as drawn','The body map is the app. She taps the pelvis close-up, rates each place, and the same drawing carries day counts into Evidence and the doctor page. No competitor has a pelvis-level map.','Asks where and how bad together, which the tester marks down; the map idea is now shared with every direction.'),
}
S.update(json.load(open('scores-override.json')) if len(sys.argv)>1 else {})
for d in D['directions']:
    if d['n'] not in S: continue
    s=S[d['n']]
    d['ux'],d['shelf'],d['legal'],d['good'],d['weak']=s
    d['pick']=d['n'] in (13,3,5)
rows=sorted([d for d in D['directions'] if d['n'] in S],key=lambda d:(-d['ux'],-d['shelf']))
D['text']['LEAGUE']='<div class="tw"><table><tr><th>Direction</th><th class="n">UX scorecard /100</th><th class="n">Beside the real apps /10</th><th>Wording check</th></tr>'+''.join(f'<tr><td><a href="#d{d["n"]}">{d["n"]} · {d["name"]}</a></td><td class="n">{d["ux"]}</td><td class="n">{d["shelf"]}</td><td>{d["legal"]}</td></tr>' for d in rows)+'</table></div>'
json.dump(D,open('gallery-data.json','w'),indent=1,ensure_ascii=False)
print('filled')
