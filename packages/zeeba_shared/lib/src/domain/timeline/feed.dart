// Port of rn_legacy/components/zeeba/timeline/feed.ts.
// Turns the records store into Timeline feed items: merged, reverse-chronological, grouped.
// Approximate dates (appointments / medicines "Around April 2019") are grouped by month or year,
// never into a made-up exact week.
import '../../models/records.dart';
import '../js.dart';
import '../records/counts.dart';
import '../records/dates.dart';
import '../records/format.dart';
import 'session.dart';

/// One card on the List (or a run of bleeding days shown as one card).
sealed class ListItem {
  final String key;

  /// Group/sort date. For a bleeding run: the FIRST day.
  final String date;
  final DatePrecision precision;
  final String sort;
  const ListItem({
    required this.key,
    required this.date,
    required this.precision,
    required this.sort,
  });
}

/// A single record in the feed. `kind` mirrors the RN discriminator: 'symptom' | 'bleeding' | 'appointment' | 'medicine',
/// plus 'history' (18 Dec 2026: a test, a scan or what a doctor told her is on the Records tab like the rest).
sealed class FeedItem extends ListItem {
  const FeedItem({
    required super.key,
    required super.date,
    required super.precision,
    required super.sort,
  });
  String get kind;
  Rec<RecordData> get rec;
}

class SymptomItem extends FeedItem {
  @override
  final Rec<SymptomData> rec;
  SymptomItem(this.rec)
    : super(
        key: 's-${rec.id}',
        date: rec.data.date,
        precision: 'exact',
        sort: noteSortTime(rec),
      );
  @override
  String get kind => 'symptom';
}

class BleedingItem extends FeedItem {
  @override
  final Rec<PeriodDayData> rec;
  BleedingItem(this.rec)
    : super(
        key: 'b-${rec.id}',
        date: rec.data.date,
        precision: 'exact',
        sort: '',
      );
  @override
  String get kind => 'bleeding';
}

class AppointmentItem extends FeedItem {
  @override
  final Rec<AppointmentData> rec;
  AppointmentItem(this.rec)
    : super(
        key: 'a-${rec.id}',
        date: rec.data.date,
        precision: rec.data.datePrecision,
        sort: rec.createdAt,
      );
  @override
  String get kind => 'appointment';
}

class MedicineItem extends FeedItem {
  @override
  final Rec<MedicineData> rec;
  MedicineItem(this.rec)
    : super(
        key: 'm-${rec.id}',
        date: rec.data.started,
        precision: rec.data.startedPrecision,
        sort: rec.createdAt,
      );
  @override
  String get kind => 'medicine';
}

/// Health history: a test or scan, a procedure, an emergency visit, something a doctor told her. Often an
/// approximate date ("Around June 2015"), so it groups by month or year like an old appointment.
class HistoryItem extends FeedItem {
  @override
  final Rec<HistoryData> rec;
  HistoryItem(this.rec)
    : super(
        key: 'h-${rec.id}',
        date: rec.data.date,
        precision: rec.data.datePrecision,
        sort: rec.createdAt,
      );
  @override
  String get kind => 'history';
}

/// List-only: consecutive bleeding days shown as one card ("Period · 21–26 Aug"). `date` = the
/// NEWEST day, so a period she is still logging stays at the top of a list headed "Newest first", the way a
/// chat moves to the top of ChatGPT's list when it is written in (owner, 21 Dec 2026: "Move to the top
/// (ChatGPT)"). Until then it was the first day (the ported rule N13), and bleeding logged today could sit
/// rows below "Today". `start` is still the first day: the period's own page opens on it.
class BleedingRunItem extends ListItem {
  final String start;

  /// Oldest first.
  final List<Rec<PeriodDayData>> days;
  BleedingRunItem(this.days)
    : start = days.first.data.date,
      super(
        key: 'r-${days.first.id}',
        date: days.last.data.date,
        precision: 'exact',
        sort: '',
      );
}

