// Talk it through — secondary chat reached from Today (the home screen is capture-first). Port of
// rn_legacy/app/(tabs)/today/chat.tsx.
// ChatGPT-style: ☰ opens past chats (kept on this phone), the composer has "+" (photo / file / log), dictation
// and send. Replies come from Sage (POST /chat), which never diagnoses. Any chat can become a structured note for
// the GP through the capture sheet.
//
// Chat is OFF in launch builds (`chatEnabled`, utils/config.dart): then this route sends her straight back to
// Today, so a saved link or old navigation state cannot reach it (RN <Redirect>), and Today hides the entry.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/chat_bloc.dart';
import '../../../blocs/chat_screen_bloc.dart';
import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../../components/bleeding/log_bleeding_sheet.dart';
import '../../components/chat/attach_sheet.dart';
import '../../components/chat/chat_drawer.dart';
import '../../components/chat/composer.dart';
import '../../components/chat/local_image.dart';
import '../../components/kit/kit.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({
    super.key,
    this.enabled = chatEnabled,
    this.pickers = const DeviceAttachPickers(),
  });

  /// The build switch; tests pass true.
  @visibleForTesting
  final bool enabled;
  final AttachPickers pickers;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const _Redirect();
    return ChangeNotifierProvider(
      create: (_) => locator<ChatScreenBloc>(),
      child: _ChatView(pickers: pickers),
    );
  }
}

/// A saved link or old navigation state must not reach the chat while it is switched off.
class _Redirect extends StatefulWidget {
  const _Redirect();

  @override
  State<_Redirect> createState() => _RedirectState();
}

class _RedirectState extends State<_Redirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) GoRouter.maybeOf(context)?.pushNamed(RouteNames.today);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

