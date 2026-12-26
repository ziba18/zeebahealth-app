// The first conversation (owner, 22 Dec 2026: onboarding "is gonna be like monday.com … it's like a chat bot": four
// or five answers to choose from and a box to type in, each question following from the answers before it).
//
// COPIED FROM monday's AI assistant (monday.com/w/sidekick and /w/vibe, opened in the browser on 22 Dec 2026):
//   - a plain bar with a small mark and the name, a hairline under it;
//   - what she says is a tinted bubble at the right; what the app says is plain text with no bubble, beside a thin
//     upright line, with the small mark at its start;
//   - while it works, short grey lines fade in one after another ("Thinking process");
//   - one large rounded box (corners of 24) with a thin coloured edge, words in grey inside it, and a round send
//     button at its bottom right: grey while empty, dark with an arrow up when there is something to send;
//   - suggestions are white rounded pills with a thin outline.
// Not copied: monday's name, mark, colours and words (the mark is Wren, the box's edge is our raspberry to peach);
// its microphone (a phone's keyboard has its own); its "New chat" (a tap on an answer changes it instead).
//
// It is not a live AI and does not say it is: the questions and the reading of typed answers are rules on the phone
// (shared domain/path/), and nothing typed here leaves it except her name and reminder time (her account).
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/path_chat_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/auth/auth_warmer.dart';
import '../../components/kit/kit.dart' hide BigButton;
import '../../components/path/path_words.dart';

class OnboardingChatScreen extends StatelessWidget {
  const OnboardingChatScreen({super.key, this.edit = false, this.from});

  /// Opened from her path to change the answers.
  final bool edit;

  /// The question (a [PathQ] name) she wants to answer again; null: from the first one.
  final String? from;

  @override
  Widget build(BuildContext context) => WebPageTitle(
    title: 'path.chat_title'.tr(),
    child: ChangeNotifierProvider(
      create: (_) => locator<PathChatBloc>(param1: edit, param2: from),
      child: const AuthWarmer(child: _Chat()),
    ),
  );
}

/// The questions that differ with what she said before.
String _question(PathChatBloc b, PathQ q) {
  final periods = pathHasPeriods(b.answers);
  final about = pathWhenAbout(q, b.answers);
  final again = b.notRead && q == b.current;
  return switch (q) {
    PathQ.main when !again => periods ? 'path.q_main' : 'path.q_main_none',
    PathQ.lastPeriod when again => 'path.q_lastPeriod_again',
    PathQ.lastDays when again => 'path.q_lastDays_again',
    PathQ.periods when again => 'path.q_periods_again',
    PathQ.reminder when again => 'path.q_reminder_again',
    _ when again => 'path.q_again',
    _ => 'path.q_${q.name}',
  }.tr(
    namedArgs: {
      'what': about == null ? '' : 'path.v_${about.name}'.tr(),
      'name': b.firstName,
    },
  );
}

/// A few words about the answer before, said before the next question.
String? _reply(PathChatBloc b, PathQ q) {
  final a = b.answers[q];
  if (a == null) return null;
  final focuses = pathFocuses(b.answers);
  switch (q) {
    case PathQ.name:
      return b.firstName.isEmpty
          ? null
          : 'path.r_name'.tr(namedArgs: {'name': b.firstName});
    case PathQ.main when pathBleedsWithoutPeriods(b.answers):
      return 'path.r_bleeds'.tr();
    case PathQ.main when pathNothingMain(b.answers):
      return 'path.r_nothing'.tr();
    case PathQ.main:
      return focuses.isEmpty
          ? 'path.r_own'.tr()
          : 'path.r_main'.tr(namedArgs: {'what': focusWord(focuses.first)});
    case PathQ.mainWhen:
    case PathQ.alsoWhen:
      // Said once: not again when she has just been told it about her pain.
      final pain = b.answers[PathQ.painWhen];
      return a.has('before') &&
              pathHasPeriods(b.answers) &&
              !(pain != null && (pain.has('before') || pain.has('both')))
          ? 'path.r_before'.tr()
          : null;
    case PathQ.painWhen:
      return a.has('before') || a.has('both') ? 'path.r_before'.tr() : null;
    case PathQ.days || PathQ.drinks when pathMentioned(q, b.answers).isNotEmpty:
      return 'path.r_mentioned'.tr(
        namedArgs: {'what': focusWord(pathMentioned(q, b.answers).first)},
      );
    case PathQ.days:
      return a.has('long_hours') || a.has('shifts') ? 'path.r_days'.tr() : null;
    case PathQ.drinks:
      return a.has('3_4') || a.has('5_plus') ? 'path.r_drinks'.tr() : null;
    default:
      return null;
  }
}

