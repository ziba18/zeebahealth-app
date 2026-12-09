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

/// Saves [text] as a file through the browser's own download (a link to an in-memory Blob, clicked once and
/// then released). Nothing is uploaded. False when the browser would not do it (the caller falls back).
bool browserDownloadText(String text, String fileName, String mimeType) {
  try {
    final blob = globalContext
        .getProperty<JSFunction>('Blob'.toJS)
        .callAsConstructor<JSObject>(
          <JSAny>[text.toJS].toJS,
          JSObject()..setProperty('type'.toJS, mimeType.toJS),
        );
    final urls = globalContext.getProperty<JSObject>('URL'.toJS);
    final url = urls.callMethod<JSString>('createObjectURL'.toJS, blob);
    final document = globalContext.getProperty<JSObject>('document'.toJS);
    final link = document.callMethod<JSObject>('createElement'.toJS, 'a'.toJS)
      ..setProperty('href'.toJS, url)
      ..setProperty('download'.toJS, fileName.toJS);
    link.callMethod<JSAny?>('click'.toJS);
    urls.callMethod<JSAny?>('revokeObjectURL'.toJS, url);
    return true;
  } catch (_) {
    return false;
  }
}