String _greeting(String? name) {
  final hour = DateTime.now().hour;
  final part =
      (hour < 12
              ? 'chat.morning'
              : hour < 18
              ? 'chat.afternoon'
              : 'chat.evening')
          .tr();
  final first = isHumanName(name)
      ? name!.trim().split(RegExp(r'\s+')).first
      : '';
  return first.isNotEmpty
      ? 'chat.greeting_named'.tr(namedArgs: {'part': part, 'name': first})
      : part;
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.pickers});
  final AttachPickers pickers;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  late final ChatScreenBloc _bloc = context.read<ChatScreenBloc>();
  final _text = TextEditingController();
  final _focus = FocusNode();
  int _resets = 0;

  @override
  void initState() {
    super.initState();
    _resets = _bloc.boxResets;
    _bloc.addListener(_onBloc);
    // Loading notifies: not during this build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bloc.open();
    });
  }

  // A different chat (or a new one) starts with an empty box.
  void _onBloc() {
    if (_bloc.boxResets == _resets) return;
    _resets = _bloc.boxResets;
    _text.clear();
  }

  void _send() {
    final words = _text.text;
    _text.clear();
    _bloc.send(words);
  }

  void _openProfile() =>
      GoRouter.maybeOf(context)
          ?.pushNamed(RouteNames.profile, queryParameters: {'from': 'Today'});

  @override
  void dispose() {
    _bloc.removeListener(_onBloc);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = context.select(
      (ChatBloc b) => (b.activeChat?.messages ?? const []).isEmpty,
    );
    final insets = MediaQuery.viewInsetsOf(context);
    // The tab bar stays under this screen, so the keyboard only needs the part of its height above the bar.
    final keyboard = (insets.bottom - ZHeights.tabBar).clamp(
      0.0,
      double.infinity,
    );
    return ColoredBox(
      color: ZColors.canvas,
      child: SafeArea(
        bottom: false,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            children: [
              _Header(empty: empty),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: keyboard),
                  child: Column(
                    children: [
                      Expanded(
                        child: empty
                            ? _EmptyBody(focus: _focus)
                            : const _Thread(),
                      ),
                      _Footer(
                        controller: _text,
                        focusNode: _focus,
                        onSend: _send,
                      ),
                    ],
                  ),
                ),
              ),
              _Panels(onOpenProfile: _openProfile, pickers: widget.pickers),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centres a column at the content width with the gutter (RN `styles.column`).
class _Column extends StatelessWidget {
  const _Column({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ZLayout.maxContentWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZLayout.gutter)
            .add(padding),
        child: child,
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.empty});
  final bool empty;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: ZColors.hairline)),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ZLayout.maxContentWidth,
          minHeight: 56,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
          child: Row(
            children: [
              ZIconButton(
                icon: 'chevron-left',
                label: 'chat.back'.tr(),
                color: ZColors.accent,
                onPressed: () {
                  final r = GoRouter.maybeOf(context);
                  if (r == null) return;
                  r.canPop() ? r.pop() : r.pushNamed(RouteNames.today);
                },
              ),
              Expanded(
                child: Txt(
                  'chat.title'.tr(),
                  variant: TxtVariant.headline,
                  header: true,
                  textAlign: TextAlign.center,
                ),
              ),
              if (!empty) ...[
                ZIconButton(
                  icon: 'square-pen',
                  label: 'chat.new_chat'.tr(),
                  color: ZColors.accent,
                  onPressed: () => context.read<ChatBloc>().newChat(),
                ),
                const SizedBox(width: ZSpace.xxs),
              ],
              ZIconButton(
                icon: 'menu',
                label: 'chat.open_chats'.tr(),
                color: ZColors.accent,
                onPressed: () => context.read<ChatScreenBloc>().setDrawer(true),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.focus});
  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    final name = context.select((UserBloc b) => b.profile?.displayName);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: _Column(
            padding: const EdgeInsets.symmetric(vertical: ZSpace.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Txt(
                  _greeting(name),
                  color: ZColors.ink2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ZSpace.sm),
                Txt(
                  'chat.prompt_lines'.tr(),
                  variant: TxtVariant.hero,
                  textAlign: TextAlign.center,
                  semanticsLabel: 'chat.prompt'.tr(),
                ),
                const SizedBox(height: ZSpace.xxl),
                _Starters(focus: focus),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Starters extends StatelessWidget {
  const _Starters({required this.focus});
  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    const gap = ZSpace.xs + ZSpace.xxs / 2;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350),
        child: Semantics(
          label: 'chat.ways_to_start'.tr(),
          container: true,
          child: LayoutBuilder(
            builder: (context, box) {
              final w = (box.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final label in starterChips)
                    SizedBox(
                      width: w,
                      child: PressSpring(
                        scale: false,
                        semanticsLabel: label,
                        excludeChildSemantics: true,
                        onPressed: () {
                          Haptics.selection();
                          final bloc = context.read<ChatScreenBloc>();
                          if (label == 'My period') {
                            bloc.setBleeding(true);
                            return;
                          }
                          bloc.chip(label);
                          focus.requestFocus();
                        },
                        builder: (context, pressed, child) => Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(ZSpace.sm),
                          decoration: BoxDecoration(
                            color: pressed ? ZColors.sunken : ZColors.surface,
                            border: Border.all(color: ZColors.hairline),
                            borderRadius: BorderRadius.circular(ZRadii.input),
                          ),
                          child: child,
                        ),
                        child: Txt(
                          label,
                          variant: TxtVariant.secondary,
                          color: ZColors.accent,
                          textAlign: TextAlign.center,
                          maxScale: 1.6,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Thread extends StatelessWidget {
  const _Thread();

  @override
  Widget build(BuildContext context) {
    final messages = context.select(
      (ChatBloc b) => b.activeChat?.messages ?? const <ChatMessage>[],
    );
    final sending = context.select((ChatBloc b) => b.sending);
    final error = context.select((ChatBloc b) => b.error);
    final lastIsReply =
        messages.isNotEmpty && messages.last.role == ChatRole.assistant;
    final hasHerWords = messages.any(
      (m) => m.role == ChatRole.user && m.text.trim().isNotEmpty,
    );

    // Newest at the bottom: the list is reversed so it stays scrolled to the end as replies arrive.
    final tail = <Widget>[
      if (sending)
        Semantics(
          liveRegion: true,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Txt('chat.writing'.tr(), variant: TxtVariant.secondary),
          ),
        ),
      if (error.isNotEmpty)
        InlineError(
          message: error,
          onRetry: () => context.read<ChatScreenBloc>().retry(),
        ),
      if (lastIsReply && !sending && hasHerWords)
        Transform.translate(
          offset: const Offset(0, -ZSpace.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Button(
              label: 'chat.save_note'.tr(),
              variant: ButtonVariant.text,
              small: true,
              icon: 'plus',
              alignStart: true,
              semanticsHint: 'chat.save_note_hint'.tr(),
              onPressed: () => context.read<ChatScreenBloc>().saveAsNote(),
            ),
          ),
        ),
    ];
    final count = messages.length + tail.length;
    return ListView.builder(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: ZSpace.xl, bottom: ZSpace.xxl),
      itemCount: count,
      itemBuilder: (context, i) {
        final index = count - 1 - i; // top-to-bottom position
        final child = index < messages.length
            ? _Message(
                key: ValueKey(messages[index].id),
                message: messages[index],
              )
            : tail[index - messages.length];
        return _Column(
          padding: EdgeInsets.only(
            top: index == 0 ? 0 : ZSpace.xl + ZSpace.xxs,
          ),
          child: child,
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m.role == ChatRole.assistant) {
      return SelectionArea(child: Txt(m.text));
    }
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.88,
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final a in m.attachments ?? const <ChatAttachment>[]) ...[
              if (a.kind == ChatAttachmentKind.image)
                ClipRRect(
                  borderRadius: BorderRadius.circular(ZRadii.input),
                  child: LocalImage(
                    uri: a.uri,
                    width: 200,
                    height: 200,
                    semanticLabel: 'chat.your_photo'.tr(),
                  ),
                )
              else
                Semantics(
                  label: 'chat.file_a11y'.tr(namedArgs: {'name': a.name}),
                  excludeSemantics: true,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 260),
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: ZSpace.sm),
                    decoration: BoxDecoration(
                      color: ZColors.surface,
                      border: Border.all(color: ZColors.hairline),
                      borderRadius: BorderRadius.circular(ZRadii.input),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ZIcon('file-text', size: 20, color: ZColors.ink2),
                        const SizedBox(width: ZSpace.xs),
                        Flexible(
                          child: Txt(
                            a.name,
                            variant: TxtVariant.secondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: ZSpace.xs),
            ],
            if (m.text.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpace.md,
                  vertical: ZSpace.sm + ZSpace.xxs / 2,
                ),
                decoration: BoxDecoration(
                  color: ZColors.surface,
                  border: Border.all(color: ZColors.hairline),
                  borderRadius: BorderRadius.circular(ZRadii.card),
                ),
                // Her own words: the serif, as everywhere else in the app.
                child: SelectionArea(
                  child: Txt(curly(m.text), variant: TxtVariant.quote),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChatScreenBloc>();
    final attachError = context.select((ChatScreenBloc b) => b.attachError);
    final attachments = context.select((ChatScreenBloc b) => b.attachments);
    final placeholder = context.select((ChatScreenBloc b) => b.placeholder);
    final sending = context.select((ChatBloc b) => b.sending);
    return _Column(
      padding: const EdgeInsets.only(top: ZSpace.xs, bottom: ZSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (attachError.isNotEmpty) ...[
            InlineError(message: attachError),
            const SizedBox(height: ZSpace.xs),
          ],
          Composer(
            controller: controller,
            focusNode: focusNode,
            attachments: attachments,
            onRemoveAttachment: bloc.removeAttachment,
            onAttach: () => bloc.setAttach(true),
            onSend: onSend,
            sending: sending,
            placeholder: placeholder.tr(),
          ),
          const SizedBox(height: ZSpace.xs),
          Txt(
            'chat.groq_line'.tr(),
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: ZSpace.xxs),
          Txt(
            'chat.ai_line'.tr(),
            variant: TxtVariant.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The drawer, the "+" sheet and Add bleeding (they draw into the root overlay and take no space here).
class _Panels extends StatelessWidget {
  const _Panels({required this.onOpenProfile, required this.pickers});
  final VoidCallback onOpenProfile;
  final AttachPickers pickers;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChatScreenBloc>();
    final drawer = context.select((ChatScreenBloc b) => b.drawerOpen);
    final attach = context.select((ChatScreenBloc b) => b.attachOpen);
    final bleeding = context.select((ChatScreenBloc b) => b.bleedingOpen);
    final room = context.select((ChatScreenBloc b) => b.room);
    return Stack(
      children: [
        ChatDrawer(
          visible: drawer,
          onClose: () => bloc.setDrawer(false),
          onOpenProfile: onOpenProfile,
        ),
        AttachSheet(
          visible: attach,
          onClose: () => bloc.setAttach(false),
          room: room,
          onPicked: bloc.addAttachments,
          onError: bloc.setAttachError,
          onLogBleeding: () => bloc.setBleeding(true),
          onFullNote: bloc.openFullNote,
          pickers: pickers,
        ),
        LogBleedingSheet(
          visible: bleeding,
          onClose: () => bloc.setBleeding(false),
        ),
      ],
    );
  }
}
