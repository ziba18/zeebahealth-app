// For my doctor — the report as a live, editable dashboard (port of rn_legacy/app/(tabs)/doctor/index.tsx).
// Everything on this tab only repeats what Sam entered. One model (shared records/summary.dart) feeds this
// dashboard, the page preview, Show on screen, the plain-text share and the PDF, so they can never say different
// things.
//
// Order (11 Nov 2026 review): the report itself comes first ("Read my report"), so the tab opens on the thing she
// came for and not on a form. Simplified 20 Nov 2026 (owner): the choices fold into one "Report for … Change" line,
// then her questions, then "Before and after your appointment" (fixed reading pages, shared learn/pages.dart).
// Then (research, 10 Nov 2026 — design/HANDOVER.md §7): who it's for + time span → her agenda (printed first on
// the page) → each section as a card she can switch off in place → what the report covers (gaps made visible).
// Wren never appears on this tab.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/doctor_bloc.dart';
import '../../../blocs/doctor_tab_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/doctor/agenda_editor.dart';
import '../../components/doctor/document_preview.dart';
import '../../components/doctor/report_dashboard.dart';
import '../../components/kit/kit.dart';

class DoctorScreen extends StatelessWidget {
  const DoctorScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<DoctorBloc>.value(value: locator<DoctorBloc>()),
      ChangeNotifierProvider<DoctorTabBloc>(
        create: (_) => locator<DoctorTabBloc>(),
      ),
    ],
    child: WebPageTitle(title: 'doctor.title'.tr(), child: const _DoctorView()),
  );
}

/// The section heading used on this tab (RN dash SectionHeader: section style, 12 below).
class DoctorSectionHeader extends StatelessWidget {
  const DoctorSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.sm),
    child: Txt(title, variant: TxtVariant.section, header: true),
  );
}

// "Add a note": the log pages, on the box to write in.
void _openCapture(BuildContext context) => context
    .read<CaptureBloc>()
    .openCapture(const CaptureOptions(start: LogStart.note));

class _DoctorView extends StatelessWidget {
  const _DoctorView();

