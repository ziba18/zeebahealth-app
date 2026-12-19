// "Where" editor. Shared by the capture follow-up, the noted card and Timeline's entry detail. Port of
// rn_legacy/components/zeeba/capture/ZoneEditor.tsx.
// Since 23 Nov 2026 it leads with the body map (BodyMap): she taps where it hurts on the front or back figure.
// Under it: chips for the two places a picture of the outside of the body cannot show (deep inside, bottom /
// opening bowels — "Deep inside" and "Bottom" stay chips), any older answers already on the note, and the same
// body parts as short lists (by part of the body) for anyone who cannot use the picture. Nothing pre-selected; chips wrap (never clip).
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

/// The picture's places as words, in five short lists by part of the body, the tummy and pelvis first (it is
/// what this record is mostly about), a left and a right always side by side, left first. (Until 19 Dec 2026
/// "Pick from a list" put all of them in one block of chips, then in two, "Front" and "Back", in the order
/// they sit on the picture: 25 chips under "Front" with right and left mixed. A tester called both a wall.)
const _listGroups = <(String, List<String>)>[
  (
    'capture.zone_g_tummy',
    [
      'Upper tummy',
      'Middle tummy',
      'Lower tummy',
      'Pelvis',
      'Left hip',
      'Right hip',
    ],
  ),
  (
    'capture.zone_g_back',
    [
      'Upper back',
      'Middle back',
      'Lower back',
      'Left buttock',
      'Right buttock',
    ],
  ),
  (
    'capture.zone_g_head',
    ['Head or neck', 'Back of head or neck', 'Upper chest', 'Chest'],
  ),
  (
    'capture.zone_g_arms',
    [
      'Left shoulder',
      'Right shoulder',
      'Left upper arm',
      'Right upper arm',
      'Left forearm',
      'Right forearm',
      'Left hand',
      'Right hand',
    ],
  ),
  (
    'capture.zone_g_legs',
    [
      'Left thigh',
      'Right thigh',
      'Back of left thigh',
      'Back of right thigh',
      'Left knee',
      'Right knee',
      'Back of left knee',
      'Back of right knee',
      'Left shin',
      'Right shin',
      'Left calf',
      'Right calf',
      'Left foot',
      'Right foot',
    ],
  ),
];

/// The lists as shown: only names the picture really has, and any place of the picture that no list names
/// (the picture's data is generated: a new part must never be missing here) under "Other places".
final List<(String, List<String>)> _lists = () {
  final out = <(String, List<String>)>[];
  final placed = <String>{};
  for (final (label, names) in _listGroups) {
    final have = [
      for (final n in names)
        if (bodyMapNames.contains(n)) n,
    ];
    placed.addAll(have);
    if (have.isNotEmpty) out.add((label, have));
  }
  final rest = [
    for (final n in bodyMapNames)
      if (!placed.contains(n)) n,
  ];
  if (rest.isNotEmpty) out.add(('capture.zone_g_other', rest));
  return out;
}();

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
  final _listKey = GlobalKey();

  /// Brings the list into view once it is drawn: it opens under the sheet's edge, where only its first
  /// label showed over the sheet's button (a tester, 19 Dec 2026). Only the sheet it is in scrolls.
  void _showList() {
    final still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = _listKey.currentContext;
      final box = at?.findRenderObject();
      if (!mounted || at == null || box == null) return;
      Scrollable.maybeOf(at)?.position.ensureVisible(
        box,
        duration: still ? Duration.zero : ZMotion.base,
        curve: Curves.easeOut,
      );
    });
  }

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
          key: _listKey,
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            hint: 'capture.zone_list_hint'.tr(),
            child: ZChip(
              label:
                  (_listOpen
                          ? 'capture.zone_hide_list'
                          : 'capture.zone_show_list')
                      .tr(),
              onPressed: () {
                setState(() => _listOpen = !_listOpen);
                if (_listOpen) _showList();
              },
            ),
          ),
        ),
        // The list: one short group for each part of the body, under its own small label.
        if (_listOpen)
          for (final (key, names) in _lists)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ZSpace.xs,
              children: [
                Txt(key.tr(), variant: TxtVariant.caption, header: true),
                ChipGroup.multi(
                  semanticsLabel: '${'capture.zone_group'.tr()}: ${key.tr()}',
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
