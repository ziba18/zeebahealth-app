// Port of the data part of rn_legacy/components/zeeba/timeline/session.ts.
// Timeline view choices remembered for the session (not persisted): List/Month and the filter.
// The RN zustand store becomes app-side bloc state (mode defaults to patterns, filter to all, focusWeek null).

/// `day` is the Diary's day page (one day, a section per kind of entry): the default since 8 Dec 2026.
enum TimelineMode { day, list, month, patterns }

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

/// Patterns week bar tapped: the list scrolls to the first week group inside this day range (consumed once).
typedef FocusWeek = ({String from, String to});

const defaultTimelineMode = TimelineMode.day;
const defaultTimelineFilter = TimelineFilter.all;
