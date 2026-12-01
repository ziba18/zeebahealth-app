import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/chat_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/config.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/chat/attach_sheet.dart';
import 'package:zeebahealth/views/pages/today/chat_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

class _FakePickers implements AttachPickers {
  @override
  Future<List<PickedAttachment>> library(int room) async => [
    (
      kind: ChatAttachmentKind.image,
      uri: '/nowhere/IMG_0042 Dr Smith letter.jpg',
      name: 'IMG_0042 Dr Smith letter.jpg',
      mimeType: 'image/jpeg',
    ),
  ];
  @override
  Future<List<PickedAttachment>> camera() async => const [];
  @override
  Future<List<PickedAttachment>> files(int room) async => const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  final bodies = <Map<String, dynamic>>[];
  var failNext = 0;

  ScriptedAdapter server() => ScriptedAdapter((o) {
    if (o.path == '/chat') {
      bodies.add((o.data as Map).cast<String, dynamic>());
      if (failNext > 0) {
        failNext--;
        return const Reply.offline();
      }
      return const Reply(200, {'reply': 'How long has this been going on?'});
    }
    return const Reply(204);
  });

  Future<void> start(WidgetTester tester) async {
    bodies.clear();
    failNext = 0;
    await tester.runAsync(() => setUpTestApp(adapter: server()));
    locator<UserBloc>().setUser(
      const AuthUser({'id': 'u1', 'email': 'sam@example.com'}),
    );
    // Her chats are read from the phone on the real clock (the screen's own load then has nothing to do).
    await tester.runAsync(() => locator<ChatBloc>().load('u1'));
    await pumpInApp(tester, ChatScreen(enabled: true, pickers: _FakePickers()));
  }

  Future<void> send(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(EditableText), words);
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.bySemanticsLabel('Send'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  test('chat is off in launch builds', () => expect(chatEnabled, isFalse));

  testWidgets('empty chat: the prompt, the starters and the processing lines', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Talk it through'), findsOneWidget);
    expect(find.text('What’s been going on\nwith your body?'), findsOneWidget);
    expect(find.text('Pain today'), findsOneWidget);
    expect(find.text('My period'), findsOneWidget);
    expect(
      find.textContaining('processed by Groq in the United States'),
      findsOneWidget,
    );
    expect(find.textContaining('Zeeba Health can’t diagnose'), findsOneWidget);
    // A starter only changes the hint.
    await tester.tap(find.text('Pain today'));
    await tester.pumpAndSettle();
    expect(find.text('Where is the pain?'), findsOneWidget);
  });

  testWidgets(
    'send shows her message and the reply; Save as a note appears after a reply',
    (tester) async {
      await start(tester);
      await send(tester, 'cramps since Monday');
      expect(find.text('cramps since Monday'), findsOneWidget);
      expect(find.text('How long has this been going on?'), findsOneWidget);
      expect(find.text('Save as a note for my doctor'), findsOneWidget);
      final msgs = (bodies.single['messages'] as List).cast<Map>();
      expect(msgs.single['role'], 'user');
      expect(msgs.single['content'], 'cramps since Monday');
      // Saved on the phone for this user.
      expect(locator<DataManager>().readChats('u1'), hasLength(1));
    },
  );

  testWidgets('no reply: the RN error with Try again, which asks again', (
    tester,
  ) async {
    await start(tester);
    failNext = 1;
    await send(tester, 'pain');
    expect(find.textContaining('No reply came back.'), findsOneWidget);
    expect(find.text('How long has this been going on?'), findsNothing);

    await tester.runAsync(() async {
      await tester.tap(find.text('Try again'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('No reply came back.'), findsNothing);
    expect(find.text('How long has this been going on?'), findsOneWidget);
    expect(bodies, hasLength(2));
  });

  testWidgets(
    'a photo is kept on the phone: the AI only hears that something was attached, never the file or its name',
    (tester) async {
      await start(tester);
      await tester.tap(find.bySemanticsLabel('Add a photo, file or log'));
      await tester.pumpAndSettle();
      expect(find.text('Add to your chat'), findsOneWidget);
      expect(find.text('Photos and files stay on this phone.'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text('Photo'));
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Remove photo'), findsOneWidget);

      await send(tester, 'this rash');
      final payload = bodies.single.toString();
      expect(payload, contains('this rash\n[Attached a photo]'));
      expect(payload, isNot(contains('IMG_0042')));
      expect(payload, isNot(contains('Dr Smith')));
      expect(payload, isNot(contains('/nowhere')));
      expect(
        find.bySemanticsLabel('Remove photo'),
        findsNothing,
        reason: 'the box empties on send',
      );
    },
  );

  testWidgets('chats are cleared from the phone on sign-out', (tester) async {
    await start(tester);
    await send(tester, 'pain');
    expect(locator<DataManager>().readChats('u1'), isNotNull);
    await tester.runAsync(() => locator<UserBloc>().signOut());
    await tester.pumpAndSettle();
    expect(locator<DataManager>().readChats('u1'), isNull);
    expect(locator<ChatBloc>().chats, isEmpty);
    expect(find.text('pain'), findsNothing);
  });

  testWidgets('the drawer lists past chats; long press offers delete', (
    tester,
  ) async {
    await start(tester);
    await send(tester, 'pelvic pain');
    await tester.tap(find.bySemanticsLabel('Open chats'));
    await tester.pumpAndSettle();
    expect(find.text('Your chats'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    await tester.longPress(
      find
          .descendant(of: find.byType(Row), matching: find.text('pelvic pain'))
          .last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete this chat?'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Delete'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(locator<ChatBloc>().chats, isEmpty);
    expect(
      find.text('Your chats will appear here. They stay on this phone.'),
      findsOneWidget,
    );
  });
}
