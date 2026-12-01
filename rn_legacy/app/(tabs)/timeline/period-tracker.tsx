// The period tracker tool — /(tabs)/timeline/period-tracker?from=<screen title>
import React from 'react';
import { useLocalSearchParams } from 'expo-router';
import { PeriodTracker } from '../../../components/zeeba/period/PeriodTracker';
import { fromLabel } from '../../../components/zeeba/timeline/navigation';

export default function PeriodTrackerScreen() {
  const { from } = useLocalSearchParams<{ from?: string }>();
  return <PeriodTracker from={fromLabel(from)} />;
}
