// Helpers for the domain parity tests: read the fixtures recorded from the RN code under Node, rebuild the same
// inputs in Dart, and turn Dart models into the RN JSON shapes so they can be compared field by field.
import 'dart:convert';
import 'dart:io';

import 'package:zeeba_shared/zeeba_shared.dart';

dynamic fixture(String name) =>
    jsonDecode(File('test/domain/fixtures/$name').readAsStringSync());

/// Design-preview "today" (2026-09-24), as the fixtures were recorded.
void pinPreviewToday() {
  SharedEnv.isPreview = true;
  SharedEnv.previewToday = '2026-09-24';
}

Json _m(Object? o) => (o as Map).cast<String, dynamic>();

/// The RN "rich" case: the preview seed plus synthetic legacy / quick / holistic / spotting records.
SummaryInput richInput() {
  final t = fixture('timeline_golden.json') as Map;
  final b = sampleBuckets();
  final extraSym = (t['extraSym'] as List).map(_m).toList();
  final extraPeriod = (t['extraPeriod'] as List).map(_m).toList();
  final rich = _m(t['rich']);
  final onset = _m(rich['onset']);
  return SummaryInput(
    symptoms: [
      ...b.symptom,
      for (var i = 0; i < extraSym.length; i++)
        Rec<SymptomData>(
          id: 'x-$i',
          data: SymptomData.fromJson(extraSym[i]),
          createdAt: '${extraSym[i]['date']}T09:0$i:00.000Z',
        ),
    ],
    periodDays: [
      ...b.periodDay,
      for (var i = 0; i < extraPeriod.length; i++)
        Rec<PeriodDayData>(
          id: 'xp-$i',
          data: PeriodDayData.fromJson(extraPeriod[i]),
          createdAt: '${extraPeriod[i]['date']}T09:00:00.000Z',
        ),
    ],
    medicines: b.medicine,
    history: b.history,
    appointments: b.appointment,
    name: 'Sam',
    onset: {
      for (final e in onset.entries)
        OnsetGroup.values.byName(e.key): Onset(
          month: (e.value as Map)['month'] as int?,
          year: (e.value as Map)['year'] as int?,
          notSure: (e.value as Map)['notSure'] as bool?,
        ),
    },
    fertility: rich['fertility'] as String,
    familyHistory: rich['familyHistory'] as String,
  );
}

SummaryInput seedInput() =>
    SummaryInput.fromBuckets(sampleBuckets(), name: 'Sam');

const emptyInput = SummaryInput(
  symptoms: [],
  periodDays: [],
  medicines: [],
  history: [],
  appointments: [],
);

SummaryOptions optionsFromJson(Json o) => SummaryOptions(
  from: o['from'] as String,
  to: o['to'] as String,
  today: o['today'] as String,
  visitType: o['visitType'] as String?,
  agenda: o['agenda'] as String?,
  appointmentToday: o['appointmentToday'] == true,
  include: {
    for (final e in _m(o['include'] ?? {}).entries)
      SectionId.values.byName(e.key): e.value as bool,
  },
  audience: o['audience'] == 'gynae' ? Audience.gynae : Audience.gp,
  hiddenQuotes: ((o['hiddenQuotes'] as List?) ?? const []).cast<String>(),
);

// ---- Dart model → RN JSON shape ------------------------------------------------------------

Json quoteJson(DocQuote q) => {
  'date': q.date,
  'dateLabel': q.dateLabel,
  'text': q.text,
  'facts': q.facts,
  if (q.parts != null)
    'parts': {
      'where': q.parts!.where,
      'strength': q.parts!.strength,
      'timing': q.parts!.timing,
    },
};
Json lineJson(DocLine l) => {'label': l.label, 'text': l.text};
Json countJson(CountItem c) => {'label': c.label, 'days': c.days};
Json barJson(FreqBar b) => {
  'label': b.label,
  'days': b.days,
  'total': b.total,
  'strength': b.strength,
};
Json heatJson(HeatDay d) => {
  'date': d.date,
  'logged': d.logged,
  'value': d.value,
  'bleeding': d.bleeding,
  'spotting': d.spotting,
};
Json triedJson(TriedItem t) => {
  'title': t.title,
  'kind': t.kind,
  'dates': t.dates,
  'noticed': t.noticed,
  'helped': t.helped,
  'helpedAnswer': t.helpedAnswer,
  'sideEffects': t.sideEffects,
};
Json datedJson(DatedItem a) => {
  'date': a.date,
  'title': a.title,
  if (a.outcome != null) 'outcome': a.outcome,
  'lines': a.lines.map(lineJson).toList(),
};