/// The records the feed reads (the RN FeedSources).
List<FeedItem> buildFeed(Buckets src) {
  final items = <FeedItem>[
    ...src.symptom.map(SymptomItem.new),
    ...src.periodDay.map(BleedingItem.new),
    ...src.appointment.map(AppointmentItem.new),
    ...src.medicine.map(MedicineItem.new),
    ...src.history.map(HistoryItem.new),
  ].where((i) => i.date.isNotEmpty);
  // Newest first; same day: later first (notes by `noteSortTime`, the same order as Today's latest note).
  return stableSorted(items, (a, b) {
    final c = b.date.compareTo(a.date);
    return c != 0 ? c : b.sort.compareTo(a.sort);
  });
}

const _filterKind = <TimelineFilter, String>{
  TimelineFilter.symptoms: 'symptom',
  TimelineFilter.bleeding: 'bleeding',
  TimelineFilter.appointments: 'appointment',
  TimelineFilter.treatments: 'medicine',
  TimelineFilter.history: 'history',
};

/// Bleeding runs: consecutive logged days → [oldest … newest]. Single days stay single.
/// Used by the List (one card per run) and the run screen.
List<List<Rec<PeriodDayData>>> bleedingRuns(List<Rec<PeriodDayData>> days) {
  final sorted = stableSorted(
    days.where((d) => d.data.date.isNotEmpty),
    (a, b) => a.data.date.compareTo(b.data.date),
  );
  final runs = <List<Rec<PeriodDayData>>>[];
  for (final d in sorted) {
    final last = runs.isEmpty ? null : runs.last;
    final prev = last?.last;
    if (prev != null && addDays(prev.data.date, 1) == d.data.date) {
      last!.add(d);
    } else if (prev != null && prev.data.date == d.data.date) {
      continue; // duplicate day: keep the first
    } else {
      runs.add([d]);
    }
  }
  return runs;
}

/// List view: replaces runs of 2+ consecutive bleeding days with one run item at the run's newest day.
List<ListItem> mergeBleedingRuns(List<FeedItem> feed) {
  final runs = bleedingRuns([
    for (final i in feed)
      if (i is BleedingItem) i.rec,
  ]);
  final runOf = <String, List<Rec<PeriodDayData>>>{};
  for (final run in runs) {
    if (run.length > 1) {
      for (final d in run) {
        runOf[d.id] = run;
      }
    }
  }
  final out = <ListItem>[];
  for (final item in feed) {
    if (item is! BleedingItem) {
      out.add(item);
      continue;
    }
    final run = runOf[item.rec.id];
    if (run == null) {
      out.add(item);
      continue;
    }
    // Shown once, at its newest day: the feed is newest first, so it lands where she last logged it.
    if (item.rec.id != run.last.id) continue;
    out.add(BleedingRunItem(run));
  }
  return out;
}

/// Symptom notes that belong to an area chip. Tiredness is her own words (a word count, never a tag).
bool inArea(FeedItem i, TimelineFilter filter) {
  if (i is! SymptomItem) return false;
  final s = i.rec.data;
  return filter == TimelineFilter.tiredness
      ? wordMentions([s], WordCue.tired).notes > 0
      : s.bowelPain == true ||
            s.urinePain == true ||
            (s.zones ?? const []).contains('Bottom');
}

List<FeedItem> filterFeed(List<FeedItem> feed, TimelineFilter filter) {
  if (filter == TimelineFilter.all) return feed;
  if (filter == TimelineFilter.bowelOrBladder ||
      filter == TimelineFilter.tiredness) {
    return feed.where((i) => inArea(i, filter)).toList();
  }
  final kind = _filterKind[filter];
  return feed.where((i) => i.kind == kind).toList();
}

const emptyFilterText = <TimelineFilter, String>{
  TimelineFilter.symptoms: 'No symptom notes yet.',
  TimelineFilter.bleeding: 'No bleeding logged yet.',
  TimelineFilter.appointments: 'No appointments yet.',
  TimelineFilter.treatments: 'No treatments yet.',
  TimelineFilter.history: 'No health history yet.',
  TimelineFilter.bowelOrBladder: 'No notes about this yet.',
  TimelineFilter.tiredness: 'No notes mention feeling tired yet.',
};

class FeedGroup {
  final String key;
  final String label;
  final List<ListItem> items;
  FeedGroup(this.key, this.label) : items = [];
}

