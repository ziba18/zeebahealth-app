// The browser's own share sheet (navigator.share) for text, web only. Phones use share_plus.
// (share_plus's web fallback opens a mailto: link, which is not what the RN web build did: it fell back to
// the clipboard.)
export 'web_share_stub.dart' if (dart.library.js_interop) 'web_share_web.dart';
