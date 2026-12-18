// The pain body map (23 Nov 2026, owner): ChatGPT's front + back figure, kept exactly as drawn, with its grouped
// regions made tappable. She taps a part of the body; that part turns the pain colour and its plain name is added
// to the note's zones ("Lower tummy", "Left hip"). Tap again to take it off. Port of
// rn_legacy/components/zeeba/capture/BodyMap.tsx.
// How it works: shared domain/records/body_map_data.dart (GENERATED, do not hand-edit) holds a small grid that
// says which region each point of the picture belongs to (`bodyRegionNameAt`, the RN `regionAt`), and one
// cut-out per region to colour it in. Nothing is drawn by hand. Sides are HER left and right.
// Later version (owner asked to be reminded): free painting, a dot or a filled area anywhere on the body.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../../../utils/platform/haptics.dart';

class BodyMap extends StatelessWidget {
  const BodyMap({super.key, required this.value, required this.onToggle});

  /// Zone names on the note (only the ones on the map are coloured).
  final List<String> value;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final on = value.toSet();
    final chosen = bodyMapNames.where(on.contains).toList();
    final label = 'capture.map_label'.tr(
      namedArgs: {
        'marked': chosen.isNotEmpty
            ? 'capture.map_marked'.tr(namedArgs: {'list': chosen.join(', ')})
            : 'capture.map_nothing'.tr(),
      },
    );
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth;
            final height = width / bodyAspect;
            final dpr = MediaQuery.devicePixelRatioOf(context);
            return Semantics(
              image: true,
              label: label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  if (width <= 0) return;
                  final name = bodyRegionNameAt(
                    d.localPosition.dx / width,
                    d.localPosition.dy / height,
                  );
                  if (name == null) return;
                  Haptics.selection();
                  onToggle(name);
                },
                child: RepaintBoundary(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            bodyImage,
                            fit: BoxFit.contain,
                            cacheWidth: (width * dpr).round(),
                            gaplessPlayback: true,
                            // In a browser the picture is fetched when first shown, and on a slow connection
                            // that left an empty space for ten seconds (seen in the web preview, 18 Dec
                            // 2026). Say what is happening. On a phone the picture is in the app.
                            frameBuilder: (context, child, frame, sync) =>
                                frame != null || sync
                                ? child
                                : Center(
                                    child: Text(
                                      'capture.map_loading'.tr(),
                                      textAlign: TextAlign.center,
                                      style: ZFont.regular.copyWith(
                                        fontSize: 15,
                                        height: 20 / 15,
                                        color: ZColors.ink2,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        for (final r in bodyRegions)
                          if (on.contains(r.name))
                            Positioned(
                              key: ValueKey(r.id),
                              left: r.x * width,
                              top: r.y * height,
                              width: r.w * width,
                              height: r.h * height,
                              child: Image.asset(
                                r.source,
                                fit: BoxFit.fill,
                                cacheWidth: (r.w * width * dpr).ceil().clamp(
                                  1,
                                  4096,
                                ),
                                gaplessPlayback: true,
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
