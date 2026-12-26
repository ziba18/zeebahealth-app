// "What you track": everything she follows, on one board (owner, 22 Dec 2026: "it's like a CRM … they should be able
// to manage and track everything and anything they want regarding their health").
//
// COPIED FROM monday CRM's board (monday.com/crm, "Lead pipeline", opened in the browser on 22 Dec 2026): the group's
// name in colour over its table, small grey column names, a 6 px bar of the group's colour down the left edge with
// rounded corners, rows with hairlines, the status as a cell filled edge to edge with its word in the middle, and a
// last row "+ Add". Not copied: its blues and turquoise (a cell's colour here is her own answer, pale to strong),
// the comment column, its fonts and its artwork; a phone has room for three columns, not five.
//
// A row opens that thing. A tracker opens a sheet: her last 14 days, answer for today, stop tracking it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/path_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/capture/capture_text_box.dart';
import '../../components/kit/kit.dart';
import '../../components/path/path_words.dart';
import '../../components/timeline/timeline_nav.dart';

/// Her answer's colour: how strong it was. What her day was like (coffee, hours, exercise, water) is not good or
/// bad, so it is grey.
({Color fill, Color ink}) levelColors(String id, int level) {
  const neutral = [
    DayTrack.drinks,
    DayTrack.hours,
    DayTrack.exercise,
    DayTrack.water,
  ];
  final strong = neutral.any((t) => t.name == id) ? ZColors.ink2 : ZColors.data;
  return (
    fill: Color.lerp(
      ZColors.sunken,
      strong,
      const [0.0, 0.2, 0.5, 1.0][level.clamp(0, 3)],
    )!,
    ink: level >= 3 ? ZColors.surface : ZColors.ink,
  );
}

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final path = context.watch<PathBloc>();
    final rec = context.watch<RecordsBloc>().records;
    final from = fromLabelOf(context);

    T? newest<T>(List<T> all, String Function(T) date) => all.isEmpty
        ? null
        : all.reduce((a, b) => date(a).compareTo(date(b)) >= 0 ? a : b);
    final pain = newest(
      rec.symptom.where((r) => worstOf(r.data) != null).toList(),
      (r) => r.data.date,
    );
    final bleed = newest(rec.periodDay, (r) => r.data.date);
    final note = newest(
      rec.symptom.where((r) => r.data.words.trim().isNotEmpty).toList(),
      (r) => r.data.date,
    );
    final treatment = newest(rec.medicine, (r) => r.data.started);
    final visit = newest(rec.appointment, (r) => r.data.date);
    final test = newest(rec.history, (r) => r.data.date);

    void log(LogStart? start) => context.read<CaptureBloc>().openCapture(
      CaptureOptions(mode: CaptureMode.type, start: start),
    );
    void list(String kind) => context.pushNamed(
      RouteNames.records,
      pathParameters: {'kind': kind},
      queryParameters: {'from': 'What you track'},
    );
    String count(int n) =>
        n == 0 ? '' : 'path.n_saved'.tr(namedArgs: {'n': '$n'});

    final worst = pain == null ? null : worstOf(pain.data)!;
    return WebPageTitle(
      title: 'path.tracking_title'.tr(),
      child: ScreenLarge(
        title: 'path.tracking_title'.tr(),
        back: ScreenBack(from, onPressed: () => goBack(context, from)),
        right: GreyPill(
          key: const ValueKey('track-add'),
          label: 'path.add'.tr(),
          onPressed: () => showAddTracker(context),
        ),
        children: [
          _Board(
            name: 'path.g_day'.tr(),
            color: ZColors.data,
            columns: ('path.c_last'.tr(), 'path.c_when'.tr()),
            rows: [
              for (final id in path.tracks)
                _Row(
                  key: ValueKey('board-$id'),
                  name: trackName(id),
                  status: switch (path.latest(id)) {
                    null => '',
                    final l => trackLevel(id, l.level),
                  },
                  colors: switch (path.latest(id)) {
                    null => null,
                    final l => levelColors(id, l.level),
                  },
                  when: path.latest(id)?.date ?? '',
                  onPressed: () => _openTracker(context, id),
                ),
              _AddRow(
                label: 'path.add_row'.tr(),
                onPressed: () => showAddTracker(context),
              ),
            ],
          ),
          _Board(
            name: 'path.g_body'.tr(),
            color: ZColors.clay,
            columns: ('path.c_last'.tr(), 'path.c_when'.tr()),
            rows: [
              _Row(
                key: const ValueKey('board-pain'),
                name: 'path.pain'.tr(),
                status: worst == null ? '' : '$worst/10',
                colors: worst == null
                    ? null
                    : (
                        fill: Color.lerp(
                          ZColors.sunken,
                          ZColors.data,
                          worst / 10,
                        )!,
                        ink: worst >= 8 ? ZColors.surface : ZColors.ink,
                      ),
                when: pain?.data.date ?? '',
                onPressed: () => log(LogStart.pain),
              ),
              // Always here: with the tracker switched off this row is the way back to it (it is not in Profile).
              _Row(
                key: const ValueKey('board-period'),
                name: 'path.period'.tr(),
                status: bleed == null
                    ? ''
                    : bleedingStatus(bleed.data) == 'spotting'
                    ? 'period.strip_spotting'.tr()
                    : 'path.period_day'.tr(),
                colors: bleed == null
                    ? null
                    : (fill: ZColors.clayTint, ink: ZColors.ink),
                when: bleed?.data.date ?? '',
                onPressed: () =>
                    openPeriodTracker(context, from: 'What you track'),
              ),
              _Row(
                key: const ValueKey('board-notes'),
                name: 'path.notes'.tr(),
                status: count(
                  rec.symptom
                      .where((r) => r.data.words.trim().isNotEmpty)
                      .length,
                ),
                when: note?.data.date ?? '',
                onPressed: () => log(LogStart.note),
              ),
            ],
          ),
          _Board(
            name: 'path.g_care'.tr(),
            color: ZColors.ink,
            columns: ('path.c_saved'.tr(), 'path.c_newest'.tr()),
            rows: [
              _Row(
                name: 'path.treatments'.tr(),
                status: count(rec.medicine.length),
                when: _newestDay(
                  treatment?.data.started,
                  treatment?.data.startedPrecision,
                ),
                onPressed: () => list('medicines'),
              ),
              _Row(
                name: 'path.visits'.tr(),
                status: count(rec.appointment.length),
                when: _newestDay(
                  visit?.data.date,
                  visit?.data.datePrecision,
                ),
                onPressed: () => list('appointments'),
              ),
              _Row(
                name: 'path.tests'.tr(),
                status: count(rec.history.length),
                when: _newestDay(test?.data.date, test?.data.datePrecision),
                onPressed: () => list('history'),
              ),
            ],
          ),
          Txt('path.tracking_footer'.tr(), variant: TxtVariant.caption),
        ],
      ),
    );
  }
}

