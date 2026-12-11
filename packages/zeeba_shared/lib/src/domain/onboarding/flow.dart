// Port of rn_legacy/components/zeeba/onboarding/flow.ts.
// Which question she is on, out of how many. The name question is only asked when we do not already
// have a real name (see auth_routing.dart), so the total is 4 or 3. Kept in memory for this run of
// the app only: nothing here is saved or sent anywhere.

enum QuestionKey { name, focus, about, period, reminder }

bool _nameAsked = false;
bool _greeted = false;

/// The name screen calls this when it opens, so the later steps count it.
void markNameAsked() => _nameAsked = true;

/// True once Wren has said hello (the short moment before the first question).
bool hasGreeted() => _greeted;
void markGreeted() => _greeted = true;

int questionTotal() => _nameAsked ? 5 : 4;

/// Step number (from 1) and the total, for the progress bar and the "2 of 5" text.
({int step, int total, bool first}) questionStep(QuestionKey key) {
  final order = _nameAsked
      ? const [
          QuestionKey.name,
          QuestionKey.focus,
          QuestionKey.about,
          QuestionKey.period,
          QuestionKey.reminder,
        ]
      : const [
          QuestionKey.focus,
          QuestionKey.about,
          QuestionKey.period,
          QuestionKey.reminder,
        ];
  final idx = order.indexOf(key);
  final i = idx < 0 ? 0 : idx;
  return (step: i + 1, total: order.length, first: i == 0);
}

/// Test hook: forget this run's answers.
void resetOnboardingFlow() {
  _nameAsked = false;
  _greeted = false;
}
