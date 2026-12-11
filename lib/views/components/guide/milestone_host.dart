// A milestone of the record, celebrated once (rules and wording: shared domain/milestones.dart; state and the
// record watcher: blocs/milestones_bloc.dart). Port of rn_legacy/components/zeeba/guide/MilestoneCelebration.tsx.
// Wren is proud, confetti bursts once, the number counts up, one plain sentence says what the record now holds,
// and "Carry on" closes it.
// It never appears over the capture sheet, the tour or the Doctor tab (which has no mascot, ever): it waits.
// Symptom numbers are never celebrated: an 8-or-worse entry holds the celebration back (see `evaluate`).
//
// Lives in MainShell's overlay Stack (RN: a full-window Modal). Draws nothing, and so takes no taps, while there
// is nothing to celebrate.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/milestones_bloc.dart';
import '../../../blocs/tour_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../../../utils/platform/milestone_card.dart';
import '../kit/kit.dart';
import 'milestone_pictures.dart';

/// After a save: let the chip land and the toast be read before anything else takes the screen.
const _afterSave = Duration(milliseconds: 1300);
const _scrim = Color(0x99080A16); // rgba(8,10,22,0.6)

class MilestoneHost extends StatefulWidget {
  const MilestoneHost({super.key});

  @override
  State<MilestoneHost> createState() => _MilestoneHostState();
}