Json sectionJson(DocSection s) => switch (s) {
  WordsSection() => {
    'id': 'words',
    'title': s.title,
    'quotes': s.quotes.map(quoteJson).toList(),
    'more': s.more,
  },
  FrequencySection() => {
    'id': 'frequency',
    'title': s.title,
    'windowLabel': s.windowLabel,
    'bars': s.bars.map(barJson).toList(),
    'strip': {
      'from': s.strip.from,
      'to': s.strip.to,
      'label': s.strip.label,
      'days': s.strip.days.map(heatJson).toList(),
      'windowNote': s.strip.windowNote,
    },
    'caption': s.caption,
  },
  PeriodsSection() => {
    'id': 'periods',
    'title': s.title,
    'runs': [
      for (final r in s.runs)
        {
          'range': r.range,
          'days': r.days,
          'flows': r.flows,
          'notes': r.notes.map(quoteJson).toList(),
        },
    ],
    'spotting': s.spotting,
    'details': s.details,
  },
  DailySection() => {
      'rows': [for (final r in s.rows) r.counts],
    },
  CountSection() => {
    'id': s.id.name,
    'title': s.title,
    'items': s.items.map(countJson).toList(),
    'quotes': s.quotes.map(quoteJson).toList(),
  },
  TriedSection() => {
    'id': 'tried',
    'title': s.title,
    'items': s.items.map(triedJson).toList(),
    'quotes': s.quotes.map(quoteJson).toList(),
  },
  HistorySection() => {
    'id': 'history',
    'title': s.title,
    'items': s.items.map(datedJson).toList(),
    'more': s.more,
    'family': s.family,
  },
  AppointmentsSection() => {
    'id': 'appointments',
    'title': s.title,
    'upcoming': s.upcoming.map(datedJson).toList(),
    'items': s.items.map(datedJson).toList(),
    'more': s.more,
    'since': s.since,
    'outcomes': s.outcomes,
  },
};

Json docJson(DoctorDoc d) => {
  'title': d.title,
  'meta': d.meta,
  'audience': d.audience.name,
  'glance': [
    for (final g in d.glance)
      {
        'id': g.id.name,
        'label': g.label,
        'value': g.value,
        'unit': g.unit,
        'sub': g.sub,
      },
  ],
  'wordsHidden': d.wordsHidden,
  'spanDays': d.spanDays,
  'from': d.from,
  'to': d.to,
  'rangeLabel': d.rangeLabel,
  'agenda': d.agenda,
  'agendaTitle': d.agendaTitle,
  'agendaBlock': d.agendaBlock == null
      ? null
      : {
          'title': d.agendaBlock!.title,
          'priority': d.agendaBlock!.priority,
          'questions': d.agendaBlock!.questions,
        },
  'sections': d.sections.map(sectionJson).toList(),
  'available': [
    for (final m in d.available)
      {'id': m.id.name, 'title': m.title, 'sensitive': m.sensitive},
  ],
  'entries': d.entries,
  'domains': [
    for (final x in d.domains)
      {
        'id': x.id.name,
        'heading': x.heading,
        'state': x.state.wire,
        'text': x.text,
        'onset': x.onset,
      },
  ],
  'completeness': d.completeness,
  'footer': d.footer,
  'empty': d.empty,
};

Json patternsJson(PatternsModel m) => {
  'from': m.from,
  'to': m.to,
  'totalDays': m.totalDays,
  'notes': m.notes,
  'noteDays': m.noteDays,
  'weeks': [
    for (final w in m.weeks)
      {
        'from': w.from,
        'to': w.to,
        'label': w.label,
        'noteDays': w.noteDays,
        'peak': w.peak,
      },
  ],
  'days': m.days.map(heatJson).toList(),
  'strongDays': m.strongDays,
  'zones': m.zones.map(barJson).toList(),
  'bleedingDays': m.bleedingDays,
  'spottingDays': m.spottingDays,
  'impacts': m.impacts.map(countJson).toList(),
  'tried': m.tried.map(triedJson).toList(),
  'latest': m.latest == null ? null : quoteJson(m.latest!),
  'tooEarly': m.tooEarly,
};
