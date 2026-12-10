// Today's building blocks (Record · Prove · Reach): the check-in card (pain slider, her words, other areas, today's
// entries), pillar headers, the week's tiles and the latest note. Port of
// rn_legacy/components/zeeba/capture/TodayCards.tsx. The check-in card's state lives in TodayBloc.
// (WeekDashboard, PillarHeader, GhostNoteCard and LatestNoteCard are not on Today right now; ported so they are
// ready, as in RN.)
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/focus_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/today_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/dictation.dart';
import '../../../utils/platform/haptics.dart';
import '../kit/kit.dart';
import '../timeline/timeline_nav.dart' show openEntry;
import 'dash.dart';

Widget get _cardHairline =>
    SizedBox(height: 0.5, child: ColoredBox(color: ZColors.hairline));

/// "This week" dashboard: worst pain (gauge) + days recorded (bars), then the days it got in the way.
class WeekDashboard extends StatelessWidget {
  const WeekDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final symptoms = context.select((RecordsBloc b) => b.records.symptom);
    final today = todayKey();
    final days = [for (var i = 0; i < 7; i++) addDays(today, i - 6)];
    final perDay = [
      for (final d in days)
        () {
          final notes = symptoms.where((x) => x.data.date == d).toList();
          if (notes.isEmpty) return null;
          final scores = notes
              .map((n) => worstOf(n.data))
              .whereType<num>()
              .toList();
          return scores.isEmpty ? 0 : scores.reduce((a, b) => a > b ? a : b);
        }(),
    ];
    final recorded = perDay.where((v) => v != null).length;
    final scored = perDay.whereType<num>().where((v) => v > 0).toList();
    final worst = scored.isEmpty
        ? null
        : scored.reduce((a, b) => a > b ? a : b);
    final inTheWay = days
        .where(
          (d) => symptoms.any(
            (x) => x.data.date == d && (x.data.impacts ?? const []).isNotEmpty,
          ),
        )
        .length;
    final letters = 'today.day_letters'.tr();
    final labels = [
      for (final d in days)
        letters[DateTime.parse('${d}T12:00:00').weekday % 7],
    ];
    void toEvidence() => context.pushNamed(RouteNames.timeline);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TileRow(
          children: [
            Tile(
              label: 'today.week_worst'.tr(),
              value: worst == null ? '–' : jsNum(worst),
              unit: worst == null ? null : '/10',
              onPressed: toEvidence,
              child: Gauge(value: worst ?? 0),
            ),
            Tile(
              label: 'today.week_recorded'.tr(),
              value: '$recorded',
              unit: 'today.week_of_7'.tr(),
              onPressed: toEvidence,
              child: MiniBars(values: perDay, labels: labels),
            ),
          ],
        ),
        if (inTheWay > 0)
          Padding(
            padding: const EdgeInsets.only(
              top: ZSpace.sm,
              left: ZSpace.xxs,
              right: ZSpace.xxs,
            ),
            child: Txt.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'today.week_in_way_1'.tr()),
                  TextSpan(
                    text:
                        (inTheWay == 1
                                ? 'today.week_in_way_days_one'
                                : 'today.week_in_way_days_other')
                            .tr(namedArgs: {'n': '$inTheWay'}),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: ZColors.ink,
                    ),
                  ),
                  TextSpan(text: 'today.week_in_way_2'.tr()),
                ],
              ),
              variant: TxtVariant.secondary,
            ),
          ),
      ],
    );
  }
}

/// The three steps every Today section belongs to (BRAND §1: Record · Prove · Reach). A small accent eyebrow names
/// the step, the title says what it is, one line says why it matters, so each card's place in her case is plain.
class PillarHeader extends StatelessWidget {
  const PillarHeader({
    super.key,
    required this.step,
    required this.pillar,
    required this.title,
    this.why,
    this.action,
    this.onAction,
  });
  final int step;

