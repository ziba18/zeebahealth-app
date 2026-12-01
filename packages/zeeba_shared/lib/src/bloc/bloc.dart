// Base for every *Bloc (blueprint): a ChangeNotifier with the DataManager, a loading flag, and async work
// that is cancelled when the bloc is disposed, so a closed screen never gets a late notifyListeners.
import 'dart:async';

import 'package:async/async.dart';
import 'package:flutter/foundation.dart';

import '../data_manager/data_manager.dart';

abstract class BaseBloc extends ChangeNotifier {
  BaseBloc(this.dataManager);

  final DataManager dataManager;

  bool _loading = false;
  bool get loading => _loading;
  set loading(bool v) {
    if (_loading == v) return;
    _loading = v;
    notify();
  }

  bool _disposed = false;
  bool get disposed => _disposed;

  final _ops = <CancelableOperation<dynamic>>{};

  /// Runs [work] as a CancelableOperation tied to this bloc. Returns null if the bloc was disposed first.
  /// With [showLoading], `loading` is true while it runs. Errors are rethrown to the caller.
  Future<T?> run<T>(Future<T> work, {bool showLoading = false}) async {
    final op = CancelableOperation<T>.fromFuture(work);
    _ops.add(op);
    if (showLoading) loading = true;
    try {
      return await op.valueOrCancellation();
    } finally {
      _ops.remove(op);
      if (showLoading && !_disposed && _ops.isEmpty) loading = false;
    }
  }

  /// notifyListeners that is safe after dispose.
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final op in _ops) {
      unawaited(op.cancel());
    }
    _ops.clear();
    super.dispose();
  }
}
