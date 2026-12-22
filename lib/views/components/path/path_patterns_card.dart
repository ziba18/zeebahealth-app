// "Your patterns" (owner, 22 Dec 2026: "the patterns I want to see"): her own days counted in two groups, one bar
// under the other on the same scale, with the count in words at its end. Nothing here says one thing causes
// another, and there is no percentage: she can check every number against her own list.
// Look: the log pages' grey card; the bars are the ones of the approved dashboards (dashboards/dash_tiles.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import '../log/log_parts.dart';
import 'path_words.dart';

String _subject(String id) =>
    ownTrackerName(id) ?? 'path.p_$id'.tr();

/// The block at the top of Charts: nothing at all until there is a pattern to show.
class PathPatternsBlock extends StatelessWidget {
  const PathPatternsBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final patterns = context.select((PathBloc b) => b.patterns);
    if (!patterns.any((p) => p.ready)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.lg),
      child: PathPatternsCard(patterns: patterns),
    );
  }
}

class PathPatternsCard extends StatelessWidget {
  const PathPatternsCard({super.key, required this.patterns});
  final List<PathPattern> patterns;

  @override
  Widget build(BuildContext context) {
    if (patterns.isEmpty) return const SizedBox.shrink();
    final ready = patterns.where((p) => p.ready).toList();
    return LogCard(
      key: const ValueKey('path-patterns'),
      picture: ClayIconName.prove,
      name: 'path.patterns'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p) in ready.indexed) ...[
            if (i > 0) const SizedBox(height: ZSpace.xs),
            _Pattern(p),
          ],
          if (ready.isNotEmpty) const SizedBox(height: ZSpace.sm),
          Txt(
            (ready.isEmpty
                    ? 'path.patterns_wait'
                    : ready.length < patterns.length
                    ? 'path.patterns_some'
                    : 'path.patterns_note')
                .tr(),
            variant: ready.isEmpty ? TxtVariant.secondary : TxtVariant.caption,
          ),
        ],
      ),
    );
  }
}

class _Pattern extends StatelessWidget {
  const _Pattern(this.p);
  final PathPattern p;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt(
            'path.k_${p.kind.name}'.tr(
              namedArgs: {'what': _subject(p.subject)},
            ),
            style: ZFont.semibold.copyWith(
              fontSize: 16,
              height: 21 / 16,
              color: ZColors.ink,
            ),
          ),
          const SizedBox(height: ZSpace.sm),
          _bar(
            'path.k_${p.kind.name}_in'.tr(),
            p.inHigh,
            p.inDays,
            p.inShare,
            ZColors.data,
          ),
          const SizedBox(height: ZSpace.sm),
          _bar(
            'path.k_${p.kind.name}_other'.tr(),
            p.otherHigh,
            p.otherDays,
            p.otherShare,
            ZColors.ink3,
          ),
        ],
      ),
    ),
  );

  Widget _bar(String label, int high, int days, double share, Color color) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Txt(label, variant: TxtVariant.secondary)),
              const SizedBox(width: ZSpace.xs),
              Txt(
                'path.n_of_days'.tr(
                  namedArgs: {'n': '$high', 'days': '$days'},
                ),
                style: ZFont.semibold.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  color: ZColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Container(
              height: 10,
              color: ZColors.sunken,
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: share.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ],
      );
}
