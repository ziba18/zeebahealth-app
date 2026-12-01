// Prints one HTML document from a hidden iframe (web only), as the RN web build did: the browser's print window
// shows the report alone (not the app) and can "Save as PDF". Phones get the stub (always false).
export 'doctor_print_web_stub.dart'
    if (dart.library.js_interop) 'doctor_print_web_impl.dart';
