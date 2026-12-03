import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../support/fakes.dart';

void main() {
  late DataManager dm;

  setUp(() async {
    dm = await testDataManager(
      secure: {'zeeba_access_token': 'old', 'zeeba_refresh_token': 'r1'},
    );
    await dm.hive.prefs.put('zeeba_install_marker', '1');
  });
  tearDown(disposeTestStorage);

  /// Points both the client's Dio and the bare refresh Dio at [adapter].
  void use(ScriptedAdapter adapter) {
    dm.api.dio.httpClientAdapter = adapter;
    dm.api.refreshDioForTest = Dio()..httpClientAdapter = adapter;
  }

  test('adds the bearer token', () async {
    final a = ScriptedAdapter((o) => const Reply(200, {'ok': true}));
    use(a);
    expect(await dm.get('/me'), {'ok': true});
    expect(a.requests.single.headers['Authorization'], 'Bearer old');
  });

  test('a 401 refreshes once, saves the new tokens and retries', () async {
    final a = ScriptedAdapter((o) {
      if (o.path == '/auth/refresh') {
        return const Reply(200, {'access_token': 'new', 'refresh_token': 'r2'});
      }
      return o.headers['Authorization'] == 'Bearer new'
          ? const Reply(200, {'id': 'u1'})
          : const Reply(401, {'detail': 'expired'});
    });
    use(a);
    expect(await dm.get('/me'), {'id': 'u1'});
    expect(await dm.tokens.access, 'new');
    expect(await dm.tokens.refresh, 'r2');
  });

  test('parallel 401s share one refresh', () async {
    var refreshes = 0;
    final a = ScriptedAdapter((o) {
      if (o.path == '/auth/refresh') {
        refreshes++;
        return const Reply(200, {'access_token': 'new', 'refresh_token': 'r2'});
      }
      return o.headers['Authorization'] == 'Bearer new'
          ? const Reply(200, {})
          : const Reply(401);
    });
    use(a);
    await Future.wait([dm.get('/a'), dm.get('/b'), dm.get('/c')]);
    expect(refreshes, 1);
  });

  test(
    'a refused refresh signs out: tokens cleared, onSessionExpired called, 401 thrown',
    () async {
      var expired = false;
      dm.onSessionExpired = () => expired = true;
      use(
        ScriptedAdapter(
          (o) =>
              o.path == '/auth/refresh' ? const Reply(401) : const Reply(401),
        ),
      );
      await expectLater(
        dm.get('/me'),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 401)),
      );
      expect(expired, isTrue);
      expect(await dm.tokens.refresh, isNull);
    },
  );

  test(
    'offline during refresh keeps the refresh token and reports no connection',
    () async {
      var expired = false;
      dm.onSessionExpired = () => expired = true;
      use(
        ScriptedAdapter(
          (o) => o.path == '/auth/refresh'
              ? const Reply.offline()
              : const Reply(401),
        ),
      );
      await expectLater(
        dm.get('/me'),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 0)),
      );
      expect(expired, isFalse);
      expect(await dm.tokens.refresh, 'r1');
    },
  );

  test(
    'a 401 from sign-in passes the server reason through, no refresh',
    () async {
      final a = ScriptedAdapter(
        (o) => const Reply(401, {'detail': 'Wrong email or password.'}),
      );
      use(a);
      await expectLater(
        dm.login('a@b.c', 'x'),
        throwsA(
          isA<ApiError>().having(
            (e) => e.message,
            'message',
            'Wrong email or password.',
          ),
        ),
      );
      expect(a.requests.where((r) => r.path == '/auth/refresh'), isEmpty);
    },
  );

  test('no connection is status 0 and counts as offline', () async {
    use(ScriptedAdapter((o) => const Reply.offline()));
    try {
      await dm.get('/me');
      fail('should throw');
    } catch (e) {
      expect(e, isA<ApiError>().having((e) => e.status, 'status', 0));
      expect(isOfflineError(e), isTrue);
    }
  });

  test('5xx counts as offline, 4xx does not', () {
    expect(isOfflineError(const ApiError(503, 'x')), isTrue);
    expect(isOfflineError(const ApiError(422, 'x')), isFalse);
  });

  test(
    'listRecords follows next_cursor pages and skips unknown kinds',
    () async {
      final a = ScriptedAdapter((o) {
        if (o.uri.queryParameters['after'] == null) {
          return const Reply(200, {
            'records': [
              {
                'id': '1',
                'kind': 'symptom',
                'data': {'date': '2026-09-01', 'words': 'pain'},
                'created_at': 't1',
              },
              {
                'id': 'x',
                'kind': 'brand_new_kind',
                'data': {},
                'created_at': 't',
              },
            ],
            'next_cursor': 'c1',
          });
        }
        return const Reply(200, {
          'records': [
            {
              'id': '2',
              'kind': 'period_day',
              'data': {
                'date': '2026-09-02',
                'isStart': true,
                'isEnd': false,
                'note': '',
              },
              'created_at': 't2',
            },
          ],
          'next_cursor': null,
        });
      });
      use(a);
      final b = await dm.listRecords();
      expect(b.symptom.single.data.words, 'pain');
      expect(b.periodDay.single.data.isStart, isTrue);
      expect(a.requests.length, 2);
    },
  );
}
