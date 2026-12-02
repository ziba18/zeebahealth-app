// The words for a milestone picture, and the small in-app copy of one (utils/platform/milestone_card.dart draws
// the picture itself). Shared by the celebration and Profile → Pictures to share.
import 'dart:async';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/milestone_card.dart';
import '../kit/kit.dart';

/// The card's words for a record of [days] days. Only the count and the brand: nothing she recorded.
MilestoneCardText milestoneCardWords(int days) => MilestoneCardText(
  brand: 'auth.welcome_wordmark'.tr(),
  days: days,
  label: (days == 1 ? 'guide.share_label_one' : 'guide.share_label').tr(),
  tagline: 'auth.welcome_headline'.tr(),
  stampTop: 'guide.stamp_top'.tr(),
  stampLabel: (days == 1 ? 'guide.stamp_label_one' : 'guide.stamp_label').tr(),
);

/// Opens the share sheet with the picture; says so quietly if that fails. [context] anchors the iPad popover.
Future<void> shareMilestonePicture(
  BuildContext context,
  int days,
  MilestoneCardStyle style,
) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  try {
    await locator<MilestoneSharer>().share(
      milestoneCardWords(days),
      style: style,
      message: 'guide.share_message'.tr(namedArgs: {'n': '$days'}),
      sharePositionOrigin: origin,
    );
  } catch (_) {
    showToast('guide.share_failed'.tr(), notice: true);
  }
}

/// A small copy of one picture (4:5), made once per design and day count. A soft grey tile until it is ready,
/// and for good if it cannot be made.
class MilestonePicture extends StatefulWidget {
  const MilestonePicture({
    super.key,
    required this.days,
    required this.style,
    this.radius = 16,
  });
  final int days;
  final MilestoneCardStyle style;
  final double radius;

  @override
  State<MilestonePicture> createState() => _MilestonePictureState();
}

class _MilestonePictureState extends State<MilestonePicture> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(MilestonePicture old) {
    super.didUpdateWidget(old);
    if (old.days != widget.days || old.style != widget.style) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final days = widget.days, style = widget.style;
    final bytes = await locator<MilestoneSharer>().preview(
      milestoneCardWords(days),
      style,
    );
    if (!mounted || days != widget.days || style != widget.style) return;
    setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: DecoratedBox(
        // The edge is drawn over the picture, so a white design still has a visible border on a white page.
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: ZColors.cardBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: bytes == null
              ? const ColoredBox(color: ZColors.sunken)
              : Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
        ),
      ),
    );
  }
}
