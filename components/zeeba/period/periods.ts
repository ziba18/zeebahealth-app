// The period tracker's arithmetic. Everything here is counting on days she logged herself:
// no averages, no predictions, nothing about what is "normal".
import type { BleedingStatus, PeriodDayData, Rec, SymptomData } from '../../../types/records';
import { addDays, diffDays } from '../../../lib/records/dates';
import { bleedingStatus, worstOf } from '../../../lib/records/format';
import { bleedingRuns } from '../timeline/feed';

export interface LoggedPeriod {
  start: string;
  end: string;
  /** Logged days in the run. */
  days: number;
  /** Flow words as she entered them, in the order they first appear. */
  flows: string;
  /** Days from the start of the period before to the start of this one (null for the oldest). */
  gap: number | null;
  /** Highest pain number she gave on any of these days. */
  worstPain: number | null;
}

/**
 * Her periods, newest first: each run of consecutive logged days that has at least one day of
 * bleeding. A run of spotting alone is not counted as a period (the same rule as the Evidence list).
 */
export function loggedPeriods(days: Rec<PeriodDayData>[], symptoms: Rec<SymptomData>[]): LoggedPeriod[] {
  const runs = bleedingRuns(days).filter((run) => run.some((d) => bleedingStatus(d.data) !== 'spotting'));
  return runs.map((run, i) => {
    const start = run[0].data.date;
    const end = run[run.length - 1].data.date;
    const flows: string[] = [];
    for (const d of run) {
      const f = d.data.flow;
      if (f && f !== 'None' && !flows.includes(f)) flows.push(f);
    }
    const pains = symptoms
      .filter((s) => s.data.date >= start && s.data.date <= end)
      .map((s) => worstOf(s.data))
      .filter((n): n is number => n != null);
    return {
      start, end, days: run.length, flows: flows.join(', '),
      gap: i > 0 ? diffDays(runs[i - 1][0].data.date, start) : null,
      worstPain: pains.length ? Math.max(...pains) : null,
    };
  }).reverse();
}

/** "5 days" or "4 to 7 days": the shortest and longest of her own numbers. '' when there are none. */
export function spanText(values: number[]): string {
  if (!values.length) return '';
  const lo = Math.min(...values);
  const hi = Math.max(...values);
  return lo === hi ? `${lo} ${lo === 1 ? 'day' : 'days'}` : `${lo} to ${hi} days`;
}

export interface PeriodEdit {
  /** Days to create or update. */
  save: PeriodDayData[];
  /** Dates whose record is removed. */
  remove: string[];
}

/**
 * Turns "these dates should be marked" into the records to write. A day she adds by tapping gets
 * "started" when it opens a run and "still going" otherwise; nothing is ever marked "ended" for
 * her. Days already on her record keep their flow and note. Their status is only corrected where
 * her change made it untrue (a "started" that is no longer the first day of its run).
 */
export function planPeriodEdit(existing: Rec<PeriodDayData>[], wanted: Set<string>): PeriodEdit {
  const byDate = new Map(existing.map((r) => [r.data.date, r.data]));
  const added = [...wanted].filter((d) => !byDate.has(d));
  const remove = [...byDate.keys()].filter((d) => !wanted.has(d));
  if (!added.length && !remove.length) return { save: [], remove: [] };

  const dates = [...wanted].sort();
  const runs: string[][] = [];
  for (const d of dates) {
    const last = runs[runs.length - 1];
    if (last && addDays(last[last.length - 1], 1) === d) last.push(d);
    else runs.push([d]);
  }
  const touched = (run: string[]) =>
    run.some((d) => added.includes(d))
    || remove.includes(addDays(run[0], -1)) || remove.includes(addDays(run[run.length - 1], 1));

  const save: PeriodDayData[] = [];
  for (const run of runs) {
    if (!touched(run)) continue;
    const statusOf = (d: string): BleedingStatus | null => {
      const e = byDate.get(d);
      return e ? bleedingStatus(e) : null;
    };
    const first = run.findIndex((d) => statusOf(d) !== 'spotting');
    run.forEach((d, i) => {
      const old = byDate.get(d);
      const was = statusOf(d);
      if (was === 'spotting') return;
      let status: BleedingStatus = was ?? 'ongoing';
      if (i === first) { if (status !== 'ended') status = 'started'; }
      else if (status === 'started') status = 'ongoing';
      if (status === 'ended' && i < run.length - 1) status = i === first ? 'started' : 'ongoing';
      if (old && status === was) return;
      save.push({
        ...(old ?? { date: d, note: '' }),
        date: d, status, isStart: status === 'started', isEnd: status === 'ended',
      } as PeriodDayData);
    });
  }
  return { save, remove };
}
