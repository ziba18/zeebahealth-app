// Her goals: the answer to onboarding's goals question ("Now for your goals", up to three). The page follows
// MyFitnessPal's Goals page (owner, 14 Dec 2026): plain rows of things she can achieve with the app, no
// pictures, "Select up to 3 that are important to you". Before that the page listed symptom areas
// ("What would you like to keep a record of?"); the store, and the two values `pain` and `bleeding`, are the
// same. Kept on the device (not health data sent anywhere). A goal that is about one thing she records puts
// that topic first on Today; the others change only what the encouragement page says.
//
// Storage (app side): the chosen `value`s are a JSON string list under the pref key [focusPrefKey]
// (DataManager.pref/setPref). Read once at start-up; write on every change; a read/parse failure means [].
// A value this list no longer has (an older choice) is ignored wherever the list is read.
import '../cache/storage_keys.dart';

const focusPrefKey = PrefKeys.focus;

/// MyFitnessPal's limit: "Select up to 3 that are important to you."
const maxGoals = 3;

class FocusArea {
  final String value;
  final String label;

  /// The Today topic it puts first (labels match the topic buttons in TodayCards), or '' for a goal that is not
  /// about one topic.
  final String topic;
  const FocusArea(this.value, this.label, [this.topic = '']);
}

/// The goals, in the order shown. Each is a tangible outcome (owner, 14 Dec 2026: not "see charts" or "stop
/// relying on memory") and something the app really does: nothing here promises a diagnosis,
/// a prediction or an outcome at the doctor's.
const focusAreas = <FocusArea>[
  FocusArea('serious', 'Be taken seriously by my doctor'),
  FocusArea('appointment', 'Get ready for an appointment'),
  FocusArea('pain', 'Keep a dated record of my pain', 'Pain'),
  FocusArea('bleeding', 'Track my periods and bleeding', 'Bleeding'),
  FocusArea('treatments', 'Keep track of treatments I’ve tried'),
  FocusArea('impact', 'Show how my symptoms affect my work and life'),
  FocusArea('visits', 'Keep a record of every appointment'),
];

/// Today's four topic tiles: her chosen areas first, then the defaults, no repeats.
List<String> topicsFor(List<String> areas, List<String> defaults) {
  final chosen = <String>[];
  for (final a in areas) {
    for (final f in focusAreas) {
      if (f.value == a) {
        if (f.topic.isNotEmpty) chosen.add(f.topic);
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
