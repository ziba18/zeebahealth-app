// An in-memory stand-in for the Zeeba Health API, for the integration tests. It keeps accounts, the profile,
// consent and records the way the real server does, so a flow can sign up, save records and see them again
// without ever reaching api.zeebahealth.com (the live server must never get test sign-ups).
import 'package:dio/dio.dart';
import 'package:zeebahealth/utils/config.dart';

import '../../test/support/fakes.dart';

class FakeServer {
  FakeServer({
    this.email = 'sam@example.com',
    this.password = 'password1',
    Map<String, dynamic>? profile,
    this.consented = true,
    this.verificationRequired = false,
    this.offline = false,
  }) : profile = profile ?? {'id': 'u1'};

  /// The one account the server knows. Register replaces it.
  String email;
  String password;
  Map<String, dynamic> profile;
  bool consented;
  bool verificationRequired;

  /// Every request fails like a dropped connection while true.
  bool offline;

  /// The code the "email" carries for verify-email and reset-password.
  static const code = '123456';

  final records = <Map<String, dynamic>>[];
  final log = <({String method, String path, Object? body})>[];
  int _seq = 0;

  /// A fresh account that finished onboarding, signed in as Sam.
  factory FakeServer.onboarded({
    List<Map<String, dynamic>> records = const [],
  }) => FakeServer(
    profile: {
      'id': 'u1',
      'display_name': 'Sam',
      'onboarding_complete': true,
      'average_cycle_length': 28,
      'average_period_length': 5,
    },
  )..records.addAll(records);

  ScriptedAdapter get adapter => ScriptedAdapter(handle);

  /// Requests seen with [method] on [path] (query string ignored).
  Iterable<({String method, String path, Object? body})> sent(
    String method,
    String path,
  ) => log.where((r) => r.method == method && r.path.split('?').first == path);

  Map<String, dynamic> get _me => {
    'id': 'u1',
    'email': email,
    'health_consent_version': consented ? consentVersion : null,
    'verification_required': verificationRequired,
  };

  static const _tokens = {
    'access_token': 'access',
    'refresh_token': 'refresh',
    'token_type': 'bearer',
  };

  Reply handle(RequestOptions o) {
    final path = o.path.split('?').first;
    log.add((method: o.method, path: o.path, body: o.data));
    if (offline) return const Reply.offline();
    final body = o.data is Map ? (o.data as Map).cast<String, dynamic>() : null;

    switch ((o.method, path)) {
      case ('GET', '/warmup'):
        return const Reply(200, {'ok': true});
      case ('POST', '/auth/login'):
        final ok = body?['email'] == email && body?['password'] == password;
        return ok
            ? const Reply(200, _tokens)
            : const Reply(401, {'detail': 'Invalid credentials'});
      case ('POST', '/auth/register'):
        if (body?['email'] == email && profile['display_name'] != null) {
          return const Reply(400, {'detail': 'Email already registered'});
        }
        email = body!['email'] as String;
        password = body['password'] as String;
        profile = {'id': 'u1'};
        consented = false;
        records.clear();
        return const Reply(201, _tokens);
      case ('GET', '/auth/me'):
        return Reply(200, _me);
      case ('POST', '/auth/consent'):
        consented = body?['version'] == consentVersion;
        return Reply(200, _me);
      case ('POST', '/auth/verify-email'):
        if (body?['code'] != code) {
          return const Reply(400, {'detail': 'Invalid or expired code'});
        }
        verificationRequired = false;
        return Reply(200, _me);
      case ('POST', '/auth/verify-email/resend'):
      case ('POST', '/auth/forgot-password'):
        return const Reply(200, {'ok': true});
      case ('POST', '/auth/reset-password'):
        if (body?['code'] != code) {
          return const Reply(400, {'detail': 'Invalid or expired code'});
        }
        password = body!['new_password'] as String;
        return const Reply(200, _tokens);
      case ('GET', '/me'):
        return Reply(200, profile);
      case ('PATCH', '/me'):
        profile = {...profile, ...?body};
        return Reply(200, profile);
      case ('DELETE', '/me'):
        profile = {'id': 'u1'};
        records.clear();
        return const Reply(200, {});
      case ('GET', '/records'):
        return Reply(200, {'records': records, 'next_cursor': null});
      case ('POST', '/records'):
        final row = {
          'id': 'r${++_seq}',
          'kind': body!['kind'],
          'data': body['data'],
          'created_at': DateTime.now().toUtc().toIso8601String(),
        };
        records.add(row);
        return Reply(201, row);
      case ('GET', '/connections/friends'):
      case ('GET', '/connections/pending'):
        return const Reply(200, []);
    }
    if (path.startsWith('/records/')) {
      final id = Uri.decodeComponent(path.substring('/records/'.length));
      final i = records.indexWhere((r) => r['id'] == id);
      if (i < 0) return const Reply(404, {'detail': 'Not found'});
      if (o.method == 'PUT') {
        records[i] = {...records[i], 'data': body!['data']};
        return Reply(200, records[i]);
      }
      if (o.method == 'DELETE') {
        records.removeAt(i);
        return const Reply(200, {});
      }
    }
    return const Reply(404, {'detail': 'Not found'});
  }
}
