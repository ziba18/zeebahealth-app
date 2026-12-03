import 'dart:async';

import 'package:dio/dio.dart';

class ApiError implements Exception {
  /// HTTP status; 0 = no connection (or the server did not answer in time).
  final int status;
  final String message;
  const ApiError(this.status, this.message);

  static const noConnection = ApiError(0, 'No connection. Please try again.');

  @override
  String toString() => message;
}

/// True for "no connection / server down" failures, false for ones a retry cannot fix (bad data, signed out).
bool isOfflineError(Object e) {
  if (e is ApiError) return e.status >= 500 || e.status == 0;
  if (e is DioException) {
    return e.response == null || (e.response!.statusCode ?? 0) >= 500;
  }
  return e is TimeoutException || '$e' == 'offline';
}
