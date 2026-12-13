// Welcome: three picture cards she can swipe, one line under each, two buttons.
// Laid out the way MyFitnessPal opens (owner's recording, 13 Dec 2026): "Welcome to" and the name at the
// top, a card that shows the app at work with the next card peeking in at the edge, a bold line that carries
// one sentence across the three cards, dots, then the main button and the sign-in link.
// The cards move on by themselves every few seconds until she touches them; with Reduce Motion they stay put.
// The three cards are the app's three jobs: record, prove, reach. The numbers on them are examples.
import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/analytics.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/onboarding/backdrop.dart';
import '../../components/onboarding/scaffold.dart';

const _lines = [
  'auth.welcome_card_record',
  'auth.welcome_card_prove',
  'auth.welcome_card_reach',
];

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
      for (final picture in const [_chartsPicture, _reportPhoto]) {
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
          label: 'auth.get_started'.tr(),
          onPressed: () => context.pushNamed(RouteNames.register),
        ),
        const SizedBox(height: ZSpace.xxs),
        FlowButton(
          label: 'auth.have_account'.tr(),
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
            style: ZFont.bold.copyWith(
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
                    style: ZFont.bold.copyWith(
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
            0 => _RecordCard(height: c.maxHeight),
            1 => const _ProveCard(),
            _ => const _ReachCard(),
          },
        ),
      ),
    ),
  );
}

/// The small panel that sits on top of a card's picture.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZColors.surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(ZRadii.row),
      boxShadow: ZShadows.paper,
    ),
    child: Padding(padding: const EdgeInsets.all(ZSpace.sm), child: child),
  );
}

TextStyle get _panelTitle =>
    ZFont.bold.copyWith(fontSize: 15, height: 20 / 15, color: ZColors.ink);

TextStyle get _panelSmall =>
    ZFont.medium.copyWith(fontSize: 11, height: 14 / 11, color: ZColors.ink2);

/// Card 1, record: Wren, with a week of pain numbers as bars.
class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.height});

  final double height;

  // An example week, Monday to Sunday.
  static const _week = [4, 6, 3, 7, 8, 5, 6];

  @override
  Widget build(BuildContext context) {
    final wren = (height * 0.46).clamp(72.0, 220.0);
    final days = 'auth.welcome_week_letters'.tr().split(' ');
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZColors.accentTint, ZColors.clayTint],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: height * 0.06,
            left: 0,
            right: 0,
            child: Center(
              child: Wren(mood: WrenMood.wave, size: wren, decorative: true),
            ),
          ),
          Positioned(
            left: ZSpace.md,
            bottom: ZSpace.md,
            child: _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Txt(
                        'auth.welcome_pain'.tr(),
                        maxScale: 1.2,
                        style: _panelTitle,
                      ),
                      const SizedBox(width: ZSpace.xs),
                      Txt(
                        'auth.welcome_last_7_days'.tr(),
                        maxScale: 1.2,
                        style: _panelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: ZSpace.xs),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < _week.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 6.0 + _week[i] * 5,
                              decoration: BoxDecoration(
                                color: painColor(_week[i]),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Txt(
                              i < days.length ? days[i] : '',
                              maxScale: 1.2,
                              style: _panelSmall,
                            ),
                          ],
                        ),
                      ],
                    ],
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

/// Card 2, prove: the app's own Charts page inside a phone.
class _ProveCard extends StatelessWidget {
  const _ProveCard();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: ZGradients.accent),
    child: Padding(
      padding: const EdgeInsets.only(
        left: ZSpace.xl,
        right: ZSpace.xl,
        top: ZSpace.xl,
      ),
      // The phone runs off the bottom of the card, so only its top shows.
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF16090D),
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 7, right: 7, top: 7),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(27)),
            child: Image.asset(
              _chartsPicture,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Card 3, reach: the report in her hands, with what it counts.
class _ReachCard extends StatelessWidget {
  const _ReachCard();

  static const _counts = [
    ('10', 'auth.welcome_count_pain'),
    ('3', 'auth.welcome_count_work'),
    ('2', 'auth.welcome_count_appointments'),
  ];

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(_reportPhoto, fit: BoxFit.cover),
      Positioned(
        left: ZSpace.md,
        top: ZSpace.md,
        child: _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _counts.length; i++) ...[
                if (i > 0) const SizedBox(height: ZSpace.xs),
                Txt(
                  _counts[i].$1,
                  maxScale: 1.2,
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 24,
                    height: 26 / 24,
                    color: ZColors.accent,
                  ),
                ),
                Txt(_counts[i].$2.tr(), maxScale: 1.2, style: _panelSmall),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}
