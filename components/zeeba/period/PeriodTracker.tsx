// The period tracker: one optional tool, not a tab. It reads and writes the same bleeding days as
// "Add bleeding" on Today and the Evidence calendar, so there is one record, not two.
//   top       where she is now, in her own logged facts, and one tap for today
//   calendar  tap days to mark or unmark them, then Save (the "edit period dates" pattern from Flo and Clue)
//   history   each period she logged: dates, length, days since the one before, her highest pain number
// Logged facts only: no next-period date, no fertile window, no "regular / irregular".
// Off for women who don't have periods; bleeding can still be recorded from Today either way.
import React, { useMemo, useState } from 'react';
import { View } from 'react-native';
import { useRouter } from 'expo-router';
import { Button, Card, InlineError, ScreenLarge, Txt, showToast } from '../kit';
import { Icon } from '../../ui/Icon';
import { LogBleedingSheet } from '../LogBleedingSheet';
import { Group, GroupFooter, GroupHeading, GroupRow, GroupSwitchRow } from '../records/GroupedRows';
import { MonthCalendar, type DayMark } from '../timeline/MonthCalendar';
import { goBack, periodHref } from '../timeline/navigation';
import { colors, space } from '../../../constants/zeebaUI';
import { haptics } from '../../../lib/haptics';
import { usePeriodToolOn, usePeriodToolStore } from '../../../lib/periodTool';
import { addDays, diffDays, parseKey, todayKey } from '../../../lib/records/dates';
import { bleedingStatus, formatDay, formatRange } from '../../../lib/records/format';
import { usePageTitle } from '../../../lib/usePageTitle';
import { useRecordsStore } from '../../../stores/recordsStore';
import { CycleRing } from './CycleRing';
import { loggedPeriods, planPeriodEdit, spanText } from './periods';

const TITLE = 'Period tracker';
const days = (n: number) => `${n} ${n === 1 ? 'day' : 'days'}`;

/** One plain fact from her record: words on the left, her number on the right. Not a button. */
function Fact({ label, value }: { label: string; value: string }) {
  return (
    <View accessible accessibilityLabel={`${label}: ${value}`} style={{ flexDirection: 'row', alignItems: 'center', gap: space.md, minHeight: 56, paddingHorizontal: space.md, paddingVertical: space.sm }}>
      <Txt variant="body" style={{ flex: 1 }}>{label}</Txt>
      <Txt variant="body" color={colors.ink2} style={{ fontVariant: ['tabular-nums'] }}>{value}</Txt>
    </View>
  );
}

