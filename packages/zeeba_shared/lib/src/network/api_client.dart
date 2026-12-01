// Dio client for the FastAPI backend (port of the request half of rn_legacy/lib/api.ts).
// Interceptors: auth (bearer + one shared refresh on 401), locale, logger (debug only, never bodies: health data).
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../env.dart';
import 'api_error.dart';
import 'token_store.dart';

// Long enough for the server to wake from sleep (about 35 s), short enough that nothing waits for ever.
const _defaultTimeout = Duration(seconds: 60);

// A 401 from a sign-in call means the credentials were rejected, not that a session expired: the server's
// reason must reach the user.
const _signInPaths = {'/auth/login', '/auth/apple', '/auth/google'};

class ApiClient {
  final TokenStore tokens;
  late final Dio dio;

  /// Called when the session cannot be renewed (the server refused the refresh token).
  void Function()? onSessionExpired;

  ApiClient(this.tokens, {String? localeTag}) {
    dio = Dio(
      BaseOptions(
        baseUrl: SharedEnv.apiUrl,
        connectTimeout: _defaultTimeout,
        receiveTimeout: _defaultTimeout,
        sendTimeout: _defaultTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );
    dio.interceptors.addAll([
      _AuthInterceptor(this),
      if (localeTag != null)
        InterceptorsWrapper(
          onRequest: (o, h) =>
              h.next(o..headers['Accept-Language'] = localeTag),
        ),
      if (kDebugMode) _LogInterceptor(),
    ]);
  }

  /// Tests only: the Dio used for /auth/refresh (normally a fresh bare Dio).
  @visibleForTesting
  Dio? refreshDioForTest;

  // ---------- refresh: one at a time, parallel 401s share it (matters once refresh tokens rotate) ----------
  Future<({String? token, bool network})>? _refreshing;

  Future<({String? token, bool network})> _attemptRefresh() =>
      _refreshing ??= _refreshOnce().whenComplete(() => _refreshing = null);

  Future<({String? token, bool network})> _refreshOnce() async {
    final refresh = await tokens.refresh;
    if (refresh == null) return (token: null, network: false);
    try {
      // A bare Dio: the refresh call must not go through the auth interceptor.
      final res =
          await (refreshDioForTest ??
                  Dio(
                    BaseOptions(
                      baseUrl: SharedEnv.apiUrl,
                      connectTimeout: _defaultTimeout,
                      receiveTimeout: _defaultTimeout,
                    ),
                  ))
              .post<Map<String, dynamic>>(
                '/auth/refresh',
                data: {'refresh_token': refresh},
              );
      final data = res.data!;
      await tokens.save(
        data['access_token'] as String,
        data['refresh_token'] as String,
      );
      return (token: data['access_token'] as String, network: false);
    } on DioException catch (e) {
      if (e.response != null) {
        await tokens.clear();
        return (token: null, network: false);
      }
      // Offline or the server is waking up: the refresh token is still good, so keep it.
      return (token: null, network: true);
    }
  }

  /// Fire-and-forget: the backend sleeps when idle, so wake it (and its DB connection) while the user is still
  /// typing credentials instead of on the login tap.
  void warm() => unawaited(
    Dio(
      BaseOptions(baseUrl: SharedEnv.apiUrl),
    ).get<void>('/warmup').then((_) {}, onError: (_) {}),
  );

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Duration? timeout,
    CancelToken? cancel,
  }) async {
    try {
      final res = await dio.request<dynamic>(
        path,
        data: body,
        cancelToken: cancel,
        options: Options(
          method: method,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      );
      return res.statusCode == 204 ? null : res.data;
    } on DioException catch (e) {
      throw _toApiError(e);
    }
  }

  ApiError _toApiError(DioException e) {
    if (e.error is ApiError) return e.error as ApiError;
    final res = e.response;
    // A server that does not answer in time counts as no connection (status 0), the same as being offline.
    if (res == null) return ApiError.noConnection;
    var detail = '${res.statusCode} ${res.statusMessage ?? ''}'.trim();
    final data = res.data;
    if (data is Map && data['detail'] != null) detail = '${data['detail']}';
    return ApiError(res.statusCode ?? 0, detail);
  }

  Future<dynamic> get(String path, {Duration? timeout, CancelToken? cancel}) =>
      _send('GET', path, timeout: timeout, cancel: cancel);
  Future<dynamic> post(String path, [Object? body, CancelToken? cancel]) =>
      _send('POST', path, body: body, cancel: cancel);
  Future<dynamic> put(String path, Object body, [CancelToken? cancel]) =>
      _send('PUT', path, body: body, cancel: cancel);
  Future<dynamic> patch(String path, Object body, [CancelToken? cancel]) =>
      _send('PATCH', path, body: body, cancel: cancel);
  Future<dynamic> delete(String path, [CancelToken? cancel]) =>
      _send('DELETE', path, cancel: cancel);
}

// A plain Interceptor, not QueuedInterceptor: refreshes are already single-flight (_attemptRefresh), and a queued
// onError that retries through the same Dio would deadlock if the retry failed too.
class _AuthInterceptor extends Interceptor {
  final ApiClient client;
  _AuthInterceptor(this.client);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await client.tokens.access;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        req.extra['retried'] == true ||
        _signInPaths.contains(req.path)) {
      return handler.next(err);
    }
    final refreshed = await client._attemptRefresh();
    if (refreshed.token != null) {
      try {
        req.headers['Authorization'] = 'Bearer ${refreshed.token}';
        req.extra['retried'] = true;
        return handler.resolve(await client.dio.fetch<dynamic>(req));
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    final error = refreshed.network
        ? ApiError.noConnection
        : const ApiError(401, 'Session expired. Please log in again.');
    if (!refreshed.network) client.onSessionExpired?.call();
    handler.next(
      DioException(requestOptions: req, response: err.response, error: error),
    );
  }
}

/// Method, path, status and time only. Never headers or bodies: they hold tokens and health data.
class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['t0'] = DateTime.now().millisecondsSinceEpoch;
    handler.next(options);
  }

  int _ms(RequestOptions o) =>
      DateTime.now().millisecondsSinceEpoch - (o.extra['t0'] as int? ?? 0);

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final o = response.requestOptions;
    debugPrint(
      '[api] ${o.method} ${o.path} ${response.statusCode} ${_ms(o)}ms',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    debugPrint(
      '[api] ${o.method} ${o.path} ${err.response?.statusCode ?? err.type.name} ${_ms(o)}ms',
    );
    handler.next(err);
  }
}
