// "Your patterns" (owner, 22 Dec 2026: "the patterns I want to see"): her own days counted in two groups, one bar
// under the other on the same scale, with the count in words at its end. Nothing here says one thing causes
// another, and there is no percentage: she can check every number against her own list.
// Look: Lovable's C3 page in C5's colours (kit/marble.dart): the marble heading, then rows with thin bars.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

String _subject(String id) => ownTrackerName(id) ?? 'path.p_$id'.tr();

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
    return Padding(
      key: const ValueKey('path-patterns'),
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ZColors.sunken,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Marble(
              opacity: 0.45,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 23,
                  vertical: 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow('path.patterns'.tr()),
                    const SizedBox(height: 12),
                    Txt(
                      'path.patterns_head'.tr(),
                      header: true,
                      maxScale: 1.4,
                      style: ZFont.display.copyWith(
                        fontSize: 36,
                        height: 1.1,
                        letterSpacing: -0.6,
                        color: ZColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Txt('path.patterns_from'.tr(), variant: TxtVariant.caption),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpace.xs),
          for (final p in ready) _Pattern(p),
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
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ZColors.hairline)),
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
            ZColors.hero,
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
      CountBar(
        label: label,
        count: 'path.n_of_days'.tr(namedArgs: {'n': '$high', 'days': '$days'}),
        share: share,
        color: color,
      );
}

/// One group of days: its name, its count in words, and a thin bar.
class CountBar extends StatelessWidget {
  const CountBar({
    super.key,
    required this.label,
    required this.count,
    required this.share,
    required this.color,
  });
  final String label;
  final String count;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Txt(label, variant: TxtVariant.secondary)),
              const SizedBox(width: ZSpace.xs),
              Txt(
                count,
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
              height: 6,
              color: ZColors.chartTrack,
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: share.clamp(0.0, 1.0),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    // The gold tip of Lovable's C5 bars, on her main group.
                    border: color == ZColors.hero && share > 0
                        ? Border(
                            right: BorderSide(color: ZColors.thread, width: 4),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}