/// Exact dates → their week ("This week", "27 Jul–2 Aug"); approximate → "April 2019" / "2019".
(String, String) _groupOf(ListItem item) {
  final p = parseKey(item.date);
  if (item.precision == 'year') return ('y:${p.y}', '${p.y}');
  if (item.precision == 'month') {
    return ('m:${toKey(p.y, p.m0, 1)}', '${monthNames[p.m0]} ${p.y}');
  }
  final monday = mondayOf(item.date);
  return ('w:$monday', weekLabel(monday));
}

/// Groups in feed order (feed must already be sorted newest first). Empty weeks simply don't appear.
List<FeedGroup> groupFeed(List<ListItem> feed) {
  final groups = <FeedGroup>[];
  final byKey = <String, FeedGroup>{};
  for (final item in feed) {
    final (key, label) = _groupOf(item);
    final group = byKey.putIfAbsent(key, () {
      final g = FeedGroup(key, label);
      groups.add(g);
      return g;
    });
    group.items.add(item);
  }
  return groups;
}

/// The Records list (18 Dec 2026, owner: "I want to have a feel, like a chat history from ChatGPT"): grouped by
/// how long ago, the way a chat history is. Today, Yesterday, Previous 7 days, Previous 30 days, then a month at
/// a time ("August"; "August 2025" in another year). An approximate date keeps its own month or year
/// ("April 2019", "2019") and never lands on a made-up day. Anything dated after today is "Coming up".
(String, String) _recencyGroupOf(ListItem item, String today) {
  final p = parseKey(item.date);
  if (item.precision == 'year') return ('y:${p.y}', '${p.y}');
  final sameYear = p.y == parseKey(today).y;
  final month = (
    'm:${toKey(p.y, p.m0, 1)}',
    sameYear ? monthNames[p.m0] : '${monthNames[p.m0]} ${p.y}',
  );
  if (item.precision == 'month') return month;
  final ago = diffDays(item.date, today);
  if (ago < 0) return ('next', 'Coming up');
  if (ago == 0) return ('today', 'Today');
  if (ago == 1) return ('yesterday', 'Yesterday');
  if (ago <= 7) return ('7', 'Previous 7 days');
  if (ago <= 30) return ('30', 'Previous 30 days');
  return month;
}

/// Group keys whose label already says the day, so a row under them does not repeat it.
const recencyDayGroups = {'today', 'yesterday'};

/// Groups in feed order (feed must already be sorted newest first), by how long ago: see [_recencyGroupOf].
/// [today] is a date key; it defaults to the app's today.
List<FeedGroup> groupFeedByRecency(List<ListItem> feed, [String? today]) {
  final now = today ?? todayKey();
  final groups = <FeedGroup>[];
  final byKey = <String, FeedGroup>{};
  for (final item in feed) {
    final (key, label) = _recencyGroupOf(item, now);
    final group = byKey.putIfAbsent(key, () {
      final g = FeedGroup(key, label);
      groups.add(g);
      return g;
    });
    group.items.add(item);
  }
  return groups;
}

/// Items that belong on one calendar day (DaySheet). Approximate-date records never do.
List<FeedItem> itemsOnDay(List<FeedItem> feed, String day) =>
    feed.where((i) => i.precision == 'exact' && i.date == day).toList();

// ---- Search (14 Dec 2026) --------------------------------------------------------------------------

/// Fields that are not her words and never matched by a search (internal tags, timestamps, precisions).
const _unsearched = {
  'source',
  'tag',
  'createdAt',
  'datePrecision',
  'startedPrecision',
  'stoppedPrecision',
  'isStart',
  'isEnd',
  'status',
};

const _weekdayNames = [
  'sunday',
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
];

void _collect(Object? v, StringBuffer out) {
  if (v is String) {
    out
      ..write(' ')
      ..write(v);
  } else if (v is num) {
    out
      ..write(' ')
      ..write(jsNum(v));
  } else if (v is Iterable) {
    for (final e in v) {
      _collect(e, out);
    }
  } else if (v is Map) {
    v.forEach((k, e) {
      if (!_unsearched.contains(k)) _collect(e, out);
    });
  }
}

