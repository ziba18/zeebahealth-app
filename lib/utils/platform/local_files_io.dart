// Android / iOS (see local_files.dart).
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Copies [sourcePath] into `<documents>/<folder>/<fileName>`; returns the new path, or null when not possible.
Future<String?> copyIntoAppFolder(
  String sourcePath,
  String folder,
  String fileName,
) async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$folder');
    if (!await dir.exists()) await dir.create(recursive: true);
    final dest = await File(sourcePath).copy('${dir.path}/$fileName');
    return dest.path;
  } catch (_) {
    return null;
  }
}

/// Deletes the file if it exists; never throws.
Future<void> deleteFileQuietly(String path) async {
  try {
    final f = File(
      path.startsWith('file://') ? Uri.parse(path).toFilePath() : path,
    );
    if (await f.exists()) await f.delete();
  } catch (_) {}
}

/// Writes [bytes] to a new file in the temporary folder; returns its path, or null when not possible.
Future<String?> writeTempFile(Uint8List bytes, String fileName) async {
  try {
    final tmp = await getTemporaryDirectory();
    final f = File('${tmp.path}/$fileName');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  } catch (_) {
    return null;
  }
}

/// Absolute path of `<documents>/<folder>` (not created), or null when there is no app folder.
/// iOS moves the app's container on every update, so saved absolute paths are re-pointed with this.
Future<String?> appFolderPath(String folder) async {
  try {
    return '${(await getApplicationDocumentsDirectory()).path}/$folder';
  } catch (_) {
    return null;
  }
}
