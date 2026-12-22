// Renders the DoctorDoc (shared records/summary.dart) in Flutter. Port of
// rn_legacy/components/zeeba/doctor/DocumentView.tsx. Three sizes of the SAME model:
//   page   — the A4 page at 595 × ≥842 pt (scaled down in DocumentPreview's thumbnail). Same type scale as the
//            PDF (PageType: body 10.5, quotes 12, heads 12).
//   reader — the full-size preview: reflowed to the sheet width, body 15/21, so it can be read on a phone
//            without zooming.
//   large  — Show on screen: body 20/28, quotes 26/34, for handing the phone across the desk.
// Only Sam's own words use the serif. Plum appears only in the heat-strip ramp, clay only for bleeding. The
// document is always ink on white paper, in every appearance (DocColors).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import 'heat_strip.dart';

abstract final class A4 {
  static const width = 595.0;
  static const height = 842.0;
  static const pad = 40.0;
}

enum DocVariant { page, reader, large }

typedef _Pair = (double, double);

class _Scale {
  const _Scale({
    required this.pad,
    required this.title,
    required this.meta,
    required this.head,
    required this.body,
    required this.quote,
    required this.lead,
    required this.label,
    required this.section,
    required this.item,
    required this.gap,
    required this.track,
    required this.rule,
    required this.labelW,
  });
  final double pad;
  final _Pair title, meta, head, body, quote, lead, label;

  /// Space above each section rule / between items.
  final double section, item, gap, track, rule, labelW;
}

_Pair _pt(List<num> v) => (v[0].toDouble(), v[1].toDouble());

final _sizes = <DocVariant, _Scale>{
  DocVariant.page: _Scale(
    pad: A4.pad,
    title: _pt(PageType.title),
    meta: _pt(PageType.meta),
    head: _pt(PageType.head),
    body: _pt(PageType.body),
    quote: _pt(PageType.quote),
    lead: _pt(PageType.lead),
    label: _pt(PageType.label),
    section: PageType.section.toDouble(),
    item: PageType.item.toDouble(),
    gap: 2,
    track: 5,
    rule: 1,
    labelW: 112,
  ),
  DocVariant.reader: const _Scale(
    pad: 16,
    title: (26, 32),
    meta: (13, 18),
    head: (17, 22),
    body: (15, 21),
    quote: (17, 23),
    lead: (18, 24),
    label: (13, 21),
    section: 18,
    item: 10,
    gap: 3,
    track: 8,
    rule: 1,
    labelW: 0,
  ),
  DocVariant.large: const _Scale(
    pad: 20,
    title: (34, 41),
    meta: (17, 24),
    head: (20, 26),
    body: (20, 28),
    quote: (26, 34),
    lead: (26, 34),
    label: (17, 28),
    section: 28,
    item: 14,
    gap: 4,
    track: 12,
    rule: 1,
    labelW: 0,
  ),
};

/// Paper colours.
abstract final class _C {
  static final ink = docColor(DocColors.ink);
  static final ink2 = docColor(DocColors.ink2);
  static final borderStrong = docColor(DocColors.borderStrong);
  static final track = docColor(DocColors.track);
  static final clay = docColor(DocColors.clay);
  static final white = docColor(DocColors.white);
}

class _St {
  _St(this.s)
    : title = _t(s.title, ZFont.serif),
      meta = _t(s.meta, ZFont.regular, _C.ink2),
      head = _t(s.head, ZFont.semibold),
      body = _t(s.body, ZFont.regular),
      strong = _t(s.body, ZFont.semibold),
      muted = _t(s.body, ZFont.regular, _C.ink2),
      label = _t(s.label, ZFont.regular, _C.ink2),
      quote = _t(s.quote, ZFont.serif),
      lead = _t(s.lead, ZFont.serif);

  final _Scale s;
  final TextStyle title, meta, head, body, strong, muted, label, quote, lead;

