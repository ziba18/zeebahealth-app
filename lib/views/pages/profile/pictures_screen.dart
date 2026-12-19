// Profile → Pictures to share. Every design, in the order the record unlocks them (3, 5, 7, 14, 28, 60, 90 days).
// One she has unlocked shows her own count and shares on a tap; one she has not shows the number that unlocks
// it, dimmed. Nothing here is stored or sent: what is unlocked is worked out from the count of days, and a
// picture holds the count and the brand only (utils/platform/milestone_card.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/milestones_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/milestone_card.dart';
import '../../components/guide/milestone_pictures.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';

class PicturesScreen extends StatelessWidget {
  const PicturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final days = context.select((MilestonesBloc b) => b.days);
    final canShare = locator<MilestoneSharer>().available;
    return ScreenLarge(
      grouped: true,
      title: 'guide.pictures_title'.tr(),
      back: ScreenBack('profile.title'.tr()),
      children: [
        // A sentence, so it has the page's whole width (under the title it would be a narrow column).
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.lg),
          child: Txt(
            'guide.pictures_intro'.tr(),
            variant: TxtVariant.body,
            color: ZColors.ink2,
          ),
        ),
        Wrap(
          runSpacing: ZSpace.lg,
          children: [
            for (final level in milestoneCardLevels)
              FractionallySizedBox(
                // Two across, with the gap between them.
                widthFactor: 0.5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpace.xxs),
                  child: _Tile(
                    style: level.style,
                    unlockAt: level.days,
                    days: days,
                    canShare: canShare,
                  ),
                ),
              ),
          ],
        ),
        GroupFooter('guide.share_note'.tr(), top: ZSpace.xl),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.style,
    required this.unlockAt,
    required this.days,
    required this.canShare,
  });
  final MilestoneCardStyle style;
  final int unlockAt;
  final int days;
  final bool canShare;

  @override
  Widget build(BuildContext context) {
    final unlocked = days >= unlockAt;
    final caption = unlocked
        ? (canShare ? 'guide.picture_share' : 'guide.picture_unlocked').tr()
        : 'guide.picture_locked'.tr(namedArgs: {'n': '$unlockAt'});
    final picture = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Opacity(
              // A pale picture fades towards the page: on a dark page it needs a little more to stay readable.
              opacity: unlocked ? 1 : (ZTheme.dark ? 0.5 : 0.35),
              // A locked design shows the number that unlocks it, never hers.
              child: MilestonePicture(
                days: unlocked ? days : unlockAt,
                style: style,
              ),
            ),
            if (!unlocked)
              Positioned(
                top: ZSpace.sm,
                right: ZSpace.sm,
                child: ZIcon('lock', size: 22, color: ZColors.ink),
              ),
          ],
        ),
        const SizedBox(height: ZSpace.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (unlocked && canShare) ...[
              ZIcon('share-2', size: 18, color: ZColors.ink),
              const SizedBox(width: ZSpace.xxs),
            ],
            Flexible(
              child: Txt(
                caption,
                variant: TxtVariant.secondary,
                color: unlocked ? ZColors.ink : ZColors.ink2,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
    final label = 'guide.picture_a11y'.tr(
      namedArgs: {'name': 'guide.style_${style.name}'.tr(), 'state': caption},
    );
    if (!unlocked || !canShare) {
      return Semantics(label: label, excludeSemantics: true, child: picture);
    }
    return Builder(
      builder: (context) => PressSpring(
        semanticsLabel: label,
        onPressed: () => shareMilestonePicture(context, days, style),
        child: picture,
      ),
    );
  }
}
