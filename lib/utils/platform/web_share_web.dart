import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// True when the browser's share sheet took it; false when the browser has no navigator.share (or it failed
/// for a reason other than her cancelling). Her cancelling rethrows (RN: AbortError is rethrown).
Future<bool> browserShareText(String text, String title) async {
  final nav = globalContext.getProperty<JSObject?>('navigator'.toJS);
  if (nav == null || !nav.has('share')) return false;
  final data = JSObject()
    ..setProperty('title'.toJS, title.toJS)
    ..setProperty('text'.toJS, text.toJS);
  try {
    await nav.callMethod<JSPromise<JSAny?>>('share'.toJS, data).toDart;
    return true;
  } catch (e) {
    if ('$e'.contains('AbortError')) rethrow;
    return false;
  }
}