  /// Shown text ('Record' | 'Prove' | 'Reach').
  final String pillar;
  final String title;
  final String? why;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: ZSpace.xxs,
      right: ZSpace.xxs,
      bottom: ZSpace.sm,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'today.step_label'.tr(
            namedArgs: {'step': '$step', 'pillar': pillar},
          ),
          excludeSemantics: true,
          child: Row(
            spacing: 6,
            children: [
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZColors.accentTint,
                  shape: BoxShape.circle,
                ),
                child: Txt(
                  '$step',
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 11,
                    height: 13 / 11,
                    color: ZColors.accent,
                  ),
                ),
              ),
              Txt(pillar, variant: TxtVariant.eyebrow, color: ZColors.accent),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: ZSpace.sm,
          children: [
            Expanded(
              child: Txt(title, variant: TxtVariant.section, header: true),
            ),
            if (action != null && onAction != null)
              PressSpring(
                scale: false,
                onPressed: onAction,
                semanticsLabel: action,
                builder: (context, pressed, child) =>
                    Opacity(opacity: pressed ? 0.5 : 1, child: child),
                child: Txt(
                  action!,
                  variant: TxtVariant.body,
                  color: ZColors.accent,
                ),
              ),
          ],
        ),
        if (why != null) ...[
          const SizedBox(height: 2),
          Txt(why!, variant: TxtVariant.caption),
        ],
      ],
    ),
  );
}

/// Today's entries as chips ("6/10 · 09:12", "Note · 13:05"): proof that what she just did was kept. Each opens
/// its entry.
class _TodayEntries extends StatelessWidget {
  const _TodayEntries({required this.list});
  final List<Rec<SymptomData>> list;

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) return const SizedBox.shrink();
    final shown = list.length > 6 ? list.sublist(list.length - 6) : list;
    return Wrap(
      spacing: ZSpace.xs,
      runSpacing: ZSpace.xs,
      children: [
        for (final r in shown)
          () {
            final n = worstOf(r.data) ?? typicalOf(r.data);
            final time = formatTimeOfDay(noteWrittenAt(r));
            final quick = r.data.source == 'quick';
            final label = joinFacts([
              n != null
                  ? '${jsNum(n)}/10'
                  : quick
                  ? 'today.entry_rough'.tr()
                  : 'today.entry_note'.tr(),
              time,
            ]);
            return PressScale(
              key: ValueKey(r.id),
              onPressed: () => openEntry(context, r.id, from: 'Today'),
              haptic: PressHaptic.selection,
              semanticsLabel: 'today.entry_label'.tr(
                namedArgs: {
                  'kind':
                      (quick
                              ? 'today.entry_kind_pain'
                              : 'today.entry_kind_note')
                          .tr(),
                  'label': label,
                },
              ),
              child: Container(
                height: 48,
                padding: const EdgeInsets.only(left: 8, right: ZSpace.xs),
                decoration: BoxDecoration(
                  color: ZColors.sunken,
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    if (n != null)
                      SeverityTag(value: n.round(), suffix: '/10')
                    else
                      ZIcon(
                        quick ? 'zap' : 'pencil',
                        size: 16,
                        color: ZColors.accent,
                      ),
                    Txt(
                      n != null
                          ? (time.isNotEmpty ? time : 'today.entry_today'.tr())
                          : label,
                      variant: TxtVariant.secondary,
                      color: ZColors.ink,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    ZIcon('chevron-right', size: 14, color: ZColors.ink3),
                  ],
                ),
              ),
            );
          }(),
      ],
    );
  }
}

/// The tick that pops in when today is on the record.
class _DoneTick extends StatelessWidget {
  const _DoneTick();

  @override
  Widget build(BuildContext context) => Pop(
    from: 0.6,
    child: Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ZColors.savedTint,
        shape: BoxShape.circle,
      ),
      child: ZIcon('check', size: 26, color: ZColors.saved, strokeWidth: 2.6),
    ),
  );
}

/// RECORD: the one check-in card, and the one obvious thing to do on Today.
///   Before today's entry — "How's your pain right now?": the number, very big, between a minus and a plus; the
///   slider under it (drag, or tap a digit); one Save button. One tap on a number is a complete entry.
///   After — "Done for today": today's entries as chips, and two ways to add more. It never nags for more.
/// The same record is written as before (a `source: 'quick'` symptom with `worst` and no words); only how it looks
/// changed. Reads and changes TodayBloc.
class CheckInCard extends StatefulWidget {
  const CheckInCard({super.key, this.first = false});
  final bool first;

