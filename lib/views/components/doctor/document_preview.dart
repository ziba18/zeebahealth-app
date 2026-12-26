// Port of rn_legacy/components/zeeba/doctor/DocumentPreview.tsx.
// A real thumbnail: a fixed-height crop of the top of page 1 (A4 proportions, capped at 420), with a white fade at
// the foot — no inner scroll, nothing inside it is touchable. Tapping the card opens the document reflowed at
// readable size (body 15) in a full sheet, so Sam can read every word on a phone. The whole page is still laid out
// (unseen) so the caption can say how many A4 pages the PDF will be.
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/shared_pdf.dart' show TextShareResult;
import '../kit/kit.dart';
import 'document_view.dart';

// Printable height per A4 page: 842 pt minus the PDF's 40/34 pt margins and the repeated footer.
const _printPageBody = 842 - 40 - 34 - 28;
const _printVsScreen =
    0.85; // printed length / on-screen length, see `pages` below
const _pageChrome =
    A4.pad * 2 + 28; // the on-screen page's padding + its single footer
const _thumbMaxH = 300.0; // phone: a peek at the page; the section cards below carry the readable content
const _fadeH = 48.0;

/// Reports its child's laid-out height (RN onLayout) after the frame.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const _HeightReporter({required this.onHeight, super.child});
  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightReporter renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox {
  _RenderHeightReporter(this.onHeight);
  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h == _last) return;
    _last = h;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(h));
  }
}

/// The A4 page laid out at full size (595 wide, as tall as it needs).
Widget _fullPage(DoctorDoc doc, ValueChanged<double> onHeight) => OverflowBox(
  alignment: Alignment.topLeft,
  minWidth: A4.width,
  maxWidth: A4.width,
  minHeight: 0,
  maxHeight: double.infinity,
  fit: OverflowBoxFit.deferToChild,
  child: _HeightReporter(
    onHeight: onHeight,
    child: DocumentView(doc: doc),
  ),
);

/// Page 1, scaled to [width] and clipped to [height]. Reports the full laid-out page height.
class _PageCrop extends StatelessWidget {
  const _PageCrop({
    required this.doc,
    required this.width,
    required this.height,
    required this.onHeight,
  });
  final DoctorDoc doc;
  final double width, height;
  final ValueChanged<double> onHeight;