const _statusWidth = 104.0;
const _whenWidth = 66.0;

/// What the narrow "Newest" column shows. "Around April 2019" read "1 Apr" there: a day she never gave, and no
/// year (a test on 26 Dec 2026). An approximate date, or one from another year, is a month and year.
String _newestDay(String? key, String? precision) {
  if (key == null || key.length < 10) return '';
  final p = parseKey(key);
  if (precision == 'year') return '${p.y}';
  if (precision == 'month' || p.y != parseKey(todayKey()).y) {
    return '${monthNames[p.m0].substring(0, 3)} ${p.y}';
  }
  return key;
}

class _Board extends StatelessWidget {
  const _Board({
    required this.name,
    required this.color,
    required this.columns,
    required this.rows,
  });
  final String name;
  final Color color;
  final (String, String) columns;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    Widget head(String s, double w) => SizedBox(
      width: w,
      child: Txt(
        s,
        variant: TxtVariant.caption,
        textAlign: TextAlign.center,
        maxLines: 1,
        maxScale: 1.2,
      ),
    );
    const corner = Radius.circular(8);
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Txt(
                  name,
                  header: true,
                  style: ZFont.semibold.copyWith(
                    fontSize: 18,
                    height: 24 / 18,
                    color: color,
                  ),
                ),
              ),
              head(columns.$1, _statusWidth),
              head(columns.$2, _whenWidth),
            ],
          ),
          const SizedBox(height: ZSpace.xs),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ZColors.surface,
              border: Border.all(color: ZColors.hairline),
              borderRadius: const BorderRadius.horizontal(
                left: corner,
                right: corner,
              ),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, r) in rows.indexed) ...[
                        if (i > 0)
                          Container(height: 1, color: ZColors.hairline),
                        r,
                      ],
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 6,
                  child: ColoredBox(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.name,
    required this.status,
    required this.when,
    required this.onPressed,
    this.colors,
  });
  final String name;

  /// '' = nothing saved yet.
  final String status;
  final ({Color fill, Color ink})? colors;

  /// Date key, or ''.
  final String when;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final day = when.length < 10 ? when : formatShortDate(when, YearMode.never);
    final small = ZFont.regular.copyWith(
      fontSize: 14,
      height: 18 / 14,
      color: ZColors.ink2,
    );
    return PressSpring(
      scale: false,
      semanticsLabel: [
        name,
        status.isEmpty ? 'path.nothing_yet'.tr() : status,
        if (day.isNotEmpty) day,
      ].join('. '),
      onPressed: onPressed,
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : ZColors.surface,
        child: child,
      ),
      child: IntrinsicHeight(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Txt(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZFont.medium.copyWith(
                        fontSize: 16,
                        height: 20 / 16,
                        color: ZColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: _statusWidth,
                alignment: Alignment.center,
                color: status.isEmpty
                    ? ZColors.sunken
                    : colors?.fill ?? ZColors.sunken,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Txt(
                  status.isEmpty ? '–' : status,
                  textAlign: TextAlign.center,
                  maxScale: 1.3,
                  style: ZFont.semibold.copyWith(
                    fontSize: 14,
                    height: 18 / 14,
                    color: status.isEmpty
                        ? ZColors.ink3
                        : colors?.ink ?? ZColors.ink,
                  ),
                ),
              ),
              SizedBox(
                width: _whenWidth,
                child: Center(
                  child: Txt(day, style: small, maxLines: 1, maxScale: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    key: const ValueKey('board-add'),
    scale: false,
    semanticsLabel: label,
    onPressed: onPressed,
    builder: (context, pressed, child) => ColoredBox(
      color: pressed ? ZColors.sunken : ZColors.surface,
      child: child,
    ),
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          ZIcon('plus', size: 18, color: ZColors.ink2),
          const SizedBox(width: ZSpace.xs),
          Expanded(
            child: Txt(
              label,
              style: ZFont.regular.copyWith(
                fontSize: 16,
                height: 20 / 16,
                color: ZColors.ink2,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// "Track something": her own words first, then the ones the app knows.
void showAddTracker(BuildContext context) {
  final path = context.read<PathBloc>();
  var words = '';
  showZSheet(
    context,
    title: 'path.add_title'.tr(),
    builder: (_, close) => StatefulBuilder(
      builder: (_, setState) {
        void add(String id) {
          path.addTrack(id);
          close();
          showToast('path.added'.tr(namedArgs: {'what': trackName(id)}));
        }

        // "sleep" typed by hand is the app's own Sleep, and what is on the page already is not added twice: the
        // log would ask the same thing on two lines (a test on 26 Dec 2026).
        final typed = words.trim().replaceAll(RegExp(r'\s+'), ' ');
        final known = [
          for (final t in DayTrack.values)
            if (trackName(t.name).toLowerCase() == typed.toLowerCase()) t.name,
        ];
        final id = known.isEmpty ? ownTracker(typed) : known.first;
        final already =
            typed.isNotEmpty &&
            [
              ...path.tracks.map(trackName),
              'path.pain'.tr(),
              'timeline.bleeding'.tr(),
              'log.note'.tr(),
            ].any((n) => n.toLowerCase() == typed.toLowerCase());

        void own() {
          if (typed.isNotEmpty && !already) add(id);
        }

        final left = [
          for (final t in DayTrack.values)
            if (!path.tracks.contains(t.name)) t.name,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt('path.add_lede'.tr(), variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.md),
            CaptureTextBox(
              key: const ValueKey('track-own'),
              value: words,
              look: CaptureBoxLook.plain,
              semanticsLabel: 'path.add_own'.tr(),
              placeholder: 'path.add_hint'.tr(),
              onChanged: (v) => setState(
                () => words = v.length > 40 ? v.substring(0, 40) : v,
              ),
              onSubmitted: own,
            ),
            if (left.isNotEmpty) ...[
              const SizedBox(height: ZSpace.lg),
              Txt('path.add_known'.tr(), variant: TxtVariant.groupLabel),
              const SizedBox(height: ZSpace.xs),
              Wrap(
                spacing: ZSpace.xs,
                runSpacing: ZSpace.xs,
                children: [
                  for (final id in left)
                    ZChip(label: trackName(id), onPressed: () => add(id)),
                ],
              ),
            ],
            const SizedBox(height: ZSpace.xl),
            BigPill(
              key: const ValueKey('track-own-add'),
              label: typed.isEmpty
                  ? 'path.add_wait'.tr()
                  : (already ? 'path.add_already' : 'path.add_named').tr(
                      namedArgs: {'what': typed},
                    ),
              enabled: typed.isNotEmpty && !already,
              onPressed: own,
            ),
          ],
        );
      },
    ),
  );
}

void _openTracker(BuildContext context, String id) {
  final path = context.read<PathBloc>();
  final capture = context.read<CaptureBloc>();
  showZSheet(
    context,
    title: trackName(id),
    builder: (_, close) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Txt('path.last_days'.tr(), variant: TxtVariant.secondary),
        const SizedBox(height: ZSpace.sm),
        _LastDays(id: id, path: path),
        const SizedBox(height: ZSpace.xl),
        BigPill(
          key: const ValueKey('track-today'),
          label: 'path.answer_today'.tr(),
          onPressed: () {
            close();
            capture.openCapture(
              const CaptureOptions(
                mode: CaptureMode.type,
                start: LogStart.path,
              ),
            );
          },
        ),
        const SizedBox(height: ZSpace.sm),
        Center(
          child: GreyPill(
            key: const ValueKey('track-stop'),
            label: 'path.stop'.tr(),
            plus: false,
            large: true,
            onPressed: () {
              path.removeTrack(id);
              close();
              showToast('path.stopped'.tr(namedArgs: {'what': trackName(id)}));
            },
          ),
        ),
      ],
    ),
  );
}

/// Her last 14 days for one tracker: a cell a day, coloured as on the board; an empty day is an outline.
class _LastDays extends StatelessWidget {
  const _LastDays({required this.id, required this.path});
  final String id;
  final PathBloc path;

  @override
  Widget build(BuildContext context) {
    final today = todayKey();
    final days = [for (var i = 13; i >= 0; i--) addDays(today, -i)];
    final used = {for (final d in days) ?path.day(d)[id]}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: [
            for (final d in days)
              if (path.day(d)[id] != null)
                '${formatDay(d)}: ${trackLevel(id, path.day(d)[id]!)}',
          ].join('. '),
          child: Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Container(
                    height: 36,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: switch (path.day(d)[id]) {
                        null => null,
                        final l => levelColors(id, l).fill,
                      },
                      borderRadius: BorderRadius.circular(5),
                      border: path.day(d)[id] == null
                          ? Border.all(color: ZColors.hairline)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: ZSpace.xxs),
        Row(
          children: [
            Txt(
              formatShortDate(days.first, YearMode.never),
              variant: TxtVariant.caption,
            ),
            const Spacer(),
            Txt('path.key_today'.tr(), variant: TxtVariant.caption),
          ],
        ),
        if (used.isNotEmpty) ...[
          const SizedBox(height: ZSpace.sm),
          Wrap(
            spacing: ZSpace.md,
            runSpacing: ZSpace.xxs,
            children: [
              for (final l in used)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: levelColors(id, l).fill,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Txt(trackLevel(id, l), variant: TxtVariant.caption),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}
