// Web (see doctor_print_web.dart). Port of printHtmlOnWeb in rn_legacy/components/zeeba/doctor/share.ts.
import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Prints [html] from a hidden iframe. Returns false where that isn't possible.
bool printHtmlOnWeb(String html) {
  final doc = globalContext.getProperty<JSObject?>('document'.toJS);
  final body = doc?.getProperty<JSObject?>('body'.toJS);
  if (doc == null || body == null) return false;
  final frame = doc.callMethod<JSObject>('createElement'.toJS, 'iframe'.toJS);
  frame.callMethod<JSAny?>(
    'setAttribute'.toJS,
    'aria-hidden'.toJS,
    'true'.toJS,
  );
  final style = frame.getProperty<JSObject>('style'.toJS);
  for (final (k, v) in const [
    ('position', 'fixed'),
    ('right', '0'),
    ('bottom', '0'),
    ('width', '0'),
    ('height', '0'),
    ('border', '0'),
  ]) {
    style.setProperty(k.toJS, v.toJS);
  }
  body.callMethod<JSAny?>('appendChild'.toJS, frame);
  final win = frame.getProperty<JSObject?>('contentWindow'.toJS);
  if (win == null) {
    frame.callMethod<JSAny?>('remove'.toJS);
    return false;
  }
  final fdoc = win.getProperty<JSObject>('document'.toJS);
  fdoc.callMethod<JSAny?>('open'.toJS);
  fdoc.callMethod<JSAny?>('write'.toJS, html.toJS);
  fdoc.callMethod<JSAny?>('close'.toJS);
  Timer(const Duration(milliseconds: 250), () {
    win.callMethod<JSAny?>('focus'.toJS);
    win.callMethod<JSAny?>('print'.toJS);
    Timer(
      const Duration(milliseconds: 1000),
      () => frame.callMethod<JSAny?>('remove'.toJS),
    );
  });
  return true;
}
