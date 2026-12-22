// The daily questions about the things she tracks, on the log page "How was your day?": a name and four answers
// for each. The control is the one of the Bleeding card (Juno's "Front | Back" control, measured in the app: see
// log/log_sheet.dart); a second tap on the chosen answer takes it off.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'path_words.dart';

class TrackQuestions extends StatelessWidget {
  const TrackQuestions({
    super.key,
    required this.tracks,
    required this.levels,
    required this.onChanged,
  });
  final List<String> tracks;
  final Map<String, int> levels;
  final void Function(String id, int? level) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, id) in tracks.indexed) ...[
        if (i > 0) const SizedBox(height: ZSpace.sm),
        Txt(
          trackName(id),
          maxScale: 1.4,
          style: ZFont.medium.copyWith(
            fontSize: 16,
            height: 22 / 16,
            color: ZColors.ink,
          ),
        ),
        SegmentedControl<int>(
          key: ValueKey('track-$id'),
          tall: true,
          // The card under it is grey: the track is a step darker, as the Bleeding card's is.
          trackColor: ZColors.hairline,
          semanticsLabel: trackName(id),
          options: [
            for (var n = 0; n < 4; n++) SegmentOption(n, trackLevel(id, n)),
          ],
          value: levels[id] ?? -1,
          onChanged: (n) => onChanged(id, n),
          onCleared: () => onChanged(id, null),
        ),
      ],
      const SizedBox(height: ZSpace.xs),
      Txt('path.phone_only'.tr(), variant: TxtVariant.caption),
    ],
  );
}
