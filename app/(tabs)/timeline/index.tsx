// Evidence tab: Overview (dashboard + charts) · Notes (filterable feed grouped by week) · Calendar (month + DaySheet).
import { WrenSays } from '../../../components/zeeba/motion';
import { usePageTitle } from '../../../lib/usePageTitle';
import React, { useEffect, useMemo, useRef, useState } from 'react';
import { View, type ScrollViewInstance } from 'react-native';
import { useRouter } from 'expo-router';
import {
  AddButton, Button, ChipGroup, EmptyState, FadeIn, HeaderAvatar, InlineError, SkeletonCards, ScreenLarge, SegmentedControl, Txt,
} from '../../../components/zeeba/kit';
import { LogBleedingSheet } from '../../../components/zeeba/LogBleedingSheet';
import { DaySheet } from '../../../components/zeeba/timeline/DaySheet';
import { GhostEntry } from '../../../components/zeeba/timeline/GhostEntry';
import { PatternsView } from '../../../components/zeeba/timeline/PatternsView';
import { RecentStrip } from '../../../components/zeeba/timeline/RecentStrip';
import { EntryCard } from '../../../components/zeeba/timeline/EntryCard';
import { MonthCalendar, type DayMark } from '../../../components/zeeba/timeline/MonthCalendar';
import {
  EMPTY_FILTER_TEXT, buildFeed, filterFeed, inArea, groupFeed, itemsOnDay, mergeBleedingRuns, type FeedItem, type ListItem,
} from '../../../components/zeeba/timeline/feed';
import {
  AFTER_SHEET_MS, bleedingHref, entryHref, periodHref, periodTrackerHref, recordHref,
} from '../../../components/zeeba/timeline/navigation';
import { AREA_FILTERS, TIMELINE_FILTERS, useTimelineSession, type TimelineFilter, type TimelineMode } from '../../../components/zeeba/timeline/session';
import { font, colors, fonts, severityColor, space } from '../../../constants/zeebaUI';
import { openCapture } from '../../../lib/captureStore';
import { usePeriodToolOn } from '../../../lib/periodTool';
import { mondayOf, parseKey, todayKey } from '../../../lib/records/dates';
import { bleedingStatus, noteCount, notesLabel, worstOf } from '../../../lib/records/format';
import { useAuthStore } from '../../../stores/authStore';
import { useRecordsStore } from '../../../stores/recordsStore';

const MODES: { value: TimelineMode; label: string }[] = [
  { value: 'patterns', label: 'Overview' },
  { value: 'list', label: 'Notes' },
  { value: 'month', label: 'Calendar' },
];

const dayWord = (n: number) => `${n} ${n === 1 ? 'day' : 'days'}`;
const keyRow = { flexDirection: 'row', alignItems: 'center', gap: space.xs } as const;
const keySwatch = { width: 16, height: 16, borderRadius: 8 } as const;

