// Chat history, ChatGPT-style: a panel from the left with New chat, search, and past chats grouped by day.
// Long-press a chat to delete it (in-page ConfirmCard, never a dialog). Port of
// rn_legacy/components/zeeba/chat/ChatDrawer.tsx.
// Drawn into the root overlay (RN: a full-window Modal), so it covers the tab bar; Android back closes it.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/chat_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

String _pad(int n) => n.toString().padLeft(2, '0');

String _localKey(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '';
  return '${d.year}-${_pad(d.month)}-${_pad(d.day)}';
}

String _groupLabel(String key) {
  final today = todayKey();
  if (key.compareTo(today) >= 0) return 'chat.group_today'.tr();
  if (key == addDays(today, -1)) return 'chat.group_yesterday'.tr();
  if (key.compareTo(addDays(today, -7)) > 0) return 'chat.group_week'.tr();
  if (key.isEmpty) return '';
  return formatDay(
    key,
  ).replaceFirst(RegExp(r'^\w+ \d+ '), ''); // "Sep" / "Sep 2025" — month groups
}

/// Past chats grouped by day, newest first, filtered by [query] (title or any message).
@visibleForTesting
List<({String label, List<Chat> chats})> groupChats(
  List<Chat> chats,
  String query,
) {
  final q = query.trim().toLowerCase();
  final found = [...chats]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  final out = <({String label, List<Chat> chats})>[];
  for (final c in found) {
    if (q.isNotEmpty &&
        !c.title.toLowerCase().contains(q) &&
        !c.messages.any((m) => m.text.toLowerCase().contains(q))) {
      continue;
    }
    final label = _groupLabel(_localKey(c.updatedAt));
    if (out.isNotEmpty && out.last.label == label) {
      out.last.chats.add(c);
    } else {
      out.add((label: label, chats: [c]));
    }
  }
  return out;
}

class ChatDrawer extends StatefulWidget {
  const ChatDrawer({
    super.key,
    required this.visible,
    required this.onClose,
    required this.onOpenProfile,
  });
  final bool visible;
  final VoidCallback onClose;
  final VoidCallback onOpenProfile;

  @override
  State<ChatDrawer> createState() => _ChatDrawerState();
}

class _ChatDrawerState extends State<ChatDrawer>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  late final AnimationController _x = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );
  late bool _mounted = widget.visible;
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  String? _confirmId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_portal.isShowing) _portal.show();
    });
    _query.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(ChatDrawer old) {
    super.didUpdateWidget(old);
    if (old.visible == widget.visible) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    _x.duration = reduce ? Duration.zero : ZMotion.sheet;
    if (widget.visible) {
      _mounted = true;
      _x.forward();
      return;
    }
    // Like the kit Sheet: on web, unmount at once — a fading-out layer swallowed the next tap.
    if (kIsWeb) {
      _x.value = 0;
      _hidden();
      return;
    }
    _x.reverse().whenComplete(() {
      if (mounted && !widget.visible) setState(_hidden);
    });
  }

  void _hidden() {
    _mounted = false;
    _confirmId = null;
    _query.clear();
  }

  void _pick(VoidCallback fn) {
    fn();
    widget.onClose();
  }

  @override
  void dispose() {
    _x.dispose();
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.visible,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && widget.visible) widget.onClose();
    },
    child: OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context) =>
          _mounted ? _panel(context) : const SizedBox.shrink(),
      child: const SizedBox.shrink(),
    ),
  );

  Widget _panel(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final insets = MediaQuery.paddingOf(context);
    final width = size.width * 0.84 < 320 ? size.width * 0.84 : 320.0;
    return Stack(
      children: [
        Positioned.fill(
          child: FadeTransition(
            opacity: _x,
            child: Semantics(
              button: true,
              label: 'chat.close_chats'.tr(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: const ColoredBox(color: ZColors.scrim),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: width,
          child: AnimatedBuilder(
            animation: _x,
            builder: (context, child) => Transform.translate(
              offset: Offset(-width * (1 - _x.value), 0),
              child: child,
            ),
            child: Semantics(
              scopesRoute: true,
              explicitChildNodes: true,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  ZSpace.sm,
                  insets.top + ZSpace.xs,
                  ZSpace.sm,
                  insets.bottom + ZSpace.xs,
                ),
                decoration: const BoxDecoration(
                  color: ZColors.canvas,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(ZRadii.card),
                    bottomRight: Radius.circular(ZRadii.card),
                  ),
                ),
                child: _content(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final chats = context.select((ChatBloc b) => b.chats);
    final activeId = context.select((ChatBloc b) => b.activeId);
    final chat = context.read<ChatBloc>();
    final groups = groupChats(chats, _query.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: ZSpace.xs, bottom: ZSpace.xs),
          child: Row(
            children: [
              Expanded(
                child: Txt(
                  'chat.drawer_title'.tr(),
                  variant: TxtVariant.title,
                  header: true,
                ),
              ),
              ZIconButton(
                icon: 'x',
                label: 'chat.close_chats'.tr(),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: ZSpace.xs),
          child: _RowButton(
            icon: 'square-pen',
            label: 'chat.new_chat'.tr(),
            headline: true,
            onPressed: () => _pick(chat.newChat),
          ),
        ),
        Container(
          height: 44,
          margin: const EdgeInsets.only(bottom: ZSpace.xs),
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(ZRadii.input),
          ),
          child: Row(
            children: [
              const ZIcon('search', size: 20, color: ZColors.ink2),
              const SizedBox(width: ZSpace.xs),
              Expanded(
                child: Semantics(
                  label: 'chat.search'.tr(),
                  textField: true,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (_query.text.isEmpty)
                        IgnorePointer(
                          child: Text(
                            'chat.search'.tr(),
                            style: ZFont.regular.copyWith(
                              fontSize: 17,
                              color: ZColors.ink2,
                            ),
                          ),
                        ),
                      EditableText(
                        controller: _query,
                        focusNode: _searchFocus,
                        style: ZFont.regular.copyWith(
                          fontSize: 17,
                          color: ZColors.ink,
                        ),
                        cursorColor: ZColors.accent,
                        backgroundCursorColor: ZColors.sunken,
                        textInputAction: TextInputAction.search,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ZSpace.sm,
                    ZSpace.md,
                    ZSpace.sm,
                    0,
                  ),
                  child: Txt(
                    (_query.text.trim().isNotEmpty
                            ? 'chat.no_match'
                            : 'chat.drawer_empty')
                        .tr(),
                    variant: TxtVariant.secondary,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: ZSpace.md),
                  itemCount: groups.length,
                  itemBuilder: (context, gi) {
                    final g = groups[gi];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            ZSpace.sm,
                            ZSpace.md,
                            ZSpace.sm,
                            ZSpace.xxs,
                          ),
                          child: Txt(g.label, variant: TxtVariant.caption),
                        ),
                        for (final c in g.chats)
                          _confirmId == c.id
                              ? ConfirmCard(
                                  key: ValueKey('confirm-${c.id}'),
                                  destructive: true,
                                  title: 'chat.delete_title'.tr(),
                                  message: 'chat.delete_message'.tr(),
                                  actions: [
                                    ConfirmAction(
                                      label: 'chat.delete'.tr(),
                                      variant: ButtonVariant.destructive,
                                      onPressed: () {
                                        chat.remove(c.id);
                                        setState(() => _confirmId = null);
                                      },
                                    ),
                                    ConfirmAction(
                                      label: 'chat.cancel'.tr(),
                                      variant: ButtonVariant.text,
                                      onPressed: () =>
                                          setState(() => _confirmId = null),
                                    ),
                                  ],
                                )
                              : _ChatRow(
                                  key: ValueKey(c.id),
                                  chat: c,
                                  active: c.id == activeId,
                                  onOpen: () => _pick(() => chat.select(c.id)),
                                  onDelete: () =>
                                      setState(() => _confirmId = c.id),
                                ),
                      ],
                    );
                  },
                ),
        ),
        Container(
          margin: const EdgeInsets.only(top: ZSpace.xs),
          padding: const EdgeInsets.only(top: ZSpace.xs),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: ZColors.hairline)),
          ),
          child: _RowButton(
            icon: 'settings',
            label: 'chat.profile_settings'.tr(),
            onPressed: () => _pick(widget.onOpenProfile),
          ),
        ),
      ],
    );
  }
}

