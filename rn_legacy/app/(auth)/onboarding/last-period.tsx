// Question: "Do you have periods?" Many women don't (menopause, a hysterectomy, never had them, other
// reasons), so it is asked first and never assumed; the app does not ask why. Her answer switches the
// period tracker tool on or off (kept on this phone, see lib/periodTool.ts) and can be changed later in
// Profile. Only after "Yes" or "Sometimes" does it ask when the last one started, and that stays optional.
import React, { useState } from 'react';
import { StyleSheet, View } from 'react-native';
import { useRouter } from 'expo-router';
import { colors, space } from '../../../constants/zeebaUI';
import { DayChooser, InlineError } from '../../../components/zeeba/kit';
import { Rise } from '../../../components/zeeba/motion';
import { OnboardingScreen } from '../../../components/auth/OnboardingScreen';
import { ChoiceCard } from '../../../components/zeeba/onboarding/ChoiceCard';
import { BigButton } from '../../../components/zeeba/onboarding/Scaffold';
import { useRecordsStore } from '../../../stores/recordsStore';
import { usePeriodToolStore } from '../../../lib/periodTool';
import { isFuture } from '../../../lib/records/dates';
import { formatDay } from '../../../lib/records/format';
import { track } from '../../../lib/analytics';

type Answer = 'yes' | 'sometimes' | 'no';
const ANSWERS: { value: Answer; label: string; detail?: string }[] = [
  { value: 'yes', label: 'Yes' },
  { value: 'sometimes', label: 'Sometimes', detail: 'They come and go, or they have changed' },
  { value: 'no', label: 'No', detail: 'Not now, not any more, or never' },
];

export default function OnboardingLastPeriod() {
  const router = useRouter();
  const savePeriodDays = useRecordsStore((s) => s.savePeriodDays);
  const setPeriodTool = usePeriodToolStore((s) => s.set);
  const [answer, setAnswer] = useState<Answer | null>(null);
  /** The second part (the date) shows once she has said she has periods and pressed Continue. */
  const [askDate, setAskDate] = useState(false);
  const [selected, setSelected] = useState<string | null>(null);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const done = (skipped: boolean) => {
    track('Onboarding Step Completed', { step: 'last_period', skipped });
    router.push('/(auth)/onboarding/reminders');
  };

  const answered = () => {
    if (!answer) return;
    setPeriodTool(answer !== 'no');
    if (answer === 'no') done(true);
    else setAskDate(true);
  };

  const choose = (key: string) => {
    setError(isFuture(key) ? 'Choose today or a day before today.' : '');
    setSelected(isFuture(key) ? null : key);
  };

  const saveDate = async () => {
    if (!selected) return;
    setLoading(true);
    setError('');
    try {
      // Period days are the one source of truth. (The old /cycles endpoint was removed from the
      // server in Sept 2026; posting to it returned 404 and showed a false "connection" error.)
      await savePeriodDays([{ date: selected, status: 'started', isStart: true, isEnd: false, note: '' }]);
      done(false);
    } catch {
      setError('We couldn’t save that date. Check your connection and try again.');
    } finally {
      setLoading(false);
    }
  };

  if (!askDate) {
    return (
      <OnboardingScreen
        question="period"
        ask="Do you have periods?"
        hint={answer === 'no' ? 'That’s fine. Everything else works the same.' : 'Any answer is fine. You can change it later.'}
        mood={answer ? 'happy' : 'thinking'}
        footer={<BigButton label="Continue" disabled={!answer} onPress={answered} />}
      >
        <View style={styles.answers} accessibilityRole="radiogroup" accessibilityLabel="Do you have periods?">
          {ANSWERS.map((a, i) => (
            <Rise key={a.value} index={i + 1}>
              <ChoiceCard label={a.label} detail={a.detail} selected={answer === a.value} onPress={() => setAnswer(a.value)} />
            </Rise>
          ))}
        </View>
      </OnboardingScreen>
    );
  }

  return (
    <OnboardingScreen
      question="period"
      ask="When did your last period start?"
      hint={selected ? `First day: ${formatDay(selected, 'always')}.` : 'Tap the first day. A guess is fine.'}
      mood={selected ? 'happy' : 'thinking'}
      onBack={() => { setAskDate(false); setError(''); }}
      footer={
        <>
          <InlineError message={error} />
          <BigButton label={loading ? 'Saving…' : 'Continue'} loading={loading} disabled={!selected || loading} onPress={saveDate} />
          {/* Nothing is saved for "not sure": the step is simply left. */}
          <BigButton label="I’m not sure" variant="text" disabled={loading} onPress={() => done(true)} />
        </>
      }
    >
      <Rise index={1}>
        <View style={[styles.calendar, !!selected && styles.calendarOn]}>
          <DayChooser value={selected ?? ''} onChange={choose} />
        </View>
      </Rise>
    </OnboardingScreen>
  );
}

const styles = StyleSheet.create({
  answers: { gap: space.xs + 2 },
  calendar: {
    backgroundColor: colors.surface, borderRadius: 24, borderWidth: 2, borderColor: colors.cardBorder,
    paddingHorizontal: space.sm, paddingTop: space.xs, paddingBottom: space.sm,
    boxShadow: '0 1px 2px rgba(0,0,0,0.04), 0 6px 18px rgba(0,0,0,0.05)',
  },
  calendarOn: { borderColor: colors.accent },
});