export default function TimelineScreen() {
  const router = useRouter();
  usePageTitle('Evidence');
  const { mode, setMode, filter, setFilter, focusWeek, setFocusWeek } = useTimelineSession();
  const scrollRef = useRef<ScrollViewInstance | null>(null);
  const symptom = useRecordsStore((s) => s.records.symptom);
  const loadError = useRecordsStore((s) => s.error);
  const loadedFor = useRecordsStore((s) => s.loadedFor);
  const load = useRecordsStore((s) => s.load);
  const loading = useRecordsStore((s) => s.loading);
  const userId = useAuthStore((s) => s.user?.id);
  const periodDay = useRecordsStore((s) => s.records.period_day);
  const appointment = useRecordsStore((s) => s.records.appointment);
  const medicine = useRecordsStore((s) => s.records.medicine);

  const feed = useMemo(
    () => buildFeed({ symptom, period_day: periodDay, appointment, medicine }),
    [symptom, periodDay, appointment, medicine],
  );

  const [month, setMonth] = useState(() => {
    const t = parseKey(todayKey());
    return { y: t.y, m0: t.m0 };
  });
  const [day, setDay] = useState<string | null>(null);
  const [bleedingFor, setBleedingFor] = useState<{ date?: string } | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const later = (fn: () => void) => {
    if (timer.current) clearTimeout(timer.current);
    timer.current = setTimeout(fn, AFTER_SHEET_MS);
  };
  React.useEffect(() => () => { if (timer.current) clearTimeout(timer.current); }, []);

  const open = (item: ListItem) => {
    switch (item.kind) {
      case 'symptom': router.push(entryHref(item.rec.id) as any); break;
      case 'bleeding': router.push(bleedingHref(item.date) as any); break;
      case 'bleedingRun': router.push(periodHref(item.start) as any); break;
      case 'appointment': router.push(recordHref('appointments', item.rec.id) as any); break;
      case 'medicine': router.push(recordHref('medicines', item.rec.id) as any); break;
    }
  };

  // A quiet plum glyph, not a filled disc (V16). Hidden while the empty List shows its own
  // "Add a note" button, so there is only one primary for one action.
  const waiting = loading && !loadedFor;
  // A failed first load must not fall through to the empty states ("Add a note"): the record may be fine.
  const failed = !!loadError && !loadedFor && !waiting;
  const emptyList = (mode === 'list' || mode === 'patterns') && feed.length === 0 && !waiting && !failed;
  const header = emptyList ? undefined : <AddButton label="Add a note" onPress={() => openCapture()} />;

  return (
    <ScreenLarge title="Evidence" scrollRef={scrollRef} left={<HeaderAvatar />} right={header} contentStyle={emptyList ? { flexGrow: 1 } : undefined}>
      {loadError && !loadedFor ? (
        <InlineError message={loadError} onRetry={userId ? () => load(userId) : undefined} style={{ marginBottom: space.md }} />
      ) : null}
      <SegmentedControl accessibilityLabel="Evidence view" options={MODES} value={mode} onChange={setMode} />
      {waiting ? (
        <View style={{ marginTop: space.lg }}><SkeletonCards count={3} label="Loading your timeline" /></View>
      ) : failed ? null : mode === 'list' ? (
        <ListView feed={feed} symptoms={symptom} filter={filter} setFilter={setFilter} onOpen={open} focusWeek={focusWeek} onFocused={() => setFocusWeek(null)} scrollRef={scrollRef} />
      ) : mode === 'patterns' ? (
        feed.length === 0 ? <NothingYet /> : <PatternsView onOpen={(f) => { setFilter(f); setMode('list'); }} onOpenWeek={(w) => { setFilter('Symptoms'); setFocusWeek(w); setMode('list'); }} />
      ) : (
        <MonthView
          feed={feed}
          symptomDates={symptom}
          periodDays={periodDay}
          month={month}
          setMonth={setMonth}
          onDayPress={setDay}
          onLogPeriod={() => setBleedingFor({})}
          onPeriodTracker={() => router.push(periodTrackerHref() as any)}
        />
      )}

      <DaySheet
        day={day}
        items={day ? itemsOnDay(feed, day) : []}
        onClose={() => setDay(null)}
        onOpenItem={(item) => { setDay(null); later(() => open(item)); }}
        onAddNote={(d) => { setDay(null); later(() => openCapture({ date: d })); }}
        onLogBleeding={(d) => { setDay(null); later(() => setBleedingFor({ date: d })); }}
      />
      <LogBleedingSheet
        visible={bleedingFor != null}
        date={bleedingFor?.date}
        onClose={() => setBleedingFor(null)}
      />
    </ScreenLarge>
  );
}

// ---- Empty ----------------------------------------------------------------------------------

/** Nothing recorded at all: Wren points the way to Today, with one button. Nothing here says she is behind. */
function NothingYet() {
  const router = useRouter();
  return (
    <View style={{ flexGrow: 1, justifyContent: 'center', gap: space.lg, paddingBottom: space.xxxl }}>
      <WrenSays
        side="top"
        mood="point"
        pointAt="left"
        size={132}
        textVariant="title"
        header
        text="Your evidence starts on Today."
        bubbleStyle={{ alignSelf: 'stretch', alignItems: 'center' }}
      >
        <Txt variant="secondary" style={{ textAlign: 'center' }}>Each entry you save lines up here by date, and turns into charts.</Txt>
      </WrenSays>
      <Button label="Go to Today" icon="sun" onPress={() => router.navigate('/(tabs)/today' as any)} style={{ minHeight: 56 }} />
    </View>
  );
}

// ---- List -----------------------------------------------------------------------------------