export function PeriodTracker({ from }: { from: string }) {
  const router = useRouter();
  usePageTitle(TITLE);
  const on = usePeriodToolOn();
  const setOn = usePeriodToolStore((s) => s.set);
  const periodDays = useRecordsStore((s) => s.records.period_day);
  const symptoms = useRecordsStore((s) => s.records.symptom);
  const savePeriodDays = useRecordsStore((s) => s.savePeriodDays);
  const deletePeriodDay = useRecordsStore((s) => s.deletePeriodDay);

  const today = todayKey();
  const [month, setMonth] = useState(() => {
    const t = parseKey(today);
    return { y: t.y, m0: t.m0 };
  });
  /** Taps not saved yet: date → marked or not. Days she has not touched are absent. */
  const [draft, setDraft] = useState<Record<string, boolean>>({});
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [sheetFor, setSheetFor] = useState<string | null>(null);

  const back = () => goBack(router, from);
  const logged = useMemo(() => new Map(periodDays.map((r) => [r.data.date, r.data])), [periodDays]);
  const periods = useMemo(() => loggedPeriods(periodDays, symptoms), [periodDays, symptoms]);

  const wanted = useMemo(() => {
    const set = new Set(logged.keys());
    for (const [d, marked] of Object.entries(draft)) { if (marked) set.add(d); else set.delete(d); }
    return set;
  }, [logged, draft]);
  const adding = [...wanted].filter((d) => !logged.has(d)).length;
  const removing = [...logged.keys()].filter((d) => !wanted.has(d)).length;
  const changed = adding + removing > 0;

  const marks = useMemo(() => {
    const out: Record<string, DayMark> = {};
    for (const d of wanted) {
      const saved = logged.get(d);
      out[d] = { notes: 0, hasEntries: true, bleeding: saved && bleedingStatus(saved) === 'spotting' ? 'spotting' : 'bleeding' };
    }
    return out;
  }, [wanted, logged]);

  const toggle = (key: string) => {
    if (key > today || saving) return;
    haptics.selection();
    setError('');
    setDraft((cur) => {
      const next = { ...cur };
      const marked = !wanted.has(key);
      if (marked === logged.has(key)) delete next[key]; // back to what is saved: no longer a change
      else next[key] = marked;
      return next;
    });
  };

  const save = async (target: Set<string>, done: string) => {
    if (saving) return;
    const plan = planPeriodEdit(periodDays, target);
    setSaving(true);
    setError('');
    try {
      if (plan.save.length) await savePeriodDays(plan.save);
      const removed = await Promise.allSettled(plan.remove.map((d) => deletePeriodDay(d)));
      if (removed.some((r) => r.status === 'rejected')) throw new Error('Some days could not be removed');
      setDraft({});
      haptics.success();
      showToast(done);
    } catch {
      // What did save is already on her record; her other taps stay on the calendar to try again.
      setError('Some of that didn’t save. Check your connection and try again.');
    } finally {
      setSaving(false);
    }
  };

  const shift = (n: number) => {
    const t = month.m0 + n;
    setMonth({ y: month.y + Math.floor(t / 12), m0: ((t % 12) + 12) % 12 });
  };

  if (!on) {
    return (
      <ScreenLarge title={TITLE} back={{ label: from, onPress: back }}>
        <Card style={{ gap: space.md, padding: space.lg }}>
          <Txt variant="title" accessibilityRole="header">This tool is off</Txt>
          <Txt variant="body" color={colors.ink2}>
            Not everyone has periods, so this is something you switch on. If you do have them, it keeps your period dates in one place, next to your pain record.
          </Txt>
          <Button label="Turn on the period tracker" icon="droplet" onPress={() => setOn(true)} />
        </Card>
        <Txt variant="secondary" style={{ marginTop: space.lg, paddingHorizontal: space.xs }}>
          Any bleeding can still go on your record without it: use Bleeding on Today.
        </Txt>
      </ScreenLarge>
    );
  }

  // Where she is now, from her own days.
  const latest = periods[0];
  const todayLogged = logged.has(today);
  const yesterdayLogged = logged.has(addDays(today, -1));
  const inPeriod = !!latest && latest.end === today;
  const headline =
    !latest ? 'No periods logged yet'
    : inPeriod ? `Period, day ${diffDays(latest.start, today) + 1}`
    : `${days(diffDays(latest.start, today))} since your last period started`;
  const line =
    !latest ? 'Tap the days you bled on the calendar below. A guess for past months is fine.'
    : inPeriod ? `Started ${formatDay(latest.start)}.`
    : `Last period: ${formatRange(latest.start, latest.end)}, ${days(latest.days)}.`;

  const lengths = periods.map((p) => p.days);
  const gaps = periods.map((p) => p.gap).filter((g): g is number => g != null);
  const changeText = [adding ? `Add ${days(adding)}` : '', removing ? `${adding ? 'remove' : 'Remove'} ${days(removing)}` : '']
    .filter(Boolean).join(', ');

  return (
    <ScreenLarge title={TITLE} back={{ label: from, onPress: back }}>
      <Card edge="clay" style={{ gap: space.sm, padding: space.lg }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: space.xs }}>
          <Icon name="droplet" size={18} color={colors.clay} />
          <Txt variant="eyebrow" color={colors.ink2}>{formatDay(today)}</Txt>
        </View>
        <Txt variant="hero" accessibilityRole="header">{headline}</Txt>
        <Txt variant="secondary">{line}</Txt>
        <View style={{ gap: space.xs, marginTop: space.xs }}>
          {todayLogged ? (
            <Button label="Add flow or a note for today" icon="pencil" variant="secondary" onPress={() => setSheetFor(today)} />
          ) : (
            <>
              <Button
                label={yesterdayLogged ? 'Still bleeding today' : 'My period started today'}
                icon="droplet"
                loading={saving && !changed}
                disabled={saving || changed}
                onPress={() => save(new Set([...logged.keys(), today]), 'Saved. Today is on your record.')}
              />
              <Button label="Add spotting, flow or a note instead" variant="text" small onPress={() => setSheetFor(today)} />
            </>
          )}
        </View>
      </Card>

      {latest ? (
        <>
          <GroupHeading title="Where you are in your cycle" style={{ marginTop: space.xl }} />
          <CycleRing day={diffDays(latest.start, today) + 1} bleedingToday={todayLogged} />
        </>
      ) : null}

      <GroupHeading title="Your period days" style={{ marginTop: space.xl }} />
      <Card style={{ padding: space.sm, gap: space.sm }}>
        <MonthCalendar
          year={month.y}
          month0={month.m0}
          marks={marks}
          onPrev={() => shift(-1)}
          onNext={() => shift(1)}
          onDayPress={toggle}
          dayHint="Marks or unmarks this day"
        />
        {changed ? (
          <View style={{ gap: space.xs, paddingHorizontal: space.xs, paddingBottom: space.xs }} accessibilityLiveRegion="polite">
            <Txt variant="secondary" color={colors.ink}>{`${changeText}. Not saved yet.`}</Txt>
            <View style={{ flexDirection: 'row', gap: space.xs }}>
              <Button label="Undo" variant="secondary" disabled={saving} onPress={() => { setDraft({}); setError(''); }} style={{ flex: 1 }} />
              <Button label="Save" icon="check" loading={saving} onPress={() => save(wanted, 'Saved. Your period days are on your record.')} style={{ flex: 2 }} />
            </View>
          </View>
        ) : (
          <Txt variant="caption" color={colors.ink2} style={{ paddingHorizontal: space.xs, paddingBottom: space.xs }}>
            Tap a day to mark it. Tap it again to unmark it.
          </Txt>
        )}
        <InlineError message={error} style={{ paddingHorizontal: space.xs }} />
      </Card>

      {periods.length ? (
        <>
          <GroupHeading title="What your record shows" style={{ marginTop: space.xl }} />
          <Group>
            <Fact label="Periods logged" value={String(periods.length)} />
            <Fact label="How long they last" value={spanText(lengths)} />
            {gaps.length ? <Fact label="From one start to the next" value={spanText(gaps)} /> : null}
          </Group>

          <GroupHeading title="Your periods" style={{ marginTop: space.xl }} />
          <Group edge="clay">
            {periods.map((p) => {
              const range = formatRange(p.start, p.end);
              const detail = [
                days(p.days),
                p.flows,
                p.worstPain != null ? `Pain up to ${p.worstPain}/10` : '',
                p.gap != null ? `${days(p.gap)} since the one before` : '',
              ].filter(Boolean).join(' · ');
              return (
                <GroupRow
                  key={p.start}
                  label={range}
                  detail={detail}
                  accessibilityLabel={`${range}. ${detail}`}
                  onPress={() => router.push(periodHref(p.start, TITLE) as any)}
                />
              );
            })}
          </Group>
          <GroupFooter>These dates are already in the report for your doctor.</GroupFooter>
        </>
      ) : null}

      <Group style={{ marginTop: space.xl }}>
        <GroupSwitchRow
          icon="droplet"
          label="Period tracker"
          detail="Turn it off if you don’t have periods. Days you have saved stay on your record."
          value
          onChange={(v) => { if (!v) { setOn(false); setDraft({}); } }}
        />
      </Group>
      <GroupFooter>This shows the days you logged. It doesn’t predict your next period.</GroupFooter>

      <LogBleedingSheet visible={sheetFor != null} date={sheetFor ?? undefined} onClose={() => setSheetFor(null)} />
    </ScreenLarge>
  );
}
