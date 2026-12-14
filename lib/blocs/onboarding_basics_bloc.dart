// Page bloc for the goals question ("Now for your goals", up to three; shared domain/focus.dart).
// It took the place of the old cycle/period-length questions (Zeeba Health is not a cycle predictor). The
// server's required profile fields still get their usual defaults in the same PATCH, so nothing downstream
// changes.

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/analytics.dart';
import 'focus_bloc.dart';

const _defaultCycle = 28;
const _defaultPeriod = 5;

class OnboardingBasicsBloc extends BaseBloc {
  OnboardingBasicsBloc(super.dataManager, this._focus)
    : areas = List.of(_focus.areas);
  final FocusBloc _focus;

  /// Goal values chosen on this screen (at most [maxGoals]).
  List<String> areas;

  /// Three are chosen: another can only be picked after one is taken off.
  bool get full => areas.length >= maxGoals;

  /// Locale key, or ''.
  String error = '';

  bool get answered => areas.isNotEmpty;

  void toggle(String value) {
    if (!areas.contains(value) && full) return;
    areas = areas.contains(value)
        ? areas.where((v) => v != value).toList()
        : [...areas, value];
    notify();
  }

  /// Saves and moves on. [skip] ("I'm not sure yet") saves no areas. True when the view should go on.
  Future<bool> next({bool skip = false}) async {
    if (loading) return false;
    loading = true;
    error = '';
    try {
      await run(
        dataManager.patch('/me', {
          'average_cycle_length': _defaultCycle,
          'average_period_length': _defaultPeriod,
        }),
      );
      // Saved in the order of the list, not the order she tapped.
      final chosen = skip
          ? <String>[]
          : [
              for (final f in focusAreas)
                if (areas.contains(f.value)) f.value,
            ];
      // The choice is kept on this phone (rn_legacy/lib/focus.ts), through the app-wide FocusBloc.
      _focus.set(chosen);
      track(AnalyticsEvent.onboardingStepCompleted, {
        'step': 'focus',
        'count': chosen.length,
      });
      return !disposed;
    } catch (_) {
      error = 'onboarding.focus_failed';
      return false;
    } finally {
      loading = false;
      notify();
    }
  }
}
