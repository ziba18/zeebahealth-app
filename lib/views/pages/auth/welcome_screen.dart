// Welcome: three picture cards she can swipe, one line under each, two buttons.
// Laid out the way MyFitnessPal opens (owner's recording, 13 Dec 2026): "Welcome to" and the name at the
// top, a card that shows the app at work with the next card peeking in at the edge, a bold line that carries
// one sentence across the three cards, dots, then the main button and the sign-in link.
// The cards move on by themselves every few seconds until she touches them; with Reduce Motion they stay put.
// The three cards are the app's three jobs: record, prove, reach. On each sits one tile of the dashboards the
// owner approved on 14 Dec 2026, with example numbers (components/dashboards/sample_dashboards.dart).
import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/analytics.dart';
import '../../components/dashboards/dash_tiles.dart';
import '../../components/dashboards/sample_dashboards.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/scaffold.dart';

const _lines = [
  'auth.welcome_card_record',
  'auth.welcome_card_prove',
  'auth.welcome_card_reach',
];

const _recordPhoto = 'assets/photos/welcome-record.jpg';
const _chartsPicture = 'assets/photos/welcome-charts.jpg';
const _reportPhoto = 'assets/photos/report-waiting-room.jpg';

/// The page's side padding (FlowScreen), which the cards reach across.
const _bleed = ZLayout.gutter + ZSpace.xxs;