function ListView({
  feed, symptoms, filter, setFilter, onOpen, focusWeek, onFocused, scrollRef,
}: {
  focusWeek: { from: string; to: string } | null;
  onFocused: () => void;
  scrollRef: React.RefObject<ScrollViewInstance | null>;
  feed: FeedItem[];
  symptoms: ReturnType<typeof useRecordsStore.getState>['records']['symptom'];
  filter: (typeof TIMELINE_FILTERS)[number];
  setFilter: (f: (typeof TIMELINE_FILTERS)[number]) => void;
  onOpen: (item: ListItem) => void;
}) {
  const options = useMemo(
    () => TIMELINE_FILTERS.filter((f) => !AREA_FILTERS.includes(f) || feed.some((i) => inArea(i, f as 'Tiredness'))),
    [feed],
  );
  const groups = useMemo(() => groupFeed(mergeBleedingRuns(filterFeed(feed, filter))), [feed, filter]);
  // Patterns week bar -> scroll to that week's group (y = this view's offset + the group's offset).
  const rootY = useRef(0);
  const groupY = useRef<Record<string, number>>({});
  // The tapped bar is a rolling 7 days; the list groups by calendar week (Monday). Aim at the oldest week group
  // that starts inside the range, else the group the range's first day falls in. No match: drop the request.
  const lo = focusWeek ? `w:${focusWeek.from}` : '';
  const hi = focusWeek ? `w:${focusWeek.to}` : '';
  const targetKey = focusWeek
    ? [...groups].reverse().find((g) => g.key >= lo && g.key <= hi)?.key
      ?? groups.find((g) => g.key === `w:${mondayOf(focusWeek.from)}`)?.key ?? null
    : null;
  const jump = () => {
    if (!targetKey || groupY.current[targetKey] == null) return;
    scrollRef.current?.scrollTo({ y: Math.max(0, rootY.current + groupY.current[targetKey] - space.md), animated: false });
    onFocused();
  };
  useEffect(() => {
    if (focusWeek && !targetKey) onFocused();
    else if (targetKey && groupY.current[targetKey] != null) jump();
  });

  if (feed.length === 0) return <NothingYet />;

  return (
    <View onLayout={(e) => { rootY.current = e.nativeEvent.layout.y; jump(); }}>
      {/* Filters lead so the chips never move when the strip comes and goes. */}
      <View style={{ marginTop: space.lg }}>
        <ChipGroup
          accessibilityLabel="Show"
          options={options}
          value={filter}
          onChange={(v) => { if (v) setFilter(v as TimelineFilter); }}
        />
      </View>
      {/* The strip counts symptom notes, so it only shows where those are on the list. */}
      {filter === 'All' || filter === 'Symptoms' ? (
        <RecentStrip symptoms={symptoms} />
      ) : null}
      {groups.length === 0 && filter !== 'All' ? (
        <Txt variant="secondary" style={{ textAlign: 'center', marginTop: space.xxxl }}>
          {EMPTY_FILTER_TEXT[filter]}
        </Txt>
      ) : (
        groups.map((g, i) => (
          // Week header: 15/600 ink2 (groupLabel) — quieter than the card titles it groups.
          // 32 above (24 under the filters for the first), 8 below, 12 between cards.
          <View key={g.key} onLayout={(e) => { groupY.current[g.key] = e.nativeEvent.layout.y; if (g.key === targetKey) jump(); }} style={{ marginTop: i === 0 ? space.xl : space.xxl }}>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: space.sm, marginBottom: space.sm }}>
              <Txt variant="section" accessibilityRole="header">{g.label}</Txt>
              {/* Hairline rule runs out from the label so each week reads as its own block. */}
              <View style={{ flex: 1, height: 1, backgroundColor: colors.hairline }} />
              {g.key.startsWith('w:') && g.items.some((x) => x.kind === 'symptom') ? (
                <Txt variant="caption" maxFontSizeMultiplier={1.4}>
                  {notesLabel(g.items.filter((x) => x.kind === 'symptom').length)}
                </Txt>
              ) : null}
            </View>
            <View style={{ gap: space.sm }}>
              {g.items.map((item, j) => (
                <FadeIn key={item.key} index={i === 0 ? j : 0}>
                  <EntryCard item={item} onPress={() => onOpen(item)} />
                </FadeIn>
              ))}
            </View>
          </View>
        ))
      )}
    </View>
  );
}

// ---- Month ----------------------------------------------------------------------------------

