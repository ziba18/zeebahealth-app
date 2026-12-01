// Page bloc for the name question (rn_legacy/app/(auth)/onboarding/name.tsx). Asked only when we do not
// already have a real name (Apple can hide it, and the email form no longer asks).
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/analytics.dart';
import 'user_bloc.dart';

class OnboardingNameBloc extends BaseBloc {
  OnboardingNameBloc(super.dataManager, this._user) {
    // Counted as a question from the first render, so every later step shows "of 4".
    markNameAsked();
  }
  final UserBloc _user;

  String name = '';

  /// Locale key, or ''.
  String error = '';

  bool get typed => name.trim().isNotEmpty;

  void setName(String v) {
    name = v;
    notify();
  }

  /// Saves her name. True when the view should go on to the next question.
  Future<bool> save() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || loading) return false;
    loading = true;
    error = '';
    try {
      await run(dataManager.patch('/me', {'display_name': trimmed}));
      await run(_user.fetchProfile());
      track(AnalyticsEvent.onboardingStepCompleted, {'step': 'name'});
      return !disposed;
    } catch (_) {
      error = 'onboarding.name_failed';
      return false;
    } finally {
      loading = false;
      notify();
    }
  }
}
