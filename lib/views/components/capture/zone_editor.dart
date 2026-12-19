// "Where" editor. Shared by the capture follow-up, the noted card and Timeline's entry detail. Port of
// rn_legacy/components/zeeba/capture/ZoneEditor.tsx.
// Since 23 Nov 2026 it leads with the body map (BodyMap): she taps where it hurts on the front or back figure.
// Under it: chips for the two places a picture of the outside of the body cannot show (deep inside, bottom /
// opening bowels — "Deep inside" and "Bottom" stay chips), any older answers already on the note, and the same
// body parts as a list for anyone who cannot use the picture. Nothing pre-selected; chips wrap (never clip).
// Pass `text` + `onTextChanged` to also offer "Somewhere else" (her own words — a headache or a rash isn't in the
// pelvic zones) and the Not sure / It varies answers; both are saved as `whereText`. An escape answer clears the
// zones (onChanged([])); picking a zone clears an escape.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart';
import 'body_map.dart';
import 'capture_text_box.dart';

/// Answer VALUES saved as `whereText`.
const _escapes = ['Not sure', 'It varies'];

/// The picture's places as words, in two lists: those on the front figure, then those that are only on the
/// back one. (Until 19 Dec 2026 "Pick from a list" put all of them in one block of chips: a tester called it
/// a wall.)
final List<String> _frontNames = [
  for (final n in bodyMapNames)
    if (bodyRegions.any((r) => r.name == n && r.view == 'front')) n,
];
final List<String> _backNames = [
  for (final n in bodyMapNames)
    if (!_frontNames.contains(n)) n,
];

class ZoneEditor extends StatefulWidget {
  const ZoneEditor({
    super.key,
    required this.value,
    required this.onChanged,
    this.text,
    this.onTextChanged,
    this.onSubmit,
  });

  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  /// Free "where" (her words) or an escape answer. Omit [onTextChanged] to show the zone chips only.
  final String? text;
  final ValueChanged<String>? onTextChanged;

  /// Return key in the "Somewhere else" field (e.g. close the editor).
  final VoidCallback? onSubmit;

  @override
  State<ZoneEditor> createState() => _ZoneEditorState();
}

class _ZoneEditorState extends State<ZoneEditor> {
  bool _listOpen = false;

  bool get _withText => widget.onTextChanged != null;
  String get _escape {
    final t = widget.text ?? '';
    return isEscapeValue(t) ? t.trim() : '';
  }

  void _change(List<String> zones) {
    widget.onChanged(zones);
    if (_withText && _escape.isNotEmpty && zones.isNotEmpty) {
      widget.onTextChanged!('');
    }
  }

  void _toggle(String name) => _change(
    widget.value.contains(name)
        ? widget.value.where((z) => z != name).toList()
        : [...widget.value, name],
  );

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final onMap = value.where(bodyMapNames.contains).toList();
    // Chips: what the picture can't show, plus any answer already on the note that isn't a part of the picture.
    final older = value
        .where((z) => !bodyMapNames.contains(z) && !offMapZones.contains(z))
        .toList();
    final chipZones = [...offMapZones, ...older];
    final escape = _escape;
    final t = widget.text ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ZSpace.md,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ZSpace.xs,
          children: [
            // From the left, like the sheet's title over it (it was centred under a title at the left).
            Txt('capture.zone_caption'.tr(), variant: TxtVariant.caption),
            BodyMap(value: value, onToggle: _toggle),
            Semantics(
              liveRegion: true,
              child: Txt(
                onMap.isNotEmpty
                    ? onMap.join(' · ')
                    : 'capture.zone_nothing'.tr(),
                variant: TxtVariant.secondary,
                color: onMap.isNotEmpty ? ZColors.ink : ZColors.ink2,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        ChipGroup.multi(
          semanticsLabel: 'capture.zone_group'.tr(),
          options: [
            for (final z in chipZones)
              ChipOption(z, label: bodyZoneLabels[z] ?? z),
          ],
          ghosts: const [],
          exclusive: const [],
          values: value,
          onChanged: _change,
        ),
        // The same body parts as a list, for anyone who cannot use the picture: one more pill under the
        // others (it was a bare line of words, which a tester did not read as something to press), in the
        // look of the pills over it.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            hint: 'capture.zone_list_hint'.tr(),
            child: ZChip(
              label:
                  (_listOpen
                          ? 'capture.zone_hide_list'
                          : 'capture.zone_show_list')
                      .tr(),
              onPressed: () => setState(() => _listOpen = !_listOpen),
            ),
          ),
        ),
        // The list: the front of the body, then the back, each under its own small label.
        if (_listOpen)
          for (final (label, names) in [
            ('capture.zone_front'.tr(), _frontNames),
            ('capture.zone_back'.tr(), _backNames),
          ])
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ZSpace.xs,
              children: [
                Txt(label, variant: TxtVariant.caption, header: true),
                ChipGroup.multi(
                  semanticsLabel: '${'capture.zone_group'.tr()}: $label',
                  options: [
                    for (final z in names)
                      ChipOption(z, label: bodyZoneLabels[z] ?? z),
                  ],
                  ghosts: const [],
                  exclusive: const [],
                  values: value,
                  onChanged: _change,
                ),
              ],
            ),
        if (_withText) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ZSpace.xs,
            children: [
              ExcludeSemantics(
                child: Txt(
                  'capture.zone_else'.tr(),
                  variant: TxtVariant.caption,
                ),
              ),
              CaptureTextBox(
                value: escape.isNotEmpty ? '' : t,
                onChanged: (v) => widget.onTextChanged!(v),
                placeholder: 'capture.zone_else_placeholder'.tr(),
                onSubmitted: widget.onSubmit,
                semanticsLabel: 'capture.zone_else_input'.tr(),
              ),
            ],
          ),
          Wrap(
            spacing: ZSpace.xs,
            runSpacing: ZSpace.xs,
            children: [
              for (final a in _escapes)
                ZChip(
                  label: a,
                  ghost: true,
                  selected: escape == a,
                  role: ChipRole.radio,
                  onPressed: () {
                    if (escape == a) {
                      widget.onTextChanged!('');
                      return;
                    }
                    widget.onChanged(const []);
                    widget.onTextChanged!(a);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
