// "What to look out for" (owner, 22 Dec 2026: "very important"): first what SHE said comes before a period and from
// which day, then signs from the NHS that mean "see someone", with a link to the page each came from.
//
// The NHS signs are chosen by the problems she named, NOT by what her record holds: the same list for everyone
// with the same path, and the card says so. Nothing here reads her entries and says "this is you" (that would be
// a medical device). A sign that needs help the same day is first and says so.
// Look: a serif heading and lined rows, no card (Lovable's C3, kit/marble.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'path_words.dart';

String _capital(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class LookOutCard extends StatelessWidget {
  const LookOutCard({
    super.key,
    required this.signs,
    this.before = const [],
    this.next,
    this.limit,
    this.onMore,
  });
  final List<LookOut> signs;

  /// What she said comes before a period, for her own row.
  final List<PathFocus> before;
  final NextPeriod? next;

  /// Shows the first few and a row to the rest ([onMore]).
  final int? limit;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final shown = limit == null ? signs : signs.take(limit!).toList();
    final from = next?.weekBeforeFrom;
    if (shown.isEmpty && before.isEmpty) return const SizedBox.shrink();
    Widget lined(Widget row) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ZColors.hairline)),
      ),
      child: Padding(padding: const EdgeInsets.only(top: 1), child: row),
    );
    return Padding(
      key: const ValueKey('look-out'),
      padding: const EdgeInsets.only(top: ZSpace.md, bottom: ZSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt('path.look'.tr(), variant: TxtVariant.title, header: true),
          const SizedBox(height: ZSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (before.isNotEmpty)
                _Sign(
                  icon: 'calendar',
                  title: 'path.look_own'.tr(
                    namedArgs: {
                      'what': _capital(
                        listWords(before.map(focusWord).toList()),
                      ),
                    },
                  ),
                  detail:
                      from == null || next!.later || next!.daysToEarliest <= 0
                      ? 'path.look_own_d'.tr()
                      : 'path.look_own_from'.tr(
                          namedArgs: {
                            'day': formatShortDate(from, YearMode.never),
                          },
                        ),
                ),
              for (final s in shown)
                _Sign(
                  icon: s.urgent ? 'triangle-alert' : 'eye',
                  tag: s.urgent ? 'path.same_day'.tr() : null,
                  title: 'path.look_${s.name}'.tr(),
                  detail: 'path.look_${s.name}_d'.tr(),
                  url: s.url,
                ),
              if (onMore != null)
                LineRow(
                  label: 'path.look_all'.tr(),
                  value: '${signs.length}',
                  onPressed: onMore!,
                ),
            ].map((w) => w is LineRow ? w : lined(w)).toList(),
          ),
          if (shown.isNotEmpty) ...[
            const SizedBox(height: ZSpace.sm),
            Txt('path.look_source'.tr(), variant: TxtVariant.caption),
          ],
        ],
      ),
    );
  }
}

class _Sign extends StatelessWidget {
  const _Sign({
    required this.icon,
    required this.title,
    required this.detail,
    this.tag,
    this.url,
  });
  final IconName icon;
  final String title;
  final String detail;
  final String? tag;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: ZIcon(
              icon,
              size: 22,
              color: tag == null ? ZColors.ink : ZColors.error,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tag != null)
                  Txt(
                    tag!,
                    style: ZFont.semibold.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      color: ZColors.error,
                    ),
                  ),
                Txt(
                  title,
                  style: ZFont.semibold.copyWith(
                    fontSize: 16,
                    height: 21 / 16,
                    color: ZColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Txt(
                  detail,
                  style: ZFont.regular.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    color: ZColors.ink2,
                  ),
                ),
              ],
            ),
          ),
          if (url != null)
            Padding(
              padding: const EdgeInsets.only(left: ZSpace.xs, top: 3),
              child: ZIcon('external-link', size: 17, color: ZColors.ink3),
            ),
        ],
      ),
    );
    if (url == null) return MergeSemantics(child: body);
    return PressSpring(
      scale: false,
      semanticsLabel: [?tag, title, detail].join('. '),
      semanticsHint: 'path.opens_nhs'.tr(),
      onPressed: () => launchUrl(
        Uri.parse(url!),
        mode: LaunchMode.externalApplication,
      ).catchError((_) => false),
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : ZColors.surface,
        child: child,
      ),
      child: body,
    );
  }
}