  static TextStyle _t(_Pair size, TextStyle family, [Color? color]) =>
      family.copyWith(
        fontSize: size.$1,
        height: size.$2 / size.$1,
        color: color ?? _C.ink,
        letterSpacing: 0,
      );

  /// Phone sizes: keep a date's year on the same line as its month ("Wed 23 Sep 2026" never wraps to an orphan
  /// "2026"). The A4 page keeps plain spaces, like the PDF.
  String keepYear(String t) => s.labelW > 0
      ? t
      : t.replaceAllMapped(RegExp(r' (\d{4})\b'), (m) => ' ${m[1]}');
}

final _styles = {for (final v in DocVariant.values) v: _St(_sizes[v]!)};

String _q(String t) => '“${docCurly(t)}”';

class _QuoteBlock extends StatelessWidget {
  const _QuoteBlock({required this.q, required this.st});
  final DocQuote q;
  final _St st;

  @override
  Widget build(BuildContext context) {
    // No facts → the date sits on the quote's line (as in the PDF); otherwise a meta line under it.
    if (q.facts.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(bottom: st.s.item),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${_q(q.text)} '),
              TextSpan(text: st.keepYear(q.dateLabel), style: st.meta),
            ],
          ),
          style: st.quote,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: st.s.item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_q(q.text), style: st.quote),
          Text(joinFacts([st.keepYear(q.dateLabel), q.facts]), style: st.meta),
        ],
      ),
    );
  }
}

/// A4 page only: the same table the PDF prints (date · where · how strong · how long · my words).
const _wordCols = [86.0, 78.0, 74.0, 64.0];

class _WordsTable extends StatelessWidget {
  const _WordsTable({required this.quotes, required this.st});
  final List<DocQuote> quotes;
  final _St st;

  @override
  Widget build(BuildContext context) {
    String dash(String? t) => t == null || t.isEmpty ? '–' : t;
    Widget cell(int i, String text, TextStyle style) => SizedBox(
      width: _wordCols[i],
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Text(text, style: style),
      ),
    );
    final headStyle = st.meta.merge(ZFont.semibold);
    final cellStyle = st.meta.copyWith(color: _C.ink);
    final head = [
      'doctor.doc_col_date'.tr(),
      'doctor.doc_col_where'.tr(),
      'doctor.doc_col_strength'.tr(),
      'doctor.doc_col_long'.tr(),
    ];
    return Semantics(
      container: true,
      label: quotes
          .map((q) => joinFacts([q.dateLabel, q.facts, _q(q.text)]))
          .join('. '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _C.borderStrong, width: 0.75),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < head.length; i++)
                    cell(i, head[i], headStyle),
                  Expanded(
                    child: Text('doctor.doc_col_words'.tr(), style: headStyle),
                  ),
                ],
              ),
            ),
            for (final q in quotes)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: _C.borderStrong, width: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    cell(0, q.dateLabel, cellStyle),
                    cell(1, dash(q.parts?.where), cellStyle),
                    cell(2, dash(q.parts?.strength), cellStyle),
                    cell(3, dash(q.parts?.timing), cellStyle),
                    Expanded(
                      child: Text(
                        _q(q.text),
                        style: st.body.merge(ZFont.serifItalic),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.bars, required this.st});
  final List<FreqBar> bars;
  final _St st;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: st.s.gap * 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < bars.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : st.s.gap * 3),
              child: Semantics(
                container: true,
                label: joinFacts([barText(bars[i]), bars[i].strength]),
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: barText(bars[i]), style: st.strong),
                            if (bars[i].strength.isNotEmpty)
                              TextSpan(
                                text: ' · ${bars[i].strength}',
                                style: st.muted,
                              ),
                          ],
                        ),
                        style: st.body,
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: st.s.gap),
                        child: Container(
                          height: st.s.track,
                          decoration: BoxDecoration(
                            color: _C.track,
                            border: Border.all(
                              color: _C.borderStrong,
                              width: 0.5,
                            ),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor:
                                (bars[i].days /
                                        (bars[i].total < 1
                                            ? 1
                                            : bars[i].total) *
                                        100)
                                    .clamp(1.5, 100) /
                                100,
                            child: ColoredBox(color: _C.ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One visit / history item: bold heading line, then one labelled fact per row. On the page the labels are a
/// 112 pt column (as in the PDF); on phone widths the label sits above its value.
class _DatedItemBlock extends StatelessWidget {
  const _DatedItemBlock({required this.item, required this.st});
  final DatedItem item;
  final _St st;

  @override
  Widget build(BuildContext context) {
    final columns = st.s.labelW > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: st.s.item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            joinFacts([st.keepYear(item.date), item.title]),
            style: st.strong,
          ),
          for (final l in item.lines)
            columns
                ? Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        SizedBox(
                          width: st.s.labelW,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(l.label, style: st.label),
                          ),
                        ),
                        Expanded(child: Text(l.text, style: st.body)),
                      ],
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.only(top: st.s.gap * 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.label, style: st.label),
                        Text(l.text, style: st.body),
                      ],
                    ),
                  ),
        ],
      ),
    );
  }
}