  @override
  State<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends State<CheckInCard> {
  // RN: VOICE_AVAILABLE && not web. Here: the phone can recognise speech on the device (never on web).
  bool _voice = voiceCaptureSupportedNow ?? false;

  @override
  void initState() {
    super.initState();
    unawaited(
      isVoiceCaptureSupported().then((v) {
        if (mounted && v != _voice) setState(() => _voice = v);
      }),
    );
  }

  Future<void> _log() async {
    final bloc = context.read<TodayBloc>();
    // Where the number is on screen, so the chip can fly from it to the Doctor tab.
    final rect = TourTargets.measure(TourTarget.checkin);
    final from = rect != null && rect.width > 0
        ? (
            x: rect.left + rect.width / 2 - 32,
            y: rect.top + 20,
            w: 64.0,
            h: 34.0,
          )
        : null;
    final saved = await bloc.log(
      from: from,
      failedMessage: 'today.save_failed'.tr(),
    );
    if (saved == null) return;
    Haptics.success();
    showToast(
      saved.pending
          ? 'today.saved_pending'.tr()
          : (saved.hard ? 'today.saved_hard' : 'today.saved').tr(
              namedArgs: {'n': '${saved.value}'},
            ),
      mood: saved.pending
          ? null
          : (saved.hard ? WrenMood.comfort : WrenMood.proud),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TodayBloc>();
    final capture = context.read<CaptureBloc>();
    final done = context.select((TodayBloc b) => b.done);
    final today = todayKey();

    Widget wordBtn(Widget b) => Expanded(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: b,
      ),
    );
    final words = Row(
      spacing: ZSpace.xs,
      children: _voice
          ? [
              wordBtn(
                Button(
                  label: 'today.speak'.tr(),
                  icon: 'mic',
                  variant: ButtonVariant.secondary,
                  semanticsHint: 'today.speak_hint'.tr(),
                  onPressed: () => capture.openCapture(
                    const CaptureOptions(
                      mode: CaptureMode.speak,
                      startRecording: true,
                    ),
                  ),
                ),
              ),
              wordBtn(
                Button(
                  label: 'today.type'.tr(),
                  icon: 'pencil',
                  variant: ButtonVariant.secondary,
                  semanticsLabel: 'today.type_label'.tr(),
                  onPressed: () => capture.openCapture(
                    const CaptureOptions(mode: CaptureMode.type),
                  ),
                ),
              ),
            ]
          : [
              wordBtn(
                Button(
                  label: (done ? 'today.add_note_words' : 'today.write_instead')
                      .tr(),
                  icon: 'pencil',
                  variant: ButtonVariant.secondary,
                  onPressed: () => capture.openCapture(
                    const CaptureOptions(mode: CaptureMode.type),
                  ),
                ),
              ),
            ],
    );

    return ZCard(
      tone: CardTone.hero,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Light glow at the top of the hero card (transparent in the current neutral palette).
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment(0, -0.36),
                    colors: [ZColors.glow, Color(0x00000000)],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(ZSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ZSpace.md,
              children: [
                Row(
                  spacing: ZSpace.xs,
                  children: [
                    const ClayIcon(ClayIconName.record, size: 30),
                    Expanded(
                      child: Txt(
                        'today.record'.tr(),
                        variant: TxtVariant.eyebrow,
                        color: ZColors.accent,
                      ),
                    ),
                    Txt(formatDay(today), variant: TxtVariant.caption),
                  ],
                ),
                if (done)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ZSpace.md,
                    children: [
                      // Once today is recorded the slider is put away, so the tour points here instead.
                      TourTargetBox(
                        target: TourTarget.checkin,
                        child: Row(
                          spacing: ZSpace.sm,
                          children: [
                            const _DoneTick(),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Txt(
                                    'today.done_title'.tr(),
                                    variant: TxtVariant.hero,
                                    header: true,
                                  ),
                                  const SizedBox(height: 2),
                                  Txt(
                                    'today.done_sub'.tr(),
                                    variant: TxtVariant.secondary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _Entries(),
                      _cardHairline,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: ZSpace.xs,
                        children: [
                          Txt(
                            'today.change_caption'.tr(),
                            variant: TxtVariant.caption,
                          ),
                          Row(
                            children: [
                              wordBtn(
                                Button(
                                  label: 'today.add_number'.tr(),
                                  icon: 'plus',
                                  variant: ButtonVariant.secondary,
                                  onPressed: bloc.startAdding,
                                ),
                              ),
                            ],
                          ),
                          words,
                        ],
                      ),
                    ],
                  )
                else ...[
                  _Dial(first: widget.first, onLog: _log),
                  _cardHairline,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ZSpace.xs,
                    children: [
                      Txt(
                        'today.words_caption'.tr(),
                        variant: TxtVariant.caption,
                      ),
                      words,
                    ],
                  ),
                ],
                TourTargetBox(
                  target: TourTarget.noteMore,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ZSpace.xs,
                    children: [
                      Txt('today.note_else'.tr(), variant: TxtVariant.caption),
                      QuickRows(onPeriod: bloc.openBleeding, onCard: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Entries extends StatelessWidget {
  const _Entries();

  @override
  Widget build(BuildContext context) =>
      _TodayEntries(list: context.select((TodayBloc b) => b.todays));
}

/// The number, the slider and the Save button.
class _Dial extends StatelessWidget {
  const _Dial({required this.first, required this.onLog});
  final bool first;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TodayBloc>();
    final value = context.select((TodayBloc b) => b.value);
    final adding = context.select((TodayBloc b) => b.adding);
    final saving = context.select((TodayBloc b) => b.saving);
    final error = context.select((TodayBloc b) => b.error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ZSpace.sm,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(
                    (adding ? 'today.add_number' : 'today.pain_now').tr(),
                    variant: TxtVariant.hero,
                    header: true,
                  ),
                  const SizedBox(height: 2),
                  Txt(
                    (first ? 'today.first_sub' : 'today.sub').tr(),
                    variant: TxtVariant.secondary,
                  ),
                ],
              ),
            ),
            if (adding)
              Transform.translate(
                offset: const Offset(0, -10),
                child: Button(
                  label: 'today.cancel'.tr(),
                  variant: ButtonVariant.text,
                  small: true,
                  onPressed: bloc.cancelAdding,
                ),
              ),
          ],
        ),
        const SizedBox(height: ZSpace.sm),
        TourTargetBox(
          target: TourTarget.checkin,
          child: PainSlider(
            value: value,
            onChanged: bloc.setValue,
            label: 'today.slider_label'.tr(),
            showLabel: false,
            readout: true,
            size: PainSliderSize.large,
            minLabel: 'today.min_label'.tr(),
            maxLabel: 'today.max_label'.tr(),
          ),
        ),
        const SizedBox(height: ZSpace.md),
        Pulse(
          active: first && value != null && !saving,
          radius: ZRadii.pill,
          // Full width, like every other main button: inside Pulse's Stack it shrank to its words and sat at
          // the left (seen on a phone, 10 Dec 2026).
          child: SizedBox(
            width: double.infinity,
            child: Button(
              label: value == null
                  ? 'today.choose_first'.tr()
                  : 'today.save_n'.tr(namedArgs: {'n': '$value'}),
              icon: value == null ? null : 'check',
              onPressed: onLog,
              loading: saving,
              disabled: value == null,
              semanticsHint: 'today.save_hint'.tr(),
            ),
          ),
        ),
        if (error.isNotEmpty) ...[
          const SizedBox(height: ZSpace.xs),
          InlineError(message: error),
        ],
      ],
    );
  }
}

/// Most recent symptom note (by date, then by when it was saved).
Rec<SymptomData>? latestNote(List<Rec<SymptomData>> symptoms) =>
    ([...symptoms]..sort(compareNotesNewestFirst)).firstOrNull;

/// First run: what a saved note will look like here, clearly marked as an example.
class GhostNoteCard extends StatelessWidget {
  const GhostNoteCard({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'today.ghost_label'.tr(),
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.all(ZSpace.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ZRadii.card),
        // RN: a dashed hairline border (Flutter has no dashed border; a solid hairline keeps the shape).
        border: Border.all(color: ZColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ZSpace.sm,
        children: [
          Txt('today.ghost_caption'.tr(), variant: TxtVariant.caption),
          Opacity(
            opacity: 0.85,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Quote('today.ghost_quote'.tr(), maxLines: 2),
                const SizedBox(height: ZSpace.sm),
                Wrap(
                  spacing: ZSpace.xs,
                  runSpacing: ZSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SeverityTag(value: 7, suffix: 'today.suffix_10_worst'.tr()),
                    Txt(
                      'today.ghost_where'.tr(),
                      variant: TxtVariant.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class LatestNoteCard extends StatelessWidget {
  const LatestNoteCard({super.key, required this.note});
  final Rec<SymptomData> note;

  @override
  Widget build(BuildContext context) {
    final s = note.data;
    final words = s.words.trim();
    final worst = worstOf(s);
    final quick = s.source == 'quick';
    // Same reading as Timeline's EntryCard (N7): the worst value leads as a SeverityTag with its words inside the
    // pill, then where / an escape answer on the same line.
    final plain = quick || typicalOf(s) == null;
    final suffix = (plain ? 'today.suffix_10' : 'today.suffix_10_worst').tr();
    final facts = joinFacts([
      labelEscape('today.field_where'.tr(), formatWhere(s)),
      s.strengthText != null
          ? labelEscape('today.field_strength'.tr(), s.strengthText!)
          : '',
    ]);
    final time = formatTimeOfDay(noteWrittenAt(note));
    final date = joinFacts([formatDay(s.date), time]);
    final strength = worst != null
        ? '${jsNum(worst)}/10${plain ? '' : 'today.at_worst'.tr()}'
        : '';
    return PressableCard(
      onPressed: () => openEntry(context, note.id, from: 'Today'),
      semanticsLabel: 'today.latest_label'.tr(
        namedArgs: {
          'date': date,
          'words': words.isNotEmpty ? words : 'today.latest_rough'.tr(),
          'facts': joinFacts([strength, facts]),
        },
      ),
      semanticsHint: 'today.latest_hint'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ZSpace.sm,
        children: [
          // Non-breaking spaces keep the date together, so at 320 it wraps before it rather than orphaning the time.
          Txt(
            'today.latest_caption'.tr(
              namedArgs: {'date': date.replaceAll(' ', ' ')},
            ),
            variant: TxtVariant.caption,
          ),
          if (words.isNotEmpty)
            Quote(words, maxLines: 4)
          else
            Txt('today.latest_rough'.tr(), variant: TxtVariant.headline),
          if (worst != null || facts.isNotEmpty)
            Wrap(
              spacing: ZSpace.xs,
              runSpacing: ZSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (worst != null)
                  SeverityTag(value: worst.round(), suffix: suffix),
                if (facts.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 110),
                    child: FactLine(parts: [facts], maxLines: 2),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// One topic chip: the label is the RN topic name (matched by `topicsFor`); the tag opens the note.
class _QuickRow {
  const _QuickRow(this.label, this.icon, this.key, [this.tag]);
  final String label;
  final IconName icon;

  /// today.json key suffix (`topic_<key>`, `topic_what_<key>`).
  final String key;
  final String? tag;
}

// Tags are hidden note tags (data, never shown as her words).
const _quickRows = [
  _QuickRow('Pain', 'zap', 'pain', 'Pain today'),
  _QuickRow('Bleeding', 'droplet', 'bleeding'),
  _QuickRow(
    'Tummy, bowel or bladder',
    'activity',
    'bowel',
    'Tummy, bowel or bladder',
  ),
  _QuickRow('Tired', 'moon', 'tired', 'Tired'),
  _QuickRow('Mood', 'heart', 'mood', 'Mood'),
  _QuickRow('Skin or hair', 'sparkles', 'skin', 'Skin or hair'),
  _QuickRow('Something new', 'plus', 'other', 'Something new'),
];

const _primaryRows = ['Pain', 'Bleeding', 'Tired', 'Something new'];

/// Topic chips (her chosen areas first), wrapped onto as many rows as they need so none hides off the side. Each
/// opens a note on that topic. Bleeding opens the bleeding sheet (for everyone).
class QuickRows extends StatelessWidget {
  const QuickRows({super.key, required this.onPeriod, this.onCard = false});
  final VoidCallback onPeriod;

  /// Inside a card: sunken chips.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final focus = context.select((FocusBloc b) => b.areas);
    final primary = topicsFor(focus, _primaryRows);
    final rows =
        [
          for (final l in primary) ..._quickRows.where((r) => r.label == l),
          ..._quickRows.where((r) => !primary.contains(r.label)),
        ].where(
          (r) => !(onCard && r.label == 'Pain'),
        ); // the check-in's slider is right above
    final capture = context.read<CaptureBloc>();
    return Semantics(
      label: 'today.note_else'.tr(),
      child: Wrap(
        spacing: ZSpace.xs,
        runSpacing: ZSpace.xs,
        children: [
          for (final r in rows)
            PressScale(
              key: ValueKey(r.label),
              onPressed: () => r.label == 'Bleeding'
                  ? onPeriod()
                  : capture.openCapture(
                      CaptureOptions(mode: CaptureMode.type, tag: r.tag),
                    ),
              haptic: PressHaptic.selection,
              semanticsLabel: 'today.topic_label'.tr(
                namedArgs: {'what': 'today.topic_what_${r.key}'.tr()},
              ),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: ZSpace.md),
                decoration: BoxDecoration(
                  color: onCard ? ZColors.sunken : ZColors.surface,
                  borderRadius: BorderRadius.circular(ZRadii.pill),
                  border: Border.all(color: ZColors.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    ZIcon(
                      r.icon,
                      size: 17,
                      color: r.label == 'Bleeding'
                          ? ZColors.clay
                          : ZColors.accent,
                    ),
                    // Flexible: on a narrow phone or with large text the label shortens instead of overflowing.
                    Flexible(
                      child: Txt(
                        'today.topic_${r.key}'.tr(),
                        variant: TxtVariant.secondary,
                        color: ZColors.ink,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