/// A date as she might type it: "24 september 2026", "thursday", "24/09/2026", "24/9", "2026-09-24".
/// An approximate date ("Around April 2019") has no day, so only its month and year (or year) are in.
String _dateWords(String key, DatePrecision precision) {
  if (key.isEmpty) return '';
  final p = parseKey(key);
  final month = monthNames[p.m0].toLowerCase();
  if (precision == 'year') return '${p.y}';
  if (precision == 'month') return '$month ${p.y} ${p.m0 + 1}/${p.y}';
  final weekday = _weekdayNames[DateTime.utc(p.y, p.m0 + 1, p.d).weekday % 7];
  final dd = '${p.d}'.padLeft(2, '0'), mm = '${p.m0 + 1}'.padLeft(2, '0');
  return '${p.d} $month ${p.y} $weekday $key '
      '$dd/$mm/${p.y} ${p.d}/${p.m0 + 1}/${p.y} $dd/$mm ${p.d}/${p.m0 + 1}';
}

/// Everything about one record a search looks through, lower case: its date in the ways she might type it,
/// what kind of record it is, and every word saved on it.
String searchText(FeedItem item) {
  final out = StringBuffer(_dateWords(item.date, item.precision));
  if (item is MedicineItem) {
    out
      ..write(' ')
      ..write(
        _dateWords(item.rec.data.stopped, item.rec.data.stoppedPrecision),
      );
  }
  out.write(switch (item) {
    SymptomItem() => ' note symptom',
    // A spotting day is found by its own name too: its row says "Spotting", and how it is stored (`status`)
    // is not searched.
    BleedingItem(:final rec) =>
      bleedingStatus(rec.data) == 'spotting'
          ? ' bleeding period spotting'
          : ' bleeding period',
    AppointmentItem() => ' appointment',
    MedicineItem() => ' medicine treatment',
    HistoryItem() => ' health history',
  });
  _collect(item.rec.data.toJson(), out);
  return out.toString().toLowerCase();
}

final _wordBreak = RegExp(r'[^a-z0-9À-￿]+');

/// Does [text] (from [searchText]) hold every part of [query]? A part with "/" or "-" in it ("24/09",
/// "2026-09") is looked for as typed; any other part must start a word ("sep" finds September, "24" finds the
/// 24th but not 2024).
bool matchesSearch(String text, String query) {
  final parts = query.toLowerCase().trim().split(RegExp(r'\s+'));
  if (parts.length == 1 && parts.first.isEmpty) return true;
  List<String>? words;
  for (final part in parts) {
    if (part.contains('/') || part.contains('-')) {
      if (!text.contains(part)) return false;
      continue;
    }
    final bits = part.split(_wordBreak).where((b) => b.isNotEmpty);
    words ??= text.split(_wordBreak);
    for (final bit in bits) {
      if (!words.any((w) => w.startsWith(bit))) return false;
    }
  }
  return true;
}

final _dateKeyShape = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Her words saved on a record, field by field (never the internal tags, numbers or raw date keys).
void _texts(Object? v, List<String> out) {
  if (v is String) {
    final t = v.trim();
    if (t.isNotEmpty && !_dateKeyShape.hasMatch(t)) out.add(t);
  } else if (v is Iterable) {
    for (final e in v) {
      _texts(e, out);
    }
  } else if (v is Map) {
    v.forEach((k, e) {
      if (!_unsearched.contains(k)) _texts(e, out);
    });
  }
}

