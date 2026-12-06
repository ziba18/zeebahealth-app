// Port of the pure part of rn_legacy/lib/focus.ts.
// "What brings you here?" — the areas she chose in onboarding. Kept on the device (not health data
// sent anywhere); used to put her topics first on Today. Changeable any time by re-running the step.
//
// Storage (app side): the chosen `value`s are a JSON string list under the pref key [focusPrefKey]
// (DataManager.pref/setPref). Read once at start-up; write on every change; a read/parse failure means [].
import '../cache/storage_keys.dart';

const focusPrefKey = PrefKeys.focus;

class FocusArea {
  final String value;
  final String label;

  /// The Today topic it opens (labels match QUICK_ROWS in TodayCards).
  final String topic;

  /// Line icon name shown on its onboarding card (the same ones Today uses for those topics).
  final String icon;
  const FocusArea(this.value, this.label, this.topic, this.icon);
}

/// Each area maps to the Today topic it opens. `icon` is the line icon shown on its onboarding card.
const focusAreas = <FocusArea>[
  FocusArea('pain', 'Pain or cramps', 'Pain', 'zap'),
  FocusArea('bleeding', 'Heavy or irregular periods', 'Bleeding', 'droplet'),
  FocusArea('tired', 'Exhaustion or fatigue', 'Tired', 'moon'),
  FocusArea('bowel', 'Bowel or bladder', 'Tummy, bowel or bladder', 'activity'),
  FocusArea('mood', 'Mood or anxiety', 'Mood', 'heart'),
  FocusArea('meno', 'Perimenopause or menopause', 'Something new', 'flower'),
  FocusArea('skin', 'Skin or hair', 'Skin or hair', 'sparkles'),
  FocusArea('other', 'Something else', 'Something new', 'plus'),
];

/// Today's four topic tiles: her chosen areas first, then the defaults, no repeats.
List<String> topicsFor(List<String> areas, List<String> defaults) {
  final chosen = <String>[];
  for (final a in areas) {
    for (final f in focusAreas) {
      if (f.value == a) {
        chosen.add(f.topic);
        break;
      }
    }
  }
  final out = <String>[];
  for (final t in [...chosen, ...defaults]) {
    if (!out.contains(t)) out.add(t);
  }
  return out.length > 4 ? out.sublist(0, 4) : out;
}
