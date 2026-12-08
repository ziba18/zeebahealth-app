// Back labels for record screens (the part of rn_legacy/components/zeeba/timeline/navigation.ts the record
// screens use). `from` = the visible title of the screen the detail was opened from (BackChevron label).

const _knownLabels = {
  'Today',
  'Evidence',
  'Records',
  'Charts',
  'Timeline',
  'For my doctor',
  'Profile',
  'Period',
  'Period tracker',
  'Spotting',
  'Medicines',
  'Treatments tried',
  'Appointments',
  'Health history',
};

// "14 Jul", "14–29 Jul", "14 Jul–29 Sep 2026": the date-range titles of period runs.
final _dateLabel = RegExp(
  r'^\d{1,2}(?: [A-Za-z]{3}(?: \d{4})?)?(?:–\d{1,2} [A-Za-z]{3}(?: \d{4})?)?$',
);

/// A back-button label taken from a link's `from` param. Anything that is not a screen title or a date range
/// falls back, so a crafted zeebahealth:// link cannot put its own text in the app's chrome.
String safeBackLabel(String? raw, [String fallback = 'Records']) {
  final v = raw?.trim();
  return v != null &&
          v.isNotEmpty &&
          (_knownLabels.contains(v) || _dateLabel.hasMatch(v))
      ? v
      : fallback;
}
