// Files kept in the app's own folder (chat attachments, the last shared PDF). dart:io lives in
// local_files_io.dart; web gets the no-op version (no file system: attachments keep the picker's reference).
export 'local_files_stub.dart' if (dart.library.io) 'local_files_io.dart';
