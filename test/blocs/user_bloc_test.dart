import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DataManager dm;

  const me = {
    'id': 'u1',
    'email': 'sam@example.com',
    'health_consent_version': '2026-12',
  };
  const profile = {
    'id': 'u1',
    'display_name': 'Sam',
    'onboarding_complete': true,
  };

  Future<void> start({
    required Map<String, String> secure,
    required Reply Function(String path) server,
  }) async {
    dm = await testDataManager(secure: secure);
    await dm.hive.prefs.put('zeeba_install_marker', '1');
    dm.api.dio.httpClientAdapter = ScriptedAdapter((o) => server(o.path));
  }

  tearDown(disposeTestStorage);

  test('no saved token: initialized and signed out', () async {
    await start(secure: {}, server: (_) => const Reply(500));
    final b = UserBloc(dm);
    await b.init();
    expect(b.isInitialized, isTrue);
    expect(b.session, isNull);
  });

  test('saved token confirmed by the server: signed in', () async {
    await start(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
      server: (p) => Reply(200, p == '/auth/me' ? me : profile),
    );
    final b = UserBloc(dm);
    await b.init();
    expect(b.session, 't');
    expect(b.profile!.displayName, 'Sam');
  });

  test('offline at launch with a phone copy: stays signed in (being offline is not being signed out)', () async {
    await start(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
      server: (_) => const Reply.offline(),
    );
    await dm.offlineCache.writeSession(
      const AuthUser(me),
      const Profile(profile),
    );
    final b = UserBloc(dm);
    await b.init();
    expect(b.session, 't');
    expect(b.user!.id, 'u1');
    expect(await dm.tokens.access, 't');
    b.dispose();
  });

  // A network that drops the connection without a word: the request never finishes on its own.
  for (final copy in [true, false]) {
    test(
      'the server never answers at launch (${copy ? 'with' : 'no'} phone copy): '
      'the opening screen still ends',
      () async {
        await start(
          secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
          server: (_) => const Reply(500),
        );
        dm.api.dio.httpClientAdapter = _SilentAdapter();
        if (copy) {
          await dm.offlineCache.writeSession(
            const AuthUser(me),
            const Profile(profile),
          );
        }
        UserBloc.launchDeadlineForTest = const Duration(milliseconds: 80);
        addTearDown(() => UserBloc.launchDeadlineForTest = null);
        final b = UserBloc(dm);
        final done = b.init();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(b.isInitialized, isFalse);
        expect(b.launchWait, const Duration(milliseconds: 80));
        await done;
        expect(b.isInitialized, isTrue);
        // With a copy she is in from the copy; without one it is the sign-in screen, the session kept.
        expect(b.session, copy ? 't' : isNull);
        expect(await dm.tokens.access, 't');
        b.dispose();
      },
    );
  }

  test('server refuses the session at launch: signed out and the phone copy removed', () async {
    await start(
      secure: {'zeeba_access_token': 't'},
      server: (p) => p == '/auth/refresh' ? const Reply(401) : const Reply(401),
    );
    await dm.offlineCache.writeSession(
      const AuthUser(me),
      const Profile(profile),
    );
    final b = UserBloc(dm);
    await b.init();
    expect(b.session, isNull);
    expect(dm.offlineCache.readSession(), isNull);
  });

  test(
    'sign-out runs every hook with the leaving account and clears tokens',
    () async {
      await start(
        secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
        server: (p) => Reply(200, p == '/auth/me' ? me : profile),
      );
      final b = UserBloc(dm);
      await b.init();
      final seen = <String?>[];
      b.signOutHooks.add((id) async => seen.add(id));
      await b.signOut();
      expect(seen, ['u1']);
      expect(b.session, isNull);
      expect(await dm.tokens.access, isNull);
    },
  );

  test('onReady fires once when onboarding is complete', () async {
    await start(
      secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
      server: (p) => Reply(200, p == '/auth/me' ? me : profile),
    );
    final b = UserBloc(dm);
    var ready = 0;
    b.onReady = (_) async => ready++;
    await b.init();
    b.setProfile(const Profile(profile));
    expect(ready, 1);
  });
}

class _SilentAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Completer<ResponseBody>().future;

  @override
  void close({bool force = false}) {}
}