class _RowButton extends StatelessWidget {
  const _RowButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.headline = false,
  });
  final IconName icon;
  final String label;
  final VoidCallback onPressed;
  final bool headline;

  @override
  Widget build(BuildContext context) => PressSpring(
    onPressed: onPressed,
    scale: false,
    semanticsLabel: label,
    excludeChildSemantics: true,
    builder: (context, pressed, child) => Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
      decoration: BoxDecoration(
        color: pressed ? ZColors.sunken : null,
        borderRadius: BorderRadius.circular(ZRadii.input),
      ),
      child: child,
    ),
    child: Row(
      children: [
        ZIcon(icon, size: 20, color: ZColors.accent),
        const SizedBox(width: ZSpace.sm),
        Flexible(
          child: Txt(
            label,
            variant: headline ? TxtVariant.headline : TxtVariant.body,
            color: ZColors.accent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({
    super.key,
    required this.chat,
    required this.active,
    required this.onOpen,
    required this.onDelete,
  });
  final Chat chat;
  final bool active;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: ZSpace.xxs / 2),
    decoration: BoxDecoration(
      color: active ? ZColors.accentTint : null,
      borderRadius: BorderRadius.circular(ZRadii.input),
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            selected: active,
            hint: 'chat.chat_hint'.tr(),
            customSemanticsActions: {
              CustomSemanticsAction(label: 'chat.delete_action'.tr()): onDelete,
            },
            child: GestureDetector(
              onLongPress: onDelete,
              child: PressSpring(
                onPressed: onOpen,
                scale: false,
                semanticsLabel: chat.title,
                excludeChildSemantics: true,
                builder: (context, pressed, child) => Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
                  decoration: BoxDecoration(
                    color: pressed ? ZColors.sunken : null,
                    borderRadius: BorderRadius.circular(ZRadii.input),
                  ),
                  child: child,
                ),
                child: Row(
                  children: [
                    const ZIcon(
                      'message-circle',
                      size: 20,
                      color: ZColors.ink2,
                    ),
                    const SizedBox(width: ZSpace.sm),
                    Expanded(
                      child: Txt(
                        chat.title,
                        variant: TxtVariant.secondary,
                        color: ZColors.ink,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ZIconButton(
          icon: 'more-horizontal',
          size: 20,
          color: ZColors.accent,
          label: 'chat.delete_named'.tr(namedArgs: {'title': chat.title}),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}