class _SpotMarkPainter extends CustomPainter {
  const _SpotMarkPainter(this.scale);
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _C.clay
      ..strokeWidth = spotStroke * scale;
    paintDashedLine(canvas, 0, size.width, 2, p, [
      for (final n in spotDash) n * scale,
    ]);
  }

  @override
  bool shouldRepaint(_SpotMarkPainter old) => old.scale != scale;
}

/// Key marks drawn like the strip: a solid clay bar (bleeding), a thin dashed clay line (spotting).
InlineSpan _keyMark({required bool bleeding, required _St st}) {
  final w = st.s.meta.$1 * 1.3;
  if (bleeding) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(width: w, height: 3, color: _C.clay),
    );
  }
  final scale = st.s.labelW > 0 ? 1.0 : st.s.meta.$1 / PageType.meta[0];
  return WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: CustomPaint(size: Size(w, 4), painter: _SpotMarkPainter(scale)),
  );
}

class _StripKey extends StatelessWidget {
  const _StripKey({
    required this.bleeding,
    required this.spotting,
    required this.ghost,
    required this.st,
  });
  final bool bleeding, spotting, ghost;
  final _St st;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: stripKey),
          if (bleeding) ...[
            const TextSpan(text: ' '),
            _keyMark(bleeding: true, st: st),
            const TextSpan(text: ' = $stripBleedKey.'),
          ],
          if (spotting) ...[
            const TextSpan(text: ' '),
            _keyMark(bleeding: false, st: st),
            const TextSpan(text: ' = $stripSpotKey.'),
          ],
          if (ghost) TextSpan(text: 'doctor.doc_ghost_key'.tr()),
        ],
      ),
      style: st.meta,
    );
  }
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({
    required this.section,
    required this.st,
    required this.contentWidth,
    required this.variant,
  });
  final DocSection section;
  final _St st;
  final double contentWidth;
  final DocVariant variant;

  List<Widget> _quotes(List<DocQuote> qs) => [
    for (final q in qs) _QuoteBlock(q: q, st: st),
  ];

  @override
  Widget build(BuildContext context) {
    final s = section;
    final page = variant == DocVariant.page;
    final children = <Widget>[];
    switch (s) {
      case WordsSection():
        if (page &&
            s.quotes.any((q) => q.parts != null && q.facts.isNotEmpty)) {
          children.add(_WordsTable(quotes: s.quotes, st: st));
        } else {
          children.addAll(_quotes(s.quotes));
        }
        if (s.more.isNotEmpty) children.add(Text(s.more, style: st.meta));
      case FrequencySection():
        // On the phone reader the key sits ABOVE the squares, so what they mean is read before the tall strip.
        final key = _StripKey(
          bleeding: s.strip.days.any((d) => d.bleeding),
          spotting: s.strip.days.any((d) => d.spotting),
          // The large 'weeks' view outlines bleeding/spotting days that have no note (HeatStrip ghost cells).
          ghost:
              !page &&
              s.strip.days.any((d) => !d.logged && (d.bleeding || d.spotting)),
          st: st,
        );
        children.addAll([
          Text(s.windowLabel, style: st.meta),
          _Bars(bars: s.bars, st: st),
          if (!page)
            Padding(
              padding: EdgeInsets.only(top: st.s.gap * 3),
              child: key,
            ),
          Padding(
            padding: EdgeInsets.only(top: st.s.gap * 5, bottom: st.s.gap * 3),
            child: HeatStrip(
              strip: s.strip,
              width: contentWidth,
              mode: page ? StripMode.page : StripMode.weeks,
              textSize: st.s.meta.$1,
            ),
          ),
          if (page) key,
          Text(joinFacts([s.caption, s.strip.windowNote]), style: st.meta),
        ]);
      case PeriodsSection():
        for (final r in s.runs) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: st.s.item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: r.range, style: st.strong),
                        TextSpan(
                          text:
                              ' · ${daysText(r.days)}${r.flows.isNotEmpty ? ' · ${r.flows}' : ''}',
                        ),
                      ],
                    ),
                    style: st.body,
                  ),
                  ..._quotes(r.notes),
                ],
              ),
            ),
          );
        }
        if (s.spotting.isNotEmpty) {
          children.add(Text(s.spotting, style: st.body));
        }
        if (s.details.isNotEmpty) {
          children.add(
            Padding(
              padding: EdgeInsets.only(top: st.s.gap),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'doctor.doc_from_notes'.tr(),
                      style: st.muted,
                    ),
                    TextSpan(text: s.details.join('  ·  ')),
                  ],
                ),
                style: st.body,
              ),
            ),
          );
        }
      case DailySection():
        for (final r in s.rows) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: st.s.item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: r.name, style: st.strong),
                        // A line ends between two answers, never inside one.
                        TextSpan(
                          text:
                              ' · ${r.counts.split(' · ').map((c) => c.replaceAll(' ', '\u00a0')).join(' · ')}',
                        ),
                      ],
                    ),
                    style: st.body,
                  ),
                  if (r.beforePeriod.isNotEmpty)
                    Text(r.beforePeriod, style: st.meta),
                ],
              ),
            ),
          );
        }
      case CountSection():
        if (s.items.isNotEmpty) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: st.s.item),
              child: Text(s.items.map(countText).join('  ·  '), style: st.body),
            ),
          );
        }
        children.addAll(_quotes(s.quotes));
      case TriedSection():
        for (final t in s.items) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: st.s.item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: t.title, style: st.strong),
                        if (t.kind.isNotEmpty) TextSpan(text: ' · ${t.kind}'),
                        if (t.dates.isNotEmpty)
                          TextSpan(text: ' · ${st.keepYear(t.dates)}'),
                      ],
                    ),
                    style: st.body,
                  ),
                  if (t.helpedAnswer.isNotEmpty || t.sideEffects.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: [
                          if (t.helpedAnswer.isNotEmpty) ...[
                            TextSpan(
                              text: 'doctor.doc_did_it_help'.tr(),
                              style: st.muted,
                            ),
                            TextSpan(text: t.helpedAnswer),
                          ],
                          if (t.helpedAnswer.isNotEmpty &&
                              t.sideEffects.isNotEmpty)
                            const TextSpan(text: ' · '),
                          if (t.sideEffects.isNotEmpty) ...[
                            TextSpan(
                              text: 'doctor.doc_side_effects'.tr(),
                              style: st.muted,
                            ),
                            TextSpan(text: t.sideEffects),
                          ],
                        ],
                      ),
                      style: st.body,
                    ),
                  if (t.noticed.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'doctor.doc_noticed'.tr(),
                            style: st.muted,
                          ),
                          TextSpan(text: _q(t.noticed), style: st.quote),
                        ],
                      ),
                      style: st.body,
                    ),
                ],
              ),
            ),
          );
        }
        children.addAll(_quotes(s.quotes));
      case AppointmentsSection():
        final subLabel = st.label.merge(ZFont.semibold);
        if (s.upcoming.isNotEmpty) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: st.s.gap),
              child: Text(apptAhead, style: subLabel),
            ),
          );
          for (final a in s.upcoming) {
            children.add(_DatedItemBlock(item: a, st: st));
          }
          if (s.items.isNotEmpty) {
            children.add(
              Padding(
                padding: EdgeInsets.only(bottom: st.s.gap),
                child: Text(apptPast, style: subLabel),
              ),
            );
          }
        }
        for (final a in s.items) {
          children.add(_DatedItemBlock(item: withOutcomeLine(a), st: st));
        }
        if (s.outcomes.isNotEmpty) {
          children.add(Text(s.outcomes, style: st.meta));
        }
        if (s.more.isNotEmpty) children.add(Text(s.more, style: st.meta));
      case HistorySection():
        for (final a in s.items) {
          children.add(_DatedItemBlock(item: a, st: st));
        }
        if (s.more.isNotEmpty) children.add(Text(s.more, style: st.meta));
        if (s.family.isNotEmpty) {
          children.add(
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '$familyHistoryLabel: '),
                  TextSpan(text: _q(s.family), style: st.quote),
                ],
              ),
              style: st.label,
            ),
          );
        }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// A past appointment with her "What happened next" ticks as its first line (dashboard and document).