  @override
  Widget build(BuildContext context) {
    final scale = width / A4.width;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          width: width,
          height: height,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: A4.width,
                      height: height / scale,
                      child: _fullPage(doc, onHeight),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _fadeH,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DocumentPreview extends StatefulWidget {
  const DocumentPreview({
    super.key,
    required this.doc,
    this.tall = false,
    this.hero = false,
    this.compact = false,
    this.onPrint,
    required this.onShareText,
  });

  final DoctorDoc doc;
  final bool tall;

  /// Phone hero: the real page as paper.
  final bool hero;

  /// Just the "Read my report" card (the dashboard below already shows the content).
  final bool compact;

  /// Print from inside the full-page sheet.
  final VoidCallback? onPrint;

  /// "Share as text" in the full-page sheet (DoctorPdf.shareText through the page bloc).
  final Future<TextShareResult> Function() onShareText;

  @override
  State<DocumentPreview> createState() => _DocumentPreviewState();
}

class _DocumentPreviewState extends State<DocumentPreview> {
  double _docHeight = A4.height;
  bool _open = false;

  void _onHeight(double h) {
    if (!mounted || h == _docHeight) return;
    setState(() => _docHeight = h);
  }

  // The on-screen page runs about 15% longer than the PDF's compact tables. Measured on Sam's seed (real Chromium
  // PDF vs this height): 2.18 / 1.96 / 1.68 / 1.17 screen pages printed as 2 / 2 / 2 / 1 pages, each at or just
  // under the estimate (design/a4-gap.md, run 22). Never lower the factor without re-measuring.
  int get _pages => math.max(
    1,
    (((_docHeight - _pageChrome) / _printPageBody) * _printVsScreen).ceil(),
  );

  String _pagesText({bool capital = false}) {
    final p = _pages;
    if (p == 1) {
      return capital
          ? 'doctor.preview_one_page_cap'.tr()
          : 'doctor.preview_one_page'.tr();
    }
    return (capital
            ? 'doctor.preview_about_pages_cap'
            : 'doctor.preview_about_pages')
        .tr(namedArgs: {'n': '$p'});
  }

  Future<void> _shareText() async {
    try {
      final how = await widget.onShareText();
      if (how == TextShareResult.copied) showToast('doctor.text_copied'.tr());
    } catch (e) {
      // A cancelled browser share is not an error (RN AbortError).
      if (!'$e'.contains('AbortError')) showToast('doctor.text_failed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doc;
    final big = widget.tall || widget.hero;
    final notes = reportNotes(doc.entries, empty: doc.empty);
    final words = doc.section<WordsSection>()?.quotes.firstOrNull;
    final hint = 'doctor.preview_hint'.tr();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (big) ...[
          LayoutBuilder(
            builder: (context, c) {
              final inner = math.max(
                0.0,
                c.maxWidth - 2,
              ); // inside the 1 px border
              final thumbH = math.min(
                (inner * (A4.height / A4.width)).roundToDouble(),
                widget.tall
                    ? _thumbMaxH * 2
                    : (widget.hero ? 400.0 : _thumbMaxH),
              );
              return PressSpring(
                scale: false,
                onPressed: () => setState(() => _open = true),
                semanticsLabel: 'doctor.preview_big_a11y'.tr(
                  namedArgs: {'pages': _pagesText()},
                ),
                semanticsHint: hint,
                builder: (context, pressed, child) =>
                    Opacity(opacity: pressed ? 0.85 : 1, child: child),
                // Paper in both appearances: the report is always ink on white.
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: ZColors.white,
                    borderRadius: BorderRadius.circular(ZRadii.input),
                    border: Border.all(color: const Color(0x14000000)),
                    boxShadow: ZShadows.paper,
                  ),
                  child: inner > 0
                      ? _PageCrop(
                          doc: doc,
                          width: inner,
                          height: thumbH,
                          onHeight: _onHeight,
                        )
                      : const SizedBox(height: _thumbMaxH),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.sm),
            child: Txt(
              widget.hero
                  ? 'doctor.preview_hero_caption'.tr(
                      namedArgs: {'pages': _pagesText(), 'notes': notes},
                    )
                  : 'doctor.preview_caption'.tr(
                      namedArgs: {
                        'notes': notes,
                        'range': doc.rangeLabel,
                        'pages': _pagesText(),
                      },
                    ),
              variant: TxtVariant.secondary,
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          // Phones: the page itself is far too small to read as a thumbnail, so it is a labelled card that opens
          // the readable version. The page is still laid out, unseen, so the page count stays measured.
          ExcludeSemantics(child: Offstage(child: _fullPage(doc, _onHeight))),
          if (widget.compact)
            _ReportCover(
              range: doc.rangeLabel,
              notes: notes,
              pages: _pagesText(capital: true),
              semanticsLabel: 'doctor.report_card_a11y'.tr(
                namedArgs: {
                  'pages': _pagesText(),
                  'notes': notes,
                  'range': doc.rangeLabel,
                },
              ),
              hint: hint,
              onPressed: () => setState(() => _open = true),
            )
          else
            _ReportCard(
              title: 'doctor.see_full_page'.tr(),
              // Two lines, each whole: how much there is, then the dates. As one run of facts the dates were
              // cut in two at the card's edge ("24 Jun–24 / Sep 2026": a tester, 19 Dec 2026).
              subtitle: [
                joinFacts([_pagesText(capital: true), notes]),
                doc.rangeLabel,
              ].where((t) => t.trim().isNotEmpty).join('\n'),
              semanticsLabel: 'doctor.report_card_a11y'.tr(
                namedArgs: {
                  'pages': _pagesText(),
                  'notes': notes,
                  'range': doc.rangeLabel,
                },
              ),
              hint: hint,
              onPressed: () => setState(() => _open = true),
            ),
        ],
        if (words != null && !widget.hero && !widget.compact)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(
                  'doctor.in_your_words'.tr(
                    namedArgs: {'date': words.dateLabel},
                  ),
                  variant: TxtVariant.caption,
                ),
                const SizedBox(height: ZSpace.xxs),
                Quote(words.text, maxLines: 3),
              ],
            ),
          ),
        if (widget.tall)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs),
            child: Button(
              label: 'doctor.see_full_page'.tr(),
              variant: ButtonVariant.secondary,
              semanticsHint: hint,
              onPressed: () => setState(() => _open = true),
            ),
          ),
        if (kIsWeb && !widget.hero && !widget.compact)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xs),
            child: Txt(
              'doctor.web_save_caption'.tr(),
              variant: TxtVariant.caption,
              textAlign: TextAlign.center,
            ),
          ),
        if (doc.sections.isNotEmpty && !widget.hero && !widget.compact)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  'doctor.in_this_report'.tr(),
                  variant: TxtVariant.groupLabel,
                ),
                for (final sec in doc.sections)
                  Padding(
                    padding: const EdgeInsets.only(top: ZSpace.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2, right: ZSpace.xs),
                          child: ExcludeSemantics(
                            child: ZIcon(
                              'check',
                              size: 16,
                              color: ZColors.ink3,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Txt(sec.title, variant: TxtVariant.secondary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ZSheet(
          visible: _open,
          onClose: () => setState(() => _open = false),
          title: 'doctor.your_report'.tr(),
          full: true,
          scroll: false,
          closeLabel: 'doctor.close_report'.tr(),
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: ZSpace.xxxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      border: Border.all(color: ZColors.hairline),
                      borderRadius: BorderRadius.circular(ZRadii.input),
                    ),
                    child: DocumentView(
                      doc: doc,
                      variant: DocVariant.reader,
                      width: c.maxWidth - 2,
                    ),
                  ),
                  const SizedBox(height: ZSpace.lg),
                  Wrap(
                    spacing: ZSpace.xs,
                    runSpacing: ZSpace.xs,
                    children: [
                      _FlexButton(
                        minWidth: 150,
                        maxWidth: c.maxWidth,
                        child: Button(
                          label: 'doctor.share_text'.tr(),
                          icon: 'message-circle',
                          variant: ButtonVariant.secondary,
                          semanticsHint: 'doctor.share_text_hint'.tr(),
                          onPressed: _shareText,
                        ),
                      ),
                      if (widget.onPrint != null)
                        _FlexButton(
                          minWidth: 120,
                          maxWidth: c.maxWidth,
                          child: Button(
                            label: 'doctor.print'.tr(),
                            icon: 'printer',
                            variant: ButtonVariant.secondary,
                            onPressed: widget.onPrint!,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// RN `flex: 1, minWidth: n` inside a wrapping row: two buttons share the width, and wrap when too narrow.
class _FlexButton extends StatelessWidget {
  const _FlexButton({
    required this.minWidth,
    required this.maxWidth,
    required this.child,
  });
  final double minWidth, maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final half = (maxWidth - ZSpace.xs) / 2;
    return SizedBox(width: half >= minWidth ? half : maxWidth, child: child);
  }
}

/// The report's cover and the row under it, one button: Lovable's C3 report page in C5's blue (kit/marble.dart).
class _ReportCover extends StatelessWidget {
  const _ReportCover({
    required this.range,
    required this.notes,
    required this.pages,
    required this.semanticsLabel,
    required this.hint,
    required this.onPressed,
  });
  final String range, notes, pages, semanticsLabel, hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    TextStyle small(double size) => ZFont.regular.copyWith(
      fontSize: size,
      height: 1.35,
      color: ZColors.white,
    );
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: semanticsLabel,
      semanticsHint: hint,
      builder: (context, pressed, child) =>
          Opacity(opacity: pressed ? 0.85 : 1, child: child),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: ZColors.hero,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(92),
                  bottom: Radius.circular(10),
                ),
              ),
              child: Marble(
                opacity: 0.5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 44, 26, 24),
                  child: Column(
                    children: [
                      Eyebrow(
                        'doctor.cover_eyebrow'.tr(),
                        color: ZColors.white,
                      ),
                      const SizedBox(height: 18),
                      Txt(
                        'doctor.cover_title'.tr(),
                        textAlign: TextAlign.center,
                        maxScale: 1.3,
                        style: ZFont.display.copyWith(
                          fontSize: 38,
                          height: 1.1,
                          letterSpacing: -0.7,
                          color: ZColors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Txt(range, textAlign: TextAlign.center, style: small(14)),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Txt(notes, maxScale: 1.4, style: small(20)),
                          ),
                          ZIcon('file-text', size: 30, color: ZColors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Txt(
                          'doctor.read_my_report'.tr(),
                          variant: TxtVariant.headline,
                        ),
                        Txt(
                          joinFacts([pages, notes]),
                          variant: TxtVariant.secondary,
                        ),
                      ],
                    ),
                  ),
                  ZIcon('chevron-right', size: 20, color: ZColors.ink2),
                ],
              ),
            ),
            Container(height: 1, color: ZColors.hairline),
          ],
        ),
      ),
    );
  }
}

