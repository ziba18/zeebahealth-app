// Test helpers: a DataManager on temporary Hive boxes, mocked secure storage, and a scripted HTTP adapter.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

/// One scripted reply: status + JSON body, or `offline` to fail like a dropped connection.
class Reply {
  final int status;
  final Object? body;
  final bool offline;
  const Reply(this.status, [this.body]) : offline = false;
  const Reply.offline() : status = 0, body = null, offline = true;
}

/// Answers requests from [handler] and records every request it saw.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.handler, {this.delay});
  final Reply Function(RequestOptions o) handler;

  /// How long the "server" takes to answer (read on every request).
  final Duration Function()? delay;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    requests.add(o);
    await Future<void>.delayed(delay?.call() ?? Duration.zero);
    final r = handler(o);
    if (r.offline) {
      throw DioException.connectionError(requestOptions: o, reason: 'offline');
    }
    return ResponseBody.fromString(
      r.body == null ? '' : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late Directory _tmp;

/// A DataManager on fresh temporary boxes, with [secure] as the starting key store.
Future<DataManager> testDataManager({
  Map<String, String> secure = const {},
}) async {
  FlutterSecureStorage.setMockInitialValues(Map.of(secure));
  _tmp = await Directory.systemTemp.createTemp('zeeba_test');
  final hive = HiveStore();
  await hive.open(testPath: _tmp.path);
  return DataManager(hive);
}

Future<void> disposeTestStorage() async {
  await Hive.close();
  try {
    await _tmp.delete(recursive: true);
  } catch (_) {}
}
