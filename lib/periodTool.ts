// The period tracker is a tool she can have on or off. Many women don't have periods (menopause,
// a hysterectomy, never had them, other reasons): the app never asks why, and nothing here is sent
// anywhere. Like lib/focus.ts, the choice is kept on this phone only.
//   'on' / 'off'  she chose (onboarding, or the switch on the tracker)
//   null          never asked (accounts from before the tool): on only if she has logged period days
// Bleeding itself can always be recorded from Today, whatever this is set to.
import AsyncStorage from '@react-native-async-storage/async-storage';
import { create } from 'zustand';
import { useRecordsStore } from '../stores/recordsStore';

const KEY = 'zeeba.periodTool';

type Choice = 'on' | 'off' | null;
type PeriodToolState = { choice: Choice; set: (on: boolean) => void };

export const usePeriodToolStore = create<PeriodToolState>((set) => ({
  choice: null,
  set: (on) => {
    const choice: Choice = on ? 'on' : 'off';
    set({ choice });
    AsyncStorage.setItem(KEY, choice).catch(() => {});
  },
}));

AsyncStorage.getItem(KEY)
  .then((v) => { if (v === 'on' || v === 'off') usePeriodToolStore.setState({ choice: v }); })
  .catch(() => {});

/** True when the period tracker should show in the app. */
export function usePeriodToolOn(): boolean {
  const choice = usePeriodToolStore((s) => s.choice);
  const hasDays = useRecordsStore((s) => s.records.period_day.length > 0);
  return choice ? choice === 'on' : hasDays;
}

/** Sign-out and account deletion: the choice belongs to the account that made it. */
export async function clearPeriodTool(): Promise<void> {
  usePeriodToolStore.setState({ choice: null });
  try { await AsyncStorage.removeItem(KEY); } catch {}
}
