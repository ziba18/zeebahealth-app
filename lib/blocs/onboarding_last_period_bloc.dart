// Page bloc for "Do you have periods?" (rn_legacy/app/(auth)/onboarding/last-period.tsx).
// Many women don't have periods (menopause, a hysterectomy, never had them, other reasons), so it is asked
// first and never assumed; the app does not ask why. Her answer switches the period tracker tool on or off
// (kept on this phone, see PeriodToolBloc) and can be changed later in Profile. Only after "Yes" or
// "Sometimes" does it ask when the last one started, and that stays optional.
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/analytics.dart';
import 'period_tool_bloc.dart';
import 'records_bloc.dart';

enum PeriodAnswer { yes, sometimes, no }

class OnboardingLastPeriodBloc extends BaseBloc {
  OnboardingLastPeriodBloc(super.dataManager, this._records, this._periodTool);
  final RecordsBloc _records;
  final PeriodToolBloc _periodTool;

  PeriodAnswer? answer;

  /// The second part (the date) shows once she has said she has periods and pressed Continue.
  bool askDate = false;
  String? selected;

  /// Locale key, or ''.
  String error = '';

  void setAnswer(PeriodAnswer a) {
    answer = a;
    notify();
  }

  void _done(bool skipped) => track(AnalyticsEvent.onboardingStepCompleted, {
    'step': 'last_period',
    'skipped': skipped,
  });

  /// "Continue" on the first part. True when the view should go on to the next question ("No").
  bool answered() {
    final a = answer;
    if (a == null) return false;
    _periodTool.set(a != PeriodAnswer.no);
    if (a == PeriodAnswer.no) {
      _done(true);
      return true;
    }
    askDate = true;
    notify();
    return false;
  }

  /// Back from the date to the question.
  void backToQuestion() {
    askDate = false;
    error = '';
    notify();
  }

  void choose(String key) {
    final future = isFuture(key);
    error = future ? 'onboarding.future_day' : '';
    // Tapping the chosen day again clears it (so "I'm not sure" is still one tap away).
    selected = future || selected == key ? null : key;
    notify();
  }

  /// "I'm not sure": nothing is saved, the step is simply left.
  void skipDate() => _done(true);

  /// Saves the first day of her last period. True when the view should go on.
  Future<bool> saveDate() async {
    final day = selected;
    if (day == null || loading) return false;
    loading = true;
    error = '';
    try {
      // Period days are the one source of truth. (The old /cycles endpoint was removed from the
      // server in Sept 2026; posting to it returned 404 and showed a false "connection" error.)
      await run(
        _records.savePeriodDays([
          PeriodDayData(date: day, status: 'started', isStart: true),
        ]),
      );
      _done(false);
      return !disposed;
    } catch (_) {
      error = 'onboarding.date_failed';
      return false;
    } finally {
      loading = false;
      notify();
    }
  }
}
