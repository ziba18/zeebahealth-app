class Component extends DCLogic {
renderVals() {
var self = this, st = this.state || {};
var M = [
{name: 'Symptom days', v: '10', of: 'of 28 days', c: '#FF5C93', head: 'Symptoms on 10 of the last 28 days.', sub: 'Twice as many as the 28 days before, when it was 5.', bars: [1,1,4,4], about: 'A symptom day is any day you wrote a note.', q: 'How often?'},
{name: 'At 7/10 or worse', v: '7', of: 'of 10 symptom days', c: '#FFA91F', head: '7 of your 10 symptom days were at 7 out of 10 or worse.', sub: 'Average 7.5. The worst was 9, on 17 and 24 Sep.', bars: [1,0,2,4], about: 'You pick the number yourself each time you record.', q: 'How bad?'},
{name: 'Stopped me', v: '7', of: 'of 10 symptom days', c: '#2FCFC0', head: 'On 7 days it stopped you doing things.', sub: '\u201cI had to leave work and go home.\u201d Wed 23 Sep', bars: [1,0,2,4], about: 'Counted when you answer yes to \u201cDid it stop you doing things?\u201d', q: 'What does it stop?'}];
var sel = st.sel == null ? 0 : st.sel, pickExtra = {}, dim = true;
var W = ['28 Aug', '4 Sep', '11 Sep', '18 Sep'];
function set(o) { return function () { self.setState(o); }; }
@@PRE@@
var cur = M[sel];
var R = {
cur: cur, o0: !dim || sel === 0 ? 1 : 0.35, o1: !dim || sel === 1 ? 1 : 0.35, o2: !dim || sel === 2 ? 1 : 0.35,
ms: M.map(function (m, i) { var on = dim && i === sel; return { v: m.v, name: m.name, c: m.c, q: m.q, head: m.head, sub: m.sub, of: m.of, about: m.about, on: on ? 'true' : 'false', bg: on ? '#FFFFFF' : 'rgba(255,255,255,0.14)', fg: on ? '#2B2140' : '#FFFFFF', bd: '0', pick: function () { self.setState(Object.assign({ sel: i }, pickExtra)); } }; }),
bars: cur.bars.map(function (b, i) { return { h: (b * 26 + 4) + 'px', c: cur.c, l: W[i], n: String(b) }; })
};
@@RET@@
return R;
}
}
</script>
</body>
</html>
