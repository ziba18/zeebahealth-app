// Records tab: the view she chose, remembered for the session (not persisted).
// Two views (18 Dec 2026, evening): the list, which is the page, and the calendar behind one button in the
// header. The owner: "it's too many scattered long list. I want to have a feel, like a chat history from
// ChatGPT." The day page (a section per kind of entry) and the row of filter chips went with that: a day is
// opened from the calendar, and the search box finds a kind of entry by its name ("appointment", "bleeding").

/// `list` is the Records page: every entry, newest first, grouped by how long ago.
enum TimelineMode { list, month }

/// Kinds and areas of entry. The Records page no longer shows these as chips (18 Dec 2026: the search box finds a
/// kind by its name); the type and `filterFeed` stay as tested logic that no page uses now.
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

const defaultTimelineMode = TimelineMode.list;
const defaultTimelineFilter = TimelineFilter.all;
