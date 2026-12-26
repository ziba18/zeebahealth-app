// "Your path": what the first conversation set up. It opens once at the end of the conversation ([reveal]) and
// after that from Today and Profile.
//   when her period might come · what to look out for · her patterns · what she tracks · what she said, to change.
// It names the problems SHE named and nothing else: no condition, no score (owner, 22 Dec 2026: "it will be
// diagnosis, what we don't want to do").
// Look: the log pages' cards (Juno's). The page is made of the app's own parts; nothing new is drawn for it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/kit/kit.dart';
import '../../components/log/log_parts.dart';
import '../../components/path/look_out_card.dart';
import '../../components/path/next_period_card.dart';
import '../../components/path/path_patterns_card.dart';
import '../../components/path/path_words.dart';
import '../../components/timeline/timeline_nav.dart';

const _icons = <PathQ, IconName>{
  PathQ.periods: 'droplet',
  PathQ.cycle: 'calendar',
  PathQ.main: 'heart',
  PathQ.also: 'heart-pulse',
  PathQ.days: 'clock',
  PathQ.drinks: 'activity',
};

class PathScreen extends StatelessWidget {
  const PathScreen({super.key, this.reveal = false});

  /// The end of the first conversation: Wren hands it over, and the button goes on to Today.
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    final b = context.watch<PathBloc>();
    final plan = b.plan;
    final name = context.select((UserBloc u) => u.profile?.displayName);
    final first = isHumanName(name)
        ? name!.trim().split(RegExp(r'\s+')).first
        : '';
    final from = reveal ? '' : fromLabelOf(context);
    final change = Align(
      alignment: AlignmentDirectional.centerStart,
      child: OnGrey(
        child: GreyPill(
          key: const ValueKey('path-change'),
          label: 'path.change'.tr(),
          plus: false,
          large: true,
          onPressed: () => context.pushNamed(RouteNames.pathChange),
        ),
      ),
    );
    return WebPageTitle(
      title: 'path.title'.tr(),
      child: ScreenLarge(
        title: reveal && first.isNotEmpty
            ? 'path.reveal_named'.tr(namedArgs: {'name': first})
            : 'path.title'.tr(),
        subtitle: reveal ? null : pathTitle(plan),
        back: reveal
            ? null
            : ScreenBack(from, onPressed: () => goBack(context, from)),
        footer: reveal
            ? BigPill(
                key: const ValueKey('path-go'),
                label: 'path.go'.tr(),
                onPressed: () => context.pushNamed(RouteNames.today),
              )
            : null,
        children: [
          if (reveal) ...[
            Row(
              children: [
                wrenHero(
                  size: 72,
                  wren: const Wren(
                    mood: WrenMood.proud,
                    size: 72,
                    decorative: true,
                  ),
                ),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Txt(
                    plan.focuses.isEmpty
                        ? 'path.reveal_plain'.tr()
                        : 'path.reveal'.tr(
                            namedArgs: {
                              'what': listWords([
                                for (final f in plan.focuses.take(3))
                                  focusWord(f),
                              ]),
                            },
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZSpace.md),
          ],
          if (b.showsNextPeriod)
            NextPeriodCard(
              next: b.next,
              before: plan.beforePeriod,
              from: 'Your path',
              actions: !reveal,
            ),
          LookOutCard(
            signs: plan.lookOuts,
            before: plan.beforePeriod,
            next: b.next,
          ),
          // Straight after the conversation she has logged nothing yet: there is no pattern to show.
          if (!reveal) PathPatternsCard(patterns: b.patterns),
          _Tracks(
            b.tracks,
            onOpen: () => openTracking(context, from: 'Your path'),
          ),
          if (!reveal)
            LogCard(
              picture: ClayIconName.pencil,
              name: 'path.said'.tr(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LogRows(
                    children: [
                      for (final q in PathQ.values)
                        if (_icons[q] != null && b.answers[q] != null)
                          LogAskRow(
                            icon: _icons[q]!,
                            label: 'path.said_${q.name}'.tr(),
                            value: answerWords(q, b.answers[q]!),
                            onPressed: () => context.pushNamed(
                              RouteNames.pathChange,
                              // Opens on this question, with the answers before it kept.
                              queryParameters: {'q': q.name},
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: ZSpace.sm),
                  change,
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
            child: Txt(
              (b.showsNextPeriod ? 'path.footer_periods' : 'path.footer').tr(),
              variant: TxtVariant.caption,
            ),
          ),
        ],
      ),
    );
  }
}

/// What she tracks, by name; the board is a page of its own.
class _Tracks extends StatelessWidget {
  const _Tracks(this.tracks, {required this.onOpen});
  final List<String> tracks;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.xxs),
    child: TileRow(
      key: const ValueKey('path-tracking'),
      picture: ClayIconName.heart,
      name: 'path.tracking_title'.tr(),
      caption: tracks.isEmpty
          ? 'path.tracking_none'.tr()
          : 'path.each_day'.tr(namedArgs: {'what': trackNames(tracks)}),
      onPressed: onOpen,
    ),
  );
}