  @override
  Widget build(BuildContext context) {
    final loadedFor = context.select((RecordsBloc b) => b.loadedFor);
    final loading = context.select((RecordsBloc b) => b.loading);
    final loadError = context.select((RecordsBloc b) => b.error);
    final title = 'doctor.title'.tr();

    if (loadedFor == null && (loading || loadError.isNotEmpty)) {
      return ScreenLarge(
        title: title,
        left: const HeaderAvatar(),
        children: [
          if (loadError.isNotEmpty)
            InlineError(
              message: loadError,
              onRetry: () {
                final id = context.read<UserBloc>().user?.id;
                if (id != null) context.read<RecordsBloc>().load(id);
              },
            )
          else
            SkeletonCards(count: 3, label: 'doctor.loading'.tr()),
        ],
      );
    }

    final empty = context.select((DoctorBloc b) => b.doc.empty);
    final upcoming = context.select((DoctorBloc b) => b.result.upcoming);
    final nothingYet = context.select(
      (DoctorBloc b) => b.doc.empty && b.doc.available.isEmpty,
    );
    final olderData = context.select((DoctorBloc b) => b.olderData);

    return ScreenLarge(
      title: title,
      left: const HeaderAvatar(),
      // This tab staggers its own sections: no second fade on top of them.
      rise: false,
      footer: const TourTargetBox(
        target: TourTarget.doctorShare,
        child: _ShareBar(),
      ),
      children: [
        // The report comes first (12 Dec 2026). A photograph used to fill the top of this tab (owner-approved
        // 23 Nov, assets/photos/report-waiting-room.jpg, still in the app): it pushed the report below the fold.
        // Taken off at the developer's request; the owner has not confirmed.
        // Motion only on this tab, and never the mascot: sections arrive one after another, the paper slides up.
        if (upcoming != null)
          Rise(index: 0, child: _AppointmentCard(upcoming: upcoming)),
        // Nothing recorded at all: the empty state alone, no settings to choose between.
        if (!empty)
          Rise(
            index: 1,
            distance: 36,
            child: Padding(
              padding: EdgeInsets.only(
                top: upcoming != null ? ZSpace.sm : ZSpace.xl,
              ),
              child: const TourTargetBox(
                target: TourTarget.doctorReport,
                child: _Preview(),
              ),
            ),
          ),
        if (!(nothingYet && !olderData))
          Rise(
            index: 2,
            child: Padding(
              padding: EdgeInsets.only(
                top: empty && upcoming == null ? ZSpace.xl : ZSpace.sm,
              ),
              // With nothing in this time span, the options stay open so she can choose a longer one.
              child: nothingYet ? const _Settings() : const _Options(),
            ),
          ),
        if (nothingYet)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.lg),
            // (RN trims the EmptyState's padding to 24 here; the kit EmptyState has no padding override, so it
            // keeps its own 40.)
            child: ZCard(
              tone: CardTone.sunken,
              child: EmptyState(
                message: olderData
                    ? 'doctor.empty_older'.tr()
                    : 'doctor.empty'.tr(),
                action: EmptyAction(
                  'doctor.add_note'.tr(),
                  () => _openCapture(context),
                ),
              ),
            ),
          )
        else
          const Rise(
            index: 3,
            child: Padding(
              padding: EdgeInsets.only(top: ZSpace.xxl),
              child: _Agenda(),
            ),
          ),
        const Rise(
          index: 5,
          child: Padding(
            padding: EdgeInsets.only(top: ZSpace.xxl),
            child: _Learn(),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: ZSpace.xxl),
          child: SafetyLine(),
        ),
      ],
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.upcoming});
  final Rec<AppointmentData> upcoming;

  @override
  Widget build(BuildContext context) {
    final today = context.select((DoctorBloc b) => b.today);
    final narrow = MediaQuery.sizeOf(context).width < 240;
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.xl),
      // The flat grey card of the log pages on this tab too (19 Dec 2026): a test agent counted its white
      // cards with an outline and a shadow as a second design.
      child: ZCard(
        tone: CardTone.sunken,
        child: Row(
          children: [
            if (!narrow) ...[
              // The app's white tile (44 across, corners of 10), as on the "Read my report" card under it:
              // one was round and the other a tall rectangle, side by side (a tester, 19 Dec 2026).
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ZColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: ZIcon('calendar', size: 22, color: ZColors.accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ZSpace.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(
                    upcoming.data.date == today
                        ? 'doctor.appointment_today'.tr()
                        : 'doctor.next_appointment'.tr(),
                    variant: TxtVariant.caption,
                  ),
                  Txt(
                    joinFacts([
                      upcoming.data.who.trim(),
                      // The day stays whole: on a small phone the line ended "Thu 24" with "Sep" under it
                      // (a tester, 19 Dec 2026). Its spaces are ones a line does not break at.
                      formatDay(upcoming.data.date).replaceAll(' ', '\u00A0'),
                    ]),
                    variant: TxtVariant.headline,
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

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final doc = context.select((DoctorBloc b) => b.doc);
    final tab = context.read<DoctorTabBloc>();
    return DocumentPreview(
      doc: doc,
      compact: true,
      onPrint: tab.print,
      onShareText: () => tab.shareText(),
    );
  }
}

/// RN AUDIENCE_HINT.
String _audienceHint(Audience a) => a == Audience.gp
    ? 'doctor.audience_hint_gp'.tr()
    : 'doctor.audience_hint_gynae'.tr();

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final audience = context.select((DoctorBloc b) => b.audience);
    final range = context.select((DoctorBloc b) => b.result.range);
    final hasLast = context.select((DoctorBloc b) => b.result.hasLast);
    final rangeNote = context.select((DoctorBloc b) => b.result.rangeNote);
    final rangeLabelText = context.select((DoctorBloc b) => b.doc.rangeLabel);
    final entries = context.select((DoctorBloc b) => b.doc.entries);
    final nothingYet = context.select(
      (DoctorBloc b) => b.doc.empty && b.doc.available.isEmpty,
    );
    final olderData = context.select((DoctorBloc b) => b.olderData);
    final visitType = context.select((DoctorBloc b) => b.visitType);
    final bloc = context.read<DoctorBloc>();

    final rangeOptions = [
      if (hasLast) SegmentOption(RangeChoice.since, 'doctor.range_since'.tr()),
      SegmentOption(
        RangeChoice.threeMonths,
        hasLast ? 'doctor.range_3m'.tr() : rangeLabel[RangeChoice.threeMonths]!,
      ),
      SegmentOption(
        RangeChoice.sixMonths,
        hasLast ? 'doctor.range_6m'.tr() : rangeLabel[RangeChoice.sixMonths]!,
      ),
    ];

    // The flat grey card, with white controls inside it, as a card of a form is (19 Dec 2026: this panel and
    // the cards under "In the report" were the last white cards with an outline on this tab).
    return ZCard(
      tone: CardTone.sunken,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt('doctor.who_for'.tr(), variant: TxtVariant.groupLabel),
          const SizedBox(height: ZSpace.sm),
          SegmentedControl<Audience>(
            semanticsLabel: 'doctor.who_for_a11y'.tr(),
            options: [
              for (final a in Audience.values)
                SegmentOption(a, audienceLabel[a]!),
            ],
            value: audience,
            onChanged: bloc.setAudience,
          ),
          const SizedBox(height: ZSpace.sm),
          Txt(_audienceHint(audience), variant: TxtVariant.caption),
          if (!(nothingYet && !olderData)) ...[
            const SizedBox(height: ZSpace.sm + ZSpace.xs),
            Txt('doctor.how_far_back'.tr(), variant: TxtVariant.groupLabel),
            const SizedBox(height: ZSpace.sm),
            SegmentedControl<RangeChoice>(
              semanticsLabel: 'doctor.how_far_back_a11y'.tr(),
              options: rangeOptions,
              value: range,
              onChanged: bloc.setRange,
            ),
            const SizedBox(height: ZSpace.sm),
            Txt(
              joinFacts([
                rangeNote.isNotEmpty ? rangeNote : rangeLabelText,
                notesLabel(entries),
              ]),
              variant: TxtVariant.caption,
            ),
          ],
          if (!nothingYet) ...[
            const SizedBox(height: ZSpace.sm + ZSpace.xs),
            Txt('doctor.visit_is'.tr(), variant: TxtVariant.groupLabel),
            const SizedBox(height: ZSpace.sm),
            ChipGroup.single(
              options: [for (final v in visitTypes) ChipOption(v)],
              value: visitType,
              allowDeselect: true,
              onChanged: bloc.setVisitType,
              semanticsLabel: 'doctor.visit_is_a11y'.tr(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simpler page (owner, 20 Nov 2026): the report's options fold into one line with "Change"; what the report
/// contains is already in the paper preview above, so the glance tiles no longer repeat here.
class _Options extends StatelessWidget {
  const _Options();

  @override
  Widget build(BuildContext context) {
    final show = context.select((DoctorTabBloc b) => b.showOptions);
    final audience = context.select((DoctorBloc b) => b.audience);
    final rangeNote = context.select((DoctorBloc b) => b.result.rangeNote);
    final rangeLabelText = context.select((DoctorBloc b) => b.doc.rangeLabel);
    final entries = context.select((DoctorBloc b) => b.doc.entries);
    final reduce = reduceMotionOf(context);

    final line = ZCard(
      tone: CardTone.sunken,
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpace.md,
        vertical: ZSpace.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt('doctor.report_for'.tr(), variant: TxtVariant.caption),
                // One line where there is room for it (a browser, a wide phone). Where there is not: who
                // it is for and how much on one line, the dates on the next, each of them whole. As one
                // run of words it broke inside the dates ("24 Jun–24 Sep / 2026") and left "notes" alone
                // under its number (testers, 19 Dec 2026). The spaces inside a date and a count are ones
                // a line does not break at.
                LayoutBuilder(
                  builder: (context, c) {
                    final painter = TextPainter(
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    );
                    // As Txt draws them: the page's text style with the body style over it.
                    final style = DefaultTextStyle.of(context).style
                        .merge(txtStyle(TxtVariant.body));
                    bool fits(String words) {
                      painter.text = TextSpan(text: words, style: style);
                      painter.layout();
                      return painter.width <= c.maxWidth - 1;
                    }

                    final who = audienceLabel[audience] ?? '';
                    final count = notesLabel(entries).replaceAll(' ', '\u00A0');
                    final dates = rangeLabelText.replaceAll(' ', '\u00A0');
                    // Words in place of the dates ("Since your last visit…") break where words do. Dates
                    // too wide for a line of their own (very large text) are left to break at a space.
                    final span = rangeNote.isNotEmpty
                        ? rangeNote
                        : (fits(dates) ? dates : rangeLabelText);
                    final one = joinFacts([who, span, count]);
                    final words = fits(one)
                        ? one
                        : '${joinFacts([who, count])}\n$span';
                    painter.dispose();
                    return Txt(words);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: ZSpace.sm),
          // The small pill of the app (white on this grey card): it was bare words, with little to press.
          GreyPill(
            label: show ? 'doctor.done'.tr() : 'doctor.change'.tr(),
            // "Change" and "Done" take the same room, so the line beside the pill breaks the same way
            // open and closed and the card keeps one height (it grew a line when it closed).
            roomFor: show ? 'doctor.change'.tr() : 'doctor.done'.tr(),
            plus: false,
            spoken: show
                ? 'doctor.close_options_a11y'.tr()
                : 'doctor.change_options_a11y'.tr(),
            onPressed: context.read<DoctorTabBloc>().toggleOptions,
          ),
        ],
      ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line,
        if (show) ...[
          const SizedBox(height: ZSpace.sm),
          const _Settings(),
          const Rise(
            index: 3,
            child: Padding(
              padding: EdgeInsets.only(top: ZSpace.xl),
              child: _InTheReport(),
            ),
          ),
          Rise(
            index: 4,
            child: Padding(
              padding: const EdgeInsets.only(top: ZSpace.lg),
              child: Builder(
                builder: (context) => CoverageCard(
                  doc: context.select((DoctorBloc b) => b.doc),
                  onAddNote: () => _openCapture(context),
                ),
              ),
            ),
          ),
        ],
      ],
    );
    // With motion reduced the block changes size at once, with no AnimatedSize round it. One with no
    // duration marks itself for layout in the middle of its own layout the second time it is laid out, and
    // when its size changes: Flutter's own check stops the page there in a debug build (found by GitHub's
    // tests, 19 Dec 2026, once the line over it was measured during layout).
    if (reduce) return body;
    return AnimatedSize(
      duration: ZMotion.base,
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: body,
    );
  }
}

class _InTheReport extends StatelessWidget {
  const _InTheReport();

  @override
  Widget build(BuildContext context) {
    final doc = context.select((DoctorBloc b) => b.doc);
    final include = context.select((DoctorBloc b) => b.include);
    final bloc = context.read<DoctorBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DoctorSectionHeader('doctor.in_the_report'.tr()),
        Padding(
          padding: const EdgeInsets.only(
            bottom: ZSpace.sm,
            left: ZSpace.xxs,
            right: ZSpace.xxs,
          ),
          child: Txt(
            'doctor.in_the_report_caption'.tr(),
            variant: TxtVariant.caption,
          ),
        ),
        if (doc.empty)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.sm),
            child: ZCard(
              tone: CardTone.sunken,
              child: Txt(
                'doctor.every_section_off'.tr(),
                variant: TxtVariant.secondary,
              ),
            ),
          ),
        SectionCards(
          doc: doc,
          include: include,
          onToggle: bloc.setInclude,
          onHideQuote: bloc.hideQuote,
          onShowAllQuotes: bloc.showAllQuotes,
        ),
      ],
    );
  }
}

class _Agenda extends StatelessWidget {
  const _Agenda();

  @override
  Widget build(BuildContext context) {
    final agenda = context.select((DoctorBloc b) => b.agenda);
    final upcomingDate = context.select(
      (DoctorBloc b) => b.result.upcoming?.data.date,
    );
    final today = context.select((DoctorBloc b) => b.today);
    final noteError = context.select((DoctorTabBloc b) => b.noteError);
    final tab = context.read<DoctorTabBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AgendaEditor(
          value: agenda,
          onChanged: context.read<DoctorBloc>().setAgenda,
          onCommit: tab.saveAgenda,
          title: agendaTitleFor(upcomingDate == today),
          error: noteError ? 'doctor.note_error'.tr() : '',
        ),
        const SizedBox(height: ZSpace.xxs),
        // The app's small grey pill, as "+ Add" and "Change" are (it was a bare picture and words, the
        // only link of its kind on the signed-in pages).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GreyPill(
            label: 'doctor.choose_common'.tr(),
            plus: false,
            onPressed: () => context.pushNamed(RouteNames.doctorQuestions),
          ),
        ),
      ],
    );
  }
}

