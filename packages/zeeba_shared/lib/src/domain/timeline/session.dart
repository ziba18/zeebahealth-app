// Records tab: the view and the filter she chose, remembered for the session (not persisted).
// Three views (18 Dec 2026): one day, the month, every entry. The fourth, "Summary", was a page of charts and
// is gone: the Charts tab has every one of them, and the same chart in two places was a repetition.

/// `day` is the day page (one day, a section per kind of entry): the default since 8 Dec 2026.
enum TimelineMode { day, list, month }

enum TimelineFilter {
  all('All'),
  symptoms('Symptoms'),
  bleeding('Bleeding'),
  appointments('Appointments'),
  treatments('Treatments'),
  history('Health history'),
  bowelOrBladder('Bowel or bladder'),
  tiredness('Tiredness');

  const TimelineFilter(this.label);

  /// The chip text.
  final String label;
}

const timelineFilters = [
  TimelineFilter.all,
  TimelineFilter.symptoms,
  TimelineFilter.bleeding,
  TimelineFilter.bowelOrBladder,
  TimelineFilter.tiredness,
  TimelineFilter.appointments,
  TimelineFilter.treatments,
  TimelineFilter.history,
];

/// Area chips only appear once a note belongs to them (no dead chips); the rest are always there.
const areaFilters = [TimelineFilter.bowelOrBladder, TimelineFilter.tiredness];

const defaultTimelineMode = TimelineMode.day;
const defaultTimelineFilter = TimelineFilter.all;
