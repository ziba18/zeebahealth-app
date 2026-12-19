// The search box at the top of Records (14 Dec 2026, owner's Miro note: "search by date or text").
// Its look is the search box of the Records screen ChatGPT designed on 18 Dec 2026: a light grey box with soft
// corners, a magnifier and the word "Search". While she is typing in it the box has a soft grey edge and the
// text cursor (before 19 Dec 2026 the edge turned black, which a test agent read as a different box). A clear
// button once there is something to clear. Controlled like the onboarding Field (`value` + `onChanged`): it keeps its own
// controller in step with `value`.
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../styles/tokens.dart';
import '../kit/kit.dart' hide BigButton;

class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.placeholder,
  });
  final String value;
  final ValueChanged<String> onChanged;

  /// What a screen reader calls the box.
  final String label;
  final String placeholder;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_repaint);
  }

  void _repaint() => setState(() {});

  @override
  void didUpdateWidget(SearchField old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text) {
      _c.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_repaint)
      ..dispose();
    _c.dispose();
    super.dispose();
  }

  void _clear() {
    _c.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final style = ZFont.regular.copyWith(fontSize: 17, color: ZColors.ink);
    return AnimatedContainer(
      duration: ZMotion.fast,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.only(left: ZSpace.sm),
      decoration: BoxDecoration(
        color: ZColors.sunken,
        borderRadius: BorderRadius.circular(12),
        // A soft edge while she is typing in it, and the cursor: focus stays visible (WCAG 2.4.7) without a
        // dark box (a tester still read the outline grey as a dark outline, 19 Dec 2026: it is a pale grey
        // now, a step darker than the box). The edge is always there, in the box's own colour, so nothing
        // moves when it shows.
        border: Border.all(
          width: 1.5,
          color: _focus.hasFocus
              ? Color.lerp(ZColors.hairline, ZColors.borderStrong, 0.35)!
              : ZColors.sunken,
        ),
      ),
      child: Row(
        children: [
          ZIcon('search', size: 20, color: ZColors.ink2),
          Expanded(
            child: Semantics(
              label: widget.label,
              textField: true,
              child: TextField(
                controller: _c,
                focusNode: _focus,
                onChanged: widget.onChanged,
                maxLines: 1,
                maxLength: 60,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                cursorColor: ZColors.accent,
                style: style,
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  hintStyle: style.copyWith(color: ZColors.ink2),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterText: '',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: ZSpace.sm,
                    vertical: ZSpace.sm,
                  ),
                ),
              ),
            ),
          ),
          if (widget.value.isNotEmpty)
            PressScale(
              onPressed: _clear,
              haptic: PressHaptic.selection,
              semanticsLabel: 'timeline.search_clear'.tr(),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: ZColors.hairline,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: ZIcon('x', size: 14, color: ZColors.ink2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