/// "Before and after your appointment": the same rows, in the same order, for everyone (shared learn/pages.dart).
class _Learn extends StatelessWidget {
  const _Learn();

  @override
  Widget build(BuildContext context) {
    Widget row(String title, String blurb, VoidCallback onPressed) => Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.xs),
      child: PressableCard(
        flat: true,
        semanticsLabel: title,
        onPressed: onPressed,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt(title, variant: TxtVariant.headline),
            Txt(blurb, variant: TxtVariant.secondary),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DoctorSectionHeader('doctor.learn_header'.tr()),
        row(
          'doctor.questions_title'.tr(),
          'doctor.questions_blurb'.tr(),
          () => context.pushNamed(RouteNames.doctorQuestions),
        ),
        for (final p in learnPages)
          row(
            p.title,
            p.blurb,
            () => context.pushNamed(
              RouteNames.learn,
              pathParameters: {'page': p.id.wire},
            ),
          ),
      ],
    );
  }
}

/// Print and Show in the share bar: an icon WITH its word under it (an icon alone is a guess), 56 tall to match the
/// main button beside it. `label` is the full spoken name; `word` is the short one shown. Disabled: its icon and
/// word go pale (ink-3).
class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    required this.icon,
    required this.label,
    required this.word,
    required this.onPressed,
    this.disabled = false,
    this.busy = false,
  });
  final IconName icon;
  final String label, word;
  final VoidCallback onPressed;
  final bool disabled, busy;

  @override
  Widget build(BuildContext context) {
    final inactive = disabled || busy;
    final fg = inactive ? ZColors.ink3 : ZColors.ink;
    return PressSpring(
      scale: false,
      disabled: inactive,
      onPressed: onPressed,
      semanticsLabel: label,
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minWidth: 64),
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
        // A grey fill beside the black pill, as the two buttons of a question sheet are (it was white with
        // an outline).
        decoration: BoxDecoration(
          color: pressed && !inactive ? ZColors.hairline : ZColors.sunken,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ZIcon(icon, size: 22, color: fg),
          const SizedBox(height: 1),
          Txt(
            word,
            maxScale: 1.3,
            style: ZFont.semibold.copyWith(
              fontSize: 12,
              height: 15 / 12,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// One slim row: Share PDF (the black pill) + Print and Show on screen as labelled icon buttons.
class _ShareBar extends StatefulWidget {
  const _ShareBar();

  @override
  State<_ShareBar> createState() => _ShareBarState();
}

class _ShareBarState extends State<_ShareBar> {
  final _shareKey = GlobalKey();

  Rect? _origin() {
    final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _share() =>
      context.read<DoctorTabBloc>().share('doctor.share_title'.tr(), () {
        Haptics.success();
        // On web the browser's print window is the confirmation; a toast would outlive a cancelled dialog.
        if (!kIsWeb) showToast('doctor.report_ready'.tr());
      }, sharePositionOrigin: _origin());

  @override
  Widget build(BuildContext context) {
    final busy = context.select((DoctorTabBloc b) => b.busy);
    final error = context.select((DoctorTabBloc b) => b.actionError);
    final empty = context.select((DoctorBloc b) => b.doc.empty);
    final width = MediaQuery.sizeOf(context).width;
    final off = empty || busy != null;
    final tab = context.read<DoctorTabBloc>();
    final shareLabel = kIsWeb
        ? 'doctor.save_pdf'.tr()
        : 'doctor.share_pdf'.tr();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != DoctorActionError.none)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.xs),
            child: InlineError(
              message: error == DoctorActionError.pdf
                  ? 'doctor.pdf_error'.tr()
                  : 'doctor.print_error'.tr(),
            ),
          ),
        Row(
          children: [
            // The app's one wide button: the flat black pill, words alone, as every other pinned button is
            // (until 19 Dec 2026 this one alone had a picture before its words and a shadow under it).
            Expanded(
              child: SizedBox(
                key: _shareKey,
                child: BigPill(
                  label: width < 280 ? 'doctor.save'.tr() : shareLabel,
                  spoken: shareLabel,
                  hint: empty
                      ? 'doctor.share_hint_empty'.tr()
                      : kIsWeb
                      ? 'doctor.share_hint_web'.tr()
                      : 'doctor.share_hint'.tr(),
                  loading: busy == DoctorBusy.share,
                  enabled: !off,
                  onPressed: _share,
                ),
              ),
            ),
            const SizedBox(width: ZSpace.xs),
            _BarIconButton(
              icon: 'printer',
              label: 'doctor.print'.tr(),
              word: 'doctor.print'.tr(),
              onPressed: tab.print,
              disabled: off,
              busy: busy == DoctorBusy.print,
            ),
            const SizedBox(width: ZSpace.xs),
            _BarIconButton(
              icon: 'monitor',
              label: 'doctor.show_on_screen'.tr(),
              word: 'doctor.show'.tr(),
              disabled: empty,
              onPressed: () => context.pushNamed(RouteNames.doctorShow),
            ),
          ],
        ),
      ],
    );
  }
}
