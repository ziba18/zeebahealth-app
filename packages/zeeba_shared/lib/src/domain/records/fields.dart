// Port of rn_legacy/lib/records/fields.ts.
// Shared answer lists for capture follow-ups, the noted card and entry-detail editors.
// Plain NHS-style labels. Escape answers are stored as values but never counted as impacts.

const bodyZones = [
  'Lower tummy left',
  'Lower tummy centre',
  'Lower tummy right',
  'Lower back',
  'Deep inside',
  'Legs',
  'Bottom',
];

/// Since the body map (23 Nov 2026) she marks where it hurts on a picture, which saves names such as "Lower tummy"
/// or "Left hip" (BodyMap). These two stay as chips because a picture of the outside of the body cannot show
/// them. [bodyZones] above is the older list: notes saved with it keep their words.
const offMapZones = ['Deep inside', 'Bottom'];

/// Display labels where the chip needs more words than the stored value (spec wording).
const bodyZoneLabels = <String, String>{
  'Bottom': 'Bottom / when opening bowels',
};

const whenOptions = [
  'Only around my period',
  'At other times too',
  'All the time',
];

/// "Did it stop you doing anything?" (evidence pack, 18 Nov 2026). Counted as days on the report, never scored.
/// Notes saved before then may hold the older values in [legacyImpacts]; they still show and count under their
/// own words ("got in the way of" is not "missed", so they are never relabelled as missed).
const impactOptions = [
  'Missed work or study',
  'Left work or study early',
  'Cancelled plans',
  'Broken sleep',
  'Exercise',
  'Sex',
  'Nothing today',
];
const legacyImpacts = ['Work or study', 'Sleep', 'Plans with people'];

/// Treatments tried: what kind it was. Plain words; "the pill" etc. are her categories, not a clinical class.
const treatmentCategories = [
  'Painkiller',
  'The pill',
  'Coil, implant or injection',
  'Other hormonal',
  'Physio',
  'Diet change',
  'Heat or TENS',
  'Something else',
];

/// Appointments: who she saw.
const seenByOptions = [
  'GP',
  'Practice nurse',
  'A&E or urgent care',
  'Gynaecology',
  'Other specialist',
  'Other',
];

/// Appointments: what happened next, as she ticked it. Counts only on the report.
const outcomeOptions = [
  'Referral',
  'Scan',
  'Blood test',
  'New prescription',
  'Come back if it gets worse',
  'Nothing offered',
  'Something else',
];

const escapeAnswers = ['Not sure', 'It varies', 'Skip'];

const starterChips = [
  'Pain today',
  'My period',
  'Something new',
  'Just a quick note',
];
