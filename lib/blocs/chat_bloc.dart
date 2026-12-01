// App-wide (singleton in the locator). Port of rn_legacy/stores/chatStore.ts.
//
// Today chat: conversations with Sage (POST /chat), kept ON THIS PHONE only (Hive, one entry per signed-in
// user, via DataManager.readChats/writeChats). Attachments are copied into the app's document folder and never
// uploaded: the AI only sees "[Attached a photo]" (no filename). Preview mode keeps chats in memory and
// answers with fixed follow-up questions (no network).
import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/local_files.dart';

enum ChatAttachmentKind { image, file }

class ChatAttachment {
  final String id;
  final ChatAttachmentKind kind;

  /// A file path in the app's folder (phones), or the picker's reference (web).
  final String uri;
  final String name;
  final String? mimeType;
  const ChatAttachment({
    required this.id,
    required this.kind,
    required this.uri,
    required this.name,
    this.mimeType,
  });

  ChatAttachment copyWith({String? id, String? uri}) => ChatAttachment(
    id: id ?? this.id,
    kind: kind,
    uri: uri ?? this.uri,
    name: name,
    mimeType: mimeType,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'uri': uri,
    'name': name,
    'mimeType': ?mimeType,
  };

  static ChatAttachment fromJson(Map<String, dynamic> j) => ChatAttachment(
    id: '${j['id'] ?? ''}',
    kind: j['kind'] == 'image'
        ? ChatAttachmentKind.image
        : ChatAttachmentKind.file,
    uri: '${j['uri'] ?? ''}',
    name: '${j['name'] ?? ''}',
    mimeType: j['mimeType'] as String?,
  );
}

enum ChatRole { user, assistant }

class ChatMessage {
  final String id;
  final ChatRole role;
  final String text;
  final List<ChatAttachment>? attachments;
  final String createdAt;
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.attachments,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'text': text,
    if (attachments != null && attachments!.isNotEmpty)
      'attachments': [for (final a in attachments!) a.toJson()],
    'createdAt': createdAt,
  };

  static ChatMessage fromJson(Map<String, dynamic> j) => ChatMessage(
    id: '${j['id'] ?? ''}',
    role: j['role'] == 'assistant' ? ChatRole.assistant : ChatRole.user,
    text: '${j['text'] ?? ''}',
    attachments: j['attachments'] is List
        ? [
            for (final a in (j['attachments'] as List).whereType<Map>())
              ChatAttachment.fromJson(a.cast<String, dynamic>()),
          ]
        : null,
    createdAt: '${j['createdAt'] ?? ''}',
  );
}