/// How long a card stays before the next one slides in.
const _stay = Duration(seconds: 4);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // Each card is a little narrower than the screen, so its neighbours show at the edges.
  final _cards = PageController(viewportFraction: 0.88);
  Timer? _auto;
  int _card = 0;
  bool _warmed = false;

  @override
  void initState() {
    super.initState();
    track(AnalyticsEvent.welcomeViewed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The pictures are ready before she swipes to them.
    if (!_warmed) {
      _warmed = true;
      for (final picture in const [
        _recordPhoto,
        _chartsPicture,
        _reportPhoto,
      ]) {
        unawaited(
          precacheImage(AssetImage(picture), context, onError: (_, _) {}),
        );
      }
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _stopAuto();
    } else {
      _auto ??= Timer.periodic(_stay, (_) => _next());
    }
  }

  void _next() {
    if (!mounted || !_cards.hasClients) return;
    _cards.animateToPage(
      (_card + 1) % _lines.length,
      duration: ZMotion.base,
      curve: Curves.easeInOut,
    );
  }

  /// Once she touches the cards they are hers to move.
  void _stopAuto() {
    _auto?.cancel();
    _auto = null;
  }

  @override
  void dispose() {
    _auto?.cancel();
    _cards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlowScreen(
      glow: GlowStrength.full,
      scroll: false,
      footer: [
        FlowButton(
          label: 'auth.sign_up_free'.tr(),
          onPressed: () => context.pushNamed(RouteNames.register),
        ),
        const SizedBox(height: ZSpace.xxs),
        FlowButton(
          label: 'auth.log_in'.tr(),
          variant: ButtonVariant.text,
          onPressed: () => context.pushNamed(RouteNames.login),
        ),
      ],
      child: Column(
        children: [
          const SizedBox(height: ZSpace.md),
          Txt(
            'auth.welcome_to'.tr(),
            style: ZFont.semibold.copyWith(
              fontSize: 14,
              height: 18 / 14,
              color: ZColors.ink2,
            ),
          ),
          Txt(
            'auth.welcome_wordmark'.tr(),
            header: true,
            maxScale: 1.3,
            style: ZFont.display.copyWith(
              fontSize: 30,
              height: 36 / 30,
              letterSpacing: -0.6,
              color: ZColors.accent,
            ),
          ),
          const SizedBox(height: ZSpace.lg),
          Expanded(
            child: LayoutBuilder(
              // The cards run to the screen's edges, past the page's side padding.
              builder: (context, c) => OverflowBox(
                minWidth: c.maxWidth + 2 * _bleed,
                maxWidth: c.maxWidth + 2 * _bleed,
                child: Listener(
                  onPointerDown: (_) => _stopAuto(),
                  child: PageView.builder(
                    controller: _cards,
                    // Not clipped, so the cards' shadows are whole.
                    clipBehavior: Clip.none,
                    // A mouse can drag the cards too (the web preview on a computer).
                    scrollBehavior: const MaterialScrollBehavior().copyWith(
                      dragDevices: PointerDeviceKind.values.toSet(),
                    ),
                    itemCount: _lines.length,
                    onPageChanged: (i) => setState(() => _card = i),
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Semantics(
                        image: true,
                        label: _lines[i].tr(),
                        child: ExcludeSemantics(child: _CardFrame(index: i)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.md),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : ZMotion.fast,
                child: Semantics(
                  key: ValueKey(_card),
                  liveRegion: true,
                  child: Txt(
                    _lines[_card].tr(),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    maxScale: 1.4,
                    style: ZFont.display.copyWith(
                      fontSize: 21,
                      height: 26 / 21,
                      letterSpacing: -0.3,
                      color: ZColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.xs),
          Semantics(
            label: 'auth.page_of'.tr(
              namedArgs: {'page': '${_card + 1}', 'total': '${_lines.length}'},
            ),
            excludeSemantics: true,
            child: SizedBox(
              height: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _lines.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: ZMotion.fast,
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _card
                            ? ZColors.accent
                            : ZColors.borderStrong.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: ZSpace.xs),
        ],
      ),
    );
  }
}

/// One rounded card: the picture fills it.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(ZRadii.card),
      boxShadow: ZShadows.paper,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(ZRadii.card),
      child: LayoutBuilder(
        builder: (context, c) => SizedBox(
          width: c.maxWidth,
          height: c.maxHeight,
          child: switch (index) {
            0 => const _RecordCard(),
            1 => const _ProveCard(),
            _ => const _ReachCard(),
          },
        ),
      ),
    ),
  );
}

/// A dashboard tile on top of a card's picture: the see-through white tile of the "Treatments" dashboard, with
/// example numbers (components/dashboards/sample_dashboards.dart). [fill] is how far down the card it may
/// reach; a short phone gets a smaller drawing, never a clipped one.
class _OnPhoto extends StatelessWidget {
  const _OnPhoto({
    required this.photo,
    required this.top,
    required this.builder,
  });

  final String photo;

  /// The tile sits at the top of the card (else at the bottom).
  final bool top;

  /// Builds the tile for a card this tall.
  final Widget Function(double cardHeight) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(photo, fit: BoxFit.cover),
        Positioned(
          left: ZSpace.sm,
          right: ZSpace.sm,
          top: top ? ZSpace.sm : null,
          bottom: top ? null : ZSpace.sm,
          child: builder(c.maxHeight),
        ),
      ],
    ),
  );
}

/// Card 1, record: a photo of her at home with her phone, and the "Home" dashboard's line tile: the highest
/// pain number each day, the last 7 days against the 7 before.
class _RecordCard extends StatelessWidget {
  const _RecordCard();

  @override
  Widget build(BuildContext context) => _OnPhoto(
    photo: _recordPhoto,
    top: false,
    builder: (h) => WeekLinesTile(
      week: sampleWeek,
      frosted: true,
      chartHeight: (h * 0.22).clamp(56.0, 104.0),
    ),
  );
}

/// Card 2, prove: a phone in her hand showing a Charts page, and two of the "Highlights" tiles over the lower
/// half of its screen: a count for the 12 weeks before beside the last 12 weeks.
class _ProveCard extends StatelessWidget {
  const _ProveCard();

  @override
  Widget build(BuildContext context) => _OnPhoto(
    photo: _chartsPicture,
    top: false,
    builder: (h) {
      final height = (h * 0.3).clamp(86.0, 132.0);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: PairColumnsTile(
              title: 'dashboards.pain_days'.tr(),
              before: samplePainDays.before,
              now: samplePainDays.now,
              frosted: true,
              height: height,
            ),
          ),
          const SizedBox(width: ZSpace.xs),
          Expanded(
            child: PairColumnsTile(
              title: 'dashboards.high_days'.tr(),
              before: sampleHighDays.before,
              now: sampleHighDays.now,
              frosted: true,
              height: height,
            ),
          ),
        ],
      );
    },
  );
}

/// Card 3, reach: the report in her hands, and the "My record" ring: days with pain by the pain number
/// entered, with the total in the middle.
class _ReachCard extends StatelessWidget {
  const _ReachCard();

  @override
  Widget build(BuildContext context) => _OnPhoto(
    photo: _reportPhoto,
    top: true,
    builder: (h) => PainRingTile(
      bands: sampleBands,
      frosted: true,
      sideLegend: true,
      diameter: (h * 0.3).clamp(96.0, 136.0),
    ),
  );
}