String _answer(PathChatBloc b, PathQ q) {
  final a = b.answers[q]!;
  if (q == PathQ.lastPeriod && b.lastPeriod != null && a.has('choose_day')) {
    return formatDay(b.lastPeriod!);
  }
  final s = answerWords(q, a);
  return s.isEmpty ? 'path.skipped'.tr() : s;
}

class _Chat extends StatefulWidget {
  const _Chat();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final _scroll = ScrollController();
  final _text = TextEditingController();
  late final PathChatBloc _bloc = context.read<PathChatBloc>();
  int _seen = -1;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _bloc.addListener(_onChange);
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _bloc.removeListener(_onChange);
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    if (_bloc.done && !_left) {
      _left = true;
      if (_bloc.edit && context.canPop()) {
        context.pop();
      } else {
        context.pushNamed(
          _bloc.edit ? RouteNames.path_ : RouteNames.onboardingPath,
        );
      }
      return;
    }
    // Anything new at the end comes into view.
    final now = Object.hash(
      _bloc.answered.length,
      _bloc.thinking,
      _bloc.building,
      _bloc.failed,
      _bloc.notRead,
    );
    if (now == _seen) return;
    _seen = now;
    _toEnd();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(
          end,
          duration: ZMotion.base,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _send() {
    if (!_bloc.canSend(_text.text)) return;
    KitHaptics.selection();
    final words = _text.text;
    _text.clear();
    _bloc.send(words);
  }

  void _choose(String option) {
    KitHaptics.selection();
    if (_bloc.current == PathQ.lastPeriod && option == 'choose_day') {
      showZSheet(
        context,
        title: 'path.pick_day'.tr(),
        builder: (_, close) => DayChooser(
          value: '',
          max: todayKey(),
          onChanged: (d) {
            close();
            _bloc.chooseDay(d);
          },
        ),
      );
      return;
    }
    _bloc.choose(option);
  }

  void _back() {
    if (_bloc.back()) return;
    if (context.canPop()) {
      context.pop();
    } else if (_bloc.edit) {
      context.pushNamed(RouteNames.today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = context.watch<PathChatBloc>();
    final answered = b.answered;
    final q = b.thinking ? null : b.current;
    final canBack = answered.isNotEmpty || b.edit || context.canPop();
    final insets = MediaQuery.paddingOf(context);
    final said = <Widget>[
      _Says(
        first: true,
        lines: [(b.edit ? 'path.hello_edit' : 'path.hello').tr()],
      ),
    ];
    PathQ? last;
    for (final done in answered) {
      said
        ..add(_Says(lines: [?_replyTo(b, last), _question(b, done)]))
        ..add(
          _Mine(
            text: _answer(b, done),
            onPressed: b.building >= 0 ? null : () => b.goBackTo(done),
          ),
        );
      last = done;
    }
    return PopScope(
      canPop: answered.isEmpty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _bloc.back();
      },
      child: Scaffold(
        backgroundColor: ZColors.canvas,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ZLayout.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(8, insets.top + 6, 8, 6),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        if (canBack)
                          RoundIconButton(
                            key: const ValueKey('chat-back'),
                            icon: 'chevron-left',
                            label: 'kit.back'.tr(),
                            onPressed: _back,
                          ),
                        const SizedBox(width: ZSpace.xs),
                        // Not beside the large Wren of the first message: one of her on screen at a time.
                        if (b.answered.isNotEmpty) ...[
                          const Wren(
                            size: 30,
                            decorative: true,
                            animated: false,
                          ),
                          const SizedBox(width: ZSpace.xs),
                        ],
                        Expanded(
                          child: Txt(
                            'path.chat_name'.tr(),
                            maxLines: 1,
                            maxScale: 1.3,
                            style: ZFont.semibold.copyWith(
                              fontSize: 17,
                              height: 22 / 17,
                              color: ZColors.ink,
                            ),
                          ),
                        ),
                        if (q == PathQ.name)
                          GreyPill(
                            key: const ValueKey('chat-skip'),
                            label: 'path.skip'.tr(),
                            plus: false,
                            onPressed: b.skipName,
                          ),
                        const SizedBox(width: ZSpace.xs),
                      ],
                    ),
                  ),
                ),
                Container(height: 1, color: ZColors.hairline),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...said,
                        if (b.signpost != null) _Urgent(b.signpost!),
                        if (b.thinking) const _Dots(),
                        if (q != null) ...[
                          FadeIn(
                            key: ValueKey('ask-${q.name}-${b.notRead}'),
                            child: _Says(
                              live: true,
                              lines: [?_replyTo(b, last), _question(b, q)],
                              hint: pathMulti.contains(q)
                                  ? 'path.pick_some'.tr()
                                  : null,
                            ),
                          ),
                          _Options(
                            key: ValueKey('options-${q.name}'),
                            options: pathOptions(q, b.answers),
                            picked: b.picked,
                            q: q,
                            onChoose: _choose,
                          ),
                        ],
                        if (b.building >= 0) _Building(b.building),
                        if (b.failed) ...[
                          const SizedBox(height: ZSpace.sm),
                          InlineError(
                            message: 'path.failed'.tr(),
                            onRetry: b.retry,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (b.current != null)
                  _Composer(
                    controller: _text,
                    hint:
                        (b.picked.isNotEmpty
                                ? 'path.type_or_send'
                                : b.current == PathQ.name
                                ? 'path.type_name'
                                : 'path.type')
                            .tr(),
                    ready: b.canSend(_text.text),
                    onSend: _send,
                    onFocus: _toEnd,
                  )
                else
                  SizedBox(height: insets.bottom),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _replyTo(PathChatBloc b, PathQ? q) => q == null ? null : _reply(b, q);
}

/// What the app says: plain text beside a thin upright line, the mark at the very first one.
class _Says extends StatelessWidget {
  const _Says({
    required this.lines,
    this.hint,
    this.first = false,
    this.live = false,
  });
  final List<String> lines;
  final String? hint;
  final bool first;

  /// The newest question: read out when it appears.
  final bool live;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.md),
    child: Semantics(
      liveRegion: live,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (first) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: wrenHero(
                size: 72,
                wren: const Wren(
                  mood: WrenMood.happy,
                  size: 72,
                  decorative: true,
                ),
              ),
            ),
            const SizedBox(height: ZSpace.sm),
          ],
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: ZColors.hairline, width: 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in lines.indexed) ...[
                  if (i > 0) const SizedBox(height: ZSpace.xs),
                  Txt(
                    s,
                    style:
                        (live && i == lines.length - 1
                                ? ZFont.semibold
                                : ZFont.regular)
                            .copyWith(
                              fontSize: live && i == lines.length - 1 ? 19 : 17,
                              height: live && i == lines.length - 1
                                  ? 25 / 19
                                  : 24 / 17,
                              color: ZColors.ink,
                            ),
                  ),
                ],
                if (hint != null) ...[
                  const SizedBox(height: ZSpace.xxs),
                  Txt(hint!, variant: TxtVariant.secondary),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// What she said: a tinted bubble at the right. A tap changes it.
class _Mine extends StatelessWidget {
  const _Mine({required this.text, required this.onPressed});
  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.lg, left: 48),
    child: Align(
      alignment: AlignmentDirectional.centerEnd,
      child: PressSpring(
        onPressed: onPressed,
        semanticsLabel: 'path.you_said'.tr(namedArgs: {'what': text}),
        semanticsHint: 'path.tap_to_change'.tr(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: ZColors.accentTint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Txt(
            text,
            style: ZFont.regular.copyWith(
              fontSize: 17,
              height: 24 / 17,
              color: ZColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Options extends StatelessWidget {
  const _Options({
    super.key,
    required this.options,
    required this.picked,
    required this.q,
    required this.onChoose,
  });
  final List<String> options;
  final List<String> picked;
  final PathQ q;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ZSpace.xs,
    runSpacing: ZSpace.xs,
    children: [
      for (final (i, o) in options.indexed)
        FadeIn(
          index: i,
          child: _Pill(
            key: ValueKey('option-$o'),
            label: optionWords(q, o),
            on: pathMulti.contains(q) ? picked.contains(o) : null,
            onPressed: () => onChoose(o),
          ),
        ),
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.on,
    required this.onPressed,
  });
  final String label;

  /// Null: a tap sends it. Otherwise it is one of several to pick.
  final bool? on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final chosen = on == true;
    return PressSpring(
      onPressed: onPressed,
      semanticsLabel: label,
      checked: on,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
        decoration: BoxDecoration(
          color: chosen ? ZColors.ink : ZColors.surface,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(
            color: chosen ? ZColors.ink : ZColors.borderStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Txt(
                label,
                style: ZFont.medium.copyWith(
                  fontSize: 16,
                  height: 22 / 16,
                  color: chosen ? ZColors.onAccent : ZColors.ink,
                ),
              ),
            ),
            if (chosen) ...[
              const SizedBox(width: 6),
              ZIcon('check', size: 16, color: ZColors.onAccent),
            ],
          ],
        ),
      ),
    );
  }
}

/// The box she types in.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hint,
    required this.ready,
    required this.onSend,
    required this.onFocus,
  });
  final TextEditingController controller;
  final String hint;
  final bool ready;
  final VoidCallback onSend;
  final VoidCallback onFocus;

