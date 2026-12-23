// Her path on Today (22 Dec 2026): over the log, when her next period might come and what to watch for before it;
// under the log, what to look out for and the way to everything she tracks. Without periods the first place holds
// a row that opens her path. Nothing is drawn for someone who has not had the first conversation (an account from
// before it), except the row that starts it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../blocs/path_bloc.dart';
import '../../../blocs/period_tool_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'look_out_card.dart';
import 'next_period_card.dart';
import 'path_words.dart';

class PathNow extends StatelessWidget {
  const PathNow({super.key});

  @override
  Widget build(BuildContext context) {
    final b = context.watch<PathBloc>();
    // With the period tracker on, the card is here whether or not she has had the conversation: it is where
    // periods are logged and where the tracker opens.
    final periods =
        context.watch<PeriodToolBloc>().isOn && (!b.has || b.showsNextPeriod);
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!b.has)
            TileRow(
              lined: true,
              key: const ValueKey('path-start'),
              picture: ClayIconName.sparkle,
              name: 'path.start'.tr(),
              caption: 'path.start_d'.tr(),
              onPressed: () => context.pushNamed(RouteNames.pathChange),
            ),
          if (periods)
            NextPeriodCard(
              next: b.next,
              before: b.plan.beforePeriod,
              onMore: () => openPath(context),
            )
          else if (b.has)
            TileRow(
              lined: true,
              key: const ValueKey('path-open'),
              picture: ClayIconName.sparkle,
              name: 'path.title'.tr(),
              caption: pathTitle(b.plan),
              onPressed: () => openPath(context),
            ),
        ],
      ),
    );
  }
}

class PathToday extends StatelessWidget {
  const PathToday({super.key});

  @override
  Widget build(BuildContext context) {
    final b = context.watch<PathBloc>();
    if (!b.has) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LookOutCard(
            signs: b.plan.lookOuts,
            limit: 2,
            onMore: () => openPath(context),
          ),
          TileRow(
            lined: true,
            key: const ValueKey('open-tracking'),
            picture: ClayIconName.heart,
            name: 'path.tracking_title'.tr(),
            caption: b.tracks.isEmpty
                ? 'path.tracking_none'.tr()
                : trackNames(b.tracks),
            captionLines: 1,
            onPressed: () => openTracking(context),
          ),
        ],
      ),
    );
  }
}