/// Why a record that [query] found is among the results, when the row's [title] does not show it: her own
/// words on the record from the first word the query matched, about [max] characters, cut between words
/// ("bleeding heavily since March…"). The matched word comes first because a row is one line: it must not
/// be the part that is cut off. When little follows it, the words just before it are added, while the whole
/// stays within [lead] characters ("…and heavy bleeding", not a bare "…bleeding"). '' when the title
/// already holds every word of the query, or what matched was the record's date or its kind (there are no
/// words of hers to show).
String searchSnippet(
  FeedItem item,
  String query,
  String title, {
  int max = 40,
  int lead = 24,
}) {
  final parts = query.toLowerCase().trim().split(RegExp(r'\s+'));
  final shown = title.toLowerCase().split(_wordBreak);
  List<String>? texts;
  for (final part in parts) {
    // A date as she typed it ("24/09"): the day is not something to quote.
    if (part.contains('/') || part.contains('-')) continue;
    for (final bit in part.split(_wordBreak)) {
      if (bit.isEmpty || shown.any((w) => w.startsWith(bit))) continue;
      if (texts == null) {
        texts = <String>[];
        _texts(item.rec.data.toJson(), texts);
        // What a spotting day is called (see [searchText]).
        if (item is BleedingItem &&
            bleedingStatus(item.rec.data) == 'spotting') {
          texts.add('Spotting');
        }
      }
      final at = RegExp('(^|[^a-z0-9À-￿])${RegExp.escape(bit)}');
      for (final raw in texts) {
        final text = raw.replaceAll(RegExp(r'\s+'), ' ');
        final lower = text.toLowerCase();
        final m = at.firstMatch(lower);
        if (m == null) continue;
        // (Lower case can change the length of a few letters; then quote the lower-case words.)
        final from = lower.length == text.length ? text : lower;
        var start = m.start + m.group(1)!.length;
        var end = from.length;
        if (end - start > max) {
          // Much follows the word: cut between words.
          final space = from.lastIndexOf(' ', start + max);
          end = space > start + max ~/ 2 ? space : start + max;
        } else {
          // Little follows it: the words just before it too, a few.
          while (start > 0) {
            final before = start >= 2 ? from.lastIndexOf(' ', start - 2) : -1;
            if (end - (before + 1) > lead) break;
            start = before + 1;
          }
        }
        final cut = end < from.length;
        var rest = from.substring(start, end);
        if (cut) rest = rest.replaceFirst(RegExp(r'[\s,;:.–-]+$'), '');
        return '${start > 0 ? '…' : ''}$rest${cut ? '…' : ''}';
      }
    }
  }
  return '';
}

/// The feed narrowed to the records that match [query] (a date, or words from the record). An empty query
/// returns the feed as it is.
///
/// A period is found as a whole. Its days are one row of the list ("Period · 18–23 Sep": [mergeBleedingRuns]),
/// so they are searched as one thing: when the days of a run hold what she typed between them (a date inside
/// it, "heavy" on one of its days), every day of the run stays in, and the list shows the period as it does
/// with no search. (19 Dec 2026, a tester: "medium" kept three of a period's six days, and the list showed
/// "Period · 21–23 Sep" and a lone "Bleeding, medium · Fri 18 Sep", neither of which is on her record.)
List<FeedItem> searchFeed(List<FeedItem> feed, String query) {
  if (query.trim().isEmpty) return feed;
  final found = <String>{};
  final runs = bleedingRuns([
    for (final i in feed)
      if (i is BleedingItem) i.rec,
  ]);
  for (final run in runs) {
    if (run.length < 2) continue;
    final text = [for (final d in run) searchText(BleedingItem(d))].join(' ');
    if (matchesSearch(text, query)) found.addAll(run.map((d) => d.id));
  }
  final inRun = <String>{
    for (final run in runs)
      if (run.length > 1)
        for (final d in run) d.id,
  };
  return [
    for (final i in feed)
      if (i is BleedingItem && inRun.contains(i.rec.id)
          ? found.contains(i.rec.id)
          : matchesSearch(searchText(i), query))
        i,
  ];
}

/// Why a search found a period, when its row's [title] ("Period · 18–23 Sep") does not show it: the first of
/// its days that holds a word she typed. `what` is that day's own answer in lower case ("heavy", "spotting")
/// with `day` the day it is on, for the row to say "heavy on Sun 20 Sep"; or `words` is what she wrote with
/// that day, from the matched word on (see [searchSnippet]). Null when the title already holds the words, or
/// what matched was a date.
({String what, String day, String words})? searchRunReason(
  BleedingRunItem run,
  String query,
  String title,
) {
  for (final d in run.days) {
    final s = searchSnippet(BleedingItem(d), query, title);
    if (s.isEmpty) continue;
    final bare = s.replaceAll('…', '').trim().toLowerCase();
    final answer = bleedingStatus(d.data) == 'spotting'
        ? 'spotting'
        : (d.data.flow ?? '').toLowerCase();
    if (answer.isNotEmpty && bare == answer) {
      return (what: answer, day: d.data.date, words: '');
    }
    return (what: '', day: d.data.date, words: s);
  }
  return null;
}
