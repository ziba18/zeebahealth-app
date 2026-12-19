// A reading page from "Before and after your appointment" (port of rn_legacy/app/(tabs)/doctor/learn/[page].tsx;
// content in shared learn/pages.dart). Fixed content, the same for everyone: this screen never reads her records
// and shows none of her data (see the rules in pages.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/kit/kit.dart';
import 'questions_screen.dart' show backToDoctor;

void _open(String url) {
  launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  ).catchError((_) => false);
}

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key, required this.page});
  final String page;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  @override
  void initState() {
    super.initState();
    // Unknown page: back to the tab (RN <Redirect>). After the frame: navigating during build is not allowed.
    if (learnPage(widget.page) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) GoRouter.maybeOf(context)?.pushNamed(RouteNames.doctor);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = learnPage(widget.page);
    if (page == null) {
      return WebPageTitle(
        title: 'doctor.title'.tr(),
        child: const SizedBox.shrink(),
      );
    }
    return WebPageTitle(
      title: page.title,
      child: _LearnView(page: page),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets(this.items);
  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, b) in items.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : ZSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Txt('•', color: ZColors.ink3)),
              const SizedBox(width: ZSpace.xs),
              Expanded(child: Txt(b)),
            ],
          ),
        ),
    ],
  );
}

class _SourceLink extends StatelessWidget {
  const _SourceLink(this.s);
  final LearnSource s;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(s.url),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Txt(
          s.label,
          variant: TxtVariant.caption,
          style: const TextStyle(decoration: TextDecoration.underline),
        ),
      ),
    ),
  );
}

class _LearnView extends StatelessWidget {
  const _LearnView({required this.page});
  final LearnPage page;

  @override
  Widget build(BuildContext context) {
    return ScreenLarge(
      title: page.title,
      // A reading page: its title is a sentence, on its own lines under the back button.
      logHead: false,
      back: ScreenBack(
        'doctor.title'.tr(),
        onPressed: () => backToDoctor(context),
      ),
      children: [
        const Padding(
          padding: EdgeInsets.only(top: ZSpace.xs),
          child: Txt(learnNotice, variant: TxtVariant.secondary),
        ),
        const SizedBox(height: ZSpace.lg),
        for (final (i, b) in page.blocks.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : ZSpace.md),
            // The app's one card: a grey fill, no outline.
            child: ZCard(
              tone: CardTone.sunken,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final w in [
                    if (b.heading != null)
                      Txt(
                        b.heading!,
                        variant: TxtVariant.headline,
                        header: true,
                      ),
                    if (b.lead != null) Txt(b.lead!),
                    if (b.bullets != null) _Bullets(b.bullets!),
                    for (final t in b.text ?? const <String>[])
                      Txt(
                        t,
                        variant: b.bullets != null
                            ? TxtVariant.secondary
                            : TxtVariant.body,
                      ),
                  ].indexed)
                    Padding(
                      padding: EdgeInsets.only(top: w.$1 == 0 ? 0 : ZSpace.sm),
                      child: w.$2,
                    ),
                ],
              ),
            ),
          ),
        if (page.links?.isNotEmpty ?? false) ...[
          const SizedBox(height: ZSpace.xl),
          Txt(
            'doctor.learn_support'.tr(),
            variant: TxtVariant.groupLabel,
            header: true,
          ),
          for (final l in page.links!)
            Padding(
              padding: const EdgeInsets.only(top: ZSpace.xs),
              // RN align="start": the kit's alignStart drops the button's own padding, so align it here instead.
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Button(
                  label: l.label,
                  variant: ButtonVariant.secondary,
                  icon: 'external-link',
                  semanticsHint: 'doctor.opens_website'.tr(),
                  onPressed: () => _open(l.url),
                ),
              ),
            ),
        ],
        const SizedBox(height: ZSpace.xl),
        Txt(
          'doctor.learn_sources'.tr(),
          variant: TxtVariant.groupLabel,
          header: true,
        ),
        for (final s in page.sources)
          Padding(
            padding: const EdgeInsets.only(top: ZSpace.xxs),
            child: _SourceLink(s),
          ),
        Padding(
          padding: const EdgeInsets.only(top: ZSpace.xs + ZSpace.xxs),
          child: Txt(
            'doctor.learn_disclaimer'.tr(),
            variant: TxtVariant.caption,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: ZSpace.xl),
          child: SafetyLine(),
        ),
      ],
    );
  }
}