DatedItem withOutcomeLine(DatedItem a) {
  final o = a.outcome;
  if (o == null || o.isEmpty) return a;
  return DatedItem(
    date: a.date,
    title: a.title,
    lines: [DocLine('doctor.doc_what_next'.tr(), o), ...a.lines],
    outcome: a.outcome,
  );
}

/// Page 1 first block: her main priority as the lead quote, then her questions, each in her words.
class _AgendaBody extends StatelessWidget {
  const _AgendaBody({required this.block, required this.st});
  final AgendaBlock block;
  final _St st;

  @override
  Widget build(BuildContext context) {
    final items = [
      if (block.priority.isNotEmpty) Text(_q(block.priority), style: st.lead),
      for (final q in block.questions) Text(_q(q), style: st.quote),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: st.s.item),
          items[i],
        ],
      ],
    );
  }
}

/// "At a glance": the same boxes the PDF prints at the top of page 1. Two per row on phone widths.
class _GlanceBand extends StatelessWidget {
  const _GlanceBand({required this.doc, required this.st, required this.after});
  final DoctorDoc doc;
  final _St st;

  /// Follows the agenda block (rule above, not below).
  final bool after;

  Widget _tile(GlanceStat g) {
    final label = st.meta
        .merge(ZFont.semibold)
        .copyWith(fontSize: st.s.meta.$1 * 0.85);
    final valueSize = st.s.title.$1 * 0.9;
    return Semantics(
      container: true,
      label: '${g.label}: ${g.value}${g.unit}. ${g.sub}',
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.all(st.s.gap * 3),
          decoration: BoxDecoration(
            border: Border.all(color: _C.borderStrong, width: 0.75),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.label.toUpperCase(), style: label),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: g.value),
                    TextSpan(
                      text: g.unit,
                      style: st.meta.merge(ZFont.semibold),
                    ),
                  ],
                ),
                style: ZFont.bold.copyWith(
                  fontSize: valueSize,
                  height: st.s.title.$2 * 0.95 / valueSize,
                  color: _C.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(g.sub, style: st.meta),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wrap = st.s.labelW == 0;
    final gap = st.s.gap * 3;
    final side = BorderSide(color: _C.borderStrong, width: 0.75);
    Widget row(List<GlanceStat> gs) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < gs.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(child: _tile(gs[i])),
          ],
        ],
      ),
    );
    final rows = wrap
        ? [
            for (var i = 0; i < doc.glance.length; i += 2)
              doc.glance.sublist(i, (i + 2).clamp(0, doc.glance.length)),
          ]
        : [doc.glance];
    return Container(
      padding: EdgeInsets.symmetric(vertical: st.s.section * 0.6),
      decoration: BoxDecoration(
        border: after ? Border(top: side) : Border(bottom: side),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            row(rows[i]),
          ],
        ],
      ),
    );
  }
}