  @override
  Widget build(BuildContext context) {
    final style = ZFont.regular.copyWith(
      fontSize: 17,
      height: 24 / 17,
      color: ZColors.ink,
    );
    final insets = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        ZSpace.xs,
        12,
        insets.bottom > 12 ? insets.bottom : 12,
      ),
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25.5),
          gradient: LinearGradient(
            colors: [ZColors.hero, ZColors.thread, ZColors.hero],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ZColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Semantics(
                  label: hint,
                  child: TextField(
                    key: const ValueKey('chat-text'),
                    controller: controller,
                    onTap: onFocus,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    keyboardType: TextInputType.text,
                    onSubmitted: (_) => onSend(),
                    cursorColor: ZColors.ink,
                    style: style,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintMaxLines: 1,
                      hintStyle: style.copyWith(color: ZColors.ink2),
                      isDense: true,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ZSpace.xs),
              PressSpring(
                key: const ValueKey('chat-send'),
                onPressed: ready ? onSend : null,
                semanticsLabel: 'path.send'.tr(),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ready ? ZColors.ink : ZColors.sunken,
                  ),
                  child: ZIcon(
                    'arrow-up',
                    size: 21,
                    color: ready ? ZColors.onAccent : ZColors.ink3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "…" while the next question is on its way.
class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) => FadeIn(
    child: Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.md),
      child: Txt('path.thinking'.tr(), variant: TxtVariant.secondary),
    ),
  );
}

/// The lines at the end, one after another, each ticked when the next one starts.
class _Building extends StatelessWidget {
  const _Building(this.at);
  final int at;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i <= at && i < PathChatBloc.buildLines; i++)
          FadeIn(
            key: ValueKey('build-$i'),
            child: Padding(
              padding: const EdgeInsets.only(bottom: ZSpace.sm),
              child: Row(
                children: [
                  TickCircle(on: i < at),
                  const SizedBox(width: ZSpace.sm),
                  Expanded(child: Txt('path.build_$i'.tr())),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// The fixed 999 / 111 words, when something she typed needs them.
class _Urgent extends StatelessWidget {
  const _Urgent(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.lg),
    child: Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('chat-urgent'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ZColors.sunken,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ZIcon('triangle-alert', size: 22, color: ZColors.error),
            const SizedBox(width: ZSpace.sm),
            Expanded(child: Txt(text)),
          ],
        ),
      ),
    ),
  );
}
