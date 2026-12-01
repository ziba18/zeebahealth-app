import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/chat_bloc.dart';
import 'package:zeebahealth/blocs/chat_screen_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;
  late ChatBloc chat;
  late UserBloc user;
  late CaptureBloc capture;
  late ChatScreenBloc bloc;
  final sent = <Map<String, dynamic>>[];

  setUp(() async {
    SharedEnv.init(apiUrl: 'http://test');
    sent.clear();
    dm = await testDataManager(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
    );
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) {
      sent.add((o.data as Map).cast<String, dynamic>());
      return const Reply(200, {'reply': 'How long has this been going on?'});
    });
    chat = ChatBloc(dm);
    user = UserBloc(dm)
      ..setUser(const AuthUser({'id': 'u1', 'email': 'sam@example.com'}));
    capture = CaptureBloc(dm);
    bloc = ChatScreenBloc(dm, chat, user, capture)..open();
    await Future<void>.delayed(
      const Duration(milliseconds: 50),
    ); // her chats are read from the phone
    expect(chat.loadedFor, 'u1');
  });
  tearDown(() async {
    bloc.dispose();
    await disposeTestStorage();
  });

  ChatAttachment photo(String id) => ChatAttachment(
    id: id,
    kind: ChatAttachmentKind.image,
    uri: '/tmp/$id.jpg',
    name: 'IMG_$id.jpg',
  );

  test('attachments are capped at 4 and the box empties on send', () async {
    bloc.addAttachments([photo('a'), photo('b'), photo('c')]);
    bloc.addAttachments([photo('d'), photo('e')]);
    expect(bloc.attachments.map((a) => a.id), ['a', 'b', 'c', 'd']);
    expect(bloc.room, 0);
    bloc.removeAttachment('b');
    expect(bloc.room, 1);
    bloc.chip('Pain today');
    expect(bloc.placeholder, 'chat.placeholder_pain');
    bloc.send('it hurts');
    expect(bloc.attachments, isEmpty);
    expect(bloc.placeholder, defaultPlaceholder);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(chat.activeChat!.messages.first.attachments, hasLength(3));
  });

  test('Save as a note opens the capture sheet with her words only', () async {
    bloc.send('cramps since Monday');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    bloc.send('worse at night');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    bloc.saveAsNote();
    expect(capture.open, isTrue);
    expect(capture.options.mode, CaptureMode.type);
    expect(capture.options.words, 'cramps since Monday worse at night');
  });

  test('a different chat empties the box', () async {
    bloc.send('first');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final resets = bloc.boxResets;
    bloc.addAttachments([photo('a')]);
    chat.newChat();
    expect(bloc.boxResets, resets + 1);
    expect(bloc.attachments, isEmpty);
  });
}