/// The document itself. [width] is the page width for reader / large; page is always 595.
class DocumentView extends StatelessWidget {
  const DocumentView({
    super.key,
    required this.doc,
    this.variant = DocVariant.page,
    this.width,
  });
  final DoctorDoc doc;
  final DocVariant variant;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final st = _styles[variant]!;
    final isPage = variant == DocVariant.page;
    final pageWidth = isPage ? A4.width : width ?? 390;
    final contentWidth = pageWidth - st.s.pad * 2;

    Widget block(String title, Widget body, bool first) => Container(
      padding: EdgeInsets.only(top: st.s.section, bottom: st.s.section - 4),
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: _C.borderStrong, width: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: st.s.gap * 2),
            child: Semantics(header: true, child: Text(title, style: st.head)),
          ),
          body,
        ],
      ),
    );

    final blocks = <(String, Widget)>[
      if (doc.agendaBlock != null)
        (doc.agendaBlock!.title, _AgendaBody(block: doc.agendaBlock!, st: st)),
      for (final s in doc.sections)
        (
          s.title,
          _SectionBody(
            section: s,
            st: st,
            contentWidth: contentWidth,
            variant: variant,
          ),
        ),
    ];
    final glanceAt = doc.agendaBlock != null ? 1 : 0;
    final cover = coverageLine(doc);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(doc.title, style: st.title)),
        Container(
          margin: EdgeInsets.only(top: st.s.gap),
          padding: EdgeInsets.only(bottom: st.s.gap * 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: _C.ink, width: st.s.rule),
            ),
          ),
          child: Text(st.keepYear(doc.meta), style: st.meta),
        ),
        for (var i = 0; i < blocks.length; i++) ...[
          // At a glance sits right after her agenda (agenda first: blueprint §3.7a), else at the top.
          if (doc.glance.isNotEmpty && i == glanceAt)
            _GlanceBand(doc: doc, st: st, after: i > 0),
          block(blocks[i].$1, blocks[i].$2, i == 0),
        ],
        if (cover.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: st.s.gap * 3),
            child: Text(cover, style: st.meta),
          ),
      ],
    );
    final footer = Container(
      margin: EdgeInsets.only(top: st.s.section),
      padding: EdgeInsets.only(top: st.s.gap * 2),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: _C.borderStrong, width: 0.5)),
      ),
      child: Text(
        doc.footer,
        style: isPage
            ? st.meta.copyWith(
                fontSize: PageType.footer[0].toDouble(),
                height: PageType.footer[1] / PageType.footer[0],
              )
            : st.meta,
      ),
    );

    Widget page = Container(
      width: pageWidth,
      constraints: BoxConstraints(minHeight: isPage ? A4.height : 0),
      padding: EdgeInsets.all(st.s.pad),
      color: _C.white,
      // spaceBetween keeps the footer at the foot of a short A4 page (RN flexGrow spacer).
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [content, footer],
      ),
    );
    // The A4 page is a fixed-size picture of the printed page (thumbnail, page count): text size settings don't
    // change it, as they don't change the PDF.
    if (isPage) page = MediaQuery.withNoTextScaling(child: page);
    return page;
  }
}