class _MilestoneHostState extends State<MilestoneHost>
    with SingleTickerProviderStateMixin {
  late final MilestonesBloc _bloc = context.read<MilestonesBloc>();
  late final AnimationController _fade = AnimationController(vsync: this);
  GoRouter? _router;
  bool _onDoctor = false;

  MilestoneId? _showing;
  int _fire = 0;
  Timer? _wait;
  Timer? _burst;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (router != _router) {
      _router?.routerDelegate.removeListener(_onRoute);
      _router = router;
      _router?.routerDelegate.addListener(_onRoute);
      _onRoute();
    }
  }

  // RN useSegments()[1] === 'doctor'.
  void _onRoute() {
    String path;
    try {
      path = _router?.routerDelegate.currentConfiguration.uri.path ?? '';
    } catch (_) {
      path = '';
    }
    final onDoctor =
        path == Routes.doctor || path.startsWith('${Routes.doctor}/');
    if (onDoctor == _onDoctor) return;
    _onDoctor = onDoctor;
    // Called from the router's notifier (never during our build): schedule a rebuild after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  /// Starts (or cancels) the wait before a queued celebration takes the screen.
  void _schedule(MilestoneId? next, bool blocked) {
    if (_showing != null || next == null || blocked) {
      _wait?.cancel();
      _wait = null;
      return;
    }
    if (_wait != null) return;
    _wait = Timer(_afterSave, () {
      _wait = null;
      if (!mounted || _showing != null) return;
      final id = _bloc.next;
      if (id == null) return;
      _show(id);
    });
  }

  void _show(MilestoneId id) {
    setState(() => _showing = id);
    _bloc.setShowing(true);
    final reduce = MediaQuery.disableAnimationsOf(context);
    _fade.duration = Duration(milliseconds: reduce ? 0 : 220);
    _fade.value = 0;
    unawaited(_fade.animateTo(1, curve: Curves.easeOutCubic));
    _burst?.cancel();
    _burst = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      Haptics.light();
      setState(() => _fire++);
    });
  }

  void _close({bool openReport = false}) {
    final id = _showing;
    if (id == null) return;
    _burst?.cancel();
    setState(() => _showing = null);
    _bloc.setShowing(false);
    unawaited(_bloc.markSeen(id));
    if (openReport) _router?.pushNamed(RouteNames.doctor);
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRoute);
    _wait?.cancel();
    _burst?.cancel();
    _fade.dispose();
    if (_showing != null) {
      final bloc = _bloc;
      // Not while the tree is being torn down: listeners may rebuild.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => bloc.setShowing(false),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final next = context.select((MilestonesBloc b) => b.next);
    final captureOpen = context.select((CaptureBloc b) => b.open);
    final touring = context.select((TourBloc b) => b.touring);
    _schedule(next, captureOpen || touring || _onDoctor);

    final showing = _showing;
    if (showing == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close();
        },
        child: FadeTransition(
          opacity: _fade,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: _scrim)),
              Positioned.fill(
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(ZSpace.lg),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Pop(
                          from: 0.9,
                          child: _Card(id: showing, onClose: _close),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: Confetti(fire: _fire, count: 44, originY: 0.34),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatefulWidget {
  const _Card({required this.id, required this.onClose});
  final MilestoneId id;
  final void Function({bool openReport}) onClose;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool _sharing = false;

  MilestoneId get id => widget.id;
  void Function({bool openReport}) get onClose => widget.onClose;

  /// A picture of the number of days and the brand: nothing she recorded. The celebration stays open, so she
  /// comes back to it from the share sheet.
  Future<void> _share(int days, MilestoneCardStyle style) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    await shareMilestonePicture(context, days, style);
    if (mounted) setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final days = context.select((MilestonesBloc b) => b.days);
    final copy = milestoneCopy(id, days);
    // The newest design her record has unlocked; this milestone may be the one that unlocked it.
    final style = newestCardStyle(days);
    final canShare =
        copy.share && style != null && locator<MilestoneSharer>().available;
    final justUnlocked =
        canShare && milestoneCardLevels.any((l) => l.days == copy.count);
    return Semantics(
      liveRegion: true,
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(ZSpace.lg),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: ZColors.cardBorder),
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 4),
              blurRadius: 12,
              color: Color(0x1F000000),
            ),
            BoxShadow(
              offset: Offset(0, 24),
              blurRadius: 60,
              color: Color(0x4D000000),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wren(
                mood: WrenMood.proud,
                size: canShare ? 96 : 148,
                decorative: true,
              ),
              if (copy.count != null) ...[
                const SizedBox(height: ZSpace.sm),
                Semantics(
                  header: true,
                  label: 'guide.count_a11y'.tr(
                    namedArgs: {
                      'n': '${copy.count}',
                      'label': copy.countLabel ?? '',
                    },
                  ),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      CountUp(
                        value: copy.count!,
                        duration: const Duration(milliseconds: 900),
                        variant: TxtVariant.numeral,
                        style: ZFont.roundedBold.copyWith(
                          fontSize: 80,
                          height: 84 / 80,
                          color: ZColors.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Txt(
                        copy.countLabel ?? '',
                        variant: TxtVariant.headline,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
              if (copy.title != null) ...[
                const SizedBox(height: ZSpace.sm),
                Txt(
                  copy.title!,
                  variant: TxtVariant.title,
                  header: copy.count == null,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: ZSpace.sm),
              Txt(copy.line, color: ZColors.ink2, textAlign: TextAlign.center),
              if (canShare) ...[
                const SizedBox(height: ZSpace.md),
                SizedBox(
                  width: 132,
                  child: MilestonePicture(days: days, style: style),
                ),
                const SizedBox(height: ZSpace.xs),
                Txt(
                  (justUnlocked ? 'guide.picture_new' : 'guide.picture_yours')
                      .tr(),
                  variant: TxtVariant.secondary,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: ZSpace.sm + ZSpace.sm),
              if (copy.openReport) ...[
                SizedBox(
                  width: double.infinity,
                  child: Button(
                    label: 'guide.see_report'.tr(),
                    icon: 'file-text',
                    onPressed: () => onClose(openReport: true),
                  ),
                ),
                const SizedBox(height: ZSpace.xs),
                SizedBox(
                  width: double.infinity,
                  child: Button(
                    label: 'guide.carry_on'.tr(),
                    variant: ButtonVariant.secondary,
                    onPressed: () => onClose(),
                  ),
                ),
              ] else ...[
                if (canShare) ...[
                  SizedBox(
                    width: double.infinity,
                    child: Button(
                      label: 'guide.share'.tr(),
                      icon: 'share-2',
                      loading: _sharing,
                      semanticsHint: 'guide.share_hint'.tr(),
                      onPressed: () => _share(days, style),
                    ),
                  ),
                  const SizedBox(height: ZSpace.xs),
                ],
                SizedBox(
                  width: double.infinity,
                  child: Button(
                    label: 'guide.carry_on'.tr(),
                    variant: canShare
                        ? ButtonVariant.secondary
                        : ButtonVariant.primary,
                    onPressed: () => onClose(),
                  ),
                ),
                if (canShare) ...[
                  const SizedBox(height: ZSpace.xs),
                  Txt(
                    'guide.share_note'.tr(),
                    variant: TxtVariant.caption,
                    color: ZColors.ink2,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