class Chat {
  final String id;
  final String title;
  final String createdAt;
  final String updatedAt;
  final List<ChatMessage> messages;
  const Chat({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  Chat withMessage(ChatMessage m, String now) => Chat(
    id: id,
    title: title,
    createdAt: createdAt,
    updatedAt: now,
    messages: [...messages, m],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'messages': [for (final m in messages) m.toJson()],
  };

  static Chat fromJson(Map<String, dynamic> j) => Chat(
    id: '${j['id'] ?? ''}',
    title: '${j['title'] ?? ''}',
    createdAt: '${j['createdAt'] ?? ''}',
    updatedAt: '${j['updatedAt'] ?? ''}',
    messages: j['messages'] is List
        ? [
            for (final m in (j['messages'] as List).whereType<Map>())
              ChatMessage.fromJson(m.cast<String, dynamic>()),
          ]
        : const [],
  );
}

const maxHistory = 20; // matches the backend's MAX_MESSAGES
const _attachmentsFolder = 'chat-attachments';

const previewReplies = [
  'Thank you for telling me. Where in your body do you feel it?',
  'How long has this been going on?',
  'On a scale of 0 to 10, how strong is it at its worst?',
  'Has it stopped you doing anything you’d usually do?',
  'Is there anything that makes it better or worse?',
];

const _busyError =
    'Lots of people are chatting right now. Try again in a moment.';
const _noReplyError =
    'No reply came back. Check your connection and try again. Your message is saved.';

final _rand = Random();
String _uid() =>
    '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}${_rand.nextInt(1 << 31).toRadixString(36).padLeft(6, '0').substring(0, 6)}';

String _nowIso() => DateTime.now().toUtc().toIso8601String();

// What the AI sees for one chat message: her words, plus a note that something was attached. Never the file and
// never its name (a filename can carry names or clinical details). Shared domain/chat_payload.dart.
String _contentOf(ChatMessage m) => contentOf(
  m.text,
  attachments: [
    for (final a in m.attachments ?? const <ChatAttachment>[]) a.kind.name,
  ],
);

@visibleForTesting
String titleFrom(String text, [List<ChatAttachment>? attachments]) {
  final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (t.isNotEmpty) {
    return t.length > 48 ? '${t.substring(0, 47).trimRight()}…' : t;
  }
  final a = (attachments == null || attachments.isEmpty)
      ? null
      : attachments.first;
  return a == null
      ? 'New chat'
      : (a.kind == ChatAttachmentKind.image ? 'A photo' : a.name);
}

class ChatBloc extends BaseBloc {
  ChatBloc(super.dataManager);

  List<Chat> chats = const [];

  /// The open conversation; null = a fresh "new chat" that isn't saved until the first message.
  String? activeId;
  String? loadedFor;
  bool sending = false;

  /// '' = no error; otherwise the message to show (with a retry).
  String error = '';

  Chat? get activeChat {
    for (final c in chats) {
      if (c.id == activeId) return c;
    }
    return null;
  }

  void _update(List<Chat> next) {
    chats = next;
    notify();
    _persist(loadedFor, next);
  }

  void _persist(String? userId, List<Chat> list) {
    if (userId == null || SharedEnv.isPreview) return;
    unawaited(
      dataManager.writeChats(userId, [for (final c in list) c.toJson()]),
    );
  }

  static void _deleteFiles(Chat chat) {
    if (kIsWeb) return;
    for (final m in chat.messages) {
      for (final a in m.attachments ?? const <ChatAttachment>[]) {
        unawaited(deleteFileQuietly(a.uri));
      }
    }
  }

  Future<void> _ask(String chatId) async {
    final chat = chats.where((c) => c.id == chatId).firstOrNull;
    if (chat == null) return;
    sending = true;
    error = '';
    notify();
    try {
      String reply;
      if (SharedEnv.isPreview) {
        await Future<void>.delayed(const Duration(milliseconds: 700));
        final asked = chat.messages
            .where((m) => m.role == ChatRole.assistant)
            .length;
        reply = previewReplies[asked % previewReplies.length];
      } else {
        // Recent history only, starting with her message (the API wants user-first, user-last).
        var history = chat.messages.length > maxHistory
            ? chat.messages.sublist(chat.messages.length - maxHistory)
            : chat.messages;
        while (history.isNotEmpty && history.first.role != ChatRole.user) {
          history = history.sublist(1);
        }
        final messages = [
          for (final m in history)
            (
              role: m.role.name,
              content: _contentOf(m).isEmpty ? '…' : _contentOf(m),
            ),
        ];
        reply = await dataManager.sendChat(messages);
      }
      final now = _nowIso();
      final msg = ChatMessage(
        id: _uid(),
        role: ChatRole.assistant,
        text: reply,
        createdAt: now,
      );
      sending = false;
      _update([
        for (final c in chats) c.id == chatId ? c.withMessage(msg, now) : c,
      ]);
    } catch (e) {
      final busy = e is ApiError && e.status == 429;
      sending = false;
      error = busy ? _busyError : _noReplyError;
      notify();
    }
  }

  /// Loads this user's chats from the phone (once per user). Call when the chat screen opens with her id.
  Future<void> load(String? userId) async {
    if (loadedFor == userId) return;
    chats = const [];
    activeId = null;
    loadedFor = userId;
    sending = false;
    error = '';
    notify();
    if (userId == null || SharedEnv.isPreview) return;
    try {
      final raw = dataManager.readChats(userId) ?? const [];
      var list = [
        for (final c in raw.whereType<Map>())
          Chat.fromJson(c.cast<String, dynamic>()),
      ];
      list = await _repointAttachments(list);
      if (loadedFor != userId) return; // signed out / switched while reading
      // A message sent while the phone was still being read must not be wiped by the saved list.
      final added = chats;
      chats = [...added, ...list.where((c) => !added.any((a) => a.id == c.id))];
      if (added.isNotEmpty) _persist(userId, chats);
      notify();
    } catch (_) {
      // Unreadable history starts empty rather than blocking the screen.
    }
  }

  /// iOS moves the app's folder on every app update, so a saved absolute path goes stale; point each kept
  /// attachment at the same file name in today's folder. (Not in the RN store, which had the same problem.)
  Future<List<Chat>> _repointAttachments(List<Chat> list) async {
    if (kIsWeb) return list;
    final folder = await appFolderPath(_attachmentsFolder);
    if (folder == null) return list;
    const marker = '/$_attachmentsFolder/';
    String fix(String uri) {
      final i = uri.lastIndexOf(marker);
      return i < 0 ? uri : '$folder/${uri.substring(i + marker.length)}';
    }

    return [
      for (final c in list)
        Chat(
          id: c.id,
          title: c.title,
          createdAt: c.createdAt,
          updatedAt: c.updatedAt,
          messages: [
            for (final m in c.messages)
              m.attachments == null
                  ? m
                  : ChatMessage(
                      id: m.id,
                      role: m.role,
                      text: m.text,
                      createdAt: m.createdAt,
                      attachments: [
                        for (final a in m.attachments!)
                          a.copyWith(uri: fix(a.uri)),
                      ],
                    ),
          ],
        ),
    ];
  }

  void newChat() {
    activeId = null;
    error = '';
    notify();
  }

  void select(String id) {
    activeId = id;
    error = '';
    notify();
  }

  void remove(String id) {
    final chat = chats.where((c) => c.id == id).firstOrNull;
    if (chat != null) _deleteFiles(chat);
    if (activeId == id) {
      activeId = null;
      error = '';
    }
    _update([
      for (final c in chats)
        if (c.id != id) c,
    ]);
  }

  Future<void> send(String text, [List<ChatAttachment>? attachments]) async {
    final words = text.trim();
    if ((words.isEmpty && (attachments == null || attachments.isEmpty)) ||
        sending) {
      return;
    }
    final now = _nowIso();
    final msg = ChatMessage(
      id: _uid(),
      role: ChatRole.user,
      text: words,
      createdAt: now,
      attachments: (attachments == null || attachments.isEmpty)
          ? null
          : attachments,
    );
    var id = activeId;
    List<Chat> next;
    if (id == null || !chats.any((c) => c.id == id)) {
      id = _uid();
      next = [
        Chat(
          id: id,
          title: titleFrom(words, attachments),
          createdAt: now,
          updatedAt: now,
          messages: [msg],
        ),
        ...chats,
      ];
    } else {
      next = [for (final c in chats) c.id == id ? c.withMessage(msg, now) : c];
    }
    activeId = id;
    error = '';
    _update(next);
    await run(_ask(id));
  }

  Future<void> retry() async {
    final id = activeId;
    if (id != null && !sending) await run(_ask(id));
  }

  /// Copy a picked photo/file into the app's own folder so the OS can't clear it from the cache.
  /// [uri] is the picker's file path. Web keeps the picker's reference (no app folder).
  static Future<ChatAttachment> keepAttachment({
    required ChatAttachmentKind kind,
    required String uri,
    required String name,
    String? mimeType,
  }) async {
    final id = _uid();
    final a = ChatAttachment(
      id: id,
      kind: kind,
      uri: uri,
      name: name,
      mimeType: mimeType,
    );
    if (kIsWeb) return a;
    final ext = RegExp(r'\.[A-Za-z0-9]{1,5}$').firstMatch(name)?.group(0) ?? '';
    final dest = await copyIntoAppFolder(uri, _attachmentsFolder, '$id$ext');
    return dest == null
        ? a
        : a.copyWith(
            uri: dest,
          ); // keep the picker's copy rather than losing the attachment
  }

  /// Sign-out / account deletion: remove this user's chats and attachments from the phone too.
  Future<void> clearLocalChats(String userId) async {
    try {
      final raw = dataManager.readChats(userId);
      if (raw != null) {
        final list = await _repointAttachments([
          for (final c in raw.whereType<Map>())
            Chat.fromJson(c.cast<String, dynamic>()),
        ]);
        list.forEach(_deleteFiles);
      }
      await dataManager.deleteChats(userId);
    } catch (_) {}
    if (loadedFor == userId) {
      chats = const [];
      activeId = null;
      loadedFor = null;
      sending = false;
      error = '';
      notify();
    }
  }
}