/// The labelled "Read my report" card (file icon, title, pages · notes · range, chevron).
class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.subtitle,
    required this.semanticsLabel,
    required this.hint,
    required this.onPressed,
  });
  final String title, subtitle, semanticsLabel, hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressSpring(
      scale: false,
      onPressed: onPressed,
      semanticsLabel: semanticsLabel,
      semanticsHint: hint,
      builder: (context, pressed, child) => Opacity(
        opacity: pressed ? 0.85 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(ZSpace.md),
          // The flat grey card of the log pages, with a white tile for the paper (19 Dec 2026; it was a white
          // card with an outline and a deep shadow).
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(ZRadii.card),
          ),
          child: child,
        ),
      ),
      child: ExcludeSemantics(
        child: Row(
          children: [
            // The app's white tile (44 across, corners of 10), as on the appointment card over it.
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ZColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: ZIcon('file-text', size: 22, color: ZColors.accent),
            ),
            const SizedBox(width: ZSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(title, variant: TxtVariant.headline),
                  Txt(subtitle, variant: TxtVariant.secondary),
                ],
              ),
            ),
            ZIcon('chevron-right', size: 20, color: ZColors.ink3),
          ],
        ),
      ),
    );
  }
}

/// "30 notes"; before the first one, words and not a zero. A report that holds something else (her period, a
/// medicine) is not called empty.
String reportNotes(int n, {required bool empty}) => n > 0
    ? notesLabel(n)
    : (empty ? 'doctor.no_notes' : 'doctor.first_entries').tr();