function MonthView({
  feed, symptomDates, periodDays, month, setMonth, onDayPress, onLogPeriod, onPeriodTracker,
}: {
  feed: FeedItem[];
  symptomDates: ReturnType<typeof useRecordsStore.getState>['records']['symptom'];
  periodDays: ReturnType<typeof useRecordsStore.getState>['records']['period_day'];
  month: { y: number; m0: number };
  setMonth: (m: { y: number; m0: number }) => void;
  onDayPress: (key: string) => void;
  onLogPeriod: () => void;
  onPeriodTracker: () => void;
}) {
  const periodToolOn = usePeriodToolOn();
  const marks = useMemo(() => {
    const out: Record<string, DayMark> = {};
    const get = (k: string) => (out[k] ??= { notes: 0, hasEntries: false });
    for (const item of feed) if (item.precision === 'exact') get(item.date).hasEntries = true;
    const byDay = new Map<string, typeof symptomDates>();
    for (const s of symptomDates) {
      const list = byDay.get(s.data.date) ?? [];
      list.push(s);
      byDay.set(s.data.date, list);
    }
    for (const [k, list] of byDay) {
      get(k).notes = noteCount(list);
      const worsts = list.map((r) => worstOf(r.data)).filter((n): n is number => n != null);
      if (worsts.length) get(k).worst = Math.max(...worsts);
    }
    for (const p of periodDays) {
      const d = p.data;
      get(d.date).bleeding = bleedingStatus(d) === 'spotting' ? 'spotting' : d.flow === 'None' ? 'none-flow' : 'bleeding';
    }
    return out;
  }, [feed, symptomDates, periodDays]);

  const prefix = `${month.y}-${String(month.m0 + 1).padStart(2, '0')}-`;
  let bleedingDays = 0;
  let spottingDays = 0;
  let noteDays = 0;
  for (const [k, m] of Object.entries(marks)) {
    if (!k.startsWith(prefix)) continue;
    if (m.notes > 0) noteDays++;
    if (m.bleeding === 'bleeding') bleedingDays++;
    else if (m.bleeding === 'spotting') spottingDays++;
  }
  const summary = [
    noteDays ? `Notes on ${dayWord(noteDays)} this month.` : '',
    bleedingDays ? `Bleeding on ${dayWord(bleedingDays)}.` : '',
    spottingDays ? `Spotting on ${dayWord(spottingDays)}.` : '',
  ].filter(Boolean).join(' ');

  const shift = (n: number) => {
    const t = month.m0 + n;
    setMonth({ y: month.y + Math.floor(t / 12), m0: ((t % 12) + 12) % 12 });
  };

  return (
    <View style={{ marginTop: space.lg, gap: space.lg }}>
      <View style={{ flexDirection: 'row', gap: space.xs }}>
        <Button variant="secondary" icon="droplet" label="Add bleeding" onPress={onLogPeriod} style={{ flex: 1 }} />
        {periodToolOn ? <Button variant="secondary" icon="calendar" label="Period tracker" onPress={onPeriodTracker} style={{ flex: 1 }} /> : null}
      </View>
      <MonthCalendar
        year={month.y}
        month0={month.m0}
        marks={marks}
        onPrev={() => shift(-1)}
        onNext={() => shift(1)}
        onDayPress={onDayPress}
      />
      {summary ? <Txt variant="secondary" color={colors.ink2}>{summary}</Txt> : null}
      {/* The key is drawn with the calendar's own colours, so it is right in light and in dark. */}
      <View style={{ gap: space.xs }} accessible accessibilityLabel="Key. Coloured days show the pain number you gave, from low to high. A filled band is bleeding. A ring is spotting. A dot under a day means a note. Tap a day to open it.">
        <View style={keyRow} aria-hidden>
          <View style={{ flexDirection: 'row', gap: 3 }}>
            {[2, 5, 7, 10].map((v) => <View key={v} style={[keySwatch, { backgroundColor: severityColor(v).bg }]} />)}
          </View>
          <Txt variant="caption" color={colors.ink2}>Pain number, low to high</Txt>
        </View>
        <View style={[keyRow, { flexWrap: 'wrap', columnGap: space.lg }]} aria-hidden>
          <View style={keyRow}>
            <View style={[keySwatch, { width: 30, backgroundColor: colors.clay }]} />
            <Txt variant="caption" color={colors.ink2}>Bleeding</Txt>
          </View>
          <View style={keyRow}>
            <View style={[keySwatch, { backgroundColor: 'transparent', borderWidth: 1.5, borderColor: colors.clay }]} />
            <Txt variant="caption" color={colors.ink2}>Spotting</Txt>
          </View>
          <View style={keyRow}>
            <View style={{ width: 6, height: 6, borderRadius: 3, backgroundColor: colors.accent }} />
            <Txt variant="caption" color={colors.ink2}>A note</Txt>
          </View>
        </View>
        <Txt variant="caption" color={colors.ink2} aria-hidden>Tap a day to open it.</Txt>
      </View>
    </View>
  );
}
