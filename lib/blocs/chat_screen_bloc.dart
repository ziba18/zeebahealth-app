// Page bloc for the Today chat (views/pages/today/chat_screen.dart): what the composer holds before it is sent
// (attachments, the hint), which panel is open, and the hand-offs to ChatBloc (send / retry) and the capture
// sheet ("Save as a note for my doctor"). Port of the local state in rn_legacy/app/(tabs)/today/chat.tsx.
// The typed words live in the view's TextEditingController; when the open chat changes the view clears it
// (`boxResets` goes up), as RN's `useEffect([chatId])` did.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'capture_bloc.dart';
import 'chat_bloc.dart';
import 'user_bloc.dart';

const maxAttachments = 4;

/// Starter chips only change the hint; they never put words in her mouth. Values are chat.json keys.
const chipPlaceholder = {
  'Pain today': 'chat.placeholder_pain',
  'Something new': 'chat.placeholder_new',
  'Just a quick note': 'chat.placeholder_quick',
};
const defaultPlaceholder = 'chat.placeholder';

class ChatScreenBloc extends BaseBloc {
  ChatScreenBloc(super.dataManager, this.chat, this.user, this.capture) {
    chat.addListener(_onChat);
    user.addListener(_onUser);
    _chatId = chat.activeChat?.id;
  }

  final ChatBloc chat;
  final UserBloc user;
  final CaptureBloc capture;

  List<ChatAttachment> attachments = const [];

  /// chat.json key of the composer's hint.
  String placeholder = defaultPlaceholder;
  bool drawerOpen = false;
  bool attachOpen = false;
  bool bleedingOpen = false;

  /// Shown above the composer when a pick failed ('' = none).
  String attachError = '';

  /// Goes up whenever the box must be emptied (a different chat, or a new one).
  int boxResets = 0;

  String? _chatId;
  String? _userId;

  /// The screen opened: load her chats from the phone (after the first frame; it notifies).
  void open() {
    _userId = user.user?.id;
    unawaited(chat.load(_userId));
  }

  void _onUser() {
    final id = user.user?.id;
    if (id == _userId) return;
    _userId = id;
    unawaited(chat.load(id));
  }

  void _onChat() {
    final id = chat.activeChat?.id;
    if (id == _chatId) return;
    _chatId = id;
    // A different chat (or a new one) starts with an empty box.
    attachments = const [];
    placeholder = defaultPlaceholder;
    boxResets++;
    notify();
  }

  int get room => maxAttachments - attachments.length;

  /// Sends the words and attachments, and empties the box at once.
  void send(String words) {
    final files = attachments;
    attachments = const [];
    placeholder = defaultPlaceholder;
    notify();
    unawaited(chat.send(words, files));
  }

  void retry() => unawaited(chat.retry());

  /// Her own words from this chat become a note she can check before saving.
  void saveAsNote() {
    final words = (chat.activeChat?.messages ?? const <ChatMessage>[])
        .where((m) => m.role == ChatRole.user && m.text.trim().isNotEmpty)
        .map((m) => m.text.trim())
        .join(' ');
    capture.openCapture(CaptureOptions(mode: CaptureMode.type, words: words));
  }

  void openFullNote() =>
      capture.openCapture(const CaptureOptions(mode: CaptureMode.type));

  void chip(String label) {
    placeholder = chipPlaceholder[label] ?? defaultPlaceholder;
    notify();
  }

  void addAttachments(List<ChatAttachment> picked) {
    attachments = [...attachments, ...picked].take(maxAttachments).toList();
    notify();
  }

  void removeAttachment(String id) {
    attachments = [
      for (final a in attachments)
        if (a.id != id) a,
    ];
    notify();
  }

  void setAttachError(String message) {
    if (attachError == message) return;
    attachError = message;
    notify();
  }

  void setDrawer(bool open) {
    drawerOpen = open;
    notify();
  }

  void setAttach(bool open) {
    attachOpen = open;
    notify();
  }

  void setBleeding(bool open) {
    bleedingOpen = open;
    notify();
  }

  @override
  void dispose() {
    chat.removeListener(_onChat);
    user.removeListener(_onUser);
    super.dispose();
  }
}
